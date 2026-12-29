; /* target: seg001 */
; /* tprof: seg001 */
; /* opts: /ml */
; /* at: 03FC */
; OVRHALT.ASM: ends the program when the overlay manager cannot go on. It is part of the library's
; segment, from 03FC to 047B, after the start-up module. The released version has one message; this one
; has an entry for each of three. After it comes OVRHP's one instruction.

STDERR		equ	2
EXIT_CODE	equ	4

	EXTRN	__exit:FAR

DGROUP	GROUP	_DATA
_DATA	SEGMENT	WORD PUBLIC 'DATA'
_DATA	ENDS

_TEXT	SEGMENT	BYTE PUBLIC 'CODE'
	ASSUME	CS:_TEXT
	PUBLIC	__OverlayOddStack, __OverlayReadError, __OverlayHalt, __FAR_RETURN

haltMessage	db	'Runtime overlay error', 13, 10
HALT_SIZE	equ	$ - haltMessage
oddMessage	db	'Runtime overlay error -- SP odd', 13, 10
ODD_SIZE	equ	$ - oddMessage
readMessage	db	'Runtime overlay error 209', 13, 10	; Turbo Pascal's number for this error
READ_SIZE	equ	$ - readMessage

; The three entries are jumped to, and do not return. Each prints its message and ends the program with
; exit code 4.
; __OverlayOddStack: an overlay was called with an odd stack pointer.
__OverlayOddStack	PROC	FAR
	mov	cx, ODD_SIZE
	mov	dx, offset oddMessage
	jmp	short printAndExit
; an overlay could not be read, not even after the file was opened again
__OverlayReadError	LABEL	FAR
	mov	cx, READ_SIZE
	mov	dx, offset readMessage
	jmp	short printAndExit
; an overlay has a fixup that the manager does not know
__OverlayHalt	LABEL	FAR
	mov	cx, HALT_SIZE
	mov	dx, offset haltMessage
printAndExit:
	push	cs
	pop	ds
	mov	ah, 40h			; write to a file
	mov	bx, STDERR
	int	21h
	mov	ax, EXIT_CODE
	push	ax
	mov	ax, DGROUP
	mov	ds, ax
	call	__exit
__OverlayOddStack	ENDP

; OVRHP, a module of its own: the manager's hook until a program sets one.
__FAR_RETURN	PROC	FAR
	ret
__FAR_RETURN	ENDP

; Nothing refers to this one, and the released library does not have it: perhaps an unused procedure of
; the module before or after.
callInt40	PROC	FAR
	int	40h
	ret
callInt40	ENDP
_TEXT	ENDS
	END
