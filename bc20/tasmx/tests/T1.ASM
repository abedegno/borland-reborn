; T1.ASM: macros (REPT, IRP, LOCAL), structures, records, include files, a
; cross-reference and .386 instructions (padtest input for TASMX).
	include	T1.INC

	.model	small
	.stack	200h

POINT	struc
px	dw	?
py	dw	?
pname	db	8 dup (?)
POINT	ends

FLAGS	record	fa:1, fb:3, fc:4=5

PUSHALL	macro	regs
	irp	r, <regs>
	push	r
	endm
	endm

POPALL	macro	regs
	irp	r, <regs>
	pop	r
	endm
	endm

TABLE	macro	name, count
	local	n
name	label	word
n	=	0
	rept	count
	dw	n*n+1
n	=	n+1
	endm
	endm

COPYSTR	macro	dst, src
	local	again
	mov	si, offset src
	mov	di, offset dst
again:	lodsb
	stosb
	or	al, al
	jnz	again
	endm

	.data
origin	POINT	<1, 2, 'origin'>
pts	POINT	3 dup (<>)
fl	FLAGS	<1, 2>
msg	db	'Hello, world', 13, 10, '$'
name1	db	'name', 0
buf	db	BUFSIZE dup (0)
	TABLE	squares, 10
	TABLE	cubes, 3
ifdef EXTRA
extraw	dw	EXTRA_VALUE
	db	'extra', 0
else
noextra	dw	-1
endif

	.code
start:	mov	ax, @data
	mov	ds, ax
	mov	es, ax
	PUSHALL	<ax, bx, cx, dx>
	mov	ax, origin.px
	add	ax, [pts+size POINT].py
	mov	bl, fl
	and	bl, mask fb
	mov	cl, fb
	shr	bl, cl
	mov	si, offset squares
	mov	cx, width fb
	SETREG	dx, 0
	SETREG	bx, 7
	COPYSTR	buf, name1
	COPYSTR	buf, msg
	POPALL	<dx, cx, bx, ax>
	mov	dx, offset msg
	mov	ah, 9
	int	21h
	call	wide
	mov	ax, 4C00h
	int	21h

	.386
wide	proc	near
	movzx	eax, bx
	shl	eax, 4
	bsf	ecx, eax
	push	fs
	pop	gs
	imul	edx, ecx, 3
	ret
wide	endp

	end	start
