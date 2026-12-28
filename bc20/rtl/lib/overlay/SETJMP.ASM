; opts: /T /ML
; library: OVERLAY
; models: s
; SETJMP.ASM: setjmp and longjmp for a program with overlays, in place of C?.LIB's. One module serves
; every memory model: it looks at _MMODEL when it runs. A return address in an overlay is kept as the
; overlay's header, since its code may be elsewhere, or not in memory, when longjmp comes.

	LOCALS
FCODE	equ	8000h			; _MMODEL: far code
FDATA	equ	4000h			; far data

	EXTRN	__ISOVERLAYMOD:FAR, __CHECKSTACK:FAR, __CHECKOVERLAY:FAR

_TEXT	SEGMENT BYTE PUBLIC 'CODE'
	ASSUME	CS:_TEXT
	EXTRN	__MMODEL:WORD
	PUBLIC	_setjmp, _longjmp

jumpBuffer	STRUC			; jmp_buf
j_sp	dw	?
j_ss	dw	?
j_flag	dw	?
j_cs	dw	?			; a code segment, or an overlay's header
j_ip	dw	?
j_bp	dw	?
j_di	dw	?
j_es	dw	?
j_si	dw	?
j_ds	dw	?
jumpBuffer	ENDS

; the stack once a near return address has been made far
frame	STRUC
f_bp	dw	?
f_ip	dw	?
f_cs	dw	?
f_buffer	dw	?		; jmp_buf *: near or far
f_value	dw	?			; longjmp's value, when the buffer's pointer is near
frame	ENDS

; int setjmp(jmp_buf buffer): saves where the caller is; returns 0, and later longjmp's value.
; It returns with retf in every model, the caller's CS pushed for a near call.
_setjmp	PROC	FAR
	pushf
	pop	bx			; the flags
	pop	ax			; the return offset
	test	cs:__MMODEL, FCODE
	jne	@@far
	push	cs
@@far:
	pop	dx			; the return segment
	push	dx
	push	ax
	push	bp
	mov	bp, sp
	mov	dx, es
	mov	cx, di
	mov	di, [bp].f_buffer
	test	cs:__MMODEL, FDATA
	je	@@near_buffer
	mov	es, word ptr [bp].f_buffer+2
	jmp	short @@save
@@near_buffer:
	push	ds
	pop	es
@@save:
	cld
	lea	ax, [bp].f_buffer
	stosw				; j_sp: as it is after the return
	mov	ax, ss
	stosw				; j_ss
	xchg	bx, ax
	stosw				; j_flag
	mov	ax, [bp].f_cs
	call	__ISOVERLAYMOD		; j_cs: the header, if the caller is in an overlay
	jnc	@@segment
	mov	ax, [bp].f_cs
@@segment:
	stosw
	mov	ax, [bp].f_ip
	stosw				; j_ip
	mov	ax, [bp].f_bp
	stosw				; j_bp
	mov	ax, cx
	stosw				; j_di
	mov	ax, dx
	stosw				; j_es
	xchg	si, ax
	stosw				; j_si
	xchg	si, ax
	mov	ax, ds
	stosw				; j_ds
	mov	es, dx
	mov	di, cx
	xor	ax, ax
	pop	bp
	ret
_setjmp	ENDP

; void longjmp(jmp_buf buffer, int value): goes back to where setjmp was called, which now returns
; value, or 1 for 0.
_longjmp	PROC	FAR
	pop	ax
	test	cs:__MMODEL, FCODE
	jne	@@far
	push	cs
@@far:
	pop	dx
	push	dx
	push	ax
	push	bp
	mov	bp, sp
	mov	si, [bp].f_buffer
	lea	bx, [bp].f_value
	test	cs:__MMODEL, FDATA
	je	@@near_buffer
	mov	ds, word ptr [bp].f_buffer+2
	inc	bx			; the value is after the pointer's segment
	inc	bx
@@near_buffer:
	mov	di, ss:[bx]
	cmp	di, 1			; 0 becomes 1
	adc	di, 0
	cld
	mov	cx, [si].j_bp
	call	__CHECKSTACK		; the frames up to CX go: forget their overlays
	lodsw				; j_sp
	cli
	mov	ss, [si]		; j_ss
	mov	sp, ax
	sti
	lodsw
	lodsw				; j_flag
	push	ax
	lodsw				; j_cs
	push	ax
	lodsw				; j_ip
	push	ax
	lodsw				; j_bp
	xchg	bp, ax
	call	__CHECKOVERLAY		; loads the overlay, and changes the pushed j_cs to its code
	lodsw				; j_di
	xchg	di, dx
	xchg	di, ax
	lodsw				; j_es
	mov	es, ax
	lodsw				; j_si
	mov	ds, [si]		; j_ds
	xchg	si, ax
	xchg	dx, ax
	iret
_longjmp	ENDP
_TEXT	ENDS
	END
