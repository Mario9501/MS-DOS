# MS-DOS 2.0 Enhanced Edition - Installation Guide

Complete installation instructions for MS-DOS 2.0 Enhanced Edition.

## Table of Contents

1. [Quick Start](#quick-start)
2. [Building from Source](#building-from-source)
3. [Installation Methods](#installation-methods)
4. [Virtual Machine Setup](#virtual-machine-setup)
5. [Real Hardware Installation](#real-hardware-installation)
6. [Post-Installation Configuration](#post-installation-configuration)
7. [Troubleshooting](#troubleshooting)

---

## Quick Start

### What You Need

- NASM assembler (for building boot sector)
- C compiler: Turbo C, Borland C, or Open Watcom (for kernel)
- Either:
  - A virtual machine (VirtualBox, VMware, QEMU)
  - A physical computer with BIOS
  - A USB drive or floppy disk

### Fastest Path to Running MS-DOS 2.0

1. Build the boot sector
2. Create a bootable disk image
3. Boot from the image

---

## Building from Source

### Prerequisites

#### Linux/Unix/macOS

```bash
# Install NASM
# Ubuntu/Debian
sudo apt-get install nasm

# Fedora/RHEL
sudo dnf install nasm

# Arch Linux
sudo pacman -S nasm

# macOS
brew install nasm
```

#### Windows

Download and install NASM from: https://www.nasm.us/

Add NASM to your PATH environment variable.

### Build Boot Sector

#### Linux/Unix/macOS

```bash
cd /path/to/MS-DOS
chmod +x build_boot.sh
./build_boot.sh
```

#### Windows

```batch
cd C:\path\to\MS-DOS
BUILD_BOOT.BAT
```

### Build Kernel

```bash
cd kernel
make
```

For Windows with Turbo C:
```batch
cd kernel
make -f makefile
```

---

## Installation Methods

### Method 1: Floppy Disk (Classic Method)

#### Requirements
- 1.44 MB floppy disk
- Floppy disk drive

#### Steps

1. **Format the floppy disk with FAT12:**

   Linux:
   ```bash
   sudo mkfs.fat -F 12 /dev/fd0
   ```

   Windows:
   ```batch
   format A: /F:1.44
   ```

2. **Write boot sector:**

   Linux:
   ```bash
   sudo dd if=BOOT2F12.BIN of=/dev/fd0 bs=512 count=1
   ```

   Windows:
   ```batch
   REM Use a disk imaging tool like RawWrite or Win32DiskImager
   ```

3. **Mount and copy system files:**

   Linux:
   ```bash
   sudo mount /dev/fd0 /mnt/floppy
   sudo cp kernel/kernel.sys /mnt/floppy/KERNEL.SYS
   sudo cp command.com /mnt/floppy/
   sudo umount /mnt/floppy
   ```

   Windows:
   ```batch
   copy kernel\kernel.sys A:\KERNEL.SYS
   copy command.com A:\
   ```

4. **Boot from floppy disk**

### Method 2: USB Drive (Modern Method)

#### Requirements
- USB flash drive (256 MB or larger)
- Computer with USB boot support in BIOS

#### Steps

1. **Identify USB device:**

   Linux:
   ```bash
   lsblk
   # Look for your USB drive, e.g., /dev/sdb
   ```

   **WARNING:** Double-check the device name! Wrong device = data loss!

2. **Format USB drive with FAT16:**

   Linux:
   ```bash
   sudo umount /dev/sdX*  # Unmount all partitions
   sudo mkfs.fat -F 16 /dev/sdX
   ```

3. **Write boot sector:**

   Linux:
   ```bash
   sudo dd if=BOOT2.BIN of=/dev/sdX bs=512 count=1
   ```

4. **Mount and copy files:**

   Linux:
   ```bash
   sudo mount /dev/sdX /mnt/usb
   sudo cp kernel/kernel.sys /mnt/usb/KERNEL.SYS
   sudo cp command.com /mnt/usb/
   sudo umount /mnt/usb
   ```

5. **Configure BIOS to boot from USB**

### Method 3: Hard Disk Partition

#### Requirements
- Dedicated partition for MS-DOS (at least 100 MB)
- Backup of important data

#### Steps

1. **Create FAT16 partition:**

   Use fdisk or gparted to create a primary partition

2. **Format partition:**

   ```bash
   sudo mkfs.fat -F 16 /dev/sdXN
   ```

3. **Install boot sector:**

   ```bash
   sudo dd if=BOOT2.BIN of=/dev/sdXN bs=512 count=1
   ```

4. **Copy system files:**

   ```bash
   sudo mount /dev/sdXN /mnt/dos
   sudo cp kernel/kernel.sys /mnt/dos/KERNEL.SYS
   sudo cp command.com /mnt/dos/
   sudo mkdir /mnt/dos/DOS
   # Copy additional DOS utilities to /mnt/dos/DOS/
   sudo umount /mnt/dos
   ```

5. **Update bootloader (GRUB example):**

   Add to /etc/grub.d/40_custom:
   ```
   menuentry "MS-DOS 2.0" {
       set root=(hd0,N)
       chainloader +1
   }
   ```

   Then:
   ```bash
   sudo update-grub
   ```

---

## Virtual Machine Setup

### VirtualBox

#### Create VM

1. Open VirtualBox
2. Click "New"
3. Settings:
   - Name: MS-DOS 2.0
   - Type: Other
   - Version: DOS
   - Memory: 64 MB (minimum), 128 MB (recommended)
   - Hard disk: Create new, VDI, 512 MB

#### Configure VM

1. Settings → System
   - Enable floppy disk
   - Boot order: Floppy, Hard Disk
   - Chipset: PIIX3

2. Settings → Storage
   - Add floppy controller
   - Add IDE controller with hard disk

#### Install MS-DOS

**Option A: Floppy Boot**
1. Create floppy image:
   ```bash
   dd if=/dev/zero of=msdos20.img bs=1024 count=1440
   mkfs.fat -F 12 msdos20.img
   dd if=BOOT2F12.BIN of=msdos20.img bs=512 count=1 conv=notrunc
   ```

2. Mount image and copy files:
   ```bash
   sudo mount -o loop msdos20.img /mnt/floppy
   sudo cp kernel/kernel.sys /mnt/floppy/KERNEL.SYS
   sudo umount /mnt/floppy
   ```

3. Attach to VM and boot

**Option B: Direct Hard Disk**
1. Convert VDI to raw:
   ```bash
   VBoxManage clonehd dos.vdi dos.img --format RAW
   ```

2. Write boot sector:
   ```bash
   dd if=BOOT2.BIN of=dos.img bs=512 count=1 conv=notrunc
   ```

3. Mount and copy files:
   ```bash
   sudo mount -o loop,offset=32256 dos.img /mnt/dos
   sudo cp kernel/kernel.sys /mnt/dos/KERNEL.SYS
   sudo umount /mnt/dos
   ```

4. Convert back to VDI:
   ```bash
   VBoxManage clonehd dos.img dos-boot.vdi --format VDI
   ```

### QEMU

#### Create Disk Image

```bash
# Create 512 MB disk image
qemu-img create -f raw dos.img 512M

# Format as FAT16
mkfs.fat -F 16 dos.img

# Install boot sector
dd if=BOOT2.BIN of=dos.img bs=512 count=1 conv=notrunc

# Mount and copy files
sudo mount -o loop dos.img /mnt/dos
sudo cp kernel/kernel.sys /mnt/dos/KERNEL.SYS
sudo cp command.com /mnt/dos/
sudo umount /mnt/dos
```

#### Boot with QEMU

```bash
qemu-system-i386 -drive file=dos.img,format=raw -m 64
```

### VMware

#### Create VM

1. File → New Virtual Machine
2. Custom configuration
3. Guest OS: Other → DOS
4. Memory: 64 MB
5. Hard disk: 512 MB

#### Install MS-DOS

Similar to VirtualBox method, use VMDK format.

---

## Real Hardware Installation

### Requirements

- Computer with BIOS (not UEFI-only)
- Bootable media (floppy, USB, or CD)
- Backup of existing data

### Steps

1. **Prepare bootable media** (see Installation Methods above)

2. **Enter BIOS setup:**
   - Restart computer
   - Press Del, F2, F12, or Esc during boot (depends on motherboard)

3. **Configure boot order:**
   - Set floppy/USB as first boot device
   - Disable Secure Boot if present
   - Enable Legacy Boot mode

4. **Insert bootable media and restart**

5. **Verify boot:**
   - Should see "MS-DOS 2.0 Enhanced Boot Loader"
   - Should load to command prompt

---

## Post-Installation Configuration

### Copy Configuration Files

```batch
COPY CONFIG.SYS.EXAMPLE CONFIG.SYS
COPY AUTOEXEC.BAT.EXAMPLE AUTOEXEC.BAT
```

### Edit CONFIG.SYS

Customize for your hardware:
- Adjust FILES and BUFFERS
- Load device drivers
- Configure memory managers

### Edit AUTOEXEC.BAT

Customize environment:
- Set PATH
- Set environment variables
- Load TSR programs
- Configure network

### Install Additional Software

Common utilities to install:
- Text editor (EDIT.COM)
- File manager (Norton Commander, etc.)
- Compression tools (PKZIP, ARJ)
- Network utilities
- Development tools

---

## Troubleshooting

### Boot Problems

**"Disk reset failed!"**
- Check disk connection
- Verify BIOS detects disk
- Try different disk

**"KERNEL.SYS not found!"**
- Verify KERNEL.SYS is in root directory
- Check filename is exactly "KERNEL.SYS" (uppercase)
- Ensure FAT is not corrupted

**"Boot error - Cannot load system"**
- Boot sector may be corrupted
- Reinstall boot sector
- Check disk for errors

**Computer hangs at boot**
- Try legacy boot sector (BOOT.BIN)
- Check BIOS compatibility
- Verify disk format is FAT12/FAT16

### Virtual Machine Issues

**VirtualBox: "FATAL: No bootable medium found!"**
- Check boot order in VM settings
- Verify disk image is attached
- Ensure boot sector is installed

**QEMU: Black screen**
- Add `-boot c` to force hard disk boot
- Verify image format matches -drive parameter

**VMware: "Operating System not found"**
- Reinstall boot sector
- Check virtual disk format

### Hardware Compatibility

**Modern BIOS doesn't boot**
- Disable UEFI, enable Legacy Boot
- Disable Secure Boot
- Try CSM (Compatibility Support Module)

**USB boot not working**
- Enable USB boot in BIOS
- Try different USB port
- Format USB as FAT16, not FAT32

---

## Verification

After installation, verify system is working:

```batch
VER                    # Check DOS version
MEM                    # Check memory
DIR C:\                # List root directory
CHKDSK C:              # Check disk integrity
```

---

## Next Steps

1. Install additional utilities
2. Configure CONFIG.SYS and AUTOEXEC.BAT
3. Set up network (if needed)
4. Install applications
5. Create backup of working system

---

## Additional Resources

- README.md - Project overview
- VERSION.txt - Version information
- CHANGELOG.md - Change history
- CONFIG.SYS.EXAMPLE - Configuration template
- AUTOEXEC.BAT.EXAMPLE - Startup script template

---

**Congratulations! You've installed MS-DOS 2.0 Enhanced Edition!**

For support and updates, visit the project repository.
