#!/usr/bin/env -S uv run --python 3.14 --script
# /// script
# requires-python = "==3.14.*"
# dependencies = ["pyyaml==6.0.5"]
# ///

"""Carry usable upstream signing settings into the launcher's ad-hoc signature"""

import argparse
import plistlib
import re
import subprocess
from pathlib import Path
from tempfile import TemporaryDirectory
from typing import Final, NamedTuple

import yaml

type Entitlements = dict[str, object]


class SignatureSettings(NamedTuple):
    entitlements: Entitlements
    flags: tuple[str, ...]


USABLE_PREFIXES: Final = (
    "com.apple.security.cs.",
    "com.apple.security.device.",
)
IDENTITY_ENTITLEMENTS: Final = {
    "com.apple.application-identifier",
    "com.apple.developer.associated-domains",
    "com.apple.developer.team-identifier",
    "com.apple.developer.usernotifications.communication",
    "keychain-access-groups",
}
FLAGS_PATTERN: Final = re.compile(r"CodeSignatureFlags\(([^)]*)\)")
FLAG_ARGUMENTS: Final = {
    "HOST": "host",
    "FORCE_HARD": "hard",
    "FORCE_KILL": "kill",
    "FORCE_EXPIRATION": "expires",
    "LIBRARY_VALIDATION": "library",
    "RUNTIME": "runtime",
    "LINKER_SIGNED": "linker-signed",
}


def signing_metadata(rcodesign: str, executable: Path) -> SignatureSettings:
    output = subprocess.check_output(
        [rcodesign, "print-signature-info", "--config-file", "/dev/null", executable]
    )
    metadata: SignatureSettings | None = None
    for entry in yaml.safe_load(output):
        macho = entry.get("entity", {}).get("mach_o")
        if macho is None:
            continue
        signature = macho["signature"]
        flags_text = signature["code_directory"]["flags"]
        flags_match = FLAGS_PATTERN.fullmatch(flags_text)
        if flags_match is None:
            raise RuntimeError(f"cannot read code-signature flags from {executable}")
        names = [] if flags_match[1] == "0x0" else flags_match[1].split(" | ")
        unsupported_flags = set(names) - FLAG_ARGUMENTS.keys()
        if unsupported_flags:
            raise RuntimeError(
                f"review new upstream signature flags on {executable}: "
                f"{', '.join(sorted(unsupported_flags))}"
            )
        entitlements_lines = signature.get("entitlements_plist") or []
        if entitlements_lines:
            entitlements_xml = "\n".join(entitlements_lines)
            entitlements = plistlib.loads(entitlements_xml, fmt=plistlib.FMT_XML)
            if not isinstance(entitlements, dict):
                raise RuntimeError(
                    f"expected a dictionary of entitlements on {executable}"
                )
        else:
            entitlements = {}
        settings = SignatureSettings(
            entitlements, tuple(FLAG_ARGUMENTS[name] for name in names)
        )
        if metadata is not None and settings != metadata:
            raise RuntimeError(
                f"upstream signing settings differ by architecture: {executable}"
            )
        metadata = settings
    if metadata is None:
        raise RuntimeError(f"no architectures in {executable}")
    return metadata


def carry_entitlements(entitlements: Entitlements, executable: Path) -> Entitlements:
    usable = {
        key: value
        for key, value in entitlements.items()
        if key.startswith(USABLE_PREFIXES)
    }
    unknown = sorted(entitlements.keys() - usable.keys() - IDENTITY_ENTITLEMENTS)
    if unknown:
        raise RuntimeError(
            f"review new upstream entitlements on {executable}: {', '.join(unknown)}"
        )
    # Electron is ad-hoc signed while staged native modules keep their upstream
    # signatures, so the host must be able to load code across identities
    usable["com.apple.security.cs.disable-library-validation"] = True
    return usable


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("rcodesign")
    parser.add_argument("app", type=Path)
    parser.add_argument("binary_name")
    args = parser.parse_args()
    app, binary_name = args.app, args.binary_name

    sources: dict[str, tuple[str, str | None]] = {
        "main": (f"Contents/MacOS/{binary_name}.unwrapped", None),
    }
    for name, suffix in (
        ("helper", ""),
        ("gpu", " (GPU)"),
        ("plugin", " (Plugin)"),
        ("renderer", " (Renderer)"),
    ):
        helper = f"{binary_name} Helper{suffix}"
        bundle = f"Contents/Frameworks/{helper}.app"
        sources[name] = (f"{bundle}/Contents/MacOS/{helper}", bundle)

    with TemporaryDirectory() as directory:

        def settings(executable: Path, name: str) -> tuple[Path, tuple[str, ...]]:
            entitlements, flags = signing_metadata(args.rcodesign, executable)
            plist = Path(directory) / f"{name}.plist"
            with plist.open("wb") as file:
                plistlib.dump(carry_entitlements(entitlements, executable), file)
            return plist, flags

        sign = [args.rcodesign, "sign", "--config-file", "/dev/null"]
        command: list[str | Path] = [
            *sign,
            "--exclude",
            "Contents/Resources/modules/**",
        ]
        for name, (relative_executable, bundle) in sources.items():
            plist, flags = settings(app / relative_executable, name)
            if bundle:
                command.extend(("--entitlements-xml-file", f"{bundle}:{plist}"))
                scopes = (bundle,)
            else:
                command.extend(("--entitlements-xml-file", plist))
                command.extend(
                    ("--entitlements-xml-file", f"{relative_executable}:{plist}")
                )
                scopes = (relative_executable, f"Contents/MacOS/{binary_name}")
            for scope in scopes:
                for flag in flags:
                    command.extend(("--code-signature-flags", f"{scope}:{flag}"))

        # NDI runs in a separate hardened process and loads Nix codec dylibs
        ndi_tool = app / "Contents/Resources/modules/discord_ndi/discord_ndi"
        if ndi_tool.exists():
            plist, flags = settings(ndi_tool, "ndi")
            tool_command = [*sign, "--entitlements-xml-file", plist]
            for flag in flags:
                tool_command.extend(("--code-signature-flags", flag))
            subprocess.run([*tool_command, ndi_tool], check=True)

        # Seal the bundle after signing NDI, which changes a sealed resource
        subprocess.run([*command, app], check=True)


if __name__ == "__main__":
    main()
