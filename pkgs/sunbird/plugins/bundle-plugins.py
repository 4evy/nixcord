#!/usr/bin/env -S uv run --python 3.14 --script
# /// script
# requires-python = "==3.14.*"
# dependencies = ["msgspec==0.23.0"]
# ///

"""Encode validated JavaScript and Wasm files in Sunbird's bundle format."""

import base64
import json
import re
import subprocess
import sys
from pathlib import Path
from typing import Final, Never, TypedDict

import msgspec

PLUGIN_NAME: Final = re.compile(r"[A-Za-z0-9_-]{1,64}")
WASM_SUFFIX: Final = ".wasm"
WASM_MAGIC: Final = b"\0asm"
WASM_COMPONENT_HEADER: Final = WASM_MAGIC + b"\x0d\0\x01\0"
VALIDATE_WASM: Final = ("wasm-tools", "validate", "--features", "all")
DUMP_SECTIONS: Final = ("wasm-tools", "objdump")
MANIFEST_SECTION: Final = re.compile(
    rb'^ *custom "sunbird:manifest" *\| *(0x[\da-f]+) *- *(0x[\da-f]+) *\|',
    re.MULTILINE,
)
# Match Sunbird's function-body parser without executing the plugin
CHECK_JAVASCRIPT: Final = (
    "qjs",
    "--std",
    "-e",
    'new Function("phoenix", std.in.readAsString());',
)


# Sunbird accepts partial manifests and ignores extension fields
Manifest = TypedDict(
    "Manifest",
    {
        "id": str | None,
        "description": str | None,
        "version": str | None,
        "author": str | None,
        "min-sunbird": str | None,
        "min-discord": str | None,
        "enabled": bool | None,
        "restart": bool | None,
        "platform": str | list[str] | None,
    },
    total=False,
)


def plugin_files(pairs: list[tuple[str, object]]) -> dict[str, Path]:
    """Decode the name-to-path object before JSON can discard duplicate keys."""
    files: dict[str, Path] = {}
    for name, file in pairs:
        if not PLUGIN_NAME.fullmatch(name):
            raise ValueError(f"invalid plugin name {name!r}")
        if name in files:
            raise ValueError(f"duplicate plugin name {name!r}")
        if not isinstance(file, str) or not file or "\0" in file:
            raise ValueError(f"{name}: expected a nonempty file path")
        files[name] = Path(file).absolute()
    return files


def invalid_number(token: str) -> Never:
    # Python's JSON decoder accepts NaN and infinities, unlike Sunbird
    raise ValueError(f"invalid JSON number {token}")


def javascript(data: bytes) -> str:
    source = data.decode("utf-8-sig")
    head = source.lstrip("\ufeff").lstrip()
    if not head or "\0" in source:
        raise ValueError("expected a nonempty JavaScript plugin")
    # Match Sunbird's installer: a download may be a web page or an API reply
    if head.startswith("<"):
        raise ValueError("expected JavaScript, got markup")
    if head.startswith(("[", "{")):
        try:
            json.loads(head, parse_int=str, parse_constant=invalid_number)
        except ValueError:
            pass
        else:
            raise ValueError("expected JavaScript, got JSON")
    subprocess.run(CHECK_JAVASCRIPT, input=source.encode("utf-8"), check=True)
    return source


def wasm(data: bytes) -> str:
    if not data.startswith(WASM_COMPONENT_HEADER):
        raise ValueError("expected a WebAssembly component")
    subprocess.run(VALIDATE_WASM, input=data, check=True)
    # The SDK writes the manifest inside a core module nested in the component
    sections = subprocess.check_output(DUMP_SECTIONS, input=data)
    manifests = list(MANIFEST_SECTION.finditer(sections))
    if len(manifests) != 1:
        raise ValueError(
            f"expected one Sunbird plugin manifest, found {len(manifests)}"
        )
    start, end = (int(offset, 16) for offset in manifests[0].groups())
    if not (0 <= start <= end <= len(data)):
        raise ValueError("Sunbird plugin manifest section offsets out of bounds")
    msgspec.json.decode(memoryview(data)[start:end], type=Manifest)
    return base64.standard_b64encode(data).decode("ascii")


def encode_plugin(name: str, path: Path) -> tuple[str, str]:
    try:
        data = path.read_bytes()
        # Fetchers can discard extensions, so recognize Wasm by its magic
        if data.startswith(WASM_MAGIC) or path.suffix.lower() == WASM_SUFFIX:
            return name + WASM_SUFFIX, wasm(data)
        return name, javascript(data)
    except (
        OSError,
        ValueError,
        RecursionError,
        msgspec.DecodeError,
        subprocess.CalledProcessError,
    ) as exc:
        raise ValueError(f"{name} ({path}): {exc}") from exc


def main() -> None:
    try:
        files: object = json.load(sys.stdin, object_pairs_hook=plugin_files)
        if not isinstance(files, dict):
            raise TypeError("expected a JSON object mapping plugin names to paths")
        bundle = dict(encode_plugin(name, path) for name, path in files.items())
    except (OSError, TypeError, ValueError, RecursionError) as error:
        sys.exit(f"sunbird: {error}")
    json.dump(bundle, sys.stdout, separators=(",", ":"))


if __name__ == "__main__":
    main()
