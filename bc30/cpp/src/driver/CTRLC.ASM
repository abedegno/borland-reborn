; segment: 2 at 0000
; in BCC: 4 at 0000
; opts: /ml /o
; CTRLC.ASM: Ctrl-C only sets a variable here; the scanner looks at it at the end of every line and stops the program then. The
; code and the data are REAL segments in CPP.DEF: DOS calls the handler from real mode.
		.286p
CTRL_C		equ	23h

CTRLC_DATA	segment	word public 'FAR_DATA'
		public	CTRL_C_PRESSED
CTRL_C_PRESSED	dw	0
old_handler	dd	0
CTRLC_DATA	ends

CTRLC_CODE	segment	word public 'CODE'
		assume	cs:CTRLC_CODE, ds:CTRLC_DATA
		public	_hook_ctrl_c, _restore_ctrl_c

_hook_ctrl_c proc far
		push	ds
		mov	ax, CTRLC_DATA
		mov	ds, ax
		mov	ax, 3500h
		or	al, CTRL_C
		int	21h
		mov	word ptr old_handler+2, es
		mov	word ptr old_handler, bx
		mov	ax, es
		mov	ax, cs
		mov	dx, offset ctrl_c_handler
		push	cs
		pop	ds
		mov	ax, 2500h
		or	al, CTRL_C
		int	21h
		pop	ds
		ret
_hook_ctrl_c endp

ctrl_c_handler	proc	far
		push	ds
		push	ax
		mov	ax, CTRLC_DATA
		mov	ds, ax
		mov	CTRL_C_PRESSED, -1
		pop	ax
		pop	ds
		iret
ctrl_c_handler	endp

; bug: the old handler's offset is loaded, and then the new one's over it: its segment with ctrl_c_handler's offset is set
_restore_ctrl_c proc far
		push	ds
		mov	ax, CTRLC_DATA
		mov	ds, ax
		mov	ax, word ptr old_handler+2
		mov	dx, word ptr old_handler
		mov	dx, offset ctrl_c_handler
		mov	ds, ax
		mov	ax, 2500h
		or	al, CTRL_C
		int	21h
		pop	ds
		ret
_restore_ctrl_c endp
CTRLC_CODE	ends
		end
