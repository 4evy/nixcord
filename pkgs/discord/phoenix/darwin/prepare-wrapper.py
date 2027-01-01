#!/usr/bin/env -S uv run --python 3.14 --script
"""Prepare launch environment arguments for the Phoenix wrapper"""

import argparse
import plistlib
from pathlib import Path


def prepare_wrapper(
    plist: Path, wrapper_args: Path, runtime_env: tuple[str, str] | None
) -> str:
    with plist.open("rb") as source:
        info = plistlib.load(source)
    with wrapper_args.open("wb") as args:
        for key, value in info.get("LSEnvironment", {}).items():
            args.write(
                b"--set-default\0" + key.encode() + b"\0" + value.encode() + b"\0"
            )
        if runtime_env is not None:
            key, value = runtime_env
            info.setdefault("LSEnvironment", {})[key] = value
            with plist.open("wb") as destination:
                plistlib.dump(info, destination, sort_keys=False)
            args.write(b"--set\0" + key.encode() + b"\0" + value.encode() + b"\0")
    return info["CFBundleExecutable"]


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("plist", type=Path)
    parser.add_argument("wrapper_args", type=Path)
    parser.add_argument("runtime_env", nargs="*", metavar="ENV")
    args = parser.parse_args()
    runtime_env = None
    if args.runtime_env:
        if len(args.runtime_env) != 2:
            parser.error("ENV must be a key and a value")
        key, value = args.runtime_env
        runtime_env = (key, value)
    print(prepare_wrapper(args.plist, args.wrapper_args, runtime_env))
