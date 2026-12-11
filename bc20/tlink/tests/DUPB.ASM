; DUPB.ASM: library module of LIBB; it defines DUPSYM again (padtest input
; for TLINK).
	public	FUNB, DUPSYM
B_TEXT	segment word public 'CODE'
	assume	cs:B_TEXT
FUNB	proc	far
	mov	ax, 2
	ret
FUNB	endp
B_TEXT	ends
B_DATA	segment word public 'DATA'
DUPSYM	dw	2222h
B_DATA	ends
	end
