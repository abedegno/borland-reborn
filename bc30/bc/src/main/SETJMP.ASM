; /* in 3.0: 12 at 0000 */
; /* opts in 3.0: /ml */
; SETJMP.ASM: the IDE's own setjmp and longjmp, pascal functions. TLINK has nearly the same (bc30/tlink/src/asm/SETJMP.ASM).
; A jump buffer is 10 words: SP and SS as they will be after SET_JUMP returns, the flags, the return address (segment, then
; offset), BP, DI, ES, SI and DS.
		public	SET_JUMP, LONG_JUMP

SETJMP_TEXT	segment	byte public 'CODE'
		assume	cs:SETJMP_TEXT

; int SET_JUMP(void far *buffer): fills the buffer and returns 0
SET_JUMP	proc	far
		push	bp
		mov	bp, sp
		push	si
		push	di
		pushf
		pop	bx
		mov	dx, es
		les	di, [bp+6]		; buffer
		mov	cx, di			; bug (read, not run): DI is lost already, the buffer gets its own offset
		cld
		lea	ax, [bp+6]		; SP after the return, without the argument
		add	ax, 4
		stosw
		mov	ax, ss
		stosw
		xchg	ax, bx			; the flags
		stosw
		mov	ax, [bp+4]		; the return address
		stosw
		mov	ax, [bp+2]
		stosw
		mov	ax, [bp]		; the caller's BP
		stosw
		xchg	ax, cx
		stosw
		mov	ax, dx			; ES
		stosw
		xchg	ax, si
		stosw
		mov	ax, ds
		stosw
		mov	es, dx
		xor	ax, ax
		pop	di
		pop	si
		pop	bp
		ret	4
SET_JUMP	endp

; void LONG_JUMP(void far *buffer, int value): returns from SET_JUMP again with VALUE, or with 1 for 0
LONG_JUMP	proc	far
		push	bp
		mov	bp, sp
		push	si
		push	di
		mov	dx, [bp+6]		; value
		cmp	dx, 1
		adc	dx, 0
		lds	si, [bp+8]		; buffer
		cld
		lodsw
		cli
		mov	ss, [si]
		mov	sp, ax
		sti
		lodsw				; SS again
		lodsw				; flags, segment and offset for the iret
		push	ax
		lodsw
		push	ax
		lodsw
		push	ax
		lodsw
		xchg	ax, bp
		lodsw
		xchg	ax, di
		lodsw
		mov	es, ax
		lodsw
		mov	ds, [si]
		xchg	ax, si
		xchg	ax, dx
		iret
		pop	di			; never reached
		pop	si
		pop	bp
		ret	6
LONG_JUMP	endp
SETJMP_TEXT	ends
		end
