; td286: seg001
; td286 part: 05E4-0600
; SCOPY.ASM: SCOPY@: copies a structure of CX bytes, for the compiler. Both addresses are on the stack, the
; destination pushed first, and it removes them. A module of the library's segment, and the library's own: SCOPY
; of Turbo C 2.01's library has the same bytes.

source		EQU	[bp+6]
dest		EQU	[bp+0Ah]
ARGS		EQU	8

_TEXT	SEGMENT	BYTE PUBLIC 'CODE'
	ASSUME	CS:_TEXT
	PUBLIC	SCOPY@
SCOPY@	PROC	FAR
	push	bp
	mov	bp, sp
	push	si
	push	di
	push	ds
	lds	si, source
	les	di, dest
	cld
	shr	cx, 1
	rep movsw
	adc	cx, cx			; the odd byte
	rep movsb
	pop	ds
	pop	di
	pop	si
	pop	bp
	ret	ARGS
SCOPY@	ENDP
_TEXT	ENDS
	END
