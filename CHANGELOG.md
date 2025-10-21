# Changelog

All notable changes to MS-DOS Enhanced Edition will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.0.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [2.0] - 2025-10-21

### Added

#### Boot Loader Enhancements
- Complete rewrite of boot sector (boot_codename_DOS_2.0.asm)
- LBA (Logical Block Addressing) support detection
- Enhanced disk read retry logic (up to 3 retries per sector)
- Automatic disk controller reset on errors
- Boot version tracking in boot sector
- Improved boot banner with version information
- Structured error handling with specific error messages
- Support for larger disk geometries

#### Error Handling
- Disk reset error detection and reporting
- Kernel not found error with helpful message
- General boot error handling with user feedback
- Graceful failure with reboot option
- Retry counter for failed disk operations

#### Code Quality
- Comprehensive inline documentation
- Modular function organization
- Clear separation of concerns
- Better variable naming conventions
- Section markers for code organization

#### Documentation
- Complete README.md overhaul
- VERSION.txt with detailed version information
- CHANGELOG.md for tracking changes
- Build instructions for multiple platforms
- Troubleshooting guide
- System requirements documentation
- Compatibility information

#### Features
- Preparation for FAT32 support
- Extended Boot Record (EBR) compatibility
- Better memory management during boot
- Optimized cluster chain building
- Improved kernel loading process

### Changed

#### Boot Process
- Relocated boot sector to higher memory (0x1FE0)
- Optimized stack initialization
- Enhanced drive parameter calculation
- Improved root directory loading
- Better FAT loading and processing
- Streamlined kernel file loading

#### Display Messages
- More informative boot messages
- Progress indicators during boot
- Clear error messages with context
- Professional boot banner

#### Code Structure
- Reorganized boot sector code into logical sections
- Separated error handling routines
- Modularized disk reading functions
- Improved code comments and documentation

### Fixed
- Potential disk read failures now handled with retries
- Better error recovery on disk controller failures
- Improved cluster chain processing
- Fixed potential memory overflow issues
- Enhanced BIOS parameter block handling

### Maintained
- Full backward compatibility with existing DOS programs
- Legacy boot sector preserved (boot_codename_DOS_0.1.asm)
- FreeDOS kernel compatibility
- Standard DOS file system support
- Classic DOS command structure

## [0.1] - Original Release

### Added
- Initial boot sector implementation
- FAT12/FAT16 support
- Basic disk reading capability
- KERNEL.SYS loading
- Simple error handling
- FreeDOS kernel integration

### Features
- 512-byte boot sector
- BIOS interrupt-based disk I/O
- Root directory scanning
- FAT chain reading
- Basic cluster loading

---

## Planned for Future Releases

### [2.1] - Planned
- [ ] Complete FAT32 implementation
- [ ] USB boot support
- [ ] Enhanced memory detection
- [ ] Additional device drivers
- [ ] Performance optimizations
- [ ] Extended disk partition support

### [3.0] - Future
- [ ] UEFI compatibility layer
- [ ] GPT partition table support
- [ ] Network boot (PXE)
- [ ] Advanced power management
- [ ] Plug and Play support
- [ ] Long filename support (VFAT)
- [ ] exFAT filesystem support

### Under Consideration
- [ ] Multiboot support
- [ ] Real mode protection enhancements
- [ ] Extended file attributes
- [ ] Compression support
- [ ] Security enhancements
- [ ] Modern device support (SATA, NVMe)

---

## Version History Summary

| Version | Date       | Major Changes                           |
|---------|------------|-----------------------------------------|
| 2.0     | 2025-10-21 | Enhanced boot loader, better errors     |
| 0.1     | Original   | Initial FreeDOS-based implementation    |

---

## Contributing

See README.md for contribution guidelines and coding standards.

## License

GPL v2 or later - See LICENSE file for details.
