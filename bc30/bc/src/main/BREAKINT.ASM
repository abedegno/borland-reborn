; /* in 3.0: 6 at 0000 */
; /* opts: /ml */
; BREAKINT.ASM: Ctrl-Break only sets a variable; breakPressed() in CTRLBRK.C looks at it. The BIOS can call the handler in real mode, therefore
; the code and the variables are in segments that do not move
BREAK_KEY	equ	1Bh
BIOS_DATA	equ	40h
bios_break	equ	71h			; in BIOS_DATA: bit 7 is 1 after Ctrl-Break

BREAK_DATA	segment	word public 'FAR_DATA'
		public	STOPSEEN
STOPSEEN	dw	0			; Ctrl-Break was pressed, and breakPressed() has not been asked since
old_handler	dd	0
BREAK_DATA	ends

BREAK_CODE	segment	word public 'CODE'
		assume	cs:BREAK_CODE, ds:BREAK_DATA
		public	_catchBreakKey, _releaseBreakKey

; void cdecl catchBreakKey(void far *unused)
_catchBreakKey	proc	far
		push	ds
		mov	ax, BREAK_DATA
		mov	ds, ax
		mov	ax, 3500h + BREAK_KEY
		int	21h
		mov	word ptr old_handler+2, es
		mov	word ptr old_handler, bx
		mov	ax, es
		mov	ax, cs
		mov	dx, offset break_handler
		push	cs
		pop	ds
		mov	ax, 2500h + BREAK_KEY
		int	21h
		pop	ds
		ret
_catchBreakKey	endp

break_handler	proc	far
		push	es
		push	bx
		push	ds
		push	ax
		mov	ax, BREAK_DATA
		mov	ds, ax
		mov	STOPSEEN, 1
		mov	ax, BIOS_DATA
		mov	es, ax
		mov	bx, bios_break
		and	byte ptr es:[bx], 7Fh
		pop	ax
		pop	ds
		pop	bx
		pop	es
		iret
break_handler	endp

; void cdecl releaseBreakKey(void far *unused)
_releaseBreakKey proc	far
		push	ds
		mov	ax, BREAK_DATA
		mov	ds, ax
		mov	ax, word ptr old_handler+2
		mov	dx, word ptr old_handler
		mov	ds, ax
		mov	ax, 2500h + BREAK_KEY
		int	21h
		pop	ds
		ret
_releaseBreakKey endp
BREAK_CODE	ends
		end
