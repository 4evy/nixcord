#!/usr/bin/env -S uv run --python 3.14 --script
# /// script
# requires-python = "==3.14.*"
# dependencies = ["msgspec==0.23.0"]
# ///

"""Stage redistributable runtime closures and publish them after CI passes."""

import argparse
import hashlib
import os
import re
import subprocess
from collections.abc import Iterable
from concurrent.futures import ThreadPoolExecutor
from configparser import UNNAMED_SECTION, ConfigParser
from http import HTTPStatus
from operator import itemgetter
from pathlib import Path
from tempfile import TemporaryDirectory
from typing import Final, NotRequired, TypedDict
from urllib.error import HTTPError
from urllib.request import urlopen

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

SYSTEMS: Final = ("x86_64-linux", "aarch64-linux", "aarch64-darwin")
# Do not cache Discord Electron, Phoenix, or outputs containing their payloads
TARGETS: Final = (
    "discord-patch-tools.updater",
    "discord-patch-tools.launcher",
    "discord-patch-tools.krisp.index",
    "discord-patch-tools.krisp.voice",
    "equicord",
    "equicord.webExtension",
    "equicord-phoenix",
    "generate",
    "goofcord",
    "moonlight",
    "openasar",
    "sunbird",
    "sunbird.expiryPatcher",
    "vencord",
    "vencord.webExtension",
)
STORE_PATH: Final = re.compile(rf"/nix/store/({STORE_HASH})-[A-Za-z0-9+._?=-]+")
ARCHIVE: Final = re.compile(rf"pkg-({STORE_HASH}){re.escape(SUFFIX)}")
GENERATION: Final = re.compile(r"packages-[0-9a-f]{64}\.json")
KEEP: Final = 3
FETCH_TIMEOUT: Final = 30
FETCH_WORKERS: Final = 16
FETCH_BUFFER: Final = 2 * FETCH_WORKERS
ASSET_SIZE_LIMIT: Final = 2**31
ASSET_COUNT_LIMIT: Final = 1000
PATHS_MANIFEST: Final = "paths.json"


class StoreEntry(TypedDict):
    references: list[str]
    signatures: NotRequired[list[str]]


def names(path: str) -> tuple[str, str]:
    match = STORE_PATH.fullmatch(path)
    if not match:
        raise ValueError(f"Invalid cache store path: {path}")
    digest = match[1]
    return f"pkg-{digest}{SUFFIX}", f"{digest}.narinfo"


def fetch(url: str) -> bytes:
    with urlopen(url, timeout=FETCH_TIMEOUT) as response:
        return response.read()


def release_url(repo: str) -> str:
    return f"https://github.com/{repo}/releases/download/{TAG}"


def export(directory: Path, roots: bytes, published: set[str]) -> None:
    closure = msgspec.json.decode(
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
        ),
        type=dict[str, StoreEntry],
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

        def seed(path: str) -> None:
            _, info = names(path)
            base = (
                release_url(os.environ["GITHUB_REPOSITORY"])
                if path in cached
                else "https://cache.nixos.org"
            )
            (cache / info).write_bytes(fetch(f"{base}/{info}"))

        def probe(path: str) -> str | None:
            try:
                seed(path)
            except HTTPError as error:
                if error.code == HTTPStatus.NOT_FOUND:
                    return path
                raise
            return None

        with ThreadPoolExecutor(max_workers=FETCH_WORKERS) as pool:
            candidates = closure.keys() - upstream - cached
            probes = pool.map(probe, candidates, buffersize=FETCH_BUFFER)
            paths = {path for path in probes if path is not None}
            # Non-recursive copy needs metadata only for direct external references
            references = {ref for path in paths for ref in closure[path]["references"]}
            for _ in pool.map(seed, references - candidates, buffersize=FETCH_BUFFER):
                pass
        if paths:
            subprocess.run(
                [
                    "nix",
                    "copy",
                    "--no-recursive",
                    "--to",
                    cache.as_uri() + CACHE_OPTIONS,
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
    (directory / PATHS_MANIFEST).write_bytes(
        msgspec.json.encode(sorted(paths | cached)) + b"\n"
    )
    print(f"Package cache: reused {len(cached)}, staged {len(paths)}")


def build(directory: Path, system: str) -> None:
    prefix = f".#packages.{system}"
    available = msgspec.json.decode(
        subprocess.check_output(
            ["nix", "eval", "--json", prefix, "--apply", "builtins.attrNames"]
        ),
        type=set[str],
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
    snapshot = directory.parent / "nix-deps" / UPLOADED_MANIFEST
    published = (
        msgspec.json.decode(snapshot.read_bytes(), type=set[str])
        if snapshot.exists()
        else set()
    )
    export(directory, roots, published)


def collect(artifacts: Path) -> dict[str, Path]:
    sources: dict[str, Path] = {}
    for system in SYSTEMS:
        directory = artifacts / f"nix-packages-{system}"
        manifest = (directory / PATHS_MANIFEST).read_bytes()
        for path in msgspec.json.decode(manifest, type=list[str]):
            sources.setdefault(path, directory)
    return sources


def prune(repo: str, assets: Assets, current: str, paths: Iterable[str]) -> None:
    base = release_url(repo)
    history = sorted(
        (
            asset
            for name, asset in assets.items()
            if name != current and GENERATION.fullmatch(name) and uploaded(assets, name)
        ),
        key=itemgetter("created_at", "id"),
        reverse=True,
    )
    live = {name for path in paths for name in names(path)}
    for asset in history[: KEEP - 1]:
        live.update(
            name
            for path in msgspec.json.decode(
                fetch(f"{base}/{asset['name']}"), type=list[str]
            )
            for name in names(path)
        )
    for asset in history[KEEP - 1 :]:
        remove(repo, assets, asset["name"])
    for archive in assets:
        if (match := ARCHIVE.fullmatch(archive)) and archive not in live:
            remove(repo, assets, f"{match[1]}.narinfo")
            remove(repo, assets, archive)


def publish(
    repo: str, artifacts: Path, cache: Path, key: Path, public_key: str
) -> None:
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
    manifest = msgspec.json.encode(paths)
    current = f"packages-{hashlib.sha256(manifest).hexdigest()}.json"
    assets = release(repo)
    if not assets or not uploaded(assets, ROOT):
        raise ValueError("Publish the dependency cache before the package cache")
    pending: list[str] = []
    archives: list[str] = []
    metadata: list[str] = []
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
        archives.append(nar)
        metadata.append(info)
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
    if any((cache / name).stat().st_size >= ASSET_SIZE_LIMIT for name in archives):
        raise ValueError(
            "A package archive exceeds the GitHub release asset size limit"
        )
    new = {current, *archives, *metadata} - assets.keys()
    if len(assets) + len(new) > ASSET_COUNT_LIMIT:
        raise ValueError(
            "Package publication would exceed the GitHub release asset limit"
        )
    # Repair interrupted pairs before replacing either file; expose metadata last
    for batch in (metadata, archives):
        for name in batch:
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
    parser = argparse.ArgumentParser(description=__doc__, suggest_on_error=True)
    commands = parser.add_subparsers(dest="command", required=True)
    commands.add_parser("build", suggest_on_error=True).add_argument(
        "system", choices=SYSTEMS
    )
    commands.add_parser("publish").add_argument("key", type=Path)
    args = parser.parse_args()
    temp = Path(os.environ["RUNNER_TEMP"])
    if args.command == "build":
        build(temp / f"nix-packages-{args.system}", args.system)
    else:
        config = ConfigParser(allow_unnamed_section=True, interpolation=None)
        with Path("nix/cache.conf").open() as file:
            config.read_file(file)
        public_key = config[UNNAMED_SECTION]["extra-trusted-public-keys"]
        with TemporaryDirectory(dir=temp) as work:
            publish(
                os.environ["GITHUB_REPOSITORY"],
                temp / "nix-packages",
                Path(work),
                args.key,
                public_key,
            )
