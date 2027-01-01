#!/usr/bin/env -S uv run --python 3.14 --script
# /// script
# requires-python = "==3.14.*"
# dependencies = []
# ///

"""Share fixed-output dependencies within a run and across successful main builds."""

import argparse
import json
import os
import re
import subprocess
from collections import defaultdict
from email import policy
from email.parser import HeaderParser
from pathlib import Path
from tempfile import TemporaryDirectory

TAG = "nix-cache-v1"
KEEP = 10
# Only vendorStaging is portable; the unpacked vendor and compiler outputs
# differ across Linux and Darwin and belong in the native build cache
TARGETS = {
    "equicord-bun-deps": "equicord.bunDeps",
    "vencord-bun-deps": "vencord.bunDeps",
    "sunbird-vendor-staging": "sunbird.cargoDeps.vendorStaging",
}
DIGEST = re.compile(r"[0-9abcdfghijklmnpqrsvwxyz]{32}")
ROOT = "nix-cache-info"
SUFFIX = ".nar.zst"


def release(repo):
    result = subprocess.run(
        ["gh", "api", f"repos/{repo}/releases/tags/{TAG}"],
        check=False,
        capture_output=True,
        text=True,
    )
    data = json.loads(result.stdout or "{}")
    if result.returncode and data.get("status") == "404":
        return None
    result.check_returncode()
    if not data["prerelease"] or data["draft"] or data["immutable"]:
        raise ValueError(f"Expected a mutable prerelease at {TAG}")
    return {asset["name"]: asset for asset in data["assets"]}


def dependency(store):
    digest, _, name = store.partition("-")
    if name in TARGETS and DIGEST.fullmatch(digest):
        return name
    return None


def names(store):
    return store + SUFFIX, store.partition("-")[0] + ".narinfo"


def uploaded(assets, name):
    asset = assets.get(name)
    return asset and asset["state"] == "uploaded" and asset["size"] > 0


def complete(assets, store):
    return all(uploaded(assets, name) for name in names(store))


def obsolete(assets, current):
    # A store-named NAR identifies its client and matching narinfo without
    # downloading historical metadata. Never collect unrelated release assets
    history = defaultdict(list)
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
        for *_, store in sorted(builds, reverse=True)[KEEP:]:
            yield store


def export(directory, targets):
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
                f"{cache.as_uri()}?compression=zstd&compression-level=3",
                *targets,
            ],
            check=True,
        )
        (cache / ROOT).rename(directory / ROOT)
        for store in targets.values():
            nar, info = names(store)
            text = (cache / info).read_text()
            fields = HeaderParser(policy=policy.compat32).parsestr(text)
            if fields["CA"] != "fixed:r:" + fields["NarHash"]:
                raise ValueError(f"Not a recursive fixed-output store: {store}")
            # Flatten the URL without folding long lines or losing repeated Sig fields
            (directory / nar).hardlink_to(cache / fields["URL"])
            fields.replace_header("URL", nar)
            (directory / info).write_text(
                fields.as_string(maxheaderlen=0).rstrip("\n") + "\n"
            )


def prepare(repo, directory):
    outputs = " ".join(f"p.{attr}.outPath" for attr in TARGETS.values())
    paths = json.loads(
        subprocess.check_output(
            [
                "nix",
                "eval",
                "--json",
                ".#packages.x86_64-linux",
                "--apply",
                f"p: [ {outputs} ]",
            ]
        )
    )
    try:
        assets = release(repo) or {}
    except (subprocess.CalledProcessError, json.JSONDecodeError) as error:
        print(f"::warning::Release lookup failed; preparing locally: {error}")
        assets = {}

    directory.mkdir()
    missing = {}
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


def publish(repo, directory):
    stores = [
        Path(path).name
        for manifest in ("prepared", "remote")
        for path in (directory / manifest).read_text().splitlines()
    ]
    if len(stores) != len(TARGETS) or {dependency(s) for s in stores} != TARGETS.keys():
        raise ValueError(f"Unexpected dependency stores: {stores}")

    head = subprocess.check_output(
        ["gh", "api", f"repos/{repo}/git/ref/heads/main", "--jq", ".object.sha"],
        text=True,
    ).strip()
    if head != os.environ["GITHUB_SHA"]:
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
                "Nixcord dependency cache",
                "--notes",
                "Rolling Nix binary cache for the last ten dependency builds per client.",
            ],
            check=True,
        )
        assets = {}

    def remove(name):
        if asset := assets.get(name):
            url = f"repos/{repo}/releases/assets/{asset['id']}"
            subprocess.run(["gh", "api", "--method", "DELETE", url], check=True)

    def upload(files):
        subprocess.run(
            [
                "gh",
                "release",
                "upload",
                TAG,
                "--repo",
                repo,
                *(directory / f for f in files),
            ],
            check=True,
        )

    pending = [names(store) for store in stores if not complete(assets, store)]
    if not uploaded(assets, ROOT):
        remove(ROOT)
        upload([ROOT])
    if pending:
        # Never pair an interrupted upload with freshly compressed metadata
        # Let gh upload each batch in parallel, making metadata visible last
        archives, metadata = zip(*pending, strict=True)
        for nar, info in pending:
            if not (directory / nar).is_file() or not (directory / info).is_file():
                raise ValueError(f"Missing prepared cache entry: {nar}")
            remove(info)
            remove(nar)
        upload(archives)
        upload(metadata)

    assets = release(repo)
    if (
        not assets
        or not uploaded(assets, ROOT)
        or not all(complete(assets, store) for store in stores)
    ):
        raise RuntimeError("Incomplete cache publication; skipping eviction")
    for store in obsolete(assets, stores):
        nar, info = names(store)
        remove(info)
        remove(nar)


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("command", choices=("prepare", "publish"))
    command = prepare if parser.parse_args().command == "prepare" else publish
    command(
        os.environ["GITHUB_REPOSITORY"], Path(os.environ["RUNNER_TEMP"]) / "nix-deps"
    )
