; td286: seg001
; td286 bc30: seg001
; td286 part: 018E-01A7
; td286 bc30 part: 0211-022A
; LXMUL.ASM: long multiplication for the compiler, DX:AX = DX:AX * CX:BX. A module of the library's segment, and
; the library's own: LXMUL of Turbo C 2.01's library has the same bytes.

_TEXT	SEGMENT	BYTE PUBLIC 'CODE'
	ASSUME	CS:_TEXT
	PUBLIC	LXMUL@
LXMUL@	PROC	FAR
	push	si
	xchg	ax, si			; si = low half of the first number
	xchg	ax, dx			; ax = its high half
	test	ax, ax
	jz	noHigh1
	mul	bx
noHigh1:
	xchg	ax, cx			; cx = high1 * low2, ax = high2
	test	ax, ax
	jz	noHigh2
	mul	si
	add	cx, ax
noHigh2:
	xchg	ax, si			; cx = sum of the cross products
	mul	bx
	add	dx, cx
	pop	si
	ret
LXMUL@	ENDP
_TEXT	ENDS
	END
