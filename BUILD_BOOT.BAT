@ECHO OFF
REM ===========================================================================
REM MS-DOS 2.0 Enhanced Edition - Boot Sector Build Script
REM ===========================================================================
REM This script builds the enhanced boot sector
REM Requires NASM (Netwide Assembler)
REM ===========================================================================

ECHO.
ECHO ===============================================================================
ECHO  MS-DOS 2.0 Boot Sector Builder
ECHO ===============================================================================
ECHO.

REM Check for NASM
REM ---------------------------------------------------------------------------
ECHO Checking for NASM assembler...
nasm -v >NUL 2>&1
IF ERRORLEVEL 1 GOTO NONASM

ECHO NASM found!
ECHO.

REM Build Enhanced Boot Sector (2.0)
REM ---------------------------------------------------------------------------
ECHO Building enhanced boot sector (version 2.0)...
nasm -f bin -o BOOT2.BIN boot_codename_DOS_2.0.asm -DISFAT16
IF ERRORLEVEL 1 GOTO BUILDERR

ECHO Enhanced boot sector built successfully: BOOT2.BIN
ECHO.

REM Build FAT12 version
REM ---------------------------------------------------------------------------
ECHO Building FAT12 version...
nasm -f bin -o BOOT2F12.BIN boot_codename_DOS_2.0.asm -DISFAT12
IF ERRORLEVEL 1 GOTO BUILDERR

ECHO FAT12 boot sector built successfully: BOOT2F12.BIN
ECHO.

REM Build Legacy Boot Sector (0.1)
REM ---------------------------------------------------------------------------
ECHO Building legacy boot sector (version 0.1)...
nasm -f bin -o BOOT.BIN boot_codename_DOS_0.1.asm -DISFAT16
IF ERRORLEVEL 1 GOTO BUILDERR

ECHO Legacy boot sector built successfully: BOOT.BIN
ECHO.

REM Verify boot sector size
REM ---------------------------------------------------------------------------
ECHO Verifying boot sector sizes...
FOR %%F IN (BOOT2.BIN BOOT2F12.BIN BOOT.BIN) DO (
    FOR %%A IN (%%F) DO (
        IF %%~zA NEQ 512 (
            ECHO ERROR: %%F is %%~zA bytes, should be 512 bytes!
            GOTO ERROR
        )
    )
)

ECHO All boot sectors are correct size (512 bytes)
ECHO.

REM Display file information
REM ---------------------------------------------------------------------------
ECHO Boot sector files created:
ECHO --------------------------
DIR /B BOOT*.BIN
ECHO.

ECHO ===============================================================================
ECHO  Build completed successfully!
ECHO ===============================================================================
ECHO.
ECHO Files created:
ECHO   BOOT2.BIN      - Enhanced boot sector (FAT16)
ECHO   BOOT2F12.BIN   - Enhanced boot sector (FAT12)
ECHO   BOOT.BIN       - Legacy boot sector (FAT16)
ECHO.
ECHO To install boot sector to a disk:
ECHO   1. Format disk with FAT12 or FAT16 filesystem
ECHO   2. Use: dd if=BOOT2.BIN of=\\.\A: bs=512 count=1
ECHO      (Or appropriate disk imaging tool)
ECHO   3. Copy KERNEL.SYS to root directory
ECHO.
ECHO WARNING: Installing boot sector will make disk bootable
ECHO          Make sure you have the correct disk selected!
ECHO.

GOTO END

REM Error Handlers
REM ---------------------------------------------------------------------------
:NONASM
ECHO ERROR: NASM assembler not found!
ECHO.
ECHO Please install NASM from: https://www.nasm.us/
ECHO Make sure NASM is in your PATH
ECHO.
GOTO ERROR

:BUILDERR
ECHO ERROR: Build failed!
ECHO Check the assembly source files for errors.
ECHO.
GOTO ERROR

:ERROR
ECHO ===============================================================================
ECHO  Build FAILED!
ECHO ===============================================================================
ECHO.
PAUSE
EXIT /B 1

:END
PAUSE
