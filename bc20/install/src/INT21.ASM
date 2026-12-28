; opts: /mx
; INT21.ASM: DOS, called as a far function
_TEXT	segment	byte public 'CODE'
	assume	cs:_TEXT
	public	DOS, DOSFILE

; for reading and writing files
DOSFILE	proc	far
	int	21h
	ret
DOSFILE	endp

; for everything else
DOS	proc	far
	int	21h
	ret
DOS	endp

_TEXT	ends
	end
