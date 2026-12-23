use std::io::{Seek, SeekFrom, Write};
use std::{env, fs};

use phoenix_sigs::file::{BinaryFile, Machine};
use phoenix_sigs::index::{Index, Isa};
use phoenix_sigs::locate::build_expiry;

fn main() -> Result<(), Box<dyn std::error::Error>> {
    let path = env::args()
        .nth(1)
        .ok_or("usage: phoenix-patch-expiry HOST")?;
    let bytes = fs::read(&path)?;
    // Mach-O offsets are relative to a slice, so accept only thin images
    let binary = match bytes.get(..4) {
        Some(b"\x7fELF" | b"\xcf\xfa\xed\xfe") => {
            BinaryFile::parse(&path, &bytes)?
        }
        _ => {
            return Err(
                "expected a Linux ELF or a thin macOS Mach-O host".into()
            );
        }
    };
    let isa = match binary.machine() {
        Machine::X86_64 => Isa::X86_64 { win64: false },
        Machine::Aarch64 => Isa::Aarch64,
        Machine::Arm => return Err("expected a 64-bit Phoenix host".into()),
    };
    let image = binary.image();
    let states = build_expiry::state(&Index::new(image, isa))?;
    let file_offset = |addr| match &binary {
        BinaryFile::Elf(elf) => elf.file_offset(addr),
        BinaryFile::MachO(macho) => macho.file_offset(addr),
        BinaryFile::Pe(_) => None,
    };
    let mut host = fs::OpenOptions::new().write(true).open(path)?;
    // The enforcement check and the UI status can have different return ABIs
    for found in states {
        let tail = image
            .read(found.tail, found.len)
            .ok_or("unmapped expiry tail")?;
        let offset = file_offset(found.state).ok_or("unbacked expiry state")?;
        if file_offset(found.state + tail.len() - 1)
            != Some(offset + tail.len() - 1)
        {
            return Err("expiry state is not contiguous in the file".into());
        }
        host.seek(SeekFrom::Start(offset as u64))?;
        host.write_all(tail)?;
        println!("Disabled Phoenix build expiry at file offset {offset:#x}");
    }
    Ok(())
}
