#!/usr/bin/env -S uv run --python 3.14 --script
# /// script
# requires-python = "==3.14.*"
# dependencies = []
# ///

"""Stage redistributable runtime closures and publish them after CI passes."""

import argparse
import hashlib
import json
import os
import re
import subprocess
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path
from tempfile import TemporaryDirectory
from urllib.error import HTTPError
from urllib.request import urlopen

from release_cache import (
    ROOT,
    SUFFIX,
    TAG,
    flatten,
    main_head,
    narinfo,
    release,
    remove,
    upload,
    uploaded,
)

SYSTEMS = ("x86_64-linux", "aarch64-linux", "aarch64-darwin")
# Do not cache Discord Electron, Phoenix, or outputs containing their payloads
TARGETS = (
    "discord-patch-tools.updater",
    "discord-patch-tools.launcher",
    "discord-patch-tools.krisp.index",
    "discord-patch-tools.krisp.voice",
    "equicord",
    "equicord.webExtension",
    "equicord-phoenix",
    "goofcord",
    "moonlight",
    "openasar",
    "sunbird",
    "sunbird.expiryPatcher",
    "vencord",
    "vencord.webExtension",
)
STORE_HASH = r"[0-9abcdfghijklmnpqrsvwxyz]{32}"
STORE_PATH = re.compile(rf"/nix/store/({STORE_HASH})-[A-Za-z0-9+._?=-]+")
ARCHIVE = re.compile(rf"pkg-({STORE_HASH}){re.escape(SUFFIX)}")
GENERATION = re.compile(r"packages-[0-9a-f]{64}\.json")
KEEP = 3


def names(path):
    match = STORE_PATH.fullmatch(path)
    if not match:
        raise ValueError(f"Invalid cache store path: {path}")
    digest = match[1]
    return f"pkg-{digest}{SUFFIX}", f"{digest}.narinfo"


def fetch(url):
    with urlopen(url, timeout=30) as response:
        return response.read()


def release_url(repo):
    return f"https://github.com/{repo}/releases/download/{TAG}"


def export(directory, roots, published):
    closure = json.loads(
        subprocess.check_output(
            [
                "nix",
                "path-info",
                "--recursive",
                "--json",
                "--json-format",
                "1",
                "--stdin",
            ],
            input=roots,
        )
    )
    directory.mkdir()
    cached = {
        path for path in closure if all(name in published for name in names(path))
    }
    # Avoid probing the entire nixpkgs closure for paths Nix already verified
    upstream = {
        path
        for path, entry in closure.items()
        if any(
            sig.startswith("cache.nixos.org-1:") for sig in entry.get("signatures", ())
        )
    }
    with TemporaryDirectory(dir=directory) as work:
        cache = Path(work)

        def seed(path):
            _, info = names(path)
            base = (
                release_url(os.environ["GITHUB_REPOSITORY"])
                if path in cached
                else "https://cache.nixos.org"
            )
            (cache / info).write_bytes(fetch(f"{base}/{info}"))

        def probe(path):
            try:
                seed(path)
            except HTTPError as error:
                if error.code == 404:
                    return path
                raise

        with ThreadPoolExecutor(max_workers=16) as pool:
            candidates = closure.keys() - upstream - cached
            paths = {p for p in pool.map(probe, candidates, buffersize=32) if p}
            # Non-recursive copy needs metadata only for direct external references
            references = {ref for path in paths for ref in closure[path]["references"]}
            for _ in pool.map(seed, references - candidates, buffersize=32):
                pass
        if paths:
            subprocess.run(
                [
                    "nix",
                    "copy",
                    "--no-recursive",
                    "--to",
                    f"{cache.as_uri()}?compression=zstd&compression-level=3",
                    "--stdin",
                ],
                input="\n".join(paths),
                text=True,
                check=True,
            )
        for path in paths:
            nar, info = names(path)
            flatten(cache, directory, nar, info, narinfo(cache, info))
    # Retain hits in the generation even though only misses cross jobs
    (directory / "paths.json").write_text(json.dumps(sorted(paths | cached)) + "\n")
    print(f"Package cache: reused {len(cached)}, staged {len(paths)}")


def build(directory, system):
    prefix = f".#packages.{system}"
    available = json.loads(
        subprocess.check_output(
            ["nix", "eval", "--json", prefix, "--apply", "builtins.attrNames"]
        )
    )
    roots = subprocess.check_output(
        [
            "nix",
            *(
                ["--max-jobs", "1", "--cores", "2"]
                if system.endswith("-darwin")
                else []
            ),
            "build",
            "--option",
            "allow-import-from-derivation",
            "false",
            "--no-link",
            "--print-out-paths",
            *(
                f"{prefix}.{target}"
                for target in TARGETS
                if target.partition(".")[0] in available
            ),
        ]
    )
    snapshot = directory.parent / "nix-deps" / "uploaded.json"
    published = set(json.loads(snapshot.read_text())) if snapshot.exists() else set()
    export(directory, roots, published)


def collect(artifacts):
    sources = {}
    for system in SYSTEMS:
        directory = artifacts / f"nix-packages-{system}"
        for path in json.loads((directory / "paths.json").read_text()):
            sources.setdefault(path, directory)
    return sources


def prune(repo, assets, current, paths):
    base = release_url(repo)
    history = sorted(
        (
            asset
            for name, asset in assets.items()
            if name != current and GENERATION.fullmatch(name) and uploaded(assets, name)
        ),
        key=lambda asset: (asset["created_at"], asset["id"]),
        reverse=True,
    )
    live = {name for path in paths for name in names(path)}
    for asset in history[: KEEP - 1]:
        live.update(
            name
            for path in json.loads(fetch(f"{base}/{asset['name']}"))
            for name in names(path)
        )
    for asset in history[KEEP - 1 :]:
        remove(repo, assets, asset["name"])
    for archive in assets:
        if (match := ARCHIVE.fullmatch(archive)) and archive not in live:
            remove(repo, assets, f"{match[1]}.narinfo")
            remove(repo, assets, archive)


def publish(repo, artifacts, cache, key, public_key):
    if main_head(repo) != os.environ["GITHUB_SHA"]:
        print("Skipping package publication for a superseded revision")
        return
    actual_key = (
        subprocess.check_output(
            ["nix", "key", "convert-secret-to-public"], input=key.read_bytes()
        )
        .decode()
        .strip()
    )
    if actual_key != public_key:
        raise ValueError("NIX_CACHE_SIGNING_KEY does not match nix/cache.conf")
    sources = collect(artifacts)
    paths = sorted(sources)
    manifest = json.dumps(paths, separators=(",", ":")).encode()
    current = f"packages-{hashlib.sha256(manifest).hexdigest()}.json"
    assets = release(repo)
    if not assets or not uploaded(assets, ROOT):
        raise ValueError("Publish the dependency cache before the package cache")
    pending = []
    for path in paths:
        nar, info = names(path)
        if uploaded(assets, nar) and uploaded(assets, info):
            continue
        if info in assets and nar not in assets:
            raise ValueError(
                f"Package narinfo conflicts with another cache entry: {info}"
            )
        # A release hit can disappear between preparation and publication
        # Fail before any mutation rather than prune an incomplete generation
        for name in (nar, info):
            source = sources[path] / name
            if not source.is_file():
                raise ValueError(f"Missing prepared cache entry: {name}")
            (cache / name).hardlink_to(source)
        pending.append(path)
    if pending:
        (cache / ROOT).write_text("StoreDir: /nix/store\n")
        store = cache.as_uri()
        stdin = "\n".join(pending)
        subprocess.run(
            ["nix", "store", "sign", "--store", store, "--key-file", key, "--stdin"],
            input=stdin,
            text=True,
            check=True,
        )
        subprocess.run(
            [
                "nix",
                "store",
                "verify",
                "--store",
                store,
                "--no-contents",
                "--sigs-needed",
                "1",
                "--option",
                "trusted-public-keys",
                public_key,
                "--stdin",
            ],
            input=stdin,
            text=True,
            check=True,
        )
    archives = [names(path)[0] for path in pending]
    metadata = [names(path)[1] for path in pending]
    if any((cache / name).stat().st_size >= 2**31 for name in archives):
        raise ValueError(
            "A package archive exceeds the GitHub release asset size limit"
        )
    new = set(archives + metadata + [current]) - assets.keys()
    if len(assets) + len(new) > 1000:
        raise ValueError(
            "Package publication would exceed the GitHub release asset limit"
        )
    # Repair interrupted pairs before replacing either file; expose metadata last
    for name in metadata + archives:
        remove(repo, assets, name)
    upload(repo, (cache / name for name in archives))
    upload(repo, (cache / name for name in metadata))
    if not uploaded(assets, current):
        remove(repo, assets, current)
        (cache / current).write_bytes(manifest)
        upload(repo, [cache / current])
    assets = release(repo)
    if (
        not assets
        or not uploaded(assets, current)
        or not all(uploaded(assets, name) for path in paths for name in names(path))
    ):
        raise RuntimeError("Incomplete package publication; skipping eviction")
    prune(repo, assets, current, paths)
    print(f"Package cache: published {len(pending)} of {len(paths)} non-upstream paths")


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    commands = parser.add_subparsers(dest="command", required=True)
    commands.add_parser("build").add_argument("system", choices=SYSTEMS)
    commands.add_parser("publish").add_argument("key", type=Path)
    args = parser.parse_args()
    temp = Path(os.environ["RUNNER_TEMP"])
    if args.command == "build":
        build(temp / f"nix-packages-{args.system}", args.system)
    else:
        public_key = next(
            line.partition("=")[2].strip()
            for line in Path("nix/cache.conf").read_text().splitlines()
            if line.startswith("extra-trusted-public-keys =")
        )
        with TemporaryDirectory(dir=temp) as work:
            publish(
                os.environ["GITHUB_REPOSITORY"],
                temp / "nix-packages",
                Path(work),
                args.key,
                public_key,
            )
