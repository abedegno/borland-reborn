; SINE.ASM: sines and cosines for the 8514/A driver's pie slices.

	include	BGI.INC

	public	cosine, imageEnd, sine

CODE	segment	para public 'CODE'
	assume	cs:CODE, ds:CODE, es:nothing, ss:nothing

; 32768 * the sine of 0 to 90 degrees, cut off
sines	dw	0, 23Bh, 477h, 6B2h, 8EDh, 0B27h, 0D61h, 0F99h, 11D0h, 1406h
		dw	163Ah, 186Ch, 1A9Ch, 1CCBh, 1EF7h, 2120h, 2348h, 256Ch, 278Dh, 29ACh
		dw	2BC7h, 2DDFh, 2FF3h, 3203h, 340Fh, 3618h, 381Ch, 3A1Ch, 3C17h, 3E0Eh
		dw	4000h, 41ECh, 43D4h, 45B6h, 4793h, 496Ah, 4B3Ch, 4D08h, 4ECDh, 508Dh
		dw	5246h, 53F9h, 55A6h, 574Bh, 58EAh, 5A82h, 5C13h, 5D9Ch, 5F1Fh, 609Ah
		dw	620Dh, 6379h, 64DDh, 6639h, 678Dh, 68D9h, 6A1Dh, 6B59h, 6C8Ch, 6DB7h
		dw	6ED9h, 6FF3h, 7104h, 720Ch, 730Bh, 7401h, 74EFh, 75D3h, 76ADh, 777Fh
		dw	7847h, 7906h, 79BCh, 7A68h, 7B0Ah, 7BA3h, 7C32h, 7CB8h, 7D33h, 7DA5h
		dw	7E0Eh, 7E6Ch, 7EC1h, 7F0Bh, 7F4Ch, 7F83h, 7FB0h, 7FD3h, 7FECh, 7FFBh
		dw	8000h

; the angle is the argument on the stack, in degrees; the caller drops it
angle		equ	word ptr [bp+6]
negative	equ	word ptr [bp]		; not 0: change the sign

; AX:BX = 65536 * the cosine
cosine:
	push	bp
	sub	sp, 2
	mov	bp, sp
	add	angle, 90
	jmp	common

; AX:BX = 65536 * the sine
sine:
	push	bp
	sub	sp, 2
	mov	bp, sp

common:
	mov	negative, 0
	mov	ax, angle
	test	ax, ax
	jge	@@positive
	neg	ax
	not	negative
@@positive:
	xor	dx, dx
	mov	cx, 360
	idiv	cx
	mov	ax, dx
	cmp	ax, 180
	jle	@@half
	sub	ax, 180
	not	negative
@@half:
	cmp	ax, 90
	jle	@@quarter
	neg	ax
	add	ax, 180
@@quarter:
	shl	ax, 1			; one word for each degree
	mov	si, ax
	mov	bx, sines[si]
	xor	ax, ax			; the table has half of it
	clc
	rcl	bx, 1
	rcl	ax, 1
	cmp	negative, 0
	je	@@end
	not	bx
	not	ax
	add	bx, 1
	adc	ax, 0
@@end:
	add	sp, 2
	pop	bp
	ret

; not used: goes on at the procedure number AL (its sign bit is lost) in the table behind the call
choose:
	pop	di
	push	ax
	add	al, al
	xor	ah, ah
	add	di, ax
	pop	ax
	mov	di, [di]
	jmp	di

imageEnd	label	near
CODE	ends

	end
