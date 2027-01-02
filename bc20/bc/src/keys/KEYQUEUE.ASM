; /* target: seg037 */
; /* place: KEYQUEUE_TEXT seg037:0007 */
; /* place: _DATA DS:235A */
; /* opts: /mu */
; /* in 3.0: 35 at 066E */
; KEYQUEUE.ASM: the queue of the keys that were typed and of what the mouse did.  The IDE takes its input from
; there (KEYS.H has struct keyEvent), so keys and mouse stay in the order in which they came.  MOUSEINT.ASM puts
; the mouse's events in while the program runs; the keys come from the BIOS when collectKeys is called.
;
; The queue is a ring.  An event goes to freeKey, one is taken at nextKey, and it is empty when they are equal.

	LOCALS
KEYEVENT	STRUC			; struct keyEvent in KEYS.H
eventKey	DW	?
eventShifts	DW	?
eventButtons	DW	?
eventPlace	DW	?
KEYEVENT	ENDS

IFDEF	BC30
MOUSE_MOVED	EQU	0E000h		; the key of a movement of the mouse
ELSE
MOUSE_MOVED	EQU	0C000h		; the key of a movement of the mouse
ENDIF
NO_KEY		EQU	0FFFFh		; keyWaiting: the BIOS had a key 0
ANY_SHIFT	EQU	3		; the bits of both Shift keys
RIGHT_SHIFT	EQU	1
LEFT_SHIFT	EQU	2
CTRL_KEY	EQU	4
ALT_KEY		EQU	8
SHIFT_STATE	EQU	7Fh		; all but the state of Ins

BIOS_SEG	EQU	40h
BIOS_DATA	SEGMENT AT BIOS_SEG
	ORG	6Ch
timerTicks	DW	?, ?
BIOS_DATA	ENDS

; the beep
TIMER_MODE	EQU	43h
TIMER_COUNT	EQU	42h
SPEAKER		EQU	61h
SPEAKER_ON	EQU	3
BEEP_LENGTH	EQU	500

DGROUP	GROUP	_DATA
_DATA	SEGMENT	WORD PUBLIC 'DATA'
	EXTRN	nextKey:WORD, freeKey:WORD	; where the next event is taken, and where the next one goes
	EXTRN	keyQueueStart:WORD, keyQueueEnd:WORD
	EXTRN	newestKey:WORD		; the event that was put in last
	EXTRN	keyQueueBusy:WORD	; above 0: the timer does not collect keys

waitingKey	DW	0		; read from the BIOS, not yet in the queue; 0: none
lastShifts	DB	0		; the shift keys when peekKey looked last
_DATA	ENDS

IFDEF	BC30
	EXTRN	shiftsOfKey:FAR		; KEYBOARD.ASM: the shift keys of the key that waits in the BIOS
ENDIF

KEYQUEUE_TEXT	SEGMENT	BYTE PUBLIC 'CODE'
	ASSUME	CS:KEYQUEUE_TEXT, DS:DGROUP
	PUBLIC	knownShifts, biosShifts, clockTicks, queueKey, collectKeys, collectAll, dropKeys

; the shift keys as collectKeys saw them last
knownShifts	PROC	FAR
	MOV	AH, 0
	MOV	AL, lastShifts
	RET
knownShifts	ENDP

; AX = the shift keys that are down; either Shift key counts as both
shiftsNow	PROC	NEAR
	MOV	AH, 2
	INT	16h
	XOR	AH, AH
	AND	AL, SHIFT_STATE
	TEST	AL, ANY_SHIFT
	JZ	@@done
	OR	AL, ANY_SHIFT
@@done:
	RET
shiftsNow	ENDP

; AL = the shift keys as the BIOS has them.  AH is not set
biosShifts	PROC	FAR
	MOV	AH, 2
	INT	16h
	RET
biosShifts	ENDP

; AX = the key that waits in the BIOS, which keeps it; 0: none.  A key 0 (Ctrl+Break leaves one) empties the
; queue, and the answer is NO_KEY
keyWaiting	PROC	NEAR
	MOV	AH, 1
	INT	16h
	JZ	@@none
	OR	AX, AX
	JNZ	@@done
	MOV	AX, freeKey
	MOV	nextKey, AX
	MOV	AX, NO_KEY
	JMP	SHORT @@done
@@none:
	XOR	AX, AX
@@done:
	RET
keyWaiting	ENDP

; DX:AX = the BIOS's clock
clockTicks	PROC	FAR
	PUSH	DS
	MOV	AX, BIOS_SEG
	MOV	DS, AX
	ASSUME	DS:BIOS_DATA
	CLI
	MOV	AX, timerTicks
	MOV	DX, timerTicks+2
	STI
	POP	DS
	ASSUME	DS:DGROUP
	RET
clockTicks	ENDP

; AX = waitingKey = the key that waits.  Without one AX = 0 and DX has the shift keys: those that have gone down
; since the last time (DH), and all (DL).  Nothing uses DX
peekKey		PROC	NEAR
	PUSH	DS
	MOV	AX, DGROUP
	MOV	DS, AX
	MOV	AX, waitingKey
	OR	AX, AX
	JNZ	@@set
	CALL	keyWaiting
	OR	AX, AX
	JZ	@@shifts
	JMP	SHORT @@set
@@shifts:
	CALL	shiftsNow
	MOV	AH, AL
	XOR	AH, lastShifts
	MOV	lastShifts, AL
	AND	AH, AL			; those that were up before
	JNZ	@@changed
	JMP	@@changed		; nothing is done differently
@@changed:
	XOR	DX, DX
	XCHG	AX, DX
@@set:
	MOV	waitingKey, AX
	POP	DS
	RET
peekKey	ENDP

; puts an event into the queue: AX = the key, CX = the buttons, DX = the place, in 3.0 also BX = the shift keys.
; DS must be DGROUP.  AX = 0: the
; queue is full, and there was a beep.  A movement right after another one only gives that one its new place
queueKey	PROC	FAR
	CLI
IFDEF	BC30
	PUSH	BX
ENDIF
	CMP	AX, MOUSE_MOVED
	JNE	@@add
	PUSH	AX
	MOV	BX, nextKey
	MOV	AX, BX
	MOV	BX, freeKey
	CMP	AX, BX
	POP	AX
	JE	@@add			; empty: the last one was taken already
	MOV	BX, newestKey
	CMP	[BX].eventKey, MOUSE_MOVED
	JNE	@@add
	MOV	[BX].eventPlace, DX
IFDEF	BC30
	POP	[BX].eventShifts
ENDIF
	JMP	SHORT @@done
@@add:
	MOV	BX, freeKey
	PUSH	BX
	ADD	BX, SIZE KEYEVENT
	CMP	BX, keyQueueEnd
	JNE	@@next
	MOV	BX, keyQueueStart
@@next:
	CMP	BX, nextKey
	JE	@@full
	MOV	freeKey, BX
	POP	BX
	MOV	newestKey, BX
	MOV	[BX].eventKey, AX
	MOV	[BX].eventButtons, CX
	MOV	[BX].eventPlace, DX
IFDEF	BC30
	POP	[BX].eventShifts
ELSE
	XCHG	AX, DX
	CALL	biosShifts
	MOV	[BX].eventShifts, AX
	XCHG	AX, DX
ENDIF
	JMP	SHORT @@done
@@full:
	POP	BX
IFDEF	BC30
	POP	CX			; the shift keys
ENDIF
	MOV	AL, 0B6h		; counter 2, a square wave
	OUT	TIMER_MODE, AL
	MOV	AL, 0FFh
	OUT	TIMER_COUNT, AL
	OUT	TIMER_COUNT, AL
	IN	AL, SPEAKER
	MOV	AH, AL
	OR	AL, SPEAKER_ON
	OUT	SPEAKER, AL
	MOV	CX, BEEP_LENGTH
@@beep:
	LOOP	@@beep
	MOV	AL, AH
	OUT	SPEAKER, AL
	MOV	CX, BEEP_LENGTH
@@pause:
	LOOP	@@pause
	XOR	AX, AX
@@done:
	STI
	RET
queueKey	ENDP

IFDEF	BC30
; keys that mean something to the IDE only with the shift keys: the scan code, and the shift keys, either Shift as the left
; one.  2.0 does this in KEYBOARD.ASM
shiftedKeys	LABEL	BYTE
	DB	52h, LEFT_SHIFT		; Shift+Ins
	DB	52h, CTRL_KEY		; Ctrl+Ins
	DB	53h, LEFT_SHIFT		; Shift+Del
	DB	53h, CTRL_KEY		; Ctrl+Del
	DB	39h, ALT_KEY		; Alt+Space
	DB	48h, LEFT_SHIFT		; Shift+Up
	DB	4Bh, LEFT_SHIFT		; Shift+Left
	DB	4Dh, LEFT_SHIFT		; Shift+Right
	DB	50h, LEFT_SHIFT		; Shift+Down
	DB	47h, LEFT_SHIFT		; Shift+Home
	DB	4Fh, LEFT_SHIFT		; Shift+End
	DB	49h, LEFT_SHIFT		; Shift+PgUp
	DB	51h, LEFT_SHIFT		; Shift+PgDn
	DB	0Eh, ALT_KEY		; Alt+Backspace
	DB	0Eh, ALT_KEY + LEFT_SHIFT		; Shift+Alt+Backspace
	DB	68h, ALT_KEY + LEFT_SHIFT		; Shift+Alt+F1
	DB	69h, ALT_KEY + LEFT_SHIFT		; Shift+Alt+F2
	DB	6Ah, ALT_KEY + LEFT_SHIFT		; Shift+Alt+F3
	DB	6Bh, ALT_KEY + LEFT_SHIFT		; Shift+Alt+F4
	DB	6Ch, ALT_KEY + LEFT_SHIFT		; Shift+Alt+F5
	DB	6Dh, ALT_KEY + LEFT_SHIFT		; Shift+Alt+F6
	DB	6Eh, ALT_KEY + LEFT_SHIFT		; Shift+Alt+F7
	DB	6Fh, ALT_KEY + LEFT_SHIFT		; Shift+Alt+F8
	DB	70h, ALT_KEY + LEFT_SHIFT		; Shift+Alt+F9
	DB	71h, ALT_KEY + LEFT_SHIFT		; Shift+Alt+F10
SHIFTED_COUNT	EQU	($ - shiftedKeys) / 2
; and what goes into the queue for them: FFh, then the IDE's number for the key
	DB	0FFh, 2
	DB	0FFh, 1
	DB	0FFh, 4
	DB	0FFh, 3
	DB	0FFh, 5
	DB	0FFh, 6
	DB	0FFh, 7
	DB	0FFh, 8
	DB	0FFh, 9
	DB	0FFh, 0Ah
	DB	0FFh, 0Bh
	DB	0FFh, 0Ch
	DB	0FFh, 0Dh
	DB	0FFh, 0Eh
	DB	0FFh, 0Fh
	DB	0FFh, 10h
	DB	0FFh, 11h
	DB	0FFh, 12h
	DB	0FFh, 13h
	DB	0FFh, 14h
	DB	0FFh, 15h
	DB	0FFh, 16h
	DB	0FFh, 17h
	DB	0FFh, 18h
	DB	0FFh, 19h
ENDIF

; the next key goes from the BIOS into the queue; CX and DX of the caller go with it.  Zero flag: there was none,
; or no room for it.  Then it stays in waitingKey and in the BIOS
collectKeys	PROC	FAR
	PUSH	DS
	MOV	AX, DGROUP
	MOV	DS, AX
	CALL	peekKey
	OR	AX, AX
	JZ	@@done
IFDEF	BC30
	PUSH	AX
	XOR	AX, AX			; (nobody reads the two zeros)
	PUSH	AX
	PUSH	AX
	CALL	shiftsOfKey
	POP	BX
	POP	BX
	MOV	BX, AX
	POP	AX
	PUSH	CX
	PUSH	DI
	MOV	DI, OFFSET shiftedKeys
	MOV	CX, SHIFTED_COUNT
	TEST	BL, RIGHT_SHIFT
	JZ	@@noRight
	OR	BL, LEFT_SHIFT
@@noRight:
	AND	BL, LEFT_SHIFT + CTRL_KEY + ALT_KEY
@@nextKey:
	CMP	AH, CS:[DI]
	JNE	@@notThis
	CMP	BL, CS:[DI+1]
	JE	@@found
@@notThis:
	INC	DI
	INC	DI
	LOOP	@@nextKey
	JMP	@@haveKey
@@found:
	MOV	AX, CS:[DI+SHIFTED_COUNT*2]
@@haveKey:
	POP	CX			; bug (read, not run): CX and DI are exchanged, so DI is not
	POP	DI			; kept, and the event's buttons come from it
	CMP	AL, 0E0h		; a grey key: as the one of the keypad
	JNE	@@notGrey
	XOR	AL, AL
@@notGrey:
	TEST	AL, AL
	JNZ	@@put
	CMP	AX, MOUSE_MOVED		; it would be taken for the mouse: dropped
	JAE	@@taken
@@put:
ENDIF
	CALL	queueKey
	OR	AX, AX
	JZ	@@done
@@taken:
	MOV	waitingKey, 0
	PUSHF
	XOR	AH, AH			; now the BIOS gives it up
	INT	16h
	POPF
@@done:
	POP	DS
	RET
collectKeys	ENDP

; all keys of the BIOS go into the queue
collectAll	PROC	FAR
	PUSH	DS
	MOV	AX, DGROUP
	MOV	DS, AX
	INC	keyQueueBusy
@@next:
	CALL	collectKeys
	JZ	@@done
	JMP	@@next
@@done:
	DEC	keyQueueBusy
	POP	DS
	RET
collectAll	ENDP

; forgets the keys that the BIOS still has.  Those in the queue stay
dropKeys	PROC	FAR
@@next:
	MOV	AH, 1
	INT	16h
	JZ	@@done
	XOR	AH, AH
	INT	16h
	JMP	@@next
@@done:
	RET
dropKeys	ENDP

KEYQUEUE_TEXT	ENDS
	END
