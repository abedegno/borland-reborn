; HEADER.ASM: the start of a .BGI file, 0A0h bytes. The image that is loaded and called follows it.

	include	BGI.INC

VersionText	macro	name
	db	'BGI Device Driver (', name, ') 2.00 - Mar 21 1988', 13, 10
	db	'Copyright (c) 1987,1988 Borland International', 13, 10
	db	0, 1Ah				; TYPE stops here
	endm

HEADER	segment	para public 'HEADER'
	assume	cs:HEADER

start:
	db	'pk', 8, 8
	if	DRIVER eq D_CGA
	VersionText	'CGA'
	elseif	DRIVER eq D_EGAVGA
	VersionText	'EGAVGA'
	elseif	DRIVER eq D_IBM8514
	VersionText	'IBM8514'
	elseif	DRIVER eq D_HERC
	VersionText	'HERC'
	elseif	DRIVER eq D_ATT
	VersionText	'ATT'
	else
	VersionText	'PC3270'
	endif
	dw	HEADER_SIZE
	dw	DRIVER
	dw	offset imageEnd			; the image's size
	db	2, 0				; version 2.00
	db	1, 1				; the library's lowest version that can use it (1.0x)

	org	start+80h			; what the library reads: the same again, and the name
	dw	HEADER_SIZE
	dw	DRIVER
	dw	offset imageEnd
	db	2, 0
	db	1, 1
	if	DRIVER eq D_CGA
	db	3, 'CGA'
	elseif	DRIVER eq D_EGAVGA
	db	6, 'EGAVGA'
	elseif	DRIVER eq D_IBM8514
	db	7, 'IBM8514'
	elseif	DRIVER eq D_HERC
	db	4, 'HERC'
	elseif	DRIVER eq D_ATT
	db	3, 'ATT'
	else
	db	6, 'PC3270'
	endif

	org	start+HEADER_SIZE
HEADER	ends

CODE	segment	para public 'CODE'
	extrn	imageEnd:near
CODE	ends

	end	start
