#!/usr/bin/env -S uv run --python 3.14 --script
# /// script
# requires-python = "==3.14.*"
# dependencies = ["msgspec==0.23.0"]
# ///

"""Share fixed-output dependencies within a run and across successful main builds."""

import argparse
import os
import re
import subprocess
from collections import defaultdict
from collections.abc import Collection, Iterator, Mapping
from pathlib import Path
from tempfile import TemporaryDirectory
from typing import Final

import msgspec
from release_cache import (
    CACHE_OPTIONS,
    ROOT,
    STORE_HASH,
    SUFFIX,
    TAG,
    UPLOADED_MANIFEST,
    Assets,
    flatten,
    main_head,
    narinfo,
    release,
    remove,
    upload,
    uploaded,
)

KEEP: Final = 10
# Only vendorStaging is portable; the unpacked vendor and compiler outputs
# differ across Linux and Darwin and belong in the native build cache
TARGETS: Final = {
    "discord-patch-tools-bun-deps": "discord-patch-tools.bunDeps",
    "equicord-bun-deps": "equicord.bunDeps",
    "goofcord-bun-deps": "goofcord.node-modules.bunDeps",
    "vencord-bun-deps": "vencord.bunDeps",
    "sunbird-vendor-staging": "sunbird.cargoDeps.vendorStaging",
}
DIGEST: Final = re.compile(STORE_HASH)


def dependency(store: str) -> str | None:
    digest, _, name = store.partition("-")
    if name in TARGETS and DIGEST.fullmatch(digest):
        return name
    return None


def names(store: str) -> tuple[str, str]:
    return store + SUFFIX, store.partition("-")[0] + ".narinfo"


def complete(assets: Assets, store: str) -> bool:
    return all(uploaded(assets, name) for name in names(store))


def obsolete(assets: Assets, current: Collection[str]) -> Iterator[str]:
    # A store-named NAR identifies its client and matching narinfo without
    # downloading historical metadata. Never collect unrelated release assets
    history: defaultdict[str, list[tuple[bool, str, int, str]]] = defaultdict(list)
    for name, asset in assets.items():
        if not name.endswith(SUFFIX):
            continue
        store = name.removesuffix(SUFFIX)
        if not (group := dependency(store)):
            continue
        if not complete(assets, store):
            yield store
            continue
        history[group].append(
            (store in current, asset["created_at"], asset["id"], store)
        )
    for builds in history.values():
        for _, _, _, store in sorted(builds, reverse=True)[KEEP:]:
            yield store


def export(directory: Path, targets: Mapping[str, str]) -> None:
    # Stage on the same filesystem so even identical archives can be linked
    # under both store names without duplicating their contents
    with TemporaryDirectory(dir=directory) as tmp:
        cache = Path(tmp)
        subprocess.run(
            [
                "nix",
                "copy",
                "--no-recursive",
                "--to",
                cache.as_uri() + CACHE_OPTIONS,
                *targets,
            ],
            check=True,
        )
        (cache / ROOT).rename(directory / ROOT)
        for store in targets.values():
            nar, info = names(store)
            fields = narinfo(cache, info)
            nar_hash = fields["NarHash"]
            if not isinstance(nar_hash, str) or fields["CA"] != f"fixed:r:{nar_hash}":
                raise ValueError(f"Not a recursive fixed-output store: {store}")
            flatten(cache, directory, nar, info, fields)


def prepare(repo: str, directory: Path) -> None:
    outputs = " ".join(f"p.{attr}.outPath" for attr in TARGETS.values())
    paths = msgspec.json.decode(
        subprocess.check_output(
            [
                "nix",
                "eval",
                "--json",
                ".#packages.x86_64-linux",
                "--apply",
                f"p: [ {outputs} ]",
            ]
        ),
        type=list[str],
    )
    try:
        assets = release(repo) or {}
    except (subprocess.CalledProcessError, msgspec.DecodeError) as error:
        print(f"::warning::Release lookup failed; preparing locally: {error}")
        assets = {}

    directory.mkdir()
    # Share the release lookup with native exporters, never with the publisher
    (directory / UPLOADED_MANIFEST).write_bytes(
        msgspec.json.encode([name for name in assets if uploaded(assets, name)]) + b"\n"
    )
    missing: dict[str, str] = {}
    stores = [Path(path).name for path in paths]
    with (
        (directory / "prepared").open("w") as prepared,
        (directory / "remote").open("w") as remote,
    ):
        for path, store, name in zip(paths, stores, TARGETS, strict=True):
            if dependency(store) != name:
                raise ValueError(f"Unexpected {name} store: {store}")
            if uploaded(assets, ROOT) and complete(assets, store):
                print(path, file=remote)
            else:
                print(path, file=prepared)
                missing[f".#{TARGETS[name]}"] = store

    print(f"Release cache: {len(stores) - len(missing)}/{len(stores)} hits")
    if missing:
        export(directory, missing)
    if missing or any(obsolete(assets, stores)):
        with open(os.environ["GITHUB_OUTPUT"], "a") as output:
            print("publish=true", file=output)


def publish(repo: str, directory: Path) -> None:
    stores = [
        Path(path).name
        for manifest in ("prepared", "remote")
        for path in (directory / manifest).read_text().splitlines()
    ]
    if len(stores) != len(TARGETS) or {dependency(s) for s in stores} != TARGETS.keys():
        raise ValueError(f"Unexpected dependency stores: {stores}")

    if main_head(repo) != os.environ["GITHUB_SHA"]:
        print("Skipping cache publication for a superseded revision")
        return

    assets = release(repo)
    if assets is None:
        subprocess.run(
            [
                "gh",
                "release",
                "create",
                TAG,
                "--repo",
                repo,
                "--target",
                os.environ["GITHUB_SHA"],
                "--prerelease",
                "--latest=false",
                "--title",
                "Nixcord binary cache",
                "--notes",
                "Rolling Nix binary cache for redistributable packages and CI dependencies.",
            ],
            check=True,
        )
        assets = {}

    pending = [names(store) for store in stores if not complete(assets, store)]
    for nar, info in pending:
        if not (directory / nar).is_file() or not (directory / info).is_file():
            raise ValueError(f"Missing prepared cache entry: {nar}")
    if not uploaded(assets, ROOT):
        remove(repo, assets, ROOT)
        upload(repo, [directory / ROOT])
    if pending:
        # Never pair an interrupted upload with freshly compressed metadata
        # Let gh upload each batch in parallel, making metadata visible last
        archives, metadata = zip(*pending, strict=True)
        for nar, info in pending:
            remove(repo, assets, info)
            remove(repo, assets, nar)
        upload(repo, (directory / nar for nar in archives))
        upload(repo, (directory / info for info in metadata))

    assets = release(repo)
    if (
        not assets
        or not uploaded(assets, ROOT)
        or not all(complete(assets, store) for store in stores)
    ):
        raise RuntimeError("Incomplete cache publication; skipping eviction")
    for store in obsolete(assets, stores):
        nar, info = names(store)
        remove(repo, assets, info)
        remove(repo, assets, nar)


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__, suggest_on_error=True)
    parser.add_argument("command", choices=("prepare", "publish"))
    command = prepare if parser.parse_args().command == "prepare" else publish
    command(
        os.environ["GITHUB_REPOSITORY"], Path(os.environ["RUNNER_TEMP"]) / "nix-deps"
    )
