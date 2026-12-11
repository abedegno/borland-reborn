; COMPROG.ASM: a .COM program for TLINK /t (padtest input for TLINK).
CODE	segment byte public 'CODE'
	assume	cs:CODE, ds:CODE, es:CODE, ss:CODE
	org	100h
start:	mov	dx, offset msg
	call	print
	mov	si, offset table
	mov	cx, 4
@@1:	lodsw
	loop	@@1
	mov	ax, 4C00h
	int	21h
	extrn	print:near, endprog:byte
msg	db	'padtest .COM', 13, 10, '$'
table	dw	start, msg, table, endprog
CODE	ends
	end	start
