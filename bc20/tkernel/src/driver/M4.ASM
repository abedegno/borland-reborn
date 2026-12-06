	.286p
	locals
; The fields this module names by equ, by where they are (the word after the semicolon):
;   COMM_AREA: the communication area shared with the driver (the kernel's selector 28h, the driver's COMM_SEG)
;   LOW_MEMORY: the interrupt vectors and BIOS data in low memory
;   DRIVER_DATA: the driver's data (DRV_DATA)
;   MACHINE_DB: the machine database (MACHINE_DB_SEG)
VCPI_ENTRY_SELECTOR	equ	4Dh	; COMM_AREA: Selector half of the VCPI far entry at 49h, nonzero when the driver runs under VCPI.
IVT_INT67_SEGMENT	equ	19Eh	; LOW_MEMORY: Segment word of the INT 67h vector.
COMM_SEG_SIZE	equ	2F20h	; the communication area's size: COMM_SEG, its descriptor 28h here, and M3's SET_COMM_ADDRESSES

; DESCRIPTOR: an 80286 descriptor (8 bytes), with the two bytes the 80386 gives to the limit's top
; and granularity and to the base's top.
DESCRIPTOR	struc
D_LIMIT	dw	0	; limit, bits 0 to 15
D_BASE_LO	dw	0	; base, bits 0 to 15
D_BASE_MID	db	0	; base, bits 16 to 23
D_ACCESS	db	0	; access byte
D_LIMIT_HI	db	0	; limit bits 16 to 19, 80h the granularity bit
D_BASE_HI	db	0	; base, bits 24 to 31
DESCRIPTOR	ends

; MACHINE_RECORD: a record of MACHINE_DB (the MDB macro below), as M2 names it.
MACHINE_RECORD	struc
MR_A20_ON	db	?
MR_A20_OFF	db	?
MR_BYTE_2	db	?
MR_BYTE_3	db	?
	db	?
MR_FLAGS	dw	?
MR_KEY	dd	?	; the BIOS ROM checksum FIND_MACHINE compares (DX the first word, BX the second)
	db	5 dup (?)
MACHINE_RECORD	ends

; The driver's segments (named from what they hold): DRV_CODE, the device header, the far
; services and the kernel requests; DRV_PM_CODE, the code MACHINE_INIT runs in; DRV_DATA, the
; driver's data and the kernel's parameter block; DRV_STRINGS, messages and the trace file
; handle; DRV_GDT; KSTACK_SEG, the kernel's start-up stack (descriptor 90h); COMM_SEG, the
; communication area; PM_STACK_SEG, the stack of MACHINE_INIT's return path (descriptor 68h);
; TMSG_SEG and TMSG_TEXT_SEG, the trace message table and texts; MACHINE_DB_CODE, FIND_MACHINE;
; DRV_STACK; DRV_BANNER; DRV_START, the start-up code (the program's entry
; and the far entry DRV_START:0); MACHINE_DB_SEG, the machine database; DRV_BSS.
DRV_CODE	segment byte public 'CODE'
DRV_CODE	ends
DRV_PM_CODE	segment para public 'CODE'
DRV_PM_CODE	ends
DRV_DATA	segment para public 'CODE'
DRV_DATA	ends
DRV_STRINGS	segment para public 'CODE'
DRV_STRINGS	ends
DRV_GDT	segment para public 'CODE'
DRV_GDT	ends
KSTACK_SEG	segment para public 'CODE'
KSTACK_SEG	ends
COMM_SEG	segment para public 'CODE'
COMM_SEG	ends
PM_STACK_SEG	segment para public 'CODE'
PM_STACK_SEG	ends
TMSG_SEG	segment para public 'CODE'
TMSG_SEG	ends
TMSG_TEXT_SEG	segment para public 'CODE'
TMSG_TEXT_SEG	ends
MACHINE_DB_CODE	segment para public 'CODE'
MACHINE_DB_CODE	ends
DRV_STACK	segment para stack 'CODE'
DRV_STACK	ends
DRV_BANNER	segment para public 'CODE'
DRV_BANNER	ends
DRV_START	segment byte public 'CODE'
DRV_START	ends
MACHINE_DB_SEG	segment para public 'CODE'
MACHINE_DB_SEG	ends
DRV_BSS	segment para public 'BSS'
DRV_BSS	ends

	public	UNHOOK_INT67
	public	SYNC_FRAME_PAGE_TABLE
	public	DRV_DATA_START
	public	VDISK_TOP, EXT_MEM_BASE, EXT_MEM_SIZE, EXIT_CLEANUP_FLAG, INT15_HOOKED, ACTIVE_PSP
	public	RETRY_COUNTER, TARGET_SET, TRANSFER_TARGET, BASE_LINK_STATE, SVC_RESULT, BASE_REQUEST_CODE
	public	WAIT_MODE, DESQVIEW_PRESENT, RETRY_COUNT, CLIENT_CALLBACK, CLIENT_CALLBACK_ON, COMM_AREA_SEG
	public	VCPI_PT_HANDLE, VCPI_MEM_HANDLE, VCPI_CR3, VCPI_PT_START, VCPI_FRAME_SEG, VCPI_PT_FREE
	public	VCPI_MEM_PAGES, VCPI_MASTER_BASE, VCPI_SLAVE_BASE, MOVE_SRC_DESC, MOVE_DST_DESC, MICROSOFT_NAME
	public	VDISK_NAME
	public	DRV_STRINGS_START
	public	MSG_FMR_NO_HIGH, TRACE_CHAR_BUFFER, TRACE_FILE_HANDLE, MSG_TRACE_OPENING
	public	MSG_TRACE_ALREADY_OPEN, MSG_TRACE_CREATE_ERROR, MSG_TRACE_NEWLINE, MSG_TRACE_OK
	public	MSG_SYSTEM, MSG_A20_ENABLE_UNKNOWN, MSG_A20_DISABLE_UNKNOWN
	public	DRV_GDT_START
	public	KSTACK_SEG_START
	public	COMM_SEG_START, COMM_SEG_SIZE
	public	PM_STACK_SEG_START
	public	TMSG_SEG_START
	public	TMSG_TEXT_SEG_START
	public	FIND_MACHINE
	public	STACK_RETURN
	public	DRV_BANNER_START
	public	PARAM_BLOCK
	public	VERSION_D1, VERSION_D1_HEX, VERSION_DOT_1, VERSION_D2, VERSION_D2_HEX, VERSION_DOT_2
	public	VERSION_D3, VERSION_D3_HEX, VERSION_D4, VERSION_D4_HEX
	public	BANNER_NEWLINE, BANNER_COPYRIGHT, BANNER_TAIL
	extrn	DRIVER_HEADER:byte

DRV_CODE	segment byte public 'CODE'
	assume	cs:DRV_CODE

; PIC_REMAP: both interrupt controllers initialized again with new vector bases, BH for the
; master and BL for the slave (ICW1 11h, ICW3 4 and 2, ICW4 1), interrupts off meanwhile. Nothing
; calls it.
PIC_REMAP:	pushf	;@04F13
	cli	;@04F14
	mov	al, 11h	;@04F15
	out	20h, al	;@04F17
	jmp	short @@1	;@04F19
@@1:	jmp	short @@2	;@04F1B
@@2:	jmp	short @@3	;@04F1D
@@3:	mov	al, bh	;@04F1F
	out	21h, al	;@04F21
	jmp	short @@4	;@04F23
@@4:	jmp	short @@5	;@04F25
@@5:	jmp	short @@6	;@04F27
@@6:	mov	al, 4	;@04F29
	out	21h, al	;@04F2B
	jmp	short @@7	;@04F2D
@@7:	jmp	short @@8	;@04F2F
@@8:	jmp	short @@9	;@04F31
@@9:	mov	al, 1	;@04F33
	out	21h, al	;@04F35
	jmp	short @@10	;@04F37
@@10:	jmp	short @@11	;@04F39
@@11:	jmp	short @@12	;@04F3B
@@12:	mov	al, 11h	;@04F3D
	out	0A0h, al	;@04F3F
	jmp	short @@13	;@04F41
@@13:	jmp	short @@14	;@04F43
@@14:	jmp	short @@15	;@04F45
@@15:	mov	al, bl	;@04F47
	out	0A1h, al	;@04F49
	jmp	short @@16	;@04F4B
@@16:	jmp	short @@17	;@04F4D
@@17:	jmp	short @@18	;@04F4F
@@18:	mov	al, 2	;@04F51
	out	0A1h, al	;@04F53
	jmp	short @@19	;@04F55
@@19:	jmp	short @@20	;@04F57
@@20:	jmp	short @@21	;@04F59
@@21:	mov	al, 1	;@04F5B
	out	0A1h, al	;@04F5D
	jmp	short @@22	;@04F5F
@@22:	jmp	short @@23	;@04F61
@@23:	jmp	short @@24	;@04F63
@@24:	popf	;@04F65
	ret	;@04F66
	db	9 dup (0)	;@04F67

; UNHOOK_INT67: INT 67h given back its saved vector (SAVED_INT67, the dword at DRIVER_HEADER:0)
; when it still points at the driver (else AX 1); then under VCPI the two EMS handles
; (VCPI_PT_HANDLE, VCPI_MEM_HANDLE) freed (INT 67h AH 45h) and AX 0. (It was named HOOK_INT67.)
UNHOOK_INT67:	push	dx	;@04F70
	push	ds	;@04F71
	push	es	;@04F72
	xor	ax, ax	;@04F73
	mov	ds, ax	;@04F75
	cmp	word ptr ds:[IVT_INT67_SEGMENT], seg DRIVER_HEADER	;@04F77
	je	@@1	;@04F7D
	mov	ax, 1	;@04F7F
	jmp	@@2	;@04F82
@@1:	lds	dx, dword ptr cs:DRIVER_HEADER	;@04F85
	mov	ax, 2567h	;@04F8A
	int	21h	;@04F8D
@@2:	mov	ax, COMM_SEG	;@04F8F
	mov	es, ax	;@04F92
	cmp	word ptr es:[VCPI_ENTRY_SELECTOR], 0	;@04F94
	jne	@@3	;@04F9A
	xor	ax, ax	;@04F9C
	jmp	@@4	;@04F9E
@@3:	mov	ax, DRV_DATA	;@04FA1
	mov	ds, ax	;@04FA4
	mov	dx, word ptr ds:[VCPI_PT_HANDLE]	;@04FA6
	mov	ah, 45h	;@04FAA
	int	67h	;@04FAC
	mov	dx, word ptr ds:[VCPI_MEM_HANDLE]	;@04FAE
	mov	ah, 45h	;@04FB2
	int	67h	;@04FB4
	xor	ax, ax	;@04FB6
@@4:	pop	es	;@04FB8
	pop	ds	;@04FB9
	pop	dx	;@04FBA
	ret	;@04FBB

; SYNC_FRAME_PAGE_TABLE: under VCPI, the page table entries for the EMS page frame's 16 pages
; brought up to date after a program changed its EMS mapping (VCPI_REENTER_KERNEL calls it when
; INT67_HOOK's flag at DRIVER_HEADER+4 is set): each page's physical address (VCPI DE06h) made an
; entry (bits 7), then the page tables' EMS page (handle [140h], logical page 0) mapped into the
; frame's first page with the map saved and restored (INT 67h 47h, 44h, 48h), and the entries
; copied into the page table at frame:1000h. The flag is cleared (VCPI_REENTER_KERNEL has already
; cleared it). (It was named SWITCH_STACK.)
SYNC_FRAME_PAGE_TABLE:	push	ax	;@04FBC
	push	bx	;@04FBD
	push	cx	;@04FBE
	push	dx	;@04FBF
	push	es	;@04FC0
	push	ds	;@04FC1
	push	di	;@04FC2
	push	bp	;@04FC3
	sub	sp, 40h	;@04FC4
	mov	bp, sp	;@04FC7
	mov	ax, DRV_DATA	;@04FC9
	mov	ds, ax	;@04FCC
	mov	bx, 10h	;@04FCE
	mov	cx, word ptr ds:[VCPI_FRAME_SEG]	;@04FD1
	shr	cx, 8	;@04FD5
	xor	di, di	;@04FD8
@@1:	mov	ax, 0DE06h	;@04FDA
	int	67h	;@04FDD
	or	dx, 7	;@04FDF
	.386p
	mov	dword ptr [bp+di], edx	;@04FE2
	.286p
	add	di, 4	;@04FE5
	inc	cx	;@04FE8
	dec	bx	;@04FE9
	cmp	bx, 0	;@04FEA
	jne	@@1	;@04FED
	mov	dx, word ptr ds:[VCPI_PT_HANDLE]	;@04FEF
	mov	ah, 47h	;@04FF3
	int	67h	;@04FF5
	mov	di, cx	;@04FF7
	sub	di, 10h	;@04FF9
	shl	di, 2	;@04FFC
	add	di, 1000h	;@04FFF
	mov	es, word ptr ds:[VCPI_FRAME_SEG]	;@05003
	push	cx	;@05007
	push	bx	;@05008
	mov	dx, word ptr ds:[VCPI_PT_HANDLE]	;@05009
	mov	bx, 0	;@0500D
	mov	al, 0	;@05010
	mov	ah, 44h	;@05012
	int	67h	;@05014
	pop	bx	;@05016
	pop	cx	;@05017
	push	ss	;@05018
	pop	ds	;@05019
	mov	si, bp	;@0501A
	cld	;@0501C
	mov	cx, 20h	;@0501D
	rep movsw	;@05020
	mov	ax, DRV_DATA	;@05022
	mov	ds, ax	;@05025
	mov	dx, word ptr ds:[VCPI_PT_HANDLE]	;@05027
	mov	ah, 48h	;@0502B
	int	67h	;@0502D
	mov	byte ptr cs:DRIVER_HEADER+4, 0	;@0502F
	add	sp, 40h	;@05035
	pop	bp	;@05038
	pop	di	;@05039
	pop	ds	;@0503A
	pop	es	;@0503B
	pop	dx	;@0503C
	pop	cx	;@0503D
	pop	bx	;@0503E
	pop	ax	;@0503F
	ret	;@05040
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0	;@05041
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 'VDISK', 0, 0, 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 2Eh, 0FFh, 2Eh, 2Fh, 0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
DRV_CODE	ends

MACHINE_DB_CODE	segment para public 'CODE'
	assume	cs:MACHINE_DB_CODE

; FIND_MACHINE: the MACHINE_DB record whose key is BX:DX copied to ES:DI, with carry; no carry
; when there is none.
FIND_MACHINE:	push	ax	;@09CF0
	push	cx	;@09CF1
	push	ds	;@09CF2
	push	si	;@09CF3
	push	es	;@09CF4
	push	di	;@09CF5
	mov	ax, MACHINE_DB_SEG	;@09CF6
	mov	ds, ax	;@09CF9
	mov	cx, word ptr ds:[MACHINE_DB_COUNT]	;@09CFB
	jcxz	@@3	;@09CFF
	mov	si, offset MACHINE_DB_RECORDS	;@09D01
@@1:	cmp	word ptr [si+MR_KEY], dx	;@09D04
	jne	@@2	;@09D07
	cmp	word ptr [si+MR_KEY+2], bx	;@09D09
	jne	@@2	;@09D0C
	mov	cx, size MACHINE_RECORD	;@09D0E
	cld	;@09D11
	rep movsb	;@09D12
	stc	;@09D14
	jmp	short $+0Bh	; to STACK_RETURN: TASM 2.51 refuses a jump to another segment's label (MACHINE_DB_CODE is 30h bytes and ends where DRV_STACK starts); it breaks if FIND_MACHINE changes size	;@09D15
	db	90h	;@09D17
@@2:	add	si, size MACHINE_RECORD	;@09D18
	loop	@@1	;@09D1B
@@3:	clc	;@09D1D
	jmp	short $+2	; to STACK_RETURN (as above)	;@09D1E
MACHINE_DB_CODE	ends

DRV_DATA	segment para public 'CODE'
	assume	cs:DRV_DATA
; DRV_DATA: the driver's data (DRIVER_DATA). Its fields are labelled here and public; the other
; modules reach them through extrn (their own names for a field are equates to these labels), and
; a field of the parameter block as PARAM_BLOCK plus the field's offset in the kernel's KD_PARAMS
; (that layout is the kernel's interface). It starts with the GDT for INT 15h function 87h block
; moves (six descriptors), and holds the parameter block for the kernel from A1h, after its marker
; '!!PARAM-BLOCK!!'.
DRV_DATA_START	DESCRIPTOR	<>	; 00h	;@05890
	DESCRIPTOR	<>	; 08h
MOVE_SRC_DESC	DESCRIPTOR	<0FFFFh, 0, 10h, 93h, 0, 0>	; 10h: the source (MOVE_SRC_BASE at 12h)
MOVE_DST_DESC	DESCRIPTOR	<0FFFFh, 0, 0, 93h, 0, 0>	; 18h: the destination (MOVE_DST_BASE at 1Ah)
	DESCRIPTOR	<>	; 20h
	DESCRIPTOR	<>	; 28h
MICROSOFT_NAME	db	'MICROSOFT', 0	; 30h: the names DRIVER_INIT looks for in a VDISK's header
VDISK_NAME	db	'VDISK', 0	; 3Ah
VDISK_TOP	dd	0	; 40h: Highest extended memory address claimed by a VDISK, low word.
EXT_MEM_BASE	dd	0	; 44h: Linear start of usable extended memory, low word.
EXT_MEM_SIZE	dd	0	; 48h: Bytes of usable extended memory, low word.
EXIT_CLEANUP_FLAG	db	0	; 4Ch: When set, ending a program also releases the EMS, XMS and INT 15h hooks; cleared at start.
INT15_HOOKED	db	0	; 4Dh: Set to 1 once INT 15h is hooked to hide the kernel's extended memory.
	db	2 dup (0)	; 4Eh
ACTIVE_PSP	dw	0	; 50h: PSP to make current again before waiting on the base, or 0 for none.
RETRY_COUNTER	dw	0	; 52h: Loaded from RETRY_COUNT by SVC_RUN_TASK modes 1 and 5; nothing reads it.
	db	0	; 54h
TARGET_SET	db	0	; 55h: Set when SVC_SET_INT16_HOOK gave a far routine that REQUEST_12 calls instead of INT 16h.
	db	6 dup (0)	; 56h
TRANSFER_TARGET	dd	0	; 5Ch: That far routine (offset, segment), called with the packet's AX pushed, which returns AX.
BASE_LINK_STATE	dw	4	; 60h: 0 while a run request is outstanding (RESUME_TASK only waits again); 2 after the kernel answered (PSP_SYNC): RESUME_TASK sends request 1Ah function 4 first, END_TASK function 9; 4 after END_TASK or a failed SVC_EXEC: END_TASK does nothing.
SVC_RESULT	dw	0	; 62h: Result code of the last driver service call, returned in AX.
BASE_REQUEST_CODE	dw	0	; 64h: Written only by the unreached code at 018F0 (BX halved after a video mode set); nothing reads it.
WAIT_MODE	dw	0	; 66h: Kind of wait passed to WAIT_FOR_KERNEL for the current request (0, 1 or 2).
	db	8 dup (0)	; 68h
DESQVIEW_PRESENT	db	0	; 70h: Set to 1 when DESQview was found while starting a program.
RETRY_COUNT	dw	100h	; 71h: Retry count set by SVC_SET_RETRIES, at least 1.
	db	0Dh dup (0)	; 73h
CLIENT_CALLBACK	dd	0	; 80h: Far pointer to the client callback called for each packet.
CLIENT_CALLBACK_ON	db	0	; 84h: Byte set when a client callback is installed.
	db	0Bh dup (0)	; 85h
COMM_AREA_SEG	dw	0	; 90h: Segment of the communication area shared with the base.
	db	'!!PARAM-BLOCK!!'	; 92h
PARAM_BLOCK	db	4, 2, 2, 2, 2, 0, 0, 2, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0	; A1h: copied to the communication area's 58h (COMM_KERNEL_PARAMS), the kernel's KD_PARAMS
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 1, 0, 10h, 0, 0, 1, 0, 0, 0, 1, 0
	db	1, 0, 4, 0, 0, 0, 40h, 0, 0, 50h, 0, 0, 60h, 0, 0, 70h, 0, 0, 0, 0, 0, 0D0h, 0, 0
	db	0, 0, 0, 0, 2, 0, 0, 40h, 0, 1, 0, 0, 1, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 40h
	db	0, 0, 0, 0, 3Ch, 0, 0, 0, 0, 0, 0, 10h, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0
; After the parameter block: the VCPI state (VCPI_INIT, VCPI_COPY_KERNEL in M3; UNHOOK_INT67 here).
	db	0Dh dup (0)	; 133h
VCPI_PT_HANDLE	dw	0	; 140h: EMS handle of the pages holding the page directory and tables.
VCPI_MEM_HANDLE	dw	0	; 142h: EMS handle of the pages taken as the kernel's memory under VCPI.
VCPI_CR3	dd	0	; 144h: Physical address of the page directory, the CR3 value for VCPI.
VCPI_PT_START	dw	0	; 148h: Offset in the page frame of the first page table (1000h), which maps linear 0; the kernel's memory starts at VCPI_PT_FREE.
VCPI_FRAME_SEG	dw	0	; 14Ah: EMS page frame segment where the page tables are mapped.
VCPI_PT_FREE	dw	0	; 14Ch: First page table entry left free by the VCPI server (DE01h).
	db	4 dup (0)	; 14Eh
VCPI_MEM_PAGES	dw	0	; 152h: Number of 16K EMS pages taken for kernel memory.
VCPI_MASTER_BASE	dw	8	; 154h: Master PIC vector base reported by VCPI DE0Ah.
VCPI_SLAVE_BASE	dw	70h	; 156h: Slave PIC vector base reported by VCPI DE0Ah.
	db	8 dup (0)	; 158h
DRV_DATA	ends

DRV_STRINGS	segment para public 'CODE'
	assume	cs:DRV_STRINGS
DRV_STRINGS_START	label	byte	; PRINT_STRING (M2) prints from this segment
MSG_FMR_NO_HIGH	db	'Sorry, cannot move kernel high on FMR system', 0Dh, 0Ah, 24h	;@059F0
	db	0
TRACE_CHAR_BUFFER	db	0	; 30h: the byte TRACE_FILE_CHAR writes from
TRACE_FILE_HANDLE	dw	0FFFFh	; 31h: DOS handle of the trace file, FFFFh while not open
MSG_TRACE_OPENING	db	'Opening trace file..$'
MSG_TRACE_ALREADY_OPEN	db	'. file already open', 0Dh, 0Ah, '$'
MSG_TRACE_CREATE_ERROR	db	'CREATE error $'
MSG_TRACE_NEWLINE	db	' ', 0Dh, 0Ah, '$'
MSG_TRACE_OK	db	'. [ok]', 0Dh, 0Ah, 24h
	db	0, 0, 0, 0, 0, 0, 0
MSG_SYSTEM	db	'System: $'
	db	0, 0, 0, 0, 0, 0, 0
MSG_A20_ENABLE_UNKNOWN	db	'Unknown A20 Enable method requested', 0Dh, 0Ah, '$'
MSG_A20_DISABLE_UNKNOWN	db	'Unknown A20 Disable method requested', 0Dh, 0Ah, 24h
	db	0, 0, 0
DRV_STRINGS	ends

DRV_GDT	segment para public 'CODE'
	assume	cs:DRV_GDT
; DRV_GDT: the GDT (selector 8 is its alias), 80h descriptors; DESCRIPTORS_INIT and the kernel fill in
; the bases and limits.
DRV_GDT_START	DESCRIPTOR	<>	; 00h	;@05AD0
	DESCRIPTOR	<3FFh, 0, 0, 92h, 0, 0>	; 08h: the GDT alias
	DESCRIPTOR	<0FFFFh, 0, 0, 92h, 0, 0>	; 10h: the communication area (64K)
	DESCRIPTOR	<0, 0, 0, 90h, 0, 0>	; 18h
	DESCRIPTOR	<0FFFFh, 0, 0, 9Ah, 0, 0>	; 20h: the kernel's code
	DESCRIPTOR	<COMM_SEG_SIZE-1, 0, 0, 92h, 0, 0>	; 28h: the communication area
	DESCRIPTOR	<0FFFFh, 0, 0, 92h, 0, 0>	; 30h: the movable window
	DESCRIPTOR	<0, 0, 0, 92h, 0, 0>	; 38h: the kernel's data
	DESCRIPTOR	<0FFFEh, 400h, 0, 0F2h, 0, 0>	; 40h
	DESCRIPTOR	<0FFFFh, 0, 0, 92h, 0, 0>	; 48h: the kernel's code, writable
	DESCRIPTOR	<0, 0, 0, 0F2h, 0, 0>	; 50h
	DESCRIPTOR	<0FFFFh, 0, 0, 0FAh, 0, 0>	; 58h: K226
	DESCRIPTOR	<7FFh, 0, 0, 92h, 0, 0>	; 60h: the IDT alias
	DESCRIPTOR	<0FFFFh, 0, 0, 92h, 0, 0>	; 68h: the driver's protected-mode stack (PM_STACK_SEG)
	DESCRIPTOR	<4000h, 8000h, 0Bh, 0F2h, 0, 0>	; 70h
	DESCRIPTOR	<4000h, 0, 0Bh, 0F2h, 0, 0>	; 78h
	DESCRIPTOR	<>	; 80h
	DESCRIPTOR	<0FFFFh, 0, 0, 9Ah, 0, 0>	; 88h
	DESCRIPTOR	<0, 0, 0, 92h, 0, 0>	; 90h: the kernel's start-up stack
	DESCRIPTOR	<0FFFFh, 0, 0, 92h, 0, 0>	; 98h
	DESCRIPTOR	<0FFFFh, 0, 0, 0FAh, 0, 0>	; A0h
	DESCRIPTOR	<0, 20h, 0, 0E4h, 0, 0>	; A8h: a call gate (made at start)
	DESCRIPTOR	<4000h, 0, 0Bh, 0F2h, 0, 0>	; B0h
	DESCRIPTOR	<4000h, 8000h, 0Bh, 0F2h, 0, 0>	; B8h
	DESCRIPTOR	<0FFFFh, 0, 0Fh, 0F2h, 0, 0>	; C0h
	DESCRIPTOR	<0FFFFh, 0, 7, 0F2h, 0, 0>	; C8h
	DESCRIPTOR	<3FFh, 0, 0, 92h, 0, 0>	; D0h: the GDT
	DESCRIPTOR	<7FFh, 0, 0, 92h, 0, 0>	; D8h: the IDT
	DESCRIPTOR	<0FFFFh, 0, 0, 92h, 0, 0>	; E0h
	DESCRIPTOR	<0FFFFh, 0, 0, 92h, 0, 0>	; E8h
	DESCRIPTOR	<0, 0, 0, 92h, 0, 0>	; F0h
	DESCRIPTOR	<>	; F8h
	DESCRIPTOR	<0FFFFh, 0, 0, 9Ah, 0, 0>	; 100h: K226 as code (INT_STUBS)
	DESCRIPTOR	<0FFFFh, 0, 0, 9Ah, 0, 0>	; 108h
	DESCRIPTOR	<0FFFFh, 0, 0, 92h, 0, 0>	; 110h
	DESCRIPTOR	<0FFFFh, 0, 0, 9Ah, 0, 0>	; 118h: the driver's code
	DESCRIPTOR	<0FFFFh, 0, 0, 92h, 0, 0>	; 120h: the driver's code
	DESCRIPTOR	<0FFFFh, 0, 0, 9Ah, 0, 0>	; 128h
	DESCRIPTOR	<0FFFFh, 0, 0, 92h, 0, 0>	; 130h
	DESCRIPTOR	<0FFFFh, 0, 0, 92h, 0, 0>	; 138h
	DESCRIPTOR	<0FFFFh, 0, 0, 89h, 0, 0>	; 140h
	DESCRIPTOR	57h dup (<>)	; 148h to 3F8h
DRV_GDT	ends

KSTACK_SEG	segment para public 'CODE'
	assume	cs:KSTACK_SEG
KSTACK_SEG_START	db	100h dup (0)	;@05ED0
KSTACK_SEG	ends

COMM_SEG	segment para public 'CODE'
	assume	cs:COMM_SEG
COMM_SEG_START	db	COMM_SEG_SIZE dup (0)	;@05FD0
COMM_SEG	ends

PM_STACK_SEG	segment para public 'CODE'
	assume	cs:PM_STACK_SEG
PM_STACK_SEG_START	db	70h dup (0)	;@08EF0
PM_STACK_SEG	ends

TMSG_SEG	segment para public 'CODE'
	assume	cs:TMSG_SEG
; TMSG_SEG: TRACE_MESSAGE's table: for message n (from 1) at (n-1)*3, a byte TRACE_MESSAGE does not
; read (0, 1 or 2), and the offset of its text in TMSG_TEXT_SEG.
TMSG	macro	kind, text
	db	kind
	dw	offset text
	endm
TMSG_SEG_START	label	byte
	TMSG	2, TM_PAGING_MUST_BE_ENABLED	; 01h: Paging must be enabled	;@08F60
	TMSG	0, TM_CANNOT_ENABLE_A20	; 02h: Cannot enable A20
	TMSG	0, TM_S_PARAMETER_OBSOLETE_IGNO	; 03h: %s parameter obsolete, ignored
	TMSG	1, TM_UNRECOGNIZED_MONITOR_TYPE	; 04h: Unrecognized monitor type
	TMSG	2, TM_NEED_VALUE_FOR_S	; 05h: Need value for %s parameter
	TMSG	2, TM_HEX_VALUE_TOO_BIG	; 06h: Hex value too big for %s parameter
	TMSG	2, TM_DECIMAL_VALUE_TOO_BIG	; 07h: Decimal value too big for %s parameter
	TMSG	1, TM_UNABLE_TO_OPEN_FILE	; 08h: Unable to open file %s
	TMSG	2, TM_INVALID_VALUE_FOR_S	; 09h: Invalid value for %s parameter
	TMSG	2, TM_BAD_PARAMETER_S	; 0Ah: Bad parameter: %s
	TMSG	2, TM_INVALID_CHARACTER_IN_VALU	; 0Bh: Invalid character in value for %s parameter
	TMSG	2, TM_NO_GDT_SELECTORS_AVAILABL	; 0Ch: No GDT selectors available
	TMSG	2, TM_AMBIGUOUS_ABBREVIATION_CH	; 0Dh: Ambiguous abbreviation -- choices are:
	TMSG	0, TM_KERNEL_NOT_INSTALLED	; 0Eh: Kernel not installed
	TMSG	0, TM_FAILED_TO_INITIALIZE_KERN	; 0Fh: Failed to initialize kernel
	TMSG	0, TM_ERROR_PROCESSING_PARAMETE	; 10h: Error processing parameters, no action taken
	TMSG	0, TM_KERNEL_INSTALLED	; 11h: Kernel installed
	TMSG	0, TM_KERNEL_REMOVED	; 12h: Kernel removed
	TMSG	0, TM_KERNEL_ALREADY_INSTALLED_	; 13h: Kernel already installed -- please remove and reinstall
	TMSG	0, TM_TRACE_BUFFER_ALREADY_ALLO	; 14h: Trace buffer already allocated
	TMSG	0, TM_APPLICATION_ACCESSES_VECT	; 15h: Application accesses vector %x
	TMSG	1, TM_ENVIRONMENT_TOO_LARGE_TO	; 16h: Environment too large to copy; truncated
	TMSG	2, TM_FAILED_TO_GET_BASE	; 17h: Failed to get base packet
	TMSG	2, TM_PACKET_CONTAINS_BAD_DATA	; 18h: Packet contains bad data: %x
	TMSG	2, TM_PACKET_IS_INVALID_X	; 19h: Packet is invalid: %x
	TMSG	0, TM_RECEIVED_TEST_PACKET	; 1Ah: Received test packet
	TMSG	2, TM_BASE_RECEIVED_BAD_DOS	; 1Bh: Base received bad DOS packet
	TMSG	2, TM_ERROR_IN_COPY_BASE	; 1Ch: Error in copy (base to packet)
	TMSG	2, TM_ERROR_IN_COPY_BASE_2	; 1Dh: Error in copy (base to base)
	TMSG	2, TM_HUMMINGBOARD_QUEUE_NOT_EM	; 1Eh: Hummingboard queue not empty
	TMSG	2, TM_BASE_QUEUE_NOT_EMPTY	; 1Fh: Base queue not empty
	TMSG	2, TM_ERROR_WHILE_UNLOCKING_COM	; 20h: Error while unlocking communication area
	TMSG	2, TM_COMMUNICATION_RESOURCES_E	; 21h: Communication resources exhausted
	TMSG	2, TM_COMM_DATA_BUFFER_IS	; 22h: Comm data buffer is too large: %x
	TMSG	2, TM_PACKET_NOT_EXPECTED	; 23h: Packet not expected
	TMSG	2, TM_NESTED_INTERRUPT_FAILURE	; 24h: Nested interrupt failure
	TMSG	2, TM_DETECTED_SPURIOUS_DEBUG_E	; 25h: Detected spurious debug exception at %x%x
	TMSG	2, TM_IRET_NOT_INSIDE_INTERRUPT	; 26h: IRET not inside interrupt
	TMSG	2, TM_APPLICATION_REQUESTED_AN_	; 27h: Application requested an unsupported service
	TMSG	2, TM_UNSUPPORTED_DOS_FUNCTION_	; 28h: Unsupported DOS function requested: %x
	TMSG	2, TM_UNSUPPORTED_SERVICE_REQUE	; 29h: Unsupported service requested: %x%xat %x%x
	TMSG	2, TM_FCB_I_O_FUNCTION	; 2Ah: FCB I/O function has record size above 4kb
	TMSG	2, TM_PROTECTED_MODE_SETVEC_NOT	; 2Bh: Protected mode SETVEC not supported
	TMSG	2, TM_CANNOT_ACCESS_VECTOR	; 2Ch: Cannot access vector
	TMSG	2, TM_UNSUPPORTED_DISKETTE_CALL	; 2Dh: Unsupported diskette call: %x
	TMSG	2, TM_FUNCTION_IS_ONLY_SUPPORTE	; 2Eh: Function is only supported for V86 tasks
	TMSG	2, TM_ATTEMPTED_DISKETTE_I_O	; 2Fh: Attempted diskette I/O of more than 8 sectors
	TMSG	2, TM_ERROR_READING_PROGRAM_FIL	; 30h: Error reading program file
	TMSG	2, TM_DATA_LENGTH_ERROR_READING	; 31h: Data length error reading program file
	TMSG	2, TM_NO_LOCAL_DESCRIPTORS_AVAI	; 32h: No local descriptors available
	TMSG	2, TM_NO_MEMORY_AVAILABLE_FOR	; 33h: No memory available for environment block
	TMSG	2, TM_BASE_OF_1ST_SEGMENT	; 34h: Base of 1st segment must be at least 100h
	TMSG	2, TM_INSUFFICIENT_MEMORY_TO_LO	; 35h: Insufficient memory to load program
	TMSG	2, TM_TRUE_SEGMENT_REQUIRED_BEF	; 36h: True segment required before alias
	TMSG	2, TM_ERROR_READING_SEGMENT_TAB	; 37h: Error reading segment table of program
	TMSG	2, TM_PROGRAM_CONTAINS_USE32_SE	; 38h: program contains USE32 segment
	TMSG	2, TM_PROTECTION_VIOLATION_X_X	; 39h: Protection violation: %x%x%x
	TMSG	2, TM_THIS_RELEASE_DOES_NOT	; 3Ah: This release does not support protected mode
	TMSG	2, TM_IOCTL_CALL_WITH_DATA	; 3Bh: IOCTL call with data size above 4kb
	TMSG	2, TM_BAD_FILE_FORMAT	; 3Ch: Bad file format
	TMSG	2, TM_CONTROL_TASK_INITIALIZATI	; 3Dh: Control task initialization failure
	TMSG	2, TM_SIGNAL_TASK_INITIALIZATIO	; 3Eh: Signal task initialization failure
	TMSG	2, TM_V86_MEMORY_BLOCKS_HAVE	; 3Fh: V86 memory blocks have been corrupted
	TMSG	2, TM_UNABLE_TO_CREATE_SYSTEM	; 40h: Unable to create system heap
	TMSG	2, TM_SYSTEM_LINEAR_ADDRESS_SPA	; 41h: System linear address space exhausted
	TMSG	2, TM_BAD_BASE_CALL	; 42h: Bad base call
	TMSG	2, TM_RAN_OUT_OF_MEMORY	; 43h: Ran out of memory
	TMSG	2, TM_UNABLE_TO_RELEASE_MEMORY	; 44h: Unable to release memory blocks
	TMSG	2, TM_LOCAL_DESCRIPTOR_TABLE_TO	; 45h: Local descriptor table too large
	TMSG	2, TM_MAXIMUM_NUMBER_OF_TASKS	; 46h: Maximum number of tasks exceeded
	TMSG	2, TM_CANNOT_ACCESS_BIOS_TABLE	; 47h: Cannot access BIOS table: %x
	TMSG	2, TM_CANNOT_READ_VECTOR_X	; 48h: Cannot read vector %x (from address %x%x)
	TMSG	2, TM_UNABLE_TO_FIND_ALIAS	; 49h: Unable to find alias for selector %x
	TMSG	2, TM_BAD_SEGMENT_IN_RELOCATION	; 4Ah: Bad segment in relocation entry: %x
	TMSG	2, TM_RELOC_ENTRY_X_X	; 4Bh: Reloc entry %x %x points to bad key: %x
	TMSG	2, TM_INVALID_EXTENDED_MEMORY_R	; 4Ch: Invalid extended memory request
	TMSG	2, TM_UNABLE_TO_ALLOCATE_SELECT	; 4Dh: Unable to allocate selector
	TMSG	2, TM_FAILED_TO_START_TASK	; 4Eh: Failed to start task
	TMSG	2, TM_ATTEMPTED_BASE_BASE_COMPA	; 4Fh: Attempted base/base compare
	TMSG	2, TM_BAD_SELECTOR_X	; 50h: Bad selector: %x
	TMSG	2, TM_MOVE_OUT_OF_RANGE	; 51h: Move out of range
	TMSG	2, TM_ERROR_IN_REMOTE_CALL	; 52h: Error in remote call
	TMSG	2, TM_KERNEL_CANNOT_CONTINUE	; 53h: Kernel cannot continue
	TMSG	2, TM_NO_PACKET_WAS_SENT	; 54h: No packet was sent
	TMSG	2, TM_SYSTEM_HEAP_BLOCKS_HAVE	; 55h: System heap blocks have been corrupted
	TMSG	2, TM_FREEING_AN_ALREADY_FREED	; 56h: Freeing an already freed system heap block
	TMSG	2, TM_CANNOT_REMOVE_KERNEL_ANOT	; 57h: Cannot remove kernel. Another program has been installed on 
	TMSG	2, TM_TABLE_IS_NOT_MAPPED	; 58h: Table is not mapped to the base processor
	TMSG	2, TM_NO_MEMORY_AVAILABLE_FROM	; 59h: No memory available from VCPI (QEMM/386max)
	TMSG	2, TM_UNKNOWN_MACHINE_PLEASE_RU	; 5Ah: Unknown machine - Please run TKINST to customize TKERNEL for
	TMSG	0, TM_NO_EXTENDED_MEMORY_AVAILA	; 5Bh: No extended memory available, using real memory
	TMSG	1, TM_NUMERIC_CO_PROCESSOR_UNRE	; 5Ch: Numeric co-processor unreliable because it is reset during r
	TMSG	2, TM_MACHINE_IS_RUNNING_INCOMP	; 5Dh: Machine is running incompatible expanded memory manager
	TMSG	1, TM_CANNOT_DETERMINE_MEMORY_S	; 5Eh: Cannot determine memory size
	TMSG	2, TM_CANNOT_RECOVER_FROM_EXCEP	; 5Fh: Cannot recover from exception
	db	0, 0, 0
TMSG_SEG	ends

TMSG_TEXT_SEG	segment para public 'CODE'
	assume	cs:TMSG_TEXT_SEG
; TMSG_TEXT_SEG: the texts of TRACE_MESSAGE's messages (%x a hex word, %d a decimal one, %s a string).
TMSG_TEXT_SEG_START	label	byte
TM_PAGING_MUST_BE_ENABLED	db	'Paging must be enabled', 0	;@09080
TM_CANNOT_ENABLE_A20	db	'Cannot enable A20', 0
TM_S_PARAMETER_OBSOLETE_IGNO	db	'%s parameter obsolete, ignored', 0
TM_UNRECOGNIZED_MONITOR_TYPE	db	'Unrecognized monitor type', 0
TM_NEED_VALUE_FOR_S	db	'Need value for %s parameter', 0
TM_HEX_VALUE_TOO_BIG	db	'Hex value too big for %s parameter', 0
TM_DECIMAL_VALUE_TOO_BIG	db	'Decimal value too big for %s parameter', 0
TM_UNABLE_TO_OPEN_FILE	db	'Unable to open file %s', 0
TM_INVALID_VALUE_FOR_S	db	'Invalid value for %s parameter', 0
TM_BAD_PARAMETER_S	db	'Bad parameter: %s', 0
TM_INVALID_CHARACTER_IN_VALU	db	'Invalid character in value for %s parameter', 0
TM_NO_GDT_SELECTORS_AVAILABL	db	'No GDT selectors available', 0
TM_AMBIGUOUS_ABBREVIATION_CH	db	'Ambiguous abbreviation -- choices are:', 0
TM_KERNEL_NOT_INSTALLED	db	'Kernel not installed', 0
TM_FAILED_TO_INITIALIZE_KERN	db	'Failed to initialize kernel', 0
TM_ERROR_PROCESSING_PARAMETE	db	'Error processing parameters, no action taken', 0
TM_KERNEL_INSTALLED	db	'Kernel installed', 0
TM_KERNEL_REMOVED	db	'Kernel removed', 0
TM_KERNEL_ALREADY_INSTALLED_	db	'Kernel already installed -- please remove and reinstall', 0
TM_TRACE_BUFFER_ALREADY_ALLO	db	'Trace buffer already allocated', 0
TM_APPLICATION_ACCESSES_VECT	db	'Application accesses vector %x', 0
TM_ENVIRONMENT_TOO_LARGE_TO	db	'Environment too large to copy; truncated', 0
TM_FAILED_TO_GET_BASE	db	'Failed to get base packet', 0
TM_PACKET_CONTAINS_BAD_DATA	db	'Packet contains bad data: %x', 0
TM_PACKET_IS_INVALID_X	db	'Packet is invalid: %x', 0
TM_RECEIVED_TEST_PACKET	db	'Received test packet', 0
TM_BASE_RECEIVED_BAD_DOS	db	'Base received bad DOS packet', 0
TM_ERROR_IN_COPY_BASE	db	'Error in copy (base to packet)', 0
TM_ERROR_IN_COPY_BASE_2	db	'Error in copy (base to base)', 0
TM_HUMMINGBOARD_QUEUE_NOT_EM	db	'Hummingboard queue not empty', 0
TM_BASE_QUEUE_NOT_EMPTY	db	'Base queue not empty', 0
TM_ERROR_WHILE_UNLOCKING_COM	db	'Error while unlocking communication area', 0
TM_COMMUNICATION_RESOURCES_E	db	'Communication resources exhausted', 0
TM_COMM_DATA_BUFFER_IS	db	'Comm data buffer is too large: %x', 0
TM_PACKET_NOT_EXPECTED	db	'Packet not expected', 0
TM_NESTED_INTERRUPT_FAILURE	db	'Nested interrupt failure', 0
TM_DETECTED_SPURIOUS_DEBUG_E	db	'Detected spurious debug exception at %x%x', 0
TM_IRET_NOT_INSIDE_INTERRUPT	db	'IRET not inside interrupt', 0
TM_APPLICATION_REQUESTED_AN_	db	'Application requested an unsupported service', 0
TM_UNSUPPORTED_DOS_FUNCTION_	db	'Unsupported DOS function requested: %x', 0
TM_UNSUPPORTED_SERVICE_REQUE	db	'Unsupported service requested: %x%xat %x%x', 0
TM_FCB_I_O_FUNCTION	db	'FCB I/O function has record size above 4kb', 0
TM_PROTECTED_MODE_SETVEC_NOT	db	'Protected mode SETVEC not supported', 0
TM_CANNOT_ACCESS_VECTOR	db	'Cannot access vector', 0
TM_UNSUPPORTED_DISKETTE_CALL	db	'Unsupported diskette call: %x', 0
TM_FUNCTION_IS_ONLY_SUPPORTE	db	'Function is only supported for V86 tasks', 0
TM_ATTEMPTED_DISKETTE_I_O	db	'Attempted diskette I/O of more than 8 sectors', 0
TM_ERROR_READING_PROGRAM_FIL	db	'Error reading program file', 0
TM_DATA_LENGTH_ERROR_READING	db	'Data length error reading program file', 0
TM_NO_LOCAL_DESCRIPTORS_AVAI	db	'No local descriptors available', 0
TM_NO_MEMORY_AVAILABLE_FOR	db	'No memory available for environment block', 0
TM_BASE_OF_1ST_SEGMENT	db	'Base of 1st segment must be at least 100h', 0
TM_INSUFFICIENT_MEMORY_TO_LO	db	'Insufficient memory to load program', 0
TM_TRUE_SEGMENT_REQUIRED_BEF	db	'True segment required before alias', 0
TM_ERROR_READING_SEGMENT_TAB	db	'Error reading segment table of program', 0
TM_PROGRAM_CONTAINS_USE32_SE	db	'program contains USE32 segment', 0
TM_PROTECTION_VIOLATION_X_X	db	'Protection violation: %x%x%x', 0
TM_THIS_RELEASE_DOES_NOT	db	'This release does not support protected mode', 0
TM_IOCTL_CALL_WITH_DATA	db	'IOCTL call with data size above 4kb', 0
TM_BAD_FILE_FORMAT	db	'Bad file format', 0
TM_CONTROL_TASK_INITIALIZATI	db	'Control task initialization failure', 0
TM_SIGNAL_TASK_INITIALIZATIO	db	'Signal task initialization failure', 0
TM_V86_MEMORY_BLOCKS_HAVE	db	'V86 memory blocks have been corrupted', 0
TM_UNABLE_TO_CREATE_SYSTEM	db	'Unable to create system heap', 0
TM_SYSTEM_LINEAR_ADDRESS_SPA	db	'System linear address space exhausted', 0
TM_BAD_BASE_CALL	db	'Bad base call', 0
TM_RAN_OUT_OF_MEMORY	db	'Ran out of memory', 0
TM_UNABLE_TO_RELEASE_MEMORY	db	'Unable to release memory blocks', 0
TM_LOCAL_DESCRIPTOR_TABLE_TO	db	'Local descriptor table too large', 0
TM_MAXIMUM_NUMBER_OF_TASKS	db	'Maximum number of tasks exceeded', 0
TM_CANNOT_ACCESS_BIOS_TABLE	db	'Cannot access BIOS table: %x', 0
TM_CANNOT_READ_VECTOR_X	db	'Cannot read vector %x (from address %x%x)', 0
TM_UNABLE_TO_FIND_ALIAS	db	'Unable to find alias for selector %x', 0
TM_BAD_SEGMENT_IN_RELOCATION	db	'Bad segment in relocation entry: %x', 0
TM_RELOC_ENTRY_X_X	db	'Reloc entry %x %x points to bad key: %x', 0
TM_INVALID_EXTENDED_MEMORY_R	db	'Invalid extended memory request', 0
TM_UNABLE_TO_ALLOCATE_SELECT	db	'Unable to allocate selector', 0
TM_FAILED_TO_START_TASK	db	'Failed to start task', 0
TM_ATTEMPTED_BASE_BASE_COMPA	db	'Attempted base/base compare', 0
TM_BAD_SELECTOR_X	db	'Bad selector: %x', 0
TM_MOVE_OUT_OF_RANGE	db	'Move out of range', 0
TM_ERROR_IN_REMOTE_CALL	db	'Error in remote call', 0
TM_KERNEL_CANNOT_CONTINUE	db	'Kernel cannot continue', 0
TM_NO_PACKET_WAS_SENT	db	'No packet was sent', 0
TM_SYSTEM_HEAP_BLOCKS_HAVE	db	'System heap blocks have been corrupted', 0
TM_FREEING_AN_ALREADY_FREED	db	'Freeing an already freed system heap block', 0
TM_CANNOT_REMOVE_KERNEL_ANOT	db	'Cannot remove kernel. Another program has been installed on vector chain.', 0
TM_TABLE_IS_NOT_MAPPED	db	'Table is not mapped to the base processor', 0
TM_NO_MEMORY_AVAILABLE_FROM	db	'No memory available from VCPI (QEMM/386max)', 0
TM_UNKNOWN_MACHINE_PLEASE_RU	db	'Unknown machine - Please run TKINST to customize TKERNEL for your system.', 0
TM_NO_EXTENDED_MEMORY_AVAILA	db	'No extended memory available, using real memory', 0
TM_NUMERIC_CO_PROCESSOR_UNRE	db	'Numeric co-processor unreliable because it is reset during real mode switch', 0
TM_MACHINE_IS_RUNNING_INCOMP	db	'Machine is running incompatible expanded memory manager', 0
TM_CANNOT_DETERMINE_MEMORY_S	db	'Cannot determine memory size', 0
TM_CANNOT_RECOVER_FROM_EXCEP	db	'Cannot recover from exception', 0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
TMSG_TEXT_SEG	ends

DRV_STACK	segment para stack 'CODE'
	assume	cs:DRV_STACK

; STACK_RETURN: FIND_MACHINE's exit (both its ends jump here): what it pushed popped and a far
; return. Then the program's stack (200h bytes; start sets SS to this segment and SP 205h). The
; resident part ends at this segment's first paragraph (start's DOS function 31h).
STACK_RETURN:	pop	di	;@09D20
	pop	es	;@09D21
	pop	si	;@09D22
	pop	ds	;@09D23
	pop	cx	;@09D24
	pop	ax	;@09D25
	retf	;@09D26
	db	200h dup (0)	;@09D27
DRV_STACK	ends

DRV_BANNER	segment para public 'CODE'
	assume	cs:DRV_BANNER
; The start-up banner, printed piece by piece with DOS function 9 by M1's start. The version
; 2.0.34 is printed one digit at a time, each either as a decimal digit (VERSION_Dn) or, were it
; 10 or more, as the letter form ('0'+n+7, VERSION_Dn_HEX), as a macro wrote it.
DRV_BANNER_START	db	'Protected Mode Driver  version $'	;@09F30
VERSION_D1	db	'2$'
VERSION_D1_HEX	db	'9$'
VERSION_DOT_1	db	'.$'
VERSION_D2	db	'0$'
VERSION_D2_HEX	db	'7$'
VERSION_DOT_2	db	'.$'
VERSION_D3	db	'3$'
VERSION_D3_HEX	db	':$'
VERSION_D4	db	'4$'
VERSION_D4_HEX	db	';$'
BANNER_NEWLINE	db	' ', 0Ah, 0Dh, '$'
BANNER_COPYRIGHT	db	'Copyright (c) 1991 Borland International', 0Ah, 0Dh, 24h
BANNER_TAIL	db	20h, 0Ah, 0Dh, 24h, 0, 0, 0, 0, 0, 0, 0, 0, 0
DRV_BANNER	ends

MACHINE_DB_SEG	segment para public 'CODE'
	assume	cs:MACHINE_DB_SEG
; MACHINE_DB: the machines the driver knows, looked up by FIND_MACHINE: after the marker, a count
; and one 16-byte record per machine (MDB), in order of its key: the A20 enable and disable
; methods (the A20_METHODS M3 uses; 5 is set for XMS), a third byte and a fourth (meaning not
; known), three zero bytes, the key, a doubleword the start-up computes from the BIOS ROM (a
; rotate-and-add sum of the words at F000:8000h to FFFFh), and five zero bytes. The record found
; is copied into the parameter block.
MDB	macro	a20_on, a20_off, b2, b3, key
	db	a20_on, a20_off, b2, b3, 0, 0, 0
	dd	key
	db	5 dup (0)
	endm
	db	'!!MACHINE_DB!!'	;@0BB90
MACHINE_DB_COUNT	dw	377	; the number of records
MACHINE_DB_RECORDS	label	byte
	MDB	2, 2, 4, 0, 017DB041h	;@0BBA0
	MDB	2, 2, 4, 0, 01EB02FCh
	MDB	2, 2, 4, 0, 020FA363h
	MDB	2, 2, 2, 0, 03527233h
	MDB	3, 3, 2, 0, 03675618h
	MDB	2, 2, 4, 0, 042AA640h
	MDB	2, 2, 2, 0, 047ED837h
	MDB	2, 2, 2, 6, 06DEB2BAh
	MDB	3, 3, 4, 0, 08A2DDD7h
	MDB	2, 2, 2, 0, 0A3E57C1h
	MDB	2, 2, 4, 0, 0BED97F1h
	MDB	2, 2, 2, 4, 0ECFC4ABh
	MDB	2, 2, 4, 0, 0F7C39E5h
	MDB	2, 2, 1, 4, 101DF059h
	MDB	2, 2, 4, 0, 105A9D14h
	MDB	2, 2, 4, 0, 12B85B26h
	MDB	2, 2, 4, 0, 13584E58h
	MDB	2, 2, 4, 0, 13BEAEB8h
	MDB	2, 2, 2, 0, 13EA9884h
	MDB	2, 2, 1, 6, 169C1D01h
	MDB	2, 2, 2, 0, 1852459Bh
	MDB	2, 2, 2, 0, 18FEC7D4h
	MDB	2, 2, 2, 6, 19FFCEC8h
	MDB	2, 2, 2, 0, 1A1711E2h
	MDB	2, 2, 4, 0, 1B4950A5h
	MDB	3, 3, 4, 0, 1D02679Fh
	MDB	2, 2, 2, 0, 1DA6FB77h
	MDB	2, 2, 2, 6, 1F4BFB4Fh
	MDB	2, 2, 1, 0, 1F5C871Eh
	MDB	2, 2, 2, 0, 1F5DC317h
	MDB	2, 2, 2, 0, 1FB8E74Ch
	MDB	2, 2, 4, 0, 201102CAh
	MDB	2, 2, 4, 0, 20636F2Bh
	MDB	2, 2, 2, 0, 2067052Eh
	MDB	2, 2, 2, 0, 20A16D60h
	MDB	2, 2, 2, 0, 20C6D15Ch
	MDB	2, 2, 4, 0, 20F03519h
	MDB	2, 2, 4, 0, 229069D9h
	MDB	2, 2, 4, 0, 2519021Ah
	MDB	2, 2, 2, 2, 25B33A52h
	MDB	2, 2, 4, 0, 26233251h
	MDB	2, 2, 4, 0, 2669CD07h
	MDB	6, 6, 1, 0, 2794D509h
	MDB	2, 2, 4, 0, 2966B648h
	MDB	2, 2, 2, 0, 2A83DFAAh
	MDB	1, 1, 4, 0, 2B999F29h
	MDB	2, 2, 4, 0, 2CDCEF9Ah
	MDB	2, 2, 2, 0, 2CFA12F9h
	MDB	2, 2, 2, 0, 2D92D60Ch
	MDB	2, 2, 1, 0, 2DA77FB9h
	MDB	2, 2, 2, 6, 2DC92C64h
	MDB	2, 2, 4, 0, 2DD9ECA1h
	MDB	2, 2, 4, 0, 2E2A5354h
	MDB	2, 2, 2, 0, 2F524E45h
	MDB	2, 2, 4, 0, 2F568448h
	MDB	2, 2, 2, 0, 2F94D808h
	MDB	2, 2, 2, 0, 32E65FE4h
	MDB	2, 2, 4, 0, 34D4AA46h
	MDB	2, 2, 4, 0, 34D4B046h
	MDB	2, 2, 4, 0, 37837D44h
	MDB	2, 2, 2, 0, 39AD3712h
	MDB	2, 2, 2, 0, 3A86D31Ch
	MDB	2, 2, 2, 2, 3B210824h
	MDB	2, 2, 4, 0, 3CBC55EDh
	MDB	2, 2, 2, 0, 3CEB8E95h
	MDB	2, 2, 2, 0, 3D43401Bh
	MDB	2, 2, 4, 0, 3F86A430h
	MDB	2, 2, 4, 0, 3FBF106Eh
	MDB	2, 2, 1, 0, 401C4656h
	MDB	2, 2, 1, 6, 403A37C1h
	MDB	2, 2, 1, 6, 4394F4CCh
	MDB	2, 2, 1, 0, 43A3D2D7h
	MDB	2, 2, 4, 0, 43DEF474h
	MDB	2, 2, 2, 0, 440FCB6Eh
	MDB	2, 2, 4, 0, 44DFD627h
	MDB	2, 2, 2, 6, 45665670h
	MDB	2, 2, 2, 0, 45852D33h
	MDB	2, 2, 4, 0, 49BDEA07h
	MDB	2, 2, 2, 6, 4CB40200h
	MDB	2, 2, 4, 0, 4FA42A51h
	MDB	2, 2, 4, 0, 5111DF63h
	MDB	3, 3, 4, 0, 51535309h
	MDB	2, 2, 4, 0, 51946CFAh
	MDB	2, 2, 4, 0, 5387DE25h
	MDB	2, 2, 4, 0, 5508FFB6h
	MDB	2, 2, 4, 0, 55E80EBDh
	MDB	2, 2, 4, 0, 56455540h
	MDB	2, 2, 4, 0, 578636A3h
	MDB	3, 3, 4, 0, 5787663Ch
	MDB	2, 2, 4, 0, 59E3D275h
	MDB	2, 2, 2, 0, 5A0B98A1h
	MDB	2, 2, 2, 0, 5BD38E79h
	MDB	2, 2, 4, 0, 5ED19A8Fh
	MDB	2, 2, 2, 6, 5F381990h
	MDB	2, 2, 1, 0, 5FF23DB2h
	MDB	2, 2, 2, 0, 6059B73Ah
	MDB	2, 2, 4, 0, 60C8B3A7h
	MDB	2, 2, 2, 4, 613812F4h
	MDB	2, 2, 2, 0, 6420D780h
	MDB	2, 2, 4, 0, 669216CCh
	MDB	2, 2, 2, 0, 669FC997h
	MDB	2, 2, 1, 0, 66F8BEB4h
	MDB	2, 2, 2, 0, 6736598Ch
	MDB	2, 2, 4, 0, 68C78074h
	MDB	2, 2, 4, 0, 6A1B770Ah
	MDB	2, 2, 4, 0, 6A394477h
	MDB	2, 2, 4, 0, 6A47D671h
	MDB	2, 2, 4, 0, 6BEA3684h
	MDB	2, 2, 1, 0, 6C32359Ah
	MDB	2, 2, 4, 0, 6FC6FDF6h
	MDB	2, 2, 4, 0, 6FDBE399h
	MDB	2, 2, 4, 0, 6FFD28F8h
	MDB	2, 2, 4, 0, 6FFD2BF8h
	MDB	2, 2, 4, 0, 6FFD2DF8h
	MDB	2, 2, 2, 0, 7010E2F1h
	MDB	2, 2, 2, 6, 704A81FEh
	MDB	1, 1, 4, 0, 72F67EE0h
	MDB	2, 2, 4, 0, 75217E67h
	MDB	2, 2, 1, 0, 75804A74h
	MDB	2, 2, 2, 0, 76E8C0C9h
	MDB	2, 2, 4, 0, 78BFE97Dh
	MDB	2, 2, 2, 0, 7A502506h
	MDB	2, 2, 4, 0, 7A504C49h
	MDB	2, 2, 2, 0, 7A61934Eh
	MDB	3, 3, 2, 0, 7AD2EE98h
	MDB	2, 2, 4, 0, 7B48410Ch
	MDB	2, 2, 4, 0, 7D6A1C1Ch
	MDB	2, 2, 4, 0, 7F02BF40h
	MDB	2, 2, 4, 0, 803D64FBh
	MDB	2, 2, 2, 0, 80C93157h
	MDB	2, 2, 4, 0, 812BF7ADh
	MDB	2, 2, 4, 0, 81609B1Eh
	MDB	2, 2, 4, 0, 82DDAA0Ah
	MDB	2, 2, 4, 0, 82EC0BA8h
	MDB	3, 3, 2, 0, 83722EA1h
	MDB	3, 3, 4, 0, 84227084h
	MDB	1, 1, 4, 0, 84C94C69h
	MDB	2, 2, 4, 0, 84D700C0h
	MDB	2, 2, 2, 0, 8599A75Ah
	MDB	2, 2, 4, 0, 88265A50h
	MDB	2, 2, 2, 0, 88CE38DEh
	MDB	2, 2, 4, 0, 891D355Bh
	MDB	2, 2, 4, 0, 895F711Dh
	MDB	2, 2, 4, 0, 89FE34CEh
	MDB	1, 1, 3, 0, 8B5B7F73h
	MDB	2, 2, 2, 0, 8B5C7F73h
	MDB	2, 2, 4, 0, 8DB16CB0h
	MDB	2, 2, 4, 0, 8E52084Ch
	MDB	2, 2, 4, 0, 8F97325Fh
	MDB	2, 2, 4, 0, 8FE8F686h
	MDB	2, 2, 4, 0, 90C1662Fh
	MDB	2, 2, 4, 0, 92194C61h
	MDB	2, 2, 4, 0, 92FF05F7h
	MDB	2, 2, 2, 6, 936EBB4Ah
	MDB	2, 2, 4, 0, 938DDDC3h
	MDB	2, 2, 2, 0, 94E3A117h
	MDB	2, 2, 2, 0, 95FE1C0Eh
	MDB	2, 2, 4, 0, 972F6E3Eh
	MDB	2, 2, 2, 0, 97863A1Ch
	MDB	2, 2, 2, 0, 9860E982h
	MDB	2, 2, 4, 0, 9A381276h
	MDB	2, 2, 4, 0, 9B00FDF0h
	MDB	2, 2, 2, 0, 9B497BE7h
	MDB	2, 2, 2, 0, 9C06CAE1h
	MDB	1, 1, 4, 0, 9DEC39B0h
	MDB	2, 2, 2, 0, 9FEA907Bh
	MDB	2, 2, 4, 0, 0A0BED131h
	MDB	2, 2, 4, 0, 0A0DE61AEh
	MDB	2, 2, 4, 0, 0A2E70A95h
	MDB	3, 3, 4, 0, 0A3B6EAEAh
	MDB	2, 2, 4, 0, 0A58D0C0Fh
	MDB	2, 2, 1, 0, 0A68E25BCh
	MDB	2, 2, 4, 0, 0A6C76781h
	MDB	2, 2, 2, 0, 0A6F3155Ch
	MDB	2, 2, 4, 0, 0A74E6928h
	MDB	2, 2, 4, 0, 0A86DDE2Bh
	MDB	2, 2, 4, 0, 0AA01C879h
	MDB	2, 2, 4, 0, 0AAA6941Bh
	MDB	2, 2, 4, 0, 0AAC7D8E4h
	MDB	2, 2, 4, 0, 0AB596D93h
	MDB	2, 2, 4, 0, 0AC552ED2h
	MDB	2, 2, 1, 0, 0ADBAF36Eh
	MDB	2, 2, 4, 0, 0AE5F5097h
	MDB	2, 2, 2, 0, 0AECB6088h
	MDB	2, 2, 4, 0, 0B0DF41B9h
	MDB	3, 3, 4, 0, 0B34F913Bh
	MDB	2, 2, 2, 0, 0B41F4BE7h
	MDB	3, 3, 4, 0, 0B4D07C96h
	MDB	2, 2, 2, 0, 0B53B18EFh
	MDB	2, 2, 4, 0, 0B5EF29ADh
	MDB	2, 2, 1, 6, 0B7029ABCh
	MDB	2, 2, 2, 0, 0B77CCC55h
	MDB	2, 2, 2, 0, 0B8A20617h
	MDB	2, 2, 2, 4, 0B9476302h
	MDB	2, 2, 2, 0, 0B99AF2AAh
	MDB	2, 2, 4, 0, 0BA8C7522h
	MDB	2, 2, 1, 6, 0BDDBB2CFh
	MDB	2, 2, 2, 0, 0BE8BF87Eh
	MDB	2, 2, 2, 0, 0BFA5A9A6h
	MDB	2, 2, 4, 0, 0BFB561FFh
	MDB	2, 2, 4, 0, 0C00FE84Dh
	MDB	2, 2, 4, 0, 0C09880E4h
	MDB	2, 2, 4, 0, 0C0E89706h
	MDB	2, 2, 4, 0, 0C1778047h
	MDB	2, 2, 2, 0, 0C2154BF1h
	MDB	3, 3, 4, 0, 0C2A4E4B2h
	MDB	2, 2, 4, 0, 0C2C56B6Bh
	MDB	2, 2, 4, 0, 0C2D67BA6h
	MDB	2, 2, 2, 0, 0C31ACCBBh
	MDB	2, 2, 2, 0, 0C3B9A2F7h
	MDB	2, 2, 2, 0, 0C401E9F9h
	MDB	2, 2, 2, 0, 0C58A3A8Ch
	MDB	2, 2, 2, 0, 0C6AEA6E7h
	MDB	2, 2, 2, 0, 0C707A3E7h
	MDB	2, 2, 4, 0, 0C83E0555h
	MDB	2, 2, 4, 0, 0C887B051h
	MDB	2, 2, 2, 0, 0C94B6928h
	MDB	2, 2, 2, 0, 0CA636409h
	MDB	2, 2, 2, 0, 0CA6C53B0h
	MDB	2, 2, 4, 0, 0CA787344h
	MDB	2, 2, 4, 0, 0CBD3EF05h
	MDB	2, 2, 4, 0, 0CD39F877h
	MDB	2, 2, 4, 0, 0CD6D7419h
	MDB	2, 2, 4, 0, 0CE6A362Ch
	MDB	2, 2, 4, 0, 0D0C149ABh
	MDB	2, 2, 2, 0, 0D2420349h
	MDB	2, 2, 2, 0, 0D27E40B2h
	MDB	2, 2, 4, 0, 0D2BC8B88h
	MDB	2, 2, 2, 0, 0D2CBBD55h
	MDB	2, 2, 2, 0, 0D318C20Dh
	MDB	2, 2, 4, 0, 0D4482865h
	MDB	2, 2, 2, 0, 0D4973099h
	MDB	2, 2, 4, 0, 0D590E8CEh
	MDB	2, 2, 1, 6, 0D6442404h
	MDB	2, 2, 4, 0, 0D78E6BC8h
	MDB	2, 2, 2, 0, 0DC4D3202h
	MDB	2, 2, 2, 0, 0DE1334F0h
	MDB	2, 2, 4, 0, 0DFA6C1C4h
	MDB	2, 2, 1, 0, 0DFC29AB2h
	MDB	2, 2, 4, 0, 0DFE5F99Fh
	MDB	2, 2, 2, 0, 0E00080B9h
	MDB	2, 2, 4, 0, 0E1EE23E3h
	MDB	2, 2, 4, 0, 0E22F8AB3h
	MDB	2, 2, 4, 0, 0E45081B0h
	MDB	2, 2, 2, 6, 0E4B59549h
	MDB	1, 1, 3, 0, 0E5051D1Fh
	MDB	2, 2, 4, 0, 0E52A5A76h
	MDB	2, 2, 4, 0, 0E5422423h
	MDB	2, 2, 1, 0, 0E5F3D7E7h
	MDB	2, 2, 2, 4, 0E68A8A3Dh
	MDB	2, 2, 4, 0, 0E88D5C2Bh
	MDB	2, 2, 4, 0, 0E8D6CE26h
	MDB	2, 2, 1, 6, 0E92A3739h
	MDB	2, 2, 4, 0, 0EA0A2AA4h
	MDB	2, 2, 4, 0, 0EAA71B44h
	MDB	2, 2, 4, 0, 0EAA72AC4h
	MDB	2, 2, 4, 0, 0EAB9ABF7h
	MDB	2, 2, 4, 0, 0EAC622EEh
	MDB	2, 2, 2, 6, 0EB3659D8h
	MDB	2, 2, 4, 0, 0EBE1AA9Fh
	MDB	2, 2, 4, 0, 0EF207754h
	MDB	2, 2, 4, 0, 0F07E40C7h
	MDB	2, 2, 4, 0, 0F1EC04C8h
	MDB	2, 2, 2, 0, 0F22F6468h
	MDB	2, 2, 2, 0, 0F4F41774h
	MDB	2, 2, 4, 0, 0F6FF79BFh
	MDB	2, 2, 2, 0, 0F9ED54C0h
	MDB	2, 2, 2, 0, 0FA1A5BBAh
	MDB	2, 2, 4, 0, 0FB83464Bh
	MDB	2, 2, 4, 0, 0FB867640h
	MDB	2, 2, 4, 0, 0FC67EC87h
	MDB	2, 2, 2, 0, 0FD3F5DFDh
	MDB	2, 2, 4, 0, 0FD6EF52Ch
	MDB	2, 2, 2, 0, 0FD84E16Eh
	MDB	2, 2, 4, 0, 0FD9663AEh
	MDB	2, 2, 1, 6, 0FF03D57Fh
	MDB	2, 2, 4, 0, 0FF5EF762h
	MDB	0, 0, 0, 0, 00000000h
	MDB	0, 0, 0, 0, 00000000h
	MDB	0, 0, 0, 0, 00000000h
	MDB	0, 0, 0, 0, 00000000h
	MDB	0, 0, 0, 0, 00000000h
	MDB	0, 0, 0, 0, 00000000h
	MDB	0, 0, 0, 0, 00000000h
	MDB	0, 0, 0, 0, 00000000h
	MDB	0, 0, 0, 0, 00000000h
	MDB	0, 0, 0, 0, 00000000h
	MDB	0, 0, 0, 0, 00000000h
	MDB	0, 0, 0, 0, 00000000h
	MDB	0, 0, 0, 0, 00000000h
	MDB	0, 0, 0, 0, 00000000h
	MDB	0, 0, 0, 0, 00000000h
	MDB	0, 0, 0, 0, 00000000h
	MDB	0, 0, 0, 0, 00000000h
	MDB	0, 0, 0, 0, 00000000h
	MDB	0, 0, 0, 0, 00000000h
	MDB	0, 0, 0, 0, 00000000h
	MDB	0, 0, 0, 0, 00000000h
	MDB	0, 0, 0, 0, 00000000h
	MDB	0, 0, 0, 0, 00000000h
	MDB	0, 0, 0, 0, 00000000h
	MDB	0, 0, 0, 0, 00000000h
	MDB	0, 0, 0, 0, 00000000h
	MDB	0, 0, 0, 0, 00000000h
	MDB	0, 0, 0, 0, 00000000h
	MDB	0, 0, 0, 0, 00000000h
	MDB	0, 0, 0, 0, 00000000h
	MDB	0, 0, 0, 0, 00000000h
	MDB	0, 0, 0, 0, 00000000h
	MDB	0, 0, 0, 0, 00000000h
	MDB	0, 0, 0, 0, 00000000h
	MDB	0, 0, 0, 0, 00000000h
	MDB	0, 0, 0, 0, 00000000h
	MDB	0, 0, 0, 0, 00000000h
	MDB	0, 0, 0, 0, 00000000h
	MDB	0, 0, 0, 0, 00000000h
	MDB	0, 0, 0, 0, 00000000h
	MDB	0, 0, 0, 0, 00000000h
	MDB	0, 0, 0, 0, 00000000h
	MDB	0, 0, 0, 0, 00000000h
	MDB	0, 0, 0, 0, 00000000h
	MDB	0, 0, 0, 0, 00000000h
	MDB	0, 0, 0, 0, 00000000h
	MDB	0, 0, 0, 0, 00000000h
	MDB	0, 0, 0, 0, 00000000h
	MDB	0, 0, 0, 0, 00000000h
	MDB	0, 0, 0, 0, 00000000h
	MDB	0, 0, 0, 0, 00000000h
	MDB	0, 0, 0, 0, 00000000h
	MDB	0, 0, 0, 0, 00000000h
	MDB	0, 0, 0, 0, 00000000h
	MDB	0, 0, 0, 0, 00000000h
	MDB	0, 0, 0, 0, 00000000h
	MDB	0, 0, 0, 0, 00000000h
	MDB	0, 0, 0, 0, 00000000h
	MDB	0, 0, 0, 0, 00000000h
	MDB	0, 0, 0, 0, 00000000h
	MDB	0, 0, 0, 0, 00000000h
	MDB	0, 0, 0, 0, 00000000h
	MDB	0, 0, 0, 0, 00000000h
	MDB	0, 0, 0, 0, 00000000h
	MDB	0, 0, 0, 0, 00000000h
	MDB	0, 0, 0, 0, 00000000h
	MDB	0, 0, 0, 0, 00000000h
	MDB	0, 0, 0, 0, 00000000h
	MDB	0, 0, 0, 0, 00000000h
	MDB	0, 0, 0, 0, 00000000h
	MDB	0, 0, 0, 0, 00000000h
	MDB	0, 0, 0, 0, 00000000h
	MDB	0, 0, 0, 0, 00000000h
	MDB	0, 0, 0, 0, 00000000h
	MDB	0, 0, 0, 0, 00000000h
	MDB	0, 0, 0, 0, 00000000h
	MDB	0, 0, 0, 0, 00000000h
	MDB	0, 0, 0, 0, 00000000h
	MDB	0, 0, 0, 0, 00000000h
	MDB	0, 0, 0, 0, 00000000h
	MDB	0, 0, 0, 0, 00000000h
	MDB	0, 0, 0, 0, 00000000h
	MDB	0, 0, 0, 0, 00000000h
	MDB	0, 0, 0, 0, 00000000h
	MDB	0, 0, 0, 0, 00000000h
	MDB	0, 0, 0, 0, 00000000h
	MDB	0, 0, 0, 0, 00000000h
	MDB	0, 0, 0, 0, 00000000h
	MDB	0, 0, 0, 0, 00000000h
	MDB	0, 0, 0, 0, 00000000h
	MDB	0, 0, 0, 0, 00000000h
	MDB	0, 0, 0, 0, 00000000h
	MDB	0, 0, 0, 0, 00000000h
	MDB	0, 0, 0, 0, 00000000h
	MDB	0, 0, 0, 0, 00000000h
	MDB	0, 0, 0, 0, 00000000h
	MDB	0, 0, 0, 0, 00000000h
	MDB	0, 0, 0, 0, 00000000h
	MDB	0, 0, 0, 0, 00000000h
	MDB	0, 0, 0, 0, 00000000h
MACHINE_DB_SEG	ends
	end
