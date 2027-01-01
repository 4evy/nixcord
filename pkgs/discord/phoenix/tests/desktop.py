#!/usr/bin/env -S uv run --python 3.14 --script
"""Check the Phoenix app bundle version and executable"""

import argparse
import os
import plistlib
from pathlib import Path

if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("contents", type=Path)
    parser.add_argument("expected_version")
    args = parser.parse_args()

    with (args.contents / "Info.plist").open("rb") as plist:
        info = plistlib.load(plist)
    version = info["CFBundleShortVersionString"]
    build = info["CFBundleVersion"]
    assert args.expected_version in (version, f"{version}.{build}"), (version, build)
    executable = args.contents / "MacOS" / info["CFBundleExecutable"]
    assert executable.is_file() and os.access(executable, os.X_OK), executable
