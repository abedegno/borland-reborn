; STUB.ASM: the DOS program at the front of WRSETUP.EXE and WREMOTE.EXE, as in every program that is linked with
; the WINSTUB.EXE of Microsoft's Windows development kit. DOS runs it when the program is started from
; the DOS prompt. It prints a message and stops with exit code 1.

CR		equ	13
LF		equ	10

DOS_PRINT	equ	9		; INT 21h functions
DOS_EXIT	equ	4Ch

CODE	segment para public 'CODE'
	assume	cs:CODE, ds:CODE
START:	call	PRINT			; the message's address is the return address
	db	'This program requires Microsoft Windows.', CR, LF, '$'
	db	40 dup (' ')
PRINT:	pop	dx
	push	cs
	pop	ds
	mov	ah, DOS_PRINT
	int	21h
	mov	ax, DOS_EXIT*256+1
	int	21h
CODE	ends
	end	START
