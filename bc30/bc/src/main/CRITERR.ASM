; /* in 3.0: 7 at 0000 */
; /* opts: /ml */
; CRITERR.ASM: a critical error (INT 24h) that DOS reports in real mode goes to the handler of protected mode, by a real mode call-back of the
; DPMI server. ERRORBOX.C has the handler
CRITICAL_ERROR	equ	24h
DPMI		equ	31h
GET_REAL	equ	200h
SET_REAL	equ	201h
GET_PROTECTED	equ	204h
NEW_CALLBACK	equ	303h
FREE_CALLBACK	equ	304h

; the registers of real mode, as the DPMI server keeps them
real_registers	struc
real_di		dd	0
real_si		dd	0
real_bp		dd	0
		dd	0
real_bx		dd	0
real_dx		dd	0
real_cx		dd	0
real_ax		dd	0
real_flags	dw	0
real_es		dw	0
real_ds		dw	0
real_fs		dw	0
real_gs		dw	0
real_ip		dw	0
real_cs		dw	0
real_sp		dw	0
real_ss		dw	0
real_registers	ends

DGROUP		group	_DATA

_DATA		segment	word public 'DATA'
protected_handler dd	0
old_real_handler dd	0
callback	dd	0
_DATA		ends

CRITERR_BSS	segment	para public 'FAR_BSS'
registers	real_registers <>
CRITERR_BSS	ends

CRITERR_CODE	segment	word public 'CODE'
		assume	cs:CRITERR_CODE, ds:DGROUP
		public	CATCHREALERROR, RELEASEREALERROR

; the server comes here with the stack of real mode at ds:si and `registers' at es:di. What INT has put on that stack is taken from it: the
; server goes back to there
from_real_mode	proc	far
		cld
		lodsw
		mov	word ptr es:[di].real_ip, ax
		lodsw
		mov	word ptr es:[di].real_cs, ax
		lodsw
		mov	word ptr es:[di].real_flags, ax
		add	es:[di].real_sp, 6
		push	ds
		push	es
		mov	ax, DGROUP
		mov	ds, ax
		mov	ax, word ptr es:[di].real_ax
		mov	bp, word ptr es:[di].real_bp
		mov	si, word ptr es:[di].real_si
		mov	di, word ptr es:[di].real_di
		pushf
		call	protected_handler
		pop	es
		pop	ds
		mov	di, offset registers
		mov	word ptr es:[di].real_ax, ax
		iret
from_real_mode	endp

CATCHREALERROR	proc	far
		push	ds
		push	si
		push	di
		mov	ax, GET_REAL
		mov	bl, CRITICAL_ERROR
		int	DPMI
		mov	word ptr old_real_handler, dx
		mov	word ptr old_real_handler+2, cx
		mov	ax, GET_PROTECTED
		mov	bl, CRITICAL_ERROR
		int	DPMI
		mov	word ptr protected_handler, dx
		mov	word ptr protected_handler+2, cx
		push	ds
		mov	ax, NEW_CALLBACK
		push	cs
		pop	ds
		mov	si, offset from_real_mode
		mov	di, seg registers
		mov	es, di
		mov	di, offset registers
		int	DPMI
		pop	ds
		jc	no_callback
		mov	word ptr callback, dx
		mov	word ptr callback+2, cx
		mov	ax, SET_REAL
		mov	bl, CRITICAL_ERROR
		int	DPMI
		pop	di
		pop	si
		pop	ds
		ret

no_callback:	int	3				; a breakpoint of the authors' is still here
		pop	di
		pop	si
		pop	ds
		ret
CATCHREALERROR	endp

RELEASEREALERROR proc	far
		mov	dx, word ptr old_real_handler
		mov	cx, word ptr old_real_handler+2
		mov	ax, SET_REAL
		mov	bl, CRITICAL_ERROR
		int	DPMI
		mov	dx, word ptr callback
		mov	cx, word ptr callback+2
		mov	ax, FREE_CALLBACK
		int	DPMI
		ret
RELEASEREALERROR endp
CRITERR_CODE	ends
		end
