#!/usr/bin/env -S uv run --python 3.14 --script
# /// script
# requires-python = "==3.14.*"
# dependencies = []
# ///

"""Validate candidate pins and select the affected native builds."""

import argparse
import json
import os
import re
import subprocess
from pathlib import Path


LEGACY = "pkgs/discord/sources/sources.json"
TOOLS = "pkgs/discord/patching/default.nix"
PHOENIX = "pkgs/discord/phoenix/sources.json"
PATCHED = "pkgs/discord/phoenix/patched-sources.json"
PATCHER = "pkgs/discord/phoenix/patcher.json"
UPDATE_PATHS = {"discord": (LEGACY, TOOLS, PHOENIX), "phoenix-patched": (PATCHED, PATCHER)}
CHANNELS = ("stable", "ptb", "canary", "development")
RUNNERS = {
    "x86_64-linux": "ubuntu-26.04",
    "aarch64-linux": "ubuntu-26.04-arm",
    "aarch64-darwin": "macos-26",
}
LEGACY_PLATFORM = {"x86_64-linux": "linux", "aarch64-darwin": "osx"}
PHOENIX_CHANNELS = {
    system: ("development",) if system == "aarch64-linux" else CHANNELS
    for system in RUNNERS
}
HASH = re.compile(r"sha256(?:-[A-Za-z0-9+/]{43}=|:[0-9a-fA-F]{64})")


def previous(path):
    return subprocess.check_output(["git", "show", f"HEAD:{path}"], text=True)


def sources(path):
    return json.loads(previous(path)), json.loads(Path(path).read_text())


def valid_download(source):
    return source["url"].startswith("https://") and HASH.fullmatch(source["hash"])


def validate_sources(path, pins, keys):
    if pins.keys() != keys:
        raise ValueError(f"{path}: expected {sorted(keys)}, got {sorted(pins)}")
    for key, source in pins.items():
        valid = isinstance(source["version"], str) and source["version"]
        if path == LEGACY:
            valid = (
                valid
                and source["kind"] == "distro"
                and valid_download(source["distro"])
                and source["modules"]
                and all(
                    type(module["version"]) in (int, float) and valid_download(module)
                    for module in source["modules"].values()
                )
            )
        else:
            valid = valid and valid_download(source)
        if not valid:
            raise ValueError(f"{path}: invalid source for {key}")


def build_matrix(kind):
    patched = kind == "phoenix-patched"
    path = PATCHED if patched else PHOENIX
    old, new = sources(path)
    validate_sources(
        path,
        new,
        {f"{system}-{branch}" for system, branches in PHOENIX_CHANNELS.items()
         for branch in branches},
    )
    if patched:
        old_patcher, patcher = sources(PATCHER)
        if not (
            re.fullmatch(r"[0-9a-f]{40}", patcher["rev"])
            and HASH.fullmatch(patcher["hash"])
        ):
            raise ValueError(f"{PATCHER}: invalid patcher pin")
        patcher_changed = old_patcher != patcher
    else:
        old_legacy, legacy = sources(LEGACY)
        validate_sources(
            LEGACY,
            legacy,
            {f"{platform}-{branch}" for platform in LEGACY_PLATFORM.values()
             for branch in CHANNELS},
        )
        tools_changed = previous(TOOLS) != Path(TOOLS).read_text()

    include = []
    for system, runner in RUNNERS.items():
        targets = []
        if not patched and system in LEGACY_PLATFORM:
            for branch in CHANNELS:
                key = f"{LEGACY_PLATFORM[system]}-{branch}"
                if tools_changed or old_legacy.get(key) != legacy[key]:
                    targets.append("discord" if branch == "stable" else f"discord-{branch}")
        for branch in PHOENIX_CHANNELS[system]:
            key = f"{system}-{branch}"
            if old.get(key) != new[key] or (patched and patcher_changed):
                package = f"discord-phoenix-{branch}"
                if patched:
                    package += "-patched"
                targets.append(f"{package}.tests.desktop")
        if targets:
            packages = [f".#packages.{system}.{target}" for target in targets]
            if patched and system.endswith("-linux"):
                packages.append(f".#checks.{system}.discord-phoenix-patched-launch")
            include.append(
                {"system": system, "runner": runner, "packages": " ".join(packages)}
            )
    return {"include": include}


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("kind", choices=UPDATE_PATHS)
    parser.add_argument("--paths", action="store_true", help="Print the candidate file allowlist")
    args = parser.parse_args()
    paths = UPDATE_PATHS[args.kind]
    if args.paths:
        print(*paths, sep="\n")
        return
    matrix = build_matrix(args.kind)
    changed = bool(matrix["include"])
    with open(os.environ["GITHUB_OUTPUT"], "a") as output:
        print(f"changed={str(changed).lower()}", file=output)
        print(f"matrix={json.dumps(matrix)}", file=output)
        print("paths<<EOF", *paths, "EOF", sep="\n", file=output)
    if not changed:
        print("::notice::Sources match pinned versions; skipping builds")


if __name__ == "__main__":
    main()
