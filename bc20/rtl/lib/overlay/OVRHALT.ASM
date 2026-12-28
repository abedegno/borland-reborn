; opts: /T /ML
; library: OVERLAY
; models: s
; OVRHALT.ASM: ends the program when an overlay cannot be loaded.
	INCLUDE	RULES.ASI

STDERR	equ	2

	EXTRN	__exit:FAR
	EXTRN	_yomError:WORD, _errProc:WORD	; match: declared, not used

Code_Seg@
	PUBLIC	__OverlayHalt

message		db	'Runtime overlay error', 13, 10
MESSAGE_SIZE	equ	$ - message

; prints the message and ends the program with exit code 4. It is jumped to, and does not return.
__OverlayHalt	PROC	FAR
	mov	cx, MESSAGE_SIZE
	mov	dx, offset message
	push	cs
	pop	ds
	mov	ah, 40h			; write to a file
	mov	bx, STDERR
	int	21h
	mov	ax, 4
	push	ax
	mov	ax, DGROUP
	mov	ds, ax
	call	__exit
__OverlayHalt	ENDP
Code_EndS@
	END
