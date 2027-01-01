#!/usr/bin/env -S uv run --python 3.14 --script
# /// script
# requires-python = "==3.14.*"
# dependencies = ["pyelftools==0.33"]
# ///

"""Give Phoenix's library probe a Nix search directory"""

import argparse
import os
from mmap import mmap
from pathlib import Path
from struct import Struct
from struct import error as StructError
from typing import Final

from elftools.common.exceptions import ELFError
from elftools.elf.constants import SH_FLAGS
from elftools.elf.elffile import ELFFile
from elftools.elf.enums import ENUM_RELOC_TYPE_AARCH64, ENUM_RELOC_TYPE_x64
from elftools.elf.relocation import RelocationSection
from elftools.elf.sections import Section

RELATIVE: Final = {
    "EM_X86_64": ENUM_RELOC_TYPE_x64["R_X86_64_RELATIVE"],
    "EM_AARCH64": ENUM_RELOC_TYPE_AARCH64["R_AARCH64_RELATIVE"],
}
SECTION_TYPES: Final = {
    ".rodata": "SHT_PROGBITS",
    ".dynstr": "SHT_STRTAB",
    ".rela.dyn": "SHT_RELA",
}
LIB: Final = b"/lib64"
USR_LIB: Final = b"/usr/lib64"
WORD: Final = Struct("<Q")
RELA_INFO_ADDEND: Final = Struct("<Qq")
RUST_STR: Final = Struct("<QQ")
PROBE_SIZE: Final = 2 * RUST_STR.size


def mapped_offset(elf: ELFFile, address: int, size: int) -> int:
    offsets = elf.address_offsets(address, size)
    offset = next(offsets, None)
    if (
        offset is None
        or next(offsets, None) is not None
        or offset + size > elf.stream_len
    ):
        raise ValueError(f"Expected a unique file mapping at {address:#x}")
    return offset


def probe_sections(elf: ELFFile) -> dict[str, Section]:
    sections: dict[str, Section] = {}
    for section in elf.iter_sections():
        name = section.name
        if name not in SECTION_TYPES:
            continue
        if name in sections:
            raise ValueError(f"Duplicate {name} section")
        if (
            section["sh_type"] != SECTION_TYPES[name]
            or section.compressed
            or not section["sh_flags"] & SH_FLAGS.SHF_ALLOC
            or mapped_offset(elf, section["sh_addr"], section["sh_size"])
            != section["sh_offset"]
        ):
            raise ValueError(f"Invalid {name} section")
        sections[name] = section
    if missing := SECTION_TYPES.keys() - sections.keys():
        raise ValueError(f"Missing ELF sections: {', '.join(sorted(missing))}")
    return sections


def unique_offset(image: mmap, section: Section, needle: bytes) -> int:
    start = section["sh_offset"]
    end = start + section["sh_size"]
    pos = image.find(needle, start, end)
    if pos < 0 or image.find(needle, pos + 1, end) >= 0:
        raise ValueError(f"Expected a unique {needle!r} in {section.name}")
    return pos - start


def patch(elf: ELFFile, image: mmap, directory: bytes) -> None:
    machine: str | int = elf["e_machine"]
    if elf.elfclass != 64 or not elf.little_endian or machine not in RELATIVE:
        raise ValueError(f"Unsupported Phoenix ELF architecture: {machine}")
    if not directory.startswith(b"/") or b":" in directory or b"\0" in directory:
        raise ValueError("Expected a single absolute library directory")

    sections = probe_sections(elf)
    rodata = sections[".rodata"]
    dynstr = sections[".dynstr"]
    relocs = sections[".rela.dyn"]
    if (
        not isinstance(relocs, RelocationSection)
        or relocs["sh_size"] % relocs.entry_size
    ):
        raise ValueError("Invalid Phoenix RELA table")

    # patchelf appends the directory to a possibly colon-separated runpath
    path = unique_offset(image, dynstr, directory + b"\0")
    if not path or image[dynstr["sh_offset"] + path - 1] not in b"\0:":
        raise ValueError("Expected the final Phoenix runpath entry")
    new = dynstr["sh_addr"] + path
    old = rodata["sh_addr"] + unique_offset(image, rodata, LIB + USR_LIB)

    # Search the mapped table in C instead of decoding every relocation.
    # The loader reads the RELA addend, not the on-disk pointer slot
    relative = RELATIVE[machine]
    info = unique_offset(image, relocs, RELA_INFO_ADDEND.pack(relative, old))
    index, field = divmod(info, relocs.entry_size)
    if field != WORD.size or index + 1 >= relocs.num_relocations():
        raise ValueError("Invalid Phoenix /lib64 relocation position")
    slot: int = relocs.get_relocation(index)["r_offset"]
    following = relocs.get_relocation(index + 1)
    if (
        following["r_offset"] != slot + RUST_STR.size
        or following["r_info"] != relative
        or following["r_addend"] != old + len(LIB)
    ):
        raise ValueError("Unexpected Phoenix library probe relocations")

    # Rust stores adjacent (pointer, length) pairs. Redirect only /lib64,
    # leaving /usr/lib64 and the shared LD_LIBRARY_PATH literal untouched
    offset = mapped_offset(elf, slot, PROBE_SIZE)
    _, first = RUST_STR.unpack_from(image, offset)
    _, second = RUST_STR.unpack_from(image, offset + RUST_STR.size)
    if (first, second) != (len(LIB), len(USR_LIB)):
        raise ValueError("Unexpected Phoenix library probe lengths")
    for section in sections.values():
        start = section["sh_offset"]
        if offset < start + section["sh_size"] and start < offset + PROBE_SIZE:
            raise ValueError(f"Phoenix probe overlaps {section.name}")

    addend = relocs["sh_offset"] + info + WORD.size
    image[addend : addend + WORD.size] = new.to_bytes(WORD.size, "little", signed=True)
    WORD.pack_into(image, offset + WORD.size, len(directory))


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("host", type=Path)
    parser.add_argument("directory", type=os.fsencode)
    args = parser.parse_args()
    try:
        with args.host.open("r+b") as host, mmap(host.fileno(), 0) as image:
            patch(ELFFile(host), image, args.directory)
    except (ELFError, OSError, OverflowError, StructError, ValueError) as exc:
        parser.error(f"{args.host}: {exc}")
