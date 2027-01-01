#!/usr/bin/env -S uv run --python 3.14 --script
# /// script
# requires-python = "==3.14.*"
# dependencies = []
# ///

"""Share portable Bun stores within a run and across successful main builds."""

import argparse
import json
import os
import re
import subprocess
from pathlib import Path
from tempfile import TemporaryDirectory

TAG = "nix-cache-v1"
KEEP = 10
CLIENTS = ("equicord", "vencord")
STORE = re.compile(r"[0-9abcdfghijklmnpqrsvwxyz]{32}-(equicord|vencord)-bun-deps")
ROOT = "nix-cache-info"
SUFFIX = ".nar.zst"


def release(repo):
    result = subprocess.run(
        ["gh", "api", f"repos/{repo}/releases/tags/{TAG}"],
        check=False,
        capture_output=True,
        text=True,
    )
    if "(HTTP 404)" in result.stderr:
        return None
    if result.returncode:
        raise RuntimeError(result.stderr.strip())
    data = json.loads(result.stdout)
    if not data["prerelease"] or data["draft"] or data["immutable"]:
        raise ValueError(f"Expected a mutable prerelease at {TAG}")
    return {asset["name"]: asset for asset in data["assets"]}


def names(store):
    return store + SUFFIX, store[:32] + ".narinfo"


def uploaded(assets, name):
    asset = assets.get(name)
    return asset and asset["state"] == "uploaded" and asset["size"] > 0


def complete(assets, store):
    return all(uploaded(assets, name) for name in names(store))


def obsolete(assets, current):
    # A store-named NAR identifies its client and matching narinfo without
    # downloading historical metadata. Never collect unrelated release assets
    history = {client: [] for client in CLIENTS}
    for name, asset in assets.items():
        store = name.removesuffix(SUFFIX)
        if name == store or not (match := STORE.fullmatch(store)):
            continue
        if not complete(assets, store):
            yield store
            continue
        history[match[1]].append(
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
            fields = dict(
                line.split(": ", 1) for line in text.splitlines() if ": " in line
            )
            if fields.get("CA") != "fixed:r:" + fields["NarHash"]:
                raise ValueError(f"Not a recursive fixed-output store: {store}")
            # Releases have a flat namespace. URL is not part of the fingerprint
            (directory / nar).hardlink_to(cache / fields["URL"])
            (directory / info).write_text(
                text.replace("URL: " + fields["URL"], "URL: " + nar)
            )


def prepare(repo, directory):
    paths = json.loads(
        subprocess.check_output(
            [
                "nix",
                "eval",
                "--json",
                ".#packages.x86_64-linux",
                "--apply",
                "p: [ p.equicord.bunDeps.outPath p.vencord.bunDeps.outPath ]",
            ]
        )
    )
    stores = [Path(path).name for path in paths]
    try:
        assets = release(repo) or {}
    except RuntimeError as error:
        print(f"::warning::Release lookup failed; preparing both stores: {error}")
        assets = {}

    directory.mkdir()
    (directory / "paths").write_text("\n".join(paths) + "\n")
    missing = {
        f".#{client}.bunDeps": store
        for client, store in zip(CLIENTS, stores, strict=True)
        if not uploaded(assets, ROOT) or not complete(assets, store)
    }
    print(f"Bun release cache: {len(stores) - len(missing)}/{len(stores)} hits")
    if missing:
        export(directory, missing)
    if missing or any(obsolete(assets, stores)):
        with open(os.environ["GITHUB_OUTPUT"], "a") as output:
            print("publish=true", file=output)


def publish(repo, directory):
    stores = [
        Path(path).name for path in (directory / "paths").read_text().splitlines()
    ]
    for client, store in zip(CLIENTS, stores, strict=True):
        if not (match := STORE.fullmatch(store)) or match[1] != client:
            raise ValueError(f"Unexpected {client} store: {store}")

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
                "Nixcord Bun dependency cache",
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

    def upload(name):
        subprocess.run(
            ["gh", "release", "upload", TAG, "--repo", repo, directory / name],
            check=True,
        )

    if not uploaded(assets, ROOT):
        remove(ROOT)
        upload(ROOT)
    for store in stores:
        if complete(assets, store):
            continue
        nar, info = names(store)
        # An interrupted upload may have used different compression settings
        # Never pair an old archive with fresh metadata or advertise it early
        if not (directory / nar).is_file() or not (directory / info).is_file():
            raise ValueError(f"Missing prepared cache entry: {store}")
        remove(info)
        remove(nar)
        upload(nar)
        upload(info)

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
        os.environ["GITHUB_REPOSITORY"], Path(os.environ["RUNNER_TEMP"]) / "bun-deps"
    )
