; MESSAGE.ASM: EXPAND_MESSAGE, which puts the shared fragments into a message. This module is the
; first in the link, so its segment lines also give the order of the segments.
	.286p
	locals
	include	RECORDS.INC
	include	CONST.INC
	include	ERRNUM.INC
	public	EXPAND_MESSAGE
SEG1	segment byte public 'CODE'
SEG1	ends
SEG2	segment byte public 'CODE'
SEG2	ends
SEG3	segment byte public 'CODE'
SEG3	ends
	extrn	MESSAGE_FRAGMENTS:abs
SEG3	segment byte public 'CODE'
	assume	cs:SEG3
; EXPAND_MESSAGE: the message at SI copied to ES:DI, with its shared parts put in: 01h and a word is
; the string at that address, 02h and a number below 0Fh the fragment of MESSAGE_FRAGMENTS. Byte 0
; ends it.
EXPAND_MESSAGE:	lodsb
	cmp	al, 2
	jbe	@@1
	stosb
	jmp	EXPAND_MESSAGE
@@1:	cmp	al, 1
	je	@@2
	cmp	al, 2
	je	@@3
	retf
@@2:	lodsw
	push	si
	push	ds
	mov	si, ax
	push	ss
	pop	ds
	call	far ptr EXPAND_MESSAGE
	pop	ds
	pop	si
	jmp	EXPAND_MESSAGE
@@3:	lodsb
	xor	ah, ah
	push	si
	push	ds
	push	ss
	pop	ds
	xor	si, si
	cmp	al, 0Fh
	jae	@@4
	mov	si, ax
	shl	si, 1
	mov	si, word ptr [si+MESSAGE_FRAGMENTS]
	call	far ptr EXPAND_MESSAGE
@@4:	pop	ds
	pop	si
	jmp	EXPAND_MESSAGE
SEG3	ends
	end
