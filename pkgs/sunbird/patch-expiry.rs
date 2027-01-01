use std::io::{Seek, SeekFrom, Write};
use std::{env, fs};

use phoenix_sigs::file::{BinaryFile, Machine};
use phoenix_sigs::index::{Index, Isa};
use phoenix_sigs::locate::build_expiry;

fn main() -> Result<(), Box<dyn std::error::Error>> {
    let mut args = env::args_os().skip(1);
    let [Some(path), None] = std::array::from_fn(|_| args.next()) else {
        return Err("usage: phoenix-patch-expiry HOST".into());
    };
    let bytes = fs::read(&path)?;
    // Mach-O offsets are relative to a slice, so accept only thin images
    let label = path.to_string_lossy();
    let binary = match bytes.get(..4) {
        Some(b"\x7fELF" | b"\xcf\xfa\xed\xfe") => {
            BinaryFile::parse(&label, &bytes)?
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
    if states.is_empty() {
        return Err("no Phoenix build expiry states found".into());
    }
    let file_offset = |addr| match &binary {
        BinaryFile::Elf(elf) => elf.file_offset(addr),
        BinaryFile::MachO(macho) => macho.file_offset(addr),
        BinaryFile::Pe(_) => None,
    };
    // Validate every patch before writing so a later failure cannot leave a
    // half-patched host binary on disk
    let mut patches = Vec::with_capacity(states.len());
    for found in states {
        let tail = image
            .read(found.tail, found.len)
            .ok_or("unmapped expiry tail")?;
        if tail.is_empty() {
            return Err("empty expiry tail".into());
        }
        let offset = file_offset(found.state).ok_or("unbacked expiry state")?;
        let last_delta = tail.len() - 1;
        let last_vaddr = found
            .state
            .checked_add(last_delta)
            .ok_or("expiry state address overflow")?;
        let last_offset = offset
            .checked_add(last_delta)
            .ok_or("expiry file offset overflow")?;
        if last_offset >= bytes.len() {
            return Err("expiry state extends past end of file".into());
        }
        if file_offset(last_vaddr) != Some(last_offset) {
            return Err("expiry state is not contiguous in the file".into());
        }
        patches.push((offset, tail.to_vec()));
    }
    let mut host = fs::OpenOptions::new().write(true).open(&path)?;
    // The enforcement check and the UI status can have different return ABIs
    for (offset, tail) in patches {
        host.seek(SeekFrom::Start(offset as u64))?;
        host.write_all(&tail)?;
        println!("Disabled Phoenix build expiry at file offset {offset:#x}");
    }
    Ok(())
}
