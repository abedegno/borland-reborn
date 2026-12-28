; opts: /T /ML /e
; library: EMU
; models: s
; E87TRAP.ASM: what to do when a real 8087 reports an exception. FP87.LIB has the same module.
	INCLUDE	_EMULATE.INC
	LOCALS

_TEXT	SEGMENT BYTE PUBLIC 'CODE'
_TEXT	ENDS
_DATA	SEGMENT PARA PUBLIC 'DATA'
_DATA	ENDS
DGROUP	GROUP	_DATA

	EXTRN	__emu:emuData	; in the stack segment
	EXTRN	COMPARESTRING:FAR	; match: declared, not used

; bits of the status and control words, one for each exception
INVALID		equ	1
DENORMAL	equ	2
ZERO_DIVIDE	equ	4
OVERFLOW	equ	8
UNDERFLOW	equ	10h
PRECISION	equ	20h
EXCEPTION	equ	80h		; status: an exception that is not masked
MASK_ALL	equ	3Fh

; FSTENV's result, at SI in the handler: in real mode, and in protected mode
environment	STRUC
envControl	dw	?
envStatus	dw	?
envTags		dw	?
envCodeOffset	dw	?		; the instruction's linear address
envCodeSeg	dw	?		; its high 4 bits, and the instruction; or the selector
envDataOffset	dw	?		; the operand's linear address
envDataSeg	dw	?		; its high 4 bits; or the selector
environment	ENDS

PROTECTED	equ	8		; emProtected in protected mode

	NOEMUL

E87_PROG	SEGMENT PARA PUBLIC 'CODE'
	ASSUME	CS:E87_PROG, DS:NOTHING, SS:NOTHING
	PUBLIC	e087_Trap

; e087_Trap's way out when there is no exception: the interrupt has another cause.
noException:
	pop	di
	pop	es
	pop	dx
	pop	cx
	pop	bx
	pop	si
	pop	ds
	clc
	retf

; e087_Trap without a coprocessor: the emulator has jumped to the int 2 handler (EmuVectorException).
emulated:
	mov	al, byte ptr __emu.emControl
	mov	ah, byte ptr __emu.emStatus
	EMUL
	fclex				; match: an emulated instruction, unlike the others
	NOEMUL
	test	ah, EXCEPTION
	jz	noException
	not	al			; the exceptions the program wants to know of
	and	al, ah
	jmp	reportError

; on an 80387, and in protected mode, the instruction is read at its address.
readOpcode:
	les	di, dword ptr [si].envCodeOffset
	test	bl, PROTECTED		; protected mode has a selector there,
	jnz	@@test
	mov	bx, es			; real mode the high 4 bits of the linear address
	and	bx, 0F000h
	mov	es, bx
@@test:
	test	byte ptr es:[di], 80h	; is it a prefix, before the ESC byte?
	jnz	@@opcode
	inc	di
@@opcode:
	mov	bx, es:[di]
	xchg	bh, bl
	jmp	short gotOpcode
toGoOn:
	jmp	afterOpcode

; the interrupt handlers for exceptions push AX and call this with AX = __emu's segment. It returns
; - from the interrupt, when the exception was one to mend or to ignore;
; - with the carry clear, when there is none;
; - with the carry set and AX = the offset of emError, when the program is to be told.
e087_Trap	PROC	FAR
	push	ds
	push	si
	push	bx
	push	cx
	push	dx
	push	es
	push	di
	mov	ds, ax
	mov	al, __emu.emType
	or	al, al
	mov	bx, ax
	je	emulated		; no coprocessor
	lea	si, __emu.emEnvironment
	fnstenv	[si]			; and mask all exceptions
	wait
	mov	ax, [si].envStatus
	test	al, EXCEPTION
	jz	noException
	fclex
	mov	dx, ax			; DH = the exceptions
	mov	al, [si]
	mov	dh, dl
	or	al, 40h
	and	dl, al			; clear those that are not masked
	and	dl, 7Fh
	mov	byte ptr [si].envStatus, dl
	fldenv	[si]
	not	al			; AL = those
	and	al, dh
	or	bl, __emu.emProtected	; bug: below 3, BX is not set to the instruction (envCodeSeg)
	cmp	bl, 3
	jge	readOpcode
gotOpcode:
	and	bh, 7			; BX = the instruction: the low 3 bits of the ESC byte, and the mod r/m byte
	mov	dh, bl
	and	dh, 0C0h
	cmp	dh, 0C0h
	je	@@registers
	and	bl, 38h			; memory: only the operation
@@registers:
	wait
	sti
afterOpcode:
	test	al, DENORMAL
	jz	@@others
	mov	cx, 8			; make all registers normal, or zero
@@register:
	call	normalizeTop
	fincstp
	loop	@@register
	mov	ax, bx
	shr	ax, 1
	and	al, 9Ch			; FLD and FILD
	cmp	al, 80h
	je	@@complete
	cmp	al, 94h
	je	@@complete
	and	al, 98h			; FCOM, FCOMP, FICOM, FICOMP
	cmp	al, 8
@@complete:
	je	@@to_end
	fnstcw	__emu.emTemp2		; for the others, mask it and do the instruction again
	wait
	or	byte ptr __emu.emTemp2, DENORMAL
	fldcw	__emu.emTemp2
	les	di, dword ptr [si].envDataOffset
	cmp	bx, 30h			; FDIV of a dword
	jne	@@not_dword
	fld	dword ptr es:[di]
	jmp	short @@divide
@@not_dword:
	cmp	bx, 430h		; FDIV of a qword
	jne	@@again
	fld	qword ptr es:[di]
@@divide:
	call	normalizeTop		; the divisor must be normal: load it, and
	mov	bx, 0DEF9h		; FDIVP ST(1), ST
@@again:
	wait
	mov	di, __emu.emTop
	jmp	short @@execute
@@to_end:
	jmp	short @@end
@@others:
	mov	ah, byte ptr __emu.emControl
	not	ah
	and	ah, al
	and	ah, 7Fh
toReport:
	jnz	reportError
	test	al, INVALID or ZERO_DIVIDE
	jnz	@@mask_all
	test	al, OVERFLOW or UNDERFLOW ; overflow and underflow: only FST and FSTP are done again
	jz	@@leave
	mov	ax, bx
	shr	ax, 1
	and	al, 0E8h
	cmp	al, 88h
	jne	@@leave
@@mask_all:
	fnstcw	__emu.emTemp2
	wait
	mov	ax, __emu.emTemp2	; match: not used
	or	byte ptr __emu.emTemp2, MASK_ALL
	fldcw	__emu.emTemp2
@@execute:
	push	cs
	call	near ptr execute
	add	sp, 0Ah
	fstsw	__emu.emTemp2
	fclex
	mov	ax, __emu.emTemp2
	and	al, MASK_ALL
	or	byte ptr __emu.emSticky, al ; the exceptions of the second time
@@end:
	fldcw	[si]			; the control word as it was
	clc
@@leave:
	pop	di
	pop	es
	pop	dx
	pop	cx
	pop	bx
	pop	si
	pop	ds
	jb	@@return
	pop	ax
	pop	ax
	pop	ax
	iret
@@return:
	ret
reportError:
	xor	dx, dx
	mov	bx, ax			; the number of the lowest exception, from 1
@@next_bit:
	inc	dx
	shr	bx, 1
	jae	@@next_bit
	mov	__emu.emError, dx
	lea	ax, __emu.emError
	stc
	jmp	@@leave
e087_Trap	ENDP

; makes ST(0), when it is denormal, 0, and when it is an unnormal number (what an 8087 makes of a
; denormal operand), normal.
normalizeTop	PROC	NEAR
	fxam
	fstsw	__emu.emTemp2
	wait
	mov	ah, byte ptr __emu.emTemp2+1
	sahf				; carry = C0, parity = C2, zero = C3
	jae	@@not_c0
	jne	@@not_c3
	ret
@@not_c0:
	je	@@zero
@@not_c3:
	jb	@@return
	jnp	@@unnormal
@@return:
	ret
@@zero:
	fstp	st(0)
	fldz
	ret
@@unnormal:
	fstp	__emu.emTemp
	fild	qword ptr __emu.emTemp	; the significand as an integer, which comes out normal
	mov	ax, word ptr __emu.emTemp+8
	mov	dx, ax
	and	dh, 80h			; the sign
	fstp	__emu.emTemp
	xor	ah, dh
	wait
	add	ax, word ptr __emu.emTemp+8
	sub	ax, 403Eh		; 3FFFh + 63: what an integer's exponent is too large by
	xor	ah, dh
	mov	word ptr __emu.emTemp+8, ax
	fld	__emu.emTemp
	ret
normalizeTop	ENDP

; does the instruction BX on the operand at the environment's data address, from code on the stack:
; wait / es: / the instruction, with [bx] for a memory operand / nop / jmp far
; and the return address, which so is where the jump goes. The caller removes these 10 bytes.
execute	PROC	FAR
	mov	__emu.emTop, di		; match: only puts back what the caller got from there
	mov	dx, 0EA90h		; nop, jmp far
	push	dx
	mov	dx, bx
	and	bl, 0C0h
	cmp	bl, 0C0h
	je	@@registers
	or	dl, 7			; mod r/m: [bx]
@@registers:
	or	dh, 0D8h		; the ESC byte
	xchg	dh, dl
	push	dx
	mov	dx, 269Bh		; wait, es:
	push	dx
	mov	dx, ss			; the stack's segment, as a code segment
	xor	dl, __emu.emProtected
	push	dx
	mov	dx, sp
	add	dx, 2
	push	dx
	les	bx, dword ptr [si].envDataOffset
	ret				; to the code
execute	ENDP
E87_PROG	ENDS
	END
