#!/usr/bin/env -S uv run --python 3.14 --script
# /// script
# requires-python = "==3.14.*"
# dependencies = ["pyelftools==0.33"]
# ///

"""Give Phoenix's library probe a Nix search directory"""

import argparse
import mmap
import os
import struct
from pathlib import Path

from elftools.elf.elffile import ELFFile
from elftools.elf.enums import ENUM_RELOC_TYPE_AARCH64, ENUM_RELOC_TYPE_x64

RELATIVE = {
    "EM_X86_64": ENUM_RELOC_TYPE_x64["R_X86_64_RELATIVE"],
    "EM_AARCH64": ENUM_RELOC_TYPE_AARCH64["R_AARCH64_RELATIVE"],
}


def address(image: mmap.mmap, section, needle: bytes) -> int:
    start = section["sh_offset"]
    end = start + section["sh_size"]
    pos = image.find(needle, start, end)
    if pos < 0 or image.find(needle, pos + 1, end) >= 0:
        raise SystemExit(f"Expected a unique {needle!r} in {section.name}")
    return section["sh_addr"] + pos - start


def patch(image: mmap.mmap, directory: bytes) -> None:
    elf = ELFFile(image)
    # Rust stores the fallback directories as adjacent (pointer, length)
    # pairs. Only redirect /lib64, leaving the shared LD_LIBRARY_PATH literal
    # and its unrelated uses in process spawning untouched
    old = address(image, elf.get_section_by_name(".rodata"), b"/lib64/usr/lib64")
    new = address(image, elf.get_section_by_name(".dynstr"), directory + b"\0")
    relocs = elf.get_section_by_name(".rela.dyn")
    relative = RELATIVE[elf["e_machine"]]
    # The loader writes the pointer from the RELA addend, not the on-disk
    # pointer slot. Match the next relocation too, not just a string address
    start = relocs["sh_offset"]
    end = start + relocs["sh_size"]
    pos = image.find(struct.pack("<QQ", relative, old), start, end)
    index, field = divmod(pos - start, relocs["sh_entsize"])
    if pos < 0 or field != 8 or index + 1 >= relocs.num_relocations():
        raise SystemExit("Missing Phoenix /lib64 relocation")
    slot = relocs.get_relocation(index)["r_offset"]
    (offset,) = elf.address_offsets(slot, 32)
    following = relocs.get_relocation(index + 1)
    if (
        following["r_offset"] != slot + 16
        or following["r_info"] != relative
        or following["r_addend"] != old + 6
        or struct.unpack_from("<Q8xQ", image, offset + 8) != (6, 10)
    ):
        raise SystemExit("Unexpected Phoenix library probe directory layout")
    struct.pack_into("<Q", image, pos + 8, new)
    struct.pack_into("<Q", image, offset + 8, len(directory))


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("host", type=Path)
    parser.add_argument("directory", type=os.fsencode)
    args = parser.parse_args()
    with args.host.open("r+b") as host, mmap.mmap(host.fileno(), 0) as image:
        patch(image, args.directory)
