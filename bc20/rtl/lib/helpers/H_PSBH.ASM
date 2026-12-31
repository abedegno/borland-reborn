; opts: /T
; windows30: /T /o /D__WINDOWS__
; N_PSBH@, F_PSBH@: the difference of two huge pointers, DX:AX - CX:BX, for the compiler, in the
; protected mode way: a selector is shifted down to the number of its 64K piece.
; match: the module has no data segment, so it does not use RULES.ASI.

	EXTRN	__AHSHIFT:FAR		; the shift between the selectors of a huge block, as an offset
_TEXT	SEGMENT	BYTE PUBLIC 'CODE'
	ASSUME	CS:_TEXT

Difference	MACRO
	push	si
	mov	si, cx
	mov	cx, OFFSET __AHSHIFT
	shr	dx, cl
	shr	si, cl
	sub	ax, bx
	sbb	dx, si
	pop	si
	ret
	ENDM

	PUBLIC	N_PSBH@
N_PSBH@	PROC	NEAR
	Difference
N_PSBH@	ENDP

	PUBLIC	F_PSBH@
F_PSBH@	PROC	FAR
	Difference
F_PSBH@	ENDP
_TEXT	ENDS
	END
