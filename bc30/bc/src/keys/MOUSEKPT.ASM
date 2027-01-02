; /* in 3.0: 8 at 004E */
; /* opts: /ml */
; MOUSEKPT.ASM: asks the mouse driver for its state and gives it back (for MOUSE.C). The driver works in real mode, so the buffer is in a
; segment below 1 MB (spelled as C writes the name of a variable here). MOUSE.C copies it from there and to there
	.286p
	public	_saveMouseState, _restoreMouseState

MOUSE_DRIVER	equ	33h
SAVE_STATE	equ	16h
RESTORE_STATE	equ	17h

; DOS and the mouse driver can reach it in real mode: it is in the segment of the critical errors and of the debugger
MOUSE_DATA	segment	word public 'FAR_DATA'
	public	MOUSESTATEBUFFER
MOUSESTATEBUFFER db	300h dup (0)
MOUSE_DATA	ends

CODE	segment	word public 'CODE'
	assume	cs: CODE

; void cdecl far saveMouseState(void far *unused);
_saveMouseState	proc	far
	mov	ax, seg MOUSESTATEBUFFER
	mov	ds, ax			; not needed, and DS keeps this value for the caller
	mov	ax, seg MOUSESTATEBUFFER
	mov	es, ax
	mov	dx, offset MOUSESTATEBUFFER
	mov	ax, SAVE_STATE
	push	si
	push	di
	cld
	int	MOUSE_DRIVER
	pop	di
	pop	si
	ret
_saveMouseState	endp

; void cdecl far restoreMouseState(void far *unused);
_restoreMouseState	proc	far
	mov	ax, seg MOUSESTATEBUFFER
	mov	es, ax
	mov	dx, offset MOUSESTATEBUFFER
	mov	ax, RESTORE_STATE
	push	si
	push	di
	cld
	int	MOUSE_DRIVER
	pop	di
	pop	si
	ret
_restoreMouseState	endp
CODE	ends
	end
