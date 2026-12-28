; opts: /T
; bioskey: the keyboard's BIOS calls. Ctrl-Break (interrupt 1Bh) does nothing while the BIOS has the
; keyboard; afterwards the program's own handler is back.
	LOCALS

GET_VECTOR	EQU	35h		; DOS
SET_VECTOR	EQU	25h
CTRL_BREAK	EQU	1Bh

_TEXT	SEGMENT BYTE PUBLIC 'CODE'
	ASSUME	CS:_TEXT

; int bioskey(int cmd)
; cmd 0: waits for a key; 1: looks whether there is one, and gives 0 if not; 2: the shift keys
	PUBLIC	_bioskey
_bioskey	PROC	FAR
cmd	EQU	BYTE PTR [bp+6]
	push	bp
	mov	bp, sp
	push	ds
	push	es
	jmp	SHORT @@start
@@ignore:
	iret
@@start:
	mov	ah, GET_VECTOR
	mov	al, CTRL_BREAK
	int	21h			; es:bx = the program's handler
	push	cs
	pop	ds
	mov	dx, OFFSET @@ignore
	mov	ah, SET_VECTOR
	mov	al, CTRL_BREAK
	int	21h
	mov	ah, cmd
	int	16h
	jnz	@@done
	cmp	cmd, 1
	jne	@@done
	xor	ax, ax			; no key
@@done:
	xchg	cx, ax
	push	es
	pop	ds
	mov	dx, bx
	mov	ah, SET_VECTOR
	mov	al, CTRL_BREAK
	int	21h
	pop	es
	pop	ds
	xchg	cx, ax
	pop	bp
	ret
_bioskey	ENDP
_TEXT	ENDS
	END
