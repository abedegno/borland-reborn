; TDNMI.ASM: TDNMI.COM, Turbo Debugger's NMI handler (version 1.50).
;
; A resident program that keeps the non-maskable interrupt switched on. A hardware debugger's
; breakout switch raises an NMI, and Turbo Debugger takes that as a break. The machine blocks
; further NMIs after one from an adapter card until port 61h is reset, and programs can switch
; the NMI off. So this handler, on the timer tick, resets and enables it about twice a second.
; With -p it also arms the switch of a Periscope I board, by a write to the board's port.

	locals

CR		equ	13
LF		equ	10

DOS_PRINT	equ	9		; INT 21h functions
DOS_KEEP	equ	31h
DOS_EXIT	equ	4Ch

TICK_VECTOR	equ	1Ch*4		; the vector of the BIOS's timer tick interrupt, in segment 0
TICKS_BETWEEN	equ	9		; timer ticks from one NMI reset to the next (18.2 are a second)

ROM_SEGMENT	equ	0FFFFh		; FFFF:000E is the machine's model byte
MODEL_BYTE	equ	0Eh
MODEL_AT	equ	0FCh

PORT_B		equ	61h		; the system control port
AT_CHECK_OFF	equ	08h		;   AT: 1 clears and blocks the I/O channel check
XT_CHECK_OFF	equ	20h		;   PC and XT: the same
XT_PORT_B	equ	48h		;   PC and XT: what the port otherwise holds (keyboard clock on)
CMOS_INDEX	equ	70h		; AT: the CMOS index; bit 7 blocks the NMI
CMOS_NMI_OFF	equ	8Fh
CMOS_NMI_ON	equ	0Fh
XT_NMI_MASK	equ	0A0h		; PC and XT: the NMI mask register, 80h enables it

PERISCOPE_PORT	equ	300h		; the Periscope I board's default base address

CODE	segment byte public 'CODE'
	assume	cs:CODE, ds:nothing, es:nothing, ss:nothing

	org	80h
COMMAND_TAIL	label	byte		; the PSP's command tail: a length byte, then the text

	org	100h
START:	jmp	short INSTALL

; ---- the resident part ----

PERISCOPE_BASE	dw	0		; the board's base address, 0 for no board
TICKS_LEFT	db	TICKS_BETWEEN
IS_AT		db	0		; 1 on an AT
OLD_TICK	dd	0		; the tick handler before this one

; The timer tick: every ninth one resets the I/O channel check and enables the NMI.
TICK_HANDLER	proc	far
	push	dx
	push	ax
	dec	TICKS_LEFT
	jnz	@@chain
	mov	TICKS_LEFT, TICKS_BETWEEN
	mov	dx, PERISCOPE_BASE
	or	dx, dx
	jz	@@noBoard
	inc	dx			; arm the board's switch: any value to the base + 1
	out	dx, al
@@noBoard:
	push	cx
	cmp	IS_AT, 1
	je	@@at
	xor	al, al			; PC and XT: NMI off, then on
	out	XT_NMI_MASK, al
	mov	al, 80h
	out	XT_NMI_MASK, al
	mov	al, XT_PORT_B
	mov	cl, XT_CHECK_OFF
	jmp	short @@resetCheck

@@at:	mov	al, CMOS_NMI_OFF
	out	CMOS_INDEX, al
	jmp	short $+2		; an I/O delay
	in	al, PORT_B
	mov	cl, AT_CHECK_OFF
@@resetCheck:
	or	al, cl			; the check bit on clears the latch, off lets the next one in
	out	PORT_B, al
	jmp	short $+2
	xor	al, cl
	out	PORT_B, al
	mov	al, CMOS_NMI_ON
	out	CMOS_INDEX, al
	pop	cx
@@chain:
	pop	ax
	pop	dx
	jmp	OLD_TICK
TICK_HANDLER	endp

RESIDENT_END	label	byte

; ---- the installer ----

; Prints the banner, reads one option (-p, -p<#>, -? or -h) and stays resident.
INSTALL:
	push	ds
	push	cs
	pop	ds
	mov	dx, offset BANNER
	mov	ah, DOS_PRINT
	int	21h
	pop	ds
	mov	si, offset COMMAND_TAIL
	lodsb				; end the command tail with a 0
	mov	bl, al
	xor	bh, bh
	mov	byte ptr [si+bx], 0
@@skipBlanks:
	lodsb
	and	al, al
	jz	HOOK_TICK
	cmp	al, ' '
	jbe	@@skipBlanks
	cmp	al, '/'
	je	@@option
	cmp	al, '-'
	jne	HOOK_TICK		; anything but an option is ignored
@@option:
	mov	al, [si]
	cmp	al, 'A'			; to lower case
	jb	@@lower
	cmp	al, 'Z'
	ja	@@lower
	add	al, 'a'-'A'
@@lower:
	cmp	al, 'p'
	je	@@periscope
	cmp	al, '?'
	je	@@help
	cmp	al, 'h'
	je	@@help
	mov	dx, offset BAD_OPTION
@@printAndExit:
	push	cs
	pop	ds
	mov	ah, DOS_PRINT
	int	21h
	mov	ah, DOS_EXIT		; the exit code is what the print left in AL
	int	21h
@@help:	mov	dx, offset HELP_TEXT
	jmp	@@printAndExit

@@periscope:
	inc	si
@@skipSeparator:
	lodsb
	and	al, al
	jz	@@defaultBase
	cmp	al, ':'
	je	@@skipSeparator
	cmp	al, '='
	je	@@skipSeparator
	dec	si
	xor	cx, cx			; the address, in hex
@@digit:
	lodsb				; bug: "-p" and a blank ends here with 0, which means no board
	sub	al, '0'
	jb	@@haveBase
	cmp	al, 10
	jb	@@addDigit
	sub	al, 'A'-'0'-10		; bug: : ; < = > ? and @ get through as 3 to 9
	cmp	al, 10h
	jb	@@addDigit
	sub	al, 'a'-'A'
	cmp	al, 10h
	jae	@@haveBase
@@addDigit:
	shl	cx, 1
	shl	cx, 1
	shl	cx, 1
	shl	cx, 1
	or	cl, al
	jmp	@@digit
@@haveBase:
	mov	PERISCOPE_BASE, cx
	jmp	short HOOK_TICK
@@defaultBase:
	mov	PERISCOPE_BASE, PERISCOPE_PORT

; Notes whether the machine is an AT, puts TICK_HANDLER in the timer tick's vector and exits,
; keeping the part before RESIDENT_END.
HOOK_TICK:
	mov	ax, ROM_SEGMENT
	mov	es, ax
	mov	al, es:[MODEL_BYTE]	; bug: a PS/2 with an 80386 (F8h) is handled as an XT
	cmp	al, MODEL_AT
	jne	@@notAt
	inc	IS_AT
@@notAt:
	xor	ax, ax
	mov	es, ax
	mov	ax, es:[TICK_VECTOR]
	mov	word ptr OLD_TICK, ax
	mov	ax, es:[TICK_VECTOR+2]
	mov	word ptr OLD_TICK+2, ax
	cli
	mov	word ptr es:[TICK_VECTOR], offset TICK_HANDLER
	mov	es:[TICK_VECTOR+2], cs
	sti
	mov	dx, offset RESIDENT_END
	add	dx, 15			; its size in paragraphs, the PSP included
	shr	dx, 1
	shr	dx, 1
	shr	dx, 1
	shr	dx, 1
	xor	al, al
	mov	ah, DOS_KEEP
	int	21h

BAD_OPTION	db	'Invalid command line option', CR, LF, '$'
IFDEF BC30
BANNER		db	'TD NMI handler  Version 1.50  Copyright (c) 1988, 1989 Borland Intl', CR, LF, '$'
ELSE
BANNER		db	'TD NMI handler  Version 1.50  Copyright (c) 1988, 1991 Borland Intl', CR, LF, '$'
ENDIF
HELP_TEXT	db	CR, LF, 'Syntax:  TDNMI [-p[<#>]]', CR, LF, CR, LF
		db	'  -p     enables the handler for the Periscope I board at the', CR, LF
		db	'         default base address of 300', CR, LF, CR, LF
		db	'  -p<#>  enables the handler for the Periscope I board at the', CR, LF
		db	'         specified address of <#> hex', CR, LF, '$'
CODE	ends
	end	START
