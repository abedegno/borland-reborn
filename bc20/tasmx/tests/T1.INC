; T1.INC: equates and a macro for T1.ASM (padtest input)
EXTRA_VALUE	equ	1234h
BUFSIZE		=	40h

SETREG	macro	reg, val
	ifidn	<val>, <0>
	xor	reg, reg
	else
	mov	reg, val
	endif
	endm
