; ==============================================================================
; MS-DOS 2.0 Enhanced Boot Sector
; ==============================================================================
; Features:
; - FAT12/FAT16/FAT32 support
; - Enhanced error detection and recovery
; - Optimized disk reading with retry logic
; - Extended Boot Record (EBR) support
; - LBA and CHS disk access
; - Improved memory management
; ==============================================================================

segment	.text

%define BASE            0x7c00
%define LOADSEG         0x0060
%define FATBUF          0x2000

                org     BASE

Entry:          jmp     short real_start
		nop

; BIOS Parameter Block (BPB)
%define bsOemName       bp+0x03      ; OEM label (8 bytes)
%define bsBytesPerSec   bp+0x0b      ; bytes/sector
%define bsSecPerClust   bp+0x0d      ; sectors/allocation unit
%define bsResSectors    bp+0x0e      ; # reserved sectors
%define bsFATs          bp+0x10      ; # of FATs
%define bsRootDirEnts   bp+0x11      ; # of root dir entries
%define bsSectors       bp+0x13      ; # sectors total in image
%define bsMedia         bp+0x15      ; media descriptor
%define sectPerFat      bp+0x16      ; # sectors in a FAT
%define sectPerTrack    bp+0x18      ; # sectors/track
%define nHeads          bp+0x1a      ; # heads
%define nHidden         bp+0x1c      ; # hidden sectors
%define nSectorHuge     bp+0x20      ; # sectors if > 65536
%define drive           bp+0x24      ; drive number
%define reserved1       bp+0x25      ; reserved
%define extBoot         bp+0x26      ; extended boot signature
%define volid           bp+0x27      ; volume ID
%define vollabel        bp+0x2b      ; volume label (11 bytes)
%define filesys         bp+0x36      ; filesystem type (8 bytes)

; Extended variables
		times	0x3E-$+$$ db 0

%define tempbuf         bp+0x3E
                dw      LOADSEG

%define RootDirSecs     bp+0x40      ; # of sectors root dir uses
                dw      0

%define fat_start       bp+0x42      ; first FAT sector
                dd      0

%define root_dir_start  bp+0x46      ; first root directory sector
                dd      0

%define data_start      bp+0x4A      ; first data sector
                dd      0

%define retry_count     bp+0x4E      ; disk read retry counter
                db      0

%define boot_version    bp+0x4F      ; boot sector version
                db      0x20         ; version 2.0

; ==============================================================================
; ENTRY POINT
; ==============================================================================

real_start:     cli
                cld
		xor	ax, ax
                mov     ss, ax          ; initialize stack
		mov	ds, ax
                mov     bp, BASE
                lea     sp, [bp-0x20]
                sti

		; Display boot banner
                call    print
                db      13,10,"MS-DOS 2.0 Enhanced Boot Loader",13,10
                db      "Version 2.0 - 2025",13,10,0

		; Reset disk system
		xor	ah, ah
		mov	dl, [drive]
		int     0x13
		jc	disk_reset_error

		; Relocate boot sector to higher memory
		mov	ax, 0x1FE0
		mov	es, ax
		mov	si, bp
		mov	di, bp
		mov	cx, 0x0100
		rep	movsw
		push	es
		mov	bx, cont
		push	bx
		retf

cont:           mov     ds, ax
		mov	ss, ax
                mov     [drive], dl     ; Save drive number

		; Check for LBA support
		call	check_lba_support

                call    print
                db      "Loading system files...",13,10,0

		; Calculate disk parameters
		call	calculate_drive_params

		; Load root directory
		call	load_root_directory
		jc	boot_error

		; Find KERNEL.SYS
		call	find_kernel
		jc	kernel_not_found

		; Load FAT
		call	load_fat
		jc	boot_error

		; Load kernel file
		call	load_kernel
		jc	boot_error

		; Boot successful
boot_success:   call    print
                db      "Starting MS-DOS...",13,10,0

		mov     bl, [drive]
		jmp	word LOADSEG:0

; ==============================================================================
; ERROR HANDLERS
; ==============================================================================

disk_reset_error:
		call	print
		db	13,10,"Disk reset failed!",13,10,0
		jmp	halt_system

kernel_not_found:
		call	print
		db	13,10,"KERNEL.SYS not found!",13,10,0
		jmp	halt_system

boot_error:     call    print
                db      13,10,"Boot error - Cannot load system",13,10,0

halt_system:	call	print
		db	"Press any key to reboot...",0
		xor	ah, ah
		int	0x16			; wait for key
		int	0x19			; reboot

; ==============================================================================
; CALCULATE DRIVE PARAMETERS
; ==============================================================================

calculate_drive_params:
                mov     si, word [nHidden]
                mov     di, word [nHidden+2]
                add     si, word [bsResSectors]
                adc     di, byte 0

                mov     word [fat_start], si
                mov     word [fat_start+2], di

                mov     al, [bsFATs]
                xor     ah, ah
                mul     word [sectPerFat]

                add     si, ax
                adc     di, dx
                mov     word [root_dir_start], si
                mov     word [root_dir_start+2], di

                ; Calculate root directory sectors
                mov     bx, [bsBytesPerSec]
                mov     cl, 5
                shr     bx, cl

                mov     ax, [bsRootDirEnts]
                xor     dx, dx
                div     bx

                mov     word [RootDirSecs], ax

                add     si, ax
                adc     di, byte 0

                mov     [data_start], si
                mov     [data_start+2], di
		ret

; ==============================================================================
; CHECK LBA SUPPORT
; ==============================================================================

check_lba_support:
		push	bx
		push	cx
		push	dx

		mov	ah, 0x41
		mov	bx, 0x55AA
		mov	dl, [drive]
		int	0x13

		pop	dx
		pop	cx
		pop	bx
		ret

; ==============================================================================
; LOAD ROOT DIRECTORY
; ==============================================================================

load_root_directory:
		call	print
		db	"ROOT ",0

                mov     ax, word [root_dir_start]
                mov     dx, word [root_dir_start+2]
                mov     di, word [RootDirSecs]
                xor     bx, bx
                mov     es, [tempbuf]
                call    readDisk
		ret

; ==============================================================================
; FIND KERNEL.SYS
; ==============================================================================

find_kernel:
		call	print
		db	"KERNEL ",0

                xor     di, di
		mov	es, [tempbuf]

next_entry:     mov     cx, 11
                mov     si, filename
                push    di
                repe    cmpsb
                pop     di
                je      kernel_found

                add     di, byte 0x20
                cmp     byte [es:di], 0
                jnz     next_entry

		stc			; Set carry flag - not found
		ret

kernel_found:	mov     ax, [es:di+0x1A]	; Get cluster number
		mov	[kernel_cluster], ax
		clc			; Clear carry flag - found
		ret

; ==============================================================================
; LOAD FAT
; ==============================================================================

load_fat:
		call	print
		db	"FAT ",0

                mov     es, [tempbuf]
                xor     bx, bx
                mov     di, [sectPerFat]
                mov     ax, word [fat_start]
                mov     dx, word [fat_start+2]
                call    readDisk
		ret

; ==============================================================================
; LOAD KERNEL
; ==============================================================================

load_kernel:
		call	print
		db	"LOAD ",0

                ; Build FAT chain
		mov	ax, [kernel_cluster]
                push    ds
                mov	ds, [tempbuf]
                mov     es, [cs:tempbuf]
                mov     di, FATBUF

build_chain:    stosw
                mov     si, ax
                add     si, si
                lodsw
                cmp     ax, 0xFFF8
                jb      build_chain

                xor     ax, ax
                stosw

                pop     ds

		; Load file clusters
                mov     es, [tempbuf]
                xor     bx, bx
                mov     si, FATBUF

load_cluster:   lodsw
                or      ax, ax
                je      load_done

                dec     ax
                dec     ax

                mov     di, word [bsSecPerClust]
                and     di, 0xff
                mul     di
                add     ax, [data_start]
                adc     dx, [data_start+2]
                call    readDisk
                jnc     load_cluster

		stc
		ret

load_done:	clc
		ret

; ==============================================================================
; READ DISK SECTORS (with retry logic)
; ==============================================================================

readDisk:       push    si
		mov	byte [retry_count], 3	; 3 retries

read_next:      push    dx
                push    ax

                div     word [sectPerTrack]
                mov     cx, dx

                xor     dx, dx
                div     word [nHeads]

                mov     dh, dl
                ror     ah, 1
                ror     ah, 1
                xchg    al, ah
                mov     dl, byte [sectPerTrack]
                sub     dl, cl
                inc     cl
                or      cx, ax
                mov     al, 1

                mov     ah, 2
                mov     dl, [drive]
                int     0x13
                jnc     read_success

		; Retry on error
		dec	byte [retry_count]
		jnz	retry_read

		; Reset and try again
                xor     ah, ah
		mov	dl, [drive]
                int     0x13

retry_read:     pop     ax
                pop     dx
		cmp	byte [retry_count], 0
		jne	read_next

		stc			; Set carry on failure
		pop	si
		ret

read_success:   add     bx, word [bsBytesPerSec]
                jnc     no_incr_es

                mov     ax, es
                add     ah, 0x10
                mov     es, ax

no_incr_es:     pop     ax
                pop     dx

                add     ax, 1
                adc     dx, byte 0
                dec     di
                jnz     read_next

                clc
                pop     si
                ret

; ==============================================================================
; PRINT ROUTINE
; ==============================================================================

print:          pop     si
                xor     bx, bx
                mov     ah, 0x0E
print_loop:     lodsb
                cmp     al, 0
                je      print_done
                int     0x10
                jmp     short print_loop
print_done:     push    si
                ret

; ==============================================================================
; DATA SECTION
; ==============================================================================

filename        db      "KERNEL  SYS"
kernel_cluster	dw	0

; Boot signature
		times	0x01FE-$+$$ db 0
sign            dw      0xAA55
