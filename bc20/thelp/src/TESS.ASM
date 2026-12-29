; TESS.ASM: the resident kernel of the TesSeRact(tm) TSR library 1.10 (ASM),
; (c) 1986-1988 TesSeRact Development Team, which THELP is built on. It is the
; first module: it holds the COM entry point, the interrupt handlers that decide
; when the program may pop up, and the INT 2Fh interface.
;
; Borland linked this module as an object; it was assembled with MASM, which
; encodes OR and AND with a word immediate in full where TASM uses the short
; form. So each of those instructions is between nosmart and smart.
; The library's own names are not known: the names here are descriptive, or
; are marked (inferred) where only the code shows what they hold.
	locals
	.186
code	segment	byte public 'CODE'
	assume	cs:code,ds:code,es:code,ss:code
	org	100h
	public	dosmajor
	public	indosptr
	public	critptr
	public	tsrinfo
	public	tsrnumber
	public	tsrhotscan
	public	tsrhotshift
	public	tsrflags
	public	tsrpsp
	public	tsrdta
	public	tsrcs
	public	fgstack
	public	bgstack
	public	nullint
	public	tsrhook
	public	getpsp
	public	tsrnocrit
	public	tsrcopyline2
	extrn	popup_main:near
	extrn	tsrdone:near
	extrn	beep:near
	extrn	tsrsetup:near
	extrn	main:near


; fixed places in low memory and the PSP
KBSHIFT	equ	17h		; 40:17h, the BIOS shift state
KBHEAD	equ	1Ah		; 40:1Ah, the next key to read
KBTAIL	equ	1Ch		; 40:1Ch, where the next key goes
KBSTART	equ	80h		; 40:80h, the keyboard buffer's start (AT BIOS)
KBENDPTR	equ	82h		; 40:82h, and its end
CRTMODE	equ	465h		; 0:465h = 40:65h, the last value written to the CGA/MDA mode register
PRTSCSTAT	equ	0		; 50:0, the Print Screen status (nonzero while printing)
PSPENV	equ	2Ch		; the environment segment in the PSP
CTRL_BREAK_SC	equ	46h		; scan codes: Break (Scroll Lock), and C
C_SC	equ	2Eh
CTRL_ON	equ	4		; Ctrl alone in the shift state
CR	equ	0Dh
ENTER_SC	equ	1Ch
TRIES	equ	8		; how often a popup waits for DOS before it gives up with a beep
STUFFMAX	equ	79		; keys that stuffbuf holds

; the INT 2Fh interface: AX is TSR_MUX, BX the function, CX the number of the TSR
TSR_MUX	equ	'TS'
TSR_LAST	equ	2Fh		; the last function
TSR_STUFFKB	equ	21h

; bits of tsrflags
TF_WANTED		equ	1		; pop up, or unload, as soon as possible
TF_TRIGGERED		equ	2		; set by INT 2Fh function 22h; nothing here reads it
TF_POPPED_UP		equ	4		; popped up now
TF_BACKGROUND		equ	8		; the background routine runs
TF_CAN_POP_UP		equ	10h		; without it, TF_WANTED does nothing
TF_BG_IDLE		equ	20h		; call the background routine when DOS is idle,
TF_BG_TICK		equ	40h		; at every timer tick,
TF_MORE_KEYS		equ	80h		; there are more hot keys (function 5)
TF_BG_CALL		equ	100h		; or when INT 2Fh function 20h asks for it
TF_ENABLED		equ	200h		; popping up is allowed
TF_UNLOAD		equ	400h		; unload at the next popup
TF_OWN_INT24		equ	800h		; the program has its own INT 24h (function 3)
TF_TEXT_ONLY		equ	1000h		; do not pop up over a graphics screen,
TF_NOT_IN_DOS		equ	2000h		; nor inside a DOS call

; bits of tsrstate and tsrkbstate: which handler is at work
IN_DISK_BIOS		equ	4
IN_DOS			equ	8
IN_INT16		equ	10h		; these four in tsrkbstate
IN_INT28		equ	20h
IN_INT08		equ	40h
IN_INT1C		equ	80h

; DOS functions (INT 21h)
DOS_READ_LINE		equ	0Ah
DOS_SET_DTA		equ	1Ah
DOS_SET_VECTOR		equ	25h
DOS_SET_VERIFY		equ	2Eh
DOS_GET_DTA		equ	2Fh
DOS_BREAK_FLAG		equ	33h		; the Ctrl-Break switch
DOS_GET_VECTOR		equ	35h
DOS_FREE		equ	49h
DOS_SET_PSP		equ	50h
DOS_GET_PSP		equ	51h
DOS_GET_VERIFY		equ	54h
DOS_GET_ERROR		equ	59h		; the extended error
DOS_SET_ERROR		equ	5Dh		; with AL 0Ah: the extended error

; the ports
PIC	equ	20h		; the interrupt controller
READ_ISR	equ	0Bh		; asks it which interrupts are being served
KBDATA	equ	60h
KBCONTROL	equ	61h

; COM entry: TesSeRact's startup jumps to the program's own main (THELP.ASM)
start:	jmp	main

; TesSeRact's state; the names are descriptive (the library's own names are
; not known)
tsrclear	db	1Bh, '[2J', 1Ah	; TYPE THELP.COM clears the screen and stops
tsrnocrit	db	0		; critptr points here when no DOS critical flag is found (DOS above 4: OS/2)
tsrdata	db	1		; TesSeRact's internal data: INT 2Fh function 4 returns its address (inferred)
tsrpopindos	db	0		; the InDOS count when popping up (INT 2Fh function 16h)
tsrin08	db	0		; int08 and int13 set these to 1; nothing reads them
tsrin13	db	0
tsrstate	db	0
tsrkbstate	db	0
dosmajor	db	0
idlecount	db	0
indosptr	db	0, 0, 0, 0
critptr	db	0, 0, 0, 0
oldpsp	dw	0		; of the program that was interrupted: its PSP when popping up,
bgoldpsp	dw	0		; and when the background routine runs,
olddta	dw	0, 0		; and its DTA in the two cases
bgolddta	dw	0, 0
fgss	db	0, 0		; the stack that popup left; bgss, bgsp: the one that bgcall left
fgsp	db	0, 0
bgss	db	0, 0
bgsp	db	0, 0
userint24	db	0, 0, 0, 0
dosextsave	db	6 dup (0)
breakflag	db	0
verifyflag	db	0
tsrgfxok	db	0		; may ask the program to leave graphics for a popup (INT 16h AX=55FFh BX=4, CX=0) (inferred)
tsrgfxswap	db	0		; the program was asked to leave graphics (tsrswapkey stuffed) (inferred)
kbextended	db	0
tsrpopdelay	db	0		; timer ticks until the popup is tried again (inferred)
old08	dd	0
	db	8
	dw	offset int08
old09	dd	0
	db	9
	dw	offset int09
old13	dd	0
	db	13h
	dw	offset int13
old16	dd	0
	db	16h
	dw	offset int16
old1c	dd	0
	db	1Ch
	dw	offset int1c
old21	dd	0
	db	21h
	dw	offset int21
old28	dd	0
	db	28h
	dw	offset int28
old2f	dd	0
	db	2Fh
	dw	offset int2f_entry
old1b	dd	0
	db	1Bh
	dw	offset nullint
old23	dd	0
	db	23h
	dw	offset nullint
old24	dd	0
	db	24h
	dw	offset int24

; the INT 2Fh entry, also the old-vector slot of the INT 24h record above it
int2f_entry:	jmp	int2f

; the information block INT 2Fh function 1 returns
tsrinfo	db	8 dup (0)
tsrnumber	dw	0
tsrunused	db	0FFh, 0FFh, 0FFh, 0FFh
tsrhotscan	db	0
tsrhotshift	db	0
tsrhotid	db	0		; which hot key popped up: 0, or the id byte of a function 5 entry
tsruserdl	db	0
tsruserptr	dw	0, 0
tsrflags	db	0, 0
tsrpsp	db	0, 0
tsrdta	dw	0, 0
tsrcs	db	0, 0
fgstack	dw	0, 0
bgstack	dw	0, 0
tsrcopyright	db	'TesSeRact(tm) Library, Version 1.10 (ASM)', 0Dh, 0Ah
tsrcopyline2	db	'Copyright (c) 1986, 1987, 1988 TesSeRact Development Team'	; TsrInstall checks that this line, up to tsrcopyend, adds up to E0h
	db	0Dh, 0Ah, 'All Rights Reserved', 0Dh, 0Ah
tsrcopyend	db	0		; ends the copyright text

; INT 2Fh 5453h ('TS'): the handler of each function in BX
tsr2ftable	dw	offset tsr2f_check, offset tsr2f_info, offset tsr2f_query, offset tsr2f_setuser24, offset tsr2f_psp, offset tsr2f_setuser
	dw	offset tsr2f_chain, offset tsr2f_chain, offset tsr2f_chain, offset tsr2f_chain, offset tsr2f_chain, offset tsr2f_chain
	dw	offset tsr2f_chain, offset tsr2f_chain, offset tsr2f_chain, offset tsr2f_chain, offset tsr2f_enable, offset tsr2f_disable
	dw	offset tsr2f_release, offset tsr2f_cancel, offset tsr2f_getflags, offset tsr2f_setflags, offset tsr2f_getindos, offset tsr2f_chain
	dw	offset tsr2f_chain, offset tsr2f_chain, offset tsr2f_chain, offset tsr2f_chain, offset tsr2f_chain, offset tsr2f_chain
	dw	offset tsr2f_chain, offset tsr2f_chain, offset tsr2f_wait, offset tsr2f_stuffkb, offset tsr2f_trigger, offset tsr2f_bgtry
	dw	offset tsr2f_chain, offset tsr2f_chain, offset tsr2f_chain, offset tsr2f_chain, offset tsr2f_chain, offset tsr2f_chain
	dw	offset tsr2f_chain, offset tsr2f_chain, offset tsr2f_chain, offset tsr2f_chain, offset tsr2f_chain, offset tsr2f_chain
tsr2f_done:	add	sp, 4		; a function is done: drops the saved AX and BX, AX = 0
	xor	ax, ax
tsr2f_iret:	iret		; returns to the caller
tsr2f_inc:	inc	cx		; function 0, another name: counts it in CX and passes the call on
tsr2f_chain:	pop	bx		; not for us: AX, BX back and on to the old INT 2Fh
	pop	ax
tsr2f_old:	jmp	dword ptr cs:old2f		; the old INT 2Fh

; INT 2Fh: TesSeRact's multiplex interface (AX = 5453h, BX = function)
int2f:	cmp	ax, TSR_MUX
	jne	tsr2f_old
	cmp	bx, TSR_LAST
	ja	tsr2f_old
	push	ax
	push	bx
	or	bx, bx
	je	tsr2f_check
	cmp	bx, 2
	je	tsr2f_query
	cmp	cx, word ptr cs:tsrnumber
	jne	tsr2f_chain
	shl	bx, 1
	add	bx, offset tsr2ftable
	jmp	word ptr cs:[bx]
; function 0: is the TSR named at DS:SI (8 bytes) loaded? AX = FFFFh and CX = its number if so; CX counts the TSRs passed
tsr2f_check:	push	cx
	push	si
	mov	di, offset tsrinfo
	push	cs
	pop	es
	mov	cx, 8
	repe cmpsb
	pop	si
	pop	cx
	jne	tsr2f_inc
	pop	bx
	pop	ax
	mov	cx, word ptr es:[di]
	test	word ptr cs:tsrflags, TF_UNLOAD
	je	@@1
	or	cx, 0FF00h
@@1:	xor	ax, ax
	dec	ax
	jmp	tsr2f_iret
; function 1: ES:BX = the information block (tsrinfo)
tsr2f_info:	mov	bx, offset tsrinfo
	push	cs
	pop	es
	jmp	tsr2f_done
; function 2: is CL our hot key's scan code? AX = FFFFh if so
tsr2f_query:	cmp	cl, byte ptr cs:tsrhotscan
	jne	tsr2f_chain
	xor	ax, ax
	dec	ax
	add	sp, 4
	jmp	tsr2f_iret
; function 3: the program's own INT 24h handler is at DS:SI
tsr2f_setuser24:	mov	word ptr cs:userint24, si
	mov	ax, ds
	mov	word ptr cs:userint24+2, ax
	or	word ptr cs:tsrflags, TF_OWN_INT24
	jmp	tsr2f_done
; function 4: ES:BX = TesSeRact's internal data
tsr2f_psp:	mov	bx, offset tsrdata
	push	cs
	pop	es
	jmp	tsr2f_done
; function 5: DL more hot keys, a table at DS:SI of 3 bytes each: scan code (0 any), shift state, id
tsr2f_setuser:	mov	word ptr cs:tsruserptr, si
	mov	ax, ds
	mov	word ptr cs:tsruserptr+2, ax
	mov	byte ptr cs:tsruserdl, dl
	or	word ptr cs:tsrflags, TF_MORE_KEYS
	jmp	tsr2f_done
; function 10h: allows popping up
tsr2f_enable:	or	word ptr cs:tsrflags, TF_ENABLED
	jmp	tsr2f_done
; function 11h: stops it
tsr2f_disable:	and	word ptr cs:tsrflags, not TF_ENABLED
	jmp	tsr2f_done
; function 12h: unloads (the next popup calls tsrunload); THELP /U calls it
tsr2f_release:	and	word ptr cs:tsrflags, not TF_ENABLED
	test	word ptr cs:tsrflags, TF_POPPED_UP
	jne	@@1
	nosmart				; as MASM encodes it
	or word ptr cs:tsrflags, TF_WANTED+TF_CAN_POP_UP
	smart
@@1:	or	word ptr cs:tsrflags, TF_UNLOAD
	jmp	tsr2f_done
; function 13h: cancels a pending popup or unload and allows popping up again
tsr2f_cancel:	and	word ptr cs:tsrflags, not (TF_WANTED+TF_UNLOAD)
	or	word ptr cs:tsrflags, TF_ENABLED
	jmp	tsr2f_done
; function 14h: BX = the flags
tsr2f_getflags:	mov	bx, word ptr cs:tsrflags
	jmp	tsr2f_done
; function 15h: the flags = DX
tsr2f_setflags:	mov	word ptr cs:tsrflags, dx
	jmp	tsr2f_done
; function 16h, while popped up: BX = the InDOS count when popping up
tsr2f_getindos:	test	word ptr cs:tsrflags, TF_POPPED_UP
	jne	@@1
	jmp	tsr2f_chain
@@1:	mov	bl, byte ptr cs:tsrpopindos
	xor	bh, bh
	jmp	tsr2f_done
; function 20h: waits until the background routine is free, then runs it (tsrdone) on its own stack
tsr2f_wait:	test	word ptr cs:tsrflags, TF_BG_CALL
	jne	@@1
	jmp	tsr2f_chain
@@1:	test	word ptr cs:tsrflags, TF_BACKGROUND
	jne	tsr2f_wait
	nosmart				; as MASM encodes it
	or word ptr cs:tsrflags, TF_BACKGROUND
	smart
	cli
	mov	word ptr cs:bgss, ss
	mov	word ptr cs:bgsp, sp
	mov	ss, word ptr cs:bgstack+2
	mov	sp, word ptr cs:bgstack
	sti
	push	ds
	mov	ax, word ptr cs:tsrcs
	mov	ds, ax
	call	tsrdone
	pop	ds
	cli
	mov	ss, word ptr cs:bgss
	mov	sp, word ptr cs:bgsp
	sti
	nosmart				; as MASM encodes it
	and word ptr cs:tsrflags, not TF_BACKGROUND
	smart
	jmp	tsr2f_done
; function 21h: queues keystrokes to type (stuffnext)
tsr2f_stuffkb:	call	stuffnext
	add	sp, 4
	jmp	tsr2f_iret
	nosmart				; as MASM encodes it
; function 22h: pops up as if the hot key had been pressed
tsr2f_trigger:	or word ptr cs:tsrflags, TF_WANTED+TF_TRIGGERED
	smart
	jmp	tsr2f_done
; function 23h: runs the background routine if DOS is free (tsrbgtry)
tsr2f_bgtry:	call	tsrbgtry
	add	sp, 4
	jmp	tsr2f_iret

; INT 13h: notes when the BIOS disk services are in use
int13:	pushf
	or	byte ptr cs:tsrstate, IN_DISK_BIOS
	mov	byte ptr cs:tsrin13, 1
	push	cs
	call	nullint
	pushf
	call	dword ptr cs:old13
	pushf
	and	byte ptr cs:tsrstate, not IN_DISK_BIOS
	push	cs
	call	nullint
	retf	2

; puts AX into the BIOS keyboard buffer; AX = FFFFh when it is full
stuffkey:	push	es
	push	si
	push	bx
	pushf
	cli
	push	ax
	xor	ax, ax
	mov	ax, 40h
	mov	es, ax
	pop	ax
	mov	bx, word ptr es:[KBTAIL]
	mov	si, bx
	or	di, di
	jne	@@1
	cmp	bx, word ptr es:[KBHEAD]
	jne	@@3
@@1:	inc	bx
	inc	bx
	cmp	bx, word ptr es:[KBENDPTR]
	jne	@@2
	mov	bx, word ptr es:[KBSTART]
@@2:	cmp	bx, word ptr es:[KBHEAD]
	je	@@3
	mov	word ptr es:[si], ax
	mov	word ptr es:[KBTAIL], bx
	xor	ax, ax
	jmp	short @@4
@@3:	xor	ax, ax
	dec	ax
@@4:	push	cs
	call	nullint
	pop	bx
	pop	si
	pop	es
	ret

; INT 16h: watches for the hot key and feeds stuffed keys
int16:	or	byte ptr cs:tsrkbstate, IN_INT16
	cmp	ax, 55FFh
	je	@@3
	test	ah, 10h
	je	@@1
	mov	byte ptr cs:kbextended, 10h
	and	ah, 0EFh
@@1:	cmp	ah, 0
	je	@@7
	cmp	ah, 1
	je	@@5
@@2:	and	byte ptr cs:tsrkbstate, not IN_INT16
	or	ah, byte ptr cs:kbextended
	mov	byte ptr cs:kbextended, 0
	jmp	dword ptr cs:old16
@@3:	cmp	bx, 4
	jne	@@2
	or	cx, cx
	je	@@4
	mov	byte ptr cs:tsrgfxok, 0
	jmp	@@2
@@4:	mov	byte ptr cs:tsrgfxok, 1
	jmp	@@2
@@5:	push	ds
	push	cs
	pop	ds
	call	kbcheck
	pushf
@@6:	mov	byte ptr kbextended, 0
	and	byte ptr tsrkbstate, not IN_INT16
	push	cs
	call	nullint
	pop	ds
	push	ax
	pushf
	pop	ax
	push	bp
	mov	bp, sp
	or	ax, 200h		; the caller gets our flags, with interrupts on
	mov	word ptr [bp+8], ax
	pop	bp
	pop	ax
	iret
@@7:	push	ds
	push	cs
	pop	ds
@@8:	call	kbcheck
	je	@@8
	pushf
	mov	ah, 0
	or	ah, byte ptr kbextended
	call	dword ptr old16
	pushf
	jmp	@@6

; INT 1Ch: the user timer tick
int1c:	push	ds
	push	cs
	pop	ds
	pushf
	test	word ptr tsrflags, TF_ENABLED
	je	@@1
	test	byte ptr tsrkbstate, IN_INT1C
	je	@@2
@@1:	push	cs
	call	nullint
	pop	ds
	jmp	dword ptr cs:old1c
@@2:	or	byte ptr tsrkbstate, IN_INT1C
	push	cs
	call	nullint
	pushf
	call	dword ptr old1c
	sti
	push	ax
	mov	ax, word ptr tsrflags
	test	ax, TF_BG_TICK
	je	@@3
	push	bx
	push	cx
	push	dx
	push	es
	mov	ax, word ptr tsrcs
	push	ax
	push	ax
	pop	ds
	pop	es
	sti
	call	tsrdone
	pop	es
	pop	dx
	pop	cx
	pop	bx
@@3:	and	byte ptr cs:tsrkbstate, not IN_INT1C
	pop	ax
	pop	ds
	iret
	db	0		; not used
; INT 21h: one byte for each function AH 0-63h; FFh marks DOS busy (tsrstate 8) during the
; call, 0 lets a popup through (character I/O, TSR, vectors, memory, EXEC, PSP)
tsrdosbusy	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0FFh, 0FFh, 0FFh	; 00h
	db	0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh	; 10h
	db	0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0	; 20h
	db	0FFh, 0, 0, 0, 0, 0, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh	; 30h
	db	0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0, 0, 0, 0, 0, 0, 0FFh, 0FFh	; 40h
	db	0, 0, 0, 0, 0FFh, 0, 0FFh, 0FFh, 0, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0, 0	; 50h
	db	0FFh, 0FFh, 0FFh, 0FFh	; 60h
	db	0FFh, 0FFh, 0FFh, 0FFh		; past 63h, not looked at

; INT 21h: watches DOS calls
int21:	pushf
	cli
	test	byte ptr cs:tsrstate, IN_DOS
	je	@@1
	cmp	ah, DOS_READ_LINE
	jne	@@2
	and	byte ptr cs:tsrstate, not IN_DOS
	and	byte ptr cs:tsrkbstate, not IN_INT08
@@1:	cmp	ah, 63h
	ja	@@2
	push	ax
	push	bx
	mov	bx, offset tsrdosbusy
	mov	al, ah
	xlat	byte ptr cs:[bx]
	or	al, al
	pop	bx
	pop	ax
	jne	@@4
@@2:	test	word ptr cs:tsrflags, TF_POPPED_UP
	je	@@3
	cmp	byte ptr cs:tsrpopindos, 1
	jne	@@3
	cmp	ah, 0Ch
	ja	@@3
	or	ah, ah
	je	@@3
	push	es
	push	di
	push	ax
	les	di, dword ptr cs:critptr
	mov	ax, 0FFFFh
	stosb
	pop	ax
	pop	di
	pop	es
	jmp	short @@4
@@3:	push	cs
	call	nullint
	jmp	dword ptr cs:old21
@@4:	or	byte ptr cs:tsrstate, IN_DOS
	push	cs
	call	nullint
	pushf
	call	dword ptr cs:old21
	pushf
	and	byte ptr cs:tsrstate, not IN_DOS
	push	cs
	call	nullint
	sti
	retf	2
tsrcritdi	db	0, 0		; DI of the DOS 2 critical error, for the return

; INT 24h: critical errors while popped up
int24:	pushf
	test	word ptr cs:tsrflags, TF_OWN_INT24
	je	@@1
	push	cs
	call	nullint
	jmp	dword ptr cs:userint24
@@1:	cmp	byte ptr cs:dosmajor, 3
	jae	@@2
	push	cs
	call	nullint
	add	sp, 6
	mov	word ptr cs:tsrcritdi, di
	les	di, dword ptr cs:critptr
	xor	al, al
	stosb
	sti
	pop	ax
	pop	bx
	pop	cx
	pop	dx
	pop	si
	pop	di
	pop	bp
	pop	ds
	pop	es
	push	ax
	push	dx
	mov	ax, DOS_BREAK_FLAG*256
	int	21h
	pop	dx
	pop	ax
	mov	ax, word ptr cs:tsrcritdi
	add	ax, 13h
	push	bp
	mov	bp, sp
	nosmart				; as MASM encodes it
	or word ptr [bp+6], 1
	smart
	pop	bp
	iret
@@2:	push	cs
	call	nullint
	mov	al, 3
	iret
tsridletries:	db	TRIES		; INT 28h: tries left before giving up a popup with a beep (inferred)
; runs the background routine (tsrdone) if the program asked for it (flag 20h) and DOS is free;
; again through bgcall when tsrdone returns nonzero. AX = 0 if it ran, FFFFh if not
tsrbgtry:	mov	ax, word ptr tsrflags
	test	ax, TF_BG_IDLE
	je	@@3
	test	ax, TF_BACKGROUND
	je	@@1
	jmp	short @@3
@@1:	cld
	push	ds
	push	si
	lds	si, dword ptr critptr
	lodsb
	or	al, byte ptr cs:tsrstate
	mov	ah, al
	lds	si, dword ptr cs:indosptr
	lodsb
	mov	byte ptr cs:tsrpopindos, al
	and	al, 0FEh
	or	al, ah
	pop	si
	pop	ds
	jne	@@3
	nosmart				; as MASM encodes it
	or word ptr tsrflags, TF_BACKGROUND
	smart
	push	ds
	push	es
	mov	ax, word ptr tsrcs
	push	ax
	push	ax
	pop	es
	pop	ds
	call	tsrdone
	pop	es
	pop	ds
	or	ax, ax
	je	@@2
	call	bgcall
	nosmart				; as MASM encodes it
@@2:	and word ptr tsrflags, not TF_BACKGROUND
	smart
	mov	byte ptr tsrpopindos, 0
	xor	ax, ax
	jmp	short @@4
@@3:	mov	ax, 0FFFFh
@@4:	ret

; INT 28h: DOS idle
int28:	push	ds
	push	cs
	pop	ds
	pushf
	test	word ptr tsrflags, TF_UNLOAD
	jne	@@1
	test	word ptr tsrflags, TF_ENABLED
	je	@@2
@@1:	test	byte ptr tsrkbstate, IN_INT28
	je	@@3
@@2:	push	cs
	call	nullint
	pop	ds
	jmp	dword ptr cs:old28
@@3:	push	cs
	call	nullint
	pushf
	cli
	call	dword ptr old28
	sti
	or	byte ptr tsrkbstate, IN_INT28
	push	dx
	push	cx
	push	bx
	push	ax
	call	tsrbgtry
	mov	ax, word ptr tsrflags
	test	ax, TF_BACKGROUND
	jne	@@6
	test	ax, TF_CAN_POP_UP
	je	@@6
	test	ax, TF_WANTED
	je	@@6
	test	ax, TF_POPPED_UP
	jne	@@6
	cld
	push	ds
	push	si
	lds	si, dword ptr critptr
	lodsb
	or	al, byte ptr cs:tsrstate
	mov	ah, al
	lds	si, dword ptr cs:indosptr
	lodsb
	mov	byte ptr cs:tsrpopindos, al
	and	al, 0FEh
	or	al, ah
	pop	si
	pop	ds
	jne	@@5
	and	byte ptr tsrkbstate, not IN_INT28
	call	popup
	mov	byte ptr tsrpopindos, 0
@@4:	mov	byte ptr tsridletries, TRIES
	jmp	short @@6
@@5:	dec	byte ptr tsridletries
	jne	@@6
	test	word ptr tsrflags, TF_UNLOAD
	jne	@@4
	nosmart				; as MASM encodes it
	and word ptr tsrflags, not TF_WANTED
	smart
	call	beep
	jmp	@@4
@@6:	and	byte ptr tsrkbstate, not IN_INT28
	mov	byte ptr idlecount, 0
	pop	ax
	pop	bx
	pop	cx
	pop	dx
	pop	ds
	iret
stuffcount	db	0, 0		; keys waiting in stuffbuf (it holds 79)
stuffrate	db	0		; keys a tick: 0 one, 1 four, else as many as fit
stuffdone	db	0, 0		; keys put in this tick
stuffbuf	db	160 dup (0)
stuffhead	db	0BEh, 7
stufftail	db	0BEh, 7
tsrtimertries	db	TRIES		; INT 08h: tries left before giving up a popup with a beep
stuffticks	db	0		; ticks during which new keys are refused
; empties the keystroke queue (Ctrl-C and Ctrl-Break do this) and refuses new keys for 18 ticks
stuffinit:	push	ax
	xor	ax, ax
	mov	word ptr stuffcount, ax
	mov	ax, offset stuffbuf
	mov	word ptr stuffhead, ax
	mov	word ptr stufftail, ax
	mov	byte ptr stuffticks, 18
	pop	ax
	ret
; queues SI keys from ES:DI, bytes when DH is not 0 (CR becomes Enter), else words; DL = the rate
; (0 one key a tick, 1 four, else all). AX = 0, FFFFh if they do not fit, F0F0h just after a flush
stuffnext:	push	ds
	push	cs
	pop	ds
	mov	al, byte ptr stuffticks
	or	al, al
	jne	@@5
	or	si, si
	je	@@6
	cli
	mov	ax, STUFFMAX
	sub	ax, word ptr stuffcount
	cmp	ax, si
	jbe	@@6
	mov	cx, si
	mov	byte ptr stuffrate, dl
@@1:	mov	bx, word ptr stufftail
	or	dh, dh
	je	@@2
	mov	al, byte ptr es:[di]
	xor	ah, ah
	cmp	al, CR
	jne	@@3
	mov	ah, ENTER_SC
	jmp	short @@3
@@2:	mov	ax, word ptr es:[di]
	inc	di
@@3:	inc	di
	mov	word ptr [bx], ax
	inc	bx
	inc	bx
	cmp	bx, offset stuffbuf+STUFFMAX*2
	jne	@@4
	mov	bx, offset stuffbuf
@@4:	mov	word ptr stufftail, bx
	inc	word ptr stuffcount
	loop	@@1
	xor	ax, ax
	jmp	short @@7
@@5:	mov	ax, 0F0F0h
	mov	byte ptr stuffticks, 0
	jmp	short @@7
@@6:	xor	ax, ax
	dec	ax
@@7:	sti
	pop	ds
	ret

; INT 08h: the hardware timer
int08:	push	ds
	pushf
	push	cs
	pop	ds
	mov	byte ptr tsrin08, 1
	test	word ptr tsrflags, TF_ENABLED
	je	@@1
	test	byte ptr tsrkbstate, IN_INT08
	je	@@2
@@1:	push	cs
	call	nullint
	pop	ds
	jmp	dword ptr cs:old08
@@2:	push	cs
	call	nullint
	or	byte ptr tsrkbstate, IN_INT08
	push	dx
	push	cx
	push	bx
	push	ax
	push	di
	pushf
	call	dword ptr old08
	sti
	mov	al, byte ptr stuffticks
	or	al, al
	je	@@3
	dec	byte ptr stuffticks
@@3:	mov	al, byte ptr tsrpopdelay
	or	al, al
	je	@@4
	dec	byte ptr tsrpopdelay
	jne	@@4
	nosmart				; as MASM encodes it
	or word ptr tsrflags, TF_WANTED
	smart
@@4:	mov	ax, word ptr tsrflags
	test	ax, TF_CAN_POP_UP
	je	@@7
	test	ax, TF_WANTED
	je	@@7
	test	ax, TF_POPPED_UP+TF_BACKGROUND
	jne	@@7
	call	@@10
	jne	@@6
	call	popup
@@5:	mov	byte ptr tsrtimertries, TRIES
	jmp	short @@7
@@6:	dec	byte ptr tsrtimertries
	jne	@@7
	test	word ptr tsrflags, TF_UNLOAD
	jne	@@5
	nosmart				; as MASM encodes it
	and word ptr tsrflags, not TF_WANTED
	smart
	call	beep
	jmp	@@5
@@7:	mov	ax, word ptr stuffcount
	or	ax, ax
	je	@@9
	mov	al, byte ptr stuffrate
	xor	ah, ah
	mov	di, ax
	mov	bx, word ptr stuffhead
	mov	ax, word ptr [bx]
	call	stuffkey
	cmp	ax, 0FFFFh
	je	@@9
	inc	bx
	inc	bx
	cmp	bx, offset stuffbuf+STUFFMAX*2
	jne	@@8
	mov	bx, offset stuffbuf
@@8:	mov	word ptr stuffhead, bx
	dec	word ptr stuffcount
	inc	word ptr stuffdone
	mov	ax, di
	or	al, al
	je	@@9
	dec	al
	jne	@@7
	cmp	word ptr stuffdone, 4	; rate 1: four keys a tick
	jne	@@7
@@9:	xor	ax, ax
	mov	word ptr stuffdone, ax
	and	byte ptr tsrkbstate, not IN_INT08
	pop	di
	pop	ax
	pop	bx
	pop	cx
	pop	dx
	pop	ds
	iret
; may we pop up? Not zero when an interrupt other than the timer's is served, or DOS, the disk BIOS
; or Print Screen is busy
@@10:	push	ds
	push	si
	push	dx
	mov	dx, PIC
	mov	al, READ_ISR
	out	dx, al
	nop
	nop
	nop
	in	al, dx
	and	al, 0FEh
	pop	dx
	lds	si, dword ptr critptr
	or	al, byte ptr [si]
	lds	si, dword ptr cs:indosptr
	or	al, byte ptr [si]
	or	al, byte ptr cs:tsrstate
	mov	si, 50h
	mov	ds, si
	or	al, byte ptr ds:[PRTSCSTAT]
	pop	si
	pop	ds
	ret

; INT 09h: the keyboard, spots the hot key
int09:	push	ax
	in	al, KBDATA
	mov	ah, al
	push	ds
	push	si
	push	ax
	mov	ax, 40h
	mov	ds, ax
	mov	si, KBSHIFT
	cld
	pop	ax
	lodsb
	pop	si
	pop	ds
	and	al, 0Fh
	push	ds
	push	cs
	pop	ds
	test	word ptr tsrflags, TF_ENABLED
	je	@@9
	cmp	ah, CTRL_BREAK_SC
	je	@@1
	cmp	ah, C_SC
	jne	@@2
@@1:	cmp	al, CTRL_ON
	jne	@@2
	call	stuffinit
	test	word ptr tsrflags, TF_POPPED_UP+TF_BACKGROUND
	jne	@@10
@@2:	test	word ptr tsrflags, TF_POPPED_UP+TF_BACKGROUND
	jne	@@9
	cmp	al, byte ptr tsrhotshift
	jne	@@5
	cmp	byte ptr tsrhotscan, 0
	je	@@3
	cmp	ah, byte ptr tsrhotscan
	jne	@@5
@@3:	xor	al, al
	nosmart				; as MASM encodes it
@@4:	or word ptr tsrflags, TF_WANTED
	smart
	mov	byte ptr tsrhotid, al
	jmp	short @@10
@@5:	test	word ptr tsrflags, TF_MORE_KEYS
	je	@@9
	push	cx
	push	es
	push	bx
	xor	ch, ch
	mov	cl, byte ptr tsruserdl
	les	bx, dword ptr tsruserptr
@@6:	cmp	byte ptr es:[bx+1], al
	jne	@@8
	cmp	byte ptr es:[bx], 0
	je	@@7
	cmp	byte ptr es:[bx], ah
	jne	@@8
@@7:	mov	al, byte ptr es:[bx+2]
	pop	bx
	pop	es
	pop	cx
	jmp	@@4
@@8:	add	bx, 3
	loop	@@6
	pop	bx
	pop	es
	pop	cx
@@9:	pop	ds
	pop	ax
	jmp	dword ptr cs:old09
@@10:	in	al, KBCONTROL
	mov	ah, al
	or	al, 80h
	out	KBCONTROL, al
	xchg	ah, al
	out	KBCONTROL, al
	mov	al, 20h			; end of interrupt
	out	PIC, al
	pop	ds
	pop	ax

; a do-nothing interrupt handler (INT 1Bh and 23h while popped up)
nullint:	iret
; stuffed (through INT 2Fh function 21h) to ask the program to leave graphics for a popup, and again to
; go back: the key 7000h; then the video mode and page found when popping up (FFh, FFh for Hercules
; graphics) (inferred)
tsrswapkey	db	0, 70h, 0, 0

; pops the program up: switches stacks, saves DOS's state, calls popup_main
popup:	cli
	nosmart				; as MASM encodes it
	or word ptr tsrflags, TF_POPPED_UP
	smart
	mov	word ptr fgss, ss
	mov	word ptr fgsp, sp
	mov	ss, word ptr fgstack+2
	mov	sp, word ptr fgstack
	sti
	push	bp
	push	di
	push	si
	push	es
	test	word ptr tsrflags, TF_UNLOAD
	je	@@1
	jmp	@@6
@@1:	mov	ah, 0Fh			; the video mode
	int	10h
	and	al, 7Fh
	mov	byte ptr tsrswapkey+2, al
	mov	byte ptr tsrswapkey+3, bh
	cmp	al, 7
	jne	@@2
	call	tsrhercgfx
	jb	@@2
	xor	al, al
	dec	al
	mov	byte ptr tsrswapkey+2, al
	mov	byte ptr tsrswapkey+3, al
@@2:	test	word ptr tsrflags, TF_TEXT_ONLY
	je	@@5
	mov	al, byte ptr tsrswapkey+2
	cmp	al, 3
	jbe	@@5
	cmp	al, 7
	je	@@5
	mov	al, byte ptr tsrgfxok
	or	al, al
	je	@@4
	mov	al, byte ptr tsrgfxswap
	or	al, al
	je	@@3
	mov	byte ptr tsrgfxswap, 0
	jmp	short @@4
@@3:	mov	ax, TSR_MUX
	mov	bx, TSR_STUFFKB
	mov	cx, word ptr tsrnumber
	mov	si, 1
	mov	di, offset tsrswapkey
	mov	dx, 0
	push	cs
	pop	es
	int	2Fh
	mov	byte ptr tsrpopdelay, 32
	mov	byte ptr tsrgfxswap, 1
	jmp	@@10
@@4:	call	beep
	jmp	@@10
@@5:	test	word ptr tsrflags, TF_NOT_IN_DOS
	je	@@6
	mov	al, byte ptr tsrpopindos
	or	al, al
	je	@@6
	call	beep
	jmp	@@10
@@6:	push	es
	mov	ax, DOS_GET_DTA*256
	int	21h
	mov	word ptr olddta+2, es
	mov	word ptr olddta, bx
	pop	es
	call	getpsp
	mov	word ptr oldpsp, bx
	mov	bx, word ptr tsrpsp
	call	setpsp
	push	ds
	mov	ax, DOS_SET_DTA*256
	mov	dx, word ptr tsrdta
	mov	ds, word ptr tsrdta+2
	int	21h
	pop	ds
	call	savextended
	call	getbreak
	call	getverify
	test	word ptr tsrflags, TF_UNLOAD
	je	@@7
	call	tsrunload
	jmp	short @@8
@@7:	xor	ax, ax
	call	tsrhook
	push	ds
	push	es
	mov	ax, word ptr tsrcs
	push	ax
	push	ax
	pop	ds
	pop	es
	call	popup_main
	pop	es
	pop	ds
	xor	ax, ax
	call	tsrrestore
@@8:	mov	al, byte ptr tsrgfxswap
	or	al, al
	je	@@9
	mov	ax, TSR_MUX
	mov	bx, TSR_STUFFKB
	mov	cx, word ptr tsrnumber
	mov	si, 1
	mov	di, offset tsrswapkey
	mov	dx, 0
	push	cs
	pop	es
	int	2Fh
	mov	byte ptr tsrgfxswap, 0
@@9:	call	setverify
	call	setbreak
	call	restextended
	push	ds
	mov	ax, DOS_SET_DTA*256
	mov	dx, word ptr olddta
	mov	ds, word ptr olddta+2
	int	21h
	pop	ds
	mov	bx, word ptr oldpsp
	call	setpsp
@@10:	pop	es
	pop	si
	pop	di
	pop	bp
	cli
	mov	ss, word ptr fgss
	mov	sp, word ptr fgsp
	nosmart				; as MASM encodes it
	and word ptr tsrflags, not (TF_WANTED+TF_TRIGGERED+TF_POPPED_UP)
	smart
	test	word ptr tsrflags, TF_UNLOAD
	je	@@11
	nosmart				; as MASM encodes it
	or word ptr tsrflags, TF_WANTED+TF_CAN_POP_UP
	smart
	and	word ptr tsrflags, not TF_ENABLED
@@11:	sti
	ret
tsrbghooked:	db	0		; bgcall hooked the vectors itself (not popped up)

; runs the program's background routine on its own stack
bgcall:	cli
	mov	word ptr bgss, ss
	mov	word ptr bgsp, sp
	mov	ss, word ptr bgstack+2
	mov	sp, word ptr bgstack
	sti
	push	bp
	push	di
	push	si
	push	es
	mov	byte ptr tsrbghooked, 0
	test	word ptr tsrflags, TF_POPPED_UP
	jne	@@1
	mov	byte ptr tsrbghooked, 1
	xor	ax, ax
	call	tsrhook
@@1:	push	es
	mov	ax, DOS_GET_DTA*256
	int	21h
	mov	word ptr bgolddta+2, es
	mov	word ptr bgolddta, bx
	pop	es
	call	getpsp
	mov	word ptr bgoldpsp, bx
	mov	bx, word ptr tsrpsp
	call	setpsp
	push	ds
	mov	ax, DOS_SET_DTA*256
	mov	dx, word ptr tsrdta
	mov	ds, word ptr tsrdta+2
	int	21h
	pop	ds
	push	ds
	push	es
	mov	ds, word ptr tsrcs
	mov	es, word ptr tsrcs
	call	tsrdone
	pop	es
	pop	ds
	push	ds
	mov	ax, DOS_SET_DTA*256
	mov	dx, word ptr bgolddta
	mov	ds, word ptr bgolddta+2
	int	21h
	pop	ds
	mov	bx, word ptr bgoldpsp
	call	setpsp
	cmp	byte ptr tsrbghooked, 0
	je	@@2
	xor	ax, ax
	call	tsrrestore
@@2:	pop	es
	pop	si
	pop	di
	pop	bp
	cli
	mov	ss, word ptr bgss
	mov	sp, word ptr bgsp
	sti
	ret
tsrherc:	db	0FFh		; FFh not looked for yet, 0 no Hercules card, 1 one is there
; in mode 7: carry clear when a Hercules card is in graphics mode. Finds the card once (tsrherc), by
; the vertical retrace bit of 3BAh, then reads the light pen register and the mode register copy
tsrhercgfx:	cmp	byte ptr tsrherc, 0FFh
	jne	@@1
	inc	byte ptr tsrherc
	call	@@8
	jb	@@1
	inc	byte ptr tsrherc
@@1:	cmp	byte ptr tsrherc, 0
	je	@@6
	xor	al, al
	mov	dx, 3BAh
@@2:	in	al, dx
	test	al, 80h
	je	@@2
@@3:	in	al, dx
	test	al, 80h
	jne	@@3
	xor	al, al
	mov	dx, 3BBh
	out	dx, al
	mov	dx, 3B9h
	out	dx, al
	mov	al, 10h
	mov	dx, 3B4h
	out	dx, al
	inc	dx
	in	al, dx
	cmp	al, 0Dh
	jb	@@5
@@4:	clc
	jmp	short @@7
@@5:	xor	ax, ax
	mov	es, ax
	mov	al, byte ptr es:[CRTMODE]
	test	al, 2
	jne	@@4
@@6:	stc
@@7:	ret
@@8:	mov	dx, 3BAh
	xor	bl, bl
	in	al, dx
	and	al, 80h
	mov	ah, al
	mov	cx, 8000h
@@9:	in	al, dx
	and	al, 80h
	cmp	al, ah
	je	@@10
	inc	bl
	cmp	bl, 0Ah
	jae	@@11
@@10:	loop	@@9
	jmp	short @@12
@@11:	mov	dx, 3B9h
	out	dx, al
	mov	dx, 3BAh
	in	al, dx
	test	al, 2
	je	@@12
	mov	dx, 3BBh
	out	dx, al
	mov	dx, 3BAh
	in	al, dx
	test	al, 2
	jne	@@12
	clc
	jmp	short @@13
@@12:	stc
@@13:	ret

; saves and restores DOS's Ctrl-Break, extended error, verify and PSP state
getbreak:	mov	ax, DOS_BREAK_FLAG*256+2	; saves the Ctrl-Break switch
	xor	dl, dl
	int	21h
	mov	byte ptr breakflag, dl
	ret
setbreak:	mov	ax, DOS_BREAK_FLAG*256+1	; puts it back
	mov	dl, byte ptr breakflag
	int	21h
	ret
savextended:	push	di		; saves DOS's extended error (DOS 3 and later)
	cmp	byte ptr dosmajor, 3
	jb	@@1
	mov	ah, DOS_GET_ERROR
	xor	bx, bx
	push	ds
	int	21h
	pop	ds
	mov	word ptr dosextsave, ax
	mov	word ptr dosextsave+2, bx
	mov	word ptr dosextsave+4, cx
@@1:	pop	di
	ret
restextended:	push	di		; puts it back (AX=5D0Ah)
	cmp	byte ptr dosmajor, 3
	jb	@@1
	mov	dx, offset dosextsave
	mov	ax, DOS_SET_ERROR*256+0Ah
	int	21h
@@1:	pop	di
	ret
getverify:	mov	ax, DOS_GET_VERIFY*256		; saves the verify switch
	int	21h
	mov	byte ptr verifyflag, al
	ret
setverify:	mov	ah, DOS_SET_VERIFY		; puts it back
	mov	al, byte ptr verifyflag
	xor	dx, dx
	int	21h
	ret
; puts the old vectors back and clears their slots: AX 0 only INT 1Bh, 23h and 24h, else all eight
tsrrestore:	push	ds
	push	ax
	push	dx
	push	si
	push	di
	push	cx
	mov	di, 7
	or	ax, ax
	jne	@@1
	mov	cx, 3
	mov	si, offset old1b
	jmp	short @@2
@@1:	mov	cx, 8
	mov	si, offset old08
@@2:	push	di
	push	ds
	mov	al, byte ptr [si+4]
	mov	dx, word ptr [si]
	mov	ds, word ptr [si+2]
	mov	ah, DOS_SET_VECTOR
	int	21h
	pop	ds
	xor	ax, ax
	mov	word ptr [si], ax
	mov	word ptr [si+2], ax
	pop	di
	add	si, di
	loop	@@2
	pop	cx
	pop	di
	pop	si
	pop	dx
	pop	ax
	pop	ds
	ret

; hooks the vectors of the records above (all when AX is not 0)
tsrhook:	push	es
	push	ax
	push	bx
	push	dx
	push	di
	push	si
	push	cx
	mov	di, 7
	or	ax, ax
	jne	@@1
	mov	cx, 3
	mov	si, offset old1b
	jmp	short @@2
@@1:	mov	cx, 8
	mov	si, offset old08
@@2:	push	di
	mov	ax, word ptr [si]
	or	ax, ax
	jne	@@3
	mov	al, byte ptr [si+4]
	mov	ah, DOS_GET_VECTOR
	int	21h
	mov	word ptr [si], bx
	mov	word ptr [si+2], es
	mov	al, byte ptr [si+4]
	mov	dx, word ptr [si+5]
	mov	ah, DOS_SET_VECTOR
	int	21h
@@3:	pop	di
	add	si, di
	loop	@@2
	pop	cx
	pop	si
	pop	di
	pop	dx
	pop	bx
	pop	ax
	pop	es
	ret

; the eight vectors in old08 to old2f: AX = 0 when all still point here, FFFFh when another TSR is on top
tsrcheckhooks:	push	ds
	push	es
	push	dx
	push	si
	push	di
	push	cx
	push	bx
	mov	di, 7
	mov	cx, 8
	mov	si, offset old08
@@1:	mov	al, byte ptr [si+4]
	mov	ah, DOS_GET_VECTOR
	int	21h
	mov	ax, es
	mov	bx, cs
	cmp	ax, bx
	jne	@@2
	add	si, di
	loop	@@1
	xor	ax, ax
	jmp	short @@3
@@2:	xor	ax, ax
	dec	ax
@@3:	pop	bx
	pop	cx
	pop	di
	pop	si
	pop	dx
	pop	es
	pop	ds
	ret
; sets the PSP to BX (AH=50h); under DOS 2 inside DOS it sets the critical flag around the call so that
; DOS uses the other stack
setpsp:	call	dosbusy
	je	@@1
	mov	byte ptr es:[di], 0FFh
@@1:	mov	ax, DOS_SET_PSP*256
	int	21h
	call	dosbusy
	je	@@2
	mov	byte ptr es:[di], 0
@@2:	ret
; BX = the PSP (AH=51h), with the same DOS 2 care
getpsp:	call	dosbusy
	je	@@1
	mov	byte ptr es:[di], 0FFh
@@1:	mov	ax, DOS_GET_PSP*256
	int	21h
	call	dosbusy
	je	@@2
	mov	byte ptr es:[di], 0
@@2:	ret
; DOS 2 and inside DOS: ZF clear and ES:DI = the critical error flag
dosbusy:	mov	al, byte ptr dosmajor
	cmp	al, 3
	jae	@@1
	les	di, dword ptr indosptr
	mov	al, byte ptr es:[di]
	or	al, al
	je	@@1
	les	di, dword ptr critptr
	jmp	short @@2
@@1:	xor	al, al
@@2:	ret
; clears the INT 2Fh vector if it still points here: the last step of unloading
tsrzero2f:	push	di
	xor	ax, ax
	mov	es, ax
	mov	bx, 2Fh
	shl	bx, 1
	shl	bx, 1
	mov	ax, word ptr es:[bx+2]
	mov	di, cs
	cmp	ax, di
	jne	@@1
	xor	ax, ax
	mov	word ptr es:[bx], ax
	mov	word ptr es:[bx+2], ax
@@1:	pop	di
	ret
tsrstkswap:	db	0		; tsrunload switched to the popup stack
; unloads, from a popup: fails while another TSR has hooked a vector after us; frees the environment
; and the program, unhooks INT 16h (tsrsetup, AX 1), puts every vector back. On failure it asks to try again
tsrunload:	push	ax
	push	bx
	push	es
	push	ds
	push	cs
	pop	ds
	call	tsrcheckhooks
	or	ax, ax
	je	@@1
	jmp	short @@4
@@1:	mov	bx, word ptr tsrpsp
	mov	es, bx
	push	es
	mov	bx, word ptr es:[PSPENV]
	mov	es, bx
	mov	ax, DOS_FREE*256
	int	21h
	pop	es
	jb	@@4
	mov	ax, DOS_FREE*256
	int	21h
	jb	@@4
	mov	byte ptr tsrstkswap, 0
	push	ds
	mov	ax, word ptr tsrcs
	mov	ds, ax
	mov	ax, ss
	cmp	ax, word ptr cs:fgstack+2
	je	@@2
	mov	byte ptr cs:tsrstkswap, 1
	cli
	mov	word ptr cs:fgss, ss
	mov	word ptr cs:fgsp, sp
	mov	ss, word ptr cs:fgstack+2
	mov	sp, word ptr cs:fgstack
	sti
@@2:	xor	ax, ax
	inc	ax
	call	tsrsetup
	mov	al, byte ptr cs:tsrstkswap
	or	al, al
	je	@@3
	cli
	mov	ss, word ptr cs:fgss
	mov	sp, word ptr cs:fgsp
	sti
@@3:	pop	ds
	xor	ax, ax
	inc	ax
	call	tsrrestore
	call	tsrzero2f
	mov	word ptr tsrflags, 0
	jmp	short @@5
@@4:	or	word ptr tsrflags, TF_WANTED+TF_CAN_POP_UP+TF_UNLOAD
	and	word ptr tsrflags, not TF_ENABLED
@@5:	pop	ds
	pop	es
	pop	bx
	pop	ax
	ret

; INT 16h function 1 through the old vector: is a key waiting?
kbcheck:	push	cx
	push	bx
	mov	ah, 1
	or	ah, byte ptr kbextended
	pushf
	call	dword ptr old16
	jne	@@3
	test	word ptr tsrflags, TF_ENABLED
	je	@@2
	test	byte ptr tsrkbstate, not IN_INT16
	jne	@@2
	push	ds
	push	si
	lds	si, dword ptr critptr
	lodsb
	lds	si, dword ptr cs:indosptr
	or	al, byte ptr [si]
	or	al, byte ptr cs:tsrstate
	pop	si
	pop	ds
	je	@@1
	cmp	al, 1
	ja	@@2
	test	word ptr tsrflags, TF_POPPED_UP
	je	@@2
@@1:	inc	byte ptr idlecount
	cmp	byte ptr idlecount, 8
	jb	@@2
	int	28h
@@2:	xor	ax, ax
@@3:	pop	bx
	pop	cx
	ret
code	ends
	end	start
