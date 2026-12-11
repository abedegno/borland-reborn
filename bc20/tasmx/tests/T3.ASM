; T3.ASM: .model large,c procedures with arguments, locals and USES, Ideal mode,
; ELSEIF chains, .fardata and real numbers (padtest input for TASMX).
	.model	large, c

LEVEL	=	2

	.data
counter	dw	0
pi	dd	3.14159
e	dq	2.718281828459045
big	dt	1.5e300
half	dd	0.5
negval	dq	-12.25

	.fardata
farbuf	db	100 dup (?)
fartext	db	'far data', 0

	.code
	public	sum3, scale

sum3	proc	uses si di, a:word, b:word, c:word
	local	t:word, u:dword
	mov	ax, a
	add	ax, b
	add	ax, c
	mov	t, ax
	mov	word ptr u, ax
	mov	word ptr u+2, 0
	mov	si, t
	mov	di, word ptr u
	mov	ax, si
	ret
sum3	endp

scale	proc	far x:dword, n:word
	les	bx, x
	mov	cx, n
if LEVEL eq 1
	shl	word ptr es:[bx], 1
elseif LEVEL eq 2
	shl	word ptr es:[bx], 1
	shl	word ptr es:[bx], 1
elseif LEVEL eq 3
	mov	ax, 8
else
	err
endif
@@loop:	inc	word ptr es:[bx]
	loop	@@loop
	fld	pi
	fmul	half
	fstp	pi
	ret
scale	endp

	ideal
proc	ideal_add
	arg	p:word, q:word
	mov	ax, [p]
	add	ax, [q]
	mov	[counter], ax
	ret
endp	ideal_add

struc	Rec
  first	dw	?
  second	db	?
ends	Rec

proc	ideal_rec
	arg	r:dword
	les	bx, [r]
	mov	ax, [es:bx+Rec.first]
	mov	al, [es:bx+Rec.second]
	ret
endp	ideal_rec
	masm

caller	proc
	call	sum3 c, 1, 2, 3
	push	seg farbuf
	push	offset farbuf
	call	scale
	add	sp, 4
	call	ideal_add, ax, 5
	ret
caller	endp

	end
