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
	public	S6BA_START
	public	_DATA_START
DGROUP	group	_DATA,_BSS
	extrn	S434_START:byte

; Fields of records outside the loader's own data.
PSP_ENVIRONMENT	equ	2Ch	; a PSP: the environment's segment
BIOS_MODEL	equ	0FFFEh	; F000:FFFE: the BIOS model byte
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

S6FF	segment para public 'CODE'
	assume	cs:S6FF
; LOADER_DATA: the data of _LOAD_PROGRAM and of the EMS routines before it, which reach it
; through LOADER_DATA_SEG.
VDISK_SIGNATURE	db	'VDISK', 11 dup (0)	; compared with a VDISK's header and boot sector	;@06FF0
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
S6FF	ends

S707	segment para public 'CODE'
	assume	cs:S707
; FAKE_VDISK: a VDISK header the EMS/VDISK code after _LOAD_PROGRAM (still bytes) puts at
; INT 19h's segment to claim extended memory (VDISK_HDR_NAME, VDISK_HDR_FREE are its
; fields); INT 19h goes on to the old handler.
FAKE_VDISK	db	12h dup (0)	;@07070
	db	'VDISK FAKE'	; 12h: VDISK_HDR_NAME
	db	16 dup (0)
FAKE_VDISK_FREE	db	0, 0, 0	; 2Ch: VDISK_HDR_FREE, the end of the memory claimed
OLD_INT19	dd	0	; 2Fh: the INT 19h vector it replaces
	db	0, 0, 0, 0, 1, 0, 0
FAKE_VDISK_BASE	db	0, 0, 0	; 3Ah: the start of the memory claimed
	db	0, 0
FAKE_INT19:	jmp	dword ptr cs:OLD_INT19	; 3Fh: INT 19h's new handler
	db	12 dup (0)
S707	ends

S6BA	segment para public 'CODE'
	assume	cs:S6BA
S6BA_START	db	440h dup (0)	;@06BA0
S6BA	ends

_DATA	segment byte public 'DATA'
_DATA_START	db	5 dup (0)	; after MAIN.C's data	;@073C3
_DATA	ends

_BSS	segment word public 'BSS'
	db	4 dup (?)	; after MAIN.C's _BSS	;@07A9C
_BSS	ends

S446	segment para public 'CODE'
	assume	cs:S446

; KERNEL_STATE: the kernel stubs' state, the kernel's far entry, and the buffers for finding
; and loading the kernel. TKERNEL.EXE's driver has the same block (KERNEL_LINK+2, 310h
; higher, ../../tkernel/src/driver/M2.ASM), and the names are its names where it has them.
KERNEL_STATE	label	byte
KERNEL_UNLOCATED	db	0FFh	; 00: FFh until a kernel is found, resident or bound to the program	;@04460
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
KERNEL_FAR_ENTRY	dd	0	; 4Bh: the kernel's entry, which the stubs call
KERNEL_START_IP	dw	0	; 4Fh: the overlay's entry, from its EXE header
KERNEL_START_CS	dw	0	; 51h
KERNEL_FILE_POS	dd	0	; 53h: where SEEK_READ_HEADER last sought
BIND_RECORD	label	byte	; 57h: the bind record after the program's own image (10h bytes):
BIND_SIGNATURE	dw	0, 0	; 57h: "AI"
BIND_KERNEL_POS	dd	0	; 5Bh: the kernel overlay's EXE header in the file, FFFFxxxx for none
BIND_IMAGE_POS	dd	0	; 5Fh: the kernel image's EXE header in the file
	db	4 dup (0)
KERNEL_HEADER	label	byte	; 67h: the EXE header SEEK_READ_HEADER reads (24h bytes)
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
AIA_DEVICE	db	'AIA_OS  ', 0	; 0A9h
IOCTL_BUFFER	db	8 dup (0)	; 0B2h: the answer: 4149h, 4842h and the kernel's far entry

; FIND_KERNEL: a resident OS/x86 kernel looked for (the EMM, Hummingboard and AIA_OS
; signatures).
FIND_KERNEL:	push	dx	;@0451A
	push	ds	;@0451B
	call	QUERY_KERNEL_RESIDENT	;@0451C
	push	cs	;@0451F
	pop	ds	;@04520
	test	word ptr cs:KERNEL_SEARCH, 1	;@04521
	je	@@1	;@04528
	mov	ax, 0FBA1h	;@0452A
	call	@@11	;@0452D
	jb	@@4	;@04530
@@1:	test	word ptr cs:KERNEL_SEARCH, 2	;@04532
	je	@@2	;@04539
	mov	dx, offset EMM_DEVICE	;@0453B
	call	@@5	;@0453E
	jb	@@4	;@04541
@@2:	test	word ptr cs:KERNEL_SEARCH, 2	;@04543
	je	@@3	;@0454A
	mov	dx, offset HB_DEVICE	;@0454C
	call	@@5	;@0454F
	jb	@@4	;@04552
@@3:	test	word ptr cs:KERNEL_SEARCH, 1	;@04554
	je	@@4	;@0455B
	mov	dx, offset AIA_DEVICE	;@0455D
	call	@@5	;@04560
	jb	@@4	;@04563
@@4:	pop	ds	;@04565
	pop	dx	;@04566
	ret	;@04567
@@5:	push	ax	;@04568
	push	bx	;@04569
	push	cx	;@0456A
	push	dx	;@0456B
	push	si	;@0456C
	xor	ax, ax	;@0456D
	mov	ah, 3Dh	;@0456F
	int	21h	;@04571
	jae	@@6	;@04573
	jmp	@@9	;@04575
@@6:	mov	bx, ax	;@04578
	mov	al, 3	;@0457A
	mov	cx, 8	;@0457C
	mov	dx, offset IOCTL_BUFFER	;@0457F
	mov	si, dx	;@04582
	mov	byte ptr [si], 82h	;@04584
	mov	ah, 44h	;@04587
	int	21h	;@04589
	mov	cx, 0	;@0458B
	mov	ax, word ptr ds:IOCTL_BUFFER	;@0458E
	cmp	ax, 4149h	;@04591
	jne	@@7	;@04594
	mov	ax, word ptr ds:IOCTL_BUFFER+2	;@04596
	cmp	ax, 4842h	;@04599
	jne	@@7	;@0459C
	mov	ax, word ptr ds:IOCTL_BUFFER+4	;@0459E
	mov	word ptr ds:KERNEL_FAR_ENTRY, ax	;@045A1
	mov	ax, word ptr ds:IOCTL_BUFFER+6	;@045A4
	mov	word ptr ds:KERNEL_FAR_ENTRY+2, ax	;@045A7
	mov	byte ptr cs:KERNEL_UNLOCATED, 0	;@045AA
	mov	byte ptr cs:KERNEL_NOT_RESIDENT, 0	;@045B0
	mov	cx, 0FFFFh	;@045B6
@@7:	mov	ah, 3Eh	;@045B9
	int	21h	;@045BB
	cmp	cx, 0	;@045BD
	jne	@@8	;@045C0
	jmp	short @@9	;@045C2
@@8:	stc	;@045C4
	jmp	short @@10	;@045C5
@@9:	clc	;@045C7
@@10:	pop	si	;@045C8
	pop	dx	;@045C9
	pop	cx	;@045CA
	pop	bx	;@045CB
	pop	ax	;@045CC
	ret	;@045CD
@@11:	push	bx	;@045CE
	push	es	;@045CF
	push	di	;@045D0
	mov	word ptr ds:IOCTL_BUFFER, 0	;@045D1
	mov	word ptr ds:IOCTL_BUFFER+2, 0	;@045D7
	mov	bx, 82h	;@045DD
	push	cs	;@045E0
	pop	es	;@045E1
	mov	di, offset IOCTL_BUFFER	;@045E2
	int	2Fh	;@045E5
	jae	@@13	;@045E7
@@12:	clc	;@045E9
	jmp	short @@14	;@045EA
@@13:	cmp	word ptr ds:IOCTL_BUFFER, 4149h	;@045EC
	jne	@@12	;@045F2
	cmp	word ptr ds:IOCTL_BUFFER+2, 4842h	;@045F4
	jne	@@12	;@045FA
	mov	ax, word ptr ds:IOCTL_BUFFER+4	;@045FC
	mov	word ptr ds:KERNEL_FAR_ENTRY, ax	;@045FF
	mov	ax, word ptr ds:IOCTL_BUFFER+6	;@04602
	mov	word ptr ds:KERNEL_FAR_ENTRY+2, ax	;@04605
	mov	byte ptr cs:KERNEL_UNLOCATED, 0	;@04608
	mov	byte ptr cs:KERNEL_NOT_RESIDENT, 0	;@0460E
	stc	;@04614
@@14:	pop	di	;@04615
	pop	es	;@04616
	pop	bx	;@04617
	ret	;@04618

; ENSURE_KERNEL_LOADED: the kernel overlay loaded if it is not yet.
ENSURE_KERNEL_LOADED:	push	ds	;@04619
	push	es	;@0461A
	push	si	;@0461B
	push	di	;@0461C
	push	cs	;@0461D
	pop	ds	;@0461E
	call	FIND_KERNEL_FILE	;@0461F
	jae	@@1	;@04622
	pop	di	;@04624
	pop	si	;@04625
	pop	es	;@04626
	pop	ds	;@04627
	ret	;@04628
@@1:	call	SEEK_KERNEL_IMAGE	;@04629
	mov	ax, word ptr ds:KERNEL_LOAD_SEG	;@0462C
	mov	word ptr cs:KERNEL_SEG_BOUND, ax	;@0462F
	clc	;@04633
	pop	di	;@04634
	pop	si	;@04635
	pop	es	;@04636
	pop	ds	;@04637
	ret	;@04638

; SEEK_READ_HEADER: the kernel file sought to DX:BX and its header read ("seek error").
SEEK_READ_HEADER:	push	es	;@04639
	push	ds	;@0463A
	push	si	;@0463B
	mov	word ptr ds:KERNEL_FILE_POS, bx	;@0463C
	mov	word ptr ds:KERNEL_FILE_POS+2, ax	;@04640
	mov	cx, ax	;@04643
	mov	dx, bx	;@04645
	mov	bx, word ptr ds:KERNEL_HANDLE	;@04647
	xor	al, al	;@0464B
	mov	ah, 42h	;@0464D
	int	21h	;@0464F
	jae	@@2	;@04651
	push	cs	;@04653
	pop	ds	;@04654
	jmp	@@1	;@04655
MSG_SEEK_ERROR	equ	$
	db	'seek error$'	;@04658
@@1:	mov	dx, offset MSG_SEEK_ERROR	;@04663
	jmp	FATAL_MESSAGE	;@04666
@@2:	mov	cx, 24h	;@04669
	mov	dx, offset KERNEL_HEADER	;@0466C
	mov	ah, 3Fh	;@0466F
	int	21h	;@04671
	jae	@@4	;@04673
	push	cs	;@04675
	pop	ds	;@04676
	jmp	@@3	;@04677
MSG_FAILED_READING_HEADER	equ	$
	db	'Failed reading header$'	;@0467A
@@3:	mov	dx, offset MSG_FAILED_READING_HEADER	;@04690
	jmp	FATAL_MESSAGE	;@04693
@@4:	mov	ax, word ptr ds:KHDR_SIGNATURE	;@04696
	cmp	ax, 5A4Dh	;@04699
	je	@@6	;@0469C
	push	cs	;@0469E
	pop	ds	;@0469F
	jmp	@@5	;@046A0
MSG_NOT_AN_EXE_FILE_SIGNATURE	equ	$
	db	'Not an exe file signature$'	;@046A3
@@5:	mov	dx, offset MSG_NOT_AN_EXE_FILE_SIGNATURE	;@046BD
	jmp	FATAL_MESSAGE	;@046C0
@@6:	call	EXE_IMAGE_SIZE	;@046C3
	mov	ax, word ptr ds:KHDR_CS	;@046C6
	add	ax, word ptr ds:KERNEL_LOAD_SEG	;@046C9
	mov	bx, word ptr ds:KHDR_IP	;@046CD
	pop	si	;@046D1
	pop	ds	;@046D2
	pop	es	;@046D3
	ret	;@046D4

; FATAL_MESSAGE: the "$"-ended message DX printed, and the program ended.
FATAL_MESSAGE:	mov	ah, 9	;@046D5
	int	21h	;@046D7
	mov	ah, 4Ch	;@046D9
	int	21h	;@046DB
	hlt	;@046DD

; EXE_IMAGE_SIZE: the size of the kernel's load image, from its EXE header.
EXE_IMAGE_SIZE:	call	@@4	;@046DE
	call	@@13	;@046E1
	call	@@24	;@046E4
	ret	;@046E7
@@1:	mov	bx, word ptr ds:KHDR_HEADER_PARAS	;@046E8
	mov	al, 4	;@046EC
	call	SHL_32_BY_AL	;@046EE
	push	ax	;@046F1
	push	bx	;@046F2
	mov	bx, word ptr ds:KHDR_PAGES	;@046F3
	cmp	word ptr ds:KHDR_LAST_PAGE, 0	;@046F7
	jne	@@2	;@046FC
	mov	al, 9	;@046FE
	call	SHL_32_BY_AL	;@04700
	jmp	@@3	;@04703
@@2:	dec	bx	;@04706
	mov	al, 9	;@04707
	call	SHL_32_BY_AL	;@04709
	add	bx, word ptr ds:KHDR_LAST_PAGE	;@0470C
	adc	ax, 0	;@04710
@@3:	pop	dx	;@04713
	pop	cx	;@04714
	sub	bx, dx	;@04715
	sbb	ax, cx	;@04717
	ret	;@04719
@@4:	push	es	;@0471A
	call	@@1	;@0471B
	mov	word ptr ds:OVERLAY_IMAGE_SIZE, bx	;@0471E
	mov	word ptr ds:OVERLAY_IMAGE_SIZE+2, ax	;@04722
	push	ax	;@04725
	push	bx	;@04726
	mov	bx, word ptr ds:KHDR_MIN_ALLOC	;@04727
	mov	al, 4	;@0472B
	call	SHL_32_BY_AL	;@0472D
	pop	dx	;@04730
	pop	cx	;@04731
	add	bx, dx	;@04732
	adc	ax, cx	;@04734
	add	bx, 0Fh	;@04736
	adc	ax, 0	;@04739
	push	cx	;@0473C
	mov	cl, 4	;@0473D
	call	SHIFT_RIGHT_32	;@0473F
	pop	cx	;@04742
	mov	word ptr ds:KERNEL_IMAGE_PARAS, bx	;@04743
	add	bx, word ptr ds:KERNEL_EXTRA_PARAS	;@04747
	mov	cx, bx	;@0474B
	cmp	byte ptr ds:KERNEL_KEEP_BLOCK, 0	;@0474D
	jne	@@5	;@04752
	jmp	@@9	;@04754
@@5:	mov	ax, word ptr ds:KERNEL_BLOCK_PARAS	;@04757
	cmp	ax, 0	;@0475A
	jne	@@6	;@0475D
	jmp	@@9	;@0475F
@@6:	sub	ax, bx	;@04762
	jne	@@7	;@04764
	mov	ax, word ptr ds:KERNEL_BLOCK_SEG	;@04766
	jmp	@@11	;@04769
	db	0EBh, 33h, 90h	;@0476C
@@7:	mov	ax, word ptr ds:KERNEL_BLOCK_SEG	;@0476F
	mov	es, ax	;@04772
	mov	ah, 49h	;@04774
	nosmart
	call	far ptr DOS_FREE_HOOK	;@04776
	smart
	jae	@@9	;@0477B
	push	cs	;@0477D
	pop	ds	;@0477E
	jmp	@@8	;@0477F
MSG_PROBLEM_RELEASING_MEMORY	equ	$
	db	'Problem releasing memory$'	;@04782
@@8:	mov	dx, offset MSG_PROBLEM_RELEASING_MEMORY	;@0479B
	jmp	FATAL_MESSAGE	;@0479E
@@9:	mov	ah, 48h	;@047A1
	nosmart
	call	far ptr DOS_ALLOC_HOOK	;@047A3
	smart
	jae	@@11	;@047A8
	push	cs	;@047AA
	pop	ds	;@047AB
	jmp	@@10	;@047AC
MSG_NO_OVERLAY_MEMORY	equ	$
	db	'Insufficient memory to load overlay$'	;@047AF
@@10:	mov	dx, offset MSG_NO_OVERLAY_MEMORY	;@047D3
	jmp	FATAL_MESSAGE	;@047D6
@@11:	cmp	byte ptr ds:KERNEL_KEEP_BLOCK, 0	;@047D9
	je	@@12	;@047DE
	mov	word ptr ds:KERNEL_BLOCK_SEG, ax	;@047E0
	mov	word ptr ds:KERNEL_BLOCK_PARAS, cx	;@047E3
@@12:	mov	word ptr ds:KERNEL_LOAD_SEG, ax	;@047E7
	mov	word ptr ds:KERNEL_RELOC_BASE, ax	;@047EA
	pop	es	;@047ED
	ret	;@047EE
@@13:	push	ds	;@047EF
	mov	bx, word ptr ds:KERNEL_FILE_POS	;@047F0
	mov	ax, word ptr ds:KERNEL_FILE_POS+2	;@047F4
	push	ax	;@047F7
	push	bx	;@047F8
	mov	bx, word ptr ds:KHDR_HEADER_PARAS	;@047F9
	xor	ax, ax	;@047FD
	mov	al, 4	;@047FF
	call	SHL_32_BY_AL	;@04801
	pop	dx	;@04804
	pop	cx	;@04805
	add	bx, dx	;@04806
	adc	ax, cx	;@04808
	mov	cx, ax	;@0480A
	mov	dx, bx	;@0480C
	xor	al, al	;@0480E
	mov	bx, word ptr ds:KERNEL_HANDLE	;@04810
	mov	ah, 42h	;@04814
	int	21h	;@04816
	jae	@@15	;@04818
	push	cs	;@0481A
	pop	ds	;@0481B
	jmp	@@14	;@0481C
MSG_CANNOT_LOAD_OVERLAY	equ	$
	db	'Cannot load kernel overlay$'	;@0481F
@@14:	mov	dx, offset MSG_CANNOT_LOAD_OVERLAY	;@0483A
	jmp	FATAL_MESSAGE	;@0483D
@@15:	mov	ax, word ptr ds:KERNEL_LOAD_SEG	;@04840
	mov	ds, ax	;@04843
	mov	bx, word ptr cs:OVERLAY_IMAGE_SIZE	;@04845
	mov	ax, word ptr cs:OVERLAY_IMAGE_SIZE+2	;@0484A
	mov	word ptr cs:OVERLAY_BYTES_LEFT, bx	;@0484E
	mov	word ptr cs:OVERLAY_BYTES_LEFT+2, ax	;@04853
@@16:	mov	bx, word ptr cs:OVERLAY_BYTES_LEFT	;@04857
	mov	ax, word ptr cs:OVERLAY_BYTES_LEFT+2	;@0485C
	push	ax	;@04860
	push	bx	;@04861
	mov	bx, 2000h	;@04862
	xor	ax, ax	;@04865
	pop	dx	;@04867
	pop	cx	;@04868
	cmp	cx, ax	;@04869
	jne	@@17	;@0486B
	cmp	dx, bx	;@0486D
	jae	@@18	;@0486F
	mov	bx, dx	;@04871
	jmp	short @@18	;@04873
@@17:	ja	@@18	;@04875
	mov	ax, cx	;@04877
	mov	bx, dx	;@04879
@@18:	xor	cx, cx	;@0487B
	mov	cx, bx	;@0487D
	mov	bx, word ptr cs:KERNEL_HANDLE	;@0487F
	xor	dx, dx	;@04884
	mov	ah, 3Fh	;@04886
	int	21h	;@04888
	jae	@@20	;@0488A
	push	cs	;@0488C
	pop	ds	;@0488D
	jmp	@@19	;@0488E
MSG_CANNOT_READ_OVERLAY	equ	$
	db	'Cannot read kernel overlay$'	;@04891
@@19:	mov	dx, offset MSG_CANNOT_READ_OVERLAY	;@048AC
	jmp	FATAL_MESSAGE	;@048AF
@@20:	cmp	ax, cx	;@048B2
	je	@@22	;@048B4
	push	cs	;@048B6
	pop	ds	;@048B7
	jmp	@@21	;@048B8
MSG_OVERLAY_READ_ERROR	equ	$
	db	'Error reading kernel overlay$'	;@048BB
@@21:	mov	dx, offset MSG_OVERLAY_READ_ERROR	;@048D8
	jmp	FATAL_MESSAGE	;@048DB
@@22:	mov	bx, cx	;@048DE
	xor	ax, ax	;@048E0
	push	ax	;@048E2
	push	bx	;@048E3
	mov	ax, ds	;@048E4
	add	ax, 200h	;@048E6
	mov	ds, ax	;@048E9
	mov	bx, word ptr cs:OVERLAY_BYTES_LEFT	;@048EB
	mov	ax, word ptr cs:OVERLAY_BYTES_LEFT+2	;@048F0
	pop	dx	;@048F4
	pop	cx	;@048F5
	sub	bx, dx	;@048F6
	sbb	ax, cx	;@048F8
	mov	word ptr cs:OVERLAY_BYTES_LEFT, bx	;@048FA
	mov	word ptr cs:OVERLAY_BYTES_LEFT+2, ax	;@048FF
	or	ax, bx	;@04903
	je	@@23	;@04905
	jmp	@@16	;@04907
@@23:	pop	ds	;@0490A
	ret	;@0490B
@@24:	mov	bx, word ptr ds:KERNEL_FILE_POS	;@0490C
	mov	ax, word ptr ds:KERNEL_FILE_POS+2	;@04910
	push	ax	;@04913
	push	bx	;@04914
	xor	ax, ax	;@04915
	mov	bx, word ptr ds:KHDR_RELOC_OFFSET	;@04917
	pop	dx	;@0491B
	pop	cx	;@0491C
	add	bx, dx	;@0491D
	adc	ax, cx	;@0491F
	mov	cx, ax	;@04921
	mov	dx, bx	;@04923
	mov	bx, word ptr ds:KERNEL_HANDLE	;@04925
	xor	ax, ax	;@04929
	mov	ah, 42h	;@0492B
	int	21h	;@0492D
@@25:	mov	dx, word ptr ds:KHDR_RELOC_COUNT	;@0492F
	cmp	dx, 0	;@04933
	jne	@@26	;@04936
	ret	;@04938
@@26:	xor	cx, cx	;@04939
	mov	cx, 1	;@0493B
	cmp	dx, cx	;@0493E
	jge	@@27	;@04940
	mov	cx, dx	;@04942
@@27:	sub	word ptr ds:KHDR_RELOC_COUNT, cx	;@04944
	shl	cx, 1	;@04948
	shl	cx, 1	;@0494A
	mov	dx, offset RELOC_BUFFER	;@0494C
	mov	bx, word ptr ds:KERNEL_HANDLE	;@0494F
	mov	ah, 3Fh	;@04953
	int	21h	;@04955
	jae	@@29	;@04957
	push	cs	;@04959
	pop	ds	;@0495A
	jmp	@@28	;@0495B
MSG_RELOC_READ_ERROR	equ	$
	db	'Error reading relocation data$'	;@0495E
@@28:	mov	dx, offset MSG_RELOC_READ_ERROR	;@0497C
	jmp	FATAL_MESSAGE	;@0497F
@@29:	cmp	ax, cx	;@04982
	jge	@@31	;@04984
	push	cs	;@04986
	pop	ds	;@04987
	jmp	@@30	;@04988
MSG_RELOC_READ_ERROR_2	equ	$
	db	'Error reading relocation data$'	;@0498B
@@30:	mov	dx, offset MSG_RELOC_READ_ERROR_2	;@049A9
	jmp	FATAL_MESSAGE	;@049AC
@@31:	shr	cx, 1	;@049AF
	shr	cx, 1	;@049B1
	xor	bx, bx	;@049B3
	mov	dx, word ptr ds:KERNEL_RELOC_BASE	;@049B5
@@32:	mov	si, word ptr ds:[bx+RELOC_BUFFER]	;@049B9
	mov	ax, word ptr ds:[bx+RELOC_BUFFER+2]	;@049BD
	add	ax, dx	;@049C1
	mov	es, ax	;@049C3
	add	word ptr es:[si], dx	;@049C5
	add	bx, 4	;@049C8
	sub	cx, 1	;@049CB
	jne	@@32	;@049CE
	jmp	@@25	;@049D0

; LOAD_KERNEL: the kernel file opened and its overlay loaded.
LOAD_KERNEL:	push	ds	;@049D3
	push	es	;@049D4
	push	si	;@049D5
	push	cs	;@049D6
	pop	ds	;@049D7
	cmp	word ptr ds:KERNEL_HANDLE, -1	;@049D8
	jne	@@1	;@049DD
	call	OPEN_KERNEL	;@049DF
@@1:	nosmart	;@049E2
	call	far ptr _KERNEL_INFO
	smart
	mov	si, ax	;@049E7
	mov	es, dx	;@049E9
	cmp	byte ptr es:[si+KI_READS_OVERLAY], 0	;@049EB
	jne	@@2	;@049F0
	call	@@4	;@049F2
	call	CLOSE_KERNEL	;@049F5
	jmp	@@3	;@049F8
@@2:	mov	ax, word ptr ds:KERNEL_HANDLE	;@049FB
	mov	word ptr es:[si+KI_FILE_HANDLE], ax	;@049FE
	mov	bx, word ptr ds:BIND_KERNEL_POS	;@04A02
	mov	ax, word ptr ds:BIND_KERNEL_POS+2	;@04A06
	mov	word ptr es:[si+KI_OVERLAY_POS], bx	;@04A09
	mov	word ptr es:[si+KI_OVERLAY_POS+2], ax	;@04A0D
	mov	word ptr ds:KERNEL_HANDLE, 0FFFFh	;@04A11
@@3:	pop	si	;@04A17
	pop	es	;@04A18
	pop	ds	;@04A19
	ret	;@04A1A
@@4:	mov	bx, word ptr ds:BIND_KERNEL_POS	;@04A1B
	mov	ax, word ptr ds:BIND_KERNEL_POS+2	;@04A1F
	mov	byte ptr cs:KERNEL_KEEP_BLOCK, 1	;@04A22
	call	SEEK_READ_HEADER	;@04A28
	mov	byte ptr cs:KERNEL_KEEP_BLOCK, 0	;@04A2B
	mov	word ptr ds:KERNEL_START_IP, bx	;@04A31
	mov	word ptr ds:KERNEL_START_CS, ax	;@04A35
	mov	word ptr es:[si+KI_START_IP], bx	;@04A38
	mov	word ptr es:[si+KI_START_CS], ax	;@04A3C
	mov	ax, word ptr cs:KERNEL_LOAD_SEG	;@04A40
	mov	word ptr es:[si+KI_LOAD_SEG], ax	;@04A44
	mov	word ptr cs:KERNEL_SEG_LOADED, ax	;@04A48
	mov	ax, word ptr cs:KERNEL_IMAGE_PARAS	;@04A4C
	mov	word ptr es:[si+KI_IMAGE_PARAS], ax	;@04A50
	ret	;@04A54

; READ_EXE_HEADER: the kernel's EXE header read and checked ("MZ").
READ_EXE_HEADER:	mov	dx, offset OWN_EXE_HEADER	;@04A55
	mov	cx, 24h	;@04A58
	mov	bx, word ptr ds:KERNEL_HANDLE	;@04A5B
	mov	ah, 3Fh	;@04A5F
	int	21h	;@04A61
	jae	@@1	;@04A63
	jmp	@@7	;@04A65
@@1:	mov	bx, dx	;@04A68
	mov	ax, word ptr [bx]	;@04A6A
	cmp	ax, 5A4Dh	;@04A6C
	je	@@2	;@04A6F
	jmp	@@7	;@04A71
@@2:	mov	bx, word ptr ds:OWN_HDR_PARAGRAPHS	;@04A74
	cmp	bx, 20h	;@04A78
	jg	@@3	;@04A7B
	jmp	@@7	;@04A7D
@@3:	sub	bx, 20h	;@04A80
	mov	al, 4	;@04A83
	call	SHL_32_BY_AL	;@04A85
	mov	cx, ax	;@04A88
	mov	dx, bx	;@04A8A
	xor	al, al	;@04A8C
	mov	bx, word ptr ds:KERNEL_HANDLE	;@04A8E
	mov	ah, 42h	;@04A92
	int	21h	;@04A94
	jae	@@4	;@04A96
	jmp	@@7	;@04A98
@@4:	mov	cx, 10h	;@04A9B
	mov	dx, offset BIND_RECORD	;@04A9E
	mov	ah, 3Fh	;@04AA1
	int	21h	;@04AA3
	jae	@@5	;@04AA5
	jmp	@@7	;@04AA7
@@5:	cmp	word ptr ds:BIND_SIGNATURE, 4941h	;@04AAA
	je	@@6	;@04AB0
	jmp	@@7	;@04AB2
@@6:	mov	ax, 0	;@04AB5
	jmp	@@8	;@04AB8
@@7:	mov	ax, 0FFFFh	;@04ABB
@@8:	ret	;@04ABE

; SEEK_KERNEL_IMAGE: the file positioned at the kernel image.
SEEK_KERNEL_IMAGE:	mov	word ptr ds:KERNEL_EXTRA_PARAS, 0	;@04ABF
	mov	bx, word ptr ds:BIND_IMAGE_POS	;@04AC5
	mov	ax, word ptr ds:BIND_IMAGE_POS+2	;@04AC9
	call	SEEK_READ_HEADER	;@04ACC
	xor	bx, bx	;@04ACF
	mov	word ptr ds:KERNEL_FAR_ENTRY, bx	;@04AD1
	mov	word ptr ds:KERNEL_FAR_ENTRY+2, ax	;@04AD5
	mov	byte ptr ds:KERNEL_UNLOCATED, 0	;@04AD8
	ret	;@04ADD

; PROGRAM_PATH: AX:BX = the program's own path, after its environment.
PROGRAM_PATH:	push	es	;@04ADE
	mov	ah, 62h	;@04ADF
	int	21h	;@04AE1
	mov	es, bx	;@04AE3
	mov	ax, word ptr es:[PSP_ENVIRONMENT]	;@04AE5
	mov	es, ax	;@04AE9
	xor	di, di	;@04AEB
	xor	al, al	;@04AED
@@1:	mov	cx, 0FFFFh	;@04AEF
	repne scasb	;@04AF2
	cmp	al, byte ptr es:[di]	;@04AF4
	je	@@2	;@04AF7
	jmp	@@1	;@04AF9
@@2:	add	di, 3	;@04AFB
	mov	ax, es	;@04AFE
	mov	bx, di	;@04B00
	pop	es	;@04B02
	ret	;@04B03

; OPEN_OWN_FILE: the program's own file opened and its kernel's header read.
OPEN_OWN_FILE:	call	PROGRAM_PATH	;@04B04
	mov	word ptr ds:OWN_PATH, bx	;@04B07
	mov	word ptr ds:OWN_PATH+2, ax	;@04B0B
	call	@@1	;@04B0E
	ret	;@04B11
@@1:	mov	bx, word ptr ds:OWN_PATH	;@04B12
	mov	ax, word ptr ds:OWN_PATH+2	;@04B16
	push	ds	;@04B19
	mov	ds, ax	;@04B1A
	mov	dx, bx	;@04B1C
	xor	al, al	;@04B1E
	mov	ah, 3Dh	;@04B20
	int	21h	;@04B22
	pop	ds	;@04B24
	jae	@@2	;@04B25
	mov	ax, 0FFFFh	;@04B27
	jmp	@@8	;@04B2A
@@2:	mov	word ptr ds:KERNEL_HANDLE, ax	;@04B2D
	mov	bx, ax	;@04B30
	call	READ_EXE_HEADER	;@04B32
	cmp	ax, 0FFFFh	;@04B35
	jne	@@3	;@04B38
	jmp	@@6	;@04B3A
@@3:	mov	bx, word ptr ds:BIND_KERNEL_POS	;@04B3D
	mov	ax, word ptr ds:BIND_KERNEL_POS+2	;@04B41
	cmp	ax, 0FFFFh	;@04B44
	jne	@@4	;@04B47
	jmp	@@6	;@04B49
@@4:	mov	bx, word ptr ds:BIND_IMAGE_POS	;@04B4C
	mov	ax, word ptr ds:BIND_IMAGE_POS+2	;@04B50
	cmp	ax, 0FFFFh	;@04B53
	jne	@@5	;@04B56
	jmp	@@6	;@04B58
@@5:	jmp	@@7	;@04B5B
@@6:	mov	bx, word ptr ds:KERNEL_HANDLE	;@04B5E
	mov	ah, 3Eh	;@04B62
	int	21h	;@04B64
	mov	ax, 0FFFFh	;@04B66
	jmp	@@8	;@04B69
@@7:	mov	ax, word ptr ds:KERNEL_HANDLE	;@04B6C
@@8:	pop	es	;@04B6F
	ret	;@04B70

; QUERY_KERNEL_RESIDENT: the resident kernel's INT 21h hook asked (AH=2Bh with CX:DX = "AI?A").
QUERY_KERNEL_RESIDENT:	push	ax	;@04B71
	push	bx	;@04B72
	push	cx	;@04B73
	push	dx	;@04B74
	mov	cx, 4149h	;@04B75
	mov	dx, 413Fh	;@04B78
	mov	ah, 2Bh	;@04B7B
	int	21h	;@04B7D
	cmp	al, 0FFh	;@04B7F
	jne	@@1	;@04B81
	jmp	@@1	;@04B83
@@1:	pop	dx	;@04B86
	pop	cx	;@04B87
	pop	bx	;@04B88
	pop	ax	;@04B89
	ret	;@04B8A

; FIND_KERNEL_FILE: carry unless the kernel is found in the program's own file.
FIND_KERNEL_FILE:	call	QUERY_KERNEL_RESIDENT	;@04B8B
	call	OPEN_OWN_FILE	;@04B8E
	cmp	ax, 0FFFFh	;@04B91
	je	@@1	;@04B94
	clc	;@04B96
	ret	;@04B97
@@1:	stc	;@04B98
	ret	;@04B99

; OPEN_KERNEL: the kernel file opened ("Cannot open kernel").
OPEN_KERNEL:	mov	bx, word ptr ds:OWN_PATH	;@04B9A
	mov	ax, word ptr ds:OWN_PATH+2	;@04B9E
	push	ds	;@04BA1
	mov	ds, ax	;@04BA2
	mov	dx, bx	;@04BA4
	xor	al, al	;@04BA6
	mov	ah, 3Dh	;@04BA8
	int	21h	;@04BAA
	jae	@@2	;@04BAC
	push	cs	;@04BAE
	pop	ds	;@04BAF
	jmp	@@1	;@04BB0
MSG_CANNOT_OPEN_KERNEL	equ	$
	db	'Cannot open kernel$'	;@04BB3
@@1:	mov	dx, offset MSG_CANNOT_OPEN_KERNEL	;@04BC6
	jmp	FATAL_MESSAGE	;@04BC9
@@2:	pop	ds	;@04BCC
	mov	word ptr ds:KERNEL_HANDLE, ax	;@04BCD
	ret	;@04BD0

; CLOSE_KERNEL: the kernel file closed ("Error closing file").
CLOSE_KERNEL:	mov	bx, word ptr ds:KERNEL_HANDLE	;@04BD1
	cmp	bx, -1	;@04BD5
	je	@@3	;@04BD8
	mov	ah, 3Eh	;@04BDA
	int	21h	;@04BDC
	jae	@@2	;@04BDE
	push	cs	;@04BE0
	pop	ds	;@04BE1
	jmp	@@1	;@04BE2
MSG_ERROR_CLOSING_FILE	equ	$
	db	'Error closing file$'	;@04BE5
@@1:	mov	dx, offset MSG_ERROR_CLOSING_FILE	;@04BF8
	jmp	FATAL_MESSAGE	;@04BFB
@@2:	mov	word ptr ds:KERNEL_HANDLE, 0FFFFh	;@04BFE
@@3:	ret	;@04C04
	db	'VQP', 0FCh, 83h, 0F9h, 0, 7Eh, 12h, 8Ah, 4, '<ar', 6, '<zw', 2	;@04C05
	db	2Ch, 20h, 88h, 4, 46h, 49h, 0EBh, 0E9h, 'XY^', 0C3h

; ERROR_NO_KERNEL: "OS/x86: Cannot find operating system kernel".
ERROR_NO_KERNEL:	push	cs	;@04C24
	pop	ds	;@04C25
	jmp	@@1	;@04C26
MSG_NO_OS_KERNEL	equ	$
	db	'OS/x86: Cannot find operating system kernel$'	;@04C29
@@1:	mov	dx, offset MSG_NO_OS_KERNEL	;@04C55
	jmp	FATAL_MESSAGE	;@04C58
	db	55h, 8Bh, 0ECh, 8Bh, 46h, 6, 2Eh, 0A3h, 2, 0, 5Dh, 0CBh, 55h, 8Bh	;@04C5B
	db	0ECh, 8Bh, 46h, 6, 2Eh, 0A3h, 2, 0, 2Eh, 0C6h, 6, 0, 0, 0FFh, 2Eh
	db	0C6h, 6, 1, 0, 0FFh, 0E8h, 9Ah, 0F8h, 2Eh, 80h, 3Eh, 0, 0, 0, 75h
	db	5, 0B8h, 1, 0, 0EBh, 3, 0B8h, 0, 0, 5Dh, 0CBh

; _KERNEL_START: the kernel loaded and started (request 0Bh when it fails).
_KERNEL_START:	cmp	byte ptr cs:KERNEL_UNLOCATED, 0	;@04C92
	je	@@1	;@04C98
	call	FIND_KERNEL	;@04C9A
	cmp	byte ptr cs:KERNEL_UNLOCATED, 0	;@04C9D
	je	@@1	;@04CA3
	call	ENSURE_KERNEL_LOADED	;@04CA5
	jae	@@1	;@04CA8
	mov	ax, 0Bh	;@04CAA
	retf	;@04CAD
@@1:	cmp	byte ptr cs:KERNEL_NOT_RESIDENT, 0	;@04CAE
	jne	@@2	;@04CB4
	call	@@3	;@04CB6
	mov	ax, 0	;@04CB9
	retf	;@04CBC
@@2:	call	LOAD_KERNEL	;@04CBD
	call	@@3	;@04CC0
	mov	ax, 0	;@04CC3
	jmp	dword ptr cs:KERNEL_FAR_ENTRY	;@04CC6
@@3:	mov	bx, S446	;@04CCB
	mov	cx, S446	;@04CCE
	mov	si, offset DOS_ALLOC_HOOK	;@04CD1
	mov	di, offset DOS_FREE_HOOK	;@04CD4
	mov	ax, 0FFFFh	;@04CD7
	call	dword ptr cs:KERNEL_FAR_ENTRY	;@04CDA
	ret	;@04CDF

; _KERNEL_INFO and the request stubs after it: each loads the kernel if need be, then passes
; its request number (AX) to the kernel's entry. _KERNEL_INFO is request 19h.
_KERNEL_INFO:	cmp	byte ptr cs:KERNEL_UNLOCATED, 0	;@04CE0
	je	KERNEL_CALL_STUBS_1	;@04CE6
	call	FIND_KERNEL	;@04CE8

; KERNEL_CALL_STUBS: far entries that load the kernel if need be and call its function n (in AX).
KERNEL_CALL_STUBS:	cmp	byte ptr cs:KERNEL_UNLOCATED, 0	;@04CEB
	je	KERNEL_CALL_STUBS_1	;@04CF1
	call	ENSURE_KERNEL_LOADED	;@04CF3
	jae	KERNEL_CALL_STUBS_1	;@04CF6
	xor	dx, dx	;@04CF8
	xor	ax, ax	;@04CFA
	retf	;@04CFC
KERNEL_CALL_STUBS_1:	mov	ax, 19h	;@04CFD
	jmp	dword ptr cs:KERNEL_FAR_ENTRY	;@04D00
	db	2Eh, 80h, 3Eh, 0, 0, 0, 74h, 13h, 0E8h, 0Ah, 0F8h, 2Eh, 80h, 3Eh	;@04D05
	db	0, 0, 0, 74h, 8, 0E8h, 0FEh, 0F8h, 73h, 3, 0E8h, 4, 0FFh, 0B8h
	db	1, 0, 2Eh, 0FFh, 2Eh, 4Bh, 0, 2Eh, 80h, 3Eh, 0, 0, 0, 74h, 13h
	db	0E8h, 0E7h, 0F7h, 2Eh, 80h, 3Eh, 0, 0, 0, 74h, 8, 0E8h, 0DBh, 0F8h
	db	73h, 3, 0E8h, 0E1h, 0FEh, 0B8h, 2, 0, 2Eh, 0FFh, 2Eh, 4Bh, 0

; _KERNEL_CALL_03: kernel request 3.
_KERNEL_CALL_03:	cmp	byte ptr cs:KERNEL_UNLOCATED, 0	;@04D4B
	je	@@1	;@04D51
	call	FIND_KERNEL	;@04D53
	cmp	byte ptr cs:KERNEL_UNLOCATED, 0	;@04D56
	je	@@1	;@04D5C
	call	ENSURE_KERNEL_LOADED	;@04D5E
	jae	@@1	;@04D61
	call	ERROR_NO_KERNEL	;@04D63
@@1:	mov	ax, 3	;@04D66
	jmp	dword ptr cs:KERNEL_FAR_ENTRY	;@04D69
	db	2Eh, 80h, 3Eh, 0, 0, 0, 74h, 13h, 0E8h, 0A1h, 0F7h, 2Eh, 80h, 3Eh	;@04D6E
	db	0, 0, 0, 74h, 8, 0E8h, 95h, 0F8h, 73h, 3, 0E8h, 9Bh, 0FEh, 0B8h
	db	4, 0, 2Eh, 0FFh, 2Eh, 4Bh, 0

; _KERNEL_CALL_05: kernel request 5.
_KERNEL_CALL_05:	cmp	byte ptr cs:KERNEL_UNLOCATED, 0	;@04D91
	je	@@1	;@04D97
	call	FIND_KERNEL	;@04D99
	cmp	byte ptr cs:KERNEL_UNLOCATED, 0	;@04D9C
	je	@@1	;@04DA2
	call	ENSURE_KERNEL_LOADED	;@04DA4
	jae	@@1	;@04DA7
	call	ERROR_NO_KERNEL	;@04DA9
@@1:	mov	ax, 5	;@04DAC
	jmp	dword ptr cs:KERNEL_FAR_ENTRY	;@04DAF
	db	2Eh, 80h, 3Eh, 0, 0, 0, 74h, 13h, 0E8h, 5Bh, 0F7h, 2Eh, 80h, 3Eh	;@04DB4
	db	0, 0, 0, 74h, 8, 0E8h, 4Fh, 0F8h, 73h, 3, 0E8h, 55h, 0FEh, 0B8h
	db	6, 0, 2Eh, 0FFh, 2Eh, 4Bh, 0, 2Eh, 80h, 3Eh, 0, 0, 0, 74h, 13h
	db	0E8h, 38h, 0F7h, 2Eh, 80h, 3Eh, 0, 0, 0, 74h, 8, 0E8h, 2Ch, 0F8h
	db	73h, 3, 0E8h, 32h, 0FEh, 0B8h, 8, 0, 2Eh, 0FFh, 2Eh, 4Bh, 0, 2Eh
	db	80h, 3Eh, 0, 0, 0, 74h, 13h, 0E8h, 15h, 0F7h, 2Eh, 80h, 3Eh, 0
	db	0, 0, 74h, 8, 0E8h, 9, 0F8h, 73h, 3, 0E8h, 0Fh, 0FEh, 0B8h, 9
	db	0, 2Eh, 0FFh, 2Eh, 4Bh, 0, 2Eh, 80h, 3Eh, 0, 0, 0, 74h, 13h, 0E8h
	db	0F2h, 0F6h, 2Eh, 80h, 3Eh, 0, 0, 0, 74h, 8, 0E8h, 0E6h, 0F7h, 73h
	db	3, 0E8h, 0ECh, 0FDh, 0B8h, 0Ah, 0, 2Eh, 0FFh, 2Eh, 4Bh, 0, 2Eh
	db	80h, 3Eh, 0, 0, 0, 74h, 13h, 0E8h, 0CFh, 0F6h, 2Eh, 80h, 3Eh, 0
	db	0, 0, 74h, 8, 0E8h, 0C3h, 0F7h, 73h, 3, 0E8h, 0C9h, 0FDh, 0B8h
	db	0Bh, 0, 2Eh, 0FFh, 2Eh, 4Bh, 0, 2Eh, 80h, 3Eh, 0, 0, 0, 74h, 13h
	db	0E8h, 0ACh, 0F6h, 2Eh, 80h, 3Eh, 0, 0, 0, 74h, 8, 0E8h, 0A0h, 0F7h
	db	73h, 3, 0E8h, 0A6h, 0FDh, 0B8h, 0Ch, 0, 2Eh, 0FFh, 2Eh, 4Bh, 0
	db	2Eh, 80h, 3Eh, 0, 0, 0, 74h, 13h, 0E8h, 89h, 0F6h, 2Eh, 80h, 3Eh
	db	0, 0, 0, 74h, 8, 0E8h, 7Dh, 0F7h, 73h, 3, 0E8h, 83h, 0FDh, 0B8h
	db	0Dh, 0, 2Eh, 0FFh, 2Eh, 4Bh, 0, 2Eh, 80h, 3Eh, 0, 0, 0, 74h, 13h
	db	0E8h, 66h, 0F6h, 2Eh, 80h, 3Eh, 0, 0, 0, 74h, 8, 0E8h, 5Ah, 0F7h
	db	73h, 3, 0E8h, 60h, 0FDh, 0B8h, 0Eh, 0, 2Eh, 0FFh, 2Eh, 4Bh, 0
	db	2Eh, 80h, 3Eh, 0, 0, 0, 74h, 13h, 0E8h, 43h, 0F6h, 2Eh, 80h, 3Eh
	db	0, 0, 0, 74h, 8, 0E8h, 37h, 0F7h, 73h, 3, 0E8h, 3Dh, 0FDh, 0B8h
	db	0Fh, 0, 2Eh, 0FFh, 2Eh, 4Bh, 0

; _KERNEL_CALL_10: kernel request 10h.
_KERNEL_CALL_10:	cmp	byte ptr cs:KERNEL_UNLOCATED, 0	;@04EEF
	je	@@1	;@04EF5
	call	FIND_KERNEL	;@04EF7
	cmp	byte ptr cs:KERNEL_UNLOCATED, 0	;@04EFA
	je	@@1	;@04F00
	call	ENSURE_KERNEL_LOADED	;@04F02
	jae	@@1	;@04F05
	call	ERROR_NO_KERNEL	;@04F07
@@1:	mov	ax, 10h	;@04F0A
	jmp	dword ptr cs:KERNEL_FAR_ENTRY	;@04F0D

; _KERNEL_CALL_11: kernel request 11h.
_KERNEL_CALL_11:	cmp	byte ptr cs:KERNEL_UNLOCATED, 0	;@04F12
	je	@@1	;@04F18
	call	FIND_KERNEL	;@04F1A
	cmp	byte ptr cs:KERNEL_UNLOCATED, 0	;@04F1D
	je	@@1	;@04F23
	call	ENSURE_KERNEL_LOADED	;@04F25
	jae	@@1	;@04F28
	call	ERROR_NO_KERNEL	;@04F2A
@@1:	mov	ax, 11h	;@04F2D
	jmp	dword ptr cs:KERNEL_FAR_ENTRY	;@04F30
	db	2Eh, 80h, 3Eh, 0, 0, 0, 74h, 13h, 0E8h, 0DAh, 0F5h, 2Eh, 80h, 3Eh	;@04F35
	db	0, 0, 0, 74h, 8, 0E8h, 0CEh, 0F6h, 73h, 3, 0E8h, 0D4h, 0FCh, 0B8h
	db	12h, 0, 2Eh, 0FFh, 2Eh, 4Bh, 0, 2Eh, 80h, 3Eh, 0, 0, 0, 74h, 13h
	db	0E8h, 0B7h, 0F5h, 2Eh, 80h, 3Eh, 0, 0, 0, 74h, 8, 0E8h, 0ABh, 0F6h
	db	73h, 3, 0E8h, 0B1h, 0FCh, 0B8h, 13h, 0, 2Eh, 0FFh, 2Eh, 4Bh, 0

; _KERNEL_CALL_14: kernel request 14h.
_KERNEL_CALL_14:	cmp	byte ptr cs:KERNEL_UNLOCATED, 0	;@04F7B
	je	@@1	;@04F81
	call	FIND_KERNEL	;@04F83
	cmp	byte ptr cs:KERNEL_UNLOCATED, 0	;@04F86
	je	@@1	;@04F8C
	call	ENSURE_KERNEL_LOADED	;@04F8E
	jae	@@1	;@04F91
	call	ERROR_NO_KERNEL	;@04F93
@@1:	mov	ax, 14h	;@04F96
	jmp	dword ptr cs:KERNEL_FAR_ENTRY	;@04F99

; _KERNEL_CALL_15: kernel request 15h.
_KERNEL_CALL_15:	cmp	byte ptr cs:KERNEL_UNLOCATED, 0	;@04F9E
	je	@@1	;@04FA4
	call	FIND_KERNEL	;@04FA6
	cmp	byte ptr cs:KERNEL_UNLOCATED, 0	;@04FA9
	je	@@1	;@04FAF
	call	ENSURE_KERNEL_LOADED	;@04FB1
	jae	@@1	;@04FB4
	call	ERROR_NO_KERNEL	;@04FB6
@@1:	mov	ax, 15h	;@04FB9
	jmp	dword ptr cs:KERNEL_FAR_ENTRY	;@04FBC
	db	2Eh, 80h, 3Eh, 0, 0, 0, 74h, 13h, 0E8h, 4Eh, 0F5h, 2Eh, 80h, 3Eh	;@04FC1
	db	0, 0, 0, 74h, 8, 0E8h, 42h, 0F6h, 73h, 3, 0E8h, 48h, 0FCh, 0B8h
	db	16h, 0, 2Eh, 0FFh, 2Eh, 4Bh, 0, 2Eh, 80h, 3Eh, 0, 0, 0, 74h, 13h
	db	0E8h, 2Bh, 0F5h, 2Eh, 80h, 3Eh, 0, 0, 0, 74h, 8, 0E8h, 1Fh, 0F6h
	db	73h, 3, 0E8h, 25h, 0FCh, 0B8h, 17h, 0, 2Eh, 0FFh, 2Eh, 4Bh, 0
	db	2Eh, 80h, 3Eh, 0, 0, 0, 74h, 13h, 0E8h, 8, 0F5h, 2Eh, 80h, 3Eh
	db	0, 0, 0, 74h, 8, 0E8h, 0FCh, 0F5h, 73h, 3, 0E8h, 2, 0FCh, 0B8h
	db	1Ah, 0, 2Eh, 0FFh, 2Eh, 4Bh, 0, 2Eh, 80h, 3Eh, 0, 0, 0, 74h, 13h
	db	0E8h, 0E5h, 0F4h, 2Eh, 80h, 3Eh, 0, 0, 0, 74h, 8, 0E8h, 0D9h, 0F5h
	db	73h, 3, 0E8h, 0DFh, 0FBh, 0B8h, 1Bh, 0, 2Eh, 0FFh, 2Eh, 4Bh, 0
	db	2Eh, 80h, 3Eh, 0, 0, 0, 74h, 13h, 0E8h, 0C2h, 0F4h, 2Eh, 80h, 3Eh
	db	0, 0, 0, 74h, 8, 0E8h, 0B6h, 0F5h, 73h, 3, 0E8h, 0BCh, 0FBh, 0B8h
	db	1Ch, 0, 2Eh, 0FFh, 2Eh, 4Bh, 0, 2Eh, 80h, 3Eh, 0, 0, 0, 74h, 13h
	db	0E8h, 9Fh, 0F4h, 2Eh, 80h, 3Eh, 0, 0, 0, 74h, 8, 0E8h, 93h, 0F5h
	db	73h, 3, 0E8h, 99h, 0FBh, 0B8h, 1Dh, 0, 2Eh, 0FFh, 2Eh, 4Bh, 0
	db	2Eh, 80h, 3Eh, 0, 0, 0, 74h, 13h, 0E8h, 7Ch, 0F4h, 2Eh, 80h, 3Eh
	db	0, 0, 0, 74h, 8, 0E8h, 70h, 0F5h, 73h, 3, 0E8h, 76h, 0FBh, 0B8h
	db	1Eh, 0, 2Eh, 0FFh, 2Eh, 4Bh, 0, 2Eh, 80h, 3Eh, 0, 0, 0, 74h, 13h
	db	0E8h, 59h, 0F4h, 2Eh, 80h, 3Eh, 0, 0, 0, 74h, 8, 0E8h, 4Dh, 0F5h
	db	73h, 3, 0E8h, 53h, 0FBh, 0B8h, 1Fh, 0, 2Eh, 0FFh, 2Eh, 4Bh, 0
	db	2Eh, 80h, 3Eh, 0, 0, 0, 74h, 13h, 0E8h, 36h, 0F4h, 2Eh, 80h, 3Eh
	db	0, 0, 0, 74h, 8, 0E8h, 2Ah, 0F5h, 73h, 3, 0E8h, 30h, 0FBh, 0B8h
	db	20h, 0, 2Eh, 0FFh, 2Eh, 4Bh, 0, 2Eh, 80h, 3Eh, 0, 0, 0, 74h, 13h
	db	0E8h, 13h, 0F4h, 2Eh, 80h, 3Eh, 0, 0, 0, 74h, 8, 0E8h, 7, 0F5h
	db	73h, 3, 0E8h, 0Dh, 0FBh, 0B8h, 21h, 0, 2Eh, 0FFh, 2Eh, 4Bh, 0
	db	2Eh, 80h, 3Eh, 0, 0, 0, 74h, 13h, 0E8h, 0F0h, 0F3h, 2Eh, 80h, 3Eh
	db	0, 0, 0, 74h, 8, 0E8h, 0E4h, 0F4h, 73h, 3, 0E8h, 0EAh, 0FAh, 0B8h
	db	22h, 0, 2Eh, 0FFh, 2Eh, 4Bh, 0, 2Eh, 80h, 3Eh, 0, 0, 0, 74h, 13h
	db	0E8h, 0CDh, 0F3h, 2Eh, 80h, 3Eh, 0, 0, 0, 74h, 8, 0E8h, 0C1h, 0F4h
	db	73h, 3, 0E8h, 0C7h, 0FAh, 0B8h, 23h, 0, 2Eh, 0FFh, 2Eh, 4Bh, 0

; _KERNEL_CALL_24: kernel request 24h.
_KERNEL_CALL_24:	cmp	byte ptr cs:KERNEL_UNLOCATED, 0	;@05165
	je	@@1	;@0516B
	call	FIND_KERNEL	;@0516D
	cmp	byte ptr cs:KERNEL_UNLOCATED, 0	;@05170
	je	@@1	;@05176
	call	ENSURE_KERNEL_LOADED	;@05178
	jae	@@1	;@0517B
	call	ERROR_NO_KERNEL	;@0517D
@@1:	mov	ax, 24h	;@05180
	jmp	dword ptr cs:KERNEL_FAR_ENTRY	;@05183

; _KERNEL_CALL_25: kernel request 25h.
_KERNEL_CALL_25:	cmp	byte ptr cs:KERNEL_UNLOCATED, 0	;@05188
	je	@@1	;@0518E
	call	FIND_KERNEL	;@05190
	cmp	byte ptr cs:KERNEL_UNLOCATED, 0	;@05193
	je	@@1	;@05199
	call	ENSURE_KERNEL_LOADED	;@0519B
	jae	@@1	;@0519E
	call	ERROR_NO_KERNEL	;@051A0
@@1:	mov	ax, 25h	;@051A3
	jmp	dword ptr cs:KERNEL_FAR_ENTRY	;@051A6

; SHIFT_RIGHT_32, SHIFT_LEFT_32: the 32-bit value AX:BX shifted by CL.
SHIFT_RIGHT_32:	mov	ch, cl	;@051AB
	shr	bx, cl	;@051AD
	mov	cl, 10h	;@051AF
	sub	cl, ch	;@051B1
	shl	ax, cl	;@051B3
	or	bx, ax	;@051B5
	xor	ax, ax	;@051B7
	ret	;@051B9

; SHL_32_BY_AL: AX:BX shifted left by AL.
SHL_32_BY_AL:	push	cx	;@051BA
	mov	cl, al	;@051BB
	mov	ch, al	;@051BD
	mov	ax, bx	;@051BF
	shl	bx, cl	;@051C1
	mov	cl, 10h	;@051C3
	sub	cl, ch	;@051C5
	shr	ax, cl	;@051C7
	pop	cx	;@051C9
	ret	;@051CA

; DOS_HOOK_STATE: the DOS memory hooks' state (the first allocation answered once).
DOS_HOOK_STATE	db	7 dup (0)	;@051CB

; DOS_ALLOC_HOOK, DOS_FREE_HOOK: INT 21h allocate and free, the loader's own block answered
; without DOS.
DOS_ALLOC_HOOK:	cmp	word ptr cs:DOS_HOOK_STATE+5, 0	;@051D2
	jne	@@1	;@051D8
	cmp	bx, 10h	;@051DA
	jne	@@1	;@051DD
	inc	word ptr cs:DOS_HOOK_STATE+5	;@051DF
	mov	ax, seg S434_START	;@051E4
	clc	;@051E7
	retf	;@051E8
@@1:	int	21h	;@051E9
	retf	;@051EB
DOS_FREE_HOOK:	mov	ax, es	;@051EC
	db	3Dh	;@051EE
	dw	seg S434_START
	mov	ah, 49h	;@051F1
	jne	@@1	;@051F3
	retf	;@051F5
@@1:	int	21h	;@051F6
	retf	;@051F8
S446	ends

S51F	segment byte public 'CODE'
	assume	cs:S51F

; LOADER_DATA_SEG: the segment of LOADER_DATA (the routines here load DS from it), then DGROUP.
LOADER_DATA_SEG	dw	S6FF	;@051F9
	dw	DGROUP
EMS_DEVICE_NAME	db	'EMMXXXX0', 0	; the EMM's device, opened to see if there is one
	db	55h, 8Bh, 0ECh, 81h, 0ECh, 2, 1
	db	1Eh, 2Eh, 8Eh, 1Eh, 9, 0, 56h, 57h, 0F6h, 6, 18h, 0, 1, 74h, 10h, 0F6h
	db	6, 18h, 0, 2, 75h, 3, 0EBh, 6Fh, 90h, 0A1h, 16h, 0, 0E9h, 85h, 0, 1Eh
	db	0Eh, 1Fh, 0BAh, 0Dh, 0, 0B8h, 0, 3Dh, 0CDh, 21h, 1Fh, 8Bh, 0D8h, 72h, 22h, 0B8h
	db	0, 44h, 0CDh, 21h, 72h, 17h, 0F7h, 0C2h, 80h, 0, 74h, 11h, 0B8h, 7, 44h, 0CDh
	db	21h, 72h, 0Ah, 50h, 0B4h, 3Eh, 0CDh, 21h, 58h, 3Ch, 0FFh, 74h, 7, 0B4h, 3Eh, 0CDh
	db	21h, 0EBh, 4Ah, 90h, 0B8h, 67h, 35h, 0CDh, 21h, 8Ch, 0C0h, 0Bh, 0C3h, 74h, 0F2h, 0B4h
	db	40h, 0CDh, 67h, 0Ah, 0E4h, 75h, 0EAh, 0C6h, 6, 18h, 0, 1, 0B4h, 46h, 0CDh, 67h
	db	0Ah, 0E4h, 75h, 0DDh, 3Ch, 32h, 72h, 0D9h, 0A2h, 19h, 0, 0B4h, 41h, 0CDh, 67h, 0Ah
	db	0E4h, 75h, 0CEh, 89h, 1Eh, 10h, 0, 0B4h, 42h, 0CDh, 67h, 0Ah, 0E4h, 75h, 0Eh, 89h
	db	1Eh, 16h, 0, 0C7h, 6, 12h, 0, 0FFh, 0FFh, 8Bh, 0C3h, 0EBh, 7, 33h, 0C0h, 0C6h
	db	6, 18h, 0, 0, 5Fh, 5Eh, 1Fh, 8Bh, 0E5h, 5Dh, 0CBh, 55h, 8Bh, 0ECh, 1Eh, 2Eh
	db	8Eh, 1Eh, 9, 0, 0F6h, 6, 18h, 0, 1, 75h, 3, 0EBh, 4Bh, 90h, 0F6h, 6
	db	18h, 0, 2, 74h, 5, 33h, 0C0h, 0EBh, 42h, 90h, 80h, 0Eh, 18h, 0, 2, 8Bh
	db	46h, 8, 0A3h, 14h, 0, 8Bh, 5Eh, 6, 89h, 1Eh, 16h, 0, 8Bh, 56h, 0Ah, 0Bh
	db	0D2h, 75h, 0Dh, 0B4h, 43h, 0CDh, 67h, 0Ah, 0E4h, 75h, 1Dh, 80h, 0Eh, 18h, 0, 4
	db	89h, 16h, 12h, 0, 0B4h, 47h, 0CDh, 67h, 0Ah, 0E4h, 75h, 0Ch, 8Bh, 16h, 12h, 0
	db	0B4h, 48h, 0CDh, 67h, 8Ah, 0C4h, 0EBh, 3, 0B8h, 0FFh, 0FFh, 1Fh, 5Dh, 0CAh, 6, 0
	db	55h, 8Bh, 0ECh, 1Eh, 2Eh, 8Eh, 1Eh, 9, 0, 0F6h, 6, 18h, 0, 4, 74h, 17h
	db	8Bh, 16h, 12h, 0, 0Bh, 0D2h, 78h, 0Fh, 0B4h, 45h, 0CDh, 67h, 0C7h, 6, 12h, 0
	db	0FFh, 0FFh, 0C6h, 6, 18h, 0, 0, 1Fh, 5Dh, 0CBh

; _LOAD_PROGRAM: the protected-mode program (the .OVY file) opened and loaded.
; Its locals: the DOS version (major in AH), and the first 20h bytes at 1 MB (a VDISK's
; boot sector, if there is one).
DOS_VERSION	equ	-22h
BOOT_SECTOR	equ	-20h
_LOAD_PROGRAM:	push	bp	;@05347
	mov	bp, sp	;@05348
	sub	sp, 22h	;@0534A
	push	ds	;@0534D
	mov	ds, word ptr cs:LOADER_DATA_SEG	;@0534E
	push	si	;@05353
	push	di	;@05354
	test	byte ptr ds:LOADER_FLAGS, 1	;@05355
	je	@@1	;@0535A
	test	byte ptr ds:LOADER_FLAGS, 2	;@0535C
	je	@@2	;@05361
	jmp	@@19	;@05363
@@1:	mov	byte ptr ds:LOADER_FLAGS, 1	;@05366
@@2:	mov	word ptr ds:EXT_MEM_START, 0	;@0536B
	mov	word ptr ds:EXT_MEM_START+2, 10h	;@05371
	mov	word ptr ds:EXT_MEM_END, 0	;@05377
	mov	word ptr ds:EXT_MEM_END+2, 10h	;@0537D
	push	sp	;@05383
	pop	ax	;@05384
	cmp	ax, sp	;@05385
	jne	@@3	;@05387
	mov	ah, 30h	;@05389
	int	21h	;@0538B
	cmp	al, 0Ah	;@0538D
	jb	@@4	;@0538F
@@3:	jmp	@@20	;@05391
@@4:	xchg	al, ah	;@05394
	mov	word ptr [bp+DOS_VERSION], ax	;@05396
	mov	ax, 0F000h	;@05399
	mov	es, ax	;@0539C
	mov	al, byte ptr es:[BIOS_MODEL]	;@0539E
	cmp	al, 0FCh	;@053A2
	ja	@@3	;@053A4
	cmp	al, 0FBh	;@053A6
	je	@@3	;@053A8
	cmp	al, 0F9h	;@053AA
	je	@@3	;@053AC
	cmp	word ptr [bp+DOS_VERSION], 31h	;@053AE
	jae	@@6	;@053B2
@@5:	jmp	@@9	;@053B4
@@6:	mov	ax, 4300h	;@053B7
	int	2Fh	;@053BA
	cmp	al, 80h	;@053BC
	jne	@@5	;@053BE
	mov	ax, 4310h	;@053C0
	int	2Fh	;@053C3
	mov	word ptr ds:XMS_ENTRY, bx	;@053C5
	mov	word ptr ds:XMS_ENTRY+2, es	;@053C9
	xor	ax, ax	;@053CD
	call	dword ptr ds:XMS_ENTRY	;@053CF
	cmp	ah, 2	;@053D3
	jb	@@9	;@053D6
	mov	ah, 8	;@053D8
	call	dword ptr ds:XMS_ENTRY	;@053DA
	or	ax, ax	;@053DE
	je	@@8	;@053E0
	mov	si, ax	;@053E2
	xchg	ax, dx	;@053E4
	mov	ah, 9	;@053E5
	call	dword ptr ds:XMS_ENTRY	;@053E7
	or	ax, ax	;@053EB
	je	@@8	;@053ED
	mov	word ptr ds:XMS_HANDLE, dx	;@053EF
	mov	ah, 0Ch	;@053F3
	call	dword ptr ds:XMS_ENTRY	;@053F5
	or	ax, ax	;@053F9
	je	@@7	;@053FB
	mov	word ptr ds:EXT_MEM_START, bx	;@053FD
	mov	word ptr ds:EXT_MEM_START+2, dx	;@05401
	mov	ax, 400h	;@05405
	mul	si	;@05408
	add	ax, word ptr ds:EXT_MEM_START	;@0540A
	adc	dx, word ptr ds:EXT_MEM_START+2	;@0540E
	mov	word ptr ds:EXT_MEM_END, ax	;@05412
	mov	word ptr ds:EXT_MEM_END+2, dx	;@05415
@@7:	mov	ah, 0Dh	;@05419
	mov	dx, word ptr ds:XMS_HANDLE	;@0541B
	call	dword ptr ds:XMS_ENTRY	;@0541F
	mov	ah, 0Ah	;@05423
	mov	dx, word ptr ds:XMS_HANDLE	;@05425
	call	dword ptr ds:XMS_ENTRY	;@05429
	mov	word ptr ds:XMS_HANDLE, 0	;@0542D
@@8:	jmp	@@19	;@05433
@@9:	push	ds	;@05436
	push	cs	;@05437
	pop	ds	;@05438
	mov	dx, offset EMS_DEVICE_NAME	;@05439
	mov	ax, 3D00h	;@0543C
	int	21h	;@0543F
	pop	ds	;@05441
	mov	bx, ax	;@05442
	jb	@@11	;@05444
	mov	ax, 4400h	;@05446
	int	21h	;@05449
	jb	@@10	;@0544B
	test	dx, 80h	;@0544D
	je	@@10	;@05451
	mov	ax, 4407h	;@05453
	int	21h	;@05456
	jb	@@10	;@05458
	push	ax	;@0545A
	mov	ah, 3Eh	;@0545B
	int	21h	;@0545D
	pop	ax	;@0545F
	cmp	al, 0FFh	;@05460
	je	@@12	;@05462
@@10:	mov	ah, 3Eh	;@05464
	int	21h	;@05466
@@11:	jmp	@@13	;@05468
@@12:	mov	ax, 3567h	;@0546B
	int	21h	;@0546E
	mov	ax, es	;@05470
	or	ax, bx	;@05472
	je	@@13	;@05474
	mov	ax, 0DE00h	;@05476
	int	67h	;@05479
	shl	ax, 1	;@0547B
	jb	@@13	;@0547D
	mov	bx, 1	;@0547F
	mov	ah, 43h	;@05482
	int	67h	;@05484
	shl	ax, 1	;@05486
	jb	@@13	;@05488
	push	dx	;@0548A
	mov	ah, 42h	;@0548B
	int	67h	;@0548D
	pop	dx	;@0548F
	push	bx	;@05490
	mov	ah, 45h	;@05491
	int	67h	;@05493
	pop	bx	;@05495
	inc	bx	;@05496
	mov	ax, 4000h	;@05497
	mul	bx	;@0549A
	mov	bx, 0	;@0549C
	mov	cx, 100h	;@0549F
	mov	word ptr ds:EXT_MEM_END+2, cx	;@054A2
	sub	bx, ax	;@054A6
	sbb	cx, dx	;@054A8
	mov	word ptr ds:EXT_MEM_START, bx	;@054AA
	mov	word ptr ds:EXT_MEM_START+2, cx	;@054AE
	jmp	@@21	;@054B2
@@13:	mov	ah, 88h	;@054B5
	int	15h	;@054B7
	or	ax, ax	;@054B9
	jne	@@15	;@054BB
@@14:	jmp	@@20	;@054BD
@@15:	mov	dx, 400h	;@054C0
	mul	dx	;@054C3
	add	dl, 10h	;@054C5
	mov	word ptr ds:EXT_MEM_END, ax	;@054C8
	mov	word ptr ds:EXT_MEM_END+2, dx	;@054CB
	mov	cx, word ptr ds:XMS_ENTRY	;@054CF
	or	cx, word ptr ds:XMS_ENTRY+2	;@054D3
	jcxz	@@16	;@054D7
	mov	byte ptr ds:EXT_MEM_START+2, 11h	;@054D9
	mov	word ptr ds:EXT_MEM_START, 0	;@054DE
@@16:	mov	ax, ss	;@054E4
	mov	dx, 10h	;@054E6
	mul	dx	;@054E9
	lea	bx, [bp+BOOT_SECTOR]	;@054EB
	xor	cx, cx	;@054EE
	add	bx, ax	;@054F0
	adc	cx, dx	;@054F2
	mov	ax, 0	;@054F4
	mov	dx, 10h	;@054F7
	mov	si, 20h	;@054FA
	xor	di, di	;@054FD
	call	@@22	;@054FF
	jb	@@14	;@05502
	lea	di, [bp+BOOT_SECTOR+BS_OEM_NAME]	;@05504
	push	ss	;@05507
	pop	es	;@05508
	nosmart
	lea	si, ds:VDISK_SIGNATURE	;@05509
	smart
	mov	cx, 5	;@0550D
	cld	;@05510
	repe cmpsb	;@05511
	jne	@@17	;@05513
	mov	ax, word ptr [bp+BOOT_SECTOR+BS_SECTOR_SIZE]	;@05515
	mul	word ptr [bp+BOOT_SECTOR+BS_SECTORS]	;@05518
	add	dl, 10h	;@0551B
	mov	word ptr ds:EXT_MEM_START, ax	;@0551E
	mov	byte ptr ds:EXT_MEM_START+2, dl	;@05521
@@17:	xor	ax, ax	;@05525
	mov	es, ax	;@05527
	mov	es, word ptr es:[IVT_INT19_SEG]	;@05529
	mov	di, VDISK_HDR_NAME	;@0552E
	nosmart
	lea	si, ds:VDISK_SIGNATURE	;@05531
	smart
	mov	cx, 5	;@05535
	cld	;@05538
	repe cmpsb	;@05539
	jne	@@19	;@0553B
	mov	ax, word ptr es:[VDISK_HDR_FREE]	;@0553D
	mov	dl, byte ptr es:[VDISK_HDR_FREE+2]	;@05541
	cmp	dl, byte ptr ds:EXT_MEM_START+2	;@05546
	jb	@@19	;@0554A
	ja	@@18	;@0554C
	cmp	ax, word ptr ds:EXT_MEM_START	;@0554E
	jbe	@@19	;@05552
@@18:	mov	word ptr ds:EXT_MEM_START, ax	;@05554
	mov	byte ptr ds:EXT_MEM_START+2, dl	;@05557
@@19:	mov	ax, word ptr ds:EXT_MEM_END	;@0555B
	mov	dx, word ptr ds:EXT_MEM_END+2	;@0555E
	sub	ax, word ptr ds:EXT_MEM_START	;@05562
	sbb	dx, word ptr ds:EXT_MEM_START+2	;@05566
	jmp	short @@21	;@0556A
@@20:	xor	ax, ax	;@0556C
	cwd	;@0556E
@@21:	pop	di	;@0556F
	pop	si	;@05570
	pop	ds	;@05571
	mov	sp, bp	;@05572
	pop	bp	;@05574
	retf	;@05575
	db	55h, 8Bh, 0ECh, 1Eh, 2Eh, 8Eh, 1Eh, 9, 0, 56h, 57h, 0F6h, 6, 22h, 0, 1	;@05576
	db	75h, 3, 0E9h, 0B9h, 0, 0F6h, 6, 22h, 0, 2, 74h, 5, 33h, 0C0h, 0E9h, 0B0h
	db	0, 80h, 0Eh, 22h, 0, 2, 8Bh, 46h, 0Ah, 8Bh, 56h, 0Ch, 8Bh, 76h, 6, 8Bh
	db	7Eh, 8, 8Bh, 1Eh, 23h, 0, 0Bh, 1Eh, 25h, 0, 74h, 43h, 8Bh, 0C6h, 8Bh, 0D7h
	db	5, 0FFh, 3, 83h, 0D2h, 0, 0BBh, 0, 4, 0F7h, 0F3h, 92h, 0B4h, 9, 0FFh, 1Eh
	db	23h, 0, 0Bh, 0C0h, 74h, 26h, 89h, 16h, 27h, 0, 0B4h, 0Ch, 0FFh, 1Eh, 23h, 0
	db	0Bh, 0C0h, 74h, 18h, 89h, 1Eh, 1Ah, 0, 89h, 16h, 1Ch, 0, 89h, 1Eh, 29h, 0
	db	89h, 16h, 2Bh, 0, 8Bh, 0C3h, 3, 0C6h, 13h, 0D7h, 0EBh, 47h, 0EBh, 50h, 90h, 0A3h
	db	1Ah, 0, 89h, 16h, 1Ch, 0, 33h, 0DBh, 8Eh, 0C3h, 1Eh, 0BBh
	dw	S707
	db	8Eh, 0DBh, 26h, 8Bh, 1Eh, 64h, 0, 89h, 1Eh, 2Fh, 0, 26h, 8Bh, 1Eh, 66h, 0
	db	89h, 1Eh, 31h, 0, 26h, 0C7h, 6, 64h, 0, 3Fh, 0, 26h, 0C7h, 6, 66h, 0
	dw	S707
	db	0A3h, 3Ah, 0, 88h, 16h, 3Ch, 0, 3, 0C6h, 13h, 0D7h, 0A3h, 2Ch, 0, 88h, 16h
	db	2Eh, 0, 1Fh, 0A3h, 1Eh, 0, 89h, 16h, 20h, 0, 33h, 0C0h, 0EBh, 3, 0B8h, 0FFh
	db	0FFh, 5Fh, 5Eh, 1Fh, 5Dh, 0CAh, 8, 0, 55h, 8Bh, 0ECh, 1Eh, 2Eh, 8Eh, 1Eh, 9
	db	0, 80h, 3Eh, 22h, 0, 0, 74h, 41h, 83h, 3Eh, 27h, 0, 0, 74h, 16h, 0B4h
	db	0Dh, 8Bh, 16h, 27h, 0, 0FFh, 1Eh, 23h, 0, 0B4h, 0Ah, 8Bh, 16h, 27h, 0, 0FFh
	db	1Eh, 23h, 0, 0EBh, 24h, 33h, 0C0h, 8Eh, 0C0h, 26h, 0A1h, 66h, 0, 3Dh
	dw	S707
	db	75h, 17h, 1Eh, 8Eh, 0D8h, 0A1h, 2Fh, 0, 26h, 0A3h, 64h, 0, 0A1h, 31h, 0, 26h
	db	0A3h, 66h, 0, 1Fh, 0C6h, 6, 22h, 0, 0, 1Fh, 5Dh, 0CBh
@@22:	push	ds	;@056A2
	push	es	;@056A3
	add	si, 1	;@056A4
	adc	di, 0	;@056A7
	and	si, -2	;@056AA
	cld	;@056AD
	mov	ds, word ptr cs:LOADER_DATA_SEG	;@056AE
	cmp	word ptr ds:XMS_HANDLE, 0	;@056B3
	je	@@27	;@056B8
	mov	word ptr ds:XMS_MOVE_LENGTH, si	;@056BA
	mov	word ptr ds:XMS_MOVE_LENGTH+2, di	;@056BE
	cmp	dl, 10h	;@056C2
	jb	@@23	;@056C5
	mov	si, word ptr ds:XMS_HANDLE	;@056C7
	mov	word ptr ds:XMS_MOVE_SRC_HANDLE, si	;@056CB
	sub	ax, word ptr ds:XMS_BLOCK_BASE	;@056CF
	sbb	dx, word ptr ds:XMS_BLOCK_BASE+2	;@056D3
	jmp	@@24	;@056D7
@@23:	mov	word ptr ds:XMS_MOVE_SRC_HANDLE, 0	;@056DA
	ror	dx, 4	;@056E0
@@24:	mov	word ptr ds:XMS_MOVE_SRC_OFFSET, ax	;@056E3
	mov	word ptr ds:XMS_MOVE_SRC_OFFSET+2, dx	;@056E6
	cmp	cl, 10h	;@056EA
	jb	@@25	;@056ED
	mov	si, word ptr ds:XMS_HANDLE	;@056EF
	mov	word ptr ds:XMS_MOVE_DST_HANDLE, si	;@056F3
	sub	bx, word ptr ds:XMS_BLOCK_BASE	;@056F7
	sbb	cx, word ptr ds:XMS_BLOCK_BASE+2	;@056FB
	jmp	@@26	;@056FF
@@25:	mov	word ptr ds:XMS_MOVE_DST_HANDLE, 0	;@05702
	ror	cx, 4	;@05708
@@26:	mov	word ptr ds:XMS_MOVE_DST_OFFSET, bx	;@0570B
	mov	word ptr ds:XMS_MOVE_DST_OFFSET+2, cx	;@0570F
	mov	ah, 0Bh	;@05713
	nosmart
	lea	si, ds:MOVE_BLOCK	;@05715
	smart
	call	dword ptr ds:XMS_ENTRY	;@05719
	or	ax, ax	;@0571D
	jne	@@29	;@0571F
	stc	;@05721
	jmp	short @@28	;@05722
@@27:	shr	di, 1	;@05724
	rcr	si, 1	;@05726
	mov	word ptr ds:MOVE_SRC_BASE, ax	;@05728
	mov	byte ptr ds:MOVE_SRC_BASE_HI, dl	;@0572B
	mov	word ptr ds:MOVE_DST_BASE, bx	;@0572F
	mov	byte ptr ds:MOVE_DST_BASE_HI, cl	;@05733
	mov	cx, si	;@05737
	nosmart
	lea	si, ds:MOVE_BLOCK	;@05739
	smart
	push	ds	;@0573D
	pop	es	;@0573E
	mov	ah, 87h	;@0573F
	int	15h	;@05741
	jae	@@29	;@05743
@@28:	sbb	ax, ax	;@05745
	stc	;@05747
	jmp	short @@30	;@05748
@@29:	xor	ax, ax	;@0574A
@@30:	pop	es	;@0574C
	pop	ds	;@0574D
	ret	;@0574E
	db	0	;@0574F
S51F	ends
	end
