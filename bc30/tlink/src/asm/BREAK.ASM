; BREAK.ASM: Ctrl-Break sets BREAK_PRESSED instead of ending the linker. The segment is REAL in TLINK.DEF: DOS calls
; the handler from real mode.
		.286p

DGROUP		group	_DATA, _BSS
_DATA		segment word public 'DATA'
_DATA		ends
_BSS		segment word public 'BSS'
		public	BREAK_PRESSED
BREAK_PRESSED	dw	?
OLD_BREAK	dd	?		; the old INT 23h handler
_BSS		ends

BREAK_CODE	segment word public 'CODE'
		assume	cs:BREAK_CODE, ds:_BSS
		public	HOOK_CTRL_BREAK, RESTORE_CTRL_BREAK

HOOK_CTRL_BREAK	proc	far
		push	ds
		mov	ax, _BSS
		mov	ds, ax
		mov	ax, 3500h
		or	al, 23h
		int	21h
		mov	word ptr OLD_BREAK+2, es
		mov	word ptr OLD_BREAK, bx
		mov	ax, es
		mov	ax, cs
		mov	dx, offset CTRL_BREAK
		push	cs
		pop	ds
		mov	ax, 2500h
		or	al, 23h
		int	21h
		pop	ds
		ret
HOOK_CTRL_BREAK	endp

CTRL_BREAK	proc	far
		push	ds
		push	ax
		mov	ax, _BSS
		mov	ds, ax
		mov	BREAK_PRESSED, 1
		pop	ax
		pop	ds
		iret
CTRL_BREAK	endp

RESTORE_CTRL_BREAK proc	far
		push	ds
		mov	ax, _BSS
		mov	ds, ax
		mov	ax, word ptr OLD_BREAK+2
		mov	dx, word ptr OLD_BREAK
		mov	ds, ax
		mov	ax, 2500h
		or	al, 23h
		int	21h
		pop	ds
		ret
RESTORE_CTRL_BREAK endp
BREAK_CODE	ends
		end
