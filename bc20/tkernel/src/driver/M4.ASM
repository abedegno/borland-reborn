; TKERNEL's driver, last module: the interrupt controllers and the VCPI page tables (PIC_REMAP to
; SYNC_FRAME_PAGE_TABLE), then the driver's data: variables and the parameter block (DRV_DATA), the
; GDT, the communication area, stacks, the trace messages' table and texts, the machine database
; with its search (FIND_MACHINE), and the banner.
	.286p
	locals
	include	COMMAREA.INC
	include	DESCR.INC
	include	MACHINE.INC
IVT_INT67_SEGMENT	equ	19Eh	; Segment word of the INT 67h vector.
; the communication area's size: COMM_SEG, its descriptor 28h here, and M3's SET_COMM_ADDRESSES
COMM_SEG_SIZE	equ	2F20h

	include	SEGMENTS.INC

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
PIC_REMAP:	pushf
	cli
	mov	al, 11h
	out	20h, al
	jmp	short @@1
@@1:	jmp	short @@2
@@2:	jmp	short @@3
@@3:	mov	al, bh
	out	21h, al
	jmp	short @@4
@@4:	jmp	short @@5
@@5:	jmp	short @@6
@@6:	mov	al, 4
	out	21h, al
	jmp	short @@7
@@7:	jmp	short @@8
@@8:	jmp	short @@9
@@9:	mov	al, 1
	out	21h, al
	jmp	short @@10
@@10:	jmp	short @@11
@@11:	jmp	short @@12
@@12:	mov	al, 11h
	out	0A0h, al
	jmp	short @@13
@@13:	jmp	short @@14
@@14:	jmp	short @@15
@@15:	mov	al, bl
	out	0A1h, al
	jmp	short @@16
@@16:	jmp	short @@17
@@17:	jmp	short @@18
@@18:	mov	al, 2
	out	0A1h, al
	jmp	short @@19
@@19:	jmp	short @@20
@@20:	jmp	short @@21
@@21:	mov	al, 1
	out	0A1h, al
	jmp	short @@22
@@22:	jmp	short @@23
@@23:	jmp	short @@24
@@24:	popf
	ret
	db	9 dup (0)

; UNHOOK_INT67: INT 67h given back its saved vector (SAVED_INT67, the dword at DRIVER_HEADER:0)
; when it still points at the driver (else AX 1); then under VCPI the two EMS handles
; (VCPI_PT_HANDLE, VCPI_MEM_HANDLE) freed (INT 67h AH 45h) and AX 0.
UNHOOK_INT67:	push	dx
	push	ds
	push	es
	xor	ax, ax
	mov	ds, ax
	cmp	word ptr ds:[IVT_INT67_SEGMENT], seg DRIVER_HEADER
	je	@@1
	mov	ax, 1
	jmp	@@2
@@1:	lds	dx, dword ptr cs:DRIVER_HEADER
	mov	ax, 2567h
	int	21h
@@2:	mov	ax, COMM_SEG
	mov	es, ax
	cmp	word ptr es:[VCPI_ENTRY_SELECTOR], 0
	jne	@@3
	xor	ax, ax
	jmp	@@4
@@3:	mov	ax, DRV_DATA
	mov	ds, ax
	mov	dx, word ptr ds:[VCPI_PT_HANDLE]
	mov	ah, 45h
	int	67h
	mov	dx, word ptr ds:[VCPI_MEM_HANDLE]
	mov	ah, 45h
	int	67h
	xor	ax, ax
@@4:	pop	es
	pop	ds
	pop	dx
	ret

; SYNC_FRAME_PAGE_TABLE: under VCPI, the page table entries for the EMS page frame's 16 pages
; brought up to date after a program changed its EMS mapping (VCPI_REENTER_KERNEL calls it when
; INT67_HOOK's flag at DRIVER_HEADER+4 is set): each page's physical address (VCPI DE06h) made an
; entry (bits 7), then the page tables' EMS page (handle VCPI_PT_HANDLE, logical page 0) mapped into
; the frame's first page with the map saved and restored (INT 67h 47h, 44h, 48h), and the entries
; copied into the page table at frame:1000h. The flag is cleared (VCPI_REENTER_KERNEL has already
; cleared it).
SYNC_FRAME_PAGE_TABLE:	push	ax
	push	bx
	push	cx
	push	dx
	push	es
	push	ds
	push	di
	push	bp
	sub	sp, 40h
	mov	bp, sp
	mov	ax, DRV_DATA
	mov	ds, ax
	mov	bx, 10h
	mov	cx, word ptr ds:[VCPI_FRAME_SEG]
	shr	cx, 8
	xor	di, di
@@1:	mov	ax, 0DE06h
	int	67h
	or	dx, 7
	.386p
	mov	dword ptr [bp+di], edx
	.286p
	add	di, 4
	inc	cx
	dec	bx
	cmp	bx, 0
	jne	@@1
	mov	dx, word ptr ds:[VCPI_PT_HANDLE]
	mov	ah, 47h
	int	67h
	mov	di, cx
	sub	di, 10h
	shl	di, 2
	add	di, 1000h
	mov	es, word ptr ds:[VCPI_FRAME_SEG]
	push	cx
	push	bx
	mov	dx, word ptr ds:[VCPI_PT_HANDLE]
	mov	bx, 0
	mov	al, 0
	mov	ah, 44h
	int	67h
	pop	bx
	pop	cx
	push	ss
	pop	ds
	mov	si, bp
	cld
	mov	cx, 20h
	rep movsw
	mov	ax, DRV_DATA
	mov	ds, ax
	mov	dx, word ptr ds:[VCPI_PT_HANDLE]
	mov	ah, 48h
	int	67h
	mov	byte ptr cs:DRIVER_HEADER+4, 0
	add	sp, 40h
	pop	bp
	pop	di
	pop	ds
	pop	es
	pop	dx
	pop	cx
	pop	bx
	pop	ax
	ret
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 'VDISK', 0, 0, 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 2Eh, 0FFh, 2Eh, 2Fh, 0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
DRV_CODE	ends

MACHINE_DB_CODE	segment para public 'CODE'
	assume	cs:MACHINE_DB_CODE

; FIND_MACHINE: the MACHINE_DB record whose key is BX:DX copied to ES:DI, with carry; no carry
; when there is none.
FIND_MACHINE:	push	ax
	push	cx
	push	ds
	push	si
	push	es
	push	di
	mov	ax, MACHINE_DB_SEG
	mov	ds, ax
	mov	cx, word ptr ds:[MACHINE_DB_COUNT]
	jcxz	@@3
	mov	si, offset MACHINE_DB_RECORDS
@@1:	cmp	word ptr [si+MR_KEY], dx
	jne	@@2
	cmp	word ptr [si+MR_KEY+2], bx
	jne	@@2
	mov	cx, size MACHINE_RECORD
	cld
	rep movsb
	stc
; to STACK_RETURN: TASM 2.51 refuses a jump to another segment's label (MACHINE_DB_CODE is 30h bytes
; and ends where DRV_STACK starts); it breaks if FIND_MACHINE changes size
	jmp	short $+0Bh
	db	90h
@@2:	add	si, size MACHINE_RECORD
	loop	@@1
@@3:	clc
	jmp	short $+2	; to STACK_RETURN (as above)
MACHINE_DB_CODE	ends

DRV_DATA	segment para public 'CODE'
	assume	cs:DRV_DATA
; DRV_DATA: the driver's data (DRIVER_DATA). Its fields are labelled here and public; the other
; modules reach them through extrn (their own names for a field are equates to these labels), and
; a field of the parameter block as PARAM_BLOCK plus the field's offset in the kernel's KD_PARAMS
; (that layout is the kernel's interface). It starts with the GDT for INT 15h function 87h block
; moves (six descriptors), and holds the parameter block for the kernel from A1h, after its marker
; '!!PARAM-BLOCK!!'.
DRV_DATA_START	DESCRIPTOR	<>	; 00h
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
; 4Ch: When set, ending a program also releases the EMS, XMS and INT 15h hooks; cleared at start.
EXIT_CLEANUP_FLAG	db	0
INT15_HOOKED	db	0	; 4Dh: Set to 1 once INT 15h is hooked to hide the kernel's extended memory.
	db	2 dup (0)	; 4Eh
ACTIVE_PSP	dw	0	; 50h: PSP to make current again before waiting on the base, or 0 for none.
RETRY_COUNTER	dw	0	; 52h: Loaded from RETRY_COUNT by SVC_RUN_TASK modes 1 and 5; nothing reads it.
	db	0	; 54h
; 55h: Set when SVC_SET_INT16_HOOK gave a far routine that SERVE_KEYBOARD calls instead of INT 16h.
TARGET_SET	db	0
	db	6 dup (0)	; 56h
; 5Ch: That far routine (offset, segment), called with the packet's AX pushed, which returns AX.
TRANSFER_TARGET	dd	0
; 60h: 0 while a run request is outstanding (RESUME_TASK only waits again); 2 after the kernel
; answered (PSP_SYNC): RESUME_TASK sends request KRQ_RUN_TASK, RT_RUN first, END_TASK function 9; 4
; after END_TASK or a failed SVC_EXEC: END_TASK does nothing.
BASE_LINK_STATE	dw	4
SVC_RESULT	dw	0	; 62h: Result code of the last driver service call, returned in AX.
; 64h: Written only by the unreached code after END_TASK (*1) (BX halved after a video mode set);
; nothing reads it.
BASE_REQUEST_CODE	dw	0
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
; A1h: copied to the communication area's 58h (COMM_KERNEL_PARAMS), the kernel's KD_PARAMS
PARAM_BLOCK	db	4, 2, 2, 2, 2, 0, 0, 2, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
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
; 148h: Offset in the page frame of the first page table (1000h), which maps linear 0; the kernel's
; memory starts at VCPI_PT_FREE.
VCPI_PT_START	dw	0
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
MSG_FMR_NO_HIGH	db	'Sorry, cannot move kernel high on FMR system', 0Dh, 0Ah, 24h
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
DRV_GDT_START	DESCRIPTOR	<>	; 00h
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
KSTACK_SEG_START	db	100h dup (0)
KSTACK_SEG	ends

COMM_SEG	segment para public 'CODE'
	assume	cs:COMM_SEG
COMM_SEG_START	db	COMM_SEG_SIZE dup (0)
COMM_SEG	ends

PM_STACK_SEG	segment para public 'CODE'
	assume	cs:PM_STACK_SEG
PM_STACK_SEG_START	db	70h dup (0)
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
	TMSG	2, TT_PAGING_REQUIRED	; 01h
	TMSG	0, TT_NO_A20	; 02h
	TMSG	0, TT_OBSOLETE_PARAMETER	; 03h
	TMSG	1, TT_BAD_MONITOR	; 04h
	TMSG	2, TT_VALUE_NEEDED	; 05h
	TMSG	2, TT_HEX_TOO_BIG	; 06h
	TMSG	2, TT_DECIMAL_TOO_BIG	; 07h
	TMSG	1, TT_CANNOT_OPEN_FILE	; 08h
	TMSG	2, TT_INVALID_VALUE	; 09h
	TMSG	2, TT_BAD_PARAMETER	; 0Ah
	TMSG	2, TT_BAD_DIGIT	; 0Bh
	TMSG	2, TT_NO_GDT_SELECTOR	; 0Ch
	TMSG	2, TT_AMBIGUOUS_KEYWORD	; 0Dh
	TMSG	0, TT_NOT_INSTALLED	; 0Eh
	TMSG	0, TT_INIT_FAILED	; 0Fh
	TMSG	0, TT_PARAMETER_ERROR	; 10h
	TMSG	0, TT_INSTALLED	; 11h
	TMSG	0, TT_REMOVED	; 12h
	TMSG	0, TT_ALREADY_INSTALLED	; 13h
	TMSG	0, TT_TRACE_BUFFER_EXISTS	; 14h
	TMSG	0, TT_VECTOR_ACCESS	; 15h
	TMSG	1, TT_ENVIRONMENT_TRUNCATED	; 16h
	TMSG	2, TT_NO_BASE_PACKET	; 17h
	TMSG	2, TT_BAD_PACKET_DATA	; 18h
	TMSG	2, TT_INVALID_PACKET	; 19h
	TMSG	0, TT_TEST_PACKET	; 1Ah
	TMSG	2, TT_BAD_DOS_PACKET	; 1Bh
	TMSG	2, TT_COPY_FROM_BASE	; 1Ch
	TMSG	2, TT_COPY_IN_BASE	; 1Dh
	TMSG	2, TT_KERNEL_QUEUE_LEFT	; 1Eh
	TMSG	2, TT_BASE_QUEUE_LEFT	; 1Fh
	TMSG	2, TT_UNLOCK_ERROR	; 20h
	TMSG	2, TT_NO_FREE_PACKET	; 21h
	TMSG	2, TT_BUFFER_TOO_LARGE	; 22h
	TMSG	2, TT_UNEXPECTED_PACKET	; 23h
	TMSG	2, TT_NESTED_INTERRUPT	; 24h
	TMSG	2, TT_SPURIOUS_DEBUG	; 25h
	TMSG	2, TT_STRAY_IRET	; 26h
	TMSG	2, TT_UNSUPPORTED_SERVICE	; 27h
	TMSG	2, TT_UNSUPPORTED_DOS	; 28h
	TMSG	2, TT_UNSUPPORTED_SERVICE_AT	; 29h
	TMSG	2, TT_FCB_RECORD_TOO_BIG	; 2Ah
	TMSG	2, TT_NO_SETVEC	; 2Bh
	TMSG	2, TT_NO_VECTOR_ACCESS	; 2Ch
	TMSG	2, TT_UNSUPPORTED_DISK	; 2Dh
	TMSG	2, TT_V86_ONLY	; 2Eh
	TMSG	2, TT_DISK_IO_TOO_LONG	; 2Fh
	TMSG	2, TT_PROGRAM_READ_ERROR	; 30h
	TMSG	2, TT_PROGRAM_LENGTH_ERROR	; 31h
	TMSG	2, TT_NO_LDT_ENTRY	; 32h
	TMSG	2, TT_NO_ENVIRONMENT_MEMORY	; 33h
	TMSG	2, TT_SEGMENT_BASE_TOO_LOW	; 34h
	TMSG	2, TT_NO_LOAD_MEMORY	; 35h
	TMSG	2, TT_ALIAS_BEFORE_SEGMENT	; 36h
	TMSG	2, TT_SEGMENT_TABLE_ERROR	; 37h
	TMSG	2, TT_USE32_SEGMENT	; 38h
	TMSG	2, TT_PROTECTION_VIOLATION	; 39h
	TMSG	2, TT_NO_PROTECTED_MODE	; 3Ah
	TMSG	2, TT_IOCTL_TOO_LARGE	; 3Bh
	TMSG	2, TT_BAD_FILE_FORMAT	; 3Ch
	TMSG	2, TT_CONTROL_TASK_FAILED	; 3Dh
	TMSG	2, TT_SIGNAL_TASK_FAILED	; 3Eh
	TMSG	2, TT_V86_BLOCKS_CORRUPT	; 3Fh
	TMSG	2, TT_NO_SYSTEM_HEAP	; 40h
	TMSG	2, TT_LINEAR_SPACE_FULL	; 41h
	TMSG	2, TT_BAD_BASE_CALL	; 42h
	TMSG	2, TT_OUT_OF_MEMORY	; 43h
	TMSG	2, TT_RELEASE_FAILED	; 44h
	TMSG	2, TT_LDT_TOO_LARGE	; 45h
	TMSG	2, TT_TOO_MANY_TASKS	; 46h
	TMSG	2, TT_BIOS_TABLE_ACCESS	; 47h
	TMSG	2, TT_VECTOR_READ	; 48h
	TMSG	2, TT_NO_ALIAS	; 49h
	TMSG	2, TT_BAD_RELOC_SEGMENT	; 4Ah
	TMSG	2, TT_BAD_RELOC_KEY	; 4Bh
	TMSG	2, TT_BAD_EXTENDED_REQUEST	; 4Ch
	TMSG	2, TT_NO_SELECTOR	; 4Dh
	TMSG	2, TT_TASK_START_FAILED	; 4Eh
	TMSG	2, TT_BASE_BASE_COMPARE	; 4Fh
	TMSG	2, TT_BAD_SELECTOR	; 50h
	TMSG	2, TT_MOVE_OUT_OF_RANGE	; 51h
	TMSG	2, TT_REMOTE_CALL_ERROR	; 52h
	TMSG	2, TT_CANNOT_CONTINUE	; 53h
	TMSG	2, TT_NO_PACKET_SENT	; 54h
	TMSG	2, TT_HEAP_CORRUPT	; 55h
	TMSG	2, TT_DOUBLE_FREE	; 56h
	TMSG	2, TT_CANNOT_REMOVE	; 57h
	TMSG	2, TT_TABLE_NOT_MAPPED	; 58h
	TMSG	2, TT_NO_VCPI_MEMORY	; 59h
	TMSG	2, TT_UNKNOWN_MACHINE	; 5Ah
	TMSG	0, TT_NO_EXTENDED_MEMORY	; 5Bh
	TMSG	1, TT_NO_RELIABLE_FPU	; 5Ch
	TMSG	2, TT_BAD_MEMORY_MANAGER	; 5Dh
	TMSG	1, TT_MEMORY_SIZE_UNKNOWN	; 5Eh
	TMSG	2, TT_EXCEPTION_FATAL	; 5Fh
	db	0, 0, 0
TMSG_SEG	ends

TMSG_TEXT_SEG	segment para public 'CODE'
	assume	cs:TMSG_TEXT_SEG
; TMSG_TEXT_SEG: the texts of TRACE_MESSAGE's messages (%x a hex word, %d a decimal one, %s a string).
TMSG_TEXT_SEG_START	label	byte
TT_PAGING_REQUIRED	db	'Paging must be enabled', 0
TT_NO_A20	db	'Cannot enable A20', 0
TT_OBSOLETE_PARAMETER	db	'%s parameter obsolete, ignored', 0
TT_BAD_MONITOR	db	'Unrecognized monitor type', 0
TT_VALUE_NEEDED	db	'Need value for %s parameter', 0
TT_HEX_TOO_BIG	db	'Hex value too big for %s parameter', 0
TT_DECIMAL_TOO_BIG	db	'Decimal value too big for %s parameter', 0
TT_CANNOT_OPEN_FILE	db	'Unable to open file %s', 0
TT_INVALID_VALUE	db	'Invalid value for %s parameter', 0
TT_BAD_PARAMETER	db	'Bad parameter: %s', 0
TT_BAD_DIGIT	db	'Invalid character in value for %s parameter', 0
TT_NO_GDT_SELECTOR	db	'No GDT selectors available', 0
TT_AMBIGUOUS_KEYWORD	db	'Ambiguous abbreviation -- choices are:', 0
TT_NOT_INSTALLED	db	'Kernel not installed', 0
TT_INIT_FAILED	db	'Failed to initialize kernel', 0
TT_PARAMETER_ERROR	db	'Error processing parameters, no action taken', 0
TT_INSTALLED	db	'Kernel installed', 0
TT_REMOVED	db	'Kernel removed', 0
TT_ALREADY_INSTALLED	db	'Kernel already installed -- please remove and reinstall', 0
TT_TRACE_BUFFER_EXISTS	db	'Trace buffer already allocated', 0
TT_VECTOR_ACCESS	db	'Application accesses vector %x', 0
TT_ENVIRONMENT_TRUNCATED	db	'Environment too large to copy; truncated', 0
TT_NO_BASE_PACKET	db	'Failed to get base packet', 0
TT_BAD_PACKET_DATA	db	'Packet contains bad data: %x', 0
TT_INVALID_PACKET	db	'Packet is invalid: %x', 0
TT_TEST_PACKET	db	'Received test packet', 0
TT_BAD_DOS_PACKET	db	'Base received bad DOS packet', 0
TT_COPY_FROM_BASE	db	'Error in copy (base to packet)', 0
TT_COPY_IN_BASE	db	'Error in copy (base to base)', 0
TT_KERNEL_QUEUE_LEFT	db	'Hummingboard queue not empty', 0
TT_BASE_QUEUE_LEFT	db	'Base queue not empty', 0
TT_UNLOCK_ERROR	db	'Error while unlocking communication area', 0
TT_NO_FREE_PACKET	db	'Communication resources exhausted', 0
TT_BUFFER_TOO_LARGE	db	'Comm data buffer is too large: %x', 0
TT_UNEXPECTED_PACKET	db	'Packet not expected', 0
TT_NESTED_INTERRUPT	db	'Nested interrupt failure', 0
TT_SPURIOUS_DEBUG	db	'Detected spurious debug exception at %x%x', 0
TT_STRAY_IRET	db	'IRET not inside interrupt', 0
TT_UNSUPPORTED_SERVICE	db	'Application requested an unsupported service', 0
TT_UNSUPPORTED_DOS	db	'Unsupported DOS function requested: %x', 0
TT_UNSUPPORTED_SERVICE_AT	db	'Unsupported service requested: %x%xat %x%x', 0
TT_FCB_RECORD_TOO_BIG	db	'FCB I/O function has record size above 4kb', 0
TT_NO_SETVEC	db	'Protected mode SETVEC not supported', 0
TT_NO_VECTOR_ACCESS	db	'Cannot access vector', 0
TT_UNSUPPORTED_DISK	db	'Unsupported diskette call: %x', 0
TT_V86_ONLY	db	'Function is only supported for V86 tasks', 0
TT_DISK_IO_TOO_LONG	db	'Attempted diskette I/O of more than 8 sectors', 0
TT_PROGRAM_READ_ERROR	db	'Error reading program file', 0
TT_PROGRAM_LENGTH_ERROR	db	'Data length error reading program file', 0
TT_NO_LDT_ENTRY	db	'No local descriptors available', 0
TT_NO_ENVIRONMENT_MEMORY	db	'No memory available for environment block', 0
TT_SEGMENT_BASE_TOO_LOW	db	'Base of 1st segment must be at least 100h', 0
TT_NO_LOAD_MEMORY	db	'Insufficient memory to load program', 0
TT_ALIAS_BEFORE_SEGMENT	db	'True segment required before alias', 0
TT_SEGMENT_TABLE_ERROR	db	'Error reading segment table of program', 0
TT_USE32_SEGMENT	db	'program contains USE32 segment', 0
TT_PROTECTION_VIOLATION	db	'Protection violation: %x%x%x', 0
TT_NO_PROTECTED_MODE	db	'This release does not support protected mode', 0
TT_IOCTL_TOO_LARGE	db	'IOCTL call with data size above 4kb', 0
TT_BAD_FILE_FORMAT	db	'Bad file format', 0
TT_CONTROL_TASK_FAILED	db	'Control task initialization failure', 0
TT_SIGNAL_TASK_FAILED	db	'Signal task initialization failure', 0
TT_V86_BLOCKS_CORRUPT	db	'V86 memory blocks have been corrupted', 0
TT_NO_SYSTEM_HEAP	db	'Unable to create system heap', 0
TT_LINEAR_SPACE_FULL	db	'System linear address space exhausted', 0
TT_BAD_BASE_CALL	db	'Bad base call', 0
TT_OUT_OF_MEMORY	db	'Ran out of memory', 0
TT_RELEASE_FAILED	db	'Unable to release memory blocks', 0
TT_LDT_TOO_LARGE	db	'Local descriptor table too large', 0
TT_TOO_MANY_TASKS	db	'Maximum number of tasks exceeded', 0
TT_BIOS_TABLE_ACCESS	db	'Cannot access BIOS table: %x', 0
TT_VECTOR_READ	db	'Cannot read vector %x (from address %x%x)', 0
TT_NO_ALIAS	db	'Unable to find alias for selector %x', 0
TT_BAD_RELOC_SEGMENT	db	'Bad segment in relocation entry: %x', 0
TT_BAD_RELOC_KEY	db	'Reloc entry %x %x points to bad key: %x', 0
TT_BAD_EXTENDED_REQUEST	db	'Invalid extended memory request', 0
TT_NO_SELECTOR	db	'Unable to allocate selector', 0
TT_TASK_START_FAILED	db	'Failed to start task', 0
TT_BASE_BASE_COMPARE	db	'Attempted base/base compare', 0
TT_BAD_SELECTOR	db	'Bad selector: %x', 0
TT_MOVE_OUT_OF_RANGE	db	'Move out of range', 0
TT_REMOTE_CALL_ERROR	db	'Error in remote call', 0
TT_CANNOT_CONTINUE	db	'Kernel cannot continue', 0
TT_NO_PACKET_SENT	db	'No packet was sent', 0
TT_HEAP_CORRUPT	db	'System heap blocks have been corrupted', 0
TT_DOUBLE_FREE	db	'Freeing an already freed system heap block', 0
TT_CANNOT_REMOVE	db	'Cannot remove kernel. Another program has been installed on vector chain.', 0
TT_TABLE_NOT_MAPPED	db	'Table is not mapped to the base processor', 0
TT_NO_VCPI_MEMORY	db	'No memory available from VCPI (QEMM/386max)', 0
TT_UNKNOWN_MACHINE	db	'Unknown machine - Please run TKINST to customize TKERNEL for your system.', 0
TT_NO_EXTENDED_MEMORY	db	'No extended memory available, using real memory', 0
TT_NO_RELIABLE_FPU	db	'Numeric co-processor unreliable because it is reset during real mode switch', 0
TT_BAD_MEMORY_MANAGER	db	'Machine is running incompatible expanded memory manager', 0
TT_MEMORY_SIZE_UNKNOWN	db	'Cannot determine memory size', 0
TT_EXCEPTION_FATAL	db	'Cannot recover from exception', 0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
TMSG_TEXT_SEG	ends

DRV_STACK	segment para stack 'CODE'
	assume	cs:DRV_STACK

; STACK_RETURN: FIND_MACHINE's exit (both its ends jump here): what it pushed popped and a far
; return. Then the program's stack (200h bytes; start sets SS to this segment and SP 205h). The
; resident part ends at this segment's first paragraph (start's DOS function 31h).
STACK_RETURN:	pop	di
	pop	es
	pop	si
	pop	ds
	pop	cx
	pop	ax
	retf
	db	200h dup (0)
DRV_STACK	ends

DRV_BANNER	segment para public 'CODE'
	assume	cs:DRV_BANNER
; The start-up banner, printed piece by piece with DOS function 9 by M1's start. The version
; 2.0.34 is printed one digit at a time, each either as a decimal digit (VERSION_Dn) or, were it
; 10 or more, as the letter form ('0'+n+7, VERSION_Dn_HEX), as a macro wrote it.
DRV_BANNER_START	db	'Protected Mode Driver  version $'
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
; the machines the driver knows, looked up by FIND_MACHINE: after the marker, a count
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
	db	'!!MACHINE_DB!!'
MACHINE_DB_COUNT	dw	377	; the number of records
MACHINE_DB_RECORDS	label	byte
	MDB	2, 2, 4, 0, 017DB041h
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
