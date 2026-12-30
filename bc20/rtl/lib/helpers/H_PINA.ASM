; opts: /T
; opts101: /T /DNO_DGROUP
; PINA@, PDEA@: step the huge pointer at ES:BX forward or back by AX bytes, for the compiler (p++,
; p--). The pointer is left normalized; DX:AX returns its old value.
IFDEF NO_DGROUP
_TEXT	SEGMENT	BYTE PUBLIC 'CODE'
	ASSUME	CS:_TEXT
ELSE
	INCLUDE	RULES.ASI

Code_Seg@
ENDIF
	PUBLIC	PINA@, F_PINA@, N_PINA@, PDEA@, F_PDEA@, N_PDEA@

; store the pointer dx:ax (ax not yet cut to 4 bits), fetch the old one, and return
Exchange	MACRO
	and	ax, 0Fh
	xchg	ax, es:[bx]
	xchg	dx, es:[bx+2]
	ret
	ENDM

N_PINA@:				; the near call: put CS under the return address and go on
	pop	cx
	push	cs
	push	cx
PINA@	PROC	FAR
F_PINA@	LABEL	FAR
	mov	cl, 4
	add	ax, es:[bx]
	mov	dx, ax
	jc	@@nextSegment
	shr	dx, cl
	add	dx, es:[bx+2]
	Exchange
@@nextSegment:
	shr	dx, cl
	add	dx, es:[bx+2]
	add	dx, 1000h
	Exchange
PINA@	ENDP

N_PDEA@:
	pop	cx
	push	cs
	push	cx
PDEA@	PROC	FAR
F_PDEA@	LABEL	FAR
	mov	cl, 4
	mov	dx, es:[bx]
	sub	dx, ax
	mov	ax, dx
	jc	@@lastSegment
	shr	dx, cl
	add	dx, es:[bx+2]
	Exchange
@@lastSegment:
	shr	dx, cl
	add	dx, es:[bx+2]
	sub	dx, 1000h
	Exchange
PDEA@	ENDP
_TEXT	ENDS
	END
