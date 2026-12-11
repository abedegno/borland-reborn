; WINSTUB.ASM: the DOS stub of WINAPP (padtest input for TLINK).
_TEXT	segment para public 'CODE'
	assume	cs:_TEXT, ds:_TEXT
start:	push	cs
	pop	ds
	mov	dx, offset msg
	mov	ah, 9
	int	21h
	mov	ax, 4C01h
	int	21h
msg	db	'This program requires Microsoft Windows.', 13, 10, '$'
_TEXT	ends
STK	segment para stack 'STACK'
	db	80h dup (?)
STK	ends
	end	start
