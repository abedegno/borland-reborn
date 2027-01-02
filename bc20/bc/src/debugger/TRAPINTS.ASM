; /* target: seg103 */
; /* place: TRAPINTS_TEXT seg103:0000 */
; /* opts: /mu */
; TRAPINTS.ASM: the interrupts of the program that is being debugged.  RUNDEBUG.ASM, which is an overlay and may not be in
; memory at every moment, lets the program run; the handlers here stop it, and this module stays in memory.
;
; INT 1 and INT 3 save the program's registers, take the stack of whoever let the program go on, and return to him.  The
; keyboard's INT 9 is watched for Ctrl-Break.  INT 10h, 13h and 21h are counted while they work (inSystem): Ctrl-Break must not
; stop the program inside DOS or the BIOS, so it waits until they come back.
;
; In 3.0 this is a part of the code for real mode, in the source of 2.0's loader: bc20/xloader/src/loader/HANDLERS.INC and VECTORS.INC.
;
; In a program without debugging information the first Ctrl-Break stays without effect here; the second stops it.

DOS_EXEC	EQU	4Bh
KEY_READ	EQU	0		; INT 16h
BREAK_VECTOR	EQU	1Bh * 4		; the BIOS calls it at Ctrl-Break
BIOS_BREAK	EQU	471h		; bit 7 is set at Ctrl-Break
VECTOR_WORDS	EQU	200h
TRACE_FLAG	EQU	100h
INTERRUPT_FLAG	EQU	200h

INT3_CODE	EQU	0CCh
INT_3F		EQU	3FCDh		; the first word of an overlay's stub
STUB_LOADED	EQU	10h		; in the stub: paragraph of the code, 0 when it is not in memory

PSP_PARENT	EQU	16h		; in the program segment prefix
PSP_STACK	EQU	2Eh

; what the overlay manager tells in AX
OVERLAY_ENTER	EQU	0		; it goes on at ES:BX
OVERLAY_LEAVE	EQU	1		; the overlay in ES loses its place; any other value: it has been loaded

; expected, and breakFlags: see RUNDEBUG.ASM
EXPECT_TRACE	EQU	1
EXPECT_INT3	EQU	3
BREAK_PRESSED	EQU	1
BREAK_SEEN	EQU	2
BREAK_END	EQU	80h

; a trap, as in RUNDEBUG.ASM
trap		STRUC
trapAt		DD	?
trapByte	DB	?
trapKind	DB	?
trap		ENDS
TRAP_SIZE	EQU	6

; the program's registers, as in RUNDEBUG.ASM
registers	STRUC
rAX		DW	?
rBX		DW	?
rCX		DW	?
rDX		DW	?
rBP		DW	?
rSI		DW	?
rDI		DW	?
rDS		DW	?
rES		DW	?
rIP		DW	?
rCS		DW	?
rFlags		DW	?
rSP		DW	?
rSS		DW	?
registers	ENDS

DGROUP	GROUP	_DATA

_DATA	SEGMENT	WORD PUBLIC 'DATA'
	EXTRN	stopped:registers, hasSymbols:WORD, programPsp:WORD, programVectors:WORD	; RUNDEBUG.ASM
	EXTRN	entryByte:WORD, entryAt:WORD, holdEntry:WORD, userTrapCount:WORD, userTraps:DWORD
	EXTRN	codeSegment:WORD, ideData:WORD, inSystem:WORD, expected:WORD, inExec:BYTE, breakFlags:BYTE
	EXTRN	lineFound:WORD, stubSegment:WORD, ideDosStack:WORD, stepTraps:DWORD, stepTrapCount:WORD
	EXTRN	handlerSP:WORD, handlerSS:WORD, handlerBP:WORD
	EXTRN	dispatchInterrupt:WORD	; the vector through which the compiler part calls its near routines, 18h (MEMORY.C); not the emulator's
	EXTRN	oldMathVector:WORD, oldBreak:WORD, oldCtrlC:WORD	; the vectors from before the IDE
	EXTRN	oldErrorHandler:WORD
_DATA	ENDS

	EXTRN	programInterrupted:FAR	; RUNDEBUG.ASM

TRAPINTS_TEXT	SEGMENT	BYTE PUBLIC 'code'
	ASSUME	CS:TRAPINTS_TEXT, DS:DGROUP

	PUBLIC	watchedVectors, prepareVectors, overlayHook, traceHandler, keyboardHandler
dataSegment	DW	DGROUP
ifdef	TC101
		DB	'$*$*$*', 0, 0Fh, 0, 1, 'DEBUG', 0	; not used in the IDE; what it is for is not known
else
		DB	'$*$*$*', 0, 1, 0, 2, 'DEBUG', 0	; not used in the IDE; what it is for is not known
		DW	5	; the vectors that follow; RUNDEBUG.ASM has the number itself
endif
; for each vector that is watched while the program runs: its place in memory, the program's own handler, and the one here
watchedVectors	DW	1 * 4
oldTrace	DD	0
		DW	traceHandler
		DW	3 * 4
oldInt3		DD	0
		DW	int3Handler
		DW	9 * 4
oldKeyboard	DD	0
		DW	keyboardHandler
		DW	10h * 4
oldVideo	DD	0
		DW	videoHandler
		DW	13h * 4
oldDisk		DD	0
		DW	diskHandler
oldBreakHandler	DD	0
oldDos		DD	0
breakPending	DB	0	; Ctrl-Break has been pressed during this INT 9

; ES the segment of an address as the symbols have it: ES where the code is.  Carry: it is an overlay that is not loaded
findCode	PROC	FAR
	cmp	WORD PTR es:[0], INT_3F
	jne	isLoaded
	cmp	WORD PTR es:[STUB_LOADED], 0
	je	notLoaded
	mov	es, WORD PTR es:[STUB_LOADED]
isLoaded:
	clc
	retf
notLoaded:
	stc
	retf
findCode	ENDP

; prepareVectors(int): pascal; the argument is not used.  The program has been loaded, and is about to begin.  It gets the vectors
; that it would have without the IDE
prepareVectors	PROC	FAR
	push	bp
	mov	bp, sp
	push	si
	push	di
	push	ds
	mov	ds, ideData
	mov	ax, [bp+6]
	mov	ax, stopped.rDS	; at its start DS is its prefix
	mov	programPsp, ax
	or	stopped.rFlags, INTERRUPT_FLAG
	mov	es, ax
	mov	es, WORD PTR es:[PSP_PARENT]
	les	si, DWORD PTR es:[PSP_STACK]
	mov	ideDosStack, si
	mov	ideDosStack+2, es
	mov	stubSegment, 0FFFFh
	mov	holdEntry, 0
	mov	es, ideData
	xor	ax, ax
	mov	ds, ax
	xor	si, si
	mov	di, OFFSET DGROUP:programVectors
	mov	cx, VECTOR_WORDS
	rep	movsw
	mov	ax, DGROUP
	mov	ds, ax
	mov	di, dispatchInterrupt
	shl	di, 1
	shl	di, 1
	mov	ax, DGROUP
	mov	ds, ax
	mov	si, OFFSET DGROUP:oldMathVector
	add	di, OFFSET DGROUP:programVectors
	movsw
	movsw
	mov	si, OFFSET DGROUP:oldBreak
	mov	di, OFFSET DGROUP:programVectors + BREAK_VECTOR
	push	WORD PTR [si]
	movsw
	push	WORD PTR [si]
	movsw
	mov	si, OFFSET DGROUP:oldCtrlC
	mov	di, OFFSET DGROUP:programVectors + 23h * 4
	movsw
	movsw
	mov	si, OFFSET DGROUP:oldErrorHandler
	mov	di, OFFSET DGROUP:programVectors + 24h * 4
	movsw
	movsw
	mov	ax, SEG TRAPINTS_TEXT
	mov	ds, ax
	ASSUME	DS:TRAPINTS_TEXT
	pop	WORD PTR ds:oldBreakHandler+2
	pop	WORD PTR ds:oldBreakHandler
; INT 21h comes here first
	mov	di, OFFSET DGROUP:programVectors + 21h * 4
	mov	ax, es:[di]
	mov	WORD PTR ds:oldDos, ax
	mov	ax, es:[di+2]
	mov	WORD PTR ds:oldDos+2, ax
	mov	ax, OFFSET dosHandler
	stosw
	mov	ax, SEG TRAPINTS_TEXT
	stosw
	pop	ds
	ASSUME	DS:DGROUP
	pop	di
	pop	si
	pop	bp
	retf	2
prepareVectors	ENDP

; The overlay manager of the program calls it: AX is OVERLAY_ENTER, OVERLAY_LEAVE or something else, ES the overlay's stub, or for
; OVERLAY_ENTER ES:BX where it goes on.  Takes the traps in the overlay out, or puts them in
overlayHook	PROC	FAR
	push	ds
	mov	ds, cs:dataSegment
	and	ax, ax
	je	toEnter
	cmp	ax, OVERLAY_LEAVE
	je	moved
	test	breakFlags, BREAK_END
	je	moved
	pop	ds
	retf
toEnter:
	jmp	SHORT enter
moved:
	mov	codeSegment, es
	push	bx
	push	ax
	mov	dx, es
	call	findCode
	pop	bx
	mov	cx, userTrapCount
	jcxz	tryStepTraps
	push	ds
	lds	si, userTraps
nextUserTrap:
	cmp	dx, WORD PTR [si].trapAt+2
	jne	userTrapDone
	mov	di, WORD PTR [si].trapAt
	cmp	bx, OVERLAY_LEAVE
	je	userTrapOut
	mov	al, es:[di]
	mov	[si].trapByte, al
	mov	BYTE PTR es:[di], INT3_CODE
	jmp	SHORT userTrapDone
userTrapOut:
	cmp	BYTE PTR es:[di], INT3_CODE
	jne	userTrapDone
	mov	al, [si].trapByte
	stosb
userTrapDone:
	add	si, TRAP_SIZE
	loop	nextUserTrap
	pop	ds
tryStepTraps:
	mov	cx, stepTrapCount
	jcxz	trapsDone
	push	ds
	lds	si, stepTraps
nextStepTrap:
	cmp	dx, WORD PTR [si].trapAt+2
	jne	stepTrapDone
	mov	di, WORD PTR [si].trapAt
	cmp	bx, OVERLAY_LEAVE
	je	stepTrapOut
	mov	al, es:[di]
	mov	[si].trapByte, al
	mov	BYTE PTR es:[di], INT3_CODE
	jmp	SHORT stepTrapDone
stepTrapOut:
	cmp	BYTE PTR es:[di], INT3_CODE
	jne	stepTrapDone
	mov	al, [si].trapByte
	stosb
stepTrapDone:
	add	si, TRAP_SIZE
	loop	nextStepTrap
	pop	ds
trapsDone:
	pop	bx
; a single step wants to stop where the overlay is entered
enter:
	cmp	holdEntry, 0
	je	noEntry
	cmp	bx, 0FFFFh
	je	noEntry
	mov	di, bx
	mov	bl, es:[di]
	xor	bh, bh
	mov	BYTE PTR es:[di], INT3_CODE
	mov	entryAt, di
	mov	entryAt+2, es
noEntry:
	mov	entryByte, bx
	pop	ds
	retf
overlayHook	ENDP

; INT 1 and INT 3 while the program runs
traceHandler	PROC	FAR
	push	ds
	mov	ds, cs:dataSegment
	cmp	expected, EXPECT_TRACE
	je	stopProgram
	pop	ds
	iret
traceHandler	ENDP

int3Handler	PROC	FAR
	push	ds
	mov	ds, cs:dataSegment
	cmp	expected, EXPECT_INT3
	je	stopProgram
	pop	ds
	iret
; the stack has DS, IP, CS and the flags of the program
stopProgram:
	push	bx
	mov	bx, OFFSET DGROUP:stopped
	mov	[bx].rAX, ax
	pop	[bx].rBX
	mov	[bx].rCX, cx
	mov	[bx].rDX, dx
	mov	[bx].rSI, si
	mov	[bx].rDI, di
	mov	[bx].rBP, bp
	pop	[bx].rDS
	mov	[bx].rES, es
	pop	[bx].rIP
	pop	[bx].rCS
	pop	[bx].rFlags
	mov	[bx].rSS, ss
	mov	[bx].rSP, sp
	cli
	mov	ss, handlerSS
	mov	sp, handlerSP
	sti
	mov	bp, handlerBP
	and	[bx].rFlags, NOT TRACE_FLAG
	dec	stopped.rIP	; back to the INT 3; after INT 1 RUNDEBUG.ASM adds it again
	cld
	retf	; to the caller of switchToProgram
int3Handler	ENDP

; INT 9.  The program's handler does the work, and INT 1Bh is breakHandler meanwhile
keyboardHandler	PROC	FAR
	push	ds
	push	di
	xor	di, di
	mov	ds, di
	mov	di, BREAK_VECTOR
	push	WORD PTR [di]
	push	WORD PTR [di+2]
	cli
	mov	WORD PTR [di], OFFSET breakHandler
	mov	[di+2], cs
	pushf
	call	cs:oldKeyboard
	cli
	pop	WORD PTR [di+2]
	pop	WORD PTR [di]
	cmp	cs:breakPending, 0
	je	noBreak
; the BIOS has put a key into its queue for Ctrl-Break
	and	BYTE PTR ds:[BIOS_BREAK], 7Fh
	mov	cs:breakPending, 0
	push	ax
	push	bx
	push	si
	xor	ah, ah	; KEY_READ
	int	16h
	pop	si
	pop	bx
	pop	ax
noBreak:
	pop	di
	mov	ds, cs:dataSegment
	test	breakFlags, BREAK_PRESSED
	jne	breakNow
endInterrupt:
	pop	ds
	iret
keyboardHandler	ENDP

; INT 1Bh during INT 9.  A second Ctrl-Break also goes to the handler from before the IDE
breakHandler	PROC	FAR
	push	ds
	mov	ds, cs:dataSegment
	or	breakFlags, BREAK_PRESSED
	test	breakFlags, BREAK_END OR BREAK_SEEN
	jne	secondBreak
	mov	cs:breakPending, 1
	mov	lineFound, 1	; file 1, line 0, unless RUNDEBUG.ASM finds a line
	mov	lineFound+2, 0
	pop	ds
	iret
secondBreak:
	or	breakFlags, BREAK_END
	pop	ds
	jmp	cs:oldBreakHandler
; Ctrl-Break has been pressed: stops the program, but not in DOS or the BIOS.  DS of the program is on the stack
breakNow:
	or	breakFlags, BREAK_SEEN
	cmp	inSystem, 0
	jne	endInterrupt
; also from returnToProgram
breakOutside:
	push	bx
	test	breakFlags, BREAK_END
	jne	interruptProgram
	cmp	hasSymbols, 0
	jne	interruptProgram
	mov	breakFlags, BREAK_END OR BREAK_SEEN
	pop	bx
	nop
	jmp	endInterrupt
interruptProgram:
	jmp	FAR PTR programInterrupted
breakHandler	ENDP

diskHandler	PROC	FAR
	push	ds
	mov	ds, cs:dataSegment
	inc	inSystem
	pop	ds
	pushf
	call	cs:oldDisk
	jmp	SHORT returnToProgram
diskHandler	ENDP

videoHandler	PROC	FAR
	push	ds
	mov	ds, cs:dataSegment
	inc	inSystem
	pop	ds
	pushf
	call	cs:oldVideo
	jmp	SHORT returnToProgram
videoHandler	ENDP

; INT 21h.  While DOS_EXEC works, the calls of the other program are not counted
dosHandler	PROC	FAR
	push	ds
	mov	ds, cs:dataSegment
	cmp	inExec, 0
	jne	passOn
	inc	inSystem
	cmp	ah, DOS_EXEC
	je	execProgram
	pop	ds
	push	bp
	mov	bp, sp
	push	WORD PTR [bp+6]	; DOS sees the flags of the caller
	popf
	pop	bp
	pushf
	call	cs:oldDos
; back to the program, with the flags of DOS or the BIOS, but its own interrupt flag
returnToProgram:
	push	bp
	mov	bp, sp
	push	ax
	pushf
	pop	ax
	and	WORD PTR [bp+6], INTERRUPT_FLAG
	or	[bp+6], ax
	pop	ax
	pop	bp
	push	ds
	mov	ds, cs:dataSegment
	dec	inSystem
	test	breakFlags, BREAK_PRESSED
	jne	wasPressed
returnNow:
	pop	ds
	iret
passOn:
	pop	ds
	jmp	cs:oldDos
execProgram:
	inc	inExec
	pop	ds
	pushf
	call	cs:oldDos
	push	ds
	mov	ds, cs:dataSegment
	pushf
	dec	inExec
	popf
	pop	ds
	jmp	returnToProgram
wasPressed:
	cmp	inSystem, 0
	jne	returnNow
	jmp	breakOutside
dosHandler	ENDP

TRAPINTS_TEXT	ENDS
	END
