; opts: /T /ML
; library: OVERLAY
; models: s
; OVRBUFF.ASM: _ovrbuffer, which a program may define itself.

_DATA	SEGMENT	WORD PUBLIC 'DATA'
	PUBLIC	__ovrbuffer
__ovrbuffer	dw	0	; paragraphs of the overlay buffer; 0: twice the largest overlay
_DATA	ENDS
	END
