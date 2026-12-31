; T5.ASM: what TASM 3.0 added: objects with virtual methods, enumerations, type definitions,
; tables, WHILE and GOTO in macros, macro arguments with a type, the flag and field instructions
	ideal
	model	small, pascal
	p386
	locals

enum	COLOUR	RED, GREEN = 5, BLUE
typedef	COUNT	word
record	STATUS	READY:1, MODE:3, LEVEL:4

global	shapeInit:proc, shapeArea:proc, boxInit:proc, boxArea:proc

struc	SHAPE	global method {
	init:word = shapeInit
	virtual area:word = shapeArea
	virtual kind:word = shapeKind
	}
	x	dw	?
	y	COUNT	?
	paint	COLOUR	?
ends	SHAPE

struc	BOX	SHAPE method {
	init:word = boxInit
	virtual area:word = boxArea
	}
	w	dw	?
	h	dw	?
ends	BOX

	dataseg
	tblinst
one	BOX	{ x = 1, y = 2, paint = BLUE, w = 3, h = 4 }
flags	STATUS	<1, 2, 3>
wide	dd	12345678h

macro	fill	count:req, value:=<0>, rest:rest
	local	n
	n = 0
	while	n lt count
	dw	value + n
	n = n + 1
	endm
	ifnb	<rest>
	db	rest
	endif
endm

macro	skipodd	n
	if	n and 1
	goto	done
	endif
	dw	n
:done
endm

	fill	4, 10
	fill	2, , 1, 2, 3
	skipodd	3
	skipodd	4

	codeseg
proc	shapeKind near
	arg	@@self:word
	mov	ax, 1
	ret
endp
proc	shapeInit near
	arg	@@self:word
	uses	si
	mov	si, [@@self]
	tblinit	SHAPE ptr si
	ret
endp
proc	shapeArea near
	arg	@@self:word
	xor	ax, ax
	ret
endp
proc	boxInit near
	arg	@@self:word
	uses	si
	mov	si, [@@self]
	call	si method SHAPE:init pascal, si
	tblinit	BOX ptr si
	ret
endp
proc	boxArea near
	arg	@@self:word
	local	@@total:word:4
	uses	si
	mov	si, [@@self]
	mov	ax, [(BOX ptr si).w]
	mul	[(BOX ptr si).h]
	ret
endp

start:	mov	ax, @data
	mov	ds, ax
	mov	si, offset one
	call	si method BOX:init pascal, si
	ifdef	VIRTUALS		; Borland's TASM 3.0 gives an error for each of these
	call	si method BOX:area uses bx pascal, si
	call	si method BOX:kind pascal, si
	endif
	testflag	[word flags], 100h
	setflag		[wide], 80h
	maskflag	[wide], 0FFFFFF00h
	flipflag	[wide], 1000000h
	setfield	MODE [flags], bl
	getfield	LEVEL bl, [flags]
	fastimul	ax, bx, 10
	imul	eax, [wide], 7
	enter	200h, 0
	leave
	exitcode	3
	end	start
