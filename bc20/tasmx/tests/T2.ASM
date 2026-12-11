; T2.ASM: errors, warnings and false conditionals (padtest input for TASMX;
; assembled with /x, it is meant to fail).
	.model	small
	.code
COUNT	=	3
start:	mov	ax, undefined_name
	mov	al, 300
	mov	bx, cl
	add	[bx], 1
	jmp	far_away
	mov	ax, COUNT
if COUNT gt 5
	mov	cx, 1
elseif COUNT eq 3
	mov	cx, 2
else
	mov	cx, 3
endif
	push	cs
	pop	cs
	mov	ds, 1234h
	db	256
	dw	70000h
	mov	ax, [bx+si+di]
	lea	ax, bx
	org	$
dup1:	nop
dup1:	nop
	jmp	short start
	jnz	start
	mov	ax, offset start
	ret
	.data
	db	'unterminated
	end	start
