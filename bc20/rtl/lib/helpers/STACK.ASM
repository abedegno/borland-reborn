; opts: /T
; OVERFLOW@: functions compiled with -N come here when the stack has run out. Prints a message and
; ends the program.
	INCLUDE	CODERULE.ASI

DOS_PRINT	EQU	9

Code_Seg@
	; match: near in every model, although _exit is far in the large code models
	EXTRN	__exit:NEAR
	PUBLIC	OVERFLOW@, N_OVERFLOW@, F_OVERFLOW@

message	DB	'Stack overflow!', 0Dh, 0Ah, '$'

; bug: no exit code is passed, so _exit takes whatever is on the stack in its place.
OVERFLOW@	PROC	NEAR
N_OVERFLOW@	LABEL	NEAR
F_OVERFLOW@	LABEL	FAR
IFDEF BC30
	mov	bx, ds
	mov	ax, cs
	mov	ds, ax
ELSE
	push	cs
	pop	ds
ENDIF
	mov	dx, OFFSET message
	mov	ah, DOS_PRINT
	int	21h
IFDEF BC30
	mov	ds, bx
ENDIF
	jmp	NEAR PTR __exit
OVERFLOW@	ENDP
Code_EndS@
	END
