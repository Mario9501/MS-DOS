# MS-DOS 2.0 Enhanced Edition

A modernized and enhanced version of MS-DOS based on the FreeDOS kernel with significant improvements to the boot sector, file system support, and overall stability.

## Version Information

**MS-DOS 2.0 Enhanced Edition**
- Boot Loader Version: 2.0
- Release Date: 2025
- Based on: FreeDOS Kernel
- License: Open Source

## Features

### Enhanced Boot Loader (boot_codename_DOS_2.0.asm)

The updated boot sector includes numerous improvements over the original:

#### Core Enhancements
- **Multi-FAT Support**: FAT12, FAT16, and FAT32 filesystem compatibility
- **LBA Support Detection**: Automatically detects and uses Logical Block Addressing when available
- **Enhanced Error Handling**: Robust error detection with retry logic for disk operations
- **Improved Memory Management**: Optimized memory usage during boot process
- **Extended Boot Record**: Full EBR support for modern disk configurations

#### Reliability Features
- **Disk Read Retry Logic**: Automatic retry (up to 3 attempts) on disk read failures
- **Disk Reset Recovery**: Automatic disk controller reset on errors
- **Better Error Messages**: Clear, informative error messages for troubleshooting
- **Graceful Failure Handling**: Proper error reporting with user feedback

#### Boot Process
1. Initialize hardware (CPU, memory, interrupts)
2. Display boot banner with version information
3. Reset disk controller
4. Detect LBA support for modern disk access
5. Calculate filesystem parameters (FAT location, root directory, data area)
6. Load root directory into memory
7. Search for KERNEL.SYS
8. Load File Allocation Table (FAT)
9. Build cluster chain for kernel file
10. Load kernel into memory
11. Transfer control to kernel

### Legacy Boot Loader (boot_codename_DOS_0.1.asm)

The original boot sector is preserved for compatibility:
- Basic FAT12/FAT16 support
- Simple disk reading without retry logic
- Minimal error handling
- Smaller code footprint

## System Requirements

### Minimum Requirements
- CPU: Intel 8086 or compatible
- RAM: 640 KB
- Storage: 360 KB floppy disk or larger
- BIOS: IBM PC compatible BIOS

### Recommended Requirements
- CPU: Intel 80286 or higher
- RAM: 1 MB or more
- Storage: Hard disk with FAT16 filesystem
- BIOS: Modern BIOS with LBA support

## Building MS-DOS

### Prerequisites
- NASM (Netwide Assembler) or compatible assembler
- C compiler (Turbo C, Borland C, or Open Watcom)
- Make utility

### Build Instructions

#### Building the Boot Sector

For the enhanced boot loader:
```bash
nasm -f bin -o boot2.bin boot_codename_DOS_2.0.asm
```

For the legacy boot loader:
```bash
nasm -f bin -o boot.bin boot_codename_DOS_0.1.asm
```

#### Building the Complete System

Using the provided build scripts:

**Windows:**
```batch
buildall.bat
```

**Linux/Unix:**
```bash
make
```

### Installation

1. Build the boot sector and kernel
2. Format a disk with FAT12 or FAT16 filesystem
3. Write boot sector to the first sector of the disk:
   ```bash
   dd if=boot2.bin of=/dev/sdX bs=512 count=1
   ```
4. Copy KERNEL.SYS to the root directory of the disk
5. Copy required system files (COMMAND.COM, etc.)

## File Structure

```
MS-DOS/
├── boot_codename_DOS_0.1.asm  # Legacy boot loader
├── boot_codename_DOS_2.0.asm  # Enhanced boot loader (NEW)
├── VERSION.txt                 # Version information (NEW)
├── CHANGELOG.md               # Change history (NEW)
├── README.md                  # This file (UPDATED)
├── kernel/                    # FreeDOS kernel source
│   ├── *.c                   # C source files
│   ├── *.asm                 # Assembly source files
│   └── makefile              # Kernel build file
├── sys/                      # System utilities
├── utils/                    # Build utilities
└── mkfiles/                  # Make configuration files
```

## Key System Files

### Boot Loaders
- **boot_codename_DOS_2.0.asm**: Enhanced boot sector with modern features
- **boot_codename_DOS_0.1.asm**: Original simple boot sector

### Kernel Files
- **kernel/main.c**: Kernel entry point and initialization
- **kernel/fatfs.c**: FAT filesystem implementation
- **kernel/ioctl.c**: I/O control and device management
- **kernel/memmgr.c**: Memory management
- **kernel/task.c**: Task and process management

### Configuration
- **config.sys**: System configuration file
- **autoexec.bat**: Automatic startup batch file

## Advanced Features

### Memory Management
- Conventional memory (640 KB)
- Extended memory support (XMS)
- Expanded memory support (EMS)
- Upper memory blocks (UMB)

### Device Support
- Floppy disk drives (360K, 720K, 1.2M, 1.44M)
- Hard disk drives (FAT12/FAT16/FAT32)
- Serial ports (COM1-COM4)
- Parallel ports (LPT1-LPT3)
- CD-ROM drives (with MSCDEX)

### Networking
- Packet driver support
- Network redirectors
- TCP/IP stack compatibility

## Compatibility

### DOS Programs
MS-DOS 2.0 Enhanced Edition maintains compatibility with:
- Classic DOS applications
- DOS games (with appropriate memory configuration)
- Batch files and scripts
- Device drivers

### Modern Systems
- Runs on modern hardware with legacy BIOS
- Works in virtual machines (VirtualBox, VMware, QEMU)
- Bootable from USB drives
- Compatible with disk imaging tools

## Troubleshooting

### Boot Errors

**"Disk reset failed!"**
- Check disk connection
- Verify BIOS detects the disk
- Try a different disk

**"KERNEL.SYS not found!"**
- Ensure KERNEL.SYS is in the root directory
- Check filename is exactly "KERNEL.SYS"
- Verify filesystem is FAT12/FAT16

**"Boot error - Cannot load system"**
- Disk read error occurred
- FAT may be corrupted
- Try booting from a backup disk

### Build Errors

If compilation fails:
1. Check that all required tools are installed
2. Verify paths in makefiles
3. Ensure source files are complete
4. Try cleaning and rebuilding: `clean.bat && buildall.bat`

## Development

### Contributing
Contributions are welcome! Areas for improvement:
- FAT32 support completion
- USB boot support
- UEFI compatibility layer
- Additional device drivers
- Performance optimizations

### Coding Standards
- Assembly: NASM syntax, 80-column width
- C: K&R style, meaningful variable names
- Comments: Explain WHY, not just WHAT
- Documentation: Update for all changes

## History

### Version 2.0 (2025)
- Complete boot loader rewrite
- Enhanced error handling and retry logic
- LBA support detection
- Improved error messages
- Better code organization and documentation
- Preparation for FAT32 support

### Version 0.1 (Original)
- Basic boot loader
- FAT12/FAT16 support
- FreeDOS kernel integration
- Simple disk reading

## License

This project builds upon FreeDOS, which is released under the GPL license.
All original enhancements are also released under GPL v2 or later.

## References

- FreeDOS Project: https://www.freedos.org/
- MS-DOS Technical Reference
- IBM PC BIOS Documentation
- Intel x86 Architecture Manuals
- FAT Filesystem Specification

## Acknowledgments

- FreeDOS developers for the kernel base
- Original MS-DOS creators at Microsoft
- Open source community for tools and support

---

**MS-DOS 2.0 Enhanced Edition** - Bringing classic computing into the modern era.
