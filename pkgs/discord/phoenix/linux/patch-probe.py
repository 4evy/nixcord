"""Give Phoenix's library probe a Nix search directory"""

import mmap
import os
import struct
import sys

from elftools.elf.elffile import ELFFile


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
    relative = {"EM_X86_64": 8, "EM_AARCH64": 1027}[elf["e_machine"]]
    # The loader writes the pointer from the RELA addend, not the on-disk
    # pointer slot. Match the next relocation too, not just a string address
    start = relocs["sh_offset"]
    end = start + relocs["sh_size"]
    pos = image.find(struct.pack("<QQ", relative, old), start, end)
    if pos < 0 or (pos - start) % relocs["sh_entsize"] != 8:
        raise SystemExit("Missing Phoenix /lib64 relocation")
    (slot,) = struct.unpack_from("<Q", image, pos - 8)
    (offset,) = elf.address_offsets(slot, 32)
    following = struct.unpack_from("<QQQ", image, pos + 16)
    lengths = struct.unpack_from("<Q8xQ", image, offset + 8)
    if following != (slot + 16, relative, old + 6) or lengths != (6, 10):
        raise SystemExit("Unexpected Phoenix library probe directory layout")
    struct.pack_into("<Q", image, pos + 8, new)
    struct.pack_into("<Q", image, offset + 8, len(directory))


with open(sys.argv[1], "r+b") as host, mmap.mmap(host.fileno(), 0) as image:
    patch(image, os.fsencode(sys.argv[2]))
