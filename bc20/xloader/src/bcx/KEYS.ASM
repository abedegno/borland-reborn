	.286p
	locals
; KEYS.ASM: the keyboard handler BCX.EXE has before C0 (KEYS_TEXT).  BC.EXE, the real-mode IDE,
; and BCX.OVY have the same module; in BCX.OVY it runs in protected mode, so it works both ways.
; It does three things:
; - INT 9: while keys are on (_KEYS_ON), the shifted editing keys the BIOS gives no code of
;   their own, or no key at all, put the IDE's codes in the BIOS keyboard buffer;
; - INT 11h and INT 12h: a copy of the program finds out whether another is running already;
; - SideKick: found by its signatures, and popped up (BCX.EXE does not use that).
	public	_KEYS_START, _KEYS_END, _KEYS_ON, _KEYS_OFF, _SWAP_INT9
	public	_other_copies
	public	FIND_SIDEKICK, POP_UP_SIDEKICK, SIDEKICK_SEGMENT

_DATA	segment byte public 'DATA'
	db	8 dup (0)	; after MAIN.C's data; nothing reads it	;@07CA8
; what a code segment and its data alias differ by: 0 in real mode, 8 (the difference of the two
; selectors) in protected mode.  Always 0 in BCX.EXE.
CODE_TO_DATA	db	0	;@07CB0
	db	3 dup (0)	; (nothing reads it)
_DATA	ends
DGROUP	group	_DATA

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

KEYS_TEXT	segment byte public 'CODE'
	assume	cs:KEYS_TEXT, ds:DGROUP, es:DGROUP	; (every other DS: or ES: is written out)
	db	0	;@00000
TAIL_BEFORE	dw	0	; INT9_HANDLER: KB_TAIL before the BIOS had the key	;@00001
_other_copies	dw	0	; the answers to _KEYS_START's question: more than 0, another copy is running	;@00003
; the vectors taken: SWAP_VECTOR exchanges each with the interrupt's, so these hold this module's
; handler until it is put in, and the old one after that
VECTOR_9	dd	INT9_HANDLER	;@00005
VECTOR_11	dd	INT11_HANDLER	;@00009
VECTOR_12	dd	INT12_HANDLER	;@0000D
SIDEKICK_SEG	dw	0	; SideKick's segment, 0 when it is not there (FIND_SIDEKICK)	;@00011
KEYS_ARE_OFF	db	0	; nonzero: INT9_HANDLER leaves the keys alone (_KEYS_OFF)	;@00013
; KEY_TABLE: the keys INT9_HANDLER looks for: the scan code, and the shift keys of which one must
; be down.  KEY_CODES has what each puts in the buffer.
KEY_TABLE	label	byte
	db	52h, SH_RIGHT	; Ins	;@00014
	db	52h, SH_LEFT	; Ins	;@00016
	db	52h, SH_CTRL	; Ins	;@00018
	db	53h, SH_LEFT	; Del	;@0001A
	db	53h, SH_RIGHT	; Del	;@0001C
	db	53h, SH_CTRL	; Del	;@0001E
	db	39h, SH_ALT	; Space	;@00020
	db	48h, SH_LEFT	; Up	;@00022
	db	48h, SH_RIGHT	; Up	;@00024
	db	4Bh, SH_LEFT	; Left	;@00026
	db	4Bh, SH_RIGHT	; Left	;@00028
	db	4Dh, SH_LEFT	; Right	;@0002A
	db	4Dh, SH_RIGHT	; Right	;@0002C
	db	50h, SH_LEFT	; Down	;@0002E
	db	50h, SH_RIGHT	; Down	;@00030
	db	47h, SH_LEFT	; Home	;@00032
	db	47h, SH_RIGHT	; Home	;@00034
	db	4Fh, SH_LEFT	; End	;@00036
	db	4Fh, SH_RIGHT	; End	;@00038
	db	49h, SH_LEFT	; PgUp	;@0003A
	db	49h, SH_RIGHT	; PgUp	;@0003C
	db	51h, SH_LEFT	; PgDn	;@0003E
	db	51h, SH_RIGHT	; PgDn	;@00040
	db	0Eh, SH_ALT	; Backspace	;@00042
KEY_COUNT	equ	($-KEY_TABLE)/2
KEY_CODES	label	byte	; as they go in the buffer: FFh, then the IDE's number for the key
	db	0FFh, 2	; right Shift+Ins	;@00044
	db	0FFh, 2	; left Shift+Ins	;@00046
	db	0FFh, 1	; Ctrl+Ins	;@00048
	db	0FFh, 4	; left Shift+Del	;@0004A
	db	0FFh, 4	; right Shift+Del	;@0004C
	db	0FFh, 3	; Ctrl+Del	;@0004E
	db	0FFh, 5	; Alt+Space	;@00050
	db	0FFh, 6	; left Shift+Up	;@00052
	db	0FFh, 6	; right Shift+Up	;@00054
	db	0FFh, 7	; left Shift+Left	;@00056
	db	0FFh, 7	; right Shift+Left	;@00058
	db	0FFh, 8	; left Shift+Right	;@0005A
	db	0FFh, 8	; right Shift+Right	;@0005C
	db	0FFh, 9	; left Shift+Down	;@0005E
	db	0FFh, 9	; right Shift+Down	;@00060
	db	0FFh, 0Ah	; left Shift+Home	;@00062
	db	0FFh, 0Ah	; right Shift+Home	;@00064
	db	0FFh, 0Bh	; left Shift+End	;@00066
	db	0FFh, 0Bh	; right Shift+End	;@00068
	db	0FFh, 0Ch	; left Shift+PgUp	;@0006A
	db	0FFh, 0Ch	; right Shift+PgUp	;@0006C
	db	0FFh, 0Dh	; left Shift+PgDn	;@0006E
	db	0FFh, 0Dh	; right Shift+PgDn	;@00070
	db	0FFh, 0Eh	; Alt+Backspace	;@00072

; _KEYS_ON, _KEYS_OFF: INT9_HANDLER's extra keys on and off.
_KEYS_ON:	mov	ax, DGROUP	;@00074
	mov	es, ax	;@00077
	mov	ax, cs	;@00079
	xor	al, es:CODE_TO_DATA	;@0007B
	mov	es, ax	;@00080
	mov	byte ptr es:KEYS_ARE_OFF, 0	;@00082
	retf	;@00088
_KEYS_OFF:	mov	ax, DGROUP	;@00089
	mov	es, ax	;@0008C
	mov	ax, cs	;@0008E
	xor	al, es:CODE_TO_DATA	;@00090
	mov	es, ax	;@00095
	mov	byte ptr es:KEYS_ARE_OFF, 1	;@00097
	retf	;@0009D

; FIND_SIDEKICK: SIDEKICK_SEG set to SideKick's segment, or to 0: it is there when the word before
; INT 8's handler is "BI" and the word before INT 25h's is "SK".  In protected mode it is not
; looked for.
FIND_SIDEKICK:	mov	ax, DGROUP	;@0009E
	mov	es, ax	;@000A1
	cmp	es:CODE_TO_DATA, 0	;@000A3
	je	@@1	;@000A9
	mov	ax, cs	;@000AB
	xor	al, es:CODE_TO_DATA	;@000AD
	mov	es, ax	;@000B2
	mov	word ptr es:SIDEKICK_SEG, 0	;@000B4
	retf	;@000BB
@@1:	push	si	;@000BC
	push	es	;@000BD
	xor	ax, ax	;@000BE
	mov	es, ax	;@000C0
	les	si, dword ptr es:[IVT_INT8]	;@000C2
	cmp	word ptr es:[si-2], 'IB'	;@000C7
	jne	@@2	;@000CD
	mov	es, ax	;@000CF
	les	si, dword ptr es:[IVT_INT25]	;@000D1
	cmp	word ptr es:[si-2], 'KS'	;@000D6
	jne	@@2	;@000DC
	mov	ax, es	;@000DE
@@2:	mov	cs:SIDEKICK_SEG, ax	;@000E0
	pop	es	;@000E4
	pop	si	;@000E5
	retf	;@000E6

; POP_UP_SIDEKICK: SideKick, if it was found, told to come up at the INT 28h given here.
POP_UP_SIDEKICK:	push	es	;@000E7
	mov	ax, cs:SIDEKICK_SEG	;@000E8
	or	ax, ax	;@000EC
	je	@@1	;@000EE
	mov	es, ax	;@000F0
	mov	byte ptr es:[SK_POP_UP], 0FFh	;@000F2
	int	28h	;@000F8
@@1:	pop	es	;@000FA
	retf	;@000FB

; SIDEKICK_SEGMENT: AX = SIDEKICK_SEG.
SIDEKICK_SEGMENT:	mov	ax, cs:SIDEKICK_SEG	;@000FC
	retf	;@00100

; _SWAP_INT9: INT 9's vector exchanged with VECTOR_9: called once it puts INT9_HANDLER in, called
; again it takes it out.  Nothing is done in protected mode.
_SWAP_INT9:	push	si	;@00101
	push	di	;@00102
	mov	ax, DGROUP	;@00103
	mov	es, ax	;@00106
	cmp	es:CODE_TO_DATA, 0	;@00108
	jne	@@1	;@0010E
	mov	si, IVT_INT9	;@00110
	mov	di, offset VECTOR_9	;@00113
	call	SWAP_VECTOR	;@00116
@@1:	pop	di	;@00119
	pop	si	;@0011A
	retf	;@0011B

; SWAP_VECTOR: the interrupt vector at 0:SI exchanged with the far pointer at offset DI here, by
; DOS (INT 21h AH=35h and 25h).  In protected mode only INT 9's is.  All registers are kept.
SWAP_VECTOR:	push	es	;@0011C
	mov	ax, DGROUP	;@0011D
	mov	es, ax	;@00120
	cmp	es:CODE_TO_DATA, 0	;@00122
	pop	es	;@00128
	je	@@1	;@00129
	cmp	si, IVT_INT9	;@0012B
	je	@@1	;@0012E
	ret	;@00130
@@1:	push	ax	;@00131
	push	bx	;@00132
	push	cx	;@00133
	push	dx	;@00134
	push	si	;@00135
	push	di	;@00136
	push	ds	;@00137
	push	es	;@00138
	shr	si, 1	;@00139
	shr	si, 1	; the interrupt's number	;@0013B
	mov	ax, si	;@0013D
	mov	ah, 35h	;@0013F
	int	21h	;@00141
	push	es	;@00143
	push	bx	;@00144
	mov	ax, DGROUP	;@00145
	mov	es, ax	;@00148
	mov	ax, cs	;@0014A
	xor	al, es:CODE_TO_DATA	;@0014C
	mov	es, ax	;@00151
	mov	dx, es:[di]	;@00153
	mov	ds, es:[di+2]	;@00156
	mov	ax, si	;@0015A
	mov	ah, 25h	;@0015C
	int	21h	;@0015E
	pop	word ptr es:[di]	;@00160
	pop	word ptr es:[di+2]	;@00163
	pop	es	;@00167
	pop	ds	;@00168
	pop	di	;@00169
	pop	si	;@0016A
	pop	dx	;@0016B
	pop	cx	;@0016C
	pop	bx	;@0016D
	pop	ax	;@0016E
	ret	;@0016F

; INT9_HANDLER: INT 9.  The old handler (in protected mode, DOS call E400h with BL=9) takes the key
; first.  Then, when a key of KEY_TABLE went down and keys are on, its code from KEY_CODES goes in
; the BIOS keyboard buffer: over the key the BIOS has just put there, or, when it put none, as a
; new one (dropped when the buffer is full).
INT9_HANDLER:	push	ax	;@00170
	push	es	;@00171
	push	ds	;@00172
	mov	ax, DGROUP	;@00173
	mov	es, ax	;@00176
	mov	ax, cs	;@00178
	xor	al, es:CODE_TO_DATA	;@0017A
	mov	ds, ax	;@0017F
	mov	ax, BIOS_SEG	;@00181
	mov	es, ax	;@00184
	mov	ax, es:KB_TAIL	;@00186
	mov	ds:TAIL_BEFORE, ax	;@0018A
	in	al, 60h	; the scan code	;@0018D
	mov	ah, es:KB_FLAGS	;@0018F
	pop	es	; the caller's DS, kept in ES until it goes back on the stack	;@00194
	push	ax	;@00195
	push	es	;@00196
	mov	ax, DGROUP	;@00197
	mov	es, ax	;@0019A
	cmp	es:CODE_TO_DATA, 0	;@0019C
	pop	es	;@001A2
	je	@@1	;@001A3
	push	ds	;@001A5
	push	es	;@001A6
	pusha	;@001A7
	mov	ax, 0E400h	;@001A8
	mov	bl, 9	;@001AB
	int	21h	;@001AD
	popa	;@001AF
	pop	es	;@001B0
	pop	ds	;@001B1
	jmp	@@2	;@001B2
@@1:	xor	ah, ah	;@001B5
	pushf	;@001B7
	call	dword ptr ds:VECTOR_9	;@001B8
@@2:	sti	;@001BC
	pop	ax	;@001BD
	push	es	; (the caller's DS)	;@001BE
	test	al, 80h	;@001BF
	jne	@@9	; a key let go	;@001C1
	cmp	byte ptr ds:KEYS_ARE_OFF, 0	;@001C3
	jne	@@9	;@001C8
	push	cx	;@001CA
	push	di	;@001CB
	mov	di, offset KEY_TABLE	;@001CC
	mov	cx, KEY_COUNT	;@001CF
@@3:	cmp	al, [di]	;@001D2
	jne	@@4	;@001D4
	test	[di+1], ah	;@001D6
	jne	@@5	;@001D9
@@4:	inc	di	;@001DB
	inc	di	;@001DC
	loop	@@3	;@001DD
	jmp	@@8	;@001DF
@@5:	mov	ax, [di+KEY_CODES-KEY_TABLE]	;@001E2
	mov	cx, BIOS_SEG	;@001E5
	mov	es, cx	;@001E8
	mov	di, ds:TAIL_BEFORE	;@001EA
	cmp	di, es:KB_TAIL	;@001EE
	jne	@@7	; the BIOS put a key there: change it	;@001F3
	mov	cx, di	;@001F5
	inc	di	;@001F7
	inc	di	;@001F8
	cmp	di, offset KB_BUFFER_END	;@001F9
	jne	@@6	;@001FD
	mov	di, offset KB_BUFFER	;@001FF
@@6:	cmp	di, es:KB_HEAD	;@00202
	je	@@8	; full	;@00207
	mov	es:KB_TAIL, di	;@00209
	mov	di, cx	;@0020E
@@7:	mov	es:[di], ax	;@00210
@@8:	pop	di	;@00213
	pop	cx	;@00214
@@9:	pop	ds	;@00215
	pop	es	;@00216
	pop	ax	;@00217
	iret	;@00218

; _KEYS_START: SideKick looked for, and another copy of the program: INT11_HANDLER is put in, an INT
; 12h asks the question (INT12_HANDLER), and _other_copies counts the answers.  Then INT 11h is
; put back and INT12_HANDLER goes in, to answer the copies that come later.
_KEYS_START:	push	ax	;@00219
	push	bx	;@0021A
	push	si	;@0021B
	push	di	;@0021C
	push	cs	;@0021D
	call	FIND_SIDEKICK	;@0021E
	mov	si, IVT_INT11	;@00221
	mov	di, offset VECTOR_11	;@00224
	call	SWAP_VECTOR	;@00227
	mov	ax, COPY_CALL	;@0022A
	mov	bx, ax	;@0022D
	int	12h	;@0022F
	call	SWAP_VECTOR	;@00231
	mov	si, IVT_INT12	;@00234
	mov	di, offset VECTOR_12	;@00237
	call	SWAP_VECTOR	;@0023A
	pop	di	;@0023D
	pop	si	;@0023E
	pop	bx	;@0023F
	pop	ax	;@00240
	retf	;@00241

; _KEYS_END: INT12_HANDLER taken out.
_KEYS_END:	push	si	;@00242
	push	di	;@00243
	mov	si, IVT_INT12	;@00244
	mov	di, offset VECTOR_12	;@00247
	call	SWAP_VECTOR	;@0024A
	pop	di	;@0024D
	pop	si	;@0024E
	retf	;@0024F

; INT11_HANDLER: INT 11h, while _KEYS_START waits for an answer: another copy's counted, then the
; old handler.
INT11_HANDLER:	cmp	ax, COPY_CALL	;@00250
	jne	@@1	;@00253
	cmp	bx, COPY_ANSWER	;@00255
	jne	@@1	;@00259
	push	ax	;@0025B
	push	ds	;@0025C
	mov	ax, DGROUP	;@0025D
	mov	ds, ax	;@00260
	mov	ax, cs	;@00262
	xor	al, ds:CODE_TO_DATA	;@00264
	mov	ds, ax	;@00268
	inc	word ptr ds:_other_copies	;@0026A
	pop	ds	;@0026E
	pop	ax	;@0026F
@@1:	jmp	dword ptr cs:VECTOR_11	;@00270

; INT12_HANDLER: INT 12h: a later copy's question answered, then the old handler.  (CX=101h is
; not looked at by INT11_HANDLER.)
INT12_HANDLER:	cmp	ax, bx	;@00275
	jne	@@1	;@00277
	cmp	ax, COPY_CALL	;@00279
	jne	@@1	;@0027C
	push	ax	;@0027E
	push	bx	;@0027F
	push	cx	;@00280
	mov	bx, COPY_ANSWER	;@00281
	mov	cx, 101h	;@00284
	int	11h	;@00287
	pop	cx	;@00289
	pop	bx	;@0028A
	pop	ax	;@0028B
@@1:	jmp	dword ptr cs:VECTOR_12	;@0028C
KEYS_TEXT	ends
	end
