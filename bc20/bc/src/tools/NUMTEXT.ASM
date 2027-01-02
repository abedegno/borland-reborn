; /* target: seg056 */
; /* place: CODE_40 seg056:0002 */
; /* place: _DATA DS:29F4 */
; /* opts: /mu */
; /* in 3.0: 55 at 006E */
; NUMTEXT.ASM: numbers as text, for the status line and the boxes.  The functions of the compiler's own file bcc/src/rtl/RLTOA.ASM,
; which are linked behind these, do the same work.
;
; void unsignedLongText(unsigned long value, char far *text)
; void longText(long value, char far *text)
; void unsignedText(unsigned value, char far *text)
; void numberText(int value, char far *text)
; void hexText(unsigned value, char far *text)		always four digits
	locals
DGROUP	group	_DATA
_DATA	segment	word public 'DATA'
hexDigits	db	'0123456789ABCDEF'
_DATA	ends

valueHigh	equ	<word ptr [bp+0ch]>
value	equ	<word ptr [bp+0ah]>
text	equ	<dword ptr [bp+6]>

CODE_40	segment	byte public 'CODE'
	assume	cs:CODE_40, ds:DGROUP
	public	unsignedLongText, longText, unsignedText, numberText, hexText

; DX:AX = DX:AX / 10, SI = the digit that is left
divideBy10	proc	near
	xor	si, si
	xor	di, di
	mov	bx, 10
	cmp	dx, bx
	jae	@@long
	div	bx
	xchg	si, dx
	jmp	short @@leave
@@long:
	mov	cx, 32			; one bit after the other
@@next:
	shl	ax, 1
	rcl	dx, 1
	rcl	si, 1
	rcl	di, 1
	test	di, di
	jne	@@fits
	cmp	si, bx
	jb	@@bit
@@fits:
	sub	si, bx
	sbb	di, 0
	inc	ax
@@bit:
	loop	@@next
@@leave:
	ret
divideBy10	endp

; the digits of DX:AX to ES:DI, the last one first; then they change places
putUnsigned	proc	near
	push	bp
	cld
	mov	byte ptr es:[di], 0
	xor	bp, bp
@@next:
	mov	bx, ax
	or	bx, dx
	je	@@digits
	push	di
	call	divideBy10
	pop	di
	add	si, '0'
	mov	es:[di], si		; the word has a 0 behind the digit, the end of the text
	inc	di
	inc	bp
	jmp	@@next
@@digits:
	or	bp, bp			; none: the number was 0
	jne	@@reverse
	mov	word ptr es:[di], '0'
	inc	di
	inc	bp
@@reverse:
	mov	bx, bp
	sub	di, bx
	dec	bx
	jmp	short @@enough
@@swap:
	mov	al, es:[di]
	xchg	al, es:[bx+di]
	stosb
	dec	bx
	dec	bx
@@enough:
	jg	@@swap
	pop	bp
	ret
putUnsigned	endp

; the same for a number with a sign
putSigned	proc	near
	or	dx, dx
	jns	@@positive
	mov	byte ptr es:[di], '-'
	inc	di
	not	dx
	not	ax
	add	ax, 1
	adc	dx, 0
@@positive:
	jmp	putUnsigned
putSigned	endp

unsignedLongText	proc	far
	push	bp
	mov	bp, sp
	push	si
	push	di
	push	ds
	push	es
	mov	ax, value
	mov	dx, valueHigh
	les	di, text
	call	putUnsigned
	pop	es
	pop	ds
	pop	di
	pop	si
	pop	bp
	ret	8
unsignedLongText	endp

longText	proc	far
	push	bp
	mov	bp, sp
	push	si
	push	di
	push	ds
	push	es
	mov	ax, value
	mov	dx, valueHigh
	les	di, text
	call	putSigned
	pop	es
	pop	ds
	pop	di
	pop	si
	pop	bp
	ret	8
longText	endp

unsignedText	proc	far
	push	bp
	mov	bp, sp
	push	si
	push	di
	push	ds
	push	es
	xor	dx, dx
	les	di, text
	mov	ax, value
	call	putUnsigned
	pop	es
	pop	ds
	pop	di
	pop	si
	pop	bp
	ret	6
unsignedText	endp

numberText	proc	far
	push	bp
	mov	bp, sp
	push	si
	push	di
	push	ds
	push	es
	les	di, text
	mov	ax, value
	cwd
	call	putSigned
	pop	es
	pop	ds
	pop	di
	pop	si
	pop	bp
	ret	6
numberText	endp

hexText	proc	far
	push	bp
	mov	bp, sp
	push	si
	push	di
	cld
	les	di, text
	mov	si, value
	mov	dx, 4
@@next:
	mov	cl, 4			; the highest four bits come to the lowest place
	rol	si, cl
	mov	bx, si
	and	bx, 0fh
	mov	al, hexDigits[bx]
	stosb
	dec	dx
	jne	@@next
	mov	al, 0
	stosb
	pop	di
	pop	si
	pop	bp
	ret	6
hexText	endp

CODE_40	ends
	end
