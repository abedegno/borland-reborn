; DUPA.ASM: library module of LIBA (padtest input for TLINK).
	public	FUNA, DUPSYM
A_TEXT	segment word public 'CODE'
	assume	cs:A_TEXT
FUNA	proc	far
	mov	ax, 1
	ret
FUNA	endp
A_TEXT	ends
A_DATA	segment word public 'DATA'
DUPSYM	dw	1111h
A_DATA	ends
	end
