; MAIN.ASM: calls into two libraries that both define DUPSYM, for TLINK /d
; given in TLINK.CFG (padtest input for TLINK).
	extrn	FUNA:far, FUNB:far, DUPSYM:word
_TEXT	segment word public 'CODE'
	assume	cs:_TEXT
start:	call	FUNA
	call	FUNB
	mov	ax, seg DUPSYM
	mov	ds, ax
	mov	ax, DUPSYM
	mov	ax, 4C00h
	int	21h
_TEXT	ends
_STACK	segment para stack 'STACK'
	db	100h dup (?)
_STACK	ends
	end	start
