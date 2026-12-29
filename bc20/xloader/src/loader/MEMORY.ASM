; MEMORY.ASM: extended and expanded memory. The loader only asks how much extended memory there is (_EXTENDED_MEMORY), when the
; kernel is not running yet; the routines to claim, move and give back memory are not called.
	.286p
	LOCALS
	PUBLIC	_EXTENDED_MEMORY
DGROUP	group	_DATA, _BSS

; MEMORY_FLAGS
MEMORY_KNOWN	equ	1
MEMORY_CLAIMED	equ	2
; EMS_FLAGS
EMS_FOUND	equ	1
EMS_IN_USE	equ	2
EMS_OURS	equ	4
; an XMS driver's functions, in AH
XMS_QUERY_FREE	equ	8
XMS_ALLOCATE	equ	9
XMS_FREE	equ	0Ah
XMS_MOVE	equ	0Bh
XMS_LOCK	equ	0Ch
XMS_UNLOCK	equ	0Dh
VCPI_PRESENT	equ	0DE00h	; INT 67h
; fields of records outside the loader's own data
BIOS_MODEL	equ	0FFFEh	; F000:FFFE: the BIOS model byte
IVT_INT19	equ	64h	; 0:64h: INT 19h's vector
IVT_INT19_SEG	equ	66h	; 0:66h: INT 19h's segment, where a VDISK keeps its header
VDISK_HDR_NAME	equ	12h	; the VDISK header's name, "VDISK"
VDISK_HDR_FREE	equ	2Ch	; the VDISK header's first free extended memory address (24 bits)
BS_OEM_NAME	equ	3	; a boot sector: the OEM name ("VDISK" on a VDISK)
BS_SECTOR_SIZE	equ	0Bh	; a boot sector: bytes per sector
BS_SECTORS	equ	13h	; a boot sector: the number of sectors

_DATA	segment byte public 'DATA'
ifndef	BCX
	db	5 dup (0)	; after MAIN.C's data; nothing reads it
endif
_DATA	ends

_BSS	segment word public 'BSS'
_BSS	ends

MEMORY_DATA	segment para public 'CODE'
	assume	cs:MEMORY_DATA
VDISK_SIGNATURE	db	'VDISK', 11 dup (0)	; compared with a VDISK's header and boot sector
EMS_FRAME_SEG	dw	0	; the EMS page frame (INT 67h AH=41h)
EMS_HANDLE	dw	0FFFFh	; the EMS handle the EMS routines use, FFFFh for none
EMS_ARG	dw	0	; their caller's second argument, kept
EMS_PAGES	dw	0	; the unallocated EMS pages (AH=42h), or the caller's first argument
EMS_FLAGS	db	0	; 1 EMS found, 2 in use, 4 the handle was allocated here
EMS_VERSION	db	0	; the EMM's version (AH=46h), 32h or more
EXT_MEM_START	dd	0	; the extended memory the program may have: its start,
EXT_MEM_END	dd	0	; and its end (_EXTENDED_MEMORY returns the difference)
MEMORY_FLAGS	db	0	; 1 the memory has been looked for, 2 it is in use
XMS_ENTRY	dd	0	; the XMS driver's entry (INT 2Fh AX=4310h)
XMS_HANDLE	dw	0	; the XMS block's handle, 0 for none
XMS_BLOCK_BASE	dd	0	; the XMS block's linear address
; the block-move area: the XMS move structure (function 0Bh) when there is an XMS
; block, otherwise the GDT of INT 15h AH=87h, six descriptors (the source is
; the third, the destination the fourth); its access bytes are the 93h and 92h in it.
MOVE_BLOCK	label	byte
XMS_MOVE_LENGTH	dd	0
XMS_MOVE_SRC_HANDLE	dw	9300h
XMS_MOVE_SRC_OFFSET	dd	0
XMS_MOVE_DST_HANDLE	dw	0
XMS_MOVE_DST_OFFSET	dd	9300h
	dw	0FFFFh	; the source descriptor's limit
MOVE_SRC_BASE	dw	0	; its base
MOVE_SRC_BASE_HI	db	0, 92h, 0, 0
	dw	0FFFFh	; the destination descriptor's limit
MOVE_DST_BASE	dw	0	; its base
MOVE_DST_BASE_HI	db	0, 92h, 0, 0
	db	0, 0, 0, 0, 0, 93h, 0, 0, 0, 0, 0, 0, 0, 93h, 0, 0	; the last two
	db	35 dup (0)
MEMORY_DATA	ends

VDISK_HEADER	segment para public 'CODE'
	assume	cs:VDISK_HEADER
; FAKE_VDISK: a VDISK header EXT_MEM_CLAIM (in MEMORY_TEXT) puts at
; INT 19h's segment to claim extended memory (VDISK_HDR_NAME, VDISK_HDR_FREE are its
; fields); INT 19h goes on to the old handler.
FAKE_VDISK	db	12h dup (0)
	db	'VDISK FAKE'	; VDISK_HDR_NAME
	db	16 dup (0)
FAKE_VDISK_FREE	db	0, 0, 0	; VDISK_HDR_FREE, the end of the memory claimed
OLD_INT19	dd	0	; the INT 19h vector it replaces
	db	0, 0, 0, 0, 1, 0, 0
FAKE_VDISK_BASE	db	0, 0, 0	; the start of the memory claimed
	db	0, 0
FAKE_INT19:
	jmp	dword ptr cs:OLD_INT19	; INT 19h's new handler
	db	12 dup (0)
VDISK_HEADER	ends

MEMORY_TEXT	segment byte public 'CODE'
	assume	cs:MEMORY_TEXT

; the routines here load DS from the first one; nothing reads the second
DATA_SEG	dw	MEMORY_DATA
	dw	DGROUP
EMS_DEVICE_NAME	db	'EMMXXXX0', 0	; the EMM's device, opened to see if there is one

; EMS_FIND: the EMS driver looked for (EMMXXXX0 opened: a device, ready; INT 67h set; its status,
; version 3.2 or later, page frame) and its unallocated pages answered in AX (0: none); once in
; use, EMS_PAGES. Its 102h bytes of locals are not used. Not called, like the EMS routines after it.
EMS_FIND:
	push	bp
	mov	bp, sp
	sub	sp, 102h
	push	ds
	mov	ds, word ptr cs:DATA_SEG
	push	si
	push	di
	test	byte ptr ds:EMS_FLAGS, EMS_FOUND
	je	@@2
	test	byte ptr ds:EMS_FLAGS, EMS_IN_USE
	jne	@@1
	jmp	@@6
@@1:	mov	ax, word ptr ds:EMS_PAGES
	jmp	@@8
@@2:	push	ds
	push	cs
	pop	ds
	mov	dx, offset EMS_DEVICE_NAME
	mov	ax, 3D00h
	int	21h
	pop	ds
	mov	bx, ax
	jb	@@4
	mov	ax, 4400h
	int	21h
	jb	@@3
	test	dx, 80h
	je	@@3
	mov	ax, 4407h
	int	21h
	jb	@@3
	push	ax
	mov	ah, 3Eh
	int	21h
	pop	ax
	cmp	al, 0FFh
	je	@@5
@@3:	mov	ah, 3Eh
	int	21h
@@4:	jmp	@@7
@@5:	mov	ax, 3567h
	int	21h
	mov	ax, es
	or	ax, bx
	je	@@4
	mov	ah, 40h
	int	67h
	or	ah, ah
	jne	@@4
	mov	byte ptr ds:EMS_FLAGS, EMS_FOUND
	mov	ah, 46h
	int	67h
	or	ah, ah
	jne	@@4
	cmp	al, 32h
	jb	@@4
	mov	byte ptr ds:EMS_VERSION, al
	mov	ah, 41h
	int	67h
	or	ah, ah
	jne	@@4
	mov	word ptr ds:EMS_FRAME_SEG, bx
@@6:	mov	ah, 42h
	int	67h
	or	ah, ah
	jne	@@7
	mov	word ptr ds:EMS_PAGES, bx
	mov	word ptr ds:EMS_HANDLE, 0FFFFh
	mov	ax, bx
	jmp	short @@8
@@7:	xor	ax, ax
	mov	byte ptr ds:EMS_FLAGS, 0
@@8:	pop	di
	pop	si
	pop	ds
	mov	sp, bp
	pop	bp
	retf

; EMS_OPEN: EMS taken into use: the arguments kept (EMS_PAGES, EMS_ARG), a handle allocated
; (AH=43h) unless the third argument gives one, the page map saved (AH=47h) and restored
; (AH=48h); AL the EMM's status, FFFFh when there is no EMS.
EMS_OPEN:
	push	bp
	mov	bp, sp
	push	ds
	mov	ds, word ptr cs:DATA_SEG
	test	byte ptr ds:EMS_FLAGS, EMS_FOUND
	jne	@@1
	jmp	@@4
@@1:	test	byte ptr ds:EMS_FLAGS, EMS_IN_USE
	je	@@2
	xor	ax, ax
	jmp	@@5
@@2:	or	byte ptr ds:EMS_FLAGS, EMS_IN_USE
	mov	ax, word ptr [bp+8]
	mov	word ptr ds:EMS_ARG, ax
	mov	bx, word ptr [bp+6]
	mov	word ptr ds:EMS_PAGES, bx
	mov	dx, word ptr [bp+0Ah]
	or	dx, dx
	jne	@@3
	mov	ah, 43h
	int	67h
	or	ah, ah
	jne	@@4
	or	byte ptr ds:EMS_FLAGS, EMS_OURS
@@3:	mov	word ptr ds:EMS_HANDLE, dx
	mov	ah, 47h
	int	67h
	or	ah, ah
	jne	@@4
	mov	dx, word ptr ds:EMS_HANDLE
	mov	ah, 48h
	int	67h
	mov	al, ah
	jmp	short @@5
@@4:	mov	ax, 0FFFFh
@@5:	pop	ds
	pop	bp
	retf	6

; EMS_CLOSE: the handle EMS_OPEN allocated given back (AH=45h).
EMS_CLOSE:
	push	bp
	mov	bp, sp
	push	ds
	mov	ds, word ptr cs:DATA_SEG
	test	byte ptr ds:EMS_FLAGS, EMS_OURS
	je	@@1
	mov	dx, word ptr ds:EMS_HANDLE
	or	dx, dx
	js	@@1
	mov	ah, 45h
	int	67h
	mov	word ptr ds:EMS_HANDLE, 0FFFFh
	mov	byte ptr ds:EMS_FLAGS, 0
@@1:	pop	ds
	pop	bp
	retf

; _EXTENDED_MEMORY (C: unsigned long EXTENDED_MEMORY(void)): how much extended memory is free, in bytes; 0 on an 8086 or
; 80186, under DOS 10 and later, and on the machines whose BIOS model byte is above 0FCh, 0FBh or 0F9h. It asks an XMS driver first
; (the largest block, allocated for a moment to learn where it is), then a VCPI EMM, and then the BIOS (INT 15h AH=88h); from the
; BIOS's answer it takes off what a VDISK has claimed, by the header at 1 MB or at INT 19h's segment. EXT_MEM_START and EXT_MEM_END
; are set, except by the way through VCPI, which returns the pages' size without subtracting.
; Its locals: the DOS version (major in AH), and the first 20h bytes at 1 MB (a VDISK's
; boot sector, if there is one).
DOS_VERSION	equ	-22h
BOOT_SECTOR	equ	-20h
_EXTENDED_MEMORY:
	push	bp
	mov	bp, sp
	sub	sp, 22h
	push	ds
	mov	ds, word ptr cs:DATA_SEG
	push	si
	push	di
	test	byte ptr ds:MEMORY_FLAGS, MEMORY_KNOWN
	je	@@1
	test	byte ptr ds:MEMORY_FLAGS, MEMORY_CLAIMED
	je	@@2
	jmp	@@19
@@1:	mov	byte ptr ds:MEMORY_FLAGS, MEMORY_KNOWN
@@2:	mov	word ptr ds:EXT_MEM_START, 0
	mov	word ptr ds:EXT_MEM_START+2, 10h
	mov	word ptr ds:EXT_MEM_END, 0
	mov	word ptr ds:EXT_MEM_END+2, 10h
	push	sp
	pop	ax
	cmp	ax, sp
	jne	@@3
	mov	ah, 30h
	int	21h
	cmp	al, 0Ah
	jb	@@4
@@3:	jmp	@@20
@@4:	xchg	al, ah
	mov	word ptr [bp+DOS_VERSION], ax
	mov	ax, 0F000h
	mov	es, ax
	mov	al, byte ptr es:[BIOS_MODEL]
	cmp	al, 0FCh
	ja	@@3
	cmp	al, 0FBh
	je	@@3
	cmp	al, 0F9h
	je	@@3
	cmp	word ptr [bp+DOS_VERSION], 31h
	jae	@@6
@@5:	jmp	@@9
@@6:	mov	ax, 4300h
	int	2Fh
	cmp	al, 80h
	jne	@@5
	mov	ax, 4310h
	int	2Fh
	mov	word ptr ds:XMS_ENTRY, bx
	mov	word ptr ds:XMS_ENTRY+2, es
	xor	ax, ax
	call	dword ptr ds:XMS_ENTRY
	cmp	ah, 2
	jb	@@9
	mov	ah, XMS_QUERY_FREE
	call	dword ptr ds:XMS_ENTRY
	or	ax, ax
	je	@@8
	mov	si, ax
	xchg	ax, dx
	mov	ah, XMS_ALLOCATE
	call	dword ptr ds:XMS_ENTRY
	or	ax, ax
	je	@@8
	mov	word ptr ds:XMS_HANDLE, dx
	mov	ah, XMS_LOCK
	call	dword ptr ds:XMS_ENTRY
	or	ax, ax
	je	@@7
	mov	word ptr ds:EXT_MEM_START, bx
	mov	word ptr ds:EXT_MEM_START+2, dx
	mov	ax, 400h
	mul	si
	add	ax, word ptr ds:EXT_MEM_START
	adc	dx, word ptr ds:EXT_MEM_START+2
	mov	word ptr ds:EXT_MEM_END, ax
	mov	word ptr ds:EXT_MEM_END+2, dx
@@7:	mov	ah, 0Dh
	mov	dx, word ptr ds:XMS_HANDLE
	call	dword ptr ds:XMS_ENTRY
	mov	ah, XMS_FREE
	mov	dx, word ptr ds:XMS_HANDLE
	call	dword ptr ds:XMS_ENTRY
	mov	word ptr ds:XMS_HANDLE, 0
@@8:	jmp	@@19
@@9:	push	ds
	push	cs
	pop	ds
	mov	dx, offset EMS_DEVICE_NAME
	mov	ax, 3D00h
	int	21h
	pop	ds
	mov	bx, ax
	jb	@@11
	mov	ax, 4400h
	int	21h
	jb	@@10
	test	dx, 80h
	je	@@10
	mov	ax, 4407h
	int	21h
	jb	@@10
	push	ax
	mov	ah, 3Eh
	int	21h
	pop	ax
	cmp	al, 0FFh
	je	@@12
@@10:	mov	ah, 3Eh
	int	21h
@@11:	jmp	@@13
@@12:	mov	ax, 3567h
	int	21h
	mov	ax, es
	or	ax, bx
	je	@@13
	mov	ax, VCPI_PRESENT
	int	67h
	shl	ax, 1
	jb	@@13
	mov	bx, 1
	mov	ah, 43h
	int	67h
	shl	ax, 1
	jb	@@13
	push	dx
	mov	ah, 42h
	int	67h
	pop	dx
	push	bx
	mov	ah, 45h
	int	67h
	pop	bx
	inc	bx
	mov	ax, 4000h
	mul	bx
	mov	bx, 0
	mov	cx, 100h
	mov	word ptr ds:EXT_MEM_END+2, cx
	sub	bx, ax
	sbb	cx, dx
	mov	word ptr ds:EXT_MEM_START, bx
	mov	word ptr ds:EXT_MEM_START+2, cx
	jmp	@@21
@@13:	mov	ah, 88h
	int	15h
	or	ax, ax
	jne	@@15
@@14:	jmp	@@20
@@15:	mov	dx, 400h
	mul	dx
	add	dl, 10h
	mov	word ptr ds:EXT_MEM_END, ax
	mov	word ptr ds:EXT_MEM_END+2, dx
	mov	cx, word ptr ds:XMS_ENTRY
	or	cx, word ptr ds:XMS_ENTRY+2
	jcxz	@@16
	mov	byte ptr ds:EXT_MEM_START+2, 11h
	mov	word ptr ds:EXT_MEM_START, 0
@@16:	mov	ax, ss
	mov	dx, 10h
	mul	dx
	lea	bx, [bp+BOOT_SECTOR]
	xor	cx, cx
	add	bx, ax
	adc	cx, dx
	mov	ax, 0
	mov	dx, 10h
	mov	si, 20h
	xor	di, di
	call	EXT_MOVE
	jb	@@14
	lea	di, [bp+BOOT_SECTOR+BS_OEM_NAME]
	push	ss
	pop	es
	nosmart
	lea	si, ds:VDISK_SIGNATURE
	smart
	mov	cx, 5
	cld
	repe cmpsb
	jne	@@17
	mov	ax, word ptr [bp+BOOT_SECTOR+BS_SECTOR_SIZE]
	mul	word ptr [bp+BOOT_SECTOR+BS_SECTORS]
	add	dl, 10h
	mov	word ptr ds:EXT_MEM_START, ax
	mov	byte ptr ds:EXT_MEM_START+2, dl
@@17:	xor	ax, ax
	mov	es, ax
	mov	es, word ptr es:[IVT_INT19_SEG]
	mov	di, VDISK_HDR_NAME
	nosmart
	lea	si, ds:VDISK_SIGNATURE
	smart
	mov	cx, 5
	cld
	repe cmpsb
	jne	@@19
	mov	ax, word ptr es:[VDISK_HDR_FREE]
	mov	dl, byte ptr es:[VDISK_HDR_FREE+2]
	cmp	dl, byte ptr ds:EXT_MEM_START+2
	jb	@@19
	ja	@@18
	cmp	ax, word ptr ds:EXT_MEM_START
	jbe	@@19
@@18:	mov	word ptr ds:EXT_MEM_START, ax
	mov	byte ptr ds:EXT_MEM_START+2, dl
@@19:	mov	ax, word ptr ds:EXT_MEM_END
	mov	dx, word ptr ds:EXT_MEM_END+2
	sub	ax, word ptr ds:EXT_MEM_START
	sbb	dx, word ptr ds:EXT_MEM_START+2
	jmp	short @@21
@@20:	xor	ax, ax
	cwd
@@21:	pop	di
	pop	si
	pop	ds
	mov	sp, bp
	pop	bp
	retf

; EXT_MEM_CLAIM: extended memory claimed once _EXTENDED_MEMORY has looked for it: through XMS, a
; block of the size asked (the first two arguments) allocated and locked; without XMS, the
; memory from the address in the last two arguments claimed with FAKE_VDISK, INT 19h hooked
; (FAKE_INT19). EXT_MEM_START, EXT_MEM_END set; AX 0, or FFFFh. Not called.
EXT_MEM_CLAIM:
	push	bp
	mov	bp, sp
	push	ds
	mov	ds, word ptr cs:DATA_SEG
	push	si
	push	di
	test	byte ptr ds:MEMORY_FLAGS, MEMORY_KNOWN
	jne	@@1
	jmp	@@6
@@1:	test	byte ptr ds:MEMORY_FLAGS, MEMORY_CLAIMED
	je	@@2
	xor	ax, ax
	jmp	@@7
@@2:	or	byte ptr ds:MEMORY_FLAGS, MEMORY_CLAIMED
	mov	ax, word ptr [bp+0Ah]
	mov	dx, word ptr [bp+0Ch]
	mov	si, word ptr [bp+6]
	mov	di, word ptr [bp+8]
	mov	bx, word ptr ds:XMS_ENTRY
	or	bx, word ptr ds:XMS_ENTRY+2
	je	@@4
	mov	ax, si
	mov	dx, di
	add	ax, 3FFh
	adc	dx, 0
	mov	bx, 400h
	div	bx
	xchg	dx, ax
	mov	ah, XMS_ALLOCATE
	call	dword ptr ds:XMS_ENTRY
	or	ax, ax
	je	@@3
	mov	word ptr ds:XMS_HANDLE, dx
	mov	ah, XMS_LOCK
	call	dword ptr ds:XMS_ENTRY
	or	ax, ax
	je	@@3
	mov	word ptr ds:EXT_MEM_START, bx
	mov	word ptr ds:EXT_MEM_START+2, dx
	mov	word ptr ds:XMS_BLOCK_BASE, bx
	mov	word ptr ds:XMS_BLOCK_BASE+2, dx
	mov	ax, bx
	add	ax, si
	adc	dx, di
	jmp	short @@5
@@3:	jmp	@@6
@@4:	mov	word ptr ds:EXT_MEM_START, ax
	mov	word ptr ds:EXT_MEM_START+2, dx
	xor	bx, bx
	mov	es, bx
	push	ds
	mov	bx, VDISK_HEADER
	mov	ds, bx
	mov	bx, word ptr es:[IVT_INT19]
	mov	word ptr ds:OLD_INT19, bx
	mov	bx, word ptr es:[IVT_INT19_SEG]
	mov	word ptr ds:OLD_INT19+2, bx
	mov	word ptr es:[IVT_INT19], offset FAKE_INT19
	mov	word ptr es:[IVT_INT19_SEG], VDISK_HEADER
	mov	word ptr ds:FAKE_VDISK_BASE, ax
	mov	byte ptr ds:FAKE_VDISK_BASE+2, dl
	add	ax, si
	adc	dx, di
	mov	word ptr ds:FAKE_VDISK_FREE, ax
	mov	byte ptr ds:FAKE_VDISK_FREE+2, dl
	pop	ds
@@5:	mov	word ptr ds:EXT_MEM_END, ax
	mov	word ptr ds:EXT_MEM_END+2, dx
	xor	ax, ax
	jmp	short @@7
@@6:	mov	ax, 0FFFFh
@@7:	pop	di
	pop	si
	pop	ds
	pop	bp
	retf	8

; EXT_MEM_RELEASE: the memory EXT_MEM_CLAIM claimed given back: the XMS block unlocked and
; freed, or INT 19h unhooked when it is still FAKE_INT19. Not called.
EXT_MEM_RELEASE:
	push	bp
	mov	bp, sp
	push	ds
	mov	ds, word ptr cs:DATA_SEG
	cmp	byte ptr ds:MEMORY_FLAGS, 0
	je	@@2
	cmp	word ptr ds:XMS_HANDLE, 0
	je	@@1
	mov	ah, XMS_UNLOCK
	mov	dx, word ptr ds:XMS_HANDLE
	call	dword ptr ds:XMS_ENTRY
	mov	ah, XMS_FREE
	mov	dx, word ptr ds:XMS_HANDLE
	call	dword ptr ds:XMS_ENTRY
	jmp	short @@2
@@1:	xor	ax, ax
	mov	es, ax
	mov	ax, word ptr es:[IVT_INT19_SEG]
	cmp	ax, VDISK_HEADER
	jne	@@2
	push	ds
	mov	ds, ax
	mov	ax, word ptr ds:OLD_INT19
	mov	word ptr es:[IVT_INT19], ax
	mov	ax, word ptr ds:OLD_INT19+2
	mov	word ptr es:[IVT_INT19_SEG], ax
	pop	ds
	mov	byte ptr ds:MEMORY_FLAGS, 0
@@2:	pop	ds
	pop	bp
	retf

; EXT_MOVE: SI:DI bytes (made even) moved from linear address DX:AX to CX:BX: by XMS
; (function 0Bh, addresses below 1 MB as segment:offset, others in the XMS block) when there
; is an XMS block, otherwise by INT 15h AH=87h with the GDT in MOVE_BLOCK; carry on failure.
EXT_MOVE:
	push	ds
	push	es
	add	si, 1
	adc	di, 0
	and	si, -2
	cld
	mov	ds, word ptr cs:DATA_SEG
	cmp	word ptr ds:XMS_HANDLE, 0
	je	@@5
	mov	word ptr ds:XMS_MOVE_LENGTH, si
	mov	word ptr ds:XMS_MOVE_LENGTH+2, di
	cmp	dl, 10h
	jb	@@1
	mov	si, word ptr ds:XMS_HANDLE
	mov	word ptr ds:XMS_MOVE_SRC_HANDLE, si
	sub	ax, word ptr ds:XMS_BLOCK_BASE
	sbb	dx, word ptr ds:XMS_BLOCK_BASE+2
	jmp	@@2
@@1:	mov	word ptr ds:XMS_MOVE_SRC_HANDLE, 0
	ror	dx, 4
@@2:	mov	word ptr ds:XMS_MOVE_SRC_OFFSET, ax
	mov	word ptr ds:XMS_MOVE_SRC_OFFSET+2, dx
	cmp	cl, 10h
	jb	@@3
	mov	si, word ptr ds:XMS_HANDLE
	mov	word ptr ds:XMS_MOVE_DST_HANDLE, si
	sub	bx, word ptr ds:XMS_BLOCK_BASE
	sbb	cx, word ptr ds:XMS_BLOCK_BASE+2
	jmp	@@4
@@3:	mov	word ptr ds:XMS_MOVE_DST_HANDLE, 0
	ror	cx, 4
@@4:	mov	word ptr ds:XMS_MOVE_DST_OFFSET, bx
	mov	word ptr ds:XMS_MOVE_DST_OFFSET+2, cx
	mov	ah, 0Bh
	nosmart
	lea	si, ds:MOVE_BLOCK
	smart
	call	dword ptr ds:XMS_ENTRY
	or	ax, ax
	jne	@@7
	stc
	jmp	short @@6
@@5:	shr	di, 1
	rcr	si, 1
	mov	word ptr ds:MOVE_SRC_BASE, ax
	mov	byte ptr ds:MOVE_SRC_BASE_HI, dl
	mov	word ptr ds:MOVE_DST_BASE, bx
	mov	byte ptr ds:MOVE_DST_BASE_HI, cl
	mov	cx, si
	nosmart
	lea	si, ds:MOVE_BLOCK
	smart
	push	ds
	pop	es
	mov	ah, 87h
	int	15h
	jae	@@7
@@6:	sbb	ax, ax
	stc
	jmp	short @@8
@@7:	xor	ax, ax
@@8:	pop	es
	pop	ds
	ret
	db	0	; to an even address
MEMORY_TEXT	ends
	end
