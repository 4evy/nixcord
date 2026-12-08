#!/usr/bin/env python3.14
"""Carry usable upstream signing settings into the patched host's ad-hoc signature"""

import argparse
import plistlib
import re
import subprocess
from pathlib import Path
from tempfile import TemporaryDirectory
from typing import Any, NamedTuple

import yaml

USABLE_PREFIXES = (
    "com.apple.security.cs.",
    "com.apple.security.device.",
    "com.apple.security.network.",
)
IDENTITY_ENTITLEMENTS = {
    "com.apple.application-identifier",
    "com.apple.developer.associated-domains",
    "com.apple.developer.team-identifier",
    "com.apple.developer.usernotifications.communication",
    "com.apple.security.application-groups",
    "keychain-access-groups",
}
# rcodesign prints the CodeSignatureFlags constants it reads but accepts only
# these spellings, one --code-signature-flags argument per flag
FLAG_ARGUMENTS = {
    "HOST": "host",
    "FORCE_HARD": "hard",
    "FORCE_KILL": "kill",
    "FORCE_EXPIRATION": "expires",
    "LIBRARY_VALIDATION": "library",
    "RUNTIME": "runtime",
    "LINKER_SIGNED": "linker-signed",
}
FLAGS_PATTERN = re.compile(r"CodeSignatureFlags\(([^)]*)\)")


class SignatureSettings(NamedTuple):
    entitlements: dict[str, Any]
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
        [rcodesign, "print-signature-info", executable], text=True
    )
    settings = []
    for entity in yaml.safe_load(output):
        macho = entity.get("entity", {}).get("mach_o")
        if macho is None:
            continue
        signature = macho["signature"]
        entitlements_xml = "\n".join(signature["entitlements_plist"])
        settings.append(
            SignatureSettings(
                plistlib.loads(entitlements_xml),
                flag_arguments(signature["code_directory"]["flags"], executable),
            )
        )
    if not settings:
        raise SystemExit(f"no architectures in {executable}")
    if any(other != settings[0] for other in settings[1:]):
        raise SystemExit(
            f"upstream signing settings differ by architecture: {executable}"
        )
    return settings[0]


def carry_entitlements(
    entitlements: dict[str, Any], executable: Path
) -> dict[str, Any]:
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


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("rcodesign", help="path to the rcodesign binary")
    parser.add_argument("app", type=Path, help="bundle holding the patched host")
    parser.add_argument("executable", type=Path, help="host executable inside the bundle")
    arguments = parser.parse_args()

    executable = arguments.executable
    entitlements, flags = signature_settings(arguments.rcodesign, executable)

    with TemporaryDirectory() as directory:
        plist = Path(directory) / "main.plist"
        plist.write_bytes(plistlib.dumps(carry_entitlements(entitlements, executable)))
        # Only the patched host needs a new signature
        command = [
            arguments.rcodesign,
            "sign",
            "--config-file",
            "/dev/null",
            "--exclude",
            "Contents/Frameworks/**",
            "--exclude",
            "Contents/Helpers/**",
            "--entitlements-xml-file",
            plist,
        ]
        for flag in flags:
            command += ["--code-signature-flags", flag]
        subprocess.run([*command, arguments.app], check=True)


if __name__ == "__main__":
    main()
