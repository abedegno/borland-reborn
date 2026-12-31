; td286: seg001
; td286 bc30: seg001
; td286 part: 05C5-05E4
; td286 bc30 part: 0648-0667
; LURSH.ASM: LXURSH@: unsigned long shift right for the compiler, DX:AX by CL bits. A module of the library's
; segment, and the library's own: LURSH of Turbo C 2.01's library has the same bytes.

_TEXT	SEGMENT	BYTE PUBLIC 'CODE'
	ASSUME	CS:_TEXT
	PUBLIC	LXURSH@
LXURSH@	PROC	FAR
	cmp	cl, 16
	jae	words
	mov	bx, dx			; the bits that cross from one word to the other
	shr	ax, cl
	shr	dx, cl
	neg	cl
	add	cl, 16
	shl	bx, cl
	or	ax, bx
	ret
words:
	sub	cl, 16
	mov	ax, dx
	xor	dx, dx
	shr	ax, cl
	ret
LXURSH@	ENDP
_TEXT	ENDS
	END
