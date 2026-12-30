; opts: /T
; PADD@, PSUB@: add the long CX:BX to the huge pointer DX:AX, or subtract it, for the compiler. The
; result in DX:AX is normalized: its offset is below 16.
	INCLUDE	CODERULE.ASI

Code_Seg@
	PUBLIC	PADD@, F_PADD@, N_PADD@, PSUB@, F_PSUB@, N_PSUB@

N_PADD@:				; the near call: put CS under the return address and go on
	pop	es
	push	cs
	push	es
PADD@	PROC	FAR
F_PADD@	LABEL	FAR
	or	cx, cx
	jge	addPositive
	not	bx			; a negative number: subtract its opposite
	not	cx
	add	bx, 1
	adc	cx, 0
	jmp	SHORT subPositive
addPositive:
	add	ax, bx
	jnc	@@sameSegment
	add	dx, 1000h
@@sameSegment:
	mov	ch, cl			; 64K pieces to paragraphs
	mov	cl, 4
	shl	ch, cl
	add	dh, ch
	mov	ch, al
	shr	ax, cl
	add	dx, ax
	mov	al, ch
	and	ax, 0Fh
	ret
PADD@	ENDP

N_PSUB@:
	pop	es
	push	cs
	push	es
PSUB@	PROC	FAR
F_PSUB@	LABEL	FAR
	or	cx, cx
	jge	subPositive
	not	bx
	not	cx
	add	bx, 1
	adc	cx, 0
	jmp	SHORT addPositive
subPositive:
	sub	ax, bx
	jnc	@@sameSegment2
	sub	dx, 1000h
@@sameSegment2:
	mov	bh, cl
	mov	cl, 4
	shl	bh, cl
	xor	bl, bl
	sub	dx, bx
	mov	ch, al
	shr	ax, cl
	add	dx, ax
	mov	al, ch
	and	ax, 0Fh
	ret
PSUB@	ENDP
Code_EndS@
	END
