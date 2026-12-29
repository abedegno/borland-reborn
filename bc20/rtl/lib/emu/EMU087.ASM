; opts: /T /ML /e
; library: EMU
; models: s
; EMU087.ASM: the emulator's interrupts with a coprocessor there: e087_Entry changes each emulated instruction
; it is called for back into the 8087 instruction, and e087_Shortcut has the functions the 8087 does not
; have (sine, logarithm, power ..). FP87.LIB has the same module.
	INCLUDE	_EMULATE.INC
	LOCALS

	EXTRN	__emu:emuData		; in the stack segment

FIRST_INT	equ	34h		; int 34h to 3Bh stand for FWAIT and the ESC byte 0D8h to 0DFh
OP_FWAIT	equ	9Bh
OP_NOP		equ	90h

E87_PROG	SEGMENT PARA PUBLIC 'CODE'
	ASSUME	CS:E87_PROG, DS:NOTHING, SS:NOTHING
	PUBLIC	e087_Entry, e087_Shortcut
	NOEMUL

	INCLUDE	_F87FUNC.INC

; in protected mode, changes the segment DS from code into data or back, in its descriptor.
toggleCode	PROC	NEAR
	push	bx
	mov	al, ss:__emu.emProtected ; 8, the descriptor's bit for code; 0 in real mode
	mov	bx, ds
	and	bl, 0F8h
	push	ds
	mov	ds, ss:__emu.emLDT
	xor	[bx+5], al
	pop	ds
	pop	bx
	ret
toggleCode	ENDP

; int 34h to 3Dh: makes the interrupt an 8087 instruction again, and returns to it.
savedFlags	equ	word ptr [bp+6]
e087_Entry	PROC	FAR
	push	bp
	mov	bp, sp
	push	ax
	push	si
	push	ds
	test	byte ptr [bp+7], 2	; the program's interrupt flag
	jz	@@no_sti
	sti
@@no_sti:
	lds	si, [bp+2]
	call	toggleCode		; to write to it
	mov	ax, [si-1]		; the interrupt's number, and the byte after it
	sub	al, FIRST_INT
	cmp	al, 8
	jae	@@not_escape
	cmp	ax, 0E303h		; FINIT
	je	@@finit
	cmp	ax, 0E007h		; FSTSW AX
	jne	@@escape
	cmp	ss:__emu.emType, 2
	jge	@@escape
	fstsw	[bp-2]			; on an 80287 or later: into the saved AX,
	inc	word ptr [bp+2]		; and past the instruction
	jmp	short @@return
@@escape:
	sub	si, 2
	mov	byte ptr [si], OP_FWAIT
	add	byte ptr [si+1], 0D8h-FIRST_INT ; int 34h + n: ESC byte 0D8h + n
@@patched:
	mov	[bp+2], si
	jmp	short @@return
@@finit:
	fninit
	inc	word ptr [bp+2]
	mov	ss:__emu.emStatus, 4100h
	mov	ss:__emu.emControl, 3Fh
	mov	ss:__emu.emSticky, 0
	mov	ax, ss:__emu.emStackEnd
	mov	ss:__emu.emTop, ax
	mov	ss:__emu.emPop, 0
	jmp	short @@return
@@not_escape:
	ja	@@not_prefix
	test	ah, 20h			; int 3Ch: an ESC byte with a segment prefix
	jnz	@@unknown
	sub	si, 2
	mov	[bp+2], si
	mov	byte ptr [si], OP_FWAIT
	inc	si
	mov	al, ah			; bits 7 and 6 are the segment, inverted, bits 2 to 0 the ESC byte's
	and	ax, 7C0h
	shr	al, 1
	shr	al, 1
	shr	al, 1
	xor	al, 18h
	add	ax, 0D826h		; ES: is 26h, CS: 2Eh, SS: 36h and DS: 3Eh
	mov	[si], ax
@@return:
	call	toggleCode
	pop	ds
	pop	si
	pop	ax
	pop	bp
	iret
@@not_prefix:
	cmp	al, 9
	ja	@@unknown
	sub	si, 2
	mov	word ptr [si], OP_FWAIT*256+OP_NOP ; int 3Dh: FWAIT alone
	jmp	@@patched
@@unknown:
	int	3
	jmp	@@return
; by the number after int 3Eh, which is even and negative
		dw	sine		; 0ECh
		dw	cosine
		dw	tangent
		dw	arctangent
		dw	ln
		dw	log2
		dw	log10
		dw	exp
		dw	exp2
		dw	exp10		; 0FEh
shortcuts	LABEL	WORD		; its end
e087_Entry	ENDP

; int 3Eh, with the function's number in the byte after it.
e087_Shortcut	PROC	FAR
	sti
	push	ax
	push	si
	push	es
	push	bp
	mov	bp, sp
	les	si, [bp+8]
	lods	byte ptr es:[si]
	mov	[bp+8], si
	cbw
	xchg	si, ax
	push	cx
	call	word ptr cs:shortcuts[si]
	pop	cx
	pop	bp
	pop	es
	pop	si
	pop	ax
	iret
e087_Shortcut	ENDP
E87_PROG	ENDS
	END
