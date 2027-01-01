; /* target: seg037 */
; /* place: KEYQUEUE_TEXT seg037:0007 */
; /* place: _DATA DS:235A */
; /* opts: /mu */
; /* in 3.0: 35 at 0674 */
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

MOUSE_MOVED	EQU	0C000h		; the key of a movement of the mouse
NO_KEY		EQU	0FFFFh		; keyWaiting: the BIOS had a key 0
ANY_SHIFT	EQU	3		; the bits of both Shift keys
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

; puts an event into the queue: AX = the key, CX = the buttons, DX = the place.  DS must be DGROUP.  AX = 0: the
; queue is full, and there was a beep.  A movement right after another one only gives that one its new place
queueKey	PROC	FAR
	CLI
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
	XCHG	AX, DX
	CALL	biosShifts
	MOV	[BX].eventShifts, AX
	XCHG	AX, DX
	JMP	SHORT @@done
@@full:
	POP	BX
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

; the next key goes from the BIOS into the queue; CX and DX of the caller go with it.  Zero flag: there was none,
; or no room for it.  Then it stays in waitingKey and in the BIOS
collectKeys	PROC	FAR
	PUSH	DS
	MOV	AX, DGROUP
	MOV	DS, AX
	CALL	peekKey
	OR	AX, AX
	JZ	@@done
	CALL	queueKey
	OR	AX, AX
	JZ	@@done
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
