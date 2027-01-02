; /* target: seg001 */
; /* place: KEYBOARD_TEXT seg001:0002 */
; /* opts: /mu */
; /* in 3.0: 34 at 0000 */
; KEYBOARD.ASM: the interrupt handler for the keyboard.  BCX.EXE and BCX.OVY have the same module
; (xloader/src/loader/KEYS.ASM); there it can run in protected mode, and so it works both ways.
; It does three things:
; - INT 9: while keys are on (keysOn), it puts codes of the IDE's own into the BIOS keyboard buffer
;   for shifted editing keys that have no code of their own, or none at all, in the BIOS;
; - INT 11h and INT 12h: a copy of the program finds out whether another is running already;
; - SideKick: found by its signatures, and popped up.
; 3.0 always runs in protected mode, and its handlers may write to their own segment.  They do more:
; - INT 9 gives the keys with Ctrl and Alt that have no code in the BIOS codes as the newer keyboards have them
;   (it does not touch those with Shift), and keeps the shift keys of each key that went into the BIOS's buffer;
; - INT 16h: uses the BIOS's functions for the newer keyboards, if it has them, and forgets the shift keys of a
;   key when that key is taken.
; So the IDE learns with shiftsOfKey() which shift keys were down when the key was pressed.
; All functions are far; KEYS.H describes them for C.
	.286p
	locals
ifndef TC101
	public	keysOn, keysOff
endif
	public	findSideKick, popUpSideKick, sideKickSegment
	public	switchInt9, installKeyboard, restoreKeyboard, sessionNumber

ifdef BC30
	public	shiftsOfKey, sessionCount
endif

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
	org	96h
KB_FLAGS3	db	?	; KB3_
BIOS_DATA	ends

; the shift keys' bits in KB_FLAGS
SH_RIGHT	equ	1
SH_LEFT	equ	2
SH_CTRL	equ	4
SH_ALT	equ	8
SH_SCROLL	equ	10h	; Scroll Lock is on
SH_NUM	equ	20h	; Num Lock is on
KEY_GREY	equ	10h	; 3.0, in place of SH_SCROLL: one of the keys that only the newer keyboards have
; the bits in KB_FLAGS3
KB3_ENHANCED	equ	10h	; the keyboard is one of 101 keys
KB3_E0	equ	2	; the last code was E0h: the next is of a grey key
; interrupt vectors, in segment 0
IVT_INT8	equ	8*4
IVT_INT9	equ	9*4
IVT_INT11	equ	11h*4
IVT_INT12	equ	12h*4
IVT_INT16	equ	16h*4
IVT_INT25	equ	25h*4
; how two copies meet: INT 12h with AX = BX = COPY_CALL asks the copy that is running, which
; answers with INT 11h, AX = COPY_CALL, BX = COPY_ANSWER
COPY_CALL	equ	5D7h
COPY_ANSWER	equ	88h
SK_POP_UP	equ	12Dh	; SideKick's segment: FFh here makes the next INT 28h pop it up

KEYBOARD_TEXT	segment byte public 'CODE'
	assume	cs:KEYBOARD_TEXT, ds:DGROUP, es:DGROUP	; (DS: and ES: are written out all the same)
ifdef BC30
KEY_NOW	dw	0	; INT9_HANDLER: the scan code, and the shift keys
TAIL_BEFORE	dw	0	; KB_TAIL, or for INT16_HANDLER KB_HEAD, before the BIOS had the key
sessionNumber	dw	0	; the answers to installKeyboard's question: more than 0, another copy is running
; the vectors taken: SWAP_VECTOR exchanges each with the interrupt's, so these hold this module's
; handler until it is put in, and the old one after that
VECTOR_9	dd	INT9_HANDLER
VECTOR_11	dd	INT11_HANDLER
VECTOR_12	dd	INT12_HANDLER
VECTOR_16	dd	INT16_HANDLER
SIDEKICK_SEG	dw	0	; SideKick's segment, 0 when it is not there (findSideKick)
KEYS_ARE_OFF	db	0	; nonzero: the handlers leave the keys alone (keysOff)
NEW_FUNCTIONS	db	1	; added to functions 0 to 2 of INT 16h: 10h when the BIOS has functions 10h to 12h, 0
			; when it does not.  1: INT16_HANDLER has not found out yet
; the keys INT9_HANDLER looks for while Ctrl is down, and while Alt is: the scan code, and the one that goes
; into the buffer for it, with 0 for the character
CTRL_KEYS	label	byte
	db	2, 0B9h	; 1
	db	4, 0BBh	; 3
	db	5, 0BCh	; 4
	db	6, 0BDh	; 5
	db	8, 0BFh	; 7
	db	9, 0C0h	; 8
	db	0Ah, 0C1h	; 9
	db	0Bh, 0B8h	; 0
	db	0Dh, 0B1h	; =
	db	0Fh, 94h	; Tab
	db	27h, 0BAh	; ;
	db	28h, 0B2h	; '
	db	29h, 0B3h	; `
	db	33h, 0B4h	; ,
	db	34h, 0BEh	; .
	db	35h, 0B5h	; /
	db	37h, 96h	; grey*
	db	48h, 8Dh	; Up
	db	4Ah, 8Eh	; grey-
	db	4Ch, 8Fh	; 5(keypad)
	db	4Eh, 90h	; grey+
	db	50h, 91h	; Down
	db	52h, 52h	; Ins
	db	53h, 53h	; Del
CTRL_COUNT	equ	($-CTRL_KEYS)/2
ALT_KEYS	label	byte
	db	1, 1	; Esc
	db	0Eh, 0Eh	; Backspace
	db	0Fh, 0A5h	; Tab
	db	1Ah, 1Ah	; [
	db	1Bh, 1Bh	; ]
	db	1Ch, 1Ch	; Enter
	db	27h, 27h	; ;
	db	28h, 28h	; '
	db	29h, 29h	; `
	db	2Bh, 2Bh	; \
	db	33h, 33h	; ,
	db	34h, 34h	; .
	db	35h, 35h	; /
	db	37h, 37h	; grey*
	db	4Ah, 4Ah	; grey-
	db	4Eh, 4Eh	; grey+
	db	53h, 0A3h	; Del
ALT_COUNT	equ	($-ALT_KEYS)/2
; the shift keys of the keys that are in the BIOS's buffer, a ring.  At SHIFTS_TAKEN is what belongs to the key
; that is taken next, at SHIFTS_PUT the first free place
SHIFT_RING	db	256 dup (0)
SHIFT_RING_END	label	byte
SHIFTS_TAKEN	dw	SHIFT_RING
SHIFTS_PUT	dw	SHIFT_RING

; shiftsOfKey: AX = the shift keys (SH_, KEY_GREY) that were down with the key that the BIOS gives next.  collectKeys
; (KEYQUEUE.ASM) asks before it takes the key.
shiftsOfKey:	xchg	bx, ax
	mov	bx, cs:SHIFTS_TAKEN
	mov	bl, cs:[bx]
	xor	bh, bh
	xchg	bx, ax
	retf

; TAKE_SHIFTS: on to the shift keys of the next key, when a key was taken.  All registers are kept.
TAKE_SHIFTS:	push	bx
	mov	bx, cs:SHIFTS_TAKEN
	cmp	bx, cs:SHIFTS_PUT
	je	@@empty
	inc	bx
	cmp	bx, offset SHIFT_RING_END
	jne	@@notAtEnd
	mov	bx, offset SHIFT_RING
@@notAtEnd:	mov	cs:SHIFTS_TAKEN, bx
@@empty:	pop	bx
	ret

; PUT_SHIFTS: the shift keys in DL kept for a key that goes into the BIOS's buffer.
PUT_SHIFTS:	push	bx
	mov	bx, cs:SHIFTS_PUT
	inc	bx
	cmp	bx, offset SHIFT_RING_END
	jne	@@notAtEnd
	mov	bx, offset SHIFT_RING
@@notAtEnd:	cmp	bx, cs:SHIFTS_TAKEN
	je	@@full
	xchg	bx, cs:SHIFTS_PUT
	mov	cs:[bx], dl
@@full:	pop	bx
	ret

else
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

endif
ifdef BC30
; keysOn, keysOff: the handlers' extra work on and off.
keysOn:	mov	byte ptr cs:KEYS_ARE_OFF, 0
	retf

keysOff:	mov	byte ptr cs:KEYS_ARE_OFF, 1
	retf

; findSideKick: SIDEKICK_SEG set to SideKick's segment, or to 0: it is there when the word before
; INT 8's handler is "BI" and the word before INT 25h's is "SK".
findSideKick:	push	si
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

else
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

endif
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

ifdef BC30
; sessionCount: AX = sessionNumber.
sessionCount:	mov	ax, cs:sessionNumber
	retf

endif
; switchInt9: INT 9's vector exchanged with VECTOR_9: called once it puts INT9_HANDLER in, called
; again it takes it out.  Nothing is done in protected mode.  In 3.0 INT 16h's goes with it, in
; protected mode.
switchInt9:	push	si
	push	di
ifndef BC30
ifndef TC101
	mov	ax, DGROUP
	mov	es, ax
	cmp	es:HAVEEXTENDED, 0
	jne	@@leave
endif
endif
	mov	si, IVT_INT9
	mov	di, offset VECTOR_9
	call	SWAP_VECTOR
ifdef BC30
	mov	si, IVT_INT16
	mov	di, offset VECTOR_16
	call	SWAP_VECTOR
endif
@@leave:	pop	di
	pop	si
	retf

; SWAP_VECTOR: the interrupt vector at 0:SI exchanged with the far pointer at offset DI here, by
; DOS (INT 21h AH=35h and 25h).  In protected mode only INT 9's is.  All registers are kept.
ifdef BC30
SWAP_VECTOR:	push	ax
else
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
endif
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
ifdef BC30
	mov	ax, cs
	mov	es, ax
else
	mov	ax, DGROUP
	mov	es, ax
	mov	ax, cs
	xor	al, es:HAVEEXTENDED
	mov	es, ax
endif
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

ifdef BC30
; INT9_HANDLER: INT 9.  The old handler takes the key first.  Then, when a key went down and keys are on, its shift
; keys are kept, and when Ctrl or Alt is down and the key is in their table, its code goes in the BIOS keyboard
; buffer: over the key the BIOS has just put there, or, when it put none, as a new one (dropped when the buffer is full).
INT9_HANDLER:	push	ax
	push	es
	mov	ax, BIOS_SEG
	mov	es, ax
	assume	es:BIOS_DATA
	mov	ax, es:KB_TAIL
	mov	cs:TAIL_BEFORE, ax
	cmp	ax, es:KB_HEAD
	jne	@@notEmpty
	mov	ax, cs:SHIFTS_TAKEN	; no keys: no shift keys
	mov	cs:SHIFTS_PUT, ax
@@notEmpty:	in	al, 60h	; the scan code
	mov	ah, es:KB_FLAGS
	and	ah, not SH_SCROLL
	test	es:KB_FLAGS3, KB3_ENHANCED
	je	@@notGrey
	test	es:KB_FLAGS3, KB3_E0
	je	@@notGrey
	or	ah, KEY_GREY
@@notGrey:	mov	cs:KEY_NOW, ax
	mov	ah, es:KB_FLAGS	; (not used)
	pop	es
	assume	es:DGROUP
	xor	ah, ah
	pushf
	call	dword ptr cs:VECTOR_9
	sti
	mov	ax, cs:KEY_NOW
	push	es
	test	al, 80h
	jne	@@away	; a key let go
	cmp	byte ptr cs:KEYS_ARE_OFF, 0
	jne	@@away
	push	cx
	push	dx
	push	di
	mov	cx, BIOS_SEG
	mov	es, cx
	assume	es:BIOS_DATA
	test	ah, KEY_GREY
	jne	@@shiftsRight
	test	ah, SH_NUM
	je	@@shiftsRight
	cmp	al, 47h	; on the keypad, Num Lock on: Shift only makes
	jb	@@shiftsRight	; the editing keys of the digits
	cmp	al, 53h
	ja	@@shiftsRight
	cmp	al, 4Ah
	je	@@shiftsRight
	cmp	al, 4Eh
	je	@@shiftsRight
	and	ah, not (SH_LEFT + SH_RIGHT)
@@shiftsRight:	mov	dl, ah
	mov	di, cs:TAIL_BEFORE
	cmp	di, es:KB_TAIL
	je	@@search	; the BIOS put no key there
	test	ah, SH_ALT
	je	@@putShifts
	mov	cx, es:[di]
	test	cl, cl
	je	@@putShifts
	cmp	cl, 0F0h
	je	@@putShifts
	cmp	cl, ' '
	je	@@putShifts
	and	dl, not SH_ALT	; Alt has made a character: it is part of it
	mov	ah, dl
@@putShifts:	call	PUT_SHIFTS
	jmp	short @@search
@@away:	jmp	@@leave
@@search:	test	ah, SH_ALT
	jne	@@alt
	test	ah, SH_CTRL
	jne	@@ctrl
	mov	di, offset CTRL_KEYS
	mov	cx, 0
	jmp	short @@compare
@@alt:	mov	di, offset ALT_KEYS
	mov	cx, ALT_COUNT
	jmp	short @@compare
@@ctrl:	mov	di, offset CTRL_KEYS
	mov	cx, CTRL_COUNT
@@compare:	jcxz	@@restore
@@nextKey:	cmp	al, cs:[di]
	je	@@found
	inc	di
	inc	di
	loop	@@nextKey
	jmp	@@restore
@@found:	mov	ah, cs:[di+1]
	sub	al, al
	mov	cx, BIOS_SEG
	mov	es, cx
	mov	di, cs:TAIL_BEFORE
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
	call	PUT_SHIFTS
@@store:	mov	es:[di], ax
@@restore:	pop	di
	pop	dx
	pop	cx
@@leave:	pop	es
	assume	es:DGROUP
	pop	ax
	iret

else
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

endif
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
ifdef BC30
	inc	word ptr cs:sessionNumber
else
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
endif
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

ifdef BC30
; INT16_HANDLER: INT 16h.  The first call finds out whether the BIOS has functions 10h to 12h: function 12h gives all of
; KB_FLAGS in AL (asked twice, in case an interrupt changes it meanwhile).  Functions 0 to 2 become those then, which
; also give the keys of the newer keyboards.  When function 0 or 10h has taken a key, its shift keys are taken, too.
INT16_HANDLER:	cmp	byte ptr cs:KEYS_ARE_OFF, 0
	jne	@@oldHandler
	cmp	byte ptr cs:NEW_FUNCTIONS, 1
	jne	@@known
	mov	byte ptr cs:NEW_FUNCTIONS, 0
	push	ax
	push	es
	mov	ax, BIOS_SEG
	mov	es, ax
	assume	es:BIOS_DATA
	mov	al, es:KB_FLAGS
	push	ax
	mov	es:KB_FLAGS, 0FFh
	mov	ah, 12h
	pushf
	call	dword ptr cs:VECTOR_16
	cmp	al, 0FFh
	je	@@hasThem
	mov	es:KB_FLAGS, 0FFh
	mov	ah, 12h
	pushf
	call	dword ptr cs:VECTOR_16
	cmp	al, 0FFh
	jne	@@hasNot
@@hasThem:	or	byte ptr cs:NEW_FUNCTIONS, 10h
@@hasNot:	pop	ax
	mov	es:KB_FLAGS, al
	pop	es
	assume	es:DGROUP
	pop	ax
@@known:	cmp	ah, 2
	ja	@@noChange
	or	ah, cs:NEW_FUNCTIONS
@@noChange:	or	ah, ah
	je	@@take
	cmp	ah, 10h
	je	@@take
@@oldHandler:	jmp	dword ptr cs:VECTOR_16
@@take:	push	ax
	push	es
	mov	ax, BIOS_SEG
	mov	es, ax
	assume	es:BIOS_DATA
	mov	ax, es:KB_HEAD
	mov	cs:TAIL_BEFORE, ax
	pop	es
	pop	ax
	pushf
	call	dword ptr cs:VECTOR_16
	push	ax
	push	es
	mov	ax, BIOS_SEG
	mov	es, ax
	mov	ax, cs:TAIL_BEFORE
	cmp	ax, es:KB_HEAD
	je	@@nothing
	call	TAKE_SHIFTS
@@nothing:	pop	es
	assume	es:DGROUP
	pop	ax
	iret
endif
KEYBOARD_TEXT	ends
	end
