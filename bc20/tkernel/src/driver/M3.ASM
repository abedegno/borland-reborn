; TKERNEL's driver, third module: trace messages (TRACE_MESSAGE), reading a task's memory through
; its descriptors, and the ways into protected mode and back: ENTER_PROTECTED and CALL_PROTECTED,
; the VCPI calls, the A20 methods, and in DRV_PM_CODE the code around the switch itself
; (MACHINE_INIT and the ways back, one for each kind of machine).
	.286p
	locals
	include	DOS.INC
	include	COMMAREA.INC
	include	PARAMS.INC
	include	PARAMBLK.INC
	include	DESCR.INC
	include	MACHINE.INC
	include	MESSAGES.INC
	include	TRACE.INC
GDT_ALIAS_DESC	equ	8h	; GDT entry 8, the GDT alias, whose first six bytes serve as the LGDT operand.
; Limit word of GDT entry 30h, set to FFFFh for a flat data segment before the VCPI switch.
GDT_SEL30_LIMIT	equ	30h
GDT_SEL30_BASE_LO	equ	32h	; Low base word of GDT entry 30h, set to zero.
GDT_SEL30_BASE_ACCESS	equ	34h	; Base bits 16 to 23 and access byte 92h of GDT entry 30h.
; Granularity and high limit byte 8Fh plus top base byte of GDT entry 30h, giving a 4 GB
; segment.
GDT_SEL30_LIMIT_HI	equ	36h
IDT_ALIAS_DESC	equ	60h	; GDT entry 60h, the IDT alias, whose first six bytes serve as the LIDT operand.
; Segment word of the INT FFh vector, saved before the reset and restored after it.
IVT_INT_FF_SEGMENT	equ	3FEh
; Stack pointer the PC-98 BIOS resumes with after a CPU reset through port F0h.
PC98_RESET_SP	equ	404h
PC98_RESET_SS	equ	406h	; Stack segment the PC-98 BIOS resumes with after a CPU reset.
; Offset of the BIOS resume address at 0040:0067 used after a CMOS shutdown reset.
BIOS_RESET_VECTOR_OFF	equ	467h
; Segment of the BIOS resume address at 0040:0069 used after a CMOS shutdown reset.
BIOS_RESET_VECTOR_SEG	equ	469h
; F000:8000h, read through selector C0h (base F0000h), twice with CACHE_FLUSH_READ_2
; (inferred: to flush a cache before the reset).
CACHE_FLUSH_READ_1	equ	8000h
CACHE_FLUSH_READ_2	equ	0E000h	; The other such address (F000:E000h).
; Offset operand of the far jump at F000:FFF0, used to find and patch the BIOS reset code.
BIOS_RESET_JMP_OFFSET	equ	0FFF1h
SAVED_INT67	equ	0h	; Previous INT 67h vector, kept in the device header's link field.

	include	SEGMENTS.INC

	public	TRACE_MESSAGE
	public	SELECTOR_TO_LINEAR
	public	READ_DESCRIPTOR
	public	READ_TASK_MEMORY
	public	WRITE_TASK_MEMORY
	public	SEND_TASK_REQUEST
	public	ENTER_PROTECTED
	public	CALL_PROTECTED
	public	A20_INIT
	public	A20_RESTORE
	public	SHL_32_C
	public	MACHINE_INIT
	public	VCPI_INIT
	public	VCPI_COPY_KERNEL
	public	DESCRIPTOR_TEMPLATE, EMM_DEVICE_NAME
; KERNEL_CODE_SEL_SEG: selector 20h, the kernel's code (as the kernel's IDT gates use it), the
; target of the far jumps into protected mode (PROTECTED_RETURN, PROTECTED_JUMP).
KERNEL_CODE_SEL_SEG	segment at 20h
	org	0
PROTECTED_CODE_SELECTOR	label	far
KERNEL_CODE_SEL_SEG	ends
	extrn	DRIVER_HEADER:byte
	extrn	COPY_FROM_LINEAR:near
	extrn	COPY_TO_LINEAR:near
	extrn	SVC_READ_LINEAR:far
	extrn	QUEUE_PACKET:near
	extrn	SELECT_PACKET:near
	extrn	PRINT_DECIMAL:near
	extrn	PRINT_HEX_WORD:near
	extrn	PRINT_STRING:near
	extrn	SHL_32:near
	extrn	SYNC_FRAME_PAGE_TABLE:near
	extrn	DRV_DATA_START:byte
	extrn	COMM_AREA_SEG:word, PARAM_BLOCK:byte, VCPI_PT_HANDLE:word, VCPI_MEM_HANDLE:word, VCPI_CR3:dword
	extrn	VCPI_PT_START:word, VCPI_FRAME_SEG:word, VCPI_PT_FREE:word, VCPI_MEM_PAGES:word, VCPI_MASTER_BASE:word
	extrn	VCPI_SLAVE_BASE:word
	extrn	DRV_STRINGS_START:byte
	extrn	MSG_SYSTEM:byte, MSG_A20_ENABLE_UNKNOWN:byte, MSG_A20_DISABLE_UNKNOWN:byte
	extrn	DRV_GDT_START:byte
	extrn	KSTACK_SEG_START:byte
	extrn	COMM_SEG_START:byte, COMM_SEG_SIZE:abs
	extrn	PM_STACK_SEG_START:byte
	extrn	TMSG_SEG_START:byte
	extrn	TMSG_TEXT_SEG_START:byte
	extrn	VCPI_DATA:byte
	extrn	INT67_HOOK:near

DRV_CODE	segment byte public 'CODE'
	assume	cs:DRV_CODE

TMF_NUMBER	equ	6	; the message number (the caller's TM_NUMBER word)
TMF_ARG_BYTES	equ	8	; bytes of arguments pushed above it (the caller's TM_ARG_BYTES word)
; in a 3-byte TMSG_SEG entry, the offset of the message's text (after its unread byte); the
; table is read from TMSG_SEG's offset 0, so TMSG_SEG_START must stay first in it
TMSG_TEXT_OFS	equ	1
; TRACE_MESSAGE: message n (TM_NUMBER; its text through the table in TMSG_SEG) printed on standard
; output after "System: " (DOS functions 9 and 2; not the trace file), its %x, %d and %s taking the
; arguments pushed before it (%s a far pointer), then CR LF. Far call; registers kept. A minor bug:
; a '$' inside a %s argument is replaced by 0 for good (*1).
TRACE_MESSAGE:	push	bp
	mov	bp, sp
	push	ax
	push	bx
	push	cx
	push	dx
	push	si
	push	ds
	mov	ax, word ptr [bp+TMF_NUMBER]
	dec	ax
	mov	cx, 3
	mul	cx
	mov	bx, ax
	mov	ax, seg TMSG_SEG_START
	mov	ds, ax
	mov	bx, word ptr [bx+TMSG_TEXT_OFS]
	mov	ax, seg TMSG_TEXT_SEG_START
	mov	ds, ax
	mov	si, word ptr [bp+TMF_ARG_BYTES]
	add	si, TMF_ARG_BYTES	; BP+SI: the first argument pushed (the highest)
	push	cx
	push	dx
	mov	dx, offset MSG_SYSTEM
	call	PRINT_STRING
	pop	dx
	pop	cx
@@1:	mov	dl, byte ptr [bx]
	or	dl, dl
	je	@@8
	cmp	dl, 25h
	jne	@@7
	inc	bx
	mov	dl, byte ptr [bx]
	cmp	dl, 78h
	jne	@@2
	mov	ax, word ptr [bp+si]
	sub	si, 2
	push	cx
	mov	cx, ax
	call	PRINT_HEX_WORD
	pop	cx
	jmp	@@6
@@2:	cmp	dl, 64h
	jne	@@3
	mov	ax, word ptr [bp+si]
	sub	si, 2
	push	cx
	mov	cx, ax
	call	PRINT_DECIMAL
	pop	cx
	jmp	@@6
@@3:	cmp	dl, 73h
	jne	@@6
	push	ds
	lds	dx, dword ptr [bp+si-2]
	push	si
	mov	si, dx
@@4:	mov	al, byte ptr [si]
	or	al, al
	je	@@5
	cmp	al, 24h
	je	@@5
	inc	si
	jmp	@@4
@@5:	mov	byte ptr [si], 24h
	mov	ah, DOS_PRINT
	int	21h
	mov	byte ptr [si], 0	; (*1)
	pop	si
	sub	si, 4
	pop	ds
@@6:	inc	bx
	jmp	@@1
@@7:	mov	ah, DOS_PUTCHAR
	int	21h
	inc	bx
	jmp	@@1
@@8:	mov	ah, DOS_PUTCHAR
	mov	dl, 0Dh
	int	21h
	mov	ah, DOS_PUTCHAR
	mov	dl, 0Ah
	int	21h
	pop	ds
	pop	si
	pop	dx
	pop	cx
	pop	bx
	pop	ax
	pop	bp
	retf
	db	0
	dd	DRV_STRINGS_START

LTB_DESC	equ	-8	; the descriptor READ_DESCRIPTOR fills in (a DESCRIPTOR)
; SELECTOR_TO_LINEAR: AX:BX = the linear address of offset AX:BX in selector SI of task CX (the base
; from READ_DESCRIPTOR, no limit check); carry clear. ES is the communication area meanwhile.
SELECTOR_TO_LINEAR:	push	es
	push	si
	push	cx
	push	dx
	push	di
	push	bp
	mov	bp, sp
	sub	sp, 8
	mov	es, word ptr ds:[COMM_AREA_SEG]
	push	ax
	push	bx
	push	ds
	push	ax
	mov	ax, ss
	mov	ds, ax
	lea	bx, [bp+LTB_DESC]
	mov	ax, cx
	call	READ_DESCRIPTOR
	pop	ax
	pop	ds
	jb	@@1
	lea	si, [bp+LTB_DESC]
	mov	bx, word ptr ss:[si+D_BASE_LO]
	mov	al, byte ptr ss:[si+D_BASE_MID]
	mov	ah, byte ptr ss:[si+D_BASE_HI]
	pop	dx
	pop	cx
	add	bx, dx
	adc	ax, cx
	clc
	jmp	@@2
@@1:	pop	bx
	pop	bx
	stc
@@2:	mov	sp, bp
	pop	bp
	pop	di
	pop	dx
	pop	cx
	pop	si
	pop	es
	ret

; AX at entry: the task (TSS selector) whose LDT an LDT selector is read from (inferred)
MAPL_TASK	equ	-2
MAPL_LDT	equ	-4	; that task's LDT selector, read from its TSS (offset 2Ah, or 60h for a 386 TSS)
; READ_DESCRIPTOR: the descriptor of selector SI copied to DS:BX: a GDT selector's from the GDT
; (COMM_GDT_LINEAR), an LDT selector's from the LDT of task AX (the LDT selector read from its TSS
; at 2Ah, or 60h when COMM_TSS386). While COMM_MAP_LOCK is nonzero SI is a real-mode segment
; instead, and a descriptor is made for it (base SI*16, limit FFFFh, access F2h). Registers kept.
READ_DESCRIPTOR:	push	ax
	push	cx
	push	dx
	push	bx
	push	si
	push	di
	push	ds
	push	bp
	mov	bp, sp
	sub	sp, 4
	mov	word ptr [bp+MAPL_TASK], ax
	mov	di, bx
	cmp	word ptr es:[COMM_MAP_LOCK], 0
	je	@@1
	xor	ax, ax
	mov	bx, si
	mov	al, 4
	call	SHL_32
	mov	si, di
	mov	word ptr [si+D_BASE_LO], bx
	mov	byte ptr [si+D_BASE_MID], al
	mov	byte ptr [si+D_BASE_HI], ah
	mov	ax, 1
	xor	bx, bx
	push	cx
	push	ax
	push	bx
	sub	bx, 1
	sbb	ax, 0
	mov	word ptr [si], bx
	mov	cl, byte ptr [si+D_LIMIT_HI]
	and	cl, 0F0h
	and	al, 0Fh
	or	cl, al
	mov	byte ptr [si+D_LIMIT_HI], cl
	pop	bx
	pop	ax
	pop	cx
	push	cx
	mov	cl, 0
	and	cl, 1
	shl	cl, 1
	shl	cl, 1
	shl	cl, 1
	shl	cl, 1
	shl	cl, 1
	shl	cl, 1
	and	byte ptr [si+D_LIMIT_HI], 0BFh
	or	byte ptr [si+D_LIMIT_HI], cl
	pop	cx
	push	cx
	mov	cl, 0
	shl	cl, 1
	shl	cl, 1
	shl	cl, 1
	shl	cl, 1
	shl	cl, 1
	shl	cl, 1
	shl	cl, 1
	and	byte ptr [si+D_LIMIT_HI], 7Fh
	or	byte ptr [si+D_LIMIT_HI], cl
	pop	cx
	mov	byte ptr [si+D_ACCESS], 0F2h
	mov	ax, 0
	clc
	jmp	@@6
@@1:	mov	cx, si
	shr	cx, 1
	shr	cx, 1
	and	cx, 1
	cmp	cx, 0
	jne	@@2
	mov	bx, word ptr es:[COMM_GDT_LINEAR]
	mov	ax, word ptr es:[COMM_GDT_LINEAR+2]
	and	si, -8
	add	bx, si
	adc	ax, 0
	jmp	@@5
@@2:	push	ss
	lea	ax, [bp+MAPL_LDT]
	push	ax
	mov	ax, 2
	push	ax
	xor	ax, ax
	push	ax
	cmp	byte ptr es:[COMM_TSS386], 0
	je	@@3
	mov	ax, 60h
	jmp	@@4
@@3:	mov	ax, 2Ah
@@4:	push	ax
	push	word ptr [bp+MAPL_TASK]
	push	word ptr [bp+MAPL_TASK]
	call	far ptr SVC_READ_LINEAR
	add	sp, 0Eh
	push	ds
	push	di
	mov	ax, 8
	push	ax
	xor	ax, ax
	push	ax
	mov	ax, si
	and	ax, 0FFF8h
	push	ax
	push	word ptr [bp+MAPL_LDT]
	push	word ptr [bp+MAPL_TASK]
	call	far ptr SVC_READ_LINEAR
	add	sp, 0Eh
	jmp	@@6
@@5:	push	es
	mov	dx, ds
	mov	es, dx
	mov	cx, 8
	call	COPY_FROM_LINEAR
	pop	es
	clc
	mov	ax, 0
@@6:	mov	sp, bp
	pop	bp
	pop	ds
	pop	di
	pop	si
	pop	bx
	pop	dx
	pop	cx
	pop	ax
	ret

; READ_TASK_MEMORY, WRITE_TASK_MEMORY: CX bytes copied from offset AX:BX of selector SI in task DX
; to ES:DI, or from ES:DI to it (SELECTOR_TO_LINEAR, then COPY_FROM_LINEAR or COPY_TO_LINEAR); AX =
; 0.
READ_TASK_MEMORY:	push	ds
	push	bx
	push	dx
	push	ax
	mov	ax, seg DRV_DATA_START
	mov	ds, ax
	pop	ax
	push	cx
	mov	cx, dx
	call	SELECTOR_TO_LINEAR
	pop	cx
	jae	@@1
	pop	dx
	pop	bx
	pop	ds
	ret
@@1:	call	COPY_FROM_LINEAR
	mov	ax, 0
	pop	dx
	pop	bx
	pop	ds
	ret
; WRITE_TASK_MEMORY: the writing half: CX bytes from ES:DI to offset AX:BX of selector SI in task
; DX.
WRITE_TASK_MEMORY:	push	ds
	push	bx
	push	cx
	push	dx
	push	ax
	mov	ax, seg DRV_DATA_START
	mov	ds, ax
	pop	ax
	push	cx
	mov	cx, dx
	call	SELECTOR_TO_LINEAR
	pop	cx
	jae	@@1
	pop	dx
	pop	cx
	pop	bx
	pop	ds
	ret
@@1:	call	COPY_TO_LINEAR
	mov	ax, 0
	pop	dx
	pop	cx
	pop	bx
	pop	ds
	ret
	db	0Ch dup (0)

; SEND_TASK_REQUEST: request KRQ_RUN_TASK (the kernel's KSERVE_RUN_TASK) with function BX sent (2,
; 4, 5, 6, 9): a packet from SELECT_PACKET (AL 1), queued by QUEUE_PACKET, which switches to the
; kernel (CALL_PROTECTED). It does not wait for the answer.
SEND_TASK_REQUEST:	push	ax
	push	di
	mov	al, PF_REQUEST
	call	SELECT_PACKET
	mov	word ptr es:[di+PK_REQUEST], KRQ_RUN_TASK
	mov	word ptr es:[di+PK_FUNCTION], bx
	call	QUEUE_PACKET
	pop	di
	pop	ax
	ret

; ENTER_PROTECTED, CALL_PROTECTED, PROTECTED_RETURN: the switches to the kernel. Each saves the
; registers and COMM_DRIVER_SS:SP, enables A20 and pushes an iret frame to the code after
; PROTECTED_RETURN's jump, where MACHINE_INIT's return path comes back. ENTER_PROTECTED,
; used once, starts the kernel at its entry (PROTECTED_START, or VCPI_START_KERNEL under VCPI), after
; patching PROTECTED_RETURN's jump with COMM_KERNEL_ENTRY.
ENTER_PROTECTED:	mov	ax, word ptr es:[COMM_KERNEL_ENTRY]
	mov	word ptr cs:PROTECTED_RETURN+1, ax
	pusha
	push	ds
	push	es
	cli
	call	A20_ENABLE
	push	word ptr es:[COMM_DRIVER_SS]
	push	word ptr es:[COMM_DRIVER_SP]
	pushf
	push	cs
	push	offset PROTECTED_RESUME
	mov	word ptr es:[COMM_DRIVER_SS], ss
	mov	word ptr es:[COMM_DRIVER_SP], sp
	cmp	word ptr es:[VCPI_ENTRY_SELECTOR], 0
	je	@@1
	jmp	far ptr VCPI_START_KERNEL
; to PROTECTED_START (DRV_PM_CODE): TASM 2.51 refuses a near jump to another segment ("Near jump or
; call to different CS"); it works because DRV_PM_CODE lies in DRV_CODE's 64K frame, and breaks if
; DRV_CODE grows or DRV_PM_CODE moves
@@1:	jmp	near ptr $+65Ah
; CALL_PROTECTED: a switch back into the running kernel at COMM_KERNEL_ENTRY (its re-entry path):
; A20 enabled unless under VCPI, the real-mode MSW kept in COMM_REAL_MSW; under VCPI through
; VCPI_REENTER_KERNEL, otherwise the GDT and IDT loaded, PE and MP set, and PROTECTED_RETURN's jump.
CALL_PROTECTED:	pusha
	push	ds
	push	es
	cli
	cmp	word ptr es:[VCPI_ENTRY_SELECTOR], 0
	jne	@@1
	call	A20_ENABLE
@@1:	push	word ptr es:[COMM_DRIVER_SS]
	push	word ptr es:[COMM_DRIVER_SP]
	pushf
	push	cs
	push	offset PROTECTED_RESUME
	mov	word ptr es:[COMM_DRIVER_SS], ss
	mov	word ptr es:[COMM_DRIVER_SP], sp
	smsw	ax
	mov	word ptr es:[COMM_REAL_MSW], ax
	cmp	word ptr es:[VCPI_ENTRY_SELECTOR], 0
	je	@@2
	call	VCPI_REENTER_KERNEL
@@2:	mov	ds, word ptr es:[COMM_GDT_SEG]
	test	word ptr cs:A20_STATE+1, 60h
	je	@@3
	mov	al, 30h
	out	20h, al
@@3:	lgdt	fword ptr ds:[GDT_ALIAS_DESC]
	lidt	fword ptr ds:[IDT_ALIAS_DESC]
	smsw	ax
	or	ax, 3
	lmsw	ax
; PROTECTED_RETURN: the far jump to 20h:COMM_KERNEL_ENTRY (patched by ENTER_PROTECTED); after it
;, where the driver comes back from protected mode, the saved COMM_DRIVER_SS:SP and the
; registers are restored.
PROTECTED_RETURN:	jmp	far ptr PROTECTED_CODE_SELECTOR
	db	90h
PROTECTED_RESUME	equ	$
	pop	word ptr es:[COMM_DRIVER_SP]
	pop	word ptr es:[COMM_DRIVER_SS]
	pop	es
	pop	ds
	popa
	ret

VSW_CR3	equ	0	; the VCPI mode switch structure built on the stack: CR3
VSW_GDTR	equ	4	; linear address of the GDTR image (DRV_PM_CODE:40Ah)
VSW_IDTR	equ	8	; linear address of the IDTR image (DRV_PM_CODE:410h)
VSW_LDTR	equ	0Ch	; the LDT selector (0)
VSW_TR	equ	0Eh	; the task register (COMM_KERNEL_TSS, or 140h)
VSW_EIP	equ	10h	; the protected-mode entry, a dword (COMM_KERNEL_ENTRY)
VSW_CS	equ	14h	; and its selector (20h)
; VCPI_REENTER_KERNEL: CALL_PROTECTED's switch under VCPI: the EMS frame's page table entries
; refreshed first if INT67_HOOK saw a mapping call (SYNC_FRAME_PAGE_TABLE), the DE0Ch structure
; built on the stack (VSW_*) and INT 67h DE0Ch, into the kernel at 20h:COMM_KERNEL_ENTRY. It does
; not return.
VCPI_REENTER_KERNEL:	sub	sp, 16h
	mov	bp, sp
	mov	ax, seg DRV_DATA_START
	mov	ds, ax
	xor	dl, dl
	xchg	byte ptr cs:DRIVER_HEADER+4, dl
	cmp	dl, 0
	je	@@1
	call	SYNC_FRAME_PAGE_TABLE
@@1:	.386p
	mov	eax, dword ptr ds:[VCPI_CR3]
	.286p
	.386p
	mov	dword ptr [bp+VSW_CR3], eax
	.286p
	.386p
	xor	ebx, ebx
	.286p
	mov	bx, DRV_PM_CODE
	.386p
	shl	ebx, 4
	.286p
	.386p
	xor	eax, eax
	.286p
	mov	ax, offset MD_GDTR
	.386p
	add	ebx, eax
	.286p
	.386p
	mov	dword ptr [bp+VSW_GDTR], ebx
	.286p
	.386p
	xor	ebx, ebx
	.286p
	mov	bx, DRV_PM_CODE
	.386p
	shl	ebx, 4
	.286p
	.386p
	xor	eax, eax
	.286p
	mov	ax, offset MD_IDTR
	.386p
	add	ebx, eax
	.286p
	.386p
	mov	dword ptr [bp+VSW_IDTR], ebx
	.286p
	mov	word ptr [bp+VSW_LDTR], 0
	mov	ax, word ptr es:[COMM_KERNEL_TSS]
	cmp	ax, 0
	jne	@@2
	push	ds
	mov	ax, seg DRV_GDT_START
	mov	ds, ax
	mov	ax, 140h
	mov	bx, ax
	and	byte ptr [bx+D_ACCESS], 0FDh	; the TSS's busy bit cleared
	pop	ds
@@2:	mov	word ptr [bp+VSW_TR], ax
	xor	ax, ax
	mov	bx, word ptr es:[COMM_KERNEL_ENTRY]
	mov	word ptr [bp+VSW_EIP], bx
	mov	word ptr [bp+VSW_EIP+2], ax
	mov	ax, 20h
	mov	word ptr [bp+VSW_CS], ax
	.386p
	xor	esi, esi
	.286p
	push	bp
	.386p
	xor	ebp, ebp
	.286p
	pop	bp
	mov	si, ss
	.386p
	shl	esi, 4
	.286p
	.386p
	add	esi, ebp
	.286p
	mov	ax, VCPI_SWITCH_MODE
	int	67h

; A20_METHODS, A20_STATE, A20_KBC_STATE, A20_PORT_STATE: the A20 methods for enabling and
; disabling, and the states found.
A20_METHODS	db	0, 0
	db	0, 0
A20_STATE	db	0Ch dup (0)
A20_KBC_STATE	db	0, 0
A20_PORT_STATE	db	0, 0

; A20_INIT, A20_TEST, A20_SET_FLAG, A20_RESTORE, A20_ENABLE, A20_DISABLE, KBC_WRITE_OUTPUT_PORT,
; KBC_WAIT: the A20 line, by the methods of the machine record (1, 2 keyboard controller output
; port; 3 port 92h; 4 port F2h; 5 XMS; 6 keyboard controller commands B9h/B1h, A9h, AEh; 7 none),
; tested by the wrap of 0000:0020 onto FFFF:0030.
; A20_INIT: the first 16 bytes of the parameter block's machine record (DS:A3h) copied to
; A20_METHODS and A20_STATE (both methods 7 under VCPI), whether A20 is on noted (A20_SET_FLAG),
; and with MR_FLAGS 10h the XMS driver's entry fetched (INT 2Fh 4310h) into A20_KBC_STATE (a far
; pointer, with A20_PORT_STATE). SI and DI are not kept.
A20_INIT:	push	ax
	push	es
	push	bx
	push	cx
	mov	cx, 10h
	mov	si, offset PARAM_BLOCK
	add	si, 2
	push	es
	push	cs
	pop	es
	mov	di, offset A20_METHODS
	cld
	rep movsb
	mov	es, word ptr ds:[COMM_AREA_SEG]
	cmp	word ptr es:[VCPI_ENTRY_SELECTOR], 0
	je	@@1
	mov	byte ptr cs:A20_METHODS, 7
	mov	byte ptr cs:A20_METHODS+1, 7
@@1:	pop	es
	call	A20_SET_FLAG
	test	word ptr cs:A20_STATE+1, 10h
	je	@@2
	mov	ax, 4310h
	int	2Fh
	mov	word ptr cs:A20_KBC_STATE, bx
	mov	word ptr cs:A20_PORT_STATE, es
@@2:	pop	cx
	pop	bx
	pop	es
	pop	ax
	ret
; A20_TEST_LOW, A20_TEST_HIGH: the two far addresses A20_TEST compares, 0000:0020 and FFFF:0030,
; the same byte when the A20 line is off.
A20_TEST_LOW	dw	20h, 0
A20_TEST_HIGH	dw	30h, 0FFFFh
; A20_TEST: carry when the A20 line is on (A20_TEST_LOW and A20_TEST_HIGH differ); clear when they
; read the same memory (A20 off; also when only their fourth words differ, as jcxz sees CX 0).
A20_TEST:	push	ds
	push	es
	push	cx
	push	si
	push	di
	lds	si, dword ptr cs:A20_TEST_LOW
	les	di, dword ptr cs:A20_TEST_HIGH
	mov	cx, 4
	cld
	repe cmpsw
	jcxz	@@1
	stc
	jmp	short @@2
@@1:	clc
@@2:	pop	di
	pop	si
	pop	cx
	pop	es
	pop	ds
	ret

; A20_WAS_ON: 1 when A20 was already enabled.
A20_WAS_ON	db	0
; A20_SET_FLAG: A20_WAS_ON = whether A20 was on at start.
A20_SET_FLAG:	call	A20_TEST
	jae	@@1
	mov	byte ptr cs:A20_WAS_ON, 1
	jmp	@@2
@@1:	mov	byte ptr cs:A20_WAS_ON, 0
@@2:	ret
; A20_RESTORE: A20 set back to what A20_SET_FLAG found.
A20_RESTORE:	cmp	byte ptr cs:A20_WAS_ON, 0
	jne	@@1
	call	A20_DISABLE
	jmp	@@2
@@1:	call	A20_ENABLE
@@2:	ret
; A20_ENABLE: A20 switched on, by the method A20_INIT chose (A20_METHODS), and tested.
A20_ENABLE:	push	ax
	push	bx
	push	cx
	push	dx
	call	A20_TEST
	jae	@@1
	jmp	@@15
@@1:	mov	al, byte ptr cs:A20_METHODS
	cmp	al, 2
	jne	@@2
	mov	al, 0
	mov	ah, 0DFh
	call	KBC_WRITE_OUTPUT_PORT
	jmp	@@12
@@2:	cmp	al, 1
	jne	@@3
	mov	al, 1
	mov	ah, 0DFh
	call	KBC_WRITE_OUTPUT_PORT
	jmp	@@12
@@3:	cmp	al, 3
	jne	@@7
	in	al, 92h
	jmp	short @@4
@@4:	jmp	short @@5
@@5:	jmp	short @@6
@@6:	or	al, 2
	out	92h, al
	jmp	@@12
@@7:	cmp	al, 4
	jne	@@8
	mov	al, 0
	out	0F2h, al
	jmp	@@12
@@8:	cmp	al, 5
	jne	@@9
	mov	ah, 4
	call	dword ptr cs:A20_KBC_STATE
	mov	ah, 3
	call	dword ptr cs:A20_KBC_STATE
	cmp	ax, 1
	je	@@15
	jmp	@@16
	jmp	@@12
@@9:	cmp	al, 6
	jne	@@10
	call	KBC_WAIT
	mov	al, 0B9h
	out	64h, al
	call	KBC_WAIT
	mov	al, 0A9h
	out	64h, al
	call	KBC_WAIT
	mov	al, 0AEh
	out	64h, al
	call	KBC_WAIT
	jmp	@@12
@@10:	cmp	al, 7
	jne	@@11
	jmp	@@15
	jmp	@@12
@@11:	push	dx
	mov	dx, offset MSG_A20_ENABLE_UNKNOWN
	call	PRINT_STRING
	pop	dx
	mov	al, 1
	mov	ah, DOS_EXIT
	int	21h
@@12:	xor	bx, bx
@@13:	call	A20_TEST
	jb	@@15
	dec	bx
	cmp	bx, 0
	jne	@@14
	jmp	@@16
	jmp	@@15
@@14:	jmp	@@13
@@15:	pop	dx
	pop	cx
	pop	bx
	pop	ax
	ret
@@16:	sub	sp, 4
	push	bp
	mov	bp, sp
	mov	word ptr [bp+TM_ARG_BYTES], 0
	mov	word ptr [bp+TM_NUMBER], TM_NO_A20
	pop	bp
	nosmart
	call	far ptr TRACE_MESSAGE
	smart
	add	sp, 4
	mov	al, 1
	mov	ah, DOS_EXIT
	int	21h
; A20_DISABLE: A20 switched off by the disable method (A20_METHODS+1; 4 and 7 do nothing), then up
; to 65536 tests for it to go off, without an error if it does not.
A20_DISABLE:	push	ax
	push	bx
	push	cx
	push	dx
	mov	al, byte ptr cs:A20_METHODS+1
	cmp	al, 2
	jne	@@1
	mov	al, 0
	mov	ah, 0DDh
	call	KBC_WRITE_OUTPUT_PORT
	jmp	@@12
@@1:	cmp	al, 1
	jne	@@2
	mov	al, 1
	mov	ah, 0DDh
	call	KBC_WRITE_OUTPUT_PORT
	jmp	@@12
@@2:	cmp	al, 3
	jne	@@6
	in	al, 92h
	jmp	short @@3
@@3:	jmp	short @@4
@@4:	jmp	short @@5
@@5:	and	al, 0FDh
	out	92h, al
	jmp	@@12
@@6:	cmp	al, 4
	jne	@@7
	jmp	@@12
@@7:	cmp	al, 5
	jne	@@9
	mov	ah, 4
	call	dword ptr cs:A20_KBC_STATE
	cmp	bl, 80h
	jb	@@8
	jmp	@@15
@@8:	jmp	@@12
@@9:	cmp	al, 6
	jne	@@10
	call	KBC_WAIT
	mov	al, 0B1h
	out	64h, al
	call	KBC_WAIT
	mov	al, 0A9h
	out	64h, al
	call	KBC_WAIT
	mov	al, 0AEh
	out	64h, al
	call	KBC_WAIT
	jmp	@@12
@@10:	cmp	al, 7
	jne	@@11
	jmp	@@15
	jmp	@@12
@@11:	push	dx
	mov	dx, offset MSG_A20_DISABLE_UNKNOWN
	call	PRINT_STRING
	pop	dx
	mov	al, 1
	mov	ah, DOS_EXIT
	int	21h
@@12:	xor	bx, bx
@@13:	call	A20_TEST
	jae	@@15
	dec	bx
	cmp	bx, 0
	jne	@@14
	jmp	@@15
	jmp	@@15
@@14:	jmp	@@13
@@15:	pop	dx
	pop	cx
	pop	bx
	pop	ax
	ret
; KBC_WRITE_OUTPUT_PORT: AH written to the keyboard controller's output port (command D1h to port
; 64h, the byte to port 60h; DFh gates A20 on, DDh off), then with AL 1 an FFh command (a pulse);
; it stops at the first timeout of KBC_WAIT.
KBC_WRITE_OUTPUT_PORT:	push	ax
	push	bx
	mov	bx, ax
	call	KBC_WAIT
	jne	@@10
	jmp	short @@1
@@1:	jmp	short @@2
@@2:	jmp	short @@3
@@3:	jmp	short @@4
@@4:	jmp	short @@5
@@5:	jmp	short @@6
@@6:	mov	al, 0D1h
	out	64h, al
	call	KBC_WAIT
	jne	@@10
	jmp	short @@7
@@7:	jmp	short @@8
@@8:	jmp	short @@9
@@9:	mov	al, ah
	out	60h, al
	call	KBC_WAIT
	jne	@@10
	cmp	bl, 1
	jne	@@10
	mov	al, 0FFh
	out	64h, al
	call	KBC_WAIT
@@10:	pop	bx
	pop	ax
	ret
; KBC_WAIT: waits (10000 tries) for the keyboard controller's input buffer to empty; ZF set when it
; did.
KBC_WAIT:	push	cx
	mov	cx, 2710h
@@1:	in	al, 64h
	test	al, 2
	loopne	@@1
	pop	cx
	ret
DRV_CODE	ends

DRV_PM_CODE	segment para public 'CODE'
	assume	cs:DRV_PM_CODE

; SHL_32_C, SHR_32_C: AX:BX shifted by CL.
SHL_32_C:	push	dx
	mov	ch, cl
	shl	ax, cl
	mov	dx, bx
	shl	bx, cl
	mov	cl, 10h
	sub	cl, ch
	shr	dx, cl
	or	ax, dx
	pop	dx
	ret
; SHR_32_C: AX:BX shifted right by CL.
SHR_32_C:	push	dx
	mov	ch, cl
	shr	bx, cl
	mov	dx, ax
	shr	ax, cl
	mov	cl, 10h
	sub	cl, ch
	shl	dx, cl
	or	bx, dx
	pop	dx
	ret

; DESCRIPTOR_TEMPLATE: not a descriptor template: the first 18 bytes of the kernel's code, its start
; table (KERNEL_SELECTORS: the paragraphs of KIDT, KDATA, KSTUBS, KCODE, KCODE, KBSS at +4 to +14,
; the re-entry offset at +16), copied by M2 (DRIVER_INIT (*4)); its first dword is replaced by the
; pool base (PM_POOL_BASE, 0 unless the kernel is loaded high). SET_COMM_ADDRESSES reads it.
DESCRIPTOR_TEMPLATE	db	12h dup (0)

; SET_COMM_ADDRESSES: the communication area's addresses set: the segments of the communication
; area, KSTACK_SEG, this code, PM_STACK_SEG and DRV_GDT, the GDT's linear address, the paragraphs
; of the kernel's IDT, data, stubs, code and end (its start table's segment words, moved by the
; pool base when the kernel is loaded high), and COMM_KERNEL_ENTRY from the table's word at +16. No
; descriptor is written (DESCRIPTORS_INIT does that).
SET_COMM_ADDRESSES:	push	ax
	push	bx
	push	si
	push	di
	push	ds
	xor	ax, ax
	mov	bx, es
	mov	word ptr es:[COMM_SELF_SEG], bx
	mov	word ptr es:[COMM_SELF_SEG+2], ax
	mov	bx, seg KSTACK_SEG_START
	mov	word ptr es:[COMM_KSTACK_SEG], bx
	mov	word ptr es:[COMM_KSTACK_SEG+2], ax
	mov	bx, seg SHL_32_C
	mov	word ptr es:[COMM_DRIVER_CODE_SEG], bx
	mov	word ptr es:[COMM_DRIVER_CODE_SEG+2], ax
	mov	bx, seg PM_STACK_SEG_START
	mov	word ptr es:[COMM_PM_STACK_SEG], bx
	mov	word ptr es:[COMM_PM_STACK_SEG+2], ax
	mov	bx, seg DRV_GDT_START
	mov	word ptr es:[COMM_GDT_SEG], bx
	mov	word ptr es:[COMM_GDT_SEG+2], ax
	push	cx
	mov	cl, 4
	call	SHL_32_C
	pop	cx
	mov	word ptr es:[COMM_GDT_LINEAR], bx
	mov	word ptr es:[COMM_GDT_LINEAR+2], ax
	xor	ax, ax
	mov	bx, word ptr ds:[PARAM_KERNEL_SEG]
	push	cx
	mov	cl, 4
	call	SHL_32_C
	pop	cx
	push	ax
	push	bx
	mov	bx, word ptr cs:DESCRIPTOR_TEMPLATE
	mov	ax, word ptr cs:DESCRIPTOR_TEMPLATE+2
	cmp	ax, 0
	jne	@@1
	cmp	bx, 0
	jne	@@1
	add	sp, 4
	jmp	short @@2
@@1:	pop	dx
	pop	cx
	sub	bx, dx
	sbb	ax, cx
	push	cx
	mov	cl, 4
	call	SHR_32_C
	pop	cx
@@2:	push	ax
	push	bx
	add	bx, word ptr cs:DESCRIPTOR_TEMPLATE+4
	adc	ax, 0
	mov	word ptr es:[COMM_IDT_BASE], bx
	mov	word ptr es:[COMM_IDT_BASE+2], ax
	pop	bx
	pop	ax
	push	ax
	push	bx
	add	bx, word ptr cs:DESCRIPTOR_TEMPLATE+6
	adc	ax, 0
	mov	word ptr es:[COMM_KDATA_BASE], bx
	mov	word ptr es:[COMM_KDATA_BASE+2], ax
	pop	bx
	pop	ax
	push	ax
	push	bx
	add	bx, word ptr cs:DESCRIPTOR_TEMPLATE+8
	adc	ax, 0
	mov	word ptr es:[COMM_KSTUB_BASE], bx
	mov	word ptr es:[COMM_KSTUB_BASE+2], ax
	pop	bx
	pop	ax
	push	ax
	push	bx
	add	bx, word ptr cs:DESCRIPTOR_TEMPLATE+12
	adc	ax, 0
	mov	word ptr es:[COMM_KCODE_BASE], bx
	mov	word ptr es:[COMM_KCODE_BASE+2], ax
	pop	bx
	pop	ax
	push	ax
	push	bx
	add	bx, word ptr cs:DESCRIPTOR_TEMPLATE+14
	adc	ax, 0
	mov	word ptr es:[COMM_KCODE_END], bx
	mov	word ptr es:[COMM_KCODE_END+2], ax
	pop	bx
	pop	ax
	add	bx, word ptr cs:DESCRIPTOR_TEMPLATE+10
	adc	ax, 0
	mov	word ptr es:[COMM_KSTUB_END], bx
	mov	word ptr es:[COMM_KSTUB_END+2], ax
	mov	ax, word ptr cs:DESCRIPTOR_TEMPLATE+16
	mov	word ptr es:[COMM_KERNEL_ENTRY], ax
	pop	ds
	pop	di
	pop	si
	pop	bx
	pop	ax
	ret

; PROTECTED_START: ENTER_PROTECTED's switch (not under VCPI), still in real mode: registers cleared,
; 30h to port 20h when MR_FLAGS has 60h (meaning not known), the GDT and IDT loaded, the MSW saved
; in COMM_REAL_MSW, PE set, then PROTECTED_JUMP into the kernel's start.
PROTECTED_START:	xor	ax, ax
	xor	bx, bx
	xor	cx, cx
	xor	dx, dx
	xor	si, si
	xor	di, di
	xor	bp, bp
	mov	ax, seg SHL_32_C
	mov	ds, ax
	test	word ptr ds:[MD_MACHINE+MR_FLAGS], 60h
	je	@@1
	mov	al, 30h
	out	20h, al
@@1:	mov	ds, word ptr es:[COMM_GDT_SEG]
	mov	bx, 8
	lgdt	fword ptr [bx]
	mov	bx, 60h
	lidt	fword ptr [bx]
	smsw	ax
	mov	word ptr es:[COMM_REAL_MSW], ax
	or	ax, 1
	lmsw	ax

; PROTECTED_JUMP: a far jump patched with the kernel's entry.
PROTECTED_JUMP:	jmp	far ptr PROTECTED_CODE_SELECTOR

; DESCRIPTORS_INIT: SET_COMM_ADDRESSES, then the bases and limits written of the driver's
; descriptors (8, 10h, 20h, 28h, 38h, 48h, 58h, 60h, 68h, 80h, 88h, 90h, A0h, D0h, D8h, 100h to
; 120h; granularity cleared), and the GDTR and IDTR images at MACHINE_DATA and MD_IDTR that
; the VCPI switches use.
DESCRIPTORS_INIT:	call	SET_COMM_ADDRESSES
	call	@@2
	ret
@@1:	push	cx
	mov	cl, 4
	call	SHL_32_C
	pop	cx
	mov	word ptr [si+D_BASE_LO], bx
	mov	byte ptr [si+D_BASE_MID], al
	mov	byte ptr [si+D_BASE_HI], ah
	mov	ax, cx
	mov	bx, dx
	push	cx
	push	ax
	push	bx
	sub	bx, 1
	sbb	ax, 0
	mov	word ptr [si+D_LIMIT], bx
	mov	cl, byte ptr [si+D_LIMIT_HI]
	and	cl, 0F0h
	and	al, 0Fh
	or	cl, al
	mov	byte ptr [si+D_LIMIT_HI], cl
	pop	bx
	pop	ax
	pop	cx
	push	cx
	mov	cl, 0
	shl	cl, 7
	and	byte ptr [si+D_LIMIT_HI], 7Fh
	or	byte ptr [si+D_LIMIT_HI], cl
	pop	cx
	ret
@@2:	push	ds
	push	si
	push	ax
	push	bx
	push	cx
	push	dx
	push	di
	mov	bx, word ptr es:[COMM_GDT_SEG]
	mov	ax, word ptr es:[COMM_GDT_SEG+2]
	mov	ds, bx
	mov	si, 8
	mov	bx, word ptr es:[COMM_GDT_SEG]
	mov	ax, word ptr es:[COMM_GDT_SEG+2]
	mov	dx, 400h
	xor	cx, cx
	call	@@1
	mov	si, 60h
	mov	bx, word ptr es:[COMM_IDT_BASE]
	mov	ax, word ptr es:[COMM_IDT_BASE+2]
	mov	dx, 800h
	xor	cx, cx
	call	@@1
	mov	si, 0D0h
	mov	bx, word ptr es:[COMM_GDT_SEG]
	mov	ax, word ptr es:[COMM_GDT_SEG+2]
	mov	dx, 400h
	xor	cx, cx
	call	@@1
	mov	si, 0D8h
	mov	bx, word ptr es:[COMM_IDT_BASE]
	mov	ax, word ptr es:[COMM_IDT_BASE+2]
	mov	dx, 800h
	xor	cx, cx
	call	@@1
	mov	si, 20h
	mov	bx, word ptr es:[COMM_KCODE_BASE]
	mov	ax, word ptr es:[COMM_KCODE_BASE+2]
	mov	dx, 0
	mov	cx, 1
	call	@@1
	mov	bx, word ptr es:[COMM_KCODE_END]
	mov	ax, word ptr es:[COMM_KCODE_END+2]
	sub	bx, word ptr es:[COMM_KCODE_BASE]
	sbb	ax, word ptr es:[COMM_KCODE_BASE+2]
	push	cx
	mov	cl, 4
	call	SHL_32_C
	pop	cx
	mov	di, bx
	mov	si, 48h
	mov	bx, word ptr es:[COMM_KCODE_BASE]
	mov	ax, word ptr es:[COMM_KCODE_BASE+2]
	mov	dx, di
	xor	cx, cx
	call	@@1
	mov	si, 88h
	mov	bx, word ptr es:[COMM_KCODE_BASE]
	mov	ax, word ptr es:[COMM_KCODE_BASE+2]
	mov	dx, di
	xor	cx, cx
	call	@@1
	mov	si, 0A0h
	mov	bx, word ptr es:[COMM_KCODE_BASE]
	mov	ax, word ptr es:[COMM_KCODE_BASE+2]
	mov	dx, di
	xor	cx, cx
	call	@@1
	mov	si, 80h
	mov	bx, word ptr es:[COMM_KCODE_BASE]
	mov	ax, word ptr es:[COMM_KCODE_BASE+2]
	mov	dx, 0
	mov	cx, 1
	call	@@1
	mov	si, 90h
	mov	bx, word ptr es:[COMM_KSTACK_SEG]
	mov	ax, word ptr es:[COMM_KSTACK_SEG+2]
	mov	dx, 0
	mov	cx, 1
	call	@@1
	mov	si, 68h
	mov	bx, word ptr es:[COMM_PM_STACK_SEG]
	mov	ax, word ptr es:[COMM_PM_STACK_SEG+2]
	mov	dx, 0
	mov	cx, 1
	call	@@1
	mov	bx, word ptr es:[COMM_KSTUB_BASE]
	mov	ax, word ptr es:[COMM_KSTUB_BASE+2]
	sub	bx, word ptr es:[COMM_KDATA_BASE]
	sbb	ax, word ptr es:[COMM_KDATA_BASE+2]
	push	cx
	mov	cl, 4
	call	SHL_32_C
	pop	cx
	mov	di, bx
	mov	si, 38h
	mov	bx, word ptr es:[COMM_KDATA_BASE]
	mov	ax, word ptr es:[COMM_KDATA_BASE+2]
	mov	dx, di
	xor	cx, cx
	call	@@1
	mov	si, 28h
	mov	bx, word ptr es:[COMM_SELF_SEG]
	mov	ax, word ptr es:[COMM_SELF_SEG+2]
	mov	dx, COMM_SEG_SIZE
	xor	cx, cx
	call	@@1
	mov	si, 10h
	mov	bx, word ptr es:[COMM_SELF_SEG]
	mov	ax, word ptr es:[COMM_SELF_SEG+2]
	mov	dx, 0
	mov	cx, 1
	call	@@1
	mov	bx, word ptr es:[COMM_KSTUB_END]
	mov	ax, word ptr es:[COMM_KSTUB_END+2]
	sub	bx, word ptr es:[COMM_KSTUB_BASE]
	sbb	ax, word ptr es:[COMM_KSTUB_BASE+2]
	push	cx
	mov	cl, 4
	call	SHL_32_C
	pop	cx
	mov	di, bx
	mov	si, 100h
	mov	bx, word ptr es:[COMM_KSTUB_BASE]
	mov	ax, word ptr es:[COMM_KSTUB_BASE+2]
	mov	dx, di
	xor	cx, cx
	call	@@1
	mov	si, 108h
	mov	bx, word ptr es:[COMM_KSTUB_BASE]
	mov	ax, word ptr es:[COMM_KSTUB_BASE+2]
	mov	dx, di
	xor	cx, cx
	call	@@1
	mov	si, 110h
	mov	bx, word ptr es:[COMM_KSTUB_BASE]
	mov	ax, word ptr es:[COMM_KSTUB_BASE+2]
	mov	dx, di
	xor	cx, cx
	call	@@1
	mov	si, 58h
	mov	bx, word ptr es:[COMM_KSTUB_BASE]
	mov	ax, word ptr es:[COMM_KSTUB_BASE+2]
	mov	dx, di
	xor	cx, cx
	call	@@1
	mov	si, 118h
	mov	bx, word ptr es:[COMM_DRIVER_CODE_SEG]
	mov	ax, word ptr es:[COMM_DRIVER_CODE_SEG+2]
	mov	dx, 0
	mov	cx, 1
	call	@@1
	mov	si, 120h
	mov	bx, word ptr es:[COMM_DRIVER_CODE_SEG]
	mov	ax, word ptr es:[COMM_DRIVER_CODE_SEG+2]
	mov	dx, 0
	mov	cx, 1
	call	@@1
	mov	word ptr cs:MD_GDTR, 3FFh
	mov	bx, word ptr es:[COMM_GDT_SEG]	; (*1)
	mov	ax, word ptr es:[COMM_GDT_SEG+2]
	push	cx
	mov	cl, 4
	call	SHL_32_C
	pop	cx
	mov	word ptr cs:MD_GDTR+2, bx
	mov	word ptr cs:MD_GDTR+4, ax
	mov	word ptr cs:MD_IDTR, 7FFh
	mov	bx, word ptr es:[COMM_IDT_BASE]
	mov	ax, word ptr es:[COMM_IDT_BASE+2]
	push	cx
	mov	cl, 4
	call	SHL_32_C
	pop	cx
	mov	word ptr cs:MD_IDTR+2, bx
	mov	word ptr cs:MD_IDTR+4, ax
	pop	di
	pop	dx
	pop	cx
	pop	bx
	pop	ax
	pop	si
	pop	ds
	ret

; MACHINE_DATA: what MACHINE_INIT and the ways back from protected mode keep in the code segment.
MD_GDTR	dw	0, 0, 0	; what LGDT loads: limit, base (24 bits)
MD_IDTR	dw	0, 0, 0	; and LIDT, for the kernel
MD_REAL_IDTR	dw	0FFFFh, 0, 0	; and LIDT, for real mode (LOAD_REAL_IDT)
	db	4 dup (0)
MD_EMPTY_IDTR	db	6 dup (0)	; an IDT of no entries: the next interrupt then resets the processor
	db	4 dup (0)
MD_MACHINE	db	10h dup (0)	; the MACHINE_RECORD
MD_COMM_SEG	dw	0	; the communication area's segment
MD_RESET_SP	dw	0	; SP kept across the reset
MD_SAVED_INT_FF_SEG	dw	0	; the INT FFh vector's segment, which the reset uses
MD_RESET_CODE_0	dw	0	; three words of the BIOS reset code, kept while they are patched
MD_RESET_CODE_2	dw	0
MD_RESET_CODE_4	dw	0
MD_SAVED_IRQ_MASKS	dw	0	; both interrupt controllers' masks (SAVE_IRQ_MASKS)

; a far jump instruction (EAh, then the target's offset and segment): the offset
FJ_OFFSET	equ	1
FJ_SEGMENT	equ	3	; its segment

; MACHINE_INIT: the machine record (16 bytes from DS:SI+2) copied to MD_MACHINE and the
; communication area's segment BX kept at MD_COMM_SEG, COMM_DRIVER_PM_ENTRY set to DRIVER_PM_RETURN
; (47Dh), PROTECTED_JUMP patched with the kernel's entry (PARAM_KERNEL_IP), then DESCRIPTORS_INIT.
; After its retf, DRIVER_PM_RETURN is the return path the kernel jumps to (118h:47Dh): TR, LDTR and
; MSW saved, the real-mode MP and EM bits put back, protected mode left by the record's method
; (MR_WAY_BACK, @@2), the IRQ masks put back if MR_IRQ_MASKS asks, and an iret on the driver's saved
; stack.
MACHINE_INIT:	push	ax
	push	bx
	push	cx
	push	si
	push	di
	mov	cx, 10h
	add	si, 2
	push	es
	push	cs
	pop	es
	mov	di, offset MD_MACHINE
	cld
	rep movsb
	pop	es
	mov	word ptr cs:MD_COMM_SEG, bx
	mov	ax, offset DRIVER_PM_RETURN
	mov	word ptr es:[COMM_DRIVER_PM_ENTRY], ax
	mov	ax, word ptr ds:[PARAM_KERNEL_IP]
	mov	word ptr cs:PROTECTED_JUMP+1, ax
	mov	word ptr es:[COMM_KERNEL_ENTRY], ax
	call	DESCRIPTORS_INIT
	pop	di
	pop	si
	pop	cx
	pop	bx
	pop	ax
	retf
; 118h:DRIVER_PM_RETURN, the kernel's way back to the driver (COMM_DRIVER_PM_ENTRY)
DRIVER_PM_RETURN	equ	$
	mov	ax, 10h
	mov	ds, ax
	mov	es, ax
	mov	ax, 68h
	mov	ss, ax
	mov	sp, 64h
	str	word ptr es:[COMM_SAVED_TR]
	sldt	word ptr es:[COMM_SAVED_LDTR]
	smsw	bx
	mov	word ptr es:[COMM_PM_MSW], bx
	mov	ax, word ptr es:[COMM_REAL_MSW]
	and	ax, 6
	and	bx, -7
	or	bx, ax
	lmsw	bx
	call	@@2
	mov	ax, word ptr cs:MD_COMM_SEG
	mov	ds, ax
	mov	es, ax
	test	word ptr cs:MD_MACHINE+MR_IRQ_MASKS, 6
	je	@@1
	call	RESTORE_IRQ_MASKS
@@1:	mov	ss, word ptr es:[COMM_DRIVER_SS]
	mov	sp, word ptr es:[COMM_DRIVER_SP]
	iret
@@2:	test	word ptr cs:MD_MACHINE+MR_IRQ_MASKS, 2
	je	@@3
	call	SAVE_IRQ_MASKS
@@3:	test	word ptr cs:MD_MACHINE+MR_IRQ_MASKS, 4
	je	@@4
	call	MASK_ALL_IRQS
@@4:	mov	al, byte ptr cs:MD_MACHINE+MR_WAY_BACK
	cmp	al, 4
	jne	@@5
	jmp	@@11
	jmp	@@11
@@5:	cmp	al, 1
	jne	@@6
	jmp	RESET_SHUTDOWN_09
	jmp	@@11
@@6:	cmp	al, 2
	jne	@@7
	jmp	RESET_SHUTDOWN_0A
	jmp	@@11
@@7:	cmp	al, 3
	jne	@@8
	jmp	RESET_SHUTDOWN_09_ALT
	jmp	@@11
@@8:	cmp	al, 5
	jne	@@9
	jmp	RESET_PATCHED_BIOS
	jmp	@@11
@@9:	cmp	al, 7
	jne	@@10
	jmp	RESET_PC98
	jmp	@@11	; (not reached)
@@10:	jmp	RESET_SHUTDOWN_09
@@11:	mov	ax, 10h
	mov	ds, ax
	mov	es, ax
	.386p
	mov	fs, ax
	.286p
	.386p
	mov	gs, ax
	.286p
	mov	bx, 23Dh
	sidt	fword ptr [bx]
	sgdt	fword ptr ds:[SAVED_GDTR]
	cmp	word ptr ds:[VCPI_ENTRY_SELECTOR], 0
	je	@@12
	jmp	VCPI_LEAVE_PROTECTED
@@12:	test	word ptr cs:MD_MACHINE+MR_FLAGS, 60h
	je	@@15
	mov	dx, 31B0h
	mov	al, 1
	out	dx, al
	jmp	short @@13
@@13:	jmp	short @@14
@@14:	jmp	short @@15
@@15:	db	66h, 0Fh, 20h, 0C0h	; .386p  mov eax, cr0  .286p
	and	al, 0F6h
	db	66h, 0Fh, 22h, 0C0h	; .386p  mov cr0, eax  .286p
	nosmart
	jmp	far ptr LOAD_REAL_IDT
	smart

; LOAD_REAL_IDT, VCPI_LEAVE_PROTECTED, RESET_PC98, RESET_SHUTDOWN_0A, RESET_SHUTDOWN_09,
; RESET_SHUTDOWN_09_ALT, RESET_PATCHED_BIOS: the ways back from protected mode that MACHINE_INIT's
; return path chooses by MR_WAY_BACK (4: clearing PE on a 386, or VCPI; 7: PC-98; 2, 1 or default,
; 3: resets with CMOS shutdown codes 0Ah and 09h; 5: the patched BIOS reset).
; LOAD_REAL_IDT: the first code in real mode after the 386 way back: the real-mode interrupt
; vectors loaded as the IDT (MD_REAL_IDTR: base 0, limit FFFFh), SS reloaded as a real-mode
; segment, 0 to port 20h when MR_FLAGS has 60h.
LOAD_REAL_IDT:	nop
	db	66h, 2Eh, 0Fh, 1, 1Eh	; .386p  lidt fword ptr cs:MD_REAL_IDTR  .286p
	dw	offset MD_REAL_IDTR
	mov	ax, seg PM_STACK_SEG_START
	mov	ss, ax
	nop
	test	word ptr cs:MD_MACHINE+MR_FLAGS, 60h
	je	@@1
	xor	al, al
	out	20h, al
@@1:	ret

; VCPI_LEAVE_PROTECTED: the way back to real (V86) mode under VCPI: GDT entry 30h made a flat 4 GB
; segment for DS, then INT 67h DE0Ch through the server's protected-mode entry (COMM_VCPI_ENTRY)
; with a V86 frame that resumes after the call, where entry 30h is put back. No reset.
VCPI_LEAVE_PROTECTED:	mov	ax, 8
	mov	ds, ax
	.386p
	push	dword ptr ds:[GDT_SEL30_LIMIT]
	.286p
	.386p
	push	dword ptr ds:[GDT_SEL30_BASE_ACCESS]
	.286p
	mov	word ptr ds:[GDT_SEL30_LIMIT], 0FFFFh
	mov	word ptr ds:[GDT_SEL30_BASE_LO], 0
	mov	word ptr ds:[GDT_SEL30_BASE_ACCESS], 9200h
	mov	word ptr ds:[GDT_SEL30_LIMIT_HI], 8Fh
	mov	ax, 30h
	mov	ds, ax
	mov	ax, sp
	.386p
	xor	esp, esp
	.286p
	mov	sp, ax
	push	0
	push	0
	push	0
	push	seg DRV_GDT_START
	push	0
	push	seg COMM_SEG_START
	push	0
	push	seg PM_STACK_SEG_START
	push	0
	push	ax
	push	2
	push	3002h
	push	0
	push	seg SHL_32_C
	push	0
	push	offset VCPI_SWITCH_RESUME
	clts
	mov	ax, 0DE0Ch
	db	66h, 26h, 0FFh, 1Eh, 49h, 0	; .386p  call fword ptr es:[49h]  .286p (a far call through the offset dword at 49h and the selector at 4Dh)
	.386p
VCPI_SWITCH_RESUME	equ	$
	pop	dword ptr ds:[GDT_SEL30_BASE_ACCESS]
	.286p
	.386p
	pop	dword ptr ds:[GDT_SEL30_LIMIT]
	.286p
	mov	ax, seg COMM_SEG_START
	mov	ds, ax
	ret
RESET_PC98_RESUME_OFS	equ	2Bh	; where RESET_PC98_RESUME lies in RESET_PC98 (checked there)
; RESET_PC98: the way back from protected mode by a PC-98 CPU reset (MR_WAY_BACK 7): bit 7 of port
; 35h cleared, SS:SP left at 0000:0404 under a far return to 62Ah for the BIOS to resume through,
; port 50h written, the reset through port F0h; after it, port 52h written and a return.
RESET_PC98:	in	al, 35h
	jmp	short @@1
@@1:	jmp	short @@2
@@2:	jmp	short @@3
@@3:	and	al, 7Fh
	out	35h, al
	push	seg SHL_32_C
; = RESET_PC98_RESUME (a forward label here would change TLINK's relocation order)
	push	offset RESET_PC98+RESET_PC98_RESUME_OFS
	mov	ax, 98h
	mov	ds, ax
	mov	ax, seg PM_STACK_SEG_START
	mov	word ptr ds:[PC98_RESET_SS], ax
	mov	word ptr ds:[PC98_RESET_SP], sp
	cli
	out	50h, al
	mov	al, 0
	out	0F0h, al
@@4:	hlt
	jmp	@@4
RESET_PC98_RESUME	equ	$
; fails when the code before it changes size: correct RESET_PC98_RESUME_OFS
	.errnz	RESET_PC98_RESUME - (RESET_PC98+RESET_PC98_RESUME_OFS)
	sti
	out	52h, al
	nop
	ret
RESET_0A_RESUME_OFS	equ	43h	; where RESET_0A_RESUME lies in RESET_SHUTDOWN_0A (checked there)
; RESET_SHUTDOWN_0A: the way back by a processor reset with CMOS shutdown code 0Ah (MR_WAY_BACK 2):
; the stack kept in MD_RESET_SP, the resume address 40:67 set to RESET_0A_RESUME, the reset forced
; by an empty IDT and int 3; after it, the stack and the INT FFh vector's segment put back.
RESET_SHUTDOWN_0A:	pusha
	mov	ax, 120h
	mov	ds, ax
	mov	es, ax
	mov	word ptr ds:[MD_RESET_SP], sp
	mov	ax, 98h
	mov	ds, ax
	mov	ax, word ptr ds:[IVT_INT_FF_SEGMENT]
	mov	word ptr es:[MD_SAVED_INT_FF_SEG], ax
	mov	ax, seg SHL_32_C
	mov	word ptr ds:[BIOS_RESET_VECTOR_SEG], ax
; = RESET_0A_RESUME (a forward label here would change TLINK's relocation order)
	mov	word ptr ds:[BIOS_RESET_VECTOR_OFF], offset RESET_SHUTDOWN_0A+RESET_0A_RESUME_OFS
	mov	al, 8Fh
	out	70h, al
	jmp	short @@1
@@1:	jmp	short @@2
@@2:	jmp	short @@3
@@3:	mov	al, 0Ah
	out	71h, al
	jmp	short @@4
@@4:	jmp	short @@5
@@5:	jmp	short @@6
@@6:	mov	bx, offset MD_EMPTY_IDTR
	lidt	fword ptr cs:[bx]
	int	3
@@7:	hlt
	jmp	@@7
RESET_0A_RESUME	equ	$	; the BIOS resumes here after the reset (40:67)
; fails when the code before it changes size: correct RESET_0A_RESUME_OFS
	.errnz	RESET_0A_RESUME - (RESET_SHUTDOWN_0A+RESET_0A_RESUME_OFS)
	cli
	cld
	mov	ax, seg PM_STACK_SEG_START
	mov	ss, ax
	mov	sp, word ptr cs:MD_RESET_SP
	xor	ax, ax
	mov	ds, ax
	mov	ax, word ptr cs:MD_SAVED_INT_FF_SEG
	mov	word ptr ds:[IVT_INT_FF_SEGMENT], ax
	popa
	ret
RESET_09_RESUME_OFS	equ	3Ah	; where RESET_09_RESUME lies in RESET_SHUTDOWN_09 (checked there)
; RESET_SHUTDOWN_09: the way back by a reset with CMOS shutdown code 09h (MR_WAY_BACK 1, and the
; default): a frame for the BIOS's return (two zero words, the registers, an iret to 6C5h) with
; 40:67 set to SS:SP, the reset forced by an empty IDT and int 3.
RESET_SHUTDOWN_09:	pushf
	push	seg SHL_32_C
; = RESET_09_RESUME (a forward label here would change TLINK's relocation order)
	push	offset RESET_SHUTDOWN_09+RESET_09_RESUME_OFS
	pusha
	push	0
	push	0
	mov	ax, 98h
	mov	ds, ax
	mov	ax, seg PM_STACK_SEG_START
	mov	word ptr ds:[BIOS_RESET_VECTOR_SEG], ax
	mov	word ptr ds:[BIOS_RESET_VECTOR_OFF], sp
	mov	al, 8Fh
	out	70h, al
	jmp	short @@1
@@1:	jmp	short @@2
@@2:	jmp	short @@3
@@3:	mov	al, 9
	out	71h, al
	jmp	short @@4
@@4:	jmp	short @@5
@@5:	jmp	short @@6
@@6:	mov	bx, offset MD_EMPTY_IDTR
	lidt	fword ptr cs:[bx]
	int	3
@@7:	hlt
	jmp	@@7
RESET_09_RESUME	equ	$
; fails when the code before it changes size: correct RESET_09_RESUME_OFS
	.errnz	RESET_09_RESUME - (RESET_SHUTDOWN_09+RESET_09_RESUME_OFS)
	cli
	cld
	ret
RESET_09_ALT_RESUME_OFS	equ	3Bh	; where RESET_09_ALT_RESUME lies in RESET_SHUTDOWN_09_ALT (checked there)
; RESET_SHUTDOWN_09_ALT: as RESET_SHUTDOWN_09 (MR_WAY_BACK 3) with another frame layout (an iret to
; 703h, AX and a zero word, the registers, a zero word).
RESET_SHUTDOWN_09_ALT:	pushf
	push	seg SHL_32_C
; = RESET_09_ALT_RESUME (a forward label here would change TLINK's relocation order)
	push	offset RESET_SHUTDOWN_09_ALT+RESET_09_ALT_RESUME_OFS
	push	ax
	push	0
	pusha
	push	0
	mov	ax, 98h
	mov	ds, ax
	mov	ax, seg PM_STACK_SEG_START
	mov	word ptr ds:[BIOS_RESET_VECTOR_SEG], ax
	mov	word ptr ds:[BIOS_RESET_VECTOR_OFF], sp
	mov	al, 8Fh
	out	70h, al
	jmp	short @@1
@@1:	jmp	short @@2
@@2:	jmp	short @@3
@@3:	mov	al, 9
	out	71h, al
	jmp	short @@4
@@4:	jmp	short @@5
@@5:	jmp	short @@6
@@6:	mov	bx, offset MD_EMPTY_IDTR
	lidt	fword ptr cs:[bx]
	int	3
@@7:	hlt
	jmp	@@7
RESET_09_ALT_RESUME	equ	$
; fails when the code before it changes size: correct RESET_09_ALT_RESUME_OFS
	.errnz	RESET_09_ALT_RESUME - (RESET_SHUTDOWN_09_ALT+RESET_09_ALT_RESUME_OFS)
	cli
	cld
	ret
; where RESET_PATCHED_RESUME lies in RESET_PATCHED_BIOS (checked there)
RESET_PATCHED_RESUME_OFS	equ	68h
; RESET_PATCHED_BIOS: the way back by a processor reset that the BIOS's own reset code returns from
; (MR_WAY_BACK 5): the code at the reset jump's target patched, through its RAM copy at 70000h
; (selector C8h), with a far jump to 76Eh, two reads of the ROM (a cache flush, inferred), the
; reset by an empty IDT and int 3; after it the code put back and CMOS register 0Fh selected with
; NMI on. No shutdown code is written (port 71h is never written).
RESET_PATCHED_BIOS:	cli
	mov	al, 8Fh
	out	70h, al
	jmp	short @@1
@@1:	jmp	short @@2
@@2:	jmp	short @@3
@@3:	mov	ax, 0C0h
	mov	ds, ax
	mov	ax, 0C8h
	mov	es, ax
	mov	di, word ptr ds:[BIOS_RESET_JMP_OFFSET]
	mov	ax, 120h
	mov	ds, ax
	mov	ax, word ptr es:[di]
	mov	word ptr ds:[MD_RESET_CODE_0], ax
	mov	ax, word ptr es:[di+MD_RESET_CODE_2-MD_RESET_CODE_0]
	mov	word ptr ds:[MD_RESET_CODE_2], ax
	mov	ax, word ptr es:[di+MD_RESET_CODE_4-MD_RESET_CODE_0]
	mov	word ptr ds:[MD_RESET_CODE_4], ax
	mov	ax, 0C0h
	mov	ds, ax
	mov	byte ptr es:[di], 0EAh
; = RESET_PATCHED_RESUME (a forward label here would change TLINK's relocation order)
	mov	word ptr es:[di+FJ_OFFSET], offset RESET_PATCHED_BIOS+RESET_PATCHED_RESUME_OFS
	mov	ax, seg SHL_32_C
	mov	word ptr es:[di+FJ_SEGMENT], ax
	mov	ax, word ptr ds:[CACHE_FLUSH_READ_1]
	mov	ax, word ptr ds:[CACHE_FLUSH_READ_2]
	mov	ax, word ptr ds:[CACHE_FLUSH_READ_1]
	mov	ax, word ptr ds:[CACHE_FLUSH_READ_2]
	mov	ax, 120h
	mov	ds, ax
	mov	word ptr ds:[MD_RESET_SP], sp
	mov	bx, offset MD_EMPTY_IDTR
	lidt	fword ptr cs:[bx]
	int	3
@@4:	hlt
	jmp	@@4
RESET_PATCHED_RESUME	equ	$	; the patched BIOS reset code jumps here
; fails when the code before it changes size: correct RESET_PATCHED_RESUME_OFS
	.errnz	RESET_PATCHED_RESUME - (RESET_PATCHED_BIOS+RESET_PATCHED_RESUME_OFS)
	cli
	mov	ax, seg PM_STACK_SEG_START
	mov	ss, ax
	mov	sp, word ptr cs:MD_RESET_SP
	mov	ax, 0F000h
	mov	ds, ax
	mov	ax, 7000h
	mov	es, ax
	mov	di, word ptr ds:[BIOS_RESET_JMP_OFFSET]
	mov	ax, word ptr cs:MD_RESET_CODE_4
	mov	word ptr es:[di+MD_RESET_CODE_4-MD_RESET_CODE_0], ax
	mov	ax, word ptr cs:MD_RESET_CODE_2
	mov	word ptr es:[di+MD_RESET_CODE_2-MD_RESET_CODE_0], ax
	mov	ax, word ptr cs:MD_RESET_CODE_0
	mov	word ptr es:[di], ax
	mov	al, 0Fh
	out	70h, al
	jmp	short @@5
@@5:	jmp	short @@6
@@6:	jmp	short @@7
@@7:	ret

; SAVE_IRQ_MASKS, RESTORE_IRQ_MASKS, MASK_ALL_IRQS, SET_IRQ_MASKS, GET_IRQ_MASKS: the interrupt
; controllers' masks (ports 21h and A1h) saved, given back, all masked, set from BX, read.
SAVE_IRQ_MASKS:	push	bx
	push	ds
	mov	bx, 120h
	mov	ds, bx
	call	GET_IRQ_MASKS
	mov	word ptr ds:[MD_SAVED_IRQ_MASKS], bx
	pop	ds
	pop	bx
	ret
; RESTORE_IRQ_MASKS: the interrupt masks saved in the machine data (MD_SAVED_IRQ_MASKS) set again.
RESTORE_IRQ_MASKS:	push	bx
	mov	bx, word ptr cs:MD_SAVED_IRQ_MASKS
	call	SET_IRQ_MASKS
	pop	bx
	ret
; MASK_ALL_IRQS: every IRQ masked (both PICs).
MASK_ALL_IRQS:	push	bx
	mov	bx, 0FFFFh
	call	SET_IRQ_MASKS
	pop	bx
	ret
; SET_IRQ_MASKS: the PICs' masks set from BX (BH the master's, BL the slave's).
SET_IRQ_MASKS:	push	ax
	mov	al, bh
	out	21h, al
	jmp	short @@1
@@1:	jmp	short @@2
@@2:	jmp	short @@3
@@3:	mov	al, bl
	out	0A1h, al
	jmp	short @@4
@@4:	jmp	short @@5
@@5:	jmp	short @@6
@@6:	pop	ax
	ret
; GET_IRQ_MASKS: BX = the PICs' masks (BH the master's, BL the slave's).
GET_IRQ_MASKS:	push	ax
	in	al, 21h
	mov	bh, al
	in	al, 0A1h
	mov	bl, al
	pop	ax
	ret
DRV_PM_CODE	ends

DRV_START	segment byte public 'CODE'
	assume	cs:DRV_START

; VCPI_START_KERNEL: ENTER_PROTECTED's switch under VCPI: the PIC vector bases fetched (INT 67h
; DE0Ah) into VCPI_MASTER_BASE and VCPI_SLAVE_BASE, VCPI_DATA filled as the DE0Ch structure, and
; INT 67h DE0Ch into the kernel's start (20h:PARAM_KERNEL_IP). It does not return. A latent bug:
; shl ebx, 4 at (*1) has no xor ebx, ebx before it (the other copies have), so EBX's high word
; from the server goes into the GDTR address. After it, at (*2), the bytes 'EMMXXXX0', 0
; (EMM_DEVICE_NAME), the device name STARTUP_CHECKS opens.
VCPI_START_KERNEL:	push	ds
	mov	ax, seg DRV_DATA_START
	mov	ds, ax
	mov	ax, VCPI_GET_PIC_BASES
	int	67h
	mov	word ptr ds:[VCPI_MASTER_BASE], bx
	mov	word ptr ds:[VCPI_SLAVE_BASE], cx
	.386p
	mov	eax, dword ptr ds:[VCPI_CR3]
	.286p
	.386p
	mov	dword ptr cs:VCPI_DATA, eax
	.286p
	pop	ds
	mov	bx, seg SHL_32_C	; (*1)
	.386p
	shl	ebx, 4
	.286p
	.386p
; add ebx, offset MD_GDTR (TASM 2.51 cannot give a 32-bit immediate a fixup TLINK 2.0 takes)
	db	66h, 81h, 0C3h
	dw	offset MD_GDTR, 0
	.286p
	.386p
	mov	dword ptr cs:VCPI_DATA+4, ebx
	.286p
	.386p
	xor	ebx, ebx
	.286p
	mov	bx, seg SHL_32_C
	.386p
	shl	ebx, 4
	.286p
	.386p
	db	66h, 81h, 0C3h	; add ebx, offset MD_IDTR
	dw	offset MD_IDTR, 0
	.286p
	.386p
	mov	dword ptr cs:VCPI_DATA+8, ebx
	.286p
	mov	word ptr cs:VCPI_DATA+12, 0
	mov	word ptr cs:VCPI_DATA+14, 140h
	mov	ax, seg DRV_DATA_START
	mov	ds, ax
	mov	ax, word ptr ds:[PARAM_KERNEL_IP]
	mov	word ptr cs:VCPI_DATA+16, ax
	mov	word ptr cs:VCPI_DATA+18, 0
	mov	ax, 20h
	mov	word ptr cs:VCPI_DATA+20, ax
	.386p
	xor	esi, esi
	.286p
	mov	si, cs
	.386p
	shl	esi, 4
	.286p
	.386p
	db	66h, 81h, 0C6h	; add esi, offset VCPI_DATA
	dw	offset VCPI_DATA, 0
	.286p
	mov	ax, VCPI_SWITCH_MODE
	int	67h
EMM_DEVICE_NAME	equ	$	; the device name STARTUP_CHECKS opens
	db	'EMMXXXX0', 0	; (*2)

; page directory entries still to fill (2 more than the 4M units below the server's highest page, at
; most 4)
VCI_PD_LEFT	equ	-2
; VCPI_INIT: the page directory and page tables built in EMS pages (VCPI_PT_HANDLE; their number
; from the highest physical address, DE02h; physical addresses from DE06h, VCPI_CR3), the server's
; protected-mode interface fetched (DE01h: its page table entries from 1000h, its descriptors at
; GDT 128h, its entry in COMM_VCPI_ENTRY), the kernel's memory allocated and entered in the page
; tables (@@7), INT 67h hooked (HOOK_EMM_VECTOR). Returns AX:BX = that memory's linear address,
; CX:DX = its size; exits with message TM_NO_VCPI_MEMORY when EMS memory is short.
VCPI_INIT:	push	si
	push	di
	push	ds
	push	es
	push	bp
	mov	bp, sp
	sub	sp, 2
	mov	ax, seg DRV_DATA_START
	mov	ds, ax
	mov	ah, EMS_ALLOC
	mov	bx, 1
	int	67h
	mov	cx, dx
	mov	ax, VCPI_MAX_PAGE
	int	67h
	xchg	cx, dx
	mov	ah, EMS_FREE
	int	67h
	xchg	dx, cx
	.386p
	add	edx, 1000h
	.286p
	.386p
	shr	edx, 16h
	.286p
	inc	dx
	inc	dx
	cmp	dx, 4
	jbe	@@1
	mov	dx, 4
@@1:	mov	word ptr [bp+VCI_PD_LEFT], dx
	inc	dx
	shr	dx, 2
	inc	dx
	mov	ax, EMS_ALLOC*256
	mov	bx, dx
	push	bx
	int	67h
	pop	cx
	cmp	ah, 0
	je	@@2
	TRACE	TM_NO_VCPI_MEMORY
	TRACE	TM_CANNOT_CONTINUE
	mov	al, 1
	mov	ah, DOS_EXIT
	int	21h
@@2:	mov	word ptr ds:[VCPI_PT_HANDLE], dx
	xor	al, al
	xor	bx, bx
@@3:	cmp	cx, 0
	jbe	@@4
	mov	ah, EMS_MAP
	int	67h
	inc	al
	inc	bx
	dec	cx
	jmp	@@3
@@4:	mov	ah, EMS_GET_FRAME
	int	67h
	mov	es, bx
	xor	di, di
	.386p
	xor	eax, eax
	.286p
	mov	cx, 400h
	cld
	db	66h, 0F3h, 0ABh	; rep stosd dword ptr es:[di], eax
	mov	cx, es
	mov	cl, ch
	xor	ch, ch
	mov	ax, VCPI_PAGE_ADDRESS
	int	67h
	and	dx, 0F000h
	.386p
	mov	dword ptr ds:[VCPI_CR3], edx
	.286p
	inc	cx
	mov	si, 0
@@5:	cmp	word ptr [bp+VCI_PD_LEFT], 0
	jbe	@@6
	mov	ax, VCPI_PAGE_ADDRESS
	int	67h
	and	dx, 0F000h
	or	dx, 7
	.386p
	mov	dword ptr es:[si], edx
	.286p
	add	si, 4
	dec	word ptr [bp+VCI_PD_LEFT]
	inc	cx
	jmp	@@5
@@6:	mov	di, 1000h
	mov	word ptr ds:[VCPI_FRAME_SEG], es
	mov	word ptr ds:[VCPI_PT_START], di
	mov	ax, seg DRV_GDT_START
	mov	ds, ax
	mov	si, 128h
	mov	ax, VCPI_GET_INTERFACE
	int	67h
	mov	ax, seg COMM_SEG_START
	mov	es, ax
	.386p
	mov	dword ptr es:[COMM_VCPI_ENTRY], ebx
	.286p
	mov	ax, seg DRV_DATA_START
	mov	ds, ax
	mov	word ptr ds:[VCPI_PT_FREE], di
	.386p
	mov	eax, dword ptr ds:[VCPI_CR3]
	.286p
	.386p
	mov	dword ptr es:[COMM_VCPI_CR3], eax
	.286p
	call	@@7
	push	ax
	push	dx
	push	cx
	push	bx
	mov	dx, word ptr ds:[VCPI_MEM_HANDLE]
	mov	bx, 0FFFFh
	mov	al, 0
	mov	ah, EMS_MAP
	int	67h
	pop	bx
	pop	cx
	push	cx
	push	bx
	mov	dx, word ptr ds:[VCPI_MEM_HANDLE]
	mov	bx, 0FFFFh
	mov	al, 1
	mov	ah, EMS_MAP
	int	67h
	pop	bx
	pop	cx
	push	cx
	push	bx
	mov	dx, word ptr ds:[VCPI_MEM_HANDLE]
	mov	bx, 0FFFFh
	mov	al, 2
	mov	ah, EMS_MAP
	int	67h
	pop	bx
	pop	cx
	push	cx
	push	bx
	mov	dx, word ptr ds:[VCPI_MEM_HANDLE]
	mov	bx, 0FFFFh
	mov	al, 3
	mov	ah, EMS_MAP
	int	67h
	pop	bx
	pop	cx
	pop	dx
	pop	ax
	call	HOOK_EMM_VECTOR
	mov	sp, bp
	pop	bp
	pop	es
	pop	ds
	pop	di
	pop	si
	retf
; The frame of @@7, which returns AX:BX = VIM_BASE and CX:DX = VIM_SIZE (AX and CX the high words):
VIM_FRAME_PAGE	equ	-0Ah	; the 4K page number of the EMS frame's page 2 (frame segment plus 800h, over 100h)
VIM_SIZE	equ	-8	; bytes of EMS memory taken (pages times 16K), a dword
VIM_BASE	equ	-4	; the linear address the page tables map it at, a dword
@@7:	push	es
	push	bp
	mov	bp, sp
	sub	sp, 0Ah
	.386p
	xor	eax, eax
	.286p
	.386p
	mov	dword ptr [bp+VIM_SIZE], eax
	.286p
	mov	ax, seg DRV_DATA_START
	mov	ds, ax
	.386p
	xor	ebx, ebx
	.286p
	mov	bx, di
	sub	bx, word ptr ds:[VCPI_PT_START]
	.386p
	shl	ebx, 0Ah
	.286p
	.386p
	mov	dword ptr [bp+VIM_BASE], ebx
	.286p
	.386p
	mov	ebx, dword ptr ds:[PARAM_POOL_SIZE]
	.286p
	.386p
	shr	ebx, 0Eh
	.286p
	.386p
	mov	ecx, ebx
	.286p
	mov	ah, EMS_PAGE_COUNT
	int	67h
	or	cx, cx
	jne	@@8
	mov	cx, bx
@@8:	cmp	bx, cx
	jge	@@9
	mov	cx, bx
@@9:	or	cx, cx
	jne	@@11
@@10:	TRACE	TM_NO_VCPI_MEMORY
	TRACE	TM_CANNOT_CONTINUE
	mov	al, 1
	mov	ah, DOS_EXIT
	int	21h
@@11:	mov	bx, cx
	mov	ah, EMS_ALLOC
	int	67h
	cmp	ah, 0
	jne	@@10
	mov	word ptr ds:[VCPI_MEM_HANDLE], dx
	mov	es, word ptr ds:[VCPI_FRAME_SEG]
	mov	ax, es
	add	ah, 8
	mov	byte ptr [bp+VIM_FRAME_PAGE], ah
	mov	word ptr ds:[VCPI_MEM_PAGES], cx
	.386p
	shl	ecx, 0Eh
	.286p
	.386p
	mov	dword ptr [bp+VIM_SIZE], ecx
	.286p
	xor	cx, cx
	xor	si, si
	push	cx
	push	bx
	mov	dx, word ptr ds:[VCPI_PT_HANDLE]
	mov	bx, cx
	mov	al, 0
	mov	ah, EMS_MAP
	int	67h
	pop	bx
	pop	cx
@@12:	cmp	si, word ptr ds:[VCPI_MEM_PAGES]
	jae	@@15
	push	ax
	push	cx
	push	bx
	mov	dx, word ptr ds:[VCPI_MEM_HANDLE]
	mov	bx, si
	mov	al, 2
	mov	ah, EMS_MAP
	int	67h
	pop	bx
	pop	cx
	pop	ax
	xor	bx, bx
@@13:	push	cx
	xor	cx, cx
	mov	cl, byte ptr [bp+VIM_FRAME_PAGE]
	add	cx, bx
	push	ax
	mov	ax, VCPI_PAGE_ADDRESS
	int	67h
	and	dx, 0F000h
	pop	ax
	pop	cx
	or	dx, 7
	.386p
	mov	dword ptr es:[di], edx
	.286p
	add	di, 4
	cmp	di, 3FFFh
	jbe	@@14
	inc	cx
	push	cx
	push	bx
	mov	dx, word ptr ds:[VCPI_PT_HANDLE]
	mov	bx, cx
	mov	al, 0
	mov	ah, EMS_MAP
	int	67h
	pop	bx
	pop	cx
	xor	di, di
@@14:	inc	bx
	cmp	bx, 4
	jl	@@13
	inc	si
	jmp	@@12
@@15:	mov	bx, word ptr [bp+VIM_BASE]
	mov	ax, word ptr [bp+VIM_BASE+2]
	mov	cx, word ptr [bp+VIM_SIZE+2]
	mov	dx, word ptr [bp+VIM_SIZE]
	mov	sp, bp
	pop	bp
	pop	es
	ret

VPT_SRC_SEG	equ	-2	; the segment the kernel image is copied from, 64K at a time
; VCPI_COPY_KERNEL: the kernel image (PARAM_KERNEL_PARAS paragraphs at PARAM_KERNEL_SEG) copied into
; the start of the EMS memory taken under VCPI (VCPI_MEM_HANDLE), 64K at a time through the page
; frame, which is then unmapped. No page tables are built.
VCPI_COPY_KERNEL:	push	ax
	push	bx
	push	cx
	push	dx
	push	si
	push	di
	push	ds
	push	es
	push	bp
	mov	bp, sp
	sub	sp, 2
	mov	ax, seg DRV_DATA_START
	mov	ds, ax
	mov	es, word ptr ds:[VCPI_FRAME_SEG]
	.386p
	mov	eax, dword ptr ds:[PARAM_KERNEL_PARAS]
	.286p
	.386p
	shl	eax, 3
	.286p
	mov	bx, word ptr ds:[PARAM_KERNEL_SEG]
	mov	word ptr [bp+VPT_SRC_SEG], bx
	.386p
	xor	ecx, ecx
	.286p
	.386p
	xor	edx, edx
	.286p
@@1:	.386p
	or	eax, eax
	.286p
	je	@@4
	push	ax
	push	cx
	push	bx
	mov	dx, word ptr ds:[VCPI_MEM_HANDLE]
	mov	bx, cx
	mov	al, 0
	mov	ah, EMS_MAP
	int	67h
	pop	bx
	pop	cx
	inc	cx
	push	cx
	push	bx
	mov	dx, word ptr ds:[VCPI_MEM_HANDLE]
	mov	bx, cx
	mov	al, 1
	mov	ah, EMS_MAP
	int	67h
	pop	bx
	pop	cx
	inc	cx
	push	cx
	push	bx
	mov	dx, word ptr ds:[VCPI_MEM_HANDLE]
	mov	bx, cx
	mov	al, 2
	mov	ah, EMS_MAP
	int	67h
	pop	bx
	pop	cx
	inc	cx
	push	cx
	push	bx
	mov	dx, word ptr ds:[VCPI_MEM_HANDLE]
	mov	bx, cx
	mov	al, 3
	mov	ah, EMS_MAP
	int	67h
	pop	bx
	pop	cx
	inc	cx
	pop	ax
	push	cx
	mov	dx, 8000h
	.386p
	cmp	eax, edx
	.286p
	jbe	@@2
	mov	cx, dx
	jmp	@@3
@@2:	mov	cx, ax
@@3:	.386p
	sub	eax, ecx
	.286p
	push	ds
	mov	ds, word ptr [bp+VPT_SRC_SEG]
	xor	si, si
	xor	di, di
	cld
	rep movsw
	add	word ptr [bp+VPT_SRC_SEG], 1000h
	pop	ds
	pop	cx
	jmp	@@1
@@4:	push	cx
	push	bx
	mov	dx, word ptr ds:[VCPI_MEM_HANDLE]
	mov	bx, 0FFFFh
	mov	al, 0
	mov	ah, EMS_MAP
	int	67h
	pop	bx
	pop	cx
	push	cx
	push	bx
	mov	dx, word ptr ds:[VCPI_MEM_HANDLE]
	mov	bx, 0FFFFh
	mov	al, 1
	mov	ah, EMS_MAP
	int	67h
	pop	bx
	pop	cx
	push	cx
	push	bx
	mov	dx, word ptr ds:[VCPI_MEM_HANDLE]
	mov	bx, 0FFFFh
	mov	al, 2
	mov	ah, EMS_MAP
	int	67h
	pop	bx
	pop	cx
	push	cx
	push	bx
	mov	dx, word ptr ds:[VCPI_MEM_HANDLE]
	mov	bx, 0FFFFh
	mov	al, 3
	mov	ah, EMS_MAP
	int	67h
	pop	bx
	pop	cx
	mov	sp, bp
	pop	bp
	pop	es
	pop	ds
	pop	di
	pop	si
	pop	dx
	pop	cx
	pop	bx
	pop	ax
	retf

; HOOK_EMM_VECTOR: INT 67h's vector saved and taken over.
HOOK_EMM_VECTOR:	push	ax
	push	ds
	push	es
	push	bx
	push	dx
	pushf
	cli
	mov	ax, DOS_GET_VECTOR*256+67h
	int	21h
	mov	ax, seg DRIVER_HEADER
	mov	ds, ax
	mov	word ptr ds:[SAVED_INT67], bx
	mov	word ptr ds:[SAVED_INT67+2], es
	mov	ax, seg DRIVER_HEADER
	mov	ds, ax
	mov	dx, offset INT67_HOOK
	mov	ax, DOS_SET_VECTOR*256+67h
	int	21h
	popf
	pop	dx
	pop	bx
	pop	es
	pop	ds
	pop	ax
	ret
	db	0, 0, 0
DRV_START	ends
	end
