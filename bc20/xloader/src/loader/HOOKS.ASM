; HOOKS.ASM: the interrupts of the program that is being debugged.  DEBUGGER.ASM lets the program run; the handlers here stop it.
; The real-mode IDE has the same code in ../../../bc/src/debugger/TRAPINTS.ASM, and the names here are that file's.
;
; INT 1 and INT 3 save the program's registers, take the stack of whoever let the program go on, and return to him.  The
; keyboard's INT 9 is watched for Ctrl-Break.  INT 10h, 13h and 21h are counted while they work (inSystem): Ctrl-Break must not
; stop the program inside DOS or the BIOS, so it waits until they come back.
	.286p
	LOCALS
	INCLUDE	LOADER.INC

DOS_EXEC	EQU	4Bh
KEY_READ	EQU	0		; INT 16h
BREAK_VECTOR	EQU	1Bh * 4		; the BIOS calls it at Ctrl-Break
BIOS_BREAK	EQU	471h		; bit 7 is set at Ctrl-Break
INTERRUPT_FLAG	EQU	200h

PSP_PARENT	EQU	16h		; in the program segment prefix
PSP_STACK	EQU	2Eh

; what the overlay manager tells in AX
OVERLAY_ENTER	EQU	0		; it goes on at ES:BX
OVERLAY_LEAVE	EQU	1		; the overlay in ES loses its place; any other value: it has been loaded

	PUBLIC	watchedVectors, prepareVectors, overlayHook, traceHandler, keyboardHandler
	PUBLIC	serverTable
	PUBLIC	_debugVersion, _taskVersionAt	; for MAIN.C

SERVER_DATA	SEGMENT BYTE PUBLIC 'CODE'
	EXTRN	stopped:registers, hasSymbols:WORD, programPsp:WORD, programVectors:WORD	; DEBUGGER.ASM
	EXTRN	entryByte:WORD, entryAt:WORD, holdEntry:WORD, userTrapCount:WORD, userTraps:DWORD
	EXTRN	codeSegment:WORD, serverData:WORD, inSystem:WORD, expected:WORD, inExec:BYTE, breakFlags:BYTE
	EXTRN	lineFound:WORD, stubSegment:WORD, parentDosStack:WORD, stepTraps:DWORD, stepTrapCount:WORD
	EXTRN	handlerSP:WORD, handlerSS:WORD, handlerBP:WORD
SERVER_DATA	ENDS

	EXTRN	programInterrupted:FAR, serveDebugger:FAR	; DEBUGGER.ASM

HOOKS_TEXT	SEGMENT	BYTE PUBLIC 'CODE'
	ASSUME	CS:HOOKS_TEXT, DS:SERVER_DATA

dataSegment	DW	SERVER_DATA
		DB	'$*$*$*'	; a stamp; what the other bytes of it are for is not known
_debugVersion	DB	0, 1, 0, 2	; the version: BCX.EXE compares it with the one in BCX.OVY (MAIN.C)
		DB	'DEBUG', 0
; BCX.EXE's main takes this as the place of the version in BCX.OVY, an offset in the segment where the task starts (the program there
; begins with a jump over it).  In the IDE the same word stands in front of the vectors below, and is their number.
_taskVersionAt	DW	WATCHED_VECTORS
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
findCodeFar:
	cmp	word ptr es:[0], INT_3F
	jne	@@isLoaded
	cmp	word ptr es:[STUB_LOADED], 0
	je	@@notLoaded
	mov	es, word ptr es:[STUB_LOADED]
@@isLoaded:
	clc
	retf
@@notLoaded:
	stc
	retf

; prepareVectors(int): pascal; the argument is not used.  The program has been loaded, and is about to begin.  It gets the vectors
; that it would have without the debugger
; bug: oldBreakHandler gets its two words the wrong way round, so breakHandler's jump to it goes astray
prepareVectors:
	push	bp
	mov	bp, sp
	push	si
	push	di
	push	ds
	mov	ds, serverData
	mov	ax, [bp+6]
	mov	ax, stopped.rDS	; at its start DS is its prefix
	mov	programPsp, ax
	or	stopped.rFlags, INTERRUPT_FLAG
	mov	es, ax
	mov	es, word ptr es:[PSP_PARENT]
	les	si, dword ptr es:[PSP_STACK]
	mov	parentDosStack, si
	mov	parentDosStack+2, es
	mov	stubSegment, 0FFFFh
	mov	holdEntry, 0
	mov	es, serverData
	xor	ax, ax
	mov	ds, ax
	xor	si, si
	mov	di, offset programVectors
	mov	cx, VECTOR_WORDS
	rep	movsw
	push	word ptr ds:[BREAK_VECTOR+2]
	push	word ptr ds:[BREAK_VECTOR]
	mov	ax, HOOKS_TEXT
	mov	ds, ax
	assume	ds:HOOKS_TEXT
	pop	word ptr oldBreakHandler+2	; the offset
	pop	word ptr oldBreakHandler
; INT 21h comes here first
	mov	di, offset programVectors + 21h * 4
	mov	ax, es:[di]
	mov	word ptr oldDos, ax
	mov	ax, es:[di+2]
	mov	word ptr oldDos+2, ax
	mov	ax, offset dosHandler
	stosw
	mov	ax, HOOKS_TEXT
	stosw
	pop	ds
	assume	ds:SERVER_DATA
	pop	di
	pop	si
	pop	bp
	retf	2

; The overlay manager of the program calls it: AX is OVERLAY_ENTER, OVERLAY_LEAVE or something else, ES the overlay's stub, or for
; OVERLAY_ENTER ES:BX where it goes on.  Takes the traps in the overlay out, or puts them in
overlayHook:
	push	ds
	mov	ds, cs:dataSegment
	and	ax, ax
	je	@@toEnter
	cmp	ax, OVERLAY_LEAVE
	je	@@moved
	test	breakFlags, BREAK_END
	je	@@moved
	pop	ds
	retf
@@toEnter:
	jmp	short @@enter
@@moved:
	mov	codeSegment, es
	push	bx
	push	ax
	mov	dx, es
	call	far ptr findCodeFar
	pop	bx
	mov	cx, userTrapCount
	jcxz	@@tryStepTraps
	push	ds
	lds	si, userTraps
@@nextUserTrap:
	cmp	dx, word ptr [si].trapAt+2
	jne	@@userTrapDone
	mov	di, word ptr [si].trapAt
	cmp	bx, OVERLAY_LEAVE
	je	@@userTrapOut
	mov	al, es:[di]
	mov	[si].trapByte, al
	mov	byte ptr es:[di], INT3_CODE
	jmp	short @@userTrapDone
@@userTrapOut:
	cmp	byte ptr es:[di], INT3_CODE
	jne	@@userTrapDone
	mov	al, [si].trapByte
	stosb
@@userTrapDone:
	add	si, TRAP_SIZE
	loop	@@nextUserTrap
	pop	ds
@@tryStepTraps:
	mov	cx, stepTrapCount
	jcxz	@@trapsDone
	push	ds
	lds	si, stepTraps
@@nextStepTrap:
	cmp	dx, word ptr [si].trapAt+2
	jne	@@stepTrapDone
	mov	di, word ptr [si].trapAt
	cmp	bx, OVERLAY_LEAVE
	je	@@stepTrapOut
	mov	al, es:[di]
	mov	[si].trapByte, al
	mov	byte ptr es:[di], INT3_CODE
	jmp	short @@stepTrapDone
@@stepTrapOut:
	cmp	byte ptr es:[di], INT3_CODE
	jne	@@stepTrapDone
	mov	al, [si].trapByte
	stosb
@@stepTrapDone:
	add	si, TRAP_SIZE
	loop	@@nextStepTrap
	pop	ds
@@trapsDone:
	pop	bx
; a single step wants to stop where the overlay is entered
@@enter:
	cmp	holdEntry, 0
	je	@@noEntry
	cmp	bx, 0FFFFh
	je	@@noEntry
	mov	di, bx
	mov	bl, es:[di]
	xor	bh, bh
	mov	byte ptr es:[di], INT3_CODE
	mov	entryAt, di
	mov	entryAt+2, es
@@noEntry:
	mov	entryByte, bx
	pop	ds
	retf

; INT 1 and INT 3 while the program runs
traceHandler:
	push	ds
	mov	ds, cs:dataSegment
	cmp	expected, EXPECT_TRACE
	je	stopProgram
	pop	ds
	iret

int3Handler:
	push	ds
	mov	ds, cs:dataSegment
	cmp	expected, EXPECT_INT3
	je	stopProgram
	pop	ds
	iret

stopProgram	label	near
; the stack has DS, IP, CS and the flags of the program
	push	bx
	mov	bx, offset stopped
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
	and	[bx].rFlags, not TRACE_FLAG
	dec	stopped.rIP	; back to the INT 3; after INT 1 DEBUGGER.ASM adds it again
	cld
	retf	; to the caller of switchToProgram

; INT 9.  The program's handler does the work, and INT 1Bh is breakHandler meanwhile
keyboardHandler:
	push	ds
	push	di
	xor	di, di
	mov	ds, di
	mov	di, BREAK_VECTOR
	push	word ptr [di]
	push	word ptr [di+2]
	cli
	mov	word ptr [di], offset breakHandler
	mov	[di+2], cs
	pushf
	call	cs:oldKeyboard
	cli
	pop	word ptr [di+2]
	pop	word ptr [di]
	cmp	cs:breakPending, 0
	je	@@noBreak
; the BIOS has put a key into its queue for Ctrl-Break
	and	byte ptr ds:[BIOS_BREAK], 7Fh
	mov	cs:breakPending, 0
	push	ax
	push	bx
	push	si
	xor	ah, ah	; KEY_READ
	int	16h
	pop	si
	pop	bx
	pop	ax
@@noBreak:
	pop	di
	mov	ds, cs:dataSegment
	test	breakFlags, BREAK_PRESSED
	jne	breakNow
endInterrupt	label	near
	pop	ds
	iret

; INT 1Bh during INT 9.  A second Ctrl-Break also goes to the handler from before the loader
breakHandler:
	push	ds
	mov	ds, cs:dataSegment
	or	breakFlags, BREAK_PRESSED
	test	breakFlags, BREAK_END or BREAK_SEEN
	jne	@@secondBreak
	mov	cs:breakPending, 1
	mov	lineFound, 1	; line 1, unless DEBUGGER.ASM finds one
	mov	lineFound+2, 0
	pop	ds
	iret
@@secondBreak:
	or	breakFlags, BREAK_END
	pop	ds
	jmp	cs:oldBreakHandler

breakNow	label	near
; Ctrl-Break has been pressed: stops the program, but not in DOS or the BIOS.  DS of the program is on the stack
	or	breakFlags, BREAK_SEEN
	cmp	inSystem, 0
	jne	endInterrupt
breakOutside	label	near
; also from returnToProgram
	push	bx
	test	breakFlags, BREAK_END
	jne	@@interruptProgram
	cmp	hasSymbols, 0
	jne	@@interruptProgram
	mov	breakFlags, BREAK_END or BREAK_SEEN
	pop	bx
	nop
	jmp	endInterrupt
@@interruptProgram:
	jmp	far ptr programInterrupted

diskHandler:
	push	ds
	mov	ds, cs:dataSegment
	inc	inSystem
	pop	ds
	pushf
	call	cs:oldDisk
	jmp	short returnToProgram

videoHandler:
	push	ds
	mov	ds, cs:dataSegment
	inc	inSystem
	pop	ds
	pushf
	call	cs:oldVideo
	jmp	short returnToProgram

; INT 21h.  While DOS_EXEC works, the calls of the other program are not counted
dosHandler:
	push	ds
	mov	ds, cs:dataSegment
	cmp	inExec, 0
	jne	@@passOn
	inc	inSystem
	cmp	ah, DOS_EXEC
	je	@@execProgram
	pop	ds
	push	bp
	mov	bp, sp
	push	word ptr [bp+6]	; DOS sees the flags of the caller
	popf
	pop	bp
	pushf
	call	cs:oldDos

returnToProgram	label	near
; back to the program, with the flags of DOS or the BIOS, but its own interrupt flag
	push	bp
	mov	bp, sp
	push	ax
	pushf
	pop	ax
	and	word ptr [bp+6], INTERRUPT_FLAG
	or	[bp+6], ax
	pop	ax
	pop	bp
	push	ds
	mov	ds, cs:dataSegment
	dec	inSystem
	test	breakFlags, BREAK_PRESSED
	jne	@@wasPressed
@@returnNow:
	pop	ds
	iret
@@passOn:
	pop	ds
	jmp	cs:oldDos
@@execProgram:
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
@@wasPressed:
	cmp	inSystem, 0
	jne	@@returnNow
	jmp	breakOutside

	db	5 dup (0)	; to the next paragraph
HOOKS_TEXT	ENDS

; the server functions: the first and the last number, and where they are.  This is DEBUGGER.ASM's entry, and PROGRAM.ASM has the
; second one.  It is in this file because its relocation comes behind the ones of HOOKS_TEXT in the original programs
SERVER_TABLES	SEGMENT PARA PUBLIC 'CODE'
serverTable	DW	1000h, 1001h
		DD	serveDebugger
SERVER_TABLES	ENDS
	END
