#!/usr/bin/env -S uv run --python 3.14 --script
# /// script
# requires-python = "==3.14.*"
# dependencies = []
# ///

"""Encode validated JavaScript and Wasm files in Sunbird's bundle format."""

import base64
import json
import re
import subprocess
import sys
from contextlib import suppress
from pathlib import Path

WASM_COMPONENT_HEADER = b"\0asm\x0d\0\x01\0"


def javascript(data: bytes) -> str:
    source = data.decode("utf-8-sig")
    head = source.lstrip()
    if not head or "\0" in source:
        raise ValueError("expected a nonempty JavaScript plugin")
    # Match Sunbird's installer: a download may be a web page or an API reply
    if head.startswith("<"):
        raise ValueError("expected JavaScript, got markup")
    if head.startswith(("[", "{")):
        with suppress(json.JSONDecodeError):
            json.loads(head)
            raise ValueError("expected JavaScript, got JSON")
    # Match Sunbird's function-body parser without executing the plugin
    subprocess.run(
        ["qjs", "--std", "-e", 'new Function("phoenix", std.in.readAsString());'],
        input=data,
        check=True,
    )
    return source


def wasm(path: Path, data: bytes) -> str:
    if not data.startswith(WASM_COMPONENT_HEADER):
        raise ValueError("expected a WebAssembly component")
    subprocess.run(["wasm-tools", "validate", "--features", "all", path], check=True)
    # The SDK writes the manifest inside a core module nested in the component
    sections = subprocess.check_output(["wasm-tools", "objdump", path])
    manifest = re.search(
        rb'^ *custom "sunbird:manifest" *\| *(0x[\da-f]+) *- *(0x[\da-f]+)',
        sections,
        re.MULTILINE,
    )
    if not manifest:
        raise ValueError("missing Sunbird plugin manifest")
    start, end = (int(offset, 16) for offset in manifest.groups())
    if not isinstance(json.loads(data[start:end]), dict):
        raise TypeError("expected a Sunbird manifest object")
    return base64.b64encode(data).decode("ascii")


def main() -> None:
    bundle = {}
    for name, file in json.load(sys.stdin).items():
        path = Path(file).absolute()
        try:
            data = path.read_bytes()
            # Fetchers can discard extensions, so recognize Wasm by its magic
            if data.startswith(b"\0asm") or path.suffix.lower() == ".wasm":
                bundle[f"{name}.wasm"] = wasm(path, data)
            else:
                bundle[name] = javascript(data)
        except (OSError, TypeError, ValueError, subprocess.CalledProcessError) as error:
            sys.exit(f"sunbird: {name} ({path}): {error}")
    json.dump(bundle, sys.stdout, separators=(",", ":"))


if __name__ == "__main__":
    main()
