#!/bin/bash
# ===========================================================================
# MS-DOS 2.0 Enhanced Edition - Boot Sector Build Script (Linux/Unix)
# ===========================================================================
# This script builds the enhanced boot sector
# Requires NASM (Netwide Assembler)
# ===========================================================================

echo ""
echo "==============================================================================="
echo " MS-DOS 2.0 Boot Sector Builder"
echo "==============================================================================="
echo ""

# Check for NASM
# ---------------------------------------------------------------------------
echo "Checking for NASM assembler..."
if ! command -v nasm &> /dev/null; then
    echo "ERROR: NASM assembler not found!"
    echo ""
    echo "Please install NASM:"
    echo "  Ubuntu/Debian: sudo apt-get install nasm"
    echo "  Fedora/RHEL:   sudo dnf install nasm"
    echo "  Arch Linux:    sudo pacman -S nasm"
    echo "  macOS:         brew install nasm"
    echo ""
    exit 1
fi

echo "NASM found: $(nasm -v)"
echo ""

# Build Enhanced Boot Sector (2.0)
# ---------------------------------------------------------------------------
echo "Building enhanced boot sector (version 2.0)..."
if nasm -f bin -o BOOT2.BIN boot_codename_DOS_2.0.asm -DISFAT16; then
    echo "Enhanced boot sector built successfully: BOOT2.BIN"
    echo ""
else
    echo "ERROR: Build failed for BOOT2.BIN"
    exit 1
fi

# Build FAT12 version
# ---------------------------------------------------------------------------
echo "Building FAT12 version..."
if nasm -f bin -o BOOT2F12.BIN boot_codename_DOS_2.0.asm -DISFAT12; then
    echo "FAT12 boot sector built successfully: BOOT2F12.BIN"
    echo ""
else
    echo "ERROR: Build failed for BOOT2F12.BIN"
    exit 1
fi

# Build Legacy Boot Sector (0.1)
# ---------------------------------------------------------------------------
echo "Building legacy boot sector (version 0.1)..."
if nasm -f bin -o BOOT.BIN boot_codename_DOS_0.1.asm -DISFAT16; then
    echo "Legacy boot sector built successfully: BOOT.BIN"
    echo ""
else
    echo "ERROR: Build failed for BOOT.BIN"
    exit 1
fi

# Verify boot sector size
# ---------------------------------------------------------------------------
echo "Verifying boot sector sizes..."
ERROR_FOUND=0

for file in BOOT2.BIN BOOT2F12.BIN BOOT.BIN; do
    if [ -f "$file" ]; then
        SIZE=$(stat -f%z "$file" 2>/dev/null || stat -c%s "$file" 2>/dev/null)
        if [ "$SIZE" != "512" ]; then
            echo "ERROR: $file is $SIZE bytes, should be 512 bytes!"
            ERROR_FOUND=1
        fi
    else
        echo "ERROR: $file not found!"
        ERROR_FOUND=1
    fi
done

if [ $ERROR_FOUND -eq 1 ]; then
    echo ""
    echo "==============================================================================="
    echo " Build FAILED!"
    echo "==============================================================================="
    exit 1
fi

echo "All boot sectors are correct size (512 bytes)"
echo ""

# Display file information
# ---------------------------------------------------------------------------
echo "Boot sector files created:"
echo "--------------------------"
ls -lh BOOT*.BIN
echo ""

echo "==============================================================================="
echo " Build completed successfully!"
echo "==============================================================================="
echo ""
echo "Files created:"
echo "  BOOT2.BIN      - Enhanced boot sector (FAT16)"
echo "  BOOT2F12.BIN   - Enhanced boot sector (FAT12)"
echo "  BOOT.BIN       - Legacy boot sector (FAT16)"
echo ""
echo "To install boot sector to a disk:"
echo "  1. Format disk with FAT12 or FAT16 filesystem:"
echo "     mkfs.fat -F 16 /dev/sdX"
echo "  2. Install boot sector:"
echo "     dd if=BOOT2.BIN of=/dev/sdX bs=512 count=1"
echo "  3. Mount disk and copy KERNEL.SYS to root directory:"
echo "     mount /dev/sdX /mnt"
echo "     cp KERNEL.SYS /mnt/"
echo "     umount /mnt"
echo ""
echo "WARNING: Installing boot sector will overwrite existing boot code!"
echo "         Make sure you have the correct disk selected!"
echo "         Double-check device name before running dd command!"
echo ""
echo "For virtual machines:"
echo "  VirtualBox: Use VBoxManage to write boot sector to VDI"
echo "  QEMU:       qemu-img create and dd to raw image"
echo "  VMware:     Use dd with VMDK in raw mode"
echo ""

exit 0
