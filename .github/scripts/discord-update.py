#!/usr/bin/env -S uv run --python 3.14 --script
# /// script
# requires-python = "==3.14.*"
# dependencies = ["msgspec==0.23.0"]
# ///

"""Validate candidate pins and select the affected native builds."""

import argparse
import json
import os
import subprocess
from collections.abc import Iterable
from itertools import product
from pathlib import Path
from typing import Annotated, Final, Literal, TypedDict

import msgspec

type Kind = Literal["discord", "phoenix-patched"]
type Pins = dict[str, object]

LEGACY: Final = "pkgs/discord/sources/sources.json"
TOOLS: Final = "pkgs/discord/patching/default.nix"
PHOENIX: Final = "pkgs/discord/phoenix/sources.json"
PATCHED: Final = "pkgs/discord/phoenix/patched-sources.json"
PATCHER: Final = "pkgs/discord/phoenix/patcher.json"
UPDATE_PATHS: Final[dict[Kind, tuple[str, ...]]] = {
    "discord": (LEGACY, TOOLS, PHOENIX),
    "phoenix-patched": (PATCHED, PATCHER),
}
CHANNELS: Final = ("stable", "ptb", "canary", "development")
RUNNERS: Final = {
    "x86_64-linux": "ubuntu-26.04",
    "aarch64-linux": "ubuntu-26.04-arm",
    "aarch64-darwin": "macos-15",
}
LEGACY_PLATFORM: Final = {"x86_64-linux": "linux", "aarch64-darwin": "osx"}

type Hash = Annotated[
    str, msgspec.Meta(pattern=r"^sha256(?:-[A-Za-z0-9+/]{43}=|:[0-9a-fA-F]{64})\z")
]
type Version = Annotated[str, msgspec.Meta(min_length=1)]


class Download(TypedDict):
    url: Annotated[str, msgspec.Meta(pattern=r"^https://")]
    hash: Hash


class Phoenix(Download):
    version: Version


class Module(Download):
    version: int | float


class Legacy(TypedDict):
    kind: Literal["distro"]
    version: Version
    distro: Download
    modules: Annotated[dict[str, Module], msgspec.Meta(min_length=1)]


class Patcher(TypedDict):
    rev: Annotated[str, msgspec.Meta(pattern=r"^[0-9a-f]{40}\z")]
    hash: Hash


class Build(TypedDict):
    system: str
    runner: str
    packages: str


class Matrix(TypedDict):
    include: list[Build]


def previous(path: str) -> str:
    return subprocess.check_output(["git", "show", f"HEAD:{path}"], text=True)


def sources[T](path: str, schema: type[T]) -> tuple[Pins, Pins]:
    # TypedDict conversion drops unknown fields. Compare the original records
    # so a change outside the required schema still triggers a rebuild
    try:
        pins = msgspec.json.decode(Path(path).read_bytes(), type=Pins)
        msgspec.convert(pins, type=schema)
        return msgspec.json.decode(previous(path), type=Pins), pins
    except msgspec.DecodeError as error:
        raise ValueError(f"{path}: {error}") from error


def changed_sources[T](
    path: str, schema: type[dict[str, T]], platforms: Iterable[str], *, rebuild: bool
) -> set[str]:
    old, new = sources(path, schema)
    allowed = {
        f"{platform}-{branch}" for platform, branch in product(platforms, CHANNELS)
    }
    # Phoenix can gain channels independently on each platform
    required = allowed if path == LEGACY else old.keys()
    if missing := required - new.keys():
        raise ValueError(f"{path}: missing sources {sorted(missing)}")
    if unknown := new.keys() - allowed:
        raise ValueError(f"{path}: unknown sources {sorted(unknown)}")
    return {key for key in new if rebuild or old.get(key) != new[key]}


def build_matrix(kind: Kind) -> Matrix:
    patched = kind == "phoenix-patched"
    legacy: set[str] = set()
    patcher_changed = False
    if patched:
        old_patcher, patcher = sources(PATCHER, Patcher)
        patcher_changed = old_patcher != patcher
    else:
        legacy = changed_sources(
            LEGACY,
            dict[str, Legacy],
            LEGACY_PLATFORM.values(),
            rebuild=previous(TOOLS) != Path(TOOLS).read_text(),
        )
    phoenix = changed_sources(
        PATCHED if patched else PHOENIX,
        dict[str, Phoenix],
        RUNNERS,
        rebuild=patcher_changed,
    )

    suffix = "-patched" if patched else ""
    include: list[Build] = []
    for system, runner in RUNNERS.items():
        targets: list[str] = []
        if platform := LEGACY_PLATFORM.get(system):
            targets.extend(
                "discord" if branch == "stable" else f"discord-{branch}"
                for branch in CHANNELS
                if f"{platform}-{branch}" in legacy
            )
        targets.extend(
            f"discord-phoenix-{branch}{suffix}.tests.desktop"
            for branch in CHANNELS
            if f"{system}-{branch}" in phoenix
        )
        if targets:
            packages = [f".#packages.{system}.{target}" for target in targets]
            if patched and system.endswith("-linux"):
                packages.append(f".#checks.{system}.discord-phoenix-patched-launch")
            include.append(
                {"system": system, "runner": runner, "packages": " ".join(packages)}
            )
    return {"include": include}


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__, suggest_on_error=True)
    parser.add_argument("kind", choices=UPDATE_PATHS)
    parser.add_argument(
        "--paths", action="store_true", help="Print the candidate file allowlist"
    )
    args = parser.parse_args()
    paths = UPDATE_PATHS[args.kind]
    if args.paths:
        print(*paths, sep="\n")
        return
    matrix = build_matrix(args.kind)
    changed = bool(matrix["include"])
    with open(os.environ["GITHUB_OUTPUT"], "a") as output:
        print(f"changed={json.dumps(changed)}", file=output)
        print(f"matrix={json.dumps(matrix)}", file=output)
        print("paths<<EOF", *paths, "EOF", sep="\n", file=output)
    if not changed:
        print("::notice::Sources match pinned versions; skipping builds")


if __name__ == "__main__":
    main()
