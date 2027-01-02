; /* target: seg041 */
; /* place: MOUSEINT_TEXT seg041:000F */
; /* place: _DATA DS:25CA */
; /* opts: /mu */
; /* in 3.0: 38 at 0000 */
; MOUSEINT.ASM: the function that the mouse's driver calls when something happens; watchMoves() in MOUSE.C puts
; it in.  It makes a key of what happened and puts it into the queue of keys, with the place and the buttons.
;
; The high byte of the key is C0h for a movement, or has one of these besides:
;	1	left button down		4	right button down
;	2	left button up			8	right button up
;	3	left button down twice		0Ch	right button down twice
; 3.0: E0h for a movement, or has one of these besides; it knows a third button:
;	1	left button down		5	right button down	9	middle button down
;	2	left button up			6	right button up		0Ah	middle button up
;	3	left button down twice		7	right button down twice	0Bh	middle button down twice
; Movements are only reported when the IDE wants them, and while the left button is down.

	LOCALS
; what the driver tells in AX
LEFT_DOWN	EQU	2
LEFT_UP		EQU	4
RIGHT_DOWN	EQU	8
RIGHT_UP	EQU	10h
; the buttons, in BX
LEFT_BUTTON	EQU	1
BOTH_BUTTONS	EQU	3

IFDEF	BC30
MOUSE_KEY	EQU	0E0h		; high byte of the keys
ELSE
MOUSE_KEY	EQU	0C0h		; high byte of the keys
ENDIF
RIGHT_KEYS	EQU	4		; 3.0: added to it for the right button,
MIDDLE_KEYS	EQU	8		; and for the middle one
CELL_SHIFT	EQU	3		; the driver counts in points, 8 to a cell
STACK_SIZE	EQU	200h

DGROUP	GROUP	_DATA
_DATA	SEGMENT	WORD PUBLIC 'DATA'
IFNDEF	BC30
	EXTRN	HAVEEXTENDED:BYTE	; not 0: protected mode
ENDIF
	EXTRN	allMoves:WORD	; not 0: report movements, too
	EXTRN	buttonsSwapped:WORD	; not 0: the user has exchanged the buttons
	EXTRN	doubleClickTime:WORD	; ticks
	EXTRN	keyQueueBusy:WORD	; above 0: the timer does not collect keys

busy		DW	0		; in the function, which is not entered twice
ownStack	DB	STACK_SIZE DUP (0)
stackEnd	LABEL	WORD
driverSS	DW	0
driverSP	DW	0
; bug (read, not run): lastEvent is only set by a press at the place of the press before it.  So the first double click
; after the start, or the first with the other button, comes as two single ones
lastEvent	DW	0		; what the driver told at that press
lastTime	DD	0		; when that was
lastPlace	DW	0		; and where
_DATA	ENDS

	EXTRN	clockTicks:FAR, queueKey:FAR, collectAll:FAR
IFDEF	BC30
	EXTRN	biosShifts:FAR
ENDIF

MOUSEINT_TEXT	SEGMENT	BYTE PUBLIC 'CODE'
	ASSUME	CS:MOUSEINT_TEXT, DS:DGROUP
	PUBLIC	mouseEvent

; exchange left and right in AL (events) and BL (buttons), if the user wants it
exchangeButtons	PROC	NEAR
	PUSH	CX
	CMP	buttonsSwapped, 0
	JE	@@done
	MOV	CL, AL
	MOV	CH, AL
	AND	CX, (RIGHT_DOWN + RIGHT_UP) * 100h + LEFT_DOWN + LEFT_UP
	SHL	CL, 1
	SHL	CL, 1
	SHR	CH, 1
	SHR	CH, 1
	AND	AL, NOT (LEFT_DOWN + LEFT_UP + RIGHT_DOWN + RIGHT_UP)
	OR	AL, CL
	OR	AL, CH
	MOV	CL, BL
	MOV	CH, BL
	AND	CL, BOTH_BUTTONS
	MOV	CH, CL
	SHL	CL, 1
	SHR	CH, 1
	MOV	AH, AL
	AND	BL, NOT BOTH_BUTTONS
	OR	BL, CL
	OR	BL, CH
@@done:	POP	CX
	RET
exchangeButtons	ENDP

; AX: what happened, BX: the buttons, CX and DX: column and row in points
makeKey	PROC	NEAR
	PUSH	BX
	PUSH	AX
	PUSH	DX
	PUSH	CX
	CALL	FAR PTR collectAll		; what was typed before goes into the queue first
	MOV	CX, CELL_SHIFT * 100h + CELL_SHIFT
	POP	AX
	SHR	AX, CL
	INC	AL
	MOV	DL, AL				; DL: column, DH: row, from 1 on
	POP	AX
	MOV	CL, CH
	SHR	AX, CL
	INC	AL
	MOV	DH, AL
	POP	AX
	POP	BX
	CALL	exchangeButtons
	PUSH	BX
	PUSH	AX
	PUSH	DX
	TEST	AL, LEFT_DOWN + RIGHT_DOWN
	JE	@@single

; twice?  The place must be the same, and the time short
	MOV	CX, DX
	SUB	CX, lastPlace
	MOV	lastPlace, DX
	CALL	FAR PTR clockTicks
	PUSH	AX
	PUSH	DX
	SUB	AX, WORD PTR lastTime
	SBB	DX, WORD PTR lastTime + 2
	POP	WORD PTR lastTime + 2
	POP	WORD PTR lastTime
	OR	CX, CX
	JNE	@@single
	OR	DX, DX
	JG	@@single
	CMP	AX, doubleClickTime
	POP	DX
	POP	AX
	MOV	CX, lastEvent
	MOV	lastEvent, AX			; (without the bit for twice, so a third press counts as twice again)
	JA	@@popped
	AND	CX, LEFT_DOWN + RIGHT_DOWN
	TEST	CL, LEFT_DOWN
	JE	@@right
	TEST	AL, LEFT_DOWN
	JE	@@right
	OR	AL, LEFT_UP
	JMP	SHORT @@popped
@@right: TEST	CL, RIGHT_DOWN
	JE	@@popped
	TEST	AL, RIGHT_DOWN
	JE	@@popped
	OR	AL, RIGHT_UP
	JMP	SHORT @@popped

@@single: POP	DX
	POP	AX
@@popped: POP	CX				; the buttons
	SHR	AL, 1				; the bit for a movement goes
	OR	AL, AL
	JNE	@@report
	CMP	allMoves, 0
	JE	@@done
	TEST	CX, LEFT_BUTTON
	JE	@@done
@@report:
IFDEF	BC30
	CMP	AL, 3
	JBE	@@code
	SHR	AL, 1
	SHR	AL, 1
	CMP	AL, 3
	JA	@@middle
	OR	AL, RIGHT_KEYS
	JMP	SHORT @@code
@@middle: SHR	AL, 1
	SHR	AL, 1
	OR	AL, MIDDLE_KEYS
@@code:
ENDIF
	OR	AL, MOUSE_KEY
	MOV	AH, AL
	XOR	AL, AL
IFDEF	BC30
	MOV	BX, AX
	CALL	FAR PTR biosShifts		; (AH is not set: 2, the function's number, stays there)
	XCHG	BX, AX
ENDIF
	CALL	FAR PTR queueKey
@@done:	RET
makeKey	ENDP

; what the driver calls.  It works on a stack of its own
mouseEvent	PROC	FAR
	PUSHF
	PUSH	DS
	PUSH	BP
	PUSH	AX
	MOV	AX, DGROUP
	MOV	DS, AX
	POP	AX
	PUSH	AX
	CMP	busy, 0
	JE	@@enter
	JMP	SHORT @@leave
@@enter: INC	busy
	INC	keyQueueBusy
	MOV	driverSS, SS
	MOV	driverSP, SP
	MOV	BP, DS
	MOV	SS, BP
	MOV	SP, OFFSET DGROUP:stackEnd
	PUSH	ES
	PUSH	BX
	PUSH	CX
	PUSH	DX
	PUSH	SI
	PUSH	DI
	MOV	BP, SP
	CALL	makeKey
	POP	DI
	POP	SI
	POP	DX
	POP	CX
	POP	BX
	POP	ES
	MOV	SS, driverSS
	MOV	SP, driverSP
	MOV	busy, 0
	DEC	keyQueueBusy
@@leave:
IFDEF	BC30
	POP	AX
	POP	BP
	POP	DS
	POPF
	RET
ELSE
	MOV	AX, DGROUP
	MOV	DS, AX
	CMP	HAVEEXTENDED, 0
	POP	AX
	POP	BP
	POP	DS
	JNE	@@interrupt
	POPF
	RET
@@interrupt:
	POPF
	IRET
ENDIF
mouseEvent	ENDP
MOUSEINT_TEXT	ENDS
	END
