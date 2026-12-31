; td286: seg001
; td286 bc30: seg001
; td286 part: 05A6-05C5
; td286 bc30 part: 0629-0648
; td286l: 0000
; td286l part: 04C3-04E2
; td286l bc30: 0000
; td286l bc30 part: 04AD-04CC
; LLSH.ASM: LXLSH@: long shift left for the compiler, DX:AX by CL bits. A module of the library's segment, and the
; library's own: LLSH of Turbo C 2.01's library has the same bytes.
; TD286L, the real-mode program in front of the protected-mode image, has the same bytes (the lines `td286l:`).

_TEXT	SEGMENT	BYTE PUBLIC 'CODE'
	ASSUME	CS:_TEXT
	PUBLIC	LXLSH@
LXLSH@	PROC	FAR
	cmp	cl, 16
	jae	words
	mov	bx, ax			; the bits that cross from one word to the other
	shl	ax, cl
	shl	dx, cl
	neg	cl
	add	cl, 16
	shr	bx, cl
	or	dx, bx
	ret
words:
	sub	cl, 16
	mov	dx, ax
	xor	ax, ax
	shl	dx, cl
	ret
LXLSH@	ENDP
_TEXT	ENDS
	END
