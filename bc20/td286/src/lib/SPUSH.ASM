; td286: seg001
; td286 bc30: seg001
; td286 part: 0600-0627
; td286 bc30 part: 0683-06AA
; SPUSH.ASM: SPUSH@: pushes the structure of CX bytes at DX:AX on the stack, for the compiler. A module of the
; library's segment, and the library's own: SPUSH of Turbo C 2.01's library has the same bytes.

_TEXT	SEGMENT	BYTE PUBLIC 'CODE'
	ASSUME	CS:_TEXT
	PUBLIC	SPUSH@
SPUSH@	PROC	FAR
	pop	bx			; the return address goes below the new room
	pop	es
	sub	sp, cx
	push	bp
	mov	bp, sp
	push	si
	push	di
	push	ds
	mov	ds, dx
	mov	si, ax
	mov	dx, es
	lea	di, [bp+2]		; the room, above the saved bp
	mov	ax, ss
	mov	es, ax
	cld
	shr	cx, 1
	rep movsw
	adc	cx, cx			; the odd byte
	rep movsb
	pop	ds
	pop	di
	pop	si
	pop	bp
	push	dx
	push	bx
	ret
SPUSH@	ENDP
_TEXT	ENDS
	END
