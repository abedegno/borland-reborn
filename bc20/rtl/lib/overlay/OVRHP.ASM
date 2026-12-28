; opts: /T /ML
; library: OVERLAY
; models: s
; OVRHP.ASM: a far procedure that does nothing, the overlay manager's hook until a program sets one.

_TEXT	SEGMENT BYTE PUBLIC 'CODE'
	ASSUME	CS:_TEXT
	PUBLIC	__FAR_RETURN
__FAR_RETURN	PROC	FAR
	ret
__FAR_RETURN	ENDP
_TEXT	ENDS
	END
