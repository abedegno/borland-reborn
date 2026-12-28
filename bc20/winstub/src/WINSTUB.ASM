; WINSTUB.ASM: WINSTUB.EXE, the DOS program at the front of a Windows program. DOS runs it when
; the Windows program is started from the DOS prompt; it prints a message and stops with exit
; code 1. A module definition file names it with STUB 'WINSTUB.EXE'.

CR		equ	13
LF		equ	10

DOS_PRINT	equ	9		; INT 21h functions
DOS_EXIT	equ	4Ch

CODE	segment para public 'CODE'
	assume	cs:CODE, ds:CODE
START:	mov	dx, offset MESSAGE
	push	cs
	pop	ds
	mov	ah, DOS_PRINT
	int	21h
	mov	ax, DOS_EXIT*256+1
	int	21h

MESSAGE	db	'This program must be run under Microsoft Windows.', CR, LF, '$'
CODE	ends

STUB_STACK	segment para stack 'STACK'
	db	256 dup (?)
STUB_STACK	ends
	end	START
