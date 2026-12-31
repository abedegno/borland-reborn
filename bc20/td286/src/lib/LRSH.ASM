; td286: seg001
; td286 bc30: seg001
; td286 part: 0588-05A6
; td286 bc30 part: 060B-0629
; LRSH.ASM: LXRSH@: signed long shift right for the compiler, DX:AX by CL bits. A module of the library's segment,
; and the library's own: LRSH of Turbo C 2.01's library has the same bytes.

_TEXT	SEGMENT	BYTE PUBLIC 'CODE'
	ASSUME	CS:_TEXT
	PUBLIC	LXRSH@
LXRSH@	PROC	FAR
	cmp	cl, 16
	jae	words
	mov	bx, dx			; the bits that cross from one word to the other
	shr	ax, cl
	sar	dx, cl
	neg	cl
	add	cl, 16
	shl	bx, cl
	or	ax, bx
	ret
words:
	sub	cl, 16
	mov	ax, dx
	cwd
	sar	ax, cl
	ret
LXRSH@	ENDP
_TEXT	ENDS
	END
