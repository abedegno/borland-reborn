; /* target: seg001 */
; /* place: KEYBOARD_TEXT seg001:0002 */
; /* opts: /mu */
; /* in 3.0: 34 at 01F5 */
; KEYBOARD.ASM: the interrupt handler for the keyboard.  BCX.EXE and BCX.OVY have the same module
; (xloader/src/loader/KEYS.ASM); there it can run in protected mode, and so it works both ways.
; It does three things:
; - INT 9: while keys are on (keysOn), it puts codes of the IDE's own into the BIOS keyboard buffer
;   for shifted editing keys that have no code of their own, or none at all, in the BIOS;
; - INT 11h and INT 12h: a copy of the program finds out whether another is running already;
; - SideKick: found by its signatures, and popped up.
; All functions are far; KEYS.H describes them for C.
	.286p
	locals
ifndef TC101
	public	keysOn, keysOff
endif
	public	findSideKick, popUpSideKick, sideKickSegment
	public	switchInt9, installKeyboard, restoreKeyboard, sessionNumber

DGROUP	group	_DATA
_DATA	segment	word public 'DATA'
; what a code segment and its data alias differ by: 0 in real mode, 8 (the difference of the two
; selectors) in protected mode.  Always 0 in BC.EXE.
	extrn	HAVEEXTENDED:byte
_DATA	ends

BIOS_SEG	equ	40h	; the segment of BIOS_DATA, loaded as a number: a segment name there would count as
			; relocations when TLINK sizes the EXE header, and make it 200h bytes longer
BIOS_DATA	segment at BIOS_SEG
	org	17h
KB_FLAGS	db	?	; the shift keys held (SH_)
	org	1Ah
KB_HEAD	dw	?	; the next key to read,
KB_TAIL	dw	?	; where the next one goes,
KB_BUFFER	dw	16 dup (?)	; and the keys: ASCII code (low), scan code (high)
KB_BUFFER_END	label	word
BIOS_DATA	ends

; the shift keys' bits in KB_FLAGS
SH_RIGHT	equ	1
SH_LEFT	equ	2
SH_CTRL	equ	4
SH_ALT	equ	8
; interrupt vectors, in segment 0
IVT_INT8	equ	8*4
IVT_INT9	equ	9*4
IVT_INT11	equ	11h*4
IVT_INT12	equ	12h*4
IVT_INT25	equ	25h*4
; how two copies meet: INT 12h with AX = BX = COPY_CALL asks the copy that is running, which
; answers with INT 11h, AX = COPY_CALL, BX = COPY_ANSWER
COPY_CALL	equ	5D7h
COPY_ANSWER	equ	88h
SK_POP_UP	equ	12Dh	; SideKick's segment: FFh here makes the next INT 28h pop it up

KEYBOARD_TEXT	segment byte public 'CODE'
	assume	cs:KEYBOARD_TEXT, ds:DGROUP, es:DGROUP	; (DS: and ES: are written out all the same)
	db	0
TAIL_BEFORE	dw	0	; INT9_HANDLER: KB_TAIL before the BIOS had the key
sessionNumber	dw	0	; the answers to installKeyboard's question: more than 0, another copy is running
; the vectors taken: SWAP_VECTOR exchanges each with the interrupt's, so these hold this module's
; handler until it is put in, and the old one after that
VECTOR_9	dd	INT9_HANDLER
VECTOR_11	dd	INT11_HANDLER
VECTOR_12	dd	INT12_HANDLER
SIDEKICK_SEG	dw	0	; SideKick's segment, 0 when it is not there (findSideKick)
ifndef TC101
KEYS_ARE_OFF	db	0	; nonzero: INT9_HANDLER leaves the keys alone (keysOff)
endif
; KEY_TABLE: the keys INT9_HANDLER looks for: the scan code, and the shift keys of which one must
; be down.  KEY_CODES has what each puts in the buffer.
KEY_TABLE	label	byte
	db	52h, SH_RIGHT	; Ins
	db	52h, SH_LEFT	; Ins
	db	52h, SH_CTRL	; Ins
	db	53h, SH_LEFT	; Del
	db	53h, SH_RIGHT	; Del
	db	53h, SH_CTRL	; Del
	db	39h, SH_ALT	; Space
	db	48h, SH_LEFT	; Up
	db	48h, SH_RIGHT	; Up
	db	4Bh, SH_LEFT	; Left
	db	4Bh, SH_RIGHT	; Left
	db	4Dh, SH_LEFT	; Right
	db	4Dh, SH_RIGHT	; Right
	db	50h, SH_LEFT	; Down
	db	50h, SH_RIGHT	; Down
	db	47h, SH_LEFT	; Home
	db	47h, SH_RIGHT	; Home
	db	4Fh, SH_LEFT	; End
	db	4Fh, SH_RIGHT	; End
	db	49h, SH_LEFT	; PgUp
	db	49h, SH_RIGHT	; PgUp
	db	51h, SH_LEFT	; PgDn
	db	51h, SH_RIGHT	; PgDn
ifndef TC101
	db	0Eh, SH_ALT	; Backspace
endif
KEY_COUNT	equ	($-KEY_TABLE)/2
KEY_CODES	label	byte	; as they go in the buffer: FFh, then the IDE's number for the key
	db	0FFh, 2	; right Shift+Ins
	db	0FFh, 2	; left Shift+Ins
	db	0FFh, 1	; Ctrl+Ins
	db	0FFh, 4	; left Shift+Del
	db	0FFh, 4	; right Shift+Del
	db	0FFh, 3	; Ctrl+Del
	db	0FFh, 5	; Alt+Space
	db	0FFh, 6	; left Shift+Up
	db	0FFh, 6	; right Shift+Up
	db	0FFh, 7	; left Shift+Left
	db	0FFh, 7	; right Shift+Left
	db	0FFh, 8	; left Shift+Right
	db	0FFh, 8	; right Shift+Right
	db	0FFh, 9	; left Shift+Down
	db	0FFh, 9	; right Shift+Down
	db	0FFh, 0Ah	; left Shift+Home
	db	0FFh, 0Ah	; right Shift+Home
	db	0FFh, 0Bh	; left Shift+End
	db	0FFh, 0Bh	; right Shift+End
	db	0FFh, 0Ch	; left Shift+PgUp
	db	0FFh, 0Ch	; right Shift+PgUp
	db	0FFh, 0Dh	; left Shift+PgDn
	db	0FFh, 0Dh	; right Shift+PgDn
ifndef TC101
	db	0FFh, 0Eh	; Alt+Backspace
endif

ifndef TC101
; keysOn, keysOff: INT9_HANDLER's extra keys on and off.
keysOn:	mov	ax, DGROUP
	mov	es, ax
	mov	ax, cs
	xor	al, es:HAVEEXTENDED
	mov	es, ax
	assume	es:KEYBOARD_TEXT
	mov	byte ptr es:KEYS_ARE_OFF, 0
	retf
	assume	es:DGROUP
keysOff:	mov	ax, DGROUP
	mov	es, ax
	mov	ax, cs
	xor	al, es:HAVEEXTENDED
	mov	es, ax
	assume	es:KEYBOARD_TEXT
	mov	byte ptr es:KEYS_ARE_OFF, 1
	retf
	assume	es:DGROUP
endif

; findSideKick: SIDEKICK_SEG set to SideKick's segment, or to 0: it is there when the word before
; INT 8's handler is "BI" and the word before INT 25h's is "SK".  In protected mode it is not
; looked for.
findSideKick:	mov	ax, DGROUP
	mov	es, ax
	cmp	es:HAVEEXTENDED, 0
	je	@@realMode
	mov	ax, cs
	xor	al, es:HAVEEXTENDED
	mov	es, ax
	assume	es:KEYBOARD_TEXT
	mov	word ptr es:SIDEKICK_SEG, 0
	retf
	assume	es:DGROUP
@@realMode:	push	si
	push	es
	xor	ax, ax
	mov	es, ax
	les	si, dword ptr es:[IVT_INT8]
	cmp	word ptr es:[si-2], 'IB'
	jne	@@store
	mov	es, ax
	les	si, dword ptr es:[IVT_INT25]
	cmp	word ptr es:[si-2], 'KS'
	jne	@@store
	mov	ax, es
@@store:	mov	cs:SIDEKICK_SEG, ax
	pop	es
	pop	si
	retf

; popUpSideKick: SideKick, if it was found, told to come up at the INT 28h given here.
popUpSideKick:	push	es
	mov	ax, cs:SIDEKICK_SEG
	or	ax, ax
	je	@@notThere
	mov	es, ax
	mov	byte ptr es:[SK_POP_UP], 0FFh
	int	28h
@@notThere:	pop	es
	retf

; sideKickSegment: AX = SIDEKICK_SEG.
sideKickSegment:	mov	ax, cs:SIDEKICK_SEG
	retf

; switchInt9: INT 9's vector exchanged with VECTOR_9: called once it puts INT9_HANDLER in, called
; again it takes it out.  Nothing is done in protected mode.
switchInt9:	push	si
	push	di
ifndef TC101
	mov	ax, DGROUP
	mov	es, ax
	cmp	es:HAVEEXTENDED, 0
	jne	@@leave
endif
	mov	si, IVT_INT9
	mov	di, offset VECTOR_9
	call	SWAP_VECTOR
@@leave:	pop	di
	pop	si
	retf

; SWAP_VECTOR: the interrupt vector at 0:SI exchanged with the far pointer at offset DI here, by
; DOS (INT 21h AH=35h and 25h).  In protected mode only INT 9's is.  All registers are kept.
SWAP_VECTOR:	push	es
	mov	ax, DGROUP
	mov	es, ax
	cmp	es:HAVEEXTENDED, 0
	pop	es
	je	@@swap
	cmp	si, IVT_INT9
	je	@@swap
	ret
@@swap:	push	ax
	push	bx
	push	cx
	push	dx
	push	si
	push	di
	push	ds
	push	es
	shr	si, 1
	shr	si, 1	; the interrupt's number
	mov	ax, si
	mov	ah, 35h
	int	21h
	push	es
	push	bx
	mov	ax, DGROUP
	mov	es, ax
	mov	ax, cs
	xor	al, es:HAVEEXTENDED
	mov	es, ax
	mov	dx, es:[di]
	mov	ds, es:[di+2]
	mov	ax, si
	mov	ah, 25h
	int	21h
	pop	word ptr es:[di]
	pop	word ptr es:[di+2]
	pop	es
	pop	ds
	pop	di
	pop	si
	pop	dx
	pop	cx
	pop	bx
	pop	ax
	ret

; INT9_HANDLER: INT 9.  The old handler (in protected mode, DOS call E400h with BL=9) takes the key
; first.  Then, when a key of KEY_TABLE went down and keys are on, its code from KEY_CODES goes in
; the BIOS keyboard buffer: over the key the BIOS has just put there, or, when it put none, as a
; new one (dropped when the buffer is full).
INT9_HANDLER:	push	ax
	push	es
	push	ds
	mov	ax, DGROUP
	mov	es, ax
	mov	ax, cs
	xor	al, es:HAVEEXTENDED
	mov	ds, ax
	mov	ax, BIOS_SEG
	mov	es, ax
	assume	ds:KEYBOARD_TEXT, es:BIOS_DATA
	mov	ax, es:KB_TAIL
	mov	ds:TAIL_BEFORE, ax
	in	al, 60h	; the scan code
	mov	ah, es:KB_FLAGS
	pop	es	; the caller's DS, kept in ES until it goes back on the stack
	assume	es:DGROUP
	push	ax
	push	es
	mov	ax, DGROUP
	mov	es, ax
	cmp	es:HAVEEXTENDED, 0
	pop	es
	je	@@realMode
	push	ds
	push	es
	pusha
	mov	ax, 0E400h
	mov	bl, 9
	int	21h
	popa
	pop	es
	pop	ds
	jmp	@@handled
@@realMode:	xor	ah, ah
	pushf
	call	dword ptr ds:VECTOR_9
@@handled:	sti
	pop	ax
	push	es	; (the caller's DS)
	test	al, 80h
	jne	@@leave	; a key let go
ifndef TC101
	cmp	byte ptr ds:KEYS_ARE_OFF, 0
	jne	@@leave
endif
	push	cx
	push	di
	mov	di, offset KEY_TABLE
	mov	cx, KEY_COUNT
@@nextKey:	cmp	al, [di]
	jne	@@notThis
	test	[di+1], ah
	jne	@@found
@@notThis:	inc	di
	inc	di
	loop	@@nextKey
	jmp	@@restore
@@found:	mov	ax, [di+KEY_CODES-KEY_TABLE]
	mov	cx, BIOS_SEG
	mov	es, cx
	assume	es:BIOS_DATA
	mov	di, ds:TAIL_BEFORE
	cmp	di, es:KB_TAIL
	jne	@@store	; the BIOS put a key there: change it
	mov	cx, di
	inc	di
	inc	di
	cmp	di, offset KB_BUFFER_END
	jne	@@notAtEnd
	mov	di, offset KB_BUFFER
@@notAtEnd:	cmp	di, es:KB_HEAD
	je	@@restore	; full
	mov	es:KB_TAIL, di
	mov	di, cx
@@store:	mov	es:[di], ax
@@restore:	pop	di
	pop	cx
@@leave:	pop	ds
	pop	es
	assume	ds:DGROUP, es:DGROUP
	pop	ax
	iret

; installKeyboard: SideKick looked for, and another copy of the program: INT11_HANDLER is put in, an INT
; 12h asks the question (INT12_HANDLER), and sessionNumber counts the answers.  Then INT 11h is
; put back and INT12_HANDLER goes in, to answer the copies that come later.
installKeyboard:	push	ax
	push	bx
	push	si
	push	di
	push	cs
	call	findSideKick
	mov	si, IVT_INT11
	mov	di, offset VECTOR_11
	call	SWAP_VECTOR
	mov	ax, COPY_CALL
	mov	bx, ax
	int	12h
	call	SWAP_VECTOR
	mov	si, IVT_INT12
	mov	di, offset VECTOR_12
	call	SWAP_VECTOR
	pop	di
	pop	si
	pop	bx
	pop	ax
	retf

; restoreKeyboard: INT12_HANDLER taken out.
restoreKeyboard:	push	si
	push	di
	mov	si, IVT_INT12
	mov	di, offset VECTOR_12
	call	SWAP_VECTOR
	pop	di
	pop	si
	retf

; INT11_HANDLER: INT 11h, while installKeyboard waits for an answer: another copy's counted, then the
; old handler.
INT11_HANDLER:	cmp	ax, COPY_CALL
	jne	@@oldHandler
	cmp	bx, COPY_ANSWER
	jne	@@oldHandler
	push	ax
	push	ds
	mov	ax, DGROUP
	mov	ds, ax
	mov	ax, cs
	xor	al, ds:HAVEEXTENDED
	mov	ds, ax
	assume	ds:KEYBOARD_TEXT
	inc	word ptr ds:sessionNumber
	pop	ds
	assume	ds:DGROUP
	pop	ax
@@oldHandler:	jmp	dword ptr cs:VECTOR_11

; INT12_HANDLER: INT 12h: a later copy's question answered, then the old handler.  (CX=101h is
; not looked at by INT11_HANDLER.)
INT12_HANDLER:	cmp	ax, bx
	jne	@@oldHandler
	cmp	ax, COPY_CALL
	jne	@@oldHandler
	push	ax
	push	bx
	push	cx
	mov	bx, COPY_ANSWER
	mov	cx, 101h
	int	11h
	pop	cx
	pop	bx
	pop	ax
@@oldHandler:	jmp	dword ptr cs:VECTOR_12
KEYBOARD_TEXT	ends
	end
