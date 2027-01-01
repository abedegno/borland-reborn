; segment: 2 at 0052
; in BCC: 7 at 0000
; opts: /ml /o
; CRITERR.ASM: when a disk or another device fails, DOS returns an error to the program and does not ask the user. The code
; and the data are REAL segments in CPP.DEF: DOS calls the handler from real mode.
		.286p
CRITICAL_ERROR	equ	24h
FAIL		equ	3		; the handler's answer: the function of DOS fails

CRITERR_DATA	segment	word public 'FAR_DATA'
old_handler	dd	0
CRITERR_DATA	ends

CRITERR_CODE	segment	word public 'CODE'
		assume	cs:CRITERR_CODE, ds:CRITERR_DATA
		public	_hook_critical_error, _restore_critical_error

_hook_critical_error proc far
		push	ds
		mov	ax, CRITERR_DATA
		mov	ds, ax
		mov	ax, 3500h
		or	al, CRITICAL_ERROR
		int	21h
		mov	word ptr old_handler+2, es
		mov	word ptr old_handler, bx
		mov	ax, es
		mov	ax, cs
		mov	dx, offset critical_error
		push	cs
		pop	ds
		mov	ax, 2500h
		or	al, CRITICAL_ERROR
		int	21h
		pop	ds
		ret
_hook_critical_error endp

critical_error	proc	far
		xor	ax, ax
		mov	al, FAIL
		iret
critical_error	endp

; bug: the old handler's offset is loaded, and then the new one's over it: its segment with critical_error's offset is set
_restore_critical_error proc far
		push	ds
		mov	ax, CRITERR_DATA
		mov	ds, ax
		mov	ax, word ptr old_handler+2
		mov	dx, word ptr old_handler
		mov	dx, offset critical_error
		mov	ds, ax
		mov	ax, 2500h
		or	al, CRITICAL_ERROR
		int	21h
		pop	ds
		ret
_restore_critical_error endp
CRITERR_CODE	ends
		end
