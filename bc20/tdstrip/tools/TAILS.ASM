; The comparison of two operands in the compiler's joining of equal ends (OPERAND_TREES_EQUAL in
; bcc/src/codegen/CROSSJMP.C), for the space that it has in Turbo C++ 1.00's TCC.EXE. The one difference: two
; variables that are both in registers are equal when it is the same register, as in Borland C++ 2.0.
; 1.00 wants the same variable.
	.MODEL	LARGE
OPS	EQU	DS:[804Ch]	; 0 opcode, 1 flags, 2 register
OPND	EQU	DS:[8064h]	; 0 left operand or variable, 2 right operand or offset
VARS	EQU	DS:[8042h]	; 7 register, 0Fh flags: 2 when it is in a register
INFO	EQU	3B6Eh		; 14h bytes for each opcode; the flags are at 4
	.CODE
	ORG	0BF30h
; EQUAL(a, b): not 0 when the operand trees with the numbers a and b are the same
EQUAL	PROC	FAR
	push	bp
	mov	bp,sp
	push	si
	push	di
	mov	si,[bp+8]
	mov	di,[bp+6]
	or	si,si
	jz	NONE
	or	di,di
	jz	NO
	shl	si,1
	shl	si,1
	shl	di,1
	shl	di,1
	mov	es,OPS
	mov	ax,es:[si]
	mov	cx,es:[di]
	mov	bl,ah
	or	bl,ch
	test	bl,1
	jz	REGS
	cmp	ax,cx
	jne	NO
REGS:	mov	cl,es:[si+2]
	cmp	cl,es:[di+2]
	jne	NO
	test	bl,1
	jz	YES
	mov	ah,0
	mov	dx,14h
	imul	dx
	mov	bx,ax
	mov	bx,[bx+INFO+4]
	mov	es,OPND
	test	bl,1
	jz	VALUE
	call	SAMEVAR
	jmp	SHORT ANSWER
VALUE:	mov	ax,es:[si]
	cmp	ax,es:[di]
	pushf
	test	bl,8
	jz	RAW
	popf
	jne	NO
	mov	ax,es:[si+2]
	cmp	ax,es:[di+2]
	jmp	SHORT ANSWER
RAW:	test	bl,20h
	jz	TREES
	popf
ANSWER:	jne	NO
YES:	mov	ax,1
	jmp	SHORT DONE
NONE:	or	di,di
	jz	YES
NO:	xor	ax,ax
DONE:	pop	di
	pop	si
	mov	sp,bp
	pop	bp
	ret	4
TREES:	popf
	push	WORD PTR es:[si]
	push	WORD PTR es:[di]
	push	cs
	call	NEAR PTR EQUAL
	or	ax,ax
	jz	NO
	mov	es,OPND
	push	WORD PTR es:[si+2]
	push	WORD PTR es:[di+2]
	push	cs
	call	NEAR PTR EQUAL
	jmp	SHORT DONE
EQUAL	ENDP

; the variables of the operands SI and DI: the zero flag when they are the same
SAMEVAR	PROC	NEAR
	mov	es,OPND
	mov	bx,es:[si]
	mov	cx,es:[si+2]
	mov	ax,es:[di]
	cmp	cx,es:[di+2]
	pushf
	xchg	bx,ax
	mov	es,VARS
	mov	dx,es:[bx+0Eh]		; DH: flags
	mov	cl,es:[bx+7]
	xchg	bx,ax
	and	dh,es:[bx+0Fh]
	test	dh,2
	jz	SYMBOL
	popf
	cmp	cl,es:[bx+7]
	ret
SYMBOL:	popf
	jne	DIFFER
	cmp	bx,ax
DIFFER:	ret
SAMEVAR	ENDP

	ORG	0C1EBh			; in the routine that compares the ends of two blocks
	push	si
	push	di
	mov	si,[bp-2]
	mov	di,[bp-4]
	call	SAMEVAR
	pop	di
	pop	si
	jmp	SHORT RESULT
	ORG	0C20Eh
RESULT	LABEL	NEAR
	END
