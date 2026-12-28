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

; the 8087's condition codes, in the high byte of its status word. SAHF makes C0 the carry, C2 parity and
; C3 zero. After FXAM: C0 clear: C3 set: zero (or denormal), else a normal number;
; C0 set: C3 set: an empty register, C2 clear: a NaN, C2 set: infinity. C1 is always the sign.
C0		equ	1
C1		equ	2
C3		equ	40h

E87_PROG	SEGMENT PARA PUBLIC 'CODE'
	ASSUME	CS:E87_PROG, DS:NOTHING, SS:NOTHING
	PUBLIC	e087_Entry, e087_Shortcut
	NOEMUL

PI_4		dt	3FFEC90FDAA22168C235h
PI_2		dt	3FFFC90FDAA22168C235h
TRIG_NAN	dd	0FFC04200h	; the results that are not numbers
LOG_NAN		dd	0FFC04800h
		dd	0FFC04A00h	; match: not used
HALF		dd	3F000000h
SQRT_2		dt	3FFFB504F333F9DE6485h
INFINITY	dd	7F800000h

; ST(0) = its sine, cosine or tangent. CL says which: 0, 2 or 4.
sine	PROC	NEAR
	mov	cl, 0
	jmp	short @@start
cosine:
	mov	cl, 2
	jmp	short @@start
tangent:
	mov	cl, 4
@@start:
	fxam
	push	bp
	mov	bp, sp
	lea	sp, [bp-2]
	fstsw	[bp-2]
	wait
	mov	ah, [bp-1]
	sahf
	jb	@@special
	jne	@@number		; zero: the sine and the tangent are zero,
	cmp	cl, 2
	jne	@@to_end
	fstp	st(0)
	fld1				; the cosine is 1
@@to_end:
	jmp	short @@1
@@special:
	je	@@to_end2
	jnp	@@to_end2
	fstp	st(0)			; infinity has none
	fld	dword ptr cs:TRIG_NAN
	ftst				; reports the NaN (invalid operation)
@@to_end2:
	jmp	short @@1
@@too_large:
	fcompp
	fld	dword ptr cs:TRIG_NAN
	ftst
@@1:
	jmp	@@end
@@number:
	fabs
	fld	tbyte ptr cs:PI_4
	fxch
	fprem
	mov	ch, 2
	and	ch, ah			; CH = 1: negative
	shr	ch, 1
	fstsw	[bp-2]
	wait
	mov	ah, [bp-1]
	sahf
	jp	@@too_large		; FPREM did not finish: over about 2^63
	mov	al, 3			; AL = the octant: FPREM leaves its quotient's low 3 bits in C0, C3 and C1
	and	al, ah
	shl	ah, 1
	shl	ah, 1
	rcl	al, 1
	add	al, 0FCh
	rcl	al, 1
	cmp	cl, 2
	jne	@@in_octant
	add	al, cl			; the cosine is the sine a quarter turn on,
	mov	ch, 0			; and the same for negative numbers
@@in_octant:
	and	al, 7
	test	al, 1
	jz	@@even
	fsubp	st(1), st		; an odd octant: from its other end
	jmp	short @@ratio
@@even:
	fstp	st(1)
@@ratio:
	fptan				; ST(1) / ST = the tangent
	cmp	cl, 4
	je	@@tangent
	test	al, 3
	jp	@@sides
	fxch				; octants 1, 2, 5 and 6: the other side of the triangle
@@sides:
	fld	st(1)			; side / sqrt(side^2 + other side^2)
	fmul	st, st(0)
	fxch
	fmul	st, st(0)
	faddp	st(1), st
	fsqrt
	shr	al, 1
	shr	al, 1
	xor	al, ch			; octants 4 to 7 change the sign
	je	@@divide
	fchs
@@divide:
	fdivp	st(1), st
	jmp	short @@end
@@tangent:
	mov	ah, al
	shr	ah, 1
	and	ah, 1
	xor	ah, ch
	je	@@positive
	fchs
@@positive:
	test	al, 3
	jp	@@divide_tangent
	fxch
	ftst				; division by zero?
	fstsw	[bp-2]
	wait
	test	byte ptr [bp-1], C3
	jz	@@divide_tangent
	fcompp
	fld	dword ptr cs:INFINITY
	jmp	short @@end
@@divide_tangent:
	fdivp	st(1), st
@@end:
	mov	sp, bp
	pop	bp
	ret
sine	ENDP

; ST(0) = its arctangent.
arctangent	PROC	NEAR
	fxam
	push	bp
	mov	bp, sp
	lea	sp, [bp-2]
	fstsw	[bp-2]
	wait
	mov	ah, [bp-1]
	sahf
	xchg	cx, ax			; CH = the condition codes
	jb	@@special
	jne	@@number
	jmp	short @@end		; zero
@@special:
	je	@@end
	jnp	@@end
	fstp	st(0)			; infinity
	fld	tbyte ptr cs:PI_2
	jmp	short @@sign
@@one:
	fcompp
	fld	tbyte ptr cs:PI_4
	jmp	short @@sign
@@number:
	fabs
	fld1
	fcom
	fstsw	[bp-2]
	wait
	mov	ah, [bp-1]
	sahf
	je	@@one			; |x| = 1
	jae	@@below_1
	fxch				; over 1: pi/2 - arctangent of 1/x; as the difference
@@below_1:
	fpatan
	jae	@@sign
	fld	tbyte ptr cs:PI_2
	fsubp	st(1), st		; is the wrong way round, the sign
	xor	ch, C1			; changes
@@sign:
	test	ch, C1
	jz	@@end
	fchs
@@end:
	mov	sp, bp
	pop	bp
	ret
arctangent	ENDP

; ST(0) = its logarithm: the base's logarithm is a factor for FYL2X.
log2	PROC	NEAR
	fld1
	jmp	short @@start
log10:
	fldlg2
	jmp	short @@start
ln:
	fldln2
@@start:
	fxch
	push	bp
	mov	bp, sp
	fxam
	lea	sp, [bp-0Ah]
	fstsw	[bp-0Ah]
	wait
	mov	ah, [bp-9]
	sahf
	jb	@@special
	je	@@invalid
	test	ah, C1			; negative
	jz	@@positive
@@invalid:
	fstp	st(0)
	jmp	short @@pop
@@special:
	je	@@report
	fstp	st(1)
	jnp	@@report
	fstp	st(1)			; infinity. match: once too often, but this leaves ST as it is
	test	ah, C1
	jz	@@end
@@pop:
	fstp	st(0)
	fld	dword ptr cs:LOG_NAN
@@report:
	ftst
	jmp	short @@end
@@positive:
	fld	st(0)
	fstp	tbyte ptr [bp-0Ah]
	wait
	cmp	word ptr [bp-2], 3FFFh	; from 1 to 1 + 2^-15: FYL2XP1 is more exact
	jne	@@other
	cmp	word ptr [bp-4], 8000h
	jne	@@other
	fld1
	fsubp	st(1), st
	fyl2xp1
	jmp	short @@end
@@other:
	fyl2x
@@end:
	mov	sp, bp
	pop	bp
	ret
log2	ENDP

; ST(0) = 2, 10 or e to its power: CX != 0 when the power is to be multiplied by the logarithm in ST(1).
exp2	PROC	NEAR
	sub	cx, cx
	jmp	short @@start
exp10:
	fldl2t
	mov	cl, 1
	fxch
	jmp	short @@start
exp:
	fldl2e
	mov	cl, 1
	fxch
@@start:
	fxam
	push	bp
	mov	bp, sp
	lea	sp, [bp-4]
	fstsw	[bp-4]
	jcxz	@@test
	fxch
@@test:
	wait
	mov	ah, [bp-3]
	sahf
	jb	@@special
	jne	@@number
	fstp	st(0)			; zero
	jcxz	@@one
	fstp	st(0)
@@one:
	fld1
	jmp	@@end
@@special:
	jcxz	@@popped
	fstp	st(0)
@@popped:
	je	@@report
	jnp	@@report
	fstp	st(0)			; infinity
	fld	dword ptr cs:INFINITY
	jmp	@@sign
@@report:
	ftst
	jmp	@@end
@@number:
	jcxz	@@power
	fmulp	st(1), st
@@power:
	fabs				; of the absolute value; the end does the sign
	fcom	dword ptr cs:HALF
	fstsw	[bp-4]
	wait
	test	byte ptr [bp-3], C0 or C3 ; F2XM1 takes 0 to 0.5
	jz	@@over_half
	f2xm1
	fld1
	faddp	st(1), st
	jmp	short @@sign
@@over_half:
	fld1				; n = the whole part of 2x: 2^x = 2^(x - n/2) * 2^(n/2)
	fld	st(1)
	fstcw	[bp-4]
	fscale
	or	byte ptr [bp-3], 0Fh	; truncate, with 64 bits
	fldcw	[bp-4]
	frndint
	and	byte ptr [bp-3], 0F3h	; bug: this leaves the program 64 bits and rounding to nearest, whatever it had
	fldcw	[bp-4]
	fist	word ptr [bp-2]
	fxch
	fchs				; -1, for
	fxch
	fscale				; n/2
	fstp	st(1)
	fsubp	st(1), st
	f2xm1
	fld1
	faddp	st(1), st
	shr	word ptr [bp-2], 1
	jae	@@scale			; n is odd
	fld	tbyte ptr cs:SQRT_2
	fmulp	st(1), st
@@scale:
	fild	word ptr [bp-2]
	fxch
	fscale
	fstp	st(1)
@@sign:
	test	ah, C1
	jz	@@end
	fld1				; negative: 1 / 2^x
	fdivrp	st(1), st
@@end:
	mov	sp, bp
	pop	bp
	ret
exp2	ENDP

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
