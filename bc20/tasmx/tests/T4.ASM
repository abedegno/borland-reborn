; T4.ASM: explicit segments, groups, ORG, ASSUME, segment overrides and far
; jumps (padtest input for TASMX, assembled with /s /n /zd).
DGRP	group	DSEG1, DSEG2

FSEG	segment para private 'FAR_DATA'
far_data	db	55h
far_word	dw	0AAAAh
	org	20h
far_end	label	byte
FSEG	ends

CSEG	segment para public 'CODE'
	assume	cs:CSEG, ds:DGRP, es:NOTHING
	org	100h
start:	jmp	begin
	org	180h
begin:	mov	ax, DGRP
	mov	ds, ax
	mov	ax, seg far_data
	mov	es, ax
	assume	es:FSEG
	mov	al, far_data
	mov	bx, offset DGRP:word2
	mov	cx, es:far_word
	call	far ptr far_routine
	jmp	far ptr far_routine
	mov	si, offset table
	mov	ax, cs:[table+2]
	ret
table	dw	begin, start, far_return
far_return:
	retf
CSEG	ends

DSEG1	segment word public 'DATA'
word1	dw	1, 2, 3
	org	10h
word2	dw	word1
	even
bytes	db	1, 2, 3
DSEG1	ends

DSEG2	segment word public 'DATA'
word3	dw	DGRP:word1
str2	db	'segment two', 0
DSEG2	ends

CODE2	segment byte public 'CODE'
	assume	cs:CODE2
far_routine	proc	far
	mov	ax, 1
	ret
far_routine	endp
CODE2	ends

STK	segment para stack 'STACK'
	db	100h dup (?)
STK	ends

	end	start
