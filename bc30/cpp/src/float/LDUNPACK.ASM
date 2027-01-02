; segment: 17 at 0B3E
; in BCC: 2 at 2CEB
; opts: /ml
; in the IDE: 64 at 0E20
; LDUNPACK.ASM: a long double at ds:si to the form LDARITH.ASM works with, at ss:di: the mantissa, then the exponent, then a
; word for the sign, 0 or 1. Keeps si; es becomes ss.

CODE9		segment byte public 'CODE'
		assume	cs:CODE9

		public	RTL_LDOUBLE_UNPACK

RTL_LDOUBLE_UNPACK	proc	near
		push	bp
		mov	bp,sp
		push	si
		push	ss
		pop	es
		sub	dx,dx
		cld
		mov	cx,4
		rep movsw			; mantissa
		lodsw				; sign and exponent
		shl	ax,1
		rcl	dx,1			; dx = sign
		shr	ax,1
		stosw				; exponent
		xchg	ax,dx
		stosw				; sign
		pop	si
		pop	bp
		ret
RTL_LDOUBLE_UNPACK	endp

CODE9		ends

DGROUP		group	_DATA,_BSS
_DATA		segment word public 'DATA'
_DATA		ends
_BSS		segment word public 'BSS'
_BSS		ends
		end
