#!/usr/bin/env -S uv run --python 3.14 --script
# /// script
# requires-python = "==3.14.*"
# dependencies = ["macholib==1.16.4", "pyyaml==6.0.5"]
# ///

"""Carry usable upstream signing settings into the patched host's ad-hoc signature"""

import argparse
import json
import mmap
import plistlib
import re
import subprocess
from pathlib import Path
from tempfile import TemporaryDirectory
from typing import Final, NamedTuple

import yaml
from macholib.mach_o import LC_SEGMENT_64
from macholib.MachO import MachO

type Entitlements = dict[str, object]

USABLE_PREFIXES: Final = (
    "com.apple.security.cs.",
    "com.apple.security.device.",
    "com.apple.security.network.",
)
IDENTITY_ENTITLEMENTS: Final = {
    "com.apple.application-identifier",
    "com.apple.developer.associated-domains",
    "com.apple.developer.team-identifier",
    "com.apple.developer.usernotifications.communication",
    "com.apple.security.application-groups",
    "keychain-access-groups",
}
# rcodesign prints the CodeSignatureFlags constants it reads but accepts only
# these spellings, one --code-signature-flags argument per flag
FLAG_ARGUMENTS: Final = {
    "HOST": "host",
    "FORCE_HARD": "hard",
    "FORCE_KILL": "kill",
    "FORCE_EXPIRATION": "expires",
    "LIBRARY_VALIDATION": "library",
    "RUNTIME": "runtime",
    "LINKER_SIGNED": "linker-signed",
}
FLAGS_PATTERN: Final = re.compile(r"CodeSignatureFlags\(([^)]*)\)")
KRISP_JOURNAL = b"discord-krisp-host-check-"
# Rust stores these adjacent literals without NUL terminators. The diagnostic
# and length-prefixed journal name bound the requirement, not its certificate
# values or the order and number of its certificate clauses
KRISP_REQUIREMENT = re.compile(
    rb"can't make a URL of the app bundle"
    rb"(anchor +apple(?: +generic)?"
    rb"(?: +and +certificate +(?:leaf|root|[0-9]+)\[[\w.]+\]"
    rb'(?: +exists| *= *"[^"\\\x00-\x1f]*"))+)'
    + re.escape(bytes([len(KRISP_JOURNAL)]) + KRISP_JOURNAL)
)


class SignatureSettings(NamedTuple):
    entitlements: Entitlements
    flags: tuple[str, ...]


def flag_arguments(flags_text: str, executable: Path) -> tuple[str, ...]:
    """Translate the flags rcodesign reports into the ones it accepts"""
    match = FLAGS_PATTERN.fullmatch(flags_text)
    if match is None:
        raise SystemExit(f"cannot read code-signature flags from {executable}")
    # rcodesign prints an empty mask as 0x0
    names = [] if match[1] == "0x0" else match[1].split(" | ")
    unsupported_flags = sorted(set(names) - FLAG_ARGUMENTS.keys())
    if unsupported_flags:
        raise SystemExit(
            f"review new upstream signature flags on {executable}: "
            f"{', '.join(unsupported_flags)}"
        )
    return tuple(FLAG_ARGUMENTS[name] for name in names)


def signature_settings(rcodesign: str, executable: Path) -> SignatureSettings:
    """Read the settings every architecture of `executable` is signed with"""
    output = subprocess.check_output(
        [rcodesign, "print-signature-info", "--config-file", "/dev/null", executable]
    )
    settings: SignatureSettings | None = None
    for entity in yaml.safe_load(output):
        macho = entity.get("entity", {}).get("mach_o")
        if macho is None:
            continue
        signature = macho["signature"]
        entitlements_lines = signature.get("entitlements_plist") or []
        if entitlements_lines:
            entitlements_xml = "\n".join(entitlements_lines)
            entitlements = plistlib.loads(entitlements_xml, fmt=plistlib.FMT_XML)
            if not isinstance(entitlements, dict):
                raise SystemExit(
                    f"expected a dictionary of entitlements on {executable}"
                )
        else:
            entitlements = {}
        current = SignatureSettings(
            entitlements,
            flag_arguments(signature["code_directory"]["flags"], executable),
        )
        if settings is not None and current != settings:
            raise SystemExit(
                f"upstream signing settings differ by architecture: {executable}"
            )
        settings = current
    if settings is None:
        raise SystemExit(f"no architectures in {executable}")
    return settings


def carry_entitlements(entitlements: Entitlements, executable: Path) -> Entitlements:
    usable = {
        key: value
        for key, value in entitlements.items()
        if key.startswith(USABLE_PREFIXES)
    }
    unknown = sorted(entitlements.keys() - usable.keys() - IDENTITY_ENTITLEMENTS)
    if unknown:
        raise SystemExit(
            f"review new upstream entitlements on {executable}: {', '.join(unknown)}"
        )
    # The host keeps loading Discord-signed libraries, so it must load code
    # across identities
    usable["com.apple.security.cs.disable-library-validation"] = True
    return usable


def krisp_requirement_spans(binary: Path) -> tuple[tuple[int, int], ...]:
    """Find one Krisp requirement per slice, outside executable code"""
    with (
        binary.open("rb") as file,
        mmap.mmap(file.fileno(), 0, access=mmap.ACCESS_READ) as image,
    ):
        # Skip parsing and loading Mach-O sections for unrelated binaries
        if image.find(KRISP_JOURNAL) < 0:
            return ()

        marker_found = False
        slices = []
        for header in MachO(binary, allow_unknown_load_commands=True).headers:
            spans = []
            for command, _, sections in header.commands:
                if command.cmd != LC_SEGMENT_64:
                    continue
                for section in sections:
                    section_name = (
                        section.segname.rstrip(b"\0"),
                        section.sectname.rstrip(b"\0"),
                    )
                    if section_name != (b"__TEXT", b"__const"):
                        continue
                    start = header.offset + section.offset
                    end = start + section.size
                    if image.find(KRISP_JOURNAL, start, end) < 0:
                        continue
                    marker_found = True
                    spans.extend(
                        match.span(1)
                        for match in KRISP_REQUIREMENT.finditer(image, start, end)
                    )
            slices.append(spans)

    if not marker_found:
        return ()
    if any(len(spans) != 1 for spans in slices):
        raise SystemExit(f"expected one Krisp requirement per slice in {binary}")
    return tuple(span for (span,) in slices)


def patch_krisp_requirement(app: Path, executable: Path) -> Path:
    """Make Krisp validate the locally signed Phoenix bundle"""
    # Only scan the main executable and direct dylibs. Changing code in a
    # nested framework or helper would also require re-signing that bundle
    binaries = (
        executable,
        *(
            dylib
            for dylib in app.glob("Contents/*/*.dylib")
            if dylib.is_file() and not dylib.is_symlink()
        ),
    )
    targets = [
        (binary, spans)
        for binary in binaries
        if (spans := krisp_requirement_spans(binary))
    ]
    if len(targets) != 1:
        raise SystemExit(f"expected one Krisp binary in {app}, found {len(targets)}")
    binary, spans = targets[0]

    with (app / "Contents/Info.plist").open("rb") as plist:
        identifier = json.dumps(plistlib.load(plist)["CFBundleIdentifier"])
    requirement = f"identifier {identifier}".encode()
    if any(len(requirement) > end - start for start, end in spans):
        raise SystemExit(f"Krisp signing requirement is too long: {identifier}")
    # Rust stores the string with its original length, not a NUL terminator
    with binary.open("r+b") as file, mmap.mmap(file.fileno(), 0) as image:
        for start, end in spans:
            image[start:end] = requirement.ljust(end - start)
    return binary


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("rcodesign", help="path to the rcodesign binary")
    parser.add_argument("app", type=Path, help="bundle holding the patched host")
    parser.add_argument(
        "executable", type=Path, help="host executable inside the bundle"
    )
    parser.add_argument(
        "--allow-jit",
        action="store_true",
        help="allow native plugin runtime JIT mappings",
    )
    arguments = parser.parse_args()

    executable = arguments.executable
    entitlements, flags = signature_settings(arguments.rcodesign, executable)
    usable = carry_entitlements(entitlements, executable)
    if arguments.allow_jit:
        # Both runtimes use MAP_JIT for native arm64 hooks
        usable["com.apple.security.cs.allow-jit"] = True

    krisp_binary = patch_krisp_requirement(arguments.app, executable)
    sign = [arguments.rcodesign, "sign", "--config-file", "/dev/null"]
    if krisp_binary != executable:
        subprocess.run([*sign, krisp_binary], check=True)

    with TemporaryDirectory() as directory:
        plist = Path(directory) / "main.plist"
        plist.write_bytes(plistlib.dumps(usable))
        # Seal existing nested signatures, including Clips and ONNX under
        # Contents/MacOS/modules, instead of re-signing them ad hoc
        command = [*sign, "--exclude", "**", "--entitlements-xml-file", plist]
        for flag in flags:
            command += ["--code-signature-flags", flag]
        subprocess.run([*command, arguments.app], check=True)


if __name__ == "__main__":
    main()
