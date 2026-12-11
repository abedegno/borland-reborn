; COMLIB.ASM: a second module of COMPROG (padtest input for TLINK).
CODE	segment byte public 'CODE'
	assume	cs:CODE
	public	print
print	proc	near
	mov	ah, 9
	int	21h
	ret
print	endp
	public	endprog
endprog	label	byte
CODE	ends
	end
