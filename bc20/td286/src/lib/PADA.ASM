; td286 bc30: seg001
; td286 bc30 part: 018E-0211
; PADA.ASM: PADA@ and PSBA@: add the long CX:BX to the huge pointer at DX:AX in memory, or subtract it, for the
; compiler (p += n, p -= n). A module of the library's segment, new in Turbo Debugger 3.0, whose loadMemory() and
; storeMemory() have a huge pointer. Borland C++ 2.0's library has the same code with entries for a near call besides.

_TEXT	SEGMENT	BYTE PUBLIC 'CODE'
	ASSUME	CS:_TEXT
	PUBLIC	PADA@
PADA@	PROC	FAR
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
	jmp	subPositive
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

	PUBLIC	PSBA@
PSBA@	PROC	FAR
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
_TEXT	ENDS
	END
