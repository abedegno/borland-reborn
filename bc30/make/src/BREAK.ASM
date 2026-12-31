; BREAK.ASM: Ctrl-Break sets break_pressed instead of ending MAKE. The code and the data are REAL segments in MAKE.DEF: DOS
; calls the handler from real mode.
		.286p
BREAK_INT	equ	23h

BREAK_DATA	segment	word public 'FAR_DATA'
		public	_break_pressed
_break_pressed	dw	0
old_break	dd	0		; the old handler
BREAK_DATA	ends

BREAK_CODE	segment	word public 'CODE'
		assume	cs:BREAK_CODE, ds:BREAK_DATA
		public	_hook_ctrl_break, _restore_ctrl_break

_hook_ctrl_break proc	far
		push	ds
		mov	ax, BREAK_DATA
		mov	ds, ax
		mov	ax, 3500h
		or	al, BREAK_INT
		int	21h
		mov	word ptr old_break+2, es
		mov	word ptr old_break, bx
		mov	ax, es
		mov	ax, cs
		mov	dx, offset ctrl_break
		push	cs
		pop	ds
		mov	ax, 2500h
		or	al, BREAK_INT
		int	21h
		pop	ds
		ret
_hook_ctrl_break endp

ctrl_break	proc	far
		push	ds
		push	ax
		mov	ax, BREAK_DATA
		mov	ds, ax
		mov	_break_pressed, -1
		pop	ax
		pop	ds
		iret
ctrl_break	endp

; bug: the old handler's offset is loaded, and then the new one's over it: its segment with ctrl_break's offset is set
_restore_ctrl_break proc far
		push	ds
		mov	ax, BREAK_DATA
		mov	ds, ax
		mov	ax, word ptr old_break+2
		mov	dx, word ptr old_break
		mov	dx, offset ctrl_break
		mov	ds, ax
		mov	ax, 2500h
		or	al, BREAK_INT
		int	21h
		pop	ds
		ret
_restore_ctrl_break endp
BREAK_CODE	ends
		end
