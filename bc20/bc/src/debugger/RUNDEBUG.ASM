; /* target: ovr141 */
; /* place: RUNDEBUG_TEXT ovr141:0000 */
; /* place: _DATA DS:16E0 */
; /* opts: /mu */
; /* in 3.0: 62 at 0000, with tables in the code */
; RUNDEBUG.ASM: runs the program that is being debugged, until a breakpoint, the next source line, its end or Ctrl-Break.
;
; runUntilStop() gets the user's breakpoints as a list of traps.  For a step it finds the source line where the
; program stands and follows the line's machine code, every branch of it, without running anything (planLine).
; Wherever control can leave the line, and where an instruction needs help, it adds a trap of its own, a "step
; trap", with one of the TRAP_ kinds below.  Each trap is an INT 3 in the program.  Then the program runs at full
; speed until it comes to one.
;
; The IDE does not show the program's screen for every step.  Before a CALL, an INT, or an instruction that may touch
; the video memory or the BIOS's data, a trap stops the program, and startStepping() (DEBUGCMD.C) shows the screen.
;
; While the program runs, it has its own interrupt vectors (programVectors), its own prefix in DOS, and some
; vectors lead to TRAPINTS.ASM.  TRAPINTS.ASM is resident and stops the program; it shares the data here.
;
; An overlay of the program that is not in memory has no code to put an INT 3 in.  Addresses in overlays are kept with the
; segment of the overlay's stub, which starts with INT 3Fh and has at 10h the paragraph where the code is now, or 0.  When
; the overlay manager loads one, overlayHook() in TRAPINTS.ASM puts the traps in.

; In BCX.OVY, the protected-mode IDE, BCX.EXE has the same code for real mode, and runUntilStop() only hands the work over.  Meanwhile
; the loader asks for what only the IDE knows; the functions at the end of this file answer.
;
; 3.0 always works like that: the code for real mode is in a segment of its own in BC.EXE, and its source is the loader's,
; bc20/xloader/src/loader/DEBUGGER.ASM.  So this file is two for 3.0: first its own short one, then the one of 2.0.

ifdef	BC30
	INCLUDE	BCXSERV.INC

REGISTER_BYTES	EQU	1Ch
TRAP_SIZE	EQU	6
REAL_IP		EQU	2Ah		; in the registers that the extender gives to a function called from real mode
REAL_CS		EQU	2Ch
REAL_SP		EQU	2Eh
REAL_AX		EQU	1Ch
REAL_BX		EQU	10h
REAL_CX		EQU	18h
REAL_DX		EQU	14h
REAL_SI		EQU	4
REAL_DI		EQU	0
ANSWER_STACK	EQU	80h		; so far below the stack of runUntilStop a question is answered

EXTENDER	EQU	31h		; the interrupt of the extender, and its functions (DPMI)
NEW_CALLBACK	EQU	303h
FREE_CALLBACK	EQU	304h

DEBUG_SERVER	SEGMENT	WORD PUBLIC 'FAR_DATA'	; DEBUGGER.ASM: the data of the code for real mode
	EXTRN	stopped:BYTE, trapList:BYTE, askRegisters:BYTE, askedAt:DWORD, taskIsProtected:BYTE
DEBUG_SERVER	ENDS
	EXTRN	serveDebugger:FAR	; DEBUGGER.ASM

DGROUP	GROUP	_DATA

_DATA	SEGMENT	WORD PUBLIC 'DATA'
	EXTRN	EXTENDER_MODE:BYTE	; 0: the IDE runs in real mode
	EXTRN	ownOverlaidNow:WORD	; the program has overlays
	EXTRN	moduleOverlay:DWORD	; the program's own function that says where one is
	EXTRN	ownInServerVar:WORD	; 1 while a question is answered

	PUBLIC	ourRegisters, PROGRAM_REGISTERS, ownBP, ownSP, ownSS
ourRegisters	DB	REGISTER_BYTES DUP (0)	; a copy of `stopped`
PROGRAM_REGISTERS DD	ourRegisters
		DB	0
askedStart	DW	0, 0			; the line that is asked for
askedSize	DW	0
ownBP		DW	0			; of the last call of the server
ownSP		DW	0
ownSS		DW	0
answers		DW	lineForServer, showForServer, hasLinesForServer, breakForServer, endForServer	; by the request, from 1
askerAt		DW	0, 0			; the extender's registers, segment first
trapNumber	DW	0
noStack		DW	0
otherStack	DB	0			; 1: the question has come on a stack of the extender's
askerSS		DW	0
askerSP		DW	0
askerBP		DW	0
		DW	2 DUP (0)		; not used
_DATA	ENDS

	EXTRN	LOOKUPLINE:FAR, HASLINES:FAR	; the symbols
	EXTRN	MUSTBREAKHERE:FAR	; BREAKTAB.C: pass count and condition of a breakpoint
	EXTRN	STARTSTEPPING:FAR	; DEBUGCMD.C: shows the program's screen
	EXTRN	FORGETPROGRAM:FAR	; COPYPROG.C

RUNDEBUG_TEXT	SEGMENT	BYTE PUBLIC 'CODE'
	ASSUME	CS:RUNDEBUG_TEXT, DS:DGROUP

	PUBLIC	connectProgram, disconnectProgram, fetchRegisters, runUntilStop

; connectProgram(void): gets an address in real mode at which the debugger's code can call answerServer
connectProgram	PROC	FAR
	push	si
	push	di
	mov	ax, DEBUG_SERVER
	mov	es, ax
	ASSUME	ES:DEBUG_SERVER
	mov	al, EXTENDER_MODE
	mov	taskIsProtected, al
	cmp	EXTENDER_MODE, 0
	je	connected
	push	ds
	push	cs
	pop	ds
	mov	si, OFFSET answerServer
	mov	ax, DEBUG_SERVER
	mov	es, ax
	mov	di, OFFSET askRegisters
	mov	ax, NEW_CALLBACK
	int	EXTENDER
	jb	noCallback
	mov	ax, DEBUG_SERVER
	mov	ds, ax
	mov	si, OFFSET askedAt
	mov	[si], dx
	mov	[si+2], cx
noCallback:
	pop	ds
connected:
	pop	di
	pop	si
	ret
connectProgram	ENDP

; disconnectProgram(void): gives the address back
disconnectProgram	PROC	FAR
	push	si
	push	di
	cmp	EXTENDER_MODE, 0
	je	disconnected
	mov	ax, DEBUG_SERVER
	mov	es, ax
	mov	di, OFFSET askedAt
	mov	dx, es:[di]
	mov	cx, es:[di+2]
	mov	ax, FREE_CALLBACK
	int	EXTENDER
disconnected:
	pop	di
	pop	si
	ret
disconnectProgram	ENDP
	ASSUME	ES:NOTHING

; The extender calls this when the debugger's code has called askedAt.  DS:SI is the stack of real mode, ES:DI the registers, and
; what they are afterwards the caller gets.  BX is the question
answerServer:
	lodsw
	mov	es:[di].REAL_IP, ax
	lodsw
	mov	es:[di].REAL_CS, ax
	mov	ax, DGROUP
	mov	ds, ax
	mov	otherStack, 0
	mov	ax, ss
	mov	bx, ds
	cmp	ax, bx
	je	onOwnStack
	mov	otherStack, 1
	mov	askerSS, ss
	mov	askerSP, sp
	mov	askerBP, bp
	cli
	mov	ss, ownSS
	mov	sp, ownSP
	sub	sp, ANSWER_STACK
	mov	bp, ownBP
	sti
onOwnStack:
	mov	askerAt, es
	mov	askerAt+2, di
	mov	ax, es:[di].REAL_AX
	mov	bx, es:[di].REAL_BX
	mov	cx, es:[di].REAL_CX
	mov	dx, es:[di].REAL_DX
	mov	si, es:[di].REAL_SI
	mov	di, es:[di].REAL_DI
	shl	bx, 1
	call	answers[bx-2]
	push	di
	mov	es, askerAt
	mov	di, askerAt+2
	pop	WORD PTR es:[di].REAL_DI
	mov	es:[di].REAL_AX, ax
	mov	es:[di].REAL_BX, bx
	mov	es:[di].REAL_CX, cx
	mov	es:[di].REAL_DX, dx
	mov	es:[di].REAL_SI, si
	add	WORD PTR es:[di].REAL_SP, 4	; the return address
	cmp	otherStack, 0
	je	answered
	cli
	mov	ss, askerSS
	mov	sp, askerSP
	mov	bp, askerBP
	sti
answered:
	iret

; fetchRegisters(void): the registers of the program, for the IDE
fetchRegisters	PROC	FAR
	push	ds
	les	di, PROGRAM_REGISTERS
	mov	ax, DEBUG_SERVER
	mov	ds, ax
	mov	si, OFFSET stopped
	mov	cx, REGISTER_BYTES
	rep	movsb
	pop	ds
	ret
fetchRegisters	ENDP

; sourceLine runUntilStop(int count, struct trap far *traps, int how, int far *which): pascal.  What it gives is described below, at
; the function of 2.0
runUntilStop	PROC	FAR
	push	bp
	mov	bp, sp
	push	si
	push	di
	push	si
	push	di
	mov	ax, WORD PTR moduleOverlay
	mov	dx, WORD PTR moduleOverlay+2
	mov	cx, ownOverlaidNow
	mov	bx, SERVE_HOOK
	CALL_SERVER	serveDebugger
	push	ds
	mov	ax, TRAP_SIZE
	mov	cx, [bp+10h]
	mul	cx
	mov	cx, ax
	mov	ax, DEBUG_SERVER
	mov	es, ax
	mov	di, OFFSET trapList
	lds	si, [bp+0Ch]
	rep	movsb
	pop	ds
	mov	cx, [bp+10h]
	mov	ax, [bp+0Ah]
	mov	bx, SERVE_RUN
	CALL_SERVER	serveDebugger
	mov	trapNumber, cx
	push	ax
	push	dx
	push	cs
	call	NEAR PTR fetchRegisters
	pop	dx
	pop	ax
	and	ax, ax			; file 0: the program has ended
	jne	stillThere
	push	ax
	push	dx
	call	FORGETPROGRAM
	pop	dx
	pop	ax
stillThere:
	pop	di
	pop	si
	mov	cx, trapNumber
	les	di, [bp+6]
	mov	es:[di], cx
	pop	di
	pop	si
	pop	bp
	ret	0Ch
runUntilStop	ENDP

else

ifdef	BCX
	INCLUDE	BCXSERV.INC
endif

DOS_SET_PSP	EQU	50h
DOS_GET_PSP	EQU	51h
PSP_STACK	EQU	2Eh		; in the program segment prefix: the stack at the last call of DOS

INT3_CODE	EQU	0CCh
INT_CODE	EQU	0CDh
IRET_CODE	EQU	0CFh
PUSHF_CODE	EQU	9Ch
POPF_CODE	EQU	9Dh
FAR_JUMP_CODE	EQU	0EAh
INT_10		EQU	10CDh		; INT 10h as a word
INT_13		EQU	13CDh
INT_21		EQU	21CDh
INT_3F		EQU	3FCDh		; the first word of an overlay's stub, and of its entries while it is not loaded
FIRST_FLOAT	EQU	34h		; the interrupts of the floating point emulator; the instruction goes on behind them
LAST_FLOAT	EQU	3Eh

TRACE_FLAG	EQU	100h
STUB_LOADED	EQU	10h		; in an overlay's stub: paragraph of the code, 0 when it is not in memory
BIOS_DATA_END	EQU	50h		; segments
VIDEO_START	EQU	0A000h
VIDEO_END	EQU	0C000h

; HOW of runUntilStop
HOW_TRACE	EQU	0		; one line, into functions that have lines
HOW_STEP	EQU	1		; one line, over functions
HOW_RUN		EQU	2

; a trap.  trapKind is STATE_ in the user's traps, TRAP_ in the step traps
trap		STRUC
trapAt		DD	?		; the segment is a stub's for code in an overlay
trapByte	DB	?		; what was there
trapKind	DB	?
trap		ENDS
TRAP_SIZE	EQU	6

STATE_OFF	EQU	0		; the program stands on it: not set this time
STATE_ON	EQU	1
STATE_STEP	EQU	2		; bit: a step would have ended here too

; what the instruction at a step trap does
TRAP_DS		EQU	0		; touches memory in DS
TRAP_ES		EQU	1		; in ES
TRAP_DS_ES	EQU	2		; in both
TRAP_CALL	EQU	3		; calls a function that has no lines, or is stepped over
TRAP_INT	EQU	4
TRAP_RETURN	EQU	5
TRAP_LINE	EQU	6		; nothing: another line begins here
TRAP_CALL_ANY	EQU	7		; calls an address that is only known when it runs
TRAP_JUMP_ANY	EQU	8		; jumps to one
TRAP_AGAIN	EQU	9		; nothing: the line that is stepped begins here, and something jumps back to it
NO_TRAP		EQU	0FFh

; what an instruction means for the planning; 0 is nothing special
FLOW_RETURN	EQU	1
FLOW_JUMP	EQU	2
FLOW_BRANCH	EQU	3		; may jump, or go on behind it
FLOW_CALL	EQU	4
FLOW_INT	EQU	5
FLOW_DS		EQU	6		; touches memory in DS
FLOW_ES		EQU	7
FLOW_DS_ES	EQU	8
FLOW_ANY	EQU	80h		; bit, with FLOW_JUMP and FLOW_CALL: the target is in a register or memory

PREFIX_CS	EQU	0FFFFh		; seenPrefix

; expected: the interrupt that may stop the program
EXPECT_NONE	EQU	0
EXPECT_TRACE	EQU	1		; INT 1
EXPECT_INT3	EQU	3

; breakFlags
BREAK_PRESSED	EQU	1
BREAK_SEEN	EQU	2		; it has stopped the program, or will
BREAK_END	EQU	80h		; pressed a second time: leaves the program

NO_LINE		EQU	0FFFFh
VECTOR_WORDS	EQU	200h
WATCHED_VECTORS	EQU	5		; watchedVectors in TRAPINTS.ASM: for each the vector's place, what was there, the handler
WATCH_OLD	EQU	2

DGROUP	GROUP	_DATA

_DATA	SEGMENT	WORD PUBLIC 'DATA'
	EXTRN	programKept:WORD	; 1 when the program has no debugging information
ifdef	BCX
	EXTRN	haveExtended:BYTE	; the loader is there
	EXTRN	ownOverlaidNow:WORD	; the program has overlays
	EXTRN	moduleOverlay:DWORD	; the program's own function that says where one is
	EXTRN	ownInServerVar:WORD		; 1 while a request is answered
endif

	PUBLIC	stopped, hasSymbols, programPsp, programRegisters, programVectors, entryByte, entryAt, holdEntry
	PUBLIC	userTrapCount, userTraps, codeSegment, ideData, inSystem, expected, inExec, breakFlags, lineFound
	PUBLIC	ideDosStack, stubSegment, stepTraps, stepTrapCount, handlerSP, handlerSS, handlerBP

MARK_BYTES	EQU	100h
STEP_TABLE_SIZE	EQU	100h
marks		DB	MARK_BYTES DUP (0)	; a bit for each byte of the line's code: planLine has been there
stepTrapTable	DB	STEP_TABLE_SIZE DUP (0)	; the step traps from below; from above the jumps still to be followed

; the program's registers while it is stopped
registers	STRUC
rAX		DW	0
rBX		DW	0
rCX		DW	0
rDX		DW	0
rBP		DW	0
rSI		DW	0
rDI		DW	0
rDS		DW	0
rES		DW	0
rIP		DW	0
rCS		DW	0
rFlags		DW	0
rSP		DW	0
rSS		DW	0
registers	ENDS
stopped		registers <>
programRegisters DD	stopped
hasSymbols	DW	0			; 0: the program only runs
programPsp	DW	0			; DOS's current prefix while the program runs
idePsp		DW	0
programVectors	DW	VECTOR_WORDS DUP (0)	; the interrupt vectors of the program; the IDE's while it runs

; an overlay that is loaded during a single step; overlayHook sets the first two
entryByte	DW	0			; what was at entryAt, or FFFFh
entryAt		DD	0
holdEntry	DW	0			; 1: put an INT 3 where the overlay is entered

userTrapCount	DW	0
userTraps	DD	0
codeSegment	DW	0			; of the last stop, for lookUpLine
ideData		DW	DGROUP
inSystem	DW	0			; not 0: the program is in DOS or the BIOS
expected	DW	EXPECT_NONE
inExec		DB	0
breakFlags	DB	0

lineFound	DW	0, 0			; file and line, from lookUpLine
lineStart	DW	0, 0			; its code, with the paragraph where it is
lineSize	DW	0
lineEnd		DW	0
		DW	3 DUP (0)		; not used
onTrap		DW	0			; 1: the program stands on a trap of the user that must be passed first
passedByte	DD	0			; to trapByte of that trap
foundStart	DW	0, 0			; from lookUpLine
foundSize	DW	0
ownBP		DW	0			; of runUntilStop
ownSP		DW	0
ownSS		DW	0
stubSegment	DW	0			; of the code of the line; FFFFh at the beginning
ideDosStack	DW	0, 0			; PSP_STACK of the IDE when the program was loaded
		DW	2 DUP (0)		; not used
startedAt	DW	0, 0			; where the program went on
trapNumber	DW	0			; of the user's trap that stopped it, from 1
hitUserTrap	DW	0
ifdef	BCX
serverRequests	DW	lineForServer, showForServer, hasLinesForServer, breakForServer, endForServer	; by the loader's request, from 1
endif

; the planning
timesAtStart	DB	0			; how often the program has come to a TRAP_AGAIN
kindAtStart	DB	0			; kind of the trap that TRAP_AGAIN has replaced
markStart	DD	0
bytesMarked	DW	0
stepTraps	DD	0
nextStepTrap	DW	0
plansEnd	DW	0
stepTrapCount	DW	0
plans		DW	0			; the jumps to be followed: offsets, down from plansEnd
codeStart	DW	0
codeParagraph	DW	0
codeStub	DW	0			; codeParagraph as the symbols have it
codeEnd		DW	0
codeAt		DW	0			; the instruction
stepHow		DW	0
hitStepTrap	DW	0
hitKind		DW	0
markAt		DW	0
markBit		DW	0
bitsLeft	DW	0
flow		DW	0
codeSize	DW	0
target		DW	0, 0
targetStart	DW	0, 0
intSeen		DW	0
screenShown	DW	0

; by FLOW_, from 1
flowActions	DW	atReturn, atJump, atBranch, atCall, atInterrupt, atData_DS, atData_ES, atData_DS_ES

; for the four low bits of an address: its bit in marks, and the bits left in that word
bitTable	LABEL	WORD
BIT	=	0
	REPT	16
	DW	1 SHL BIT, 16 - BIT
BIT	=	BIT + 1
	ENDM

; by TRAP_
trapActions	DW	stopDS, stopES, stopDS_ES, showScreen, showScreen, stopReturn, stopLine, stopCallAny, stopJumpAny, stopAgain

; How long the instruction is.  The first of the opcodes that fits says it: a number, or one of these, which are places in
; sizeActions:
HAS_PREFIX	EQU	0
HAS_SHORT	EQU	-2		; a jump with a byte
HAS_NEAR	EQU	-4		; with a word
HAS_FAR		EQU	-6
HAS_MODRM	EQU	-0Ch		; an operand in a register or memory
HAS_MODRM_BYTE	EQU	-0Eh		; and a byte
HAS_VALUE	EQU	-10h		; a byte or word: bit 0
HAS_VALUE_PUSH	EQU	-12h		; bit 1
HAS_VALUE_MOV	EQU	-14h		; bit 3
HAS_MODRM_VALUE	EQU	-16h		; bit 0
HAS_MODRM_ALU	EQU	-18h		; bits 0 and 1
HAS_MODRM_IMUL	EQU	-1Ah		; bit 1
HAS_MODRM_LONG	EQU	-1Ch		; one byte more in front
IS_ES_STRING	EQU	-1Eh		; works on ES:DI
IS_DS_STRING	EQU	-20h		; reads DS:SI
IS_BOTH_STRING	EQU	-22h		; both
HAS_FLOAT_SEG	EQU	-24h		; INT 3Ch
HAS_OFFSET	EQU	-26h		; MOV between AL or AX and memory

; the mask for the first two bytes, what they must be then, the length and the meaning
opcode	MACRO	mask1, mask2, byte1, byte2, long, meaning
	DB	mask1, mask2, byte1, byte2, long, meaning
	ENDM

opcodes		LABEL	WORD
	opcode	0FCh, 0, 88h, 0, HAS_MODRM, 0	; MOV with registers and memory
	opcode	0FDh, 0, 8Ch, 0, HAS_MODRM, 0	; MOV with segment registers
	opcode	0FEh, 0, 86h, 0, HAS_MODRM, 0	; XCHG
	opcode	0FEh, 0, 0C4h, 0, HAS_MODRM, 0	; LES, LDS
	opcode	0FEh, 0, 84h, 0, HAS_MODRM, 0	; TEST
	opcode	0FCh, 0, 0D0h, 0, HAS_MODRM, 0	; shifts by 1 or CL
	opcode	0C4h, 0, 0, 0, HAS_MODRM, 0	; ADD to CMP with registers and memory
	opcode	0FFh, 0, 62h, 0, HAS_MODRM, 0	; BOUND
	opcode	0F8h, 0, 0D8h, 0, HAS_MODRM, 0	; floating point
	opcode	0FFh, 0, 8Dh, 0, HAS_MODRM, 0	; LEA
	opcode	0FFh, 38h, 0FFh, 30h, HAS_MODRM, 0	; PUSH memory
	opcode	0FFh, 38h, 8Fh, 0, HAS_MODRM, 0	; POP memory
	opcode	0FEh, 30h, 0FEh, 0, HAS_MODRM, 0	; INC, DEC
	opcode	0FEh, 30h, 0F6h, 20h, HAS_MODRM, 0	; MUL, IMUL
	opcode	0FEh, 30h, 0F6h, 30h, HAS_MODRM, FLOW_INT	; DIV, IDIV: may cause INT 0
	opcode	0FEh, 30h, 0F6h, 10h, HAS_MODRM, 0	; NOT, NEG
	opcode	0FFh, 30h, 0FFh, 10h, HAS_MODRM, FLOW_ANY+FLOW_CALL	; CALL register or memory
	opcode	0FFh, 30h, 0FFh, 20h, HAS_MODRM, FLOW_ANY+FLOW_JUMP	; JMP register or memory
	opcode	0FCh, 0, 80h, 0, HAS_MODRM_ALU, 0	; ADD to CMP with a value
	opcode	0C6h, 0, 4h, 0, HAS_VALUE, 0	; ADD to CMP of AL or AX with a value
	opcode	0FEh, 0, 0A8h, 0, HAS_VALUE, 0	; TEST AL or AX with a value
	opcode	0F8h, 0, 90h, 0, 1, 0	; XCHG AX, NOP
	opcode	0E7h, 0, 27h, 0, 1, 0	; DAA, DAS, AAA, AAS
	opcode	0FFh, 0, 0D7h, 0, 1, 0	; XLAT
	opcode	0FFh, 0, 0C8h, 0, 4, 0	; ENTER
	opcode	0FFh, 0, 0C9h, 0, 1, 0	; LEAVE
	opcode	0FFh, 0FCh, 0CDh, 34h, HAS_MODRM_LONG, FLOW_INT	; INT 34h to 37h: floating point by the emulator
	opcode	0FFh, 0FCh, 0CDh, 38h, HAS_MODRM_LONG, FLOW_INT	; INT 38h to 3Bh
	opcode	0FFh, 0FFh, 0CDh, 3Ch, HAS_FLOAT_SEG, FLOW_INT	; INT 3Ch: with a segment
	opcode	0FFh, 0FFh, 0CDh, 3Dh, 2, FLOW_INT	; INT 3Dh: FWAIT
	opcode	0FFh, 0, 0CDh, 0, 2, FLOW_INT	; INT
	opcode	0FFh, 0, 0CCh, 0, 1, 0	; INT 3
	opcode	0FFh, 0, 0CEh, 0, 1, 0	; INTO
	opcode	0FFh, 0, 9Bh, 0, 1, 0	; WAIT
	opcode	0FFh, 0, 0EBh, 0, HAS_SHORT, FLOW_JUMP	; JMP short
	opcode	0F0h, 0, 70h, 0, HAS_SHORT, FLOW_BRANCH	; conditional jumps
	opcode	0FCh, 0, 0E0h, 0, HAS_SHORT, FLOW_BRANCH	; LOOP, JCXZ
	opcode	0FFh, 0, 0E9h, 0, HAS_NEAR, FLOW_JUMP	; JMP near
	opcode	0FFh, 0, 0E8h, 0, HAS_NEAR, FLOW_CALL	; CALL near
	opcode	0FFh, 0, 0EAh, 0, HAS_FAR, FLOW_JUMP	; JMP far
	opcode	0FFh, 0, 9Ah, 0, HAS_FAR, FLOW_CALL	; CALL far
	opcode	0E7h, 0, 26h, 0, HAS_PREFIX, 0	; ES:, CS:, SS:, DS:
	opcode	0FEh, 0, 0F2h, 0, HAS_PREFIX, 0	; REP, REPNE
	opcode	0F7h, 0, 0C3h, 0, 1, FLOW_RETURN	; RET, RETF
	opcode	0F7h, 0, 0C2h, 0, 3, FLOW_RETURN	; RET, RETF with a number
	opcode	0FFh, 0, 0CFh, 0, 1, FLOW_RETURN	; IRET
	opcode	0FEh, 0FFh, 0D4h, 0Ah, 2, 0	; AAM, AAD
	opcode	0FEh, 0, 6Ch, 0, IS_ES_STRING, 0	; INS
	opcode	0FEh, 0, 6Eh, 0, IS_DS_STRING, 0	; OUTS
	opcode	0FEh, 0, 0A6h, 0, IS_BOTH_STRING, 0	; CMPS
	opcode	0FEh, 0, 0A4h, 0, IS_BOTH_STRING, 0	; MOVS
	opcode	0FEh, 0, 0ACh, 0, IS_DS_STRING, 0	; LODS
	opcode	0FEh, 0, 0AEh, 0, IS_ES_STRING, 0	; SCAS
	opcode	0FEh, 0, 0AAh, 0, IS_ES_STRING, 0	; STOS
	opcode	0FFh, 0FFh, 0Fh, 6h, 2, 0	; CLTS
; bug (read, not run): the length is 1 and not 2, so 0A0h, 0A1h, 0A8h or 0A9h is then read as the next instruction.  The mask also lets others from
; 0F80h to 0FB9h pass
	opcode	0FFh, 0C6h, 0Fh, 80h, 1, 0	; PUSH, POP FS and GS, 80386
	opcode	0FEh, 0, 60h, 0, 1, 0	; PUSHA, POPA
	opcode	0FEh, 0, 0FCh, 0, 1, 0	; CLD, STD
	opcode	0FEh, 0, 0F4h, 0, 1, 0	; HLT, CMC
	opcode	0FEh, 0, 98h, 0, 1, 0	; CBW, CWD
	opcode	0FCh, 0, 0ECh, 0, 1, 0	; IN, OUT with DX
	opcode	0FCh, 0, 0E4h, 0, 2, 0	; IN, OUT with a number
	opcode	0FCh, 0, 0F8h, 0, 1, 0	; CLC, STC, CLI, STI
	opcode	0FCh, 0, 9Ch, 0, 1, 0	; PUSHF, POPF, SAHF, LAHF
	opcode	0F0h, 0, 50h, 0, 1, 0	; PUSH, POP register
	opcode	0F0h, 0, 40h, 0, 1, 0	; INC, DEC register
	opcode	0FCh, 0, 0A0h, 0, HAS_OFFSET, 0	; MOV between AL or AX and memory
	opcode	0E6h, 0, 6h, 0, 1, 0	; PUSH, POP segment registers
	opcode	0FEh, 0, 0C0h, 0, HAS_MODRM_BYTE, 0	; shifts by a number
	opcode	0FEh, 38h, 0C6h, 0, HAS_MODRM_VALUE, 0	; MOV memory, value
	opcode	0FEh, 38h, 0F6h, 0, HAS_MODRM_VALUE, 0	; TEST memory, value
	opcode	0FDh, 0, 69h, 0, HAS_MODRM_IMUL, 0	; IMUL with a value
	opcode	0FFh, 0FFh, 0Fh, 0AFh, HAS_MODRM_LONG, 0	; IMUL, 80386
	opcode	0FDh, 0, 68h, 0, HAS_VALUE_PUSH, 0	; PUSH value
	opcode	0F0h, 0, 0B0h, 0, HAS_VALUE_MOV, 0	; MOV register, value
	opcode	0FFh, 0, 0F0h, 0, HAS_PREFIX, 0	; LOCK
	opcode	0F8h, 0, 0D8h, 0, HAS_MODRM, 0	; floating point; the line above has it already
	opcode	0, 0, 0, 0, 1, 0	; everything else
OPCODE_COUNT	EQU	($ - opcodes) / 6

seenPrefix	DW	0			; FLOW_ES after ES:, PREFIX_CS after CS:, or 0

; the stack of whoever let the program go on, for the handlers of INT 1 and INT 3
handlerSP	DW	0
handlerSS	DW	0
handlerBP	DW	0
ifdef	BCX
askedStart	DW	0, 0			; the line that the loader has asked for
askedSize	DW	0
		DW	4 DUP (0)		; not used
endif
_DATA	ENDS

	EXTRN	lookUpLine:FAR, mapOverlay:FAR, hasLines:FAR	; the symbols
	EXTRN	mustBreakHere:FAR	; BREAKTAB.C: pass count and condition of a breakpoint
	EXTRN	startStepping:FAR	; DEBUGCMD.C: shows the program's screen
	EXTRN	watchedVectors:FAR, traceHandler:FAR, keyboardHandler:FAR	; TRAPINTS.ASM
ifdef	BCX
	EXTRN	forgetProgram:FAR	; COPYPROG.C
endif

RUNDEBUG_TEXT	SEGMENT	BYTE PUBLIC 'CODE'
	ASSUME	CS:RUNDEBUG_TEXT, DS:DGROUP

	PUBLIC	runUntilStop, leaveDebugger, programInterrupted

; the arguments of runUntilStop; the functions that it calls leave BP alone and use them too
trapCount	EQU	<WORD PTR [bp+10h]>
trapList	EQU	<DWORD PTR [bp+0Ch]>
stepWay		EQU	<WORD PTR [bp+0Ah]>	; HOW_
which		EQU	<DWORD PTR [bp+6]>
; sourceLine runUntilStop(int count, struct trap far *traps, int how, int far *which): pascal.
; The program goes on where it is stopped.  Gives the file (AX) and line (DX) where it stops; file 0 with line -1 when the line has too
; much code for the plan, file 0 with the exit code as line when the program has ended, a file below 0 after Ctrl-Break.
; *WHICH gets the number of the trap that stopped it, from 1, or 0 for a step.
runUntilStop	PROC	FAR
	push	bp
	mov	bp, sp
	push	si
	push	di
	cld
	mov	ax, ideData
	mov	ds, ax
	mov	es, ax
	mov	ownSS, ss	; leaveDebugger and programInterrupted come back to this stack
	mov	ownSP, sp
	mov	ownBP, bp
ifdef	BCX
	cmp	haveExtended, 0
	je	runHere
	push	si
	push	di
	mov	ax, WORD PTR moduleOverlay
	mov	dx, WORD PTR moduleOverlay+2
	mov	cx, ownOverlaidNow
	mov	bx, SERVE_HOOK
	int	SERVER
	mov	ax, stepWay
	mov	cx, trapCount
	les	di, trapList
	mov	bx, SERVE_RUN
serve:
	int	SERVER
	and	bx, bx
	jne	request
	mov	trapNumber, cx
	and	ax, ax			; file 0: the program has ended
	jne	served
	push	ax
	push	dx
	call	forgetProgram
	pop	dx
	pop	ax
served:
	pop	di
	pop	si
	jmp	giveResult
request:
	shl	bx, 1
	call	serverRequests[bx-2]
	mov	bx, REQUEST_DONE
	jmp	serve
runHere:
endif
	mov	bx, DGROUP
	mov	es, bx
	ASSUME	ES:DGROUP
	xor	ax, ax
	inc	ax
	sub	al, BYTE PTR es:programKept
	ASSUME	ES:NOTHING
	mov	hasSymbols, ax
	mov	dx, ax
	or	ax, ax
	je	haveLine
	mov	ax, stubSegment	; code in an overlay: the symbols want the segment of the stub
	cmp	ax, 0FFFFh
	jne	haveSegment
	mov	ax, stopped.rCS
haveSegment:
	push	ax
	push	stopped.rIP
	push	ds
	mov	ax, OFFSET DGROUP:foundStart
	push	ax
	push	ds
	mov	ax, OFFSET DGROUP:foundSize
	push	ax
	call	FAR PTR lookUpLine
haveLine:
	mov	lineFound, ax
	mov	lineFound+2, dx
	or	ax, dx
	jne	stepLine
	call	setUserTraps
; no line here: runs, also when a step is wanted
	mov	stepWay, HOW_RUN
	cmp	hasSymbols, 0
	je	startNow
screenAndStart:
	call	FAR PTR startStepping
startNow:
	jmp	start
stepLine:
	call	keepLine
	call	setUserTraps
; the program is in a line, at its beginning or inside
planNext:
	mov	ax, ds
	mov	es, ax
	mov	di, OFFSET DGROUP:marks
	mov	cx, MARK_BYTES
	mov	ax, ds
	mov	bx, OFFSET DGROUP:stepTrapTable
	mov	dx, STEP_TABLE_SIZE
	call	clearPlan
	cmp	stepWay, HOW_RUN
	je	screenAndStart
	mov	ax, lineStart
	add	ax, lineSize
	mov	lineEnd, ax
	les	bx, DWORD PTR lineStart
	mov	dx, stubSegment
	mov	cx, lineSize
	mov	si, stopped.rIP
	mov	ax, stepWay
	call	planLine
	jae	planDone
noStep:
	call	clearUserTraps
	mov	sp, ownSP
	mov	bp, ownBP
	xor	ax, ax
	mov	dx, NO_LINE
	jmp	giveResult
planDone:
	mov	di, lineEnd
	mov	es, stubSegment
	mov	al, TRAP_LINE
	nop
	call	addStepTrap
start:
	cmp	onTrap, 0
	je	goOn
	les	di, DWORD PTR lineStart
	cmp	BYTE PTR es:[di], INT3_CODE
	je	goOn
	call	runOne
	call	putBackTrap
goOn:
	mov	inSystem, 0
	mov	breakFlags, 0
	mov	inExec, 0
	mov	ax, stopped.rIP
	mov	startedAt, ax
	mov	ax, stopped.rCS
	mov	startedAt+2, ax
goOnInCondition:
	mov	trapNumber, 0
	call	enterProgram
	call	FAR PTR switchToProgram
	call	leaveProgram
; the program has stopped. At a trap of the user?
	mov	ax, stopped.rIP
	mov	dx, stopped.rCS
	mov	cx, trapCount
	jcxz	notUserTrap
	les	di, trapList
tryUserTrap:
	cmp	es:[di].trapKind, STATE_OFF
	je	nextUserTrap
	cmp	ax, es:[di]
	jne	nextUserTrap
	push	es
	mov	es, WORD PTR es:[di].trapAt+2
	mov	codeSegment, es
	call	findCode
	mov	bx, es
	pop	es
	jb	nextUserTrap
	cmp	dx, bx
	jne	nextUserTrap
	jmp	atUserTrap
nextUserTrap:
	add	di, TRAP_SIZE
	loop	tryUserTrap
notUserTrap:
	call	atStepTrap
	jae	stepTrapDone
; no trap at all: an INT 3 that the program has itself
	mov	cx, 1
	mov	ax, stopped.rIP
	cmp	ax, startedAt
	jne	foreignInt3
	mov	ax, stopped.rCS
	cmp	ax, startedAt+2
	jne	foreignInt3
	mov	startedAt, 0FFFFh	; it went on from here: now it passes
	inc	stopped.rIP
	dec	cx
	cmp	stepWay, HOW_RUN
	je	goAgain
foreignInt3:
	mov	startedAt, 0FFFFh
	cmp	hasSymbols, 0
	je	passInt3
	push	cx
	push	stopped.rCS
	push	stopped.rIP
	push	ds
	mov	ax, OFFSET DGROUP:foundStart
	push	ax
	push	ds
	mov	ax, OFFSET DGROUP:foundSize
	push	ax
	call	FAR PTR lookUpLine
	pop	cx
	mov	bx, ax
	or	bx, dx
	je	passInt3
	push	cx
	mov	lineFound, ax
	mov	lineFound+2, dx
	call	keepLine
	pop	cx
	mov	ax, lineStart
	cmp	ax, stopped.rIP
	jne	passInt3
	mov	ax, lineStart+2
	cmp	ax, stopped.rCS
	jne	passInt3
	jmp	finish	; a line that begins with INT 3
passInt3:
	add	stopped.rIP, cx
goAgain:
	jmp	goOn
stepTrapDone:
	je	goAgain
	jmp	stoppedInLine
; at a trap of the user: DI is the trap, CX counts down from COUNT
atUserTrap:
	mov	hitUserTrap, di
	xor	ax, ax
	test	es:[di].trapKind, STATE_STEP
	jne	haveNumber
	mov	ax, trapCount
	sub	ax, cx
	inc	ax
haveNumber:
	mov	trapNumber, ax
	push	codeSegment
	push	stopped.rIP
	push	ds
	mov	ax, OFFSET DGROUP:foundStart
	push	ax
	push	ds
	mov	ax, OFFSET DGROUP:foundSize
	push	ax
	call	FAR PTR lookUpLine
	mov	lineFound, ax
	mov	lineFound+2, dx
	cmp	trapNumber, 0
	je	compareStart
	mov	bp, ownBP
	push	codeSegment
	push	stopped.rIP
	call	FAR PTR mustBreakHere
	cld
	and	ax, ax
	jne	compareStart
; the condition is false or the count not reached: passes the trap and goes on
	mov	di, hitUserTrap
	mov	es, WORD PTR trapList+2
	push	WORD PTR es:[di].trapByte
	les	di, es:[di].trapAt
	call	findCode
	pop	ax
	mov	es:[di], al
	call	runOne
	mov	di, hitUserTrap
	mov	es, WORD PTR trapList+2
	les	di, es:[di].trapAt
	call	findCode
	mov	BYTE PTR es:[di], INT3_CODE
	jmp	goOnInCondition
stoppedInLine:
	mov	lineFound, ax
	mov	lineFound+2, dx
compareStart:
	call	keepLine
	mov	ax, lineStart
	cmp	ax, stopped.rIP
	jne	toPlanNext
	mov	ax, lineStart+2
	cmp	ax, stopped.rCS
	je	finish
; a step ends only at the start of a line; elsewhere the rest of the line is stepped too
toPlanNext:
	jmp	planNext
finish:
	call	clearUserTraps
	call	dropStepTraps
giveLine:
	mov	ax, lineFound
	mov	dx, lineFound+2
giveResult:
	mov	cx, trapNumber
	les	di, which
	mov	es:[di], cx
	pop	di
	pop	si
	pop	bp
	retf	0Ch
runUntilStop	ENDP

; puts the INT 3 back where the program stood, and its byte in the trap's record
putBackTrap	PROC	NEAR
	les	di, DWORD PTR lineStart
	mov	al, es:[di]
	mov	BYTE PTR es:[di], INT3_CODE
	les	di, passedByte
	stosb
	mov	onTrap, 0
	ret
putBackTrap	ENDP

; AX:BX the table for step traps and plans, DX its size; ES:DI the marks, CX their bytes
clearPlan	PROC	NEAR
	mov	WORD PTR stepTraps+2, ax
	mov	WORD PTR stepTraps, bx
	mov	nextStepTrap, bx
	mov	stepTrapCount, 0
	add	bx, dx
	mov	plansEnd, bx
	mov	WORD PTR markStart, di
	mov	WORD PTR markStart+2, es
	mov	ax, cx
	shl	ax, 1
	shl	ax, 1
	shl	ax, 1
	mov	bytesMarked, ax	; 8 for each byte
	shr	cx, 1
	xor	ax, ax
	rep	stosw
	mov	screenShown, ax
	mov	timesAtStart, al
	ret
clearPlan	ENDP

; AX the way to step, ES:BX the line's code, CX its size, DX the segment as the symbols have it, SI where the program is.
; Sets step traps.  With carry: the line is too long or has too many jumps, and none are set.
planLine	PROC	NEAR
	cmp	cx, bytesMarked
	jbe	fits
	jmp	noRoom
fits:
	mov	stepHow, ax
	mov	codeStart, bx
	mov	codeParagraph, es
	mov	codeStub, dx
	add	cx, bx
	mov	codeEnd, cx
	mov	intSeen, 0
	mov	kindAtStart, NO_TRAP
planFrom:
	mov	ax, plansEnd	; also from stopJumpAny
	mov	plans, ax
followPlan:
	mov	codeAt, si
	call	findMark
	mov	markAt, bx
	mov	markBit, dx
	mov	bitsLeft, cx
nextInstruction:
	mov	si, markAt
	mov	es, WORD PTR markStart+2
	mov	ax, markBit
	test	es:[si], ax
	jne	nextPlan
	mov	di, codeAt
	mov	es, codeParagraph
	call	decode
	mov	codeSize, cx
	mov	target, di
	mov	target+2, es
	mov	flow, ax
	mov	si, markAt
	mov	es, WORD PTR markStart+2
	mov	ax, markBit
	mov	dx, bitsLeft
; marks all bytes of the instruction
markByte:
	or	es:[si], ax
	shl	ax, 1
	dec	dx
	jne	sameWord
	mov	ax, 1
	mov	dx, 10h
	add	si, 2
	add	markAt, 2
sameWord:
	loop	markByte
	mov	markBit, ax
	mov	bitsLeft, dx
	mov	ax, flow
	cmp	ax, FLOW_INT
	je	act
	mov	intSeen, 0
	and	ax, ax
	jne	act
behind:
	mov	ax, codeSize
	add	codeAt, ax
	mov	ax, codeAt
	cmp	ax, codeEnd
	jae	nextPlan
	jmp	nextInstruction
nextPlan:
	mov	si, plans
	cmp	si, plansEnd
	je	noMorePlans
	mov	es, WORD PTR markStart+2
	mov	si, es:[si]
	add	plans, 2
	mov	intSeen, 0
	jmp	followPlan
noMorePlans:
	clc
	ret
act:
	mov	bx, ax
	and	bx, NOT FLOW_ANY AND 0FFh
	shl	bx, 1
	jmp	flowActions[bx-2]
atReturn:
	mov	al, TRAP_RETURN
	call	trapHere
	jmp	behind
atJump:
	test	ax, FLOW_ANY
	je	atBranch
jumpAny:
	mov	al, TRAP_JUMP_ANY
	call	trapHere
	jmp	nextPlan
; the target is in the line
inside:
	cmp	flow, FLOW_BRANCH
	je	insideBranch
followTarget:
	mov	si, target
	jmp	followPlan
insideBranch:
	mov	si, target
	call	findMark
	mov	es, WORD PTR markStart+2
	test	es:[bx], dx
	jne	branchDone
	mov	bx, markAt	; when the code behind the branch is done already, only the target is left
	mov	ax, markBit
	and	ax, es:[bx]
	jne	followTarget
	sub	plans, 2	; else the target is for later
	mov	di, plans
	cmp	di, nextStepTrap
	jb	noRoom
	mov	ax, target
	stosw
branchDone:
	jmp	behind
noRoom:
	call	dropStepTraps
	stc
	ret
atBranch:
	mov	ax, target+2
	cmp	ax, codeParagraph
	jne	outside
	mov	ax, codeStub
	mov	target+2, ax
	mov	ax, target
	cmp	ax, codeStart
	jb	outside
	je	toStart
	cmp	ax, codeEnd
	jb	inside
outside:
	push	target+2
	push	target
	push	ds
	mov	ax, OFFSET DGROUP:targetStart
	push	ax
	push	ds
	mov	ax, OFFSET DGROUP:foundSize
	push	ax
	call	FAR PTR lookUpLine
	or	ax, dx
	jne	toOtherLine
	jmp	jumpAny
toOtherLine:
	mov	al, TRAP_LINE
	les	di, DWORD PTR target
	call	addStepTrap
	cmp	flow, FLOW_BRANCH
	je	callDone
	jmp	nextPlan
toStart:
	mov	al, TRAP_AGAIN
	les	di, DWORD PTR target
	call	addStepTrap
	mov	timesAtStart, 1	; a program that stands at the start runs into this trap at once, and that does not count
	mov	ax, stopped.rIP
	cmp	ax, lineStart
	jne	startDone
	mov	ax, stopped.rCS
	cmp	ax, lineStart+2
	jne	startDone
	dec	timesAtStart
startDone:
	jmp	inside
; one trap is enough for INTs that follow each other
atInterrupt:
	cmp	intSeen, 0
	jne	intDone
	mov	intSeen, 1
	mov	al, TRAP_INT
	call	trapHere
intDone:
	jmp	behind
atCall:
	cmp	stepWay, HOW_TRACE
	jne	callOver
	test	ax, FLOW_ANY
	je	directCall
	mov	al, TRAP_CALL_ANY
	call	trapHere
callDone:
	jmp	behind
directCall:
	les	di, DWORD PTR target
; an entry of a stub: INT 3Fh with the offset behind it, or a far jump when the overlay is in memory
	cmp	WORD PTR es:[0], INT_3F
	jne	notStub
	mov	ax, es:[di+1]
	cmp	BYTE PTR es:[di], FAR_JUMP_CODE
	je	haveOffset
	mov	ax, es:[di+2]
haveOffset:
	mov	target, ax
notStub:
	mov	ax, target+2
	cmp	ax, codeParagraph
	jne	askLine
	mov	ax, codeStub
	mov	target+2, ax
askLine:
	push	target+2
	push	target
	push	ds
	mov	ax, OFFSET DGROUP:targetStart
	push	ax
	push	ds
	mov	ax, OFFSET DGROUP:foundSize
	push	ax
	call	FAR PTR lookUpLine
	or	ax, dx
	je	callOver
	mov	al, TRAP_LINE
	les	di, DWORD PTR targetStart
	call	addStepTrap
	jmp	behind
callOver:
	mov	al, TRAP_CALL
	call	trapHere
	jmp	behind
atData_DS:
	mov	al, TRAP_DS
	call	trapHere
	jmp	behind
atData_ES:
	mov	al, TRAP_ES
	call	trapHere
	jmp	behind
atData_DS_ES:
	mov	al, TRAP_DS_ES
	call	trapHere
	jmp	behind
planLine	ENDP

; SI an offset in the line: BX the word of marks (in the segment of markStart), DX the bit, CX the bits left in that word
findMark	PROC	NEAR
	sub	si, codeStart
	mov	bx, si
	mov	cl, 4
	shr	bx, cl
	shl	bx, 1
	add	bx, WORD PTR markStart
	and	si, 0Fh
	shl	si, 1
	shl	si, 1
	mov	dx, bitTable[si]
	mov	cx, bitTable[si+2]
	ret
findMark	ENDP

; ES the segment of an address as the symbols have it: ES where the code is.  Carry: it is an overlay that is not loaded
findCode	PROC	NEAR
	cmp	WORD PTR es:[0], INT_3F
	jne	isLoaded
	cmp	WORD PTR es:[STUB_LOADED], 0
	je	notLoaded
	mov	es, WORD PTR es:[STUB_LOADED]
isLoaded:
	clc
	ret
notLoaded:
	stc
	ret
findCode	ENDP

; a step trap at the instruction, with the kind AL.  Goes on in addStepTrap
trapHere	PROC	NEAR
	mov	di, codeAt
	mov	es, codeParagraph
trapHere	ENDP

; a step trap at ES:DI with the kind AL, unless one is there
addStepTrap	PROC	NEAR
	cmp	al, TRAP_AGAIN
	jne	notPassed
	cmp	onTrap, 0
	je	notPassed
	cmp	di, lineStart
	jne	notPassed
	mov	dx, es
	cmp	dx, lineStart+2
	je	added
notPassed:
	call	isTrap
	je	isThere
	mov	bx, nextStepTrap
	lea	dx, [bx+TRAP_SIZE]
	cmp	dx, plans
	ja	tableFull
	push	ds
	mov	ds, WORD PTR stepTraps+2
	mov	WORD PTR [bx].trapAt, di
	mov	WORD PTR [bx].trapAt+2, es
	mov	[bx].trapKind, al
	call	findCode
	jb	counted
	mov	al, es:[di]
	mov	[bx].trapByte, al
	mov	BYTE PTR es:[di], INT3_CODE
counted:
	pop	ds
	add	nextStepTrap, TRAP_SIZE
	inc	stepTrapCount
added:
	ret
; one is there already.  TRAP_AGAIN takes its place, and its kind is kept for stopAgain
isThere:
	cmp	al, TRAP_AGAIN
	jne	added
	mov	cx, stepTrapCount
	jcxz	added
	push	ds
	lds	si, stepTraps
	mov	dx, es
tryStepTrap:
	cmp	di, WORD PTR [si].trapAt
	jne	tryNextStepTrap
	cmp	dx, WORD PTR [si].trapAt+2
	jne	tryNextStepTrap
	mov	al, [si].trapKind
	mov	[si].trapKind, TRAP_AGAIN
	pop	ds
	cmp	al, TRAP_AGAIN
	je	added
	mov	kindAtStart, al
	ret
tryNextStepTrap:
	add	si, TRAP_SIZE
	loop	tryStepTrap
	pop	ds
	ret
tableFull:
	call	dropStepTraps	; gives up from any depth: runUntilStop sets SP
	call	clearUserTraps
	jmp	noStep
addStepTrap	ENDP

; takes all step traps out and forgets them
dropStepTraps	PROC	NEAR
	mov	cx, stepTrapCount
	jcxz	noStepTraps
	push	ds
	lds	si, stepTraps
dropStepTrap:
	les	di, [si].trapAt
	call	findCode
	jb	stepTrapDropped
	cmp	BYTE PTR es:[di], INT3_CODE
	jne	stepTrapDropped
	mov	al, [si].trapByte
	mov	es:[di], al
stepTrapDropped:
	add	si, TRAP_SIZE
	loop	dropStepTrap
	pop	ds
	mov	ax, WORD PTR stepTraps
	mov	nextStepTrap, ax
	mov	stepTrapCount, 0
noStepTraps:
	ret
dropStepTraps	ENDP

; is there a trap at ES:DI?  Zero flag: yes.  A trap of the user is marked, so that it counts as a step's end too
isTrap	PROC	NEAR
	push	es
	push	ds
	mov	dx, es
	mov	cx, stepTrapCount
	jcxz	compareUserTraps
	lds	si, stepTraps
compareStepTrap:
	cmp	di, WORD PTR [si].trapAt
	jne	compareNextStep
	cmp	dx, WORD PTR [si].trapAt+2
	je	isTrapEnd
compareNextStep:
	add	si, TRAP_SIZE
	loop	compareStepTrap
compareUserTraps:
	pop	ds
	push	ds
	mov	cx, trapCount
	jcxz	noTrapThere
	lds	si, trapList
compareUserTrap:
	cmp	[si].trapKind, STATE_OFF
	je	compareNextUser
	cmp	di, WORD PTR [si].trapAt
	jne	compareNextUser
	cmp	dx, WORD PTR [si].trapAt+2
	jne	compareNextUser
	or	[si].trapKind, STATE_STEP
	jmp	SHORT isTrapEnd
compareNextUser:
	add	si, TRAP_SIZE
	loop	compareUserTrap
noTrapThere:
	or	cl, 1	; clears the zero flag; CX is 0
isTrapEnd:
	pop	ds
	pop	es
	ret
isTrap	ENDP

; runs the one instruction under the step trap where the program stands, and puts the trap back
passStepTrap	PROC	NEAR
	mov	si, hitStepTrap
	mov	es, WORD PTR stepTraps+2
	les	di, es:[si].trapAt
	call	findCode
	jb	trapPassed
	cmp	BYTE PTR es:[di], INT3_CODE
	jne	trapPassed
	mov	al, [si].trapByte
	mov	es:[di], al
	mov	holdEntry, 1
	call	runOne
	mov	holdEntry, 0
	mov	si, hitStepTrap
	mov	es, WORD PTR stepTraps+2	; not used: the trap is read with DS, which is the same
	les	di, [si].trapAt
	mov	al, es:[di]
	mov	[si].trapByte, al
	mov	BYTE PTR es:[di], INT3_CODE
trapPassed:
	ret
passStepTrap	ENDP

; The program has stopped: at a step trap?  Carry: no.  Zero flag: yes, and it goes on.  Else AX, DX are the file and line
atStepTrap	PROC	NEAR
	mov	cx, stepTrapCount
	jcxz	notStepTrap
	mov	di, WORD PTR stepTraps
	mov	es, WORD PTR stepTraps+2
	mov	ax, stopped.rIP
	mov	dx, stopped.rCS
findStepTrap:
	scasw
	je	sameOffset
notThisStepTrap:
	add	di, TRAP_SIZE - 2
	loop	findStepTrap
notStepTrap:
	stc
	ret
sameOffset:
	push	es
	mov	es, es:[di]
	call	findCode
	mov	bx, es
	pop	es
	jb	notThisStepTrap
	cmp	dx, bx
	jne	notThisStepTrap
	mov	ax, es:[di]
	mov	codeSegment, ax
	sub	di, 2
	mov	hitStepTrap, di
	mov	al, es:[di].trapKind
	cbw
	mov	hitKind, ax
	mov	bx, ax
	cmp	al, TRAP_AGAIN
	je	doTrap
	cmp	al, TRAP_CALL_ANY
	je	doTrap
	cmp	al, TRAP_JUMP_ANY
	je	doTrap
; the other kinds serve once
	push	ds
	push	es
	les	si, es:[di].trapAt
	call	findCode
	push	es
	pop	ds
	pop	es
	jb	byteBack
	cmp	BYTE PTR [si], INT3_CODE
	jne	byteBack
	mov	al, es:[di].trapByte
	mov	[si], al
byteBack:
	pop	ds
doTrap:
	shl	bx, 1	; stopAgain calls it, with BX the kind
	jmp	trapActions[bx]
; back at the start of the line.  The second time the program stops; see toStart
stopAgain:
	inc	timesAtStart
	mov	al, kindAtStart
	cmp	al, NO_TRAP
	jne	hadTrap
	cmp	timesAtStart, 2
	je	secondTime
	call	passStepTrap
	xor	al, al
	ret
secondTime:
	jmp	stopLine
hadTrap:
	cbw	; first what the other trap was for
	mov	bx, ax
	push	stopped.rIP
	call	doTrap
	pop	bx
	push	ax
	push	dx
	pushf
	cmp	bx, stopped.rIP
	jne	againDone
	mov	di, hitStepTrap
	mov	es, WORD PTR stepTraps+2
	push	ds
	lds	si, es:[di].trapAt
	cmp	BYTE PTR [si], INT3_CODE
	je	trapSetAgain
	mov	al, [si]
	mov	BYTE PTR [si], INT3_CODE
	mov	es:[di].trapByte, al
trapSetAgain:
	pop	ds
	call	passStepTrap
	mov	kindAtStart, NO_TRAP
againDone:
	popf
	pop	dx
	pop	ax
	mov	timesAtStart, 1
	ret
; a jump whose target is only known now: when it is in the line, the planning goes on from there
stopJumpAny:
	call	passStepTrap
	mov	si, stopped.rCS
	cmp	si, codeParagraph
	jne	stopLine
	mov	si, stopped.rIP
	cmp	si, codeStart
	jb	stopLine
	cmp	si, codeEnd
	jae	stopLine
	call	findMark
	mov	es, WORD PTR markStart+2
	test	es:[bx], dx
	jne	stayedInside
	mov	si, stopped.rIP
	call	planFrom
stayedInside:
	xor	al, al
	ret
stopCallAny:
	call	passStepTrap
	jmp	SHORT stopLine
; runs the return.  Where it comes back to, a step goes on as a trace
stopReturn:
	mov	holdEntry, 1
	call	runOne
	mov	holdEntry, 0
	cmp	stepWay, HOW_STEP
	jne	stopLine
	mov	stepWay, HOW_TRACE
stopLine:
	push	codeSegment
	push	stopped.rIP
	push	ds
	mov	ax, OFFSET DGROUP:foundStart
	push	ax
	push	ds
	mov	ax, OFFSET DGROUP:foundSize
	push	ax
	call	FAR PTR lookUpLine
	cmp	hitKind, TRAP_CALL_ANY
	jne	report
	mov	bx, ax
	or	bx, dx
	je	showScreen
report:
	push	ax
	push	dx
	call	dropStepTraps
	pop	dx
	pop	ax
	mov	bx, ax
	or	bx, dx
	jne	reported
	call	FAR PTR startStepping
	xor	ax, ax
	xor	dx, dx
reported:
	ret
; memory is touched: the screen is shown when the segment can be the BIOS's data or the video memory
stopDS:
	mov	ax, stopped.rDS
checkSegment:
	push	ax
	mov	di, hitStepTrap
	push	ds
	mov	ds, WORD PTR stepTraps+2
	les	si, [di].trapAt
	call	findCode
	cmp	BYTE PTR es:[si], INT3_CODE
	jne	checkValue
	mov	al, [di].trapByte
	mov	es:[si], al
checkValue:
	pop	ds
	pop	ax
	cmp	ax, BIOS_DATA_END
	jb	showScreen
	cmp	ax, VIDEO_START
	jb	noScreen
	cmp	ax, VIDEO_END
	jb	showScreen
noScreen:
	xor	al, al
	ret
stopDS_ES:
	mov	ax, stopped.rDS
	cmp	ax, VIDEO_START
	jae	checkSegment
	cmp	ax, BIOS_DATA_END
	jb	checkSegment
stopES:
	mov	ax, stopped.rES
	jmp	checkSegment
; the screen is shown once; after that the traps that are only for it are not needed
showScreen:
	cmp	screenShown, 0
	jne	screenDone
	call	FAR PTR startStepping
	mov	screenShown, 1
	mov	cx, stepTrapCount
	push	ds
	lds	si, stepTraps
dropScreenTrap:
	cmp	[si].trapKind, TRAP_INT
	ja	dropNextScreen
	les	di, [si].trapAt
	cmp	BYTE PTR es:[di], INT3_CODE
	jne	dropNextScreen
	mov	al, [si].trapByte
	mov	es:[di], al
dropNextScreen:
	add	si, TRAP_SIZE
	loop	dropScreenTrap
	pop	ds
screenDone:
	xor	al, al
	ret
atStepTrap	ENDP

; like dropStepTraps, for programInterrupted; the traps stay in the table, and overlays are not looked for
clearStepTraps	PROC	NEAR
	mov	cx, stepTrapCount
	jcxz	stepTrapsCleared
	push	ds
	lds	si, stepTraps
clearStepTrap:
	les	di, [si].trapAt
	cmp	BYTE PTR es:[di], INT3_CODE
	jne	clearNextStep
	mov	al, [si].trapByte
	mov	es:[di], al
clearNextStep:
	add	si, TRAP_SIZE
	loop	clearStepTrap
	pop	ds
stepTrapsCleared:
	ret
clearStepTraps	ENDP

; leaveDebugger(int code): the program has ended.  Goes back to the caller of runUntilStop, with file 0 and the exit code as
; line, or file -1 after Ctrl-Break
leaveDebugger	PROC	FAR
	push	bp
	mov	bp, sp
	push	si
	push	di
	mov	dx, [bp+6]	; code
	cli
	mov	ss, ownSS
	mov	sp, ownSP
	sti
	mov	bp, ownBP
	mov	ds, ideData
	push	dx
	call	unhookVectors
	call	exchangeVectors
	call	clearUserTraps
	call	dropStepTraps
	xor	ax, ax
	pop	dx
	xor	dh, dh
	cmp	breakFlags, 0
	je	leaveNow
	mov	dx, ax
	dec	ax
leaveNow:
	jmp	giveResult
leaveDebugger	ENDP

; foundStart and foundSize become the line; its segment the one where the code is
keepLine	PROC	NEAR
	les	ax, DWORD PTR foundStart
	mov	lineStart, ax
	mov	lineStart+2, es
	mov	stubSegment, es
	call	findCode
	jb	lineKept
	mov	lineStart+2, es
lineKept:
	mov	ax, foundSize
	mov	lineSize, ax
	ret
keepLine	ENDP

trapPlace	DD	0

; puts the traps of the user into the program
setUserTraps	PROC	NEAR
	mov	onTrap, 0
	mov	cx, trapCount
	mov	userTrapCount, cx
	jcxz	toUserTrapsSet
	les	bx, trapList
	mov	WORD PTR userTraps, bx
	mov	WORD PTR userTraps+2, es
setUserTrap:
	push	cx
	push	bx
	push	es
	mov	ax, WORD PTR es:[bx].trapAt
	mov	WORD PTR cs:trapPlace, ax
	mov	ax, WORD PTR es:[bx].trapAt+2
	mov	WORD PTR cs:trapPlace+2, ax
	mov	ax, WORD PTR cs:trapPlace
	cmp	ax, stopped.rIP
	jne	setIt
	push	es
	mov	es, WORD PTR cs:trapPlace+2
	call	findCode
	mov	ax, es
	pop	es
	jb	setIt
	cmp	ax, stopped.rCS
	jne	setIt
; the program stands on it
	xor	al, al	; STATE_OFF
	cmp	stepWay, HOW_RUN
	jne	keepState
	cmp	onTrap, 0
	jne	keepState
	pop	es
	pop	bx
	push	bx
	push	es
	mov	onTrap, 1
	lea	ax, [bx].trapByte
	mov	WORD PTR passedByte, ax
	mov	WORD PTR passedByte+2, es
	les	di, cs:trapPlace
	jmp	SHORT isOn
toUserTrapsSet:
	jmp	SHORT userTrapsSet
setIt:
	les	di, cs:trapPlace
	push	es
	call	findCode
	jb	overlayAway
	mov	ah, es:[di]
	mov	BYTE PTR es:[di], INT3_CODE
overlayAway:
	pop	es
isOn:
	mov	al, STATE_ON
	mov	dx, es
keepState:
	pop	es
	pop	bx
	mov	es:[bx].trapKind, al
	mov	es:[bx].trapByte, ah
	pop	cx
	add	bx, TRAP_SIZE
	dec	cx
	je	userTrapsSet
	jmp	setUserTrap
userTrapsSet:
	ret
setUserTraps	ENDP

; takes them out
clearUserTraps	PROC	NEAR
	mov	cx, trapCount
	jcxz	userTrapsCleared
	push	ds
	lds	si, trapList
clearUserTrap:
	cmp	[si].trapKind, STATE_OFF
	je	clearNextUser
	mov	di, WORD PTR [si].trapAt
	mov	es, WORD PTR [si].trapAt+2
	call	findCode
	cmp	BYTE PTR es:[di], INT3_CODE
	jne	clearNextUser
	mov	al, [si].trapByte
	mov	es:[di], al
clearNextUser:
	add	si, TRAP_SIZE
	loop	clearUserTrap
	pop	ds
userTrapsCleared:
	ret
clearUserTraps	ENDP

; the instruction at ES:DI: AX what it means (FLOW_), CX the length with prefixes, ES:DI the target of a direct jump or
; call.  DX counts the prefixes
decode	PROC	NEAR
	xor	dx, dx
	mov	seenPrefix, dx
decodeByte:
	mov	bx, es:[di]
	mov	si, OFFSET DGROUP:opcodes
	mov	cx, OPCODE_COUNT
tryOpcode:
	lodsw
	and	ax, bx
	cmp	ax, [si]
	je	foundOpcode
	add	si, 4
	loop	tryOpcode
	mov	cx, 1
	xor	ax, ax
	ret
foundOpcode:
	mov	cl, [si+2]
	xor	ch, ch
	mov	al, [si+3]
	xor	ah, ah
	and	cl, cl
	jle	notNumber
	add	cx, dx
decoded:
	ret
notNumber:
	je	gotPrefix
	dec	ch
	mov	si, cx
	neg	si
	add	si, OFFSET sizeActions
	jmp	WORD PTR cs:[si]
sizeActions	DW	gotPrefix, shortTarget, nearTarget, farTarget, decoded, decoded, withModrm, withModrmByte
		DW	withValue, withValuePush, withValueMov, withModrmValue, withModrmAlu, withModrmImul
		DW	withModrmLong, stringES, stringDS, stringBoth, floatSegment, withOffset
; bug (seen by running): ES: is tested for twice.  The second should be SS: (36h); an operand with SS: counts as one in DS, so with DS in
; the video memory a step over it shows the screen of the program
gotPrefix:
	mov	al, es:[di]
	inc	di
	inc	dx
	cmp	al, 26h
	je	prefixES
	cmp	al, 2Eh
	je	prefixCS
	cmp	al, 26h
	jne	decodeByte
prefixCS:
	mov	seenPrefix, PREFIX_CS
	jmp	decodeByte
prefixES:
	mov	seenPrefix, FLOW_ES
	jmp	decodeByte
shortTarget:
	mov	bx, ax
	mov	al, es:[di+1]
	cbw
	xchg	bx, ax
	lea	di, [bx+di+2]
	mov	cx, 2
	add	cx, dx
	ret
nearTarget:
	mov	bx, es:[di+1]
	lea	di, [bx+di+3]
	mov	cx, 3
	add	cx, dx
	ret
farTarget:
	les	di, DWORD PTR es:[di+1]
	mov	cx, 5
	add	cx, dx
	ret
; INT 3Ch: a floating point instruction with a segment, whose code is in the byte behind
floatSegment:
	inc	di
	inc	dx
	mov	bl, es:[di+1]
	and	bl, 0F0h
	cmp	bl, 20h
	jne	withModrmLong
	inc	dx
	add	cx, dx
	ret
withModrmLong:
	inc	di
	jmp	SHORT withModrmByte
withModrmImul:
	test	BYTE PTR es:[di], 2
	jne	withModrmByte
	inc	dx
	jmp	SHORT withModrmByte
withModrmAlu:
	test	BYTE PTR es:[di], 2
	jne	withModrmByte
withModrmValue:
	inc	dx
	test	BYTE PTR es:[di], 1
	je	withModrm
withModrmByte:
	inc	dx
; an operand in memory matters, but not with BP, on the stack, nor with an offset alone
withModrm:
	and	ax, ax
	jne	addModrm
	mov	cx, seenPrefix
	and	cx, cx
	jl	addModrm
	mov	bl, es:[di+1]
	cmp	bl, 0C0h
	jae	addModrm
	jcxz	noPrefix
	or	ax, cx
	jmp	SHORT addModrm
noPrefix:
	and	bl, 0C7h
	cmp	bl, 6
	je	addModrm
	and	bl, 7
	cmp	bl, 2
	je	addModrm
	cmp	bl, 3
	je	addModrm
	cmp	bl, 6
	je	addModrm
	or	ax, FLOW_DS
addModrm:
	mov	bl, es:[di+1]
	and	bl, 0C7h
	mov	cx, 2
	cmp	bl, 0C0h
	jae	addPrefixes
	mov	cx, 4
	cmp	bl, 80h
	jae	addPrefixes
	cmp	bl, 6
	je	addPrefixes
	dec	cx
	cmp	bl, 40h
	jae	addPrefixes
	dec	cx
addPrefixes:
	add	cx, dx
	ret
withValue:
	mov	cx, 2
	test	BYTE PTR es:[di], 1
	je	valueDone
	inc	cx
valueDone:
	ret
withValuePush:
	mov	cx, 2
	test	BYTE PTR es:[di], 2
	jne	pushDone
	inc	cx
pushDone:
	ret
withValueMov:
	mov	cx, 2
	test	BYTE PTR es:[di], 8
	je	movDone
	inc	cx
movDone:
	ret
stringES:
	mov	ax, FLOW_ES
	mov	cx, dx
	inc	cx
	ret
stringDS:
	mov	cx, 1
	jmp	SHORT bySegment
withOffset:
	mov	cx, 3
bySegment:
	mov	ax, seenPrefix
	cmp	ax, FLOW_ES
	je	stringES
	inc	ax
	je	bySegmentEnd
	mov	ax, FLOW_DS
bySegmentEnd:
	add	cx, dx	; with CS: AX is 0 now
	ret
stringBoth:
	mov	ax, seenPrefix
	cmp	ax, FLOW_ES
	je	stringES
	inc	ax
	je	stringES
	mov	ax, FLOW_DS_ES
	mov	cx, dx
	inc	cx
	ret
decode	ENDP

; runs one instruction of the program, or an INT of the floating point emulator with the code behind it
runOne	PROC	NEAR
	les	di, DWORD PTR stopped.rIP
	cmp	BYTE PTR es:[di], INT_CODE
	je	isInterrupt
runTraced:
	call	hookTrace
	call	traceOne
	call	unhookTrace
	ret
isInterrupt:
	cmp	BYTE PTR es:[di+1], FIRST_FLOAT
	jb	runTraced
	cmp	BYTE PTR es:[di+1], LAST_FLOAT
	ja	runTraced
	call	decode
	les	di, DWORD PTR stopped.rIP
	add	di, cx
	push	WORD PTR es:[di]
	push	es
	push	di
	mov	BYTE PTR es:[di], INT3_CODE
	call	FAR PTR startStepping
	call	enterProgram
	call	FAR PTR switchToProgram
	call	leaveProgram
	pop	di
	pop	es
	pop	ax
	mov	es:[di], al
	ret
runOne	ENDP

; runs one instruction with the trace flag.  Those that would lose the flag or show it are done here instead.  It also goes
; on through an overlay's stub, to the code itself
traceOne	PROC	NEAR
	les	di, DWORD PTR stopped.rIP
	mov	al, es:[di]
	cmp	al, INT3_CODE
	je	passOwnInt3
	cmp	al, IRET_CODE
	je	doIret
	cmp	al, PUSHF_CODE
	je	doPushf
	cmp	al, POPF_CODE
	je	doPopf
	cmp	al, INT_CODE
	je	toInterrupt
	or	stopped.rFlags, TRACE_FLAG
	push	expected
	mov	expected, EXPECT_TRACE
	call	FAR PTR switchToProgram
	pop	expected
	inc	stopped.rIP	; the handler has taken one off, which is right for INT 3
	jmp	afterOne
toInterrupt:
	jmp	SHORT doInterrupt
passOwnInt3:
	inc	stopped.rIP
	ret
doIret:
	mov	es, stopped.rSS
	mov	bx, stopped.rSP
	mov	ax, es:[bx]
	mov	cx, es:[bx+2]
	mov	dx, es:[bx+4]
	mov	stopped.rIP, ax
	mov	stopped.rCS, cx
	mov	stopped.rFlags, dx
	add	stopped.rSP, 6
	jmp	SHORT afterOne
doPushf:
	sub	stopped.rSP, 2
	mov	bx, stopped.rSP
	mov	es, stopped.rSS
	mov	ax, stopped.rFlags
	mov	es:[bx], ax
	inc	stopped.rIP
	ret
doPopf:
	mov	bx, stopped.rSP
	mov	es, stopped.rSS
	mov	ax, es:[bx]
	and	ax, NOT TRACE_FLAG
	mov	stopped.rFlags, ax
	add	stopped.rSP, 2
	inc	stopped.rIP
	ret
doInterrupt:
	mov	bl, es:[di+1]
	xor	bh, bh
	shl	bx, 1
	shl	bx, 1
	add	stopped.rIP, 2
	sub	stopped.rSP, 6
	mov	di, stopped.rSP
	mov	es, stopped.rSS
	mov	ax, stopped.rIP
	stosw
	mov	ax, stopped.rCS
	stosw
	mov	ax, stopped.rFlags
	stosw
	push	ds
	add	bx, OFFSET DGROUP:programVectors
	test	breakFlags, BREAK_END
	je	haveVector
	xor	ax, ax
	mov	ds, ax
	sub	bx, OFFSET DGROUP:programVectors
haveVector:
	mov	ax, [bx]
	mov	dx, [bx+2]
	pop	ds
	mov	stopped.rIP, ax
	mov	stopped.rCS, dx
afterOne:
	les	di, DWORD PTR stopped.rIP
	cmp	WORD PTR es:[0], INT_3F
	je	inStub
	push	es
	call	FAR PTR mapOverlay
	mov	codeSegment, ax
	ret
inStub:
	test	breakFlags, BREAK_END
	jne	oneDone
	cmp	WORD PTR es:[di], INT_3F
	je	loadOverlay
	cmp	BYTE PTR es:[di], FAR_JUMP_CODE
	jne	oneDone
	mov	codeSegment, es
	les	ax, DWORD PTR es:[di+1]
	mov	stopped.rIP, ax
	mov	stopped.rCS, es
	ret
; the overlay manager must load it.  overlayHook puts an INT 3 at the entry when holdEntry is set
loadOverlay:
	call	unhookTrace
	call	enterProgram
	call	FAR PTR switchToProgram
	call	leaveProgram
	call	hookTrace
	cmp	entryByte, 0FFFFh
	je	oneDone
	les	di, entryAt
	cmp	BYTE PTR es:[di], INT3_CODE
	jne	oneDone
	mov	al, BYTE PTR entryByte
	stosb
oneDone:
	ret
traceOne	ENDP

; before switchToProgram: DOS's current prefix and the vectors become the program's
enterProgram	PROC	NEAR
	mov	ah, DOS_GET_PSP
	int	21h
	mov	idePsp, bx
	mov	es, bx
	mov	ax, ideDosStack
	mov	es:[PSP_STACK], ax
	mov	ax, ideDosStack+2
	mov	es:[PSP_STACK+2], ax
	mov	bx, programPsp
	mov	ah, DOS_SET_PSP
	int	21h
	cli
	call	exchangeVectors
	call	hookVectors
	mov	expected, EXPECT_INT3
	ret
enterProgram	ENDP

; and the IDE's again
leaveProgram	PROC	NEAR
	call	unhookVectors
	call	exchangeVectors
	mov	expected, EXPECT_NONE
	sti
	mov	ah, DOS_GET_PSP
	int	21h
	mov	programPsp, bx
	mov	bx, idePsp
	mov	ah, DOS_SET_PSP
	int	21h
	ret
leaveProgram	ENDP

; the interrupt vectors in memory change places with programVectors, by way of the stack.  Interrupts are off
exchangeVectors	PROC	NEAR
	mov	dx, ds
	xor	ax, ax
	mov	bx, sp
	sub	sp, VECTOR_WORDS * 2 + 1
	and	sp, 0FFFEh
	mov	ds, ax
	mov	si, ax
	push	ss
	pop	es
	mov	di, sp
	mov	cx, VECTOR_WORDS
	rep	movsw
	nop
	mov	ds, dx
	mov	si, OFFSET DGROUP:programVectors
	mov	es, ax
	mov	di, ax
	mov	cx, VECTOR_WORDS
	rep	movsw
	mov	si, sp
	push	ss
	pop	ds
	mov	di, OFFSET DGROUP:programVectors
	mov	es, dx
	mov	cx, VECTOR_WORDS
	rep	movsw
	mov	es, dx
	mov	ds, dx
	mov	sp, bx
	ret
exchangeVectors	ENDP

; puts the handlers of TRAPINTS.ASM into the vectors that they watch
hookVectors	PROC	NEAR
	push	ds
	mov	ax, SEG watchedVectors
	mov	ds, ax
	xor	ax, ax
	mov	es, ax
	mov	si, OFFSET watchedVectors
	mov	cx, WATCHED_VECTORS
hookVector:
	lodsw
	mov	di, ax
	mov	ax, es:[di]
	mov	[si], ax
	mov	ax, es:[di+2]
	mov	[si+2], ax
	add	si, 4
	movsw
	mov	ax, SEG watchedVectors
	stosw
	loop	hookVector
	pop	ds
	ret
hookVectors	ENDP

; takes them out again.  A vector that has been changed to something above the program's prefix stays
unhookVectors	PROC	NEAR
	mov	bx, programPsp
	push	ds
	mov	dx, SEG watchedVectors
	mov	ds, dx
	xor	ax, ax
	mov	es, ax
	mov	si, OFFSET watchedVectors
	mov	cx, WATCHED_VECTORS
unhookVector:
	lodsw
	mov	di, ax
	cmp	dx, es:[di+2]
	jne	changedVector
	mov	ax, [si+4]
	cmp	ax, es:[di]
	jne	changedVector
putVector:
	movsw
	movsw
	inc	si
	inc	si
	loop	unhookVector
	pop	ds
	ret
changedVector:
	cmp	es:[di+2], bx
	jb	putVector
	mov	ds, dx
	add	si, 6
	loop	unhookVector
	pop	ds
	ret
unhookVectors	ENDP

; loads the program's registers and goes on there.  A handler of TRAPINTS.ASM comes back to the caller
switchToProgram	PROC	FAR
	cli
	mov	handlerSP, sp
	mov	handlerSS, ss
	mov	handlerBP, bp
	mov	bx, OFFSET DGROUP:stopped
	mov	ax, [bx].rAX
	mov	cx, [bx].rCX
	mov	dx, [bx].rDX
	mov	si, [bx].rSI
	mov	di, [bx].rDI
	mov	bp, [bx].rBP
	mov	es, [bx].rES
	mov	ss, [bx].rSS
	mov	sp, [bx].rSP
	push	[bx].rFlags
	push	[bx].rCS
	push	[bx].rIP
	mov	bx, [bx].rBX
	mov	ds, stopped.rDS
	iret
switchToProgram	ENDP

; Ctrl-Break: TRAPINTS.ASM jumps here, with the interrupt's frame, DS and BX of the program on the stack.  Goes on
; instruction by instruction to the next start of a line, and ends runUntilStop with the file negative
programInterrupted	PROC	FAR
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
	mov	ss, ownSS
	mov	sp, ownSP
	sti
	mov	bp, ownBP
	test	breakFlags, BREAK_END
	jne	breakAgain
	mov	breakFlags, BREAK_END OR BREAK_SEEN
	sti
	call	clearUserTraps
	call	clearStepTraps
	mov	lineFound, 1
	mov	lineFound+2, 0
findModule:
	push	stopped.rCS
	call	FAR PTR mapOverlay
	mov	stubSegment, ax
	push	ax
	call	FAR PTR hasLines
	or	ax, ax
	jne	runToLine
	mov	ax, stopped.rCS
runToModule:
	push	ax
	call	traceAfterBreak
	pop	ax
	jne	breakAgain
	cmp	ax, stopped.rCS
	je	runToModule
	jmp	findModule
runToLine:
	push	stubSegment
	push	stopped.rIP
	push	ds
	mov	ax, OFFSET DGROUP:foundStart
	push	ax
	push	ds
	mov	ax, OFFSET DGROUP:foundSize
	push	ax
	call	FAR PTR lookUpLine
	mov	bx, ax
	or	bx, dx
	jne	gotLine
notAtStart:
	mov	ax, stopped.rCS
	push	ax
	call	traceAfterBreak
	pop	ax
	jne	breakAgain
	cmp	ax, stopped.rCS
	je	runToLine
	jmp	findModule
breakAgain:
	neg	lineFound+2
	mov	breakFlags, 0
	jmp	SHORT interrupted
gotLine:
	mov	lineFound, ax
	mov	lineFound+2, dx
	mov	ax, foundStart
	cmp	ax, stopped.rIP
	jne	notAtStart
	mov	ax, foundStart+2
	cmp	ax, stopped.rCS
	jne	notAtStart
interrupted:
	mov	ah, DOS_GET_PSP
	int	21h
	mov	programPsp, bx
	mov	bx, idePsp
	mov	ah, DOS_SET_PSP
	int	21h
	call	unhookVectors
	call	exchangeVectors
	sti
	neg	lineFound
	jmp	giveLine
programInterrupted	ENDP

; one instruction after Ctrl-Break; DOS and the BIOS run whole.  Zero flag clear: Ctrl-Break was pressed again
traceAfterBreak	PROC	NEAR
	mov	di, stopped.rIP
	mov	es, stopped.rCS
	cmp	WORD PTR es:[di], INT_21
	je	systemCall
	cmp	WORD PTR es:[di], INT_13
	je	systemCall
	cmp	WORD PTR es:[di], INT_10
	je	systemCall
	push	expected
	mov	expected, EXPECT_TRACE
	call	traceOne
	pop	expected
; bug (read, not run): keyboardHandler is in the segment of TRAPINTS.ASM, not in this one, so inKeyboard never does its work
	cmp	stopped.rIP, OFFSET keyboardHandler
	je	inKeyboard
pressedAgain:
	test	breakFlags, BREAK_PRESSED
	ret
inKeyboard:
	mov	bx, cs
	cmp	bx, stopped.rCS
	jne	pressedAgain
	push	expected
	mov	expected, EXPECT_TRACE
	call	switchToProgram
	pop	expected
	jmp	pressedAgain
systemCall:
	mov	inSystem, 1
	inc	di
	inc	di
	mov	al, es:[di]
	mov	BYTE PTR es:[di], INT3_CODE
	push	ax
notBehind:
	push	es	; again when it has stopped somewhere else
	push	di
	push	expected
	mov	expected, EXPECT_INT3
	call	switchToProgram
	pop	expected
	pop	di
	pop	es
	mov	dx, es
	cmp	dx, stopped.rCS
	jne	notBehind
	cmp	di, stopped.rIP
	jne	notBehind
	pop	ax
	mov	es:[di], al
	mov	inSystem, 0
	test	breakFlags, BREAK_PRESSED
	ret
traceAfterBreak	ENDP

; for traceOne: only INT 1 leads to TRAPINTS.ASM; the other vectors are the IDE's
hookTrace	PROC	NEAR
	mov	si, 1 * 4
	mov	di, OFFSET watchedVectors + WATCH_OLD
	mov	ax, OFFSET traceHandler
	push	ds
	xor	bx, bx
	mov	ds, bx
	mov	dx, SEG watchedVectors
	mov	es, dx
	movsw
	movsw
	pop	ds
	mov	es, bx
	lea	di, [si-4]
	cli
	stosw
	mov	ax, SEG watchedVectors
	stosw
	sti
	push	ds
	pop	es
	ret
hookTrace	ENDP

; and back
unhookTrace	PROC	NEAR
	mov	di, 1 * 4
	mov	si, OFFSET watchedVectors + WATCH_OLD
	mov	ax, OFFSET traceHandler
	push	ds
	xor	bx, bx
	mov	es, bx
	cmp	ax, es:[di]
	jne	traceUnhooked
	mov	ax, SEG watchedVectors
	mov	ds, ax
	cli
	movsw
	movsw
	sti
traceUnhooked:
	pop	ds
	push	ds
	pop	es
	ret
unhookTrace	ENDP

ifdef	BCX
ANSWER_REQUESTS	=	1
endif
endif				; BC30

ifdef	BC30
ANSWER_REQUESTS	=	1
endif
ifdef	ANSWER_REQUESTS
; the loader's requests. Each works with the frame of runUntilStop
; a line of the source for DX:AX: AX and DX are the file and the line, DI:SI its start and CX its size
lineForServer	PROC	NEAR
	push	bp
	mov	bp, ownBP
	mov	ownInServerVar, 1
	push	dx
	push	ax
	push	ds
	mov	ax, OFFSET DGROUP:askedStart
	push	ax
	push	ds
	mov	ax, OFFSET DGROUP:askedSize
	push	ax
	call	FAR PTR lookUpLine
	mov	cx, askedSize
	mov	si, askedStart+2
	mov	di, askedStart
	mov	ownInServerVar, 0
	pop	bp
	ret
lineForServer	ENDP

showForServer	PROC	NEAR
	push	bp
	mov	bp, ownBP
	call	FAR PTR startStepping
	pop	bp
	ret
showForServer	ENDP

; has the module of the function at segment AX lines?
hasLinesForServer	PROC	NEAR
	push	bp
	mov	bp, ownBP
	push	ax
	call	FAR PTR hasLines
	pop	bp
	ret
hasLinesForServer	ENDP

; is the trap DX:AX one to stop at?
breakForServer	PROC	NEAR
	push	bp
	mov	bp, ownBP
	push	dx
	push	ax
	call	FAR PTR mustBreakHere
	pop	bp
	ret
breakForServer	ENDP

; the program has ended
endForServer	PROC	NEAR
	push	bp
	mov	bp, ownBP
	call	FAR PTR forgetProgram
	pop	bp
	ret
endForServer	ENDP
endif

RUNDEBUG_TEXT	ENDS
	END
