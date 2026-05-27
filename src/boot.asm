; SPDX-FileCopyrightText: AnmiTaliDev <anmitalidev@nuros.org>
; SPDX-License-Identifier: GPL-3.0-or-later
;
; boot.asm - Stage 1 MBR bootloader (512 bytes)
;
; Sector layout on a 1.44MB floppy (2880 sectors total):
;   Sector  0    : this boot sector (MBR)
;   Sector  1    : Stage 2 loader
;   Sectors 2-10 : FAT copy 1   (9 sectors)
;   Sectors 11-19: FAT copy 2   (9 sectors)
;   Sectors 20-33: Root directory (14 sectors, 224 entries)
;   Sectors 34+  : Data clusters (KERNEL.BIN resides here as a regular file)
;
; The BPB embedded here (bytes 3-61) is the authoritative source for all
; FAT12 geometry. mformat reads it and writes FAT structures accordingly,
; without touching sectors 0-1 where our code lives.

[BITS 16]
[ORG 0x7C00]

    jmp short start
    nop

; FAT12 BIOS Parameter Block (BPB), bytes 3-61
bpb_oem:           db 'ENWYNDOS'       ; OEM name, 8 bytes
bpb_bytes_per_sec: dw 512
bpb_sec_per_clus:  db 1
bpb_rsvd_secs:     dw 2                ; sectors 0-1: boot + loader
bpb_num_fats:      db 2
bpb_root_ent_cnt:  dw 224
bpb_tot_sec_16:    dw 2880
bpb_media:         db 0xF0
bpb_fat_sz_16:     dw 9
bpb_sec_per_trk:   dw 18
bpb_num_heads:     dw 2
bpb_hidd_sec:      dd 0
bpb_tot_sec_32:    dd 0
; Extended BPB
bpb_drv_num:       db 0x00
bpb_reserved1:     db 0x00
bpb_boot_sig:      db 0x29
bpb_vol_id:        dd 0x19860101
bpb_vol_lab:       db 'ENWYNDOS   '    ; 11 bytes
bpb_fs_type:       db 'FAT12   '       ; 8 bytes
; BPB ends here at offset 61. start: is at offset 62.

start:
    cli
    xor ax, ax
    mov ds, ax
    mov es, ax
    mov ss, ax
    mov sp, 0x7C00
    sti

    mov [boot_drive], dl

    ; Reset disk controller
    xor ax, ax
    int 0x13

    mov si, msg_loading
    call print_string

    ; Load Stage 2 from CHS 0/0/2 into 0x0000:0x7E00
    ; Retry up to 3 times, resetting controller on each failure
    mov cx, 3
.read_retry:
    push cx
    xor ax, ax
    mov es, ax
    mov bx, 0x7E00
    mov ah, 0x02
    mov al, 1
    mov ch, 0
    mov cl, 2
    mov dh, 0
    mov dl, [boot_drive]
    int 0x13
    pop cx
    jnc .read_ok
    dec cx
    jz .disk_error
    xor ax, ax
    mov dl, [boot_drive]
    int 0x13
    jmp .read_retry

.read_ok:
    mov dl, [boot_drive]
    jmp 0x0000:0x7E00

.disk_error:
    mov si, msg_disk_error
    call print_string

.halt:
    cli
    hlt
    jmp .halt

print_string:
    pusha
.loop:
    lodsb
    test al, al
    jz .done
    mov ah, 0x0E
    xor bh, bh
    mov bl, 0x07
    int 0x10
    jmp .loop
.done:
    popa
    ret

boot_drive:     db 0
msg_loading:    db "EnwynDOS Loading...", 0x0D, 0x0A, 0
msg_disk_error: db "Error: disk read failed", 0x0D, 0x0A, 0

times 510 - ($ - $$) db 0
dw 0xAA55
