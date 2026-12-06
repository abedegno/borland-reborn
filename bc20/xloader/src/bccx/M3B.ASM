	.286p
	locals
	public	_KERNEL_START
	public	_KERNEL_INFO
	public	_KERNEL_CALL_03
	public	_KERNEL_CALL_05
	public	_KERNEL_CALL_10
	public	_KERNEL_CALL_11
	public	_KERNEL_CALL_14
	public	_KERNEL_CALL_15
	public	_KERNEL_CALL_24
	public	_KERNEL_CALL_25
	public	_LOAD_PROGRAM
	public	S6F2_START
	public	_DATA_START
DGROUP	group	_DATA,_BSS
	extrn	S46C_START:byte

; Fields of records outside the loader's own data.
PSP_ENVIRONMENT	equ	2Ch	; a PSP: the environment's segment
BIOS_MODEL	equ	0FFFEh	; F000:FFFE: the BIOS model byte
IVT_INT19	equ	64h	; 0:64h: INT 19h's vector
IVT_INT19_SEG	equ	66h	; 0:66h: INT 19h's segment, where a VDISK keeps its header
VDISK_HDR_NAME	equ	12h	; the VDISK header's name, "VDISK"
VDISK_HDR_FREE	equ	2Ch	; the VDISK header's first free extended memory address (24 bits)
BS_OEM_NAME	equ	3	; a boot sector: the OEM name ("VDISK" on a VDISK)
BS_SECTOR_SIZE	equ	0Bh	; a boot sector: bytes per sector
BS_SECTORS	equ	13h	; a boot sector: the number of sectors
; what _KERNEL_INFO returns a pointer to (MAIN.C's struct kernel_info); LOAD_KERNEL fills in
; where the kernel overlay is
KI_START_IP	equ	13h	; the overlay's entry
KI_START_CS	equ	15h
KI_LOAD_SEG	equ	17h	; the segment it is loaded at
KI_IMAGE_PARAS	equ	19h	; its size in paragraphs
KI_FILE_HANDLE	equ	1Bh	; the open file and the overlay's place in it, given when
KI_OVERLAY_POS	equ	1Dh	; KI_READS_OVERLAY is set
KI_READS_OVERLAY	equ	35h	; nonzero: the kernel reads the overlay itself (it is given the
			; handle and the loader forgets it); zero: LOAD_KERNEL reads it

S737	segment para public 'CODE'
	assume	cs:S737
; LOADER_DATA: the data of _LOAD_PROGRAM and of the EMS routines before it, which reach it
; through LOADER_DATA_SEG.
VDISK_SIGNATURE	db	'VDISK', 11 dup (0)	; compared with a VDISK's header and boot sector	;@07370
EMS_FRAME_SEG	dw	0	; 10h: the EMS page frame (INT 67h AH=41h)
EMS_HANDLE	dw	0FFFFh	; 12h: the EMS handle the EMS routines use, FFFFh for none
EMS_ARG	dw	0	; 14h: their caller's second argument, kept
EMS_PAGES	dw	0	; 16h: the unallocated EMS pages (AH=42h), or the caller's first argument
EMS_FLAGS	db	0	; 18h: 1 EMS found, 2 in use, 4 the handle was allocated here
EMS_VERSION	db	0	; 19h: the EMM's version (AH=46h), 32h or more
EXT_MEM_START	dd	0	; 1Ah: the extended memory the program may have: its start,
EXT_MEM_END	dd	0	; 1Eh: and its end (_LOAD_PROGRAM returns the difference)
LOADER_FLAGS	db	0	; 22h: 1 the memory has been looked for, 2 it is in use
XMS_ENTRY	dd	0	; 23h: the XMS driver's entry (INT 2Fh AX=4310h)
XMS_HANDLE	dw	0	; 27h: the XMS block's handle, 0 for none
XMS_BLOCK_BASE	dd	0	; 29h: the XMS block's linear address
; 2Dh: the block-move area: the XMS move structure (function 0Bh) when there is an XMS
; block, otherwise the GDT of INT 15h AH=87h, six descriptors (the source at 3Dh, the
; destination at 45h); its access bytes are the 93h and 92h in it.
MOVE_BLOCK	label	byte
XMS_MOVE_LENGTH	dd	0	; 2Dh
XMS_MOVE_SRC_HANDLE	dw	9300h	; 31h
XMS_MOVE_SRC_OFFSET	dd	0	; 33h
XMS_MOVE_DST_HANDLE	dw	0	; 37h
XMS_MOVE_DST_OFFSET	dd	9300h	; 39h
	dw	0FFFFh	; 3Dh: the source descriptor's limit
MOVE_SRC_BASE	dw	0	; 3Fh: its base
MOVE_SRC_BASE_HI	db	0, 92h, 0, 0
	dw	0FFFFh	; 45h: the destination descriptor's limit
MOVE_DST_BASE	dw	0	; 47h: its base
MOVE_DST_BASE_HI	db	0, 92h, 0, 0
	db	0, 0, 0, 0, 0, 93h, 0, 0, 0, 0, 0, 0, 0, 93h, 0, 0	; 4Dh: the last two
	db	35 dup (0)
S737	ends

S73F	segment para public 'CODE'
	assume	cs:S73F
; FAKE_VDISK: a VDISK header EXT_MEM_CLAIM (after _LOAD_PROGRAM) puts at
; INT 19h's segment to claim extended memory (VDISK_HDR_NAME, VDISK_HDR_FREE are its
; fields); INT 19h goes on to the old handler.
FAKE_VDISK	db	12h dup (0)	;@073F0
	db	'VDISK FAKE'	; 12h: VDISK_HDR_NAME
	db	16 dup (0)
FAKE_VDISK_FREE	db	0, 0, 0	; 2Ch: VDISK_HDR_FREE, the end of the memory claimed
OLD_INT19	dd	0	; 2Fh: the INT 19h vector it replaces
	db	0, 0, 0, 0, 1, 0, 0
FAKE_VDISK_BASE	db	0, 0, 0	; 3Ah: the start of the memory claimed
	db	0, 0
FAKE_INT19:	jmp	dword ptr cs:OLD_INT19	; 3Fh: INT 19h's new handler
	db	12 dup (0)
S73F	ends

S6F2	segment para public 'CODE'
	assume	cs:S6F2
S6F2_START	db	440h dup (0)	;@06F20
S6F2	ends

_DATA	segment byte public 'DATA'
_DATA_START	db	5 dup (0)	; after MAIN.C's data	;@07883
_DATA	ends

_BSS	segment word public 'BSS'
	db	4 dup (?)	; after MAIN.C's _BSS	;@07D9E
_BSS	ends

S47E	segment para public 'CODE'
	assume	cs:S47E

; KERNEL_STATE: the kernel stubs' state, the kernel's far entry, and the buffers for finding
; and loading the kernel. TKERNEL.EXE's driver has the same block (KERNEL_LINK+2, 310h
; higher, ../../tkernel/src/driver/M2.ASM), and the names are its names where it has them.
KERNEL_STATE	label	byte
KERNEL_UNLOCATED	db	0FFh	; 00: FFh until a kernel is found, resident or bound to the program	;@047E0
KERNEL_NOT_RESIDENT	db	0FFh	; 01: FFh unless a resident kernel answered (then it is not loaded)
KERNEL_SEARCH	dw	0FFFFh	; 02: how FIND_KERNEL looks: bit 0 INT 2Fh and AIA_OS, bit 1 the devices
	db	8 dup (0)
KERNEL_SEG_BOUND	dw	0	; 0Ch: the bound kernel's load segment (never read here)
KERNEL_SEG_LOADED	dw	0	; 0Eh: the loaded overlay's segment (never read here)
	db	4 dup (0)
OWN_EXE_HEADER	db	8 dup (0)	; 14h: the program's own EXE header (24h bytes)
OWN_HDR_PARAGRAPHS	dw	0	; 1Ch: its size in paragraphs
	db	1Ah dup (0)
OVERLAY_BYTES_LEFT	dd	0	; 38h: the overlay's bytes still to read
OVERLAY_IMAGE_SIZE	dd	0	; 3Ch: the overlay's load image size, from its EXE header
RELOC_BUFFER	dd	0	; 40h: a relocation read from the file
KERNEL_RELOC_BASE	dw	0	; 44h: the segment the relocations are moved by
KERNEL_BLOCK_SEG	dw	0FFFFh	; 46h: the DOS block kept for the overlay,
KERNEL_BLOCK_PARAS	dw	0	; 48h: its size in paragraphs,
KERNEL_KEEP_BLOCK	db	0	; 4Ah: and set while it is kept
KERNEL_FAR_ENTRY	dd	0	; 4Bh: the kernel's entry, which the stubs call: FIND_KERNEL takes it from a resident kernel's answer, LOAD_KERNEL_IMAGE sets it to the image's start segment:0
KERNEL_START_IP	dw	0	; 4Fh: the overlay's entry, from its EXE header
KERNEL_START_CS	dw	0	; 51h
KERNEL_FILE_POS	dd	0	; 53h: where LOAD_EXE_AT last sought
BIND_RECORD	label	byte	; 57h: the bind record after the program's own image (10h bytes):
BIND_SIGNATURE	dw	0, 0	; 57h: "AI"
BIND_KERNEL_POS	dd	0	; 5Bh: the kernel overlay's EXE header in the file, FFFFxxxx for none
BIND_IMAGE_POS	dd	0	; 5Fh: the kernel image's EXE header in the file
	db	4 dup (0)
KERNEL_HEADER	label	byte	; 67h: the EXE header LOAD_EXE_AT reads (24h bytes)
KHDR_SIGNATURE	dw	0	; 67h: "MZ"
KHDR_LAST_PAGE	dw	0	; 69h: bytes in the last page
KHDR_PAGES	dw	0	; 6Bh: pages
KHDR_RELOC_COUNT	dw	0	; 6Dh: relocations (counted down as they are read)
KHDR_HEADER_PARAS	dw	0	; 6Fh: header paragraphs
KHDR_MIN_ALLOC	dw	0	; 71h: minimum allocation
	dw	0, 0, 0, 0
KHDR_IP	dw	0	; 7Bh
KHDR_CS	dw	0	; 7Dh
KHDR_RELOC_OFFSET	dw	0	; 7Fh: where the relocations are
	db	0Ah dup (0)
KERNEL_EXTRA_PARAS	dw	0	; 8Bh: paragraphs added to the image's size
KERNEL_LOAD_SEG	dw	0	; 8Dh: the segment the overlay is loaded at
KERNEL_IMAGE_PARAS	dw	0	; 8Fh: the image's size in paragraphs
OWN_PATH	dd	0	; 91h: the program's own path (after its environment)
KERNEL_HANDLE	dw	0FFFFh	; 95h: the open file's handle, FFFFh when closed
EMM_DEVICE	db	'EMMXXXX0', 0	; 97h: the devices a resident kernel answers on
HB_DEVICE	db	'HUMMINGB', 0	; 0A0h
AIA_DEVICE	db	'AIA_OS  ', 0	; 0A9h: the name of the driver's own device header (TKERNEL's DRIVER_SIGNATURES)
IOCTL_BUFFER	db	8 dup (0)	; 0B2h: the answer to subfunction 82h: 4149h, 4842h ("IABH") and the kernel's far entry (SVC_ENTRY)

; FIND_KERNEL: a resident kernel (TKERNEL.EXE's driver) looked for, as far as KERNEL_SEARCH
; allows. QUERY_KERNEL_RESIDENT is called first and its answer dropped. Then INT 2Fh AX FBA1h, BX 82h (@@11); then the devices EMMXXXX0 and HUMMINGB (bit 1)
; and AIA_OS (bit 0) opened in turn and given an IOCTL write (4403h) of subfunction 82h (@@5;
; its result is not checked, and the buffer is not cleared first). An answer that starts "IABH"
; (4149h, 4842h) is the driver's: its far entry, SVC_ENTRY, is taken from the answer's third and
; fourth words into KERNEL_FAR_ENTRY, KERNEL_UNLOCATED and KERNEL_NOT_RESIDENT are cleared, and
; carry is set (in @@5 and @@11) to end the search. Unlike TKERNEL's FIND_RESIDENT_KERNEL, which
; asks subfunction 81h and may leave its device open, every device opened here is closed.
FIND_KERNEL:	push	dx	;@0489A
	push	ds	;@0489B
	call	QUERY_KERNEL_RESIDENT	;@0489C
	push	cs	;@0489F
	pop	ds	;@048A0
	test	word ptr cs:KERNEL_SEARCH, 1	;@048A1
	je	@@1	;@048A8
	mov	ax, 0FBA1h	;@048AA
	call	@@11	;@048AD
	jb	@@4	;@048B0
@@1:	test	word ptr cs:KERNEL_SEARCH, 2	;@048B2
	je	@@2	;@048B9
	mov	dx, offset EMM_DEVICE	;@048BB
	call	@@5	;@048BE
	jb	@@4	;@048C1
@@2:	test	word ptr cs:KERNEL_SEARCH, 2	;@048C3
	je	@@3	;@048CA
	mov	dx, offset HB_DEVICE	;@048CC
	call	@@5	;@048CF
	jb	@@4	;@048D2
@@3:	test	word ptr cs:KERNEL_SEARCH, 1	;@048D4
	je	@@4	;@048DB
	mov	dx, offset AIA_DEVICE	;@048DD
	call	@@5	;@048E0
	jb	@@4	;@048E3
@@4:	pop	ds	;@048E5
	pop	dx	;@048E6
	ret	;@048E7
@@5:	push	ax	;@048E8
	push	bx	;@048E9
	push	cx	;@048EA
	push	dx	;@048EB
	push	si	;@048EC
	xor	ax, ax	;@048ED
	mov	ah, 3Dh	;@048EF
	int	21h	;@048F1
	jae	@@6	;@048F3
	jmp	@@9	;@048F5
@@6:	mov	bx, ax	;@048F8
	mov	al, 3	;@048FA
	mov	cx, 8	;@048FC
	mov	dx, offset IOCTL_BUFFER	;@048FF
	mov	si, dx	;@04902
	mov	byte ptr [si], 82h	;@04904
	mov	ah, 44h	;@04907
	int	21h	;@04909
	mov	cx, 0	;@0490B
	mov	ax, word ptr ds:IOCTL_BUFFER	;@0490E
	cmp	ax, 4149h	;@04911
	jne	@@7	;@04914
	mov	ax, word ptr ds:IOCTL_BUFFER+2	;@04916
	cmp	ax, 4842h	;@04919
	jne	@@7	;@0491C
	mov	ax, word ptr ds:IOCTL_BUFFER+4	;@0491E
	mov	word ptr ds:KERNEL_FAR_ENTRY, ax	;@04921
	mov	ax, word ptr ds:IOCTL_BUFFER+6	;@04924
	mov	word ptr ds:KERNEL_FAR_ENTRY+2, ax	;@04927
	mov	byte ptr cs:KERNEL_UNLOCATED, 0	;@0492A
	mov	byte ptr cs:KERNEL_NOT_RESIDENT, 0	;@04930
	mov	cx, 0FFFFh	;@04936
@@7:	mov	ah, 3Eh	;@04939
	int	21h	;@0493B
	cmp	cx, 0	;@0493D
	jne	@@8	;@04940
	jmp	short @@9	;@04942
@@8:	stc	;@04944
	jmp	short @@10	;@04945
@@9:	clc	;@04947
@@10:	pop	si	;@04948
	pop	dx	;@04949
	pop	cx	;@0494A
	pop	bx	;@0494B
	pop	ax	;@0494C
	ret	;@0494D
@@11:	push	bx	;@0494E
	push	es	;@0494F
	push	di	;@04950
	mov	word ptr ds:IOCTL_BUFFER, 0	;@04951
	mov	word ptr ds:IOCTL_BUFFER+2, 0	;@04957
	mov	bx, 82h	;@0495D
	push	cs	;@04960
	pop	es	;@04961
	mov	di, offset IOCTL_BUFFER	;@04962
	int	2Fh	;@04965
	jae	@@13	;@04967
@@12:	clc	;@04969
	jmp	short @@14	;@0496A
@@13:	cmp	word ptr ds:IOCTL_BUFFER, 4149h	;@0496C
	jne	@@12	;@04972
	cmp	word ptr ds:IOCTL_BUFFER+2, 4842h	;@04974
	jne	@@12	;@0497A
	mov	ax, word ptr ds:IOCTL_BUFFER+4	;@0497C
	mov	word ptr ds:KERNEL_FAR_ENTRY, ax	;@0497F
	mov	ax, word ptr ds:IOCTL_BUFFER+6	;@04982
	mov	word ptr ds:KERNEL_FAR_ENTRY+2, ax	;@04985
	mov	byte ptr cs:KERNEL_UNLOCATED, 0	;@04988
	mov	byte ptr cs:KERNEL_NOT_RESIDENT, 0	;@0498E
	stc	;@04994
@@14:	pop	di	;@04995
	pop	es	;@04996
	pop	bx	;@04997
	ret	;@04998

; ENSURE_KERNEL_LOADED: the kernel image bound into the program's own file loaded (called by the
; stubs while KERNEL_UNLOCATED is set): carry when the file has no usable bind record
; (FIND_KERNEL_FILE); else LOAD_KERNEL_IMAGE, its load segment kept in KERNEL_SEG_BOUND, carry
; clear.
ENSURE_KERNEL_LOADED:	push	ds	;@04999
	push	es	;@0499A
	push	si	;@0499B
	push	di	;@0499C
	push	cs	;@0499D
	pop	ds	;@0499E
	call	FIND_KERNEL_FILE	;@0499F
	jae	@@1	;@049A2
	pop	di	;@049A4
	pop	si	;@049A5
	pop	es	;@049A6
	pop	ds	;@049A7
	ret	;@049A8
@@1:	call	LOAD_KERNEL_IMAGE	;@049A9
	mov	ax, word ptr ds:KERNEL_LOAD_SEG	;@049AC
	mov	word ptr cs:KERNEL_SEG_BOUND, ax	;@049AF
	clc	;@049B3
	pop	di	;@049B4
	pop	si	;@049B5
	pop	es	;@049B6
	pop	ds	;@049B7
	ret	;@049B8

; LOAD_EXE_AT: the EXE file KERNEL_HANDLE loaded from file position AX:BX (kept in
; KERNEL_FILE_POS): its header read into KHDR_* and checked ("MZ"), then the image loaded and
; relocated (LOAD_EXE_IMAGE); AX:BX = its start address (KHDR_CS moved by the load segment,
; KHDR_IP). Errors end the program ("seek error", "Failed reading header", "Not an exe file
; signature"). The same code as TKERNEL's LOAD_EXE_AT.
LOAD_EXE_AT:	push	es	;@049B9
	push	ds	;@049BA
	push	si	;@049BB
	mov	word ptr ds:KERNEL_FILE_POS, bx	;@049BC
	mov	word ptr ds:KERNEL_FILE_POS+2, ax	;@049C0
	mov	cx, ax	;@049C3
	mov	dx, bx	;@049C5
	mov	bx, word ptr ds:KERNEL_HANDLE	;@049C7
	xor	al, al	;@049CB
	mov	ah, 42h	;@049CD
	int	21h	;@049CF
	jae	@@2	;@049D1
	push	cs	;@049D3
	pop	ds	;@049D4
	jmp	@@1	;@049D5
MSG_SEEK_ERROR	equ	$
	db	'seek error$'	;@049D8
@@1:	mov	dx, offset MSG_SEEK_ERROR	;@049E3
	jmp	FATAL_MESSAGE	;@049E6
@@2:	mov	cx, 24h	;@049E9
	mov	dx, offset KERNEL_HEADER	;@049EC
	mov	ah, 3Fh	;@049EF
	int	21h	;@049F1
	jae	@@4	;@049F3
	push	cs	;@049F5
	pop	ds	;@049F6
	jmp	@@3	;@049F7
MSG_FAILED_READING_HEADER	equ	$
	db	'Failed reading header$'	;@049FA
@@3:	mov	dx, offset MSG_FAILED_READING_HEADER	;@04A10
	jmp	FATAL_MESSAGE	;@04A13
@@4:	mov	ax, word ptr ds:KHDR_SIGNATURE	;@04A16
	cmp	ax, 5A4Dh	;@04A19
	je	@@6	;@04A1C
	push	cs	;@04A1E
	pop	ds	;@04A1F
	jmp	@@5	;@04A20
MSG_NOT_AN_EXE_FILE_SIGNATURE	equ	$
	db	'Not an exe file signature$'	;@04A23
@@5:	mov	dx, offset MSG_NOT_AN_EXE_FILE_SIGNATURE	;@04A3D
	jmp	FATAL_MESSAGE	;@04A40
@@6:	call	LOAD_EXE_IMAGE	;@04A43
	mov	ax, word ptr ds:KHDR_CS	;@04A46
	add	ax, word ptr ds:KERNEL_LOAD_SEG	;@04A49
	mov	bx, word ptr ds:KHDR_IP	;@04A4D
	pop	si	;@04A51
	pop	ds	;@04A52
	pop	es	;@04A53
	ret	;@04A54

; FATAL_MESSAGE: the "$"-ended message DX printed, and the program ended.
FATAL_MESSAGE:	mov	ah, 9	;@04A55
	int	21h	;@04A57
	mov	ah, 4Ch	;@04A59
	int	21h	;@04A5B
	hlt	;@04A5D

; LOAD_EXE_IMAGE: the image of the EXE whose header is in KHDR_* loaded: its size (and
; KHDR_MIN_ALLOC) in KERNEL_IMAGE_PARAS; a DOS block for it (the kept one, KERNEL_BLOCK_SEG, when
; KERNEL_KEEP_BLOCK is set and its size is the same; else allocated through DOS_ALLOC_HOOK and
; DOS_FREE_HOOK), made KERNEL_LOAD_SEG and KERNEL_RELOC_BASE; the image read into it in pieces
; of 2000h bytes; then its relocations applied, one read each (the seek to them not checked).
; Errors end the program. TKERNEL's LOAD_EXE_IMAGE is the same code, but it calls DOS directly
; and also stores a new block's segment in its KERNEL_ENTRY.
LOAD_EXE_IMAGE:	call	@@4	;@04A5E
	call	@@13	;@04A61
	call	@@24	;@04A64
	ret	;@04A67
@@1:	mov	bx, word ptr ds:KHDR_HEADER_PARAS	;@04A68
	mov	al, 4	;@04A6C
	call	SHIFT_LEFT_32	;@04A6E
	push	ax	;@04A71
	push	bx	;@04A72
	mov	bx, word ptr ds:KHDR_PAGES	;@04A73
	cmp	word ptr ds:KHDR_LAST_PAGE, 0	;@04A77
	jne	@@2	;@04A7C
	mov	al, 9	;@04A7E
	call	SHIFT_LEFT_32	;@04A80
	jmp	@@3	;@04A83
@@2:	dec	bx	;@04A86
	mov	al, 9	;@04A87
	call	SHIFT_LEFT_32	;@04A89
	add	bx, word ptr ds:KHDR_LAST_PAGE	;@04A8C
	adc	ax, 0	;@04A90
@@3:	pop	dx	;@04A93
	pop	cx	;@04A94
	sub	bx, dx	;@04A95
	sbb	ax, cx	;@04A97
	ret	;@04A99
@@4:	push	es	;@04A9A
	call	@@1	;@04A9B
	mov	word ptr ds:OVERLAY_IMAGE_SIZE, bx	;@04A9E
	mov	word ptr ds:OVERLAY_IMAGE_SIZE+2, ax	;@04AA2
	push	ax	;@04AA5
	push	bx	;@04AA6
	mov	bx, word ptr ds:KHDR_MIN_ALLOC	;@04AA7
	mov	al, 4	;@04AAB
	call	SHIFT_LEFT_32	;@04AAD
	pop	dx	;@04AB0
	pop	cx	;@04AB1
	add	bx, dx	;@04AB2
	adc	ax, cx	;@04AB4
	add	bx, 0Fh	;@04AB6
	adc	ax, 0	;@04AB9
	push	cx	;@04ABC
	mov	cl, 4	;@04ABD
	call	SHIFT_RIGHT_32	;@04ABF
	pop	cx	;@04AC2
	mov	word ptr ds:KERNEL_IMAGE_PARAS, bx	;@04AC3
	add	bx, word ptr ds:KERNEL_EXTRA_PARAS	;@04AC7
	mov	cx, bx	;@04ACB
	cmp	byte ptr ds:KERNEL_KEEP_BLOCK, 0	;@04ACD
	jne	@@5	;@04AD2
	jmp	@@9	;@04AD4
@@5:	mov	ax, word ptr ds:KERNEL_BLOCK_PARAS	;@04AD7
	cmp	ax, 0	;@04ADA
	jne	@@6	;@04ADD
	jmp	@@9	;@04ADF
@@6:	sub	ax, bx	;@04AE2
	jne	@@7	;@04AE4
	mov	ax, word ptr ds:KERNEL_BLOCK_SEG	;@04AE6
	jmp	@@11	;@04AE9
	jmp	@@9	; (not reached)	;@04AEC
@@7:	mov	ax, word ptr ds:KERNEL_BLOCK_SEG	;@04AEF
	mov	es, ax	;@04AF2
	mov	ah, 49h	;@04AF4
	nosmart
	call	far ptr DOS_FREE_HOOK	;@04AF6
	smart
	jae	@@9	;@04AFB
	push	cs	;@04AFD
	pop	ds	;@04AFE
	jmp	@@8	;@04AFF
MSG_PROBLEM_RELEASING_MEMORY	equ	$
	db	'Problem releasing memory$'	;@04B02
@@8:	mov	dx, offset MSG_PROBLEM_RELEASING_MEMORY	;@04B1B
	jmp	FATAL_MESSAGE	;@04B1E
@@9:	mov	ah, 48h	;@04B21
	nosmart
	call	far ptr DOS_ALLOC_HOOK	;@04B23
	smart
	jae	@@11	;@04B28
	push	cs	;@04B2A
	pop	ds	;@04B2B
	jmp	@@10	;@04B2C
MSG_NO_OVERLAY_MEMORY	equ	$
	db	'Insufficient memory to load overlay$'	;@04B2F
@@10:	mov	dx, offset MSG_NO_OVERLAY_MEMORY	;@04B53
	jmp	FATAL_MESSAGE	;@04B56
@@11:	cmp	byte ptr ds:KERNEL_KEEP_BLOCK, 0	;@04B59
	je	@@12	;@04B5E
	mov	word ptr ds:KERNEL_BLOCK_SEG, ax	;@04B60
	mov	word ptr ds:KERNEL_BLOCK_PARAS, cx	;@04B63
@@12:	mov	word ptr ds:KERNEL_LOAD_SEG, ax	;@04B67
	mov	word ptr ds:KERNEL_RELOC_BASE, ax	;@04B6A
	pop	es	;@04B6D
	ret	;@04B6E
@@13:	push	ds	;@04B6F
	mov	bx, word ptr ds:KERNEL_FILE_POS	;@04B70
	mov	ax, word ptr ds:KERNEL_FILE_POS+2	;@04B74
	push	ax	;@04B77
	push	bx	;@04B78
	mov	bx, word ptr ds:KHDR_HEADER_PARAS	;@04B79
	xor	ax, ax	;@04B7D
	mov	al, 4	;@04B7F
	call	SHIFT_LEFT_32	;@04B81
	pop	dx	;@04B84
	pop	cx	;@04B85
	add	bx, dx	;@04B86
	adc	ax, cx	;@04B88
	mov	cx, ax	;@04B8A
	mov	dx, bx	;@04B8C
	xor	al, al	;@04B8E
	mov	bx, word ptr ds:KERNEL_HANDLE	;@04B90
	mov	ah, 42h	;@04B94
	int	21h	;@04B96
	jae	@@15	;@04B98
	push	cs	;@04B9A
	pop	ds	;@04B9B
	jmp	@@14	;@04B9C
MSG_CANNOT_LOAD_OVERLAY	equ	$
	db	'Cannot load kernel overlay$'	;@04B9F
@@14:	mov	dx, offset MSG_CANNOT_LOAD_OVERLAY	;@04BBA
	jmp	FATAL_MESSAGE	;@04BBD
@@15:	mov	ax, word ptr ds:KERNEL_LOAD_SEG	;@04BC0
	mov	ds, ax	;@04BC3
	mov	bx, word ptr cs:OVERLAY_IMAGE_SIZE	;@04BC5
	mov	ax, word ptr cs:OVERLAY_IMAGE_SIZE+2	;@04BCA
	mov	word ptr cs:OVERLAY_BYTES_LEFT, bx	;@04BCE
	mov	word ptr cs:OVERLAY_BYTES_LEFT+2, ax	;@04BD3
@@16:	mov	bx, word ptr cs:OVERLAY_BYTES_LEFT	;@04BD7
	mov	ax, word ptr cs:OVERLAY_BYTES_LEFT+2	;@04BDC
	push	ax	;@04BE0
	push	bx	;@04BE1
	mov	bx, 2000h	;@04BE2
	xor	ax, ax	;@04BE5
	pop	dx	;@04BE7
	pop	cx	;@04BE8
	cmp	cx, ax	;@04BE9
	jne	@@17	;@04BEB
	cmp	dx, bx	;@04BED
	jae	@@18	;@04BEF
	mov	bx, dx	;@04BF1
	jmp	short @@18	;@04BF3
@@17:	ja	@@18	;@04BF5
	mov	ax, cx	;@04BF7
	mov	bx, dx	;@04BF9
@@18:	xor	cx, cx	;@04BFB
	mov	cx, bx	;@04BFD
	mov	bx, word ptr cs:KERNEL_HANDLE	;@04BFF
	xor	dx, dx	;@04C04
	mov	ah, 3Fh	;@04C06
	int	21h	;@04C08
	jae	@@20	;@04C0A
	push	cs	;@04C0C
	pop	ds	;@04C0D
	jmp	@@19	;@04C0E
MSG_CANNOT_READ_OVERLAY	equ	$
	db	'Cannot read kernel overlay$'	;@04C11
@@19:	mov	dx, offset MSG_CANNOT_READ_OVERLAY	;@04C2C
	jmp	FATAL_MESSAGE	;@04C2F
@@20:	cmp	ax, cx	;@04C32
	je	@@22	;@04C34
	push	cs	;@04C36
	pop	ds	;@04C37
	jmp	@@21	;@04C38
MSG_OVERLAY_READ_ERROR	equ	$
	db	'Error reading kernel overlay$'	;@04C3B
@@21:	mov	dx, offset MSG_OVERLAY_READ_ERROR	;@04C58
	jmp	FATAL_MESSAGE	;@04C5B
@@22:	mov	bx, cx	;@04C5E
	xor	ax, ax	;@04C60
	push	ax	;@04C62
	push	bx	;@04C63
	mov	ax, ds	;@04C64
	add	ax, 200h	;@04C66
	mov	ds, ax	;@04C69
	mov	bx, word ptr cs:OVERLAY_BYTES_LEFT	;@04C6B
	mov	ax, word ptr cs:OVERLAY_BYTES_LEFT+2	;@04C70
	pop	dx	;@04C74
	pop	cx	;@04C75
	sub	bx, dx	;@04C76
	sbb	ax, cx	;@04C78
	mov	word ptr cs:OVERLAY_BYTES_LEFT, bx	;@04C7A
	mov	word ptr cs:OVERLAY_BYTES_LEFT+2, ax	;@04C7F
	or	ax, bx	;@04C83
	je	@@23	;@04C85
	jmp	@@16	;@04C87
@@23:	pop	ds	;@04C8A
	ret	;@04C8B
@@24:	mov	bx, word ptr ds:KERNEL_FILE_POS	;@04C8C
	mov	ax, word ptr ds:KERNEL_FILE_POS+2	;@04C90
	push	ax	;@04C93
	push	bx	;@04C94
	xor	ax, ax	;@04C95
	mov	bx, word ptr ds:KHDR_RELOC_OFFSET	;@04C97
	pop	dx	;@04C9B
	pop	cx	;@04C9C
	add	bx, dx	;@04C9D
	adc	ax, cx	;@04C9F
	mov	cx, ax	;@04CA1
	mov	dx, bx	;@04CA3
	mov	bx, word ptr ds:KERNEL_HANDLE	;@04CA5
	xor	ax, ax	;@04CA9
	mov	ah, 42h	;@04CAB
	int	21h	;@04CAD
@@25:	mov	dx, word ptr ds:KHDR_RELOC_COUNT	;@04CAF
	cmp	dx, 0	;@04CB3
	jne	@@26	;@04CB6
	ret	;@04CB8
@@26:	xor	cx, cx	;@04CB9
	mov	cx, 1	;@04CBB
	cmp	dx, cx	;@04CBE
	jge	@@27	;@04CC0
	mov	cx, dx	;@04CC2
@@27:	sub	word ptr ds:KHDR_RELOC_COUNT, cx	;@04CC4
	shl	cx, 1	;@04CC8
	shl	cx, 1	;@04CCA
	mov	dx, offset RELOC_BUFFER	;@04CCC
	mov	bx, word ptr ds:KERNEL_HANDLE	;@04CCF
	mov	ah, 3Fh	;@04CD3
	int	21h	;@04CD5
	jae	@@29	;@04CD7
	push	cs	;@04CD9
	pop	ds	;@04CDA
	jmp	@@28	;@04CDB
MSG_RELOC_READ_ERROR	equ	$
	db	'Error reading relocation data$'	;@04CDE
@@28:	mov	dx, offset MSG_RELOC_READ_ERROR	;@04CFC
	jmp	FATAL_MESSAGE	;@04CFF
@@29:	cmp	ax, cx	;@04D02
	jge	@@31	;@04D04
	push	cs	;@04D06
	pop	ds	;@04D07
	jmp	@@30	;@04D08
MSG_RELOC_READ_ERROR_2	equ	$
	db	'Error reading relocation data$'	;@04D0B
@@30:	mov	dx, offset MSG_RELOC_READ_ERROR_2	;@04D29
	jmp	FATAL_MESSAGE	;@04D2C
@@31:	shr	cx, 1	;@04D2F
	shr	cx, 1	;@04D31
	xor	bx, bx	;@04D33
	mov	dx, word ptr ds:KERNEL_RELOC_BASE	;@04D35
@@32:	mov	si, word ptr ds:[bx+RELOC_BUFFER]	;@04D39
	mov	ax, word ptr ds:[bx+RELOC_BUFFER+2]	;@04D3D
	add	ax, dx	;@04D41
	mov	es, ax	;@04D43
	add	word ptr es:[si], dx	;@04D45
	add	bx, 4	;@04D48
	sub	cx, 1	;@04D4B
	jne	@@32	;@04D4E
	jmp	@@25	;@04D50

; LOAD_KERNEL: the kernel overlay bound into the program's own file loaded: the file opened if it
; is not (OPEN_KERNEL); the kernel_info block got by _KERNEL_INFO (function 19h). When its
; KI_READS_OVERLAY byte is 0 the overlay at BIND_KERNEL_POS is loaded into a kept DOS block
; (LOAD_EXE_AT) and its start, load segment and paragraphs are put in KI_START_IP/CS,
; KI_LOAD_SEG and KI_IMAGE_PARAS and in KERNEL_START_IP/CS and KERNEL_SEG_LOADED, and the file is
; closed; else the open handle and BIND_KERNEL_POS are put in KI_FILE_HANDLE and KI_OVERLAY_POS
; for the overlay to be read later, and KERNEL_HANDLE is forgotten. As TKERNEL's LOAD_KERNEL.
LOAD_KERNEL:	push	ds	;@04D53
	push	es	;@04D54
	push	si	;@04D55
	push	cs	;@04D56
	pop	ds	;@04D57
	cmp	word ptr ds:KERNEL_HANDLE, -1	;@04D58
	jne	@@1	;@04D5D
	call	OPEN_KERNEL	;@04D5F
@@1:	nosmart	;@04D62
	call	far ptr _KERNEL_INFO
	smart
	mov	si, ax	;@04D67
	mov	es, dx	;@04D69
	cmp	byte ptr es:[si+KI_READS_OVERLAY], 0	;@04D6B
	jne	@@2	;@04D70
	call	@@4	;@04D72
	call	CLOSE_KERNEL	;@04D75
	jmp	@@3	;@04D78
@@2:	mov	ax, word ptr ds:KERNEL_HANDLE	;@04D7B
	mov	word ptr es:[si+KI_FILE_HANDLE], ax	;@04D7E
	mov	bx, word ptr ds:BIND_KERNEL_POS	;@04D82
	mov	ax, word ptr ds:BIND_KERNEL_POS+2	;@04D86
	mov	word ptr es:[si+KI_OVERLAY_POS], bx	;@04D89
	mov	word ptr es:[si+KI_OVERLAY_POS+2], ax	;@04D8D
	mov	word ptr ds:KERNEL_HANDLE, 0FFFFh	;@04D91
@@3:	pop	si	;@04D97
	pop	es	;@04D98
	pop	ds	;@04D99
	ret	;@04D9A
@@4:	mov	bx, word ptr ds:BIND_KERNEL_POS	;@04D9B
	mov	ax, word ptr ds:BIND_KERNEL_POS+2	;@04D9F
	mov	byte ptr cs:KERNEL_KEEP_BLOCK, 1	;@04DA2
	call	LOAD_EXE_AT	;@04DA8
	mov	byte ptr cs:KERNEL_KEEP_BLOCK, 0	;@04DAB
	mov	word ptr ds:KERNEL_START_IP, bx	;@04DB1
	mov	word ptr ds:KERNEL_START_CS, ax	;@04DB5
	mov	word ptr es:[si+KI_START_IP], bx	;@04DB8
	mov	word ptr es:[si+KI_START_CS], ax	;@04DBC
	mov	ax, word ptr cs:KERNEL_LOAD_SEG	;@04DC0
	mov	word ptr es:[si+KI_LOAD_SEG], ax	;@04DC4
	mov	word ptr cs:KERNEL_SEG_LOADED, ax	;@04DC8
	mov	ax, word ptr cs:KERNEL_IMAGE_PARAS	;@04DCC
	mov	word ptr es:[si+KI_IMAGE_PARAS], ax	;@04DD0
	ret	;@04DD4

; READ_BIND_RECORD: the program's own EXE header read (OWN_EXE_HEADER, "MZ") and the binder's
; record 200h bytes before the header's end read into BIND_RECORD (10h bytes: "AI",
; BIND_KERNEL_POS, BIND_IMAGE_POS); AX 0 when it is there, FFFFh when not (or on a DOS error).
READ_BIND_RECORD:	mov	dx, offset OWN_EXE_HEADER	;@04DD5
	mov	cx, 24h	;@04DD8
	mov	bx, word ptr ds:KERNEL_HANDLE	;@04DDB
	mov	ah, 3Fh	;@04DDF
	int	21h	;@04DE1
	jae	@@1	;@04DE3
	jmp	@@7	;@04DE5
@@1:	mov	bx, dx	;@04DE8
	mov	ax, word ptr [bx]	;@04DEA
	cmp	ax, 5A4Dh	;@04DEC
	je	@@2	;@04DEF
	jmp	@@7	;@04DF1
@@2:	mov	bx, word ptr ds:OWN_HDR_PARAGRAPHS	;@04DF4
	cmp	bx, 20h	;@04DF8
	jg	@@3	;@04DFB
	jmp	@@7	;@04DFD
@@3:	sub	bx, 20h	;@04E00
	mov	al, 4	;@04E03
	call	SHIFT_LEFT_32	;@04E05
	mov	cx, ax	;@04E08
	mov	dx, bx	;@04E0A
	xor	al, al	;@04E0C
	mov	bx, word ptr ds:KERNEL_HANDLE	;@04E0E
	mov	ah, 42h	;@04E12
	int	21h	;@04E14
	jae	@@4	;@04E16
	jmp	@@7	;@04E18
@@4:	mov	cx, 10h	;@04E1B
	mov	dx, offset BIND_RECORD	;@04E1E
	mov	ah, 3Fh	;@04E21
	int	21h	;@04E23
	jae	@@5	;@04E25
	jmp	@@7	;@04E27
@@5:	cmp	word ptr ds:BIND_SIGNATURE, 4941h	;@04E2A
	je	@@6	;@04E30
	jmp	@@7	;@04E32
@@6:	mov	ax, 0	;@04E35
	jmp	@@8	;@04E38
@@7:	mov	ax, 0FFFFh	;@04E3B
@@8:	ret	;@04E3E

; LOAD_KERNEL_IMAGE: the kernel image at BIND_IMAGE_POS in the program's own file loaded
; (LOAD_EXE_AT, its block not kept); KERNEL_FAR_ENTRY set to its start segment (KHDR_CS moved by
; the load segment) with offset 0, and KERNEL_UNLOCATED cleared.
LOAD_KERNEL_IMAGE:	mov	word ptr ds:KERNEL_EXTRA_PARAS, 0	;@04E3F
	mov	bx, word ptr ds:BIND_IMAGE_POS	;@04E45
	mov	ax, word ptr ds:BIND_IMAGE_POS+2	;@04E49
	call	LOAD_EXE_AT	;@04E4C
	xor	bx, bx	;@04E4F
	mov	word ptr ds:KERNEL_FAR_ENTRY, bx	;@04E51
	mov	word ptr ds:KERNEL_FAR_ENTRY+2, ax	;@04E55
	mov	byte ptr ds:KERNEL_UNLOCATED, 0	;@04E58
	ret	;@04E5D

; PROGRAM_PATH: AX:BX = the program's own path, after its environment.
PROGRAM_PATH:	push	es	;@04E5E
	mov	ah, 62h	;@04E5F
	int	21h	;@04E61
	mov	es, bx	;@04E63
	mov	ax, word ptr es:[PSP_ENVIRONMENT]	;@04E65
	mov	es, ax	;@04E69
	xor	di, di	;@04E6B
	xor	al, al	;@04E6D
@@1:	mov	cx, 0FFFFh	;@04E6F
	repne scasb	;@04E72
	cmp	al, byte ptr es:[di]	;@04E74
	je	@@2	;@04E77
	jmp	@@1	;@04E79
@@2:	add	di, 3	;@04E7B
	mov	ax, es	;@04E7E
	mov	bx, di	;@04E80
	pop	es	;@04E82
	ret	;@04E83

; OPEN_OWN_FILE: the program's own file opened (OWN_PATH, from PROGRAM_PATH) and its bind record
; read (READ_BIND_RECORD): AX = the handle (left open in KERNEL_HANDLE) when there is a record
; with both a kernel position and an image position (the high words not FFFFh); else the file
; closed and AX FFFFh (TKERNEL's version does not test BIND_IMAGE_POS). A harmless bug, as in
; TKERNEL: the pop es at its end has no push and takes the return address of call @@1, so the
; ret returns straight to the caller with ES a code offset.
OPEN_OWN_FILE:	call	PROGRAM_PATH	;@04E84
	mov	word ptr ds:OWN_PATH, bx	;@04E87
	mov	word ptr ds:OWN_PATH+2, ax	;@04E8B
	call	@@1	;@04E8E
	ret	;@04E91
@@1:	mov	bx, word ptr ds:OWN_PATH	;@04E92
	mov	ax, word ptr ds:OWN_PATH+2	;@04E96
	push	ds	;@04E99
	mov	ds, ax	;@04E9A
	mov	dx, bx	;@04E9C
	xor	al, al	;@04E9E
	mov	ah, 3Dh	;@04EA0
	int	21h	;@04EA2
	pop	ds	;@04EA4
	jae	@@2	;@04EA5
	mov	ax, 0FFFFh	;@04EA7
	jmp	@@8	;@04EAA
@@2:	mov	word ptr ds:KERNEL_HANDLE, ax	;@04EAD
	mov	bx, ax	;@04EB0
	call	READ_BIND_RECORD	;@04EB2
	cmp	ax, 0FFFFh	;@04EB5
	jne	@@3	;@04EB8
	jmp	@@6	;@04EBA
@@3:	mov	bx, word ptr ds:BIND_KERNEL_POS	;@04EBD
	mov	ax, word ptr ds:BIND_KERNEL_POS+2	;@04EC1
	cmp	ax, 0FFFFh	;@04EC4
	jne	@@4	;@04EC7
	jmp	@@6	;@04EC9
@@4:	mov	bx, word ptr ds:BIND_IMAGE_POS	;@04ECC
	mov	ax, word ptr ds:BIND_IMAGE_POS+2	;@04ED0
	cmp	ax, 0FFFFh	;@04ED3
	jne	@@5	;@04ED6
	jmp	@@6	;@04ED8
@@5:	jmp	@@7	;@04EDB
@@6:	mov	bx, word ptr ds:KERNEL_HANDLE	;@04EDE
	mov	ah, 3Eh	;@04EE2
	int	21h	;@04EE4
	mov	ax, 0FFFFh	;@04EE6
	jmp	@@8	;@04EE9
@@7:	mov	ax, word ptr ds:KERNEL_HANDLE	;@04EEC
@@8:	pop	es	;@04EEF
	ret	;@04EF0

; QUERY_KERNEL_RESIDENT: the resident kernel's INT 21h hook asked (AH=2Bh with CX:DX = "AI?A");
; the answer is not used (every register is restored and both branches go on).
QUERY_KERNEL_RESIDENT:	push	ax	;@04EF1
	push	bx	;@04EF2
	push	cx	;@04EF3
	push	dx	;@04EF4
	mov	cx, 4149h	;@04EF5
	mov	dx, 413Fh	;@04EF8
	mov	ah, 2Bh	;@04EFB
	int	21h	;@04EFD
	cmp	al, 0FFh	;@04EFF
	jne	@@1	;@04F01
	jmp	@@1	;@04F03
@@1:	pop	dx	;@04F06
	pop	cx	;@04F07
	pop	bx	;@04F08
	pop	ax	;@04F09
	ret	;@04F0A

; FIND_KERNEL_FILE: carry unless the kernel is found in the program's own file.
FIND_KERNEL_FILE:	call	QUERY_KERNEL_RESIDENT	;@04F0B
	call	OPEN_OWN_FILE	;@04F0E
	cmp	ax, 0FFFFh	;@04F11
	je	@@1	;@04F14
	clc	;@04F16
	ret	;@04F17
@@1:	stc	;@04F18
	ret	;@04F19

; OPEN_KERNEL: the kernel file opened ("Cannot open kernel").
OPEN_KERNEL:	mov	bx, word ptr ds:OWN_PATH	;@04F1A
	mov	ax, word ptr ds:OWN_PATH+2	;@04F1E
	push	ds	;@04F21
	mov	ds, ax	;@04F22
	mov	dx, bx	;@04F24
	xor	al, al	;@04F26
	mov	ah, 3Dh	;@04F28
	int	21h	;@04F2A
	jae	@@2	;@04F2C
	push	cs	;@04F2E
	pop	ds	;@04F2F
	jmp	@@1	;@04F30
MSG_CANNOT_OPEN_KERNEL	equ	$
	db	'Cannot open kernel$'	;@04F33
@@1:	mov	dx, offset MSG_CANNOT_OPEN_KERNEL	;@04F46
	jmp	FATAL_MESSAGE	;@04F49
@@2:	pop	ds	;@04F4C
	mov	word ptr ds:KERNEL_HANDLE, ax	;@04F4D
	ret	;@04F50

; CLOSE_KERNEL: the kernel file closed ("Error closing file").
CLOSE_KERNEL:	mov	bx, word ptr ds:KERNEL_HANDLE	;@04F51
	cmp	bx, -1	;@04F55
	je	@@3	;@04F58
	mov	ah, 3Eh	;@04F5A
	int	21h	;@04F5C
	jae	@@2	;@04F5E
	push	cs	;@04F60
	pop	ds	;@04F61
	jmp	@@1	;@04F62
MSG_ERROR_CLOSING_FILE	equ	$
	db	'Error closing file$'	;@04F65
@@1:	mov	dx, offset MSG_ERROR_CLOSING_FILE	;@04F78
	jmp	FATAL_MESSAGE	;@04F7B
@@2:	mov	word ptr ds:KERNEL_HANDLE, 0FFFFh	;@04F7E
@@3:	ret	;@04F84

; UPPER_CASE: the CX bytes at DS:SI made upper case. Not called.
UPPER_CASE:	push	si	;@04F85
	push	cx	;@04F86
	push	ax	;@04F87
	cld	;@04F88
@@1:	cmp	cx, 0	;@04F89
	jle	@@3	;@04F8C
	mov	al, byte ptr [si]	;@04F8E
	cmp	al, 61h	;@04F90
	jb	@@2	;@04F92
	cmp	al, 7Ah	;@04F94
	ja	@@2	;@04F96
	sub	al, 20h	;@04F98
@@2:	mov	byte ptr [si], al	;@04F9A
	inc	si	;@04F9C
	dec	cx	;@04F9D
	jmp	short @@1	;@04F9E
@@3:	pop	ax	;@04FA0
	pop	cx	;@04FA1
	pop	si	;@04FA2
	ret	;@04FA3

; ERROR_NO_KERNEL: "OS/x86: Cannot find operating system kernel".
ERROR_NO_KERNEL:	push	cs	;@04FA4
	pop	ds	;@04FA5
	jmp	@@1	;@04FA6
MSG_NO_OS_KERNEL	equ	$
	db	'OS/x86: Cannot find operating system kernel$'	;@04FA9
@@1:	mov	dx, offset MSG_NO_OS_KERNEL	;@04FD5
	jmp	FATAL_MESSAGE	;@04FD8

; KERNEL_SET_SEARCH: KERNEL_SEARCH set from the argument (a far C routine). Not called.
KERNEL_SET_SEARCH:	push	bp	;@04FDB
	mov	bp, sp	;@04FDC
	mov	ax, word ptr [bp+6]	;@04FDE
	mov	word ptr cs:KERNEL_SEARCH, ax	;@04FE1
	pop	bp	;@04FE5
	retf	;@04FE6

; KERNEL_FIND: KERNEL_SEARCH set from the argument and the kernel looked for again (FIND_KERNEL);
; AX 1 when one was found (a far C routine). Not called.
KERNEL_FIND:	push	bp	;@04FE7
	mov	bp, sp	;@04FE8
	mov	ax, word ptr [bp+6]	;@04FEA
	mov	word ptr cs:KERNEL_SEARCH, ax	;@04FED
	mov	byte ptr cs:KERNEL_UNLOCATED, 0FFh	;@04FF1
	mov	byte ptr cs:KERNEL_NOT_RESIDENT, 0FFh	;@04FF7
	call	FIND_KERNEL	;@04FFD
	cmp	byte ptr cs:KERNEL_UNLOCATED, 0	;@05000
	jne	@@1	;@05006
	mov	ax, 1	;@05008
	jmp	short @@2	;@0500B
@@1:	mov	ax, 0	;@0500D
@@2:	pop	bp	;@05010
	retf	;@05011

; _KERNEL_START (C: KERNEL_START(int)): the kernel found and loaded if need be (FIND_KERNEL, then
; the bound image, ENSURE_KERNEL_LOADED; AX 0Bh is returned when none is found), then started.
; Its @@3 gives the kernel function FFFFh (SVC_SET_DOS_ENTRIES): the loader's DOS_ALLOC_HOOK (BX:SI)
; and DOS_FREE_HOOK (CX:DI) become the far routines the driver calls DOS through. A resident kernel
; (KERNEL_NOT_RESIDENT 0) needs only that, and AX is 0; else LOAD_KERNEL loads the overlay, and
; the kernel's far entry is jumped to with AX 0 (SVC_INIT; the C argument, 1 in MAIN.C, is where
; it expects its own, though it never uses it; TKERNEL's BIND_KERNEL calls it with 8000h and 2).
_KERNEL_START:	cmp	byte ptr cs:KERNEL_UNLOCATED, 0	;@05012
	je	@@1	;@05018
	call	FIND_KERNEL	;@0501A
	cmp	byte ptr cs:KERNEL_UNLOCATED, 0	;@0501D
	je	@@1	;@05023
	call	ENSURE_KERNEL_LOADED	;@05025
	jae	@@1	;@05028
	mov	ax, 0Bh	;@0502A
	retf	;@0502D
@@1:	cmp	byte ptr cs:KERNEL_NOT_RESIDENT, 0	;@0502E
	jne	@@2	;@05034
	call	@@3	;@05036
	mov	ax, 0	;@05039
	retf	;@0503C
@@2:	call	LOAD_KERNEL	;@0503D
	call	@@3	;@05040
	mov	ax, 0	;@05043
	jmp	dword ptr cs:KERNEL_FAR_ENTRY	;@05046
@@3:	mov	bx, S47E	;@0504B
	mov	cx, S47E	;@0504E
	mov	si, offset DOS_ALLOC_HOOK	;@05051
	mov	di, offset DOS_FREE_HOOK	;@05054
	mov	ax, 0FFFFh	;@05057
	call	dword ptr cs:KERNEL_FAR_ENTRY	;@0505A
	ret	;@0505F

; _KERNEL_INFO and the request stubs after it: each loads the kernel if need be, then passes
; its request number (AX) to the kernel's entry. _KERNEL_INFO is request 19h.
_KERNEL_INFO:	cmp	byte ptr cs:KERNEL_UNLOCATED, 0	;@05060
	je	KERNEL_CALL_STUBS_1	;@05066
	call	FIND_KERNEL	;@05068

; KERNEL_CALL_STUBS: the same as TKERNEL's: far entries that load the kernel if need be and pass
; their function number (AX) to KERNEL_FAR_ENTRY. This one is function 19h (SVC_DATA_AREA) and
; gives DX:AX 0 when no kernel is found; _KERNEL_INFO enters it after a FIND_KERNEL call, which
; the driver's own stubs do not need.
KERNEL_CALL_STUBS:	cmp	byte ptr cs:KERNEL_UNLOCATED, 0	;@0506B
	je	KERNEL_CALL_STUBS_1	;@05071
	call	ENSURE_KERNEL_LOADED	;@05073
	jae	KERNEL_CALL_STUBS_1	;@05076
	xor	dx, dx	;@05078
	xor	ax, ax	;@0507A
	retf	;@0507C
KERNEL_CALL_STUBS_1:	mov	ax, 19h	;@0507D
	jmp	dword ptr cs:KERNEL_FAR_ENTRY	;@05080

; KERNEL_CALL_01..KERNEL_CALL_23: the 26 request stubs (functions 1 to 6, 8 to 17h, 1Ah to 23h)
; that nothing here calls; the same code as the public ones (_KERNEL_CALL_03 and the like). Each
; calls FIND_KERNEL while KERNEL_UNLOCATED is set, then ENSURE_KERNEL_LOADED, and ends the program
; (ERROR_NO_KERNEL) when it cannot find a kernel. TKERNEL's are KERNEL_CALL_nn_STUB.
KERNEL_CALL_01:	cmp	byte ptr cs:KERNEL_UNLOCATED, 0	;@05085
	je	@@1	;@0508B
	call	FIND_KERNEL	;@0508D
	cmp	byte ptr cs:KERNEL_UNLOCATED, 0	;@05090
	je	@@1	;@05096
	call	ENSURE_KERNEL_LOADED	;@05098
	jae	@@1	;@0509B
	call	ERROR_NO_KERNEL	;@0509D
@@1:	mov	ax, 1	;@050A0
	jmp	dword ptr cs:KERNEL_FAR_ENTRY	;@050A3
KERNEL_CALL_02:	cmp	byte ptr cs:KERNEL_UNLOCATED, 0	;@050A8
	je	@@1	;@050AE
	call	FIND_KERNEL	;@050B0
	cmp	byte ptr cs:KERNEL_UNLOCATED, 0	;@050B3
	je	@@1	;@050B9
	call	ENSURE_KERNEL_LOADED	;@050BB
	jae	@@1	;@050BE
	call	ERROR_NO_KERNEL	;@050C0
@@1:	mov	ax, 2	;@050C3
	jmp	dword ptr cs:KERNEL_FAR_ENTRY	;@050C6

; _KERNEL_CALL_03: kernel request 3.
_KERNEL_CALL_03:	cmp	byte ptr cs:KERNEL_UNLOCATED, 0	;@050CB
	je	@@1	;@050D1
	call	FIND_KERNEL	;@050D3
	cmp	byte ptr cs:KERNEL_UNLOCATED, 0	;@050D6
	je	@@1	;@050DC
	call	ENSURE_KERNEL_LOADED	;@050DE
	jae	@@1	;@050E1
	call	ERROR_NO_KERNEL	;@050E3
@@1:	mov	ax, 3	;@050E6
	jmp	dword ptr cs:KERNEL_FAR_ENTRY	;@050E9
KERNEL_CALL_04:	cmp	byte ptr cs:KERNEL_UNLOCATED, 0	;@050EE
	je	@@1	;@050F4
	call	FIND_KERNEL	;@050F6
	cmp	byte ptr cs:KERNEL_UNLOCATED, 0	;@050F9
	je	@@1	;@050FF
	call	ENSURE_KERNEL_LOADED	;@05101
	jae	@@1	;@05104
	call	ERROR_NO_KERNEL	;@05106
@@1:	mov	ax, 4	;@05109
	jmp	dword ptr cs:KERNEL_FAR_ENTRY	;@0510C

; _KERNEL_CALL_05: kernel request 5.
_KERNEL_CALL_05:	cmp	byte ptr cs:KERNEL_UNLOCATED, 0	;@05111
	je	@@1	;@05117
	call	FIND_KERNEL	;@05119
	cmp	byte ptr cs:KERNEL_UNLOCATED, 0	;@0511C
	je	@@1	;@05122
	call	ENSURE_KERNEL_LOADED	;@05124
	jae	@@1	;@05127
	call	ERROR_NO_KERNEL	;@05129
@@1:	mov	ax, 5	;@0512C
	jmp	dword ptr cs:KERNEL_FAR_ENTRY	;@0512F
KERNEL_CALL_06:	cmp	byte ptr cs:KERNEL_UNLOCATED, 0	;@05134
	je	@@1	;@0513A
	call	FIND_KERNEL	;@0513C
	cmp	byte ptr cs:KERNEL_UNLOCATED, 0	;@0513F
	je	@@1	;@05145
	call	ENSURE_KERNEL_LOADED	;@05147
	jae	@@1	;@0514A
	call	ERROR_NO_KERNEL	;@0514C
@@1:	mov	ax, 6	;@0514F
	jmp	dword ptr cs:KERNEL_FAR_ENTRY	;@05152
KERNEL_CALL_08:	cmp	byte ptr cs:KERNEL_UNLOCATED, 0	;@05157
	je	@@1	;@0515D
	call	FIND_KERNEL	;@0515F
	cmp	byte ptr cs:KERNEL_UNLOCATED, 0	;@05162
	je	@@1	;@05168
	call	ENSURE_KERNEL_LOADED	;@0516A
	jae	@@1	;@0516D
	call	ERROR_NO_KERNEL	;@0516F
@@1:	mov	ax, 8	;@05172
	jmp	dword ptr cs:KERNEL_FAR_ENTRY	;@05175
KERNEL_CALL_09:	cmp	byte ptr cs:KERNEL_UNLOCATED, 0	;@0517A
	je	@@1	;@05180
	call	FIND_KERNEL	;@05182
	cmp	byte ptr cs:KERNEL_UNLOCATED, 0	;@05185
	je	@@1	;@0518B
	call	ENSURE_KERNEL_LOADED	;@0518D
	jae	@@1	;@05190
	call	ERROR_NO_KERNEL	;@05192
@@1:	mov	ax, 9	;@05195
	jmp	dword ptr cs:KERNEL_FAR_ENTRY	;@05198
KERNEL_CALL_0A:	cmp	byte ptr cs:KERNEL_UNLOCATED, 0	;@0519D
	je	@@1	;@051A3
	call	FIND_KERNEL	;@051A5
	cmp	byte ptr cs:KERNEL_UNLOCATED, 0	;@051A8
	je	@@1	;@051AE
	call	ENSURE_KERNEL_LOADED	;@051B0
	jae	@@1	;@051B3
	call	ERROR_NO_KERNEL	;@051B5
@@1:	mov	ax, 0Ah	;@051B8
	jmp	dword ptr cs:KERNEL_FAR_ENTRY	;@051BB
KERNEL_CALL_0B:	cmp	byte ptr cs:KERNEL_UNLOCATED, 0	;@051C0
	je	@@1	;@051C6
	call	FIND_KERNEL	;@051C8
	cmp	byte ptr cs:KERNEL_UNLOCATED, 0	;@051CB
	je	@@1	;@051D1
	call	ENSURE_KERNEL_LOADED	;@051D3
	jae	@@1	;@051D6
	call	ERROR_NO_KERNEL	;@051D8
@@1:	mov	ax, 0Bh	;@051DB
	jmp	dword ptr cs:KERNEL_FAR_ENTRY	;@051DE
KERNEL_CALL_0C:	cmp	byte ptr cs:KERNEL_UNLOCATED, 0	;@051E3
	je	@@1	;@051E9
	call	FIND_KERNEL	;@051EB
	cmp	byte ptr cs:KERNEL_UNLOCATED, 0	;@051EE
	je	@@1	;@051F4
	call	ENSURE_KERNEL_LOADED	;@051F6
	jae	@@1	;@051F9
	call	ERROR_NO_KERNEL	;@051FB
@@1:	mov	ax, 0Ch	;@051FE
	jmp	dword ptr cs:KERNEL_FAR_ENTRY	;@05201
KERNEL_CALL_0D:	cmp	byte ptr cs:KERNEL_UNLOCATED, 0	;@05206
	je	@@1	;@0520C
	call	FIND_KERNEL	;@0520E
	cmp	byte ptr cs:KERNEL_UNLOCATED, 0	;@05211
	je	@@1	;@05217
	call	ENSURE_KERNEL_LOADED	;@05219
	jae	@@1	;@0521C
	call	ERROR_NO_KERNEL	;@0521E
@@1:	mov	ax, 0Dh	;@05221
	jmp	dword ptr cs:KERNEL_FAR_ENTRY	;@05224
KERNEL_CALL_0E:	cmp	byte ptr cs:KERNEL_UNLOCATED, 0	;@05229
	je	@@1	;@0522F
	call	FIND_KERNEL	;@05231
	cmp	byte ptr cs:KERNEL_UNLOCATED, 0	;@05234
	je	@@1	;@0523A
	call	ENSURE_KERNEL_LOADED	;@0523C
	jae	@@1	;@0523F
	call	ERROR_NO_KERNEL	;@05241
@@1:	mov	ax, 0Eh	;@05244
	jmp	dword ptr cs:KERNEL_FAR_ENTRY	;@05247
KERNEL_CALL_0F:	cmp	byte ptr cs:KERNEL_UNLOCATED, 0	;@0524C
	je	@@1	;@05252
	call	FIND_KERNEL	;@05254
	cmp	byte ptr cs:KERNEL_UNLOCATED, 0	;@05257
	je	@@1	;@0525D
	call	ENSURE_KERNEL_LOADED	;@0525F
	jae	@@1	;@05262
	call	ERROR_NO_KERNEL	;@05264
@@1:	mov	ax, 0Fh	;@05267
	jmp	dword ptr cs:KERNEL_FAR_ENTRY	;@0526A

; _KERNEL_CALL_10: kernel request 10h.
_KERNEL_CALL_10:	cmp	byte ptr cs:KERNEL_UNLOCATED, 0	;@0526F
	je	@@1	;@05275
	call	FIND_KERNEL	;@05277
	cmp	byte ptr cs:KERNEL_UNLOCATED, 0	;@0527A
	je	@@1	;@05280
	call	ENSURE_KERNEL_LOADED	;@05282
	jae	@@1	;@05285
	call	ERROR_NO_KERNEL	;@05287
@@1:	mov	ax, 10h	;@0528A
	jmp	dword ptr cs:KERNEL_FAR_ENTRY	;@0528D

; _KERNEL_CALL_11: kernel request 11h.
_KERNEL_CALL_11:	cmp	byte ptr cs:KERNEL_UNLOCATED, 0	;@05292
	je	@@1	;@05298
	call	FIND_KERNEL	;@0529A
	cmp	byte ptr cs:KERNEL_UNLOCATED, 0	;@0529D
	je	@@1	;@052A3
	call	ENSURE_KERNEL_LOADED	;@052A5
	jae	@@1	;@052A8
	call	ERROR_NO_KERNEL	;@052AA
@@1:	mov	ax, 11h	;@052AD
	jmp	dword ptr cs:KERNEL_FAR_ENTRY	;@052B0
KERNEL_CALL_12:	cmp	byte ptr cs:KERNEL_UNLOCATED, 0	;@052B5
	je	@@1	;@052BB
	call	FIND_KERNEL	;@052BD
	cmp	byte ptr cs:KERNEL_UNLOCATED, 0	;@052C0
	je	@@1	;@052C6
	call	ENSURE_KERNEL_LOADED	;@052C8
	jae	@@1	;@052CB
	call	ERROR_NO_KERNEL	;@052CD
@@1:	mov	ax, 12h	;@052D0
	jmp	dword ptr cs:KERNEL_FAR_ENTRY	;@052D3
KERNEL_CALL_13:	cmp	byte ptr cs:KERNEL_UNLOCATED, 0	;@052D8
	je	@@1	;@052DE
	call	FIND_KERNEL	;@052E0
	cmp	byte ptr cs:KERNEL_UNLOCATED, 0	;@052E3
	je	@@1	;@052E9
	call	ENSURE_KERNEL_LOADED	;@052EB
	jae	@@1	;@052EE
	call	ERROR_NO_KERNEL	;@052F0
@@1:	mov	ax, 13h	;@052F3
	jmp	dword ptr cs:KERNEL_FAR_ENTRY	;@052F6

; _KERNEL_CALL_14: kernel request 14h.
_KERNEL_CALL_14:	cmp	byte ptr cs:KERNEL_UNLOCATED, 0	;@052FB
	je	@@1	;@05301
	call	FIND_KERNEL	;@05303
	cmp	byte ptr cs:KERNEL_UNLOCATED, 0	;@05306
	je	@@1	;@0530C
	call	ENSURE_KERNEL_LOADED	;@0530E
	jae	@@1	;@05311
	call	ERROR_NO_KERNEL	;@05313
@@1:	mov	ax, 14h	;@05316
	jmp	dword ptr cs:KERNEL_FAR_ENTRY	;@05319

; _KERNEL_CALL_15: kernel request 15h.
_KERNEL_CALL_15:	cmp	byte ptr cs:KERNEL_UNLOCATED, 0	;@0531E
	je	@@1	;@05324
	call	FIND_KERNEL	;@05326
	cmp	byte ptr cs:KERNEL_UNLOCATED, 0	;@05329
	je	@@1	;@0532F
	call	ENSURE_KERNEL_LOADED	;@05331
	jae	@@1	;@05334
	call	ERROR_NO_KERNEL	;@05336
@@1:	mov	ax, 15h	;@05339
	jmp	dword ptr cs:KERNEL_FAR_ENTRY	;@0533C
KERNEL_CALL_16:	cmp	byte ptr cs:KERNEL_UNLOCATED, 0	;@05341
	je	@@1	;@05347
	call	FIND_KERNEL	;@05349
	cmp	byte ptr cs:KERNEL_UNLOCATED, 0	;@0534C
	je	@@1	;@05352
	call	ENSURE_KERNEL_LOADED	;@05354
	jae	@@1	;@05357
	call	ERROR_NO_KERNEL	;@05359
@@1:	mov	ax, 16h	;@0535C
	jmp	dword ptr cs:KERNEL_FAR_ENTRY	;@0535F
KERNEL_CALL_17:	cmp	byte ptr cs:KERNEL_UNLOCATED, 0	;@05364
	je	@@1	;@0536A
	call	FIND_KERNEL	;@0536C
	cmp	byte ptr cs:KERNEL_UNLOCATED, 0	;@0536F
	je	@@1	;@05375
	call	ENSURE_KERNEL_LOADED	;@05377
	jae	@@1	;@0537A
	call	ERROR_NO_KERNEL	;@0537C
@@1:	mov	ax, 17h	;@0537F
	jmp	dword ptr cs:KERNEL_FAR_ENTRY	;@05382
KERNEL_CALL_1A:	cmp	byte ptr cs:KERNEL_UNLOCATED, 0	;@05387
	je	@@1	;@0538D
	call	FIND_KERNEL	;@0538F
	cmp	byte ptr cs:KERNEL_UNLOCATED, 0	;@05392
	je	@@1	;@05398
	call	ENSURE_KERNEL_LOADED	;@0539A
	jae	@@1	;@0539D
	call	ERROR_NO_KERNEL	;@0539F
@@1:	mov	ax, 1Ah	;@053A2
	jmp	dword ptr cs:KERNEL_FAR_ENTRY	;@053A5
KERNEL_CALL_1B:	cmp	byte ptr cs:KERNEL_UNLOCATED, 0	;@053AA
	je	@@1	;@053B0
	call	FIND_KERNEL	;@053B2
	cmp	byte ptr cs:KERNEL_UNLOCATED, 0	;@053B5
	je	@@1	;@053BB
	call	ENSURE_KERNEL_LOADED	;@053BD
	jae	@@1	;@053C0
	call	ERROR_NO_KERNEL	;@053C2
@@1:	mov	ax, 1Bh	;@053C5
	jmp	dword ptr cs:KERNEL_FAR_ENTRY	;@053C8
KERNEL_CALL_1C:	cmp	byte ptr cs:KERNEL_UNLOCATED, 0	;@053CD
	je	@@1	;@053D3
	call	FIND_KERNEL	;@053D5
	cmp	byte ptr cs:KERNEL_UNLOCATED, 0	;@053D8
	je	@@1	;@053DE
	call	ENSURE_KERNEL_LOADED	;@053E0
	jae	@@1	;@053E3
	call	ERROR_NO_KERNEL	;@053E5
@@1:	mov	ax, 1Ch	;@053E8
	jmp	dword ptr cs:KERNEL_FAR_ENTRY	;@053EB
KERNEL_CALL_1D:	cmp	byte ptr cs:KERNEL_UNLOCATED, 0	;@053F0
	je	@@1	;@053F6
	call	FIND_KERNEL	;@053F8
	cmp	byte ptr cs:KERNEL_UNLOCATED, 0	;@053FB
	je	@@1	;@05401
	call	ENSURE_KERNEL_LOADED	;@05403
	jae	@@1	;@05406
	call	ERROR_NO_KERNEL	;@05408
@@1:	mov	ax, 1Dh	;@0540B
	jmp	dword ptr cs:KERNEL_FAR_ENTRY	;@0540E
KERNEL_CALL_1E:	cmp	byte ptr cs:KERNEL_UNLOCATED, 0	;@05413
	je	@@1	;@05419
	call	FIND_KERNEL	;@0541B
	cmp	byte ptr cs:KERNEL_UNLOCATED, 0	;@0541E
	je	@@1	;@05424
	call	ENSURE_KERNEL_LOADED	;@05426
	jae	@@1	;@05429
	call	ERROR_NO_KERNEL	;@0542B
@@1:	mov	ax, 1Eh	;@0542E
	jmp	dword ptr cs:KERNEL_FAR_ENTRY	;@05431
KERNEL_CALL_1F:	cmp	byte ptr cs:KERNEL_UNLOCATED, 0	;@05436
	je	@@1	;@0543C
	call	FIND_KERNEL	;@0543E
	cmp	byte ptr cs:KERNEL_UNLOCATED, 0	;@05441
	je	@@1	;@05447
	call	ENSURE_KERNEL_LOADED	;@05449
	jae	@@1	;@0544C
	call	ERROR_NO_KERNEL	;@0544E
@@1:	mov	ax, 1Fh	;@05451
	jmp	dword ptr cs:KERNEL_FAR_ENTRY	;@05454
KERNEL_CALL_20:	cmp	byte ptr cs:KERNEL_UNLOCATED, 0	;@05459
	je	@@1	;@0545F
	call	FIND_KERNEL	;@05461
	cmp	byte ptr cs:KERNEL_UNLOCATED, 0	;@05464
	je	@@1	;@0546A
	call	ENSURE_KERNEL_LOADED	;@0546C
	jae	@@1	;@0546F
	call	ERROR_NO_KERNEL	;@05471
@@1:	mov	ax, 20h	;@05474
	jmp	dword ptr cs:KERNEL_FAR_ENTRY	;@05477
KERNEL_CALL_21:	cmp	byte ptr cs:KERNEL_UNLOCATED, 0	;@0547C
	je	@@1	;@05482
	call	FIND_KERNEL	;@05484
	cmp	byte ptr cs:KERNEL_UNLOCATED, 0	;@05487
	je	@@1	;@0548D
	call	ENSURE_KERNEL_LOADED	;@0548F
	jae	@@1	;@05492
	call	ERROR_NO_KERNEL	;@05494
@@1:	mov	ax, 21h	;@05497
	jmp	dword ptr cs:KERNEL_FAR_ENTRY	;@0549A
KERNEL_CALL_22:	cmp	byte ptr cs:KERNEL_UNLOCATED, 0	;@0549F
	je	@@1	;@054A5
	call	FIND_KERNEL	;@054A7
	cmp	byte ptr cs:KERNEL_UNLOCATED, 0	;@054AA
	je	@@1	;@054B0
	call	ENSURE_KERNEL_LOADED	;@054B2
	jae	@@1	;@054B5
	call	ERROR_NO_KERNEL	;@054B7
@@1:	mov	ax, 22h	;@054BA
	jmp	dword ptr cs:KERNEL_FAR_ENTRY	;@054BD
KERNEL_CALL_23:	cmp	byte ptr cs:KERNEL_UNLOCATED, 0	;@054C2
	je	@@1	;@054C8
	call	FIND_KERNEL	;@054CA
	cmp	byte ptr cs:KERNEL_UNLOCATED, 0	;@054CD
	je	@@1	;@054D3
	call	ENSURE_KERNEL_LOADED	;@054D5
	jae	@@1	;@054D8
	call	ERROR_NO_KERNEL	;@054DA
@@1:	mov	ax, 23h	;@054DD
	jmp	dword ptr cs:KERNEL_FAR_ENTRY	;@054E0

; _KERNEL_CALL_24: kernel request 24h.
_KERNEL_CALL_24:	cmp	byte ptr cs:KERNEL_UNLOCATED, 0	;@054E5
	je	@@1	;@054EB
	call	FIND_KERNEL	;@054ED
	cmp	byte ptr cs:KERNEL_UNLOCATED, 0	;@054F0
	je	@@1	;@054F6
	call	ENSURE_KERNEL_LOADED	;@054F8
	jae	@@1	;@054FB
	call	ERROR_NO_KERNEL	;@054FD
@@1:	mov	ax, 24h	;@05500
	jmp	dword ptr cs:KERNEL_FAR_ENTRY	;@05503

; _KERNEL_CALL_25: kernel request 25h.
_KERNEL_CALL_25:	cmp	byte ptr cs:KERNEL_UNLOCATED, 0	;@05508
	je	@@1	;@0550E
	call	FIND_KERNEL	;@05510
	cmp	byte ptr cs:KERNEL_UNLOCATED, 0	;@05513
	je	@@1	;@05519
	call	ENSURE_KERNEL_LOADED	;@0551B
	jae	@@1	;@0551E
	call	ERROR_NO_KERNEL	;@05520
@@1:	mov	ax, 25h	;@05523
	jmp	dword ptr cs:KERNEL_FAR_ENTRY	;@05526

; SHIFT_RIGHT_32, SHIFT_LEFT_32: 32-bit shifts.
; SHIFT_RIGHT_32: AX:BX shifted right by CL, only the low word kept: BX gets it, AX is cleared (CH
; is changed).
SHIFT_RIGHT_32:	mov	ch, cl	;@0552B
	shr	bx, cl	;@0552D
	mov	cl, 10h	;@0552F
	sub	cl, ch	;@05531
	shl	ax, cl	;@05533
	or	bx, ax	;@05535
	xor	ax, ax	;@05537
	ret	;@05539

; SHIFT_LEFT_32: BX shifted left by AL into AX:BX (AX's value at entry is not used).
SHIFT_LEFT_32:	push	cx	;@0553A
	mov	cl, al	;@0553B
	mov	ch, al	;@0553D
	mov	ax, bx	;@0553F
	shl	bx, cl	;@05541
	mov	cl, 10h	;@05543
	sub	cl, ch	;@05545
	shr	ax, cl	;@05547
	pop	cx	;@05549
	ret	;@0554A

; DOS_HOOK_STATE: the DOS memory hooks' state (the first allocation answered once).
DOS_HOOK_STATE	db	7 dup (0)	;@0554B

; DOS_ALLOC_HOOK, DOS_FREE_HOOK: INT 21h allocate and free, the loader's own block answered
; without DOS.
DOS_ALLOC_HOOK:	cmp	word ptr cs:DOS_HOOK_STATE+5, 0	;@05552
	jne	@@1	;@05558
	cmp	bx, 10h	;@0555A
	jne	@@1	;@0555D
	inc	word ptr cs:DOS_HOOK_STATE+5	;@0555F
	mov	ax, seg S46C_START	;@05564
	clc	;@05567
	retf	;@05568
@@1:	int	21h	;@05569
	retf	;@0556B
DOS_FREE_HOOK:	mov	ax, es	;@0556C
	cmp	ax, seg S46C_START	;@0556E
	mov	ah, 49h	;@05571
	jne	@@1	;@05573
	retf	;@05575
@@1:	int	21h	;@05576
	retf	;@05578
S47E	ends

S557	segment byte public 'CODE'
	assume	cs:S557

; LOADER_DATA_SEG: the segment of LOADER_DATA (the routines here load DS from it), then DGROUP.
LOADER_DATA_SEG	dw	S737	;@05579
	dw	DGROUP
EMS_DEVICE_NAME	db	'EMMXXXX0', 0	; the EMM's device, opened to see if there is one	;@0557D

; EMS_FIND: the EMS driver looked for (EMMXXXX0 opened: a device, ready; INT 67h set; its status,
; version 3.2 or later, page frame) and its unallocated pages answered in AX (0: none); once in
; use, EMS_PAGES. Its 102h bytes of locals are not used. Not called, like the EMS routines after it.
EMS_FIND:	push	bp	;@05586
	mov	bp, sp	;@05587
	sub	sp, 102h	;@05589
	push	ds	;@0558D
	mov	ds, word ptr cs:LOADER_DATA_SEG	;@0558E
	push	si	;@05593
	push	di	;@05594
	test	byte ptr ds:EMS_FLAGS, 1	;@05595
	je	@@2	;@0559A
	test	byte ptr ds:EMS_FLAGS, 2	;@0559C
	jne	@@1	;@055A1
	jmp	@@6	;@055A3
@@1:	mov	ax, word ptr ds:EMS_PAGES	;@055A6
	jmp	@@8	;@055A9
@@2:	push	ds	;@055AC
	push	cs	;@055AD
	pop	ds	;@055AE
	mov	dx, offset EMS_DEVICE_NAME	;@055AF
	mov	ax, 3D00h	;@055B2
	int	21h	;@055B5
	pop	ds	;@055B7
	mov	bx, ax	;@055B8
	jb	@@4	;@055BA
	mov	ax, 4400h	;@055BC
	int	21h	;@055BF
	jb	@@3	;@055C1
	test	dx, 80h	;@055C3
	je	@@3	;@055C7
	mov	ax, 4407h	;@055C9
	int	21h	;@055CC
	jb	@@3	;@055CE
	push	ax	;@055D0
	mov	ah, 3Eh	;@055D1
	int	21h	;@055D3
	pop	ax	;@055D5
	cmp	al, 0FFh	;@055D6
	je	@@5	;@055D8
@@3:	mov	ah, 3Eh	;@055DA
	int	21h	;@055DC
@@4:	jmp	@@7	;@055DE
@@5:	mov	ax, 3567h	;@055E1
	int	21h	;@055E4
	mov	ax, es	;@055E6
	or	ax, bx	;@055E8
	je	@@4	;@055EA
	mov	ah, 40h	;@055EC
	int	67h	;@055EE
	or	ah, ah	;@055F0
	jne	@@4	;@055F2
	mov	byte ptr ds:EMS_FLAGS, 1	;@055F4
	mov	ah, 46h	;@055F9
	int	67h	;@055FB
	or	ah, ah	;@055FD
	jne	@@4	;@055FF
	cmp	al, 32h	;@05601
	jb	@@4	;@05603
	mov	byte ptr ds:EMS_VERSION, al	;@05605
	mov	ah, 41h	;@05608
	int	67h	;@0560A
	or	ah, ah	;@0560C
	jne	@@4	;@0560E
	mov	word ptr ds:EMS_FRAME_SEG, bx	;@05610
@@6:	mov	ah, 42h	;@05614
	int	67h	;@05616
	or	ah, ah	;@05618
	jne	@@7	;@0561A
	mov	word ptr ds:EMS_PAGES, bx	;@0561C
	mov	word ptr ds:EMS_HANDLE, 0FFFFh	;@05620
	mov	ax, bx	;@05626
	jmp	short @@8	;@05628
@@7:	xor	ax, ax	;@0562A
	mov	byte ptr ds:EMS_FLAGS, 0	;@0562C
@@8:	pop	di	;@05631
	pop	si	;@05632
	pop	ds	;@05633
	mov	sp, bp	;@05634
	pop	bp	;@05636
	retf	;@05637

; EMS_OPEN: EMS taken into use: the arguments kept (EMS_PAGES, EMS_ARG), a handle allocated
; (AH=43h) unless the third argument gives one, the page map saved (AH=47h) and restored
; (AH=48h); AL the EMM's status, FFFFh when there is no EMS.
EMS_OPEN:	push	bp	;@05638
	mov	bp, sp	;@05639
	push	ds	;@0563B
	mov	ds, word ptr cs:LOADER_DATA_SEG	;@0563C
	test	byte ptr ds:EMS_FLAGS, 1	;@05641
	jne	@@1	;@05646
	jmp	@@4	;@05648
@@1:	test	byte ptr ds:EMS_FLAGS, 2	;@0564B
	je	@@2	;@05650
	xor	ax, ax	;@05652
	jmp	@@5	;@05654
@@2:	or	byte ptr ds:EMS_FLAGS, 2	;@05657
	mov	ax, word ptr [bp+8]	;@0565C
	mov	word ptr ds:EMS_ARG, ax	;@0565F
	mov	bx, word ptr [bp+6]	;@05662
	mov	word ptr ds:EMS_PAGES, bx	;@05665
	mov	dx, word ptr [bp+0Ah]	;@05669
	or	dx, dx	;@0566C
	jne	@@3	;@0566E
	mov	ah, 43h	;@05670
	int	67h	;@05672
	or	ah, ah	;@05674
	jne	@@4	;@05676
	or	byte ptr ds:EMS_FLAGS, 4	;@05678
@@3:	mov	word ptr ds:EMS_HANDLE, dx	;@0567D
	mov	ah, 47h	;@05681
	int	67h	;@05683
	or	ah, ah	;@05685
	jne	@@4	;@05687
	mov	dx, word ptr ds:EMS_HANDLE	;@05689
	mov	ah, 48h	;@0568D
	int	67h	;@0568F
	mov	al, ah	;@05691
	jmp	short @@5	;@05693
@@4:	mov	ax, 0FFFFh	;@05695
@@5:	pop	ds	;@05698
	pop	bp	;@05699
	retf	6	;@0569A

; EMS_CLOSE: the handle EMS_OPEN allocated given back (AH=45h).
EMS_CLOSE:	push	bp	;@0569D
	mov	bp, sp	;@0569E
	push	ds	;@056A0
	mov	ds, word ptr cs:LOADER_DATA_SEG	;@056A1
	test	byte ptr ds:EMS_FLAGS, 4	;@056A6
	je	@@1	;@056AB
	mov	dx, word ptr ds:EMS_HANDLE	;@056AD
	or	dx, dx	;@056B1
	js	@@1	;@056B3
	mov	ah, 45h	;@056B5
	int	67h	;@056B7
	mov	word ptr ds:EMS_HANDLE, 0FFFFh	;@056B9
	mov	byte ptr ds:EMS_FLAGS, 0	;@056BF
@@1:	pop	ds	;@056C4
	pop	bp	;@056C5
	retf	;@056C6

; _LOAD_PROGRAM: the protected-mode program (the .OVY file) opened and loaded.
; Its locals: the DOS version (major in AH), and the first 20h bytes at 1 MB (a VDISK's
; boot sector, if there is one).
DOS_VERSION	equ	-22h
BOOT_SECTOR	equ	-20h
_LOAD_PROGRAM:	push	bp	;@056C7
	mov	bp, sp	;@056C8
	sub	sp, 22h	;@056CA
	push	ds	;@056CD
	mov	ds, word ptr cs:LOADER_DATA_SEG	;@056CE
	push	si	;@056D3
	push	di	;@056D4
	test	byte ptr ds:LOADER_FLAGS, 1	;@056D5
	je	@@1	;@056DA
	test	byte ptr ds:LOADER_FLAGS, 2	;@056DC
	je	@@2	;@056E1
	jmp	@@19	;@056E3
@@1:	mov	byte ptr ds:LOADER_FLAGS, 1	;@056E6
@@2:	mov	word ptr ds:EXT_MEM_START, 0	;@056EB
	mov	word ptr ds:EXT_MEM_START+2, 10h	;@056F1
	mov	word ptr ds:EXT_MEM_END, 0	;@056F7
	mov	word ptr ds:EXT_MEM_END+2, 10h	;@056FD
	push	sp	;@05703
	pop	ax	;@05704
	cmp	ax, sp	;@05705
	jne	@@3	;@05707
	mov	ah, 30h	;@05709
	int	21h	;@0570B
	cmp	al, 0Ah	;@0570D
	jb	@@4	;@0570F
@@3:	jmp	@@20	;@05711
@@4:	xchg	al, ah	;@05714
	mov	word ptr [bp+DOS_VERSION], ax	;@05716
	mov	ax, 0F000h	;@05719
	mov	es, ax	;@0571C
	mov	al, byte ptr es:[BIOS_MODEL]	;@0571E
	cmp	al, 0FCh	;@05722
	ja	@@3	;@05724
	cmp	al, 0FBh	;@05726
	je	@@3	;@05728
	cmp	al, 0F9h	;@0572A
	je	@@3	;@0572C
	cmp	word ptr [bp+DOS_VERSION], 31h	;@0572E
	jae	@@6	;@05732
@@5:	jmp	@@9	;@05734
@@6:	mov	ax, 4300h	;@05737
	int	2Fh	;@0573A
	cmp	al, 80h	;@0573C
	jne	@@5	;@0573E
	mov	ax, 4310h	;@05740
	int	2Fh	;@05743
	mov	word ptr ds:XMS_ENTRY, bx	;@05745
	mov	word ptr ds:XMS_ENTRY+2, es	;@05749
	xor	ax, ax	;@0574D
	call	dword ptr ds:XMS_ENTRY	;@0574F
	cmp	ah, 2	;@05753
	jb	@@9	;@05756
	mov	ah, 8	;@05758
	call	dword ptr ds:XMS_ENTRY	;@0575A
	or	ax, ax	;@0575E
	je	@@8	;@05760
	mov	si, ax	;@05762
	xchg	ax, dx	;@05764
	mov	ah, 9	;@05765
	call	dword ptr ds:XMS_ENTRY	;@05767
	or	ax, ax	;@0576B
	je	@@8	;@0576D
	mov	word ptr ds:XMS_HANDLE, dx	;@0576F
	mov	ah, 0Ch	;@05773
	call	dword ptr ds:XMS_ENTRY	;@05775
	or	ax, ax	;@05779
	je	@@7	;@0577B
	mov	word ptr ds:EXT_MEM_START, bx	;@0577D
	mov	word ptr ds:EXT_MEM_START+2, dx	;@05781
	mov	ax, 400h	;@05785
	mul	si	;@05788
	add	ax, word ptr ds:EXT_MEM_START	;@0578A
	adc	dx, word ptr ds:EXT_MEM_START+2	;@0578E
	mov	word ptr ds:EXT_MEM_END, ax	;@05792
	mov	word ptr ds:EXT_MEM_END+2, dx	;@05795
@@7:	mov	ah, 0Dh	;@05799
	mov	dx, word ptr ds:XMS_HANDLE	;@0579B
	call	dword ptr ds:XMS_ENTRY	;@0579F
	mov	ah, 0Ah	;@057A3
	mov	dx, word ptr ds:XMS_HANDLE	;@057A5
	call	dword ptr ds:XMS_ENTRY	;@057A9
	mov	word ptr ds:XMS_HANDLE, 0	;@057AD
@@8:	jmp	@@19	;@057B3
@@9:	push	ds	;@057B6
	push	cs	;@057B7
	pop	ds	;@057B8
	mov	dx, offset EMS_DEVICE_NAME	;@057B9
	mov	ax, 3D00h	;@057BC
	int	21h	;@057BF
	pop	ds	;@057C1
	mov	bx, ax	;@057C2
	jb	@@11	;@057C4
	mov	ax, 4400h	;@057C6
	int	21h	;@057C9
	jb	@@10	;@057CB
	test	dx, 80h	;@057CD
	je	@@10	;@057D1
	mov	ax, 4407h	;@057D3
	int	21h	;@057D6
	jb	@@10	;@057D8
	push	ax	;@057DA
	mov	ah, 3Eh	;@057DB
	int	21h	;@057DD
	pop	ax	;@057DF
	cmp	al, 0FFh	;@057E0
	je	@@12	;@057E2
@@10:	mov	ah, 3Eh	;@057E4
	int	21h	;@057E6
@@11:	jmp	@@13	;@057E8
@@12:	mov	ax, 3567h	;@057EB
	int	21h	;@057EE
	mov	ax, es	;@057F0
	or	ax, bx	;@057F2
	je	@@13	;@057F4
	mov	ax, 0DE00h	;@057F6
	int	67h	;@057F9
	shl	ax, 1	;@057FB
	jb	@@13	;@057FD
	mov	bx, 1	;@057FF
	mov	ah, 43h	;@05802
	int	67h	;@05804
	shl	ax, 1	;@05806
	jb	@@13	;@05808
	push	dx	;@0580A
	mov	ah, 42h	;@0580B
	int	67h	;@0580D
	pop	dx	;@0580F
	push	bx	;@05810
	mov	ah, 45h	;@05811
	int	67h	;@05813
	pop	bx	;@05815
	inc	bx	;@05816
	mov	ax, 4000h	;@05817
	mul	bx	;@0581A
	mov	bx, 0	;@0581C
	mov	cx, 100h	;@0581F
	mov	word ptr ds:EXT_MEM_END+2, cx	;@05822
	sub	bx, ax	;@05826
	sbb	cx, dx	;@05828
	mov	word ptr ds:EXT_MEM_START, bx	;@0582A
	mov	word ptr ds:EXT_MEM_START+2, cx	;@0582E
	jmp	@@21	;@05832
@@13:	mov	ah, 88h	;@05835
	int	15h	;@05837
	or	ax, ax	;@05839
	jne	@@15	;@0583B
@@14:	jmp	@@20	;@0583D
@@15:	mov	dx, 400h	;@05840
	mul	dx	;@05843
	add	dl, 10h	;@05845
	mov	word ptr ds:EXT_MEM_END, ax	;@05848
	mov	word ptr ds:EXT_MEM_END+2, dx	;@0584B
	mov	cx, word ptr ds:XMS_ENTRY	;@0584F
	or	cx, word ptr ds:XMS_ENTRY+2	;@05853
	jcxz	@@16	;@05857
	mov	byte ptr ds:EXT_MEM_START+2, 11h	;@05859
	mov	word ptr ds:EXT_MEM_START, 0	;@0585E
@@16:	mov	ax, ss	;@05864
	mov	dx, 10h	;@05866
	mul	dx	;@05869
	lea	bx, [bp+BOOT_SECTOR]	;@0586B
	xor	cx, cx	;@0586E
	add	bx, ax	;@05870
	adc	cx, dx	;@05872
	mov	ax, 0	;@05874
	mov	dx, 10h	;@05877
	mov	si, 20h	;@0587A
	xor	di, di	;@0587D
	call	EXT_MOVE	;@0587F
	jb	@@14	;@05882
	lea	di, [bp+BOOT_SECTOR+BS_OEM_NAME]	;@05884
	push	ss	;@05887
	pop	es	;@05888
	nosmart
	lea	si, ds:VDISK_SIGNATURE	;@05889
	smart
	mov	cx, 5	;@0588D
	cld	;@05890
	repe cmpsb	;@05891
	jne	@@17	;@05893
	mov	ax, word ptr [bp+BOOT_SECTOR+BS_SECTOR_SIZE]	;@05895
	mul	word ptr [bp+BOOT_SECTOR+BS_SECTORS]	;@05898
	add	dl, 10h	;@0589B
	mov	word ptr ds:EXT_MEM_START, ax	;@0589E
	mov	byte ptr ds:EXT_MEM_START+2, dl	;@058A1
@@17:	xor	ax, ax	;@058A5
	mov	es, ax	;@058A7
	mov	es, word ptr es:[IVT_INT19_SEG]	;@058A9
	mov	di, VDISK_HDR_NAME	;@058AE
	nosmart
	lea	si, ds:VDISK_SIGNATURE	;@058B1
	smart
	mov	cx, 5	;@058B5
	cld	;@058B8
	repe cmpsb	;@058B9
	jne	@@19	;@058BB
	mov	ax, word ptr es:[VDISK_HDR_FREE]	;@058BD
	mov	dl, byte ptr es:[VDISK_HDR_FREE+2]	;@058C1
	cmp	dl, byte ptr ds:EXT_MEM_START+2	;@058C6
	jb	@@19	;@058CA
	ja	@@18	;@058CC
	cmp	ax, word ptr ds:EXT_MEM_START	;@058CE
	jbe	@@19	;@058D2
@@18:	mov	word ptr ds:EXT_MEM_START, ax	;@058D4
	mov	byte ptr ds:EXT_MEM_START+2, dl	;@058D7
@@19:	mov	ax, word ptr ds:EXT_MEM_END	;@058DB
	mov	dx, word ptr ds:EXT_MEM_END+2	;@058DE
	sub	ax, word ptr ds:EXT_MEM_START	;@058E2
	sbb	dx, word ptr ds:EXT_MEM_START+2	;@058E6
	jmp	short @@21	;@058EA
@@20:	xor	ax, ax	;@058EC
	cwd	;@058EE
@@21:	pop	di	;@058EF
	pop	si	;@058F0
	pop	ds	;@058F1
	mov	sp, bp	;@058F2
	pop	bp	;@058F4
	retf	;@058F5

; EXT_MEM_CLAIM: extended memory claimed once _LOAD_PROGRAM has looked for it: through XMS, a
; block of the size asked (the first two arguments) allocated and locked; without XMS, the
; memory from the address in the last two arguments claimed with FAKE_VDISK, INT 19h hooked
; (FAKE_INT19). EXT_MEM_START, EXT_MEM_END set; AX 0, or FFFFh. Not called.
EXT_MEM_CLAIM:	push	bp	;@058F6
	mov	bp, sp	;@058F7
	push	ds	;@058F9
	mov	ds, word ptr cs:LOADER_DATA_SEG	;@058FA
	push	si	;@058FF
	push	di	;@05900
	test	byte ptr ds:LOADER_FLAGS, 1	;@05901
	jne	@@1	;@05906
	jmp	@@6	;@05908
@@1:	test	byte ptr ds:LOADER_FLAGS, 2	;@0590B
	je	@@2	;@05910
	xor	ax, ax	;@05912
	jmp	@@7	;@05914
@@2:	or	byte ptr ds:LOADER_FLAGS, 2	;@05917
	mov	ax, word ptr [bp+0Ah]	;@0591C
	mov	dx, word ptr [bp+0Ch]	;@0591F
	mov	si, word ptr [bp+6]	;@05922
	mov	di, word ptr [bp+8]	;@05925
	mov	bx, word ptr ds:XMS_ENTRY	;@05928
	or	bx, word ptr ds:XMS_ENTRY+2	;@0592C
	je	@@4	;@05930
	mov	ax, si	;@05932
	mov	dx, di	;@05934
	add	ax, 3FFh	;@05936
	adc	dx, 0	;@05939
	mov	bx, 400h	;@0593C
	div	bx	;@0593F
	xchg	dx, ax	;@05941
	mov	ah, 9	;@05942
	call	dword ptr ds:XMS_ENTRY	;@05944
	or	ax, ax	;@05948
	je	@@3	;@0594A
	mov	word ptr ds:XMS_HANDLE, dx	;@0594C
	mov	ah, 0Ch	;@05950
	call	dword ptr ds:XMS_ENTRY	;@05952
	or	ax, ax	;@05956
	je	@@3	;@05958
	mov	word ptr ds:EXT_MEM_START, bx	;@0595A
	mov	word ptr ds:EXT_MEM_START+2, dx	;@0595E
	mov	word ptr ds:XMS_BLOCK_BASE, bx	;@05962
	mov	word ptr ds:XMS_BLOCK_BASE+2, dx	;@05966
	mov	ax, bx	;@0596A
	add	ax, si	;@0596C
	adc	dx, di	;@0596E
	jmp	short @@5	;@05970
@@3:	jmp	@@6	;@05972
@@4:	mov	word ptr ds:EXT_MEM_START, ax	;@05975
	mov	word ptr ds:EXT_MEM_START+2, dx	;@05978
	xor	bx, bx	;@0597C
	mov	es, bx	;@0597E
	push	ds	;@05980
	mov	bx, S73F	;@05981
	mov	ds, bx	;@05984
	mov	bx, word ptr es:[IVT_INT19]	;@05986
	mov	word ptr ds:OLD_INT19, bx	;@0598B
	mov	bx, word ptr es:[IVT_INT19_SEG]	;@0598F
	mov	word ptr ds:OLD_INT19+2, bx	;@05994
	mov	word ptr es:[IVT_INT19], offset FAKE_INT19	;@05998
	mov	word ptr es:[IVT_INT19_SEG], S73F	;@0599F
	mov	word ptr ds:FAKE_VDISK_BASE, ax	;@059A6
	mov	byte ptr ds:FAKE_VDISK_BASE+2, dl	;@059A9
	add	ax, si	;@059AD
	adc	dx, di	;@059AF
	mov	word ptr ds:FAKE_VDISK_FREE, ax	;@059B1
	mov	byte ptr ds:FAKE_VDISK_FREE+2, dl	;@059B4
	pop	ds	;@059B8
@@5:	mov	word ptr ds:EXT_MEM_END, ax	;@059B9
	mov	word ptr ds:EXT_MEM_END+2, dx	;@059BC
	xor	ax, ax	;@059C0
	jmp	short @@7	;@059C2
@@6:	mov	ax, 0FFFFh	;@059C4
@@7:	pop	di	;@059C7
	pop	si	;@059C8
	pop	ds	;@059C9
	pop	bp	;@059CA
	retf	8	;@059CB

; EXT_MEM_RELEASE: the memory EXT_MEM_CLAIM claimed given back: the XMS block unlocked and
; freed, or INT 19h unhooked when it is still FAKE_INT19. Not called.
EXT_MEM_RELEASE:	push	bp	;@059CE
	mov	bp, sp	;@059CF
	push	ds	;@059D1
	mov	ds, word ptr cs:LOADER_DATA_SEG	;@059D2
	cmp	byte ptr ds:LOADER_FLAGS, 0	;@059D7
	je	@@2	;@059DC
	cmp	word ptr ds:XMS_HANDLE, 0	;@059DE
	je	@@1	;@059E3
	mov	ah, 0Dh	;@059E5
	mov	dx, word ptr ds:XMS_HANDLE	;@059E7
	call	dword ptr ds:XMS_ENTRY	;@059EB
	mov	ah, 0Ah	;@059EF
	mov	dx, word ptr ds:XMS_HANDLE	;@059F1
	call	dword ptr ds:XMS_ENTRY	;@059F5
	jmp	short @@2	;@059F9
@@1:	xor	ax, ax	;@059FB
	mov	es, ax	;@059FD
	mov	ax, word ptr es:[IVT_INT19_SEG]	;@059FF
	cmp	ax, S73F	;@05A03
	jne	@@2	;@05A06
	push	ds	;@05A08
	mov	ds, ax	;@05A09
	mov	ax, word ptr ds:OLD_INT19	;@05A0B
	mov	word ptr es:[IVT_INT19], ax	;@05A0E
	mov	ax, word ptr ds:OLD_INT19+2	;@05A12
	mov	word ptr es:[IVT_INT19_SEG], ax	;@05A15
	pop	ds	;@05A19
	mov	byte ptr ds:LOADER_FLAGS, 0	;@05A1A
@@2:	pop	ds	;@05A1F
	pop	bp	;@05A20
	retf	;@05A21

; EXT_MOVE: SI:DI bytes (made even) moved from linear address DX:AX to CX:BX: by XMS
; (function 0Bh, addresses below 1 MB as segment:offset, others in the XMS block) when there
; is an XMS block, otherwise by INT 15h AH=87h with the GDT in MOVE_BLOCK; carry on failure.
EXT_MOVE:	push	ds	;@05A22
	push	es	;@05A23
	add	si, 1	;@05A24
	adc	di, 0	;@05A27
	and	si, -2	;@05A2A
	cld	;@05A2D
	mov	ds, word ptr cs:LOADER_DATA_SEG	;@05A2E
	cmp	word ptr ds:XMS_HANDLE, 0	;@05A33
	je	@@5	;@05A38
	mov	word ptr ds:XMS_MOVE_LENGTH, si	;@05A3A
	mov	word ptr ds:XMS_MOVE_LENGTH+2, di	;@05A3E
	cmp	dl, 10h	;@05A42
	jb	@@1	;@05A45
	mov	si, word ptr ds:XMS_HANDLE	;@05A47
	mov	word ptr ds:XMS_MOVE_SRC_HANDLE, si	;@05A4B
	sub	ax, word ptr ds:XMS_BLOCK_BASE	;@05A4F
	sbb	dx, word ptr ds:XMS_BLOCK_BASE+2	;@05A53
	jmp	@@2	;@05A57
@@1:	mov	word ptr ds:XMS_MOVE_SRC_HANDLE, 0	;@05A5A
	ror	dx, 4	;@05A60
@@2:	mov	word ptr ds:XMS_MOVE_SRC_OFFSET, ax	;@05A63
	mov	word ptr ds:XMS_MOVE_SRC_OFFSET+2, dx	;@05A66
	cmp	cl, 10h	;@05A6A
	jb	@@3	;@05A6D
	mov	si, word ptr ds:XMS_HANDLE	;@05A6F
	mov	word ptr ds:XMS_MOVE_DST_HANDLE, si	;@05A73
	sub	bx, word ptr ds:XMS_BLOCK_BASE	;@05A77
	sbb	cx, word ptr ds:XMS_BLOCK_BASE+2	;@05A7B
	jmp	@@4	;@05A7F
@@3:	mov	word ptr ds:XMS_MOVE_DST_HANDLE, 0	;@05A82
	ror	cx, 4	;@05A88
@@4:	mov	word ptr ds:XMS_MOVE_DST_OFFSET, bx	;@05A8B
	mov	word ptr ds:XMS_MOVE_DST_OFFSET+2, cx	;@05A8F
	mov	ah, 0Bh	;@05A93
	nosmart
	lea	si, ds:MOVE_BLOCK	;@05A95
	smart
	call	dword ptr ds:XMS_ENTRY	;@05A99
	or	ax, ax	;@05A9D
	jne	@@7	;@05A9F
	stc	;@05AA1
	jmp	short @@6	;@05AA2
@@5:	shr	di, 1	;@05AA4
	rcr	si, 1	;@05AA6
	mov	word ptr ds:MOVE_SRC_BASE, ax	;@05AA8
	mov	byte ptr ds:MOVE_SRC_BASE_HI, dl	;@05AAB
	mov	word ptr ds:MOVE_DST_BASE, bx	;@05AAF
	mov	byte ptr ds:MOVE_DST_BASE_HI, cl	;@05AB3
	mov	cx, si	;@05AB7
	nosmart
	lea	si, ds:MOVE_BLOCK	;@05AB9
	smart
	push	ds	;@05ABD
	pop	es	;@05ABE
	mov	ah, 87h	;@05ABF
	int	15h	;@05AC1
	jae	@@7	;@05AC3
@@6:	sbb	ax, ax	;@05AC5
	stc	;@05AC7
	jmp	short @@8	;@05AC8
@@7:	xor	ax, ax	;@05ACA
@@8:	pop	es	;@05ACC
	pop	ds	;@05ACD
	ret	;@05ACE
	db	0	;@05ACF
S557	ends
	end
