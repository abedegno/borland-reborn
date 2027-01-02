; /* in 3.0: 8 at 0000 */
; /* opts: /ml */
; EXTENDER.ASM: answers a question of Borland's DOS extender, interrupt 2Fh with AX = 0FB42h and BX = 0Ah, as long as the IDE runs
; (inferred: whether another program may start that uses the extender, too; the answer is always the same)
MULTIPLEX	equ	2Fh
EXTENDER	equ	0FB42h		; AX: this is for the extender
QUESTION	equ	0Ah		; BX

EXTENDER_TEXT	segment	byte public 'CODE'
		assume	cs:EXTENDER_TEXT, ds:nothing

old_handler	dd	0

handler		proc	far
	cmp	ax, EXTENDER
	jne	@@other
	cmp	bx, QUESTION
	jne	@@other
	mov	dx, 1
	mov	ax, 0
	iret
@@other:
	jmp	old_handler
handler		endp

; void far cdecl catchExtender(void far *unused)
public		_catchExtender
_catchExtender	proc	far
	push	es
	push	ds
	mov	ax, 3500h + MULTIPLEX
	int	21h
	mov	word ptr old_handler, bx
	mov	word ptr old_handler+2, es
	push	cs
	pop	ds
	mov	dx, offset handler
	mov	ax, 2500h + MULTIPLEX
	int	21h
	pop	ds
	pop	es
	ret
_catchExtender	endp

; void far cdecl releaseExtender(void far *unused)
public		_releaseExtender
_releaseExtender proc	far
	mov	bx, ds
	mov	dx, word ptr old_handler
	mov	ax, word ptr old_handler+2
	mov	ds, ax
	mov	ax, 2500h + MULTIPLEX
	int	21h
	mov	ds, bx
	ret
_releaseExtender endp

EXTENDER_TEXT	ends
		end
