; opts: /T
; PADA@, PSBA@: add the long CX:BX to the huge pointer at DX:AX in memory, or subtract it, for the
; compiler (p += n, p -= n). The pointer is left normalized, and is returned in DX:AX.
	INCLUDE	CODERULE.ASI

Code_Seg@
	PUBLIC	PADA@, F_PADA@, N_PADA@, PSBA@, F_PSBA@, N_PSBA@

N_PADA@:				; the near call: put CS under the return address and go on
	pop	es
	push	cs
	push	es
PADA@	PROC	FAR
F_PADA@	LABEL	FAR
	mov	es, dx
	xchg	ax, bx			; es:bx = the pointer's address, cx:ax = number
	mov	dx, es:[bx+2]
	push	bx
	mov	bx, es:[bx]
	or	cx, cx
	jge	addPositive
	not	ax			; a negative number: subtract its opposite
	not	cx
	add	ax, 1
	adc	cx, 0
	jmp	SHORT subPositive
addPositive:
	add	bx, ax
	jnc	@@sameSegment
	add	dx, 1000h
@@sameSegment:
	mov	ah, cl			; 64K pieces to paragraphs
	mov	cl, 4
	shl	ah, cl
	xor	al, al
	add	dx, ax
	mov	ch, bl
	shr	bx, cl
	add	dx, bx
	mov	al, ch
	and	ax, 0Fh
	pop	bx
	mov	es:[bx], ax
	mov	es:[bx+2], dx
	ret
PADA@	ENDP

N_PSBA@:
	pop	es
	push	cs
	push	es
PSBA@	PROC	FAR
F_PSBA@	LABEL	FAR
	mov	es, dx
	xchg	ax, bx
	mov	dx, es:[bx+2]
	push	bx
	mov	bx, es:[bx]
	or	cx, cx
	jge	subPositive
	not	ax
	not	cx
	add	ax, 1
	adc	cx, 0
	jmp	SHORT addPositive
subPositive:
	sub	bx, ax
	jnc	@@sameSegment2
	sub	dx, 1000h
@@sameSegment2:
	mov	ah, cl
	mov	cl, 4
	shl	ah, cl
	xor	al, al
	sub	dx, ax
	mov	ch, bl
	shr	bx, cl
	add	dx, bx
	mov	al, ch
	and	ax, 0Fh
	pop	bx
	mov	es:[bx], ax
	mov	es:[bx+2], dx
	ret
PSBA@	ENDP
Code_EndS@
	END
