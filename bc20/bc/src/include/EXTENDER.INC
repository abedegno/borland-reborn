; EXTENDER.INC: what 3.0's IDE asks of its DOS extender. The program runs in protected mode, haveExtended is not 0 there, and
; interrupt 2Fh with EXTENDER_CALLS in AX has the extender's functions, by the number in BX. 2.0 was made for another extender
; (functions E3xxh and E8xxh of interrupt 21h).

ifdef	BC30
haveExtended	equ	<EXTENDER_MODE>	; the name of the variable in 3.0
endif

EXTENDER_INT	equ	2fh
EXTENDER_CALLS	equ	0fb42h
EXT_REAL_INT	equ	0dh		; DX: an interrupt that is called in real mode, ES:DI: its registers, CX: 0
EXT_SELECTOR	equ	10h		; DX: a paragraph, comes back as a selector for it; CX: 0 when that went well

; a 32 bit register goes on the stack or comes back; the high word means nothing
PUSH_32		macro	register
	push	register
	push	register
	endm

POP_32		macro	register
	pop	register
	inc	sp
	inc	sp
	endm

; Calls the interrupt NUMBER of real mode with all registers as they are. AX, BX, CX, DX, SI, DI, BP and the flags come back; DS and
; ES stay. The registers are written to the stack in the order in which DPMI wants them, the last ones first
REAL_INTERRUPT	macro	number
	push	ds
	push	es
	push	0			; SS:SP: 0, so DPMI gives a stack
	push	0
	sub	sp, 8			; CS:IP, GS, FS
	push	ds
	push	es
	pushf
	PUSH_32	ax
	PUSH_32	cx
	PUSH_32	dx
	PUSH_32	bx
	push	0			; nobody uses this one
	push	0
	PUSH_32	bp
	PUSH_32	si
	PUSH_32	di
	push	ss
	pop	es
	mov	di, sp
	xor	cx, cx
	mov	dx, number
	mov	ax, EXTENDER_CALLS
	mov	bx, EXT_REAL_INT
	int	EXTENDER_INT
	POP_32	di
	POP_32	si
	POP_32	bp
	add	sp, 4
	POP_32	bx
	POP_32	dx
	POP_32	cx
	POP_32	ax
	popf
	add	sp, 16
	pop	es
	pop	ds
	endm
