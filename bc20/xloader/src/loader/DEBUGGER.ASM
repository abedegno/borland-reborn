; /* in 3.0: 8 at 007A, with tables in the code */
; /* opts in 3.0: /mu */
; DEBUGGER.ASM: runs the real-mode program that is being debugged, until a breakpoint, the next source line, its end or
; Ctrl-Break.
;
; The protected-mode IDE cannot do this itself: the program runs in real mode, and so must the code that starts, steps and stops it.
; BCX.OVY asks for it with server function 1000h (serveRun).  This is the IDE's own debugger: the real-mode BC.EXE has nearly the
; same code in ../../../bc/src/debugger/RUNDEBUG.ASM, and the names here are that file's.  What only the IDE knows (the symbols, the
; conditions of the breakpoints, the screen) the loader asks it for: askForLine and the functions after it, at the end of this file.
; TLINKX.EXE and BCCX.EXE have the module too, and their programs do not use it.
;
; 3.0 has no loader: BC.EXE has this code in a segment of its own, which the DOS extender runs in real mode, and it has the interrupt
; handlers of HOOKS.ASM too.  RUNDEBUG.ASM calls runUntilStop through serveDebugger.  To ask the IDE something, the code calls askedAt,
; an address in real mode that the extender has made for a function in protected mode.  When the whole IDE runs in real mode
; (taskIsProtected is 0) it calls the IDE's functions itself.
;
; runUntilStop() gets the user's breakpoints as a list of traps.  For a step it finds the source line where the
; program stands and follows the line's machine code, every branch of it, without running anything (planLine).
; Wherever control can leave the line, and where an instruction needs help, it adds a trap of its own, a "step
; trap", with one of the TRAP_ kinds below.  Each trap is an INT 3 in the program.  Then the program runs at full
; speed until it comes to one.
;
; The IDE does not show the program's screen for every step.  Before a CALL, an INT, or an instruction that may touch
; the video memory or the BIOS's data, a trap stops the program, and askForScreen asks the IDE to show the screen.
;
; While the program runs, it has its own interrupt vectors (programVectors), its own prefix in DOS, and some
; vectors lead to HOOKS.ASM, which stops the program.
;
; An overlay of the program that is not in memory has no code to put an INT 3 in.  Addresses in overlays are kept with the
; segment of the overlay's stub, which starts with INT 3Fh and has at 10h the paragraph where the code is now, or 0.  When
; the overlay manager loads one, overlayHook in HOOKS.ASM puts the traps in.
	.286p
	LOCALS
	INCLUDE	LOADER.INC

DOS_SET_PSP	EQU	50h
DOS_GET_PSP	EQU	51h
PSP_STACK	EQU	2Eh		; in the program segment prefix: the stack at the last call of DOS

INT_CODE	EQU	0CDh
IRET_CODE	EQU	0CFh
PUSHF_CODE	EQU	9Ch
POPF_CODE	EQU	9Dh
FAR_JUMP_CODE	EQU	0EAh
INT_10		EQU	10CDh		; INT 10h as a word
INT_13		EQU	13CDh
INT_21		EQU	21CDh
FIRST_FLOAT	EQU	34h		; the interrupts of the floating point emulator; the instruction goes on behind them
LAST_FLOAT	EQU	3Eh

BIOS_DATA_END	EQU	50h		; segments
VIDEO_START	EQU	0A000h
VIDEO_END	EQU	0C000h

; the requests that the loader makes of the task, in BX
ASK_LINE	EQU	1
ASK_SCREEN	EQU	2
ASK_HAS_LINES	EQU	3
ASK_BREAK	EQU	4
TELL_END	EQU	5
REQUEST_WORDS	EQU	(SIZE requestRegisters) / 2

; the way to step
HOW_TRACE	EQU	0		; one line, into functions that have lines
HOW_STEP	EQU	1		; one line, over functions
HOW_RUN		EQU	2

; trapKind is STATE_ in the user's traps, TRAP_ in the step traps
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
NO_LINE		EQU	0FFFFh

ifdef	BC30
	PUBLIC	trapList, askRegisters, askedAt, taskIsProtected, noSymbols, prefixKnown, taskData, valueRoom
	PUBLIC	serverSP, serverSS, serverAX, serverStack
else
	PUBLIC	served, askedAt, keptStack, keptSP, keptBP, keptWords, serverBP, serverSP, servedTask, taskState
	PUBLIC	loaderEnvironment, taskRegisters, taskRegistersAt, pspBefore, programState, sendRegisters
endif
	PUBLIC	loaderPsp, stopped, registersCopy, programRegisters, taskData
	PUBLIC	debuggeePsp, loadWords, programStack, programStart, loaderSP, loaderSS, loaderDosStack, programPath, loadStack
	PUBLIC	programFunctions
	PUBLIC	hasSymbols, programPsp, programVectors, entryByte, entryAt, holdEntry, userTrapCount, userTraps, codeSegment
	PUBLIC	serverData, inSystem, expected, inExec, breakFlags, lineFound, stubSegment, parentDosStack, stepTraps
	PUBLIC	stepTrapCount, handlerSP, handlerSS, handlerBP
	PUBLIC	leaveDebugger, tellEnd, programInterrupted, serveDebugger

ifdef	BC30
	EXTRN	STARTSTEPPING:FAR, HASLINES:FAR, MUSTBREAKHERE:FAR, FORGETPROGRAM:FAR	; the IDE's
	PUBLIC	watchedVectors, prepareVectors, overlayHook, traceHandler, keyboardHandler
	PUBLIC	_debugVersion, _taskVersionAt
HOOKS_TEXT	EQU	<DEBUGGER_TEXT>
else
	EXTRN	askTask:FAR			; SERVER.ASM
	EXTRN	_KERNEL_READ_LINEAR:FAR, _KERNEL_WRITE_LINEAR:FAR	; KERNEL.ASM
	EXTRN	watchedVectors:FAR, traceHandler:FAR, keyboardHandler:FAR	; HOOKS.ASM
endif
	EXTRN	serveInit:NEAR, serveLoad:NEAR, serveAttach:NEAR, serveStart:NEAR	; PROGRAM.ASM
	EXTRN	serveEnd:NEAR, serveOverlayHook:NEAR, serveCall:NEAR

ifndef	BC30
; the user's traps, copied from the task: room for 181
TRAP_LIST_BYTES	EQU	440h
TRAP_LIST	SEGMENT PARA PUBLIC 'CODE'
trapList	DB	TRAP_LIST_BYTES DUP (0)
TRAP_LIST	ENDS
endif

; the data of the loader's server: DS while a server function works.  Most are the debugger's, the rest SERVER.ASM's and
; PROGRAM.ASM's
ifdef	BC30
SERVER_DATA	SEGMENT WORD PUBLIC 'FAR_DATA'
else
SERVER_DATA	SEGMENT BYTE PUBLIC 'CODE'
ifdef	BCCX
		DB	0			; from here on the addresses are even in all three programs
endif
serverBP	DW	0			; the stack of main in serveTask, where askTask goes back to
serverSP	DW	0
servedTask	DW	0			; MAIN.C's task,
taskState	DW	0			; and the selector of its state (MAIN.C's tss_sel)
loaderPsp	DW	0			; C0's _psp
loaderEnvironment DW	0			; and _envseg
served		requestRegisters <>		; the function that the task has asked for
; askTask keeps here what the server function has on the stack.  The bytes behind `asked`,
; which nothing uses, make it 3CEh bytes in all three programs
ifdef	BCX
KEPT_BYTES	EQU	3C2h
endif
ifdef	BCCX
KEPT_BYTES	EQU	3C0h
endif
ifdef	TLINKX
KEPT_BYTES	EQU	3BCh
endif
keptStack	DB	KEPT_BYTES DUP (0)
asked		requestRegisters <>		; a request of the loader's
		DB	3CEh - KEPT_BYTES DUP (0)
keptSP		DW	0
keptBP		DW	0
keptWords	DW	0
askedAt		DD	0			; the registers of the request
endif

MARK_BYTES	EQU	100h
STEP_TABLE_SIZE	EQU	100h
marks		DB	MARK_BYTES DUP (0)	; a bit for each byte of the line's code: planLine has been there
stepTrapTable	DB	STEP_TABLE_SIZE DUP (0)	; the step traps from below; from above the jumps still to be followed
ifdef	BC30
		DW	730h			; not used
endif
stopped		registers <>
programRegisters DD	stopped
hasSymbols	DW	0			; 0: the program only runs.  Always 1 here, see noSymbols
ifndef	BC30
registersCopy	registers <>			; room for the registers once more: serveInit gives the task its address
endif
programPsp	DW	0			; DOS's current prefix while the program runs
ownPsp		DW	0			; and the one before
programVectors	DW	VECTOR_WORDS DUP (0)	; the interrupt vectors of the program; the loader's while it runs

; an overlay that is loaded during a single step; overlayHook sets the first two
entryByte	DW	0			; what was at entryAt, or FFFFh
entryAt		DD	0
holdEntry	DW	0			; 1: put an INT 3 where the overlay is entered

userTrapCount	DW	0
userTraps	DD	0
codeSegment	DW	0			; of the last stop, for askForLine
serverData	DW	SERVER_DATA
inSystem	DW	0			; not 0: the program is in DOS or the BIOS
expected	DW	EXPECT_NONE
inExec		DB	0
breakFlags	DB	0

lineFound	DW	0, 0			; file and line, from askForLine
lineStart	DW	0, 0			; its code, with the paragraph where it is
lineSize	DW	0
lineEnd		DW	0
		DW	3 DUP (0)		; not used
onTrap		DW	0			; 1: the program stands on a trap of the user that must be passed first
passedByte	DD	0			; to trapByte of that trap
foundStart	DW	0, 0			; from askForLine
foundSize	DW	0
ownBP		DW	0			; of runUntilStop
ownSP		DW	0
ownSS		DW	0
stubSegment	DW	0			; of the code of the line; FFFFh at the beginning
parentDosStack	DW	0, 0			; PSP_STACK of the program's parent when the program was loaded
		DW	2 DUP (0)		; not used
startedAt	DW	0, 0			; where the program went on
trapNumber	DW	0			; of the user's trap that stopped it, from 1
hitUserTrap	DW	0
ifdef	BC30
TRAP_LIST_BYTES	EQU	400h
trapList	DB	TRAP_LIST_BYTES DUP (0)	; the user's traps, copied by RUNDEBUG.ASM: room for 170
handlerSP	DW	0			; the stack for the handlers of INT 1 and INT 3
handlerSS	DW	0
handlerBP	DW	0
hasOverlayMap	DB	0
overlayMap	DD	0			; the IDE's function for mapOverlay, from serveHook
debugFunctions	DW	serveRun, serveHook	; server functions 1000h and 1001h
askRegisters	DB	32h DUP (0)		; what the extender writes when the IDE is asked something: the registers
askedAt		DD	0			; the address to call for that, in real mode
taskIsProtected	DB	0			; the IDE runs in protected mode
registersCopy	registers <>			; serveInit gives its address
noSymbols	DB	0			; 1: the program has no debugging information
else
debugFunctions	DW	serveRun, serveHook	; server functions 1000h and 1001h
noSymbols	DB	0			; 1 would mean that the program has no debugging information; never set here
hasOverlayMap	DB	0
overlayMap	DD	0			; the task's function for mapOverlay, from serveHook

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
	opcode	0FFh, 0C6h, 0Fh, 80h, 1, 0	; 0F80h to 0F88h or so; it is not clear which are meant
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
ifndef	BC30
; the stack of whoever let the program go on, for the handlers of INT 1 and INT 3
handlerSP	DW	0
handlerSS	DW	0
handlerBP	DW	0
endif

; PROGRAM.ASM's
ifdef	BC30
		DB	0
endif
debuggeePsp	DW	0			; the prefix of the loaded program, or 0
; the parameter block of DOS_LOAD
loadWords	DW	7 DUP (0)		; environment; tail; first and second file control block
programStack	DW	0, 0			; from here on DOS fills it in
programStart	DD	0
loaderSP	DW	0			; the loader's stack, while the program has the machine
loaderSS	DW	0
loaderDosStack	DW	0, 0			; from the loader's prefix
programFunctions DW	serveInit, serveLoad, serveAttach, serveStart, serveEnd, serveOverlayHook, serveCall	; 1100h to 1106h
programPath	DB	180h DUP (0)		; the stack of the load grows down into its end
loadStack	LABEL	WORD
ifdef	BC30
loaderPsp	DW	0			; the prefix of the IDE
prefixKnown	DB	0			; loaderPsp has been asked for
taskData	DB	8 DUP (0)		; two far pointers of the IDE's, not used here
valueRoom	DB	20h DUP (0)		; room for a value of the IDE, which the program can reach; serveInit gives the address
serverSS	DW	0			; the stack of the caller, while a server function works,
serverSP	DW	0
serverAX	DW	0			; and his AX
		DB	401h DUP (0)
serverStack	LABEL	WORD			; the server functions' own
else
taskRegisters	DD	0			; where the task wants the registers of the program
programState	DW	0			; PROGRAM_LOADED or PROGRAM_ENDED
pspBefore	DW	0			; DOS's prefix before the load; nothing reads it
taskData	DD	0			; for serveInit: a pointer to the task's own flag, not used here,
taskRegistersAt	DD	0			; and one to its registers
endif
SERVER_DATA	ENDS

DEBUGGER_TEXT	SEGMENT	PARA PUBLIC 'CODE'
	ASSUME	CS:DEBUGGER_TEXT, DS:SERVER_DATA

ifdef	BC30
	INCLUDE	HOOKDATA.INC

; server functions 1000h and 1001h in BX
serveDebugger:
	push	ax
	mov	ax, SERVER_DATA
	mov	ds, ax
	pop	ax
	mov	serverSS, ss
	mov	serverSP, sp
	mov	serverAX, ax
	cli
	mov	ax, ds
	mov	ss, ax
	mov	sp, offset serverStack
	sti
	mov	ax, serverAX
	sub	bx, 1000h
	shl	bx, 1
	call	debugFunctions[bx]
	cli
	mov	ss, serverSS
	mov	sp, serverSP
	sti
	retf

; asks the IDE something: BX the request
askTask:
	call	askedAt
	retf

; function 1000h: AX the way to step, CX how many traps there are in trapList.  AX and DX are the file and line where the program has
; stopped, CX the number of the trap
serveRun:
	push	cx
	mov	bx, SERVER_DATA
	push	bx
	mov	bx, offset trapList
	push	bx
	push	ax
	CALL_FAR	runUntilStop
	ret

; function 1001h: DX:AX and CL, overlayMap and hasOverlayMap
serveHook:
	mov	word ptr overlayMap, ax
	mov	word ptr overlayMap+2, dx
	mov	hasOverlayMap, cl
	ret

else
; server functions 1000h and 1001h; BX counts from the first one
serveDebugger:
	shl	bx, 1
	call	debugFunctions[bx]
	retf

; copies `stopped` to the place in the task that serveInit was given
sendRegisters:
	mov	ax, SERVER_DATA
	push	ax
	mov	ax, offset stopped
	push	ax
	mov	ax, size registers
	push	ax
	xor	ax, ax
	push	ax
	push	word ptr taskRegisters
	push	word ptr taskRegisters+2
	push	servedTask
	call	far ptr _KERNEL_WRITE_LINEAR
	add	sp, 0Eh
	retf

; function 1000h: AX the way to step, ES:DI the user's traps, CX how many.  AX and DX are the file and line where the program has
; stopped, CX the number of the trap.  BX is 0; it is the number of a request when the loader asks something meanwhile
serveRun:
	mov	si, offset served
	push	ds
	pop	es
	mov	di, offset asked
	mov	cx, REQUEST_WORDS
	rep	movsw
	mov	si, offset served
	mov	ax, TRAP_LIST
	push	ax
	mov	ax, offset trapList
	push	ax
	mov	ax, TRAP_SIZE
	mul	[si].qCX
	push	ax
	xor	ax, ax
	push	ax
	push	[si].qDI
	push	[si].qES
	push	servedTask
	call	far ptr _KERNEL_READ_LINEAR
	add	sp, 0Eh
	mov	si, offset served
	push	[si].qCX
	mov	ax, TRAP_LIST
	push	ax
	mov	ax, offset trapList
	push	ax
	push	[si].qAX
	call	far ptr runUntilStop
	mov	served.qAX, ax
	mov	served.qBX, 0
	mov	served.qCX, cx
	mov	served.qDX, dx
	call	far ptr sendRegisters
	ret

; function 1001h: DX:AX is the function that mapOverlay calls, CL 1 when there is one
serveHook:
	mov	ax, served.qAX
	mov	word ptr overlayMap, ax
	mov	ax, served.qDX
	mov	word ptr overlayMap+2, ax
	mov	ax, served.qCX
	mov	hasOverlayMap, al
	ret

endif

; the arguments of runUntilStop; the functions that it calls leave BP alone and use them too
stepWay		EQU	<word ptr [bp+6]>	; HOW_
trapsAt		EQU	<dword ptr [bp+8]>
trapCount	EQU	<word ptr [bp+0Ch]>

; runUntilStop(int count, struct trap far *traps, int how): pascal.
; The program goes on where it is stopped.  Gives the file and line where it stops; file 0 with line -1 when the line has too
; much code for the plan, file 0 with the exit code when the program has ended, a file below 0 after Ctrl-Break.
; CX is the number of the trap that stopped it, from 1, or 0 for a step.
runUntilStop:
	push	bp
	mov	bp, sp
	push	si
	push	di
	cld
ifndef	BC30
	mov	ax, serverData
	mov	ds, ax
	mov	es, ax
endif
	mov	ownSS, ss	; leaveDebugger and programInterrupted come back to this stack
	mov	ownSP, sp
	mov	ownBP, bp
ifdef	BC30
	mov	ax, 1
	sub	al, noSymbols
else
	mov	bx, SERVER_DATA
	mov	es, bx
	xor	ax, ax
	inc	ax
	sub	al, byte ptr es:noSymbols
endif
	mov	hasSymbols, ax
	mov	dx, ax
	or	ax, ax
	je	@@haveLine
	mov	ax, stubSegment	; code in an overlay: the symbols want the segment of the stub
	cmp	ax, 0FFFFh
	jne	@@haveSegment
	mov	ax, stopped.rCS
@@haveSegment:
	push	ax
	push	stopped.rIP
	push	ds
	mov	ax, offset foundStart
	push	ax
	push	ds
	mov	ax, offset foundSize
	push	ax
	CALL_ASKER	askForLine
@@haveLine:
	mov	lineFound, ax
	mov	lineFound+2, dx
	or	ax, dx
	jne	@@stepLine
	call	setUserTraps
; no line here: runs, also when a step is wanted
	mov	stepWay, HOW_RUN
	cmp	hasSymbols, 0
	je	@@startNow
@@screenAndStart:
	CALL_ASKER	askForScreen
@@startNow:
ifdef	BC30
	jmp	short @@start
else
	jmp	@@start
endif
@@stepLine:
	call	keepLine
	call	setUserTraps
; the program is in a line, at its beginning or inside
@@planNext:
	mov	ax, ds
	mov	es, ax
	mov	di, offset marks
	mov	cx, MARK_BYTES
	mov	ax, ds
	mov	bx, offset stepTrapTable
	mov	dx, STEP_TABLE_SIZE
	call	clearPlan
	cmp	stepWay, HOW_RUN
	je	@@screenAndStart
	mov	ax, lineStart
	add	ax, lineSize
	mov	lineEnd, ax
	les	bx, dword ptr lineStart
	mov	dx, stubSegment
	mov	cx, lineSize
	mov	si, stopped.rIP
	mov	ax, stepWay
	call	planLine
	jae	@@planDone

; the tables are full (addStepTrap): file 0, line -1
noStep	label	near
	call	clearUserTraps
	mov	sp, ownSP
	mov	bp, ownBP
	xor	ax, ax
	mov	dx, NO_LINE
	jmp	giveResult
@@planDone:
	mov	di, lineEnd
	mov	es, stubSegment
	mov	al, TRAP_LINE
ifndef	BC30
	nop
endif
	call	addStepTrap
@@start:
	cmp	onTrap, 0
	je	@@goOn
	les	di, dword ptr lineStart
	cmp	byte ptr es:[di], INT3_CODE
	je	@@goOn
	call	runOne
	call	putBackTrap
@@goOn:
	mov	inSystem, 0
	mov	breakFlags, 0
	mov	inExec, 0
	mov	ax, stopped.rIP
	mov	startedAt, ax
	mov	ax, stopped.rCS
	mov	startedAt+2, ax
@@goOnInCondition:
	mov	trapNumber, 0
	call	enterProgram
	CALL_FAR	switchToProgram
	call	leaveProgram
; the program has stopped. At a trap of the user?
	mov	ax, stopped.rIP
	mov	dx, stopped.rCS
	mov	cx, trapCount
	jcxz	@@notUserTrap
	les	di, trapsAt
@@tryUserTrap:
	cmp	es:[di].trapKind, STATE_OFF
	je	@@nextUserTrap
	cmp	ax, es:[di]
	jne	@@nextUserTrap
	push	es
	mov	es, word ptr es:[di].trapAt+2
	mov	codeSegment, es
	call	findCode
	mov	bx, es
	pop	es
	jb	@@nextUserTrap
	cmp	dx, bx
	jne	@@nextUserTrap
	jmp	@@atUserTrap
@@nextUserTrap:
	add	di, TRAP_SIZE
	loop	@@tryUserTrap
@@notUserTrap:
	call	atStepTrap
	jae	@@stepTrapDone
ifdef	BC30
	nop				; the assembler's, for a jump that could be far (JUMPS)
	nop
	nop
endif
; no trap at all: an INT 3 that the program has itself
	mov	cx, 1
	mov	ax, stopped.rIP
	cmp	ax, startedAt
	jne	@@foreignInt3
	mov	ax, stopped.rCS
	cmp	ax, startedAt+2
	jne	@@foreignInt3
	mov	startedAt, 0FFFFh	; it went on from here: now it passes
	inc	stopped.rIP
	dec	cx
	cmp	stepWay, HOW_RUN
	je	@@goAgain
@@foreignInt3:
	mov	startedAt, 0FFFFh
	cmp	hasSymbols, 0
	je	@@passInt3
	push	cx
	push	stopped.rCS
	push	stopped.rIP
	push	ds
	mov	ax, offset foundStart
	push	ax
	push	ds
	mov	ax, offset foundSize
	push	ax
	CALL_ASKER	askForLine
	pop	cx
	mov	bx, ax
	or	bx, dx
	je	@@passInt3
	push	cx
	mov	lineFound, ax
	mov	lineFound+2, dx
	call	keepLine
	pop	cx
	mov	ax, lineStart
	cmp	ax, stopped.rIP
	jne	@@passInt3
	mov	ax, lineStart+2
	cmp	ax, stopped.rCS
	jne	@@passInt3
	jmp	@@finish	; a line that begins with INT 3
@@passInt3:
	add	stopped.rIP, cx
@@goAgain:
	jmp	@@goOn
@@stepTrapDone:
	je	@@goAgain
ifdef	BC30
	jmp	short @@stoppedInLine
else
	jmp	@@stoppedInLine
endif
; at a trap of the user: DI is the trap, CX counts down from COUNT
@@atUserTrap:
	mov	hitUserTrap, di
	xor	ax, ax
	test	es:[di].trapKind, STATE_STEP
	jne	@@haveNumber
	mov	ax, trapCount
	sub	ax, cx
	inc	ax
@@haveNumber:
	mov	trapNumber, ax
	push	codeSegment
	push	stopped.rIP
	push	ds
	mov	ax, offset foundStart
	push	ax
	push	ds
	mov	ax, offset foundSize
	push	ax
	CALL_ASKER	askForLine
	mov	lineFound, ax
	mov	lineFound+2, dx
	cmp	trapNumber, 0
	je	@@compareStart
	mov	dx, codeSegment
	mov	ax, word ptr ds:stopped.rIP
	CALL_ASKER	askToBreak
	cld
	and	ax, ax
	jne	@@compareStart
; the condition is false or the count not reached: passes the trap and goes on
	mov	di, hitUserTrap
	mov	es, word ptr trapsAt+2
	push	word ptr es:[di].trapByte
	les	di, es:[di].trapAt
	call	findCode
	pop	ax
	mov	es:[di], al
	call	runOne
	mov	di, hitUserTrap
	mov	es, word ptr trapsAt+2
	les	di, es:[di].trapAt
	call	findCode
	mov	byte ptr es:[di], INT3_CODE
	jmp	@@goOnInCondition
@@stoppedInLine:
	mov	lineFound, ax
	mov	lineFound+2, dx
@@compareStart:
	call	keepLine
	mov	ax, lineStart
	cmp	ax, stopped.rIP
	jne	@@toPlanNext
	mov	ax, lineStart+2
	cmp	ax, stopped.rCS
	je	@@finish
; a step ends only at the start of a line; elsewhere the rest of the line is stepped too
@@toPlanNext:
	jmp	@@planNext
@@finish:
	call	clearUserTraps
	call	dropStepTraps

giveLine:
	mov	ax, lineFound
	mov	dx, lineFound+2

giveResult:
	mov	cx, trapNumber
	pop	di
	pop	si
	pop	bp
	retf	8

; puts the INT 3 back where the program stood, and its byte in the trap's record
putBackTrap:
	les	di, dword ptr lineStart
	mov	al, es:[di]
	mov	byte ptr es:[di], INT3_CODE
	les	di, passedByte
	stosb
	mov	onTrap, 0
	ret

; AX:BX the table for step traps and plans, DX its size; ES:DI the marks, CX their bytes
clearPlan:
	mov	word ptr stepTraps+2, ax
	mov	word ptr stepTraps, bx
	mov	nextStepTrap, bx
	mov	stepTrapCount, 0
	add	bx, dx
	mov	plansEnd, bx
	mov	word ptr markStart, di
	mov	word ptr markStart+2, es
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

; AX the way to step, ES:BX the line's code, CX its size, DX the segment as the symbols have it, SI where the program is.
; Sets step traps.  With carry: the line is too long, and none are set.
planLine:
	cmp	cx, bytesMarked
	jbe	@@fits
	jmp	noRoom
@@fits:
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
@@followPlan:
	mov	codeAt, si
	call	findMark
	mov	markAt, bx
	mov	markBit, dx
	mov	bitsLeft, cx
@@nextInstruction:
	mov	si, markAt
	mov	es, word ptr markStart+2
	mov	ax, markBit
	test	es:[si], ax
	jne	@@nextPlan
	mov	di, codeAt
	mov	es, codeParagraph
	call	decode
	mov	codeSize, cx
	mov	target, di
	mov	target+2, es
	mov	flow, ax
	mov	si, markAt
	mov	es, word ptr markStart+2
	mov	ax, markBit
	mov	dx, bitsLeft
; marks all bytes of the instruction
@@markByte:
	or	es:[si], ax
	shl	ax, 1
	dec	dx
	jne	@@sameWord
	mov	ax, 1
	mov	dx, 10h
	add	si, 2
	add	markAt, 2
@@sameWord:
	loop	@@markByte
	mov	markBit, ax
	mov	bitsLeft, dx
	mov	ax, flow
	cmp	ax, FLOW_INT
	je	@@act
	mov	intSeen, 0
	and	ax, ax
	jne	@@act
@@behind:
	mov	ax, codeSize
	add	codeAt, ax
	mov	ax, codeAt
	cmp	ax, codeEnd
	jae	@@nextPlan
	jmp	@@nextInstruction
@@nextPlan:
	mov	si, plans
	cmp	si, plansEnd
	je	@@noMorePlans
	mov	es, word ptr markStart+2
	mov	si, es:[si]
	add	plans, 2
	mov	intSeen, 0
	jmp	@@followPlan
@@noMorePlans:
	clc
	ret
@@act:
	mov	bx, ax
	and	bx, not FLOW_ANY and 0FFh
	shl	bx, 1
	jmp	flowActions[bx-2]

; what to do with an instruction, by its FLOW_ kind (flowActions): a return
atReturn	label	near
	mov	al, TRAP_RETURN
	call	trapHere
	jmp	@@behind

; a jump
atJump	label	near
	test	ax, FLOW_ANY
	je	atBranch
@@jumpAny:
	mov	al, TRAP_JUMP_ANY
	call	trapHere
	jmp	@@nextPlan
; the target is in the line
@@inside:
	cmp	flow, FLOW_BRANCH
	je	@@insideBranch
@@followTarget:
	mov	si, target
	jmp	@@followPlan
@@insideBranch:
	mov	si, target
	call	findMark
	mov	es, word ptr markStart+2
	test	es:[bx], dx
	jne	@@branchDone
	mov	bx, markAt	; when the code behind the branch is done already, only the target is left
	mov	ax, markBit
	and	ax, es:[bx]
	jne	@@followTarget
	sub	plans, 2	; else the target is for later
	mov	di, plans
	cmp	di, nextStepTrap
	jb	noRoom
	mov	ax, target
	stosw
@@branchDone:
	jmp	@@behind

; the line is too long, or the tables are full
noRoom	label	near
	call	dropStepTraps
	stc
	ret

; a jump with a known target, or a branch.  A target in the line is planned too; at the line's start it gets a TRAP_AGAIN, and in
; another line a TRAP_LINE
atBranch	label	near
	mov	ax, target+2
	cmp	ax, codeParagraph
	jne	@@outside
	mov	ax, codeStub
	mov	target+2, ax
	mov	ax, target
	cmp	ax, codeStart
	jb	@@outside
	je	@@toStart
	cmp	ax, codeEnd
	jb	@@inside
@@outside:
	push	target+2
	push	target
	push	ds
	mov	ax, offset targetStart
	push	ax
	push	ds
	mov	ax, offset foundSize
	push	ax
	CALL_ASKER	askForLine
	or	ax, dx
	jne	@@toOtherLine
	jmp	@@jumpAny
@@toOtherLine:
	mov	al, TRAP_LINE
	les	di, dword ptr target
	call	addStepTrap
	cmp	flow, FLOW_BRANCH
	je	@@callDone
	jmp	@@nextPlan
@@toStart:
	mov	al, TRAP_AGAIN
	les	di, dword ptr target
	call	addStepTrap
	mov	timesAtStart, 1	; a program that stands at the start runs into this trap at once, and that does not count
	mov	ax, stopped.rIP
	cmp	ax, lineStart
	jne	@@startDone
	mov	ax, stopped.rCS
	cmp	ax, lineStart+2
	jne	@@startDone
	dec	timesAtStart
@@startDone:
	jmp	@@inside

; an INT
atInterrupt	label	near
; one trap is enough for INTs that follow each other
	cmp	intSeen, 0
	jne	@@intDone
	mov	intSeen, 1
	mov	al, TRAP_INT
	call	trapHere
@@intDone:
	jmp	@@behind

; a call: a TRAP_LINE at the first line of the function when it is to be stepped into and has lines
atCall	label	near
	cmp	stepWay, HOW_TRACE
	jne	@@callOver
	test	ax, FLOW_ANY
	je	@@directCall
	mov	al, TRAP_CALL_ANY
	call	trapHere
@@callDone:
	jmp	@@behind
@@directCall:
	les	di, dword ptr target
; an entry of a stub: INT 3Fh with the offset behind it, or a far jump when the overlay is in memory
	cmp	word ptr es:[0], INT_3F
	jne	@@notStub
	mov	ax, es:[di+1]
	cmp	byte ptr es:[di], FAR_JUMP_CODE
	je	@@haveOffset
	mov	ax, es:[di+2]
@@haveOffset:
	mov	target, ax
@@notStub:
	mov	ax, target+2
	cmp	ax, codeParagraph
	jne	@@askLine
	mov	ax, codeStub
	mov	target+2, ax
@@askLine:
	push	target+2
	push	target
	push	ds
	mov	ax, offset targetStart
	push	ax
	push	ds
	mov	ax, offset foundSize
	push	ax
	CALL_ASKER	askForLine
	or	ax, dx
	je	@@callOver
	mov	al, TRAP_LINE
	les	di, dword ptr targetStart
	call	addStepTrap
	jmp	@@behind
@@callOver:
	mov	al, TRAP_CALL
	call	trapHere
	jmp	@@behind

; memory in DS, ES or both is touched
atData_DS	label	near
	mov	al, TRAP_DS
	call	trapHere
	jmp	@@behind
atData_ES	label	near
	mov	al, TRAP_ES
	call	trapHere
	jmp	@@behind
atData_DS_ES	label	near
	mov	al, TRAP_DS_ES
	call	trapHere
	jmp	@@behind

; SI an offset in the line: BX the word of marks (in the segment of markStart), DX the bit, CX the bits left in that word
findMark:
	sub	si, codeStart
	mov	bx, si
	mov	cl, 4
	shr	bx, cl
	shl	bx, 1
	add	bx, word ptr markStart
	and	si, 0Fh
	shl	si, 1
	shl	si, 1
	mov	dx, bitTable[si]
	mov	cx, bitTable[si+2]
	ret

; ES the segment of an address as the symbols have it: ES where the code is.  Carry: it is an overlay that is not loaded
findCode:
	cmp	word ptr es:[0], INT_3F
	jne	@@isLoaded
	cmp	word ptr es:[STUB_LOADED], 0
	je	@@notLoaded
	mov	es, word ptr es:[STUB_LOADED]
@@isLoaded:
	clc
	ret
@@notLoaded:
	stc
	ret

ifdef	BC30
; the same as a far function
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
endif

; a step trap at the instruction, with the kind AL.  Goes on in addStepTrap
trapHere:
	mov	di, codeAt
	mov	es, codeParagraph

; a step trap at ES:DI with the kind AL, unless one is there
addStepTrap:
	cmp	al, TRAP_AGAIN
	jne	@@notPassed
	cmp	onTrap, 0
	je	@@notPassed
	cmp	di, lineStart
	jne	@@notPassed
	mov	dx, es
	cmp	dx, lineStart+2
	je	@@added
@@notPassed:
	call	isTrap
	je	@@isThere
	mov	bx, nextStepTrap
	lea	dx, [bx+TRAP_SIZE]
	cmp	dx, plans
	ja	@@tableFull
	push	ds
	mov	ds, word ptr stepTraps+2
	mov	word ptr [bx].trapAt, di
	mov	word ptr [bx].trapAt+2, es
	mov	[bx].trapKind, al
	call	findCode
	jb	@@counted
	mov	al, es:[di]
	mov	[bx].trapByte, al
	mov	byte ptr es:[di], INT3_CODE
@@counted:
	pop	ds
	add	nextStepTrap, TRAP_SIZE
	inc	stepTrapCount
@@added:
	ret
; one is there already.  TRAP_AGAIN takes its place, and its kind is kept for stopAgain
@@isThere:
	cmp	al, TRAP_AGAIN
	jne	@@added
	mov	cx, stepTrapCount
	jcxz	@@added
	push	ds
	lds	si, stepTraps
	mov	dx, es
@@tryStepTrap:
	cmp	di, word ptr [si].trapAt
	jne	@@tryNextStepTrap
	cmp	dx, word ptr [si].trapAt+2
	jne	@@tryNextStepTrap
	mov	al, [si].trapKind
	mov	[si].trapKind, TRAP_AGAIN
	pop	ds
	cmp	al, TRAP_AGAIN
	je	@@added
	mov	kindAtStart, al
	ret
@@tryNextStepTrap:
	add	si, TRAP_SIZE
	loop	@@tryStepTrap
	pop	ds
	ret
@@tableFull:
	call	dropStepTraps	; gives up from any depth: runUntilStop sets SP
	call	clearUserTraps
	jmp	noStep

; takes all step traps out and forgets them
dropStepTraps:
	mov	cx, stepTrapCount
	jcxz	@@noStepTraps
	push	ds
	lds	si, stepTraps
@@dropStepTrap:
	les	di, [si].trapAt
	call	findCode
	jb	@@stepTrapDropped
	cmp	byte ptr es:[di], INT3_CODE
	jne	@@stepTrapDropped
	mov	al, [si].trapByte
	mov	es:[di], al
@@stepTrapDropped:
	add	si, TRAP_SIZE
	loop	@@dropStepTrap
	pop	ds
	mov	ax, word ptr stepTraps
	mov	nextStepTrap, ax
	mov	stepTrapCount, 0
@@noStepTraps:
	ret

; is there a trap at ES:DI?  Zero flag: yes.  A trap of the user is marked, so that it counts as a step's end too
isTrap:
	push	es
	push	ds
	mov	dx, es
	mov	cx, stepTrapCount
	jcxz	@@compareUserTraps
	lds	si, stepTraps
@@compareStepTrap:
	cmp	di, word ptr [si].trapAt
	jne	@@compareNextStep
	cmp	dx, word ptr [si].trapAt+2
	je	@@isTrapEnd
@@compareNextStep:
	add	si, TRAP_SIZE
	loop	@@compareStepTrap
@@compareUserTraps:
	pop	ds
	push	ds
	mov	cx, trapCount
	jcxz	@@noTrapThere
	lds	si, trapsAt
@@compareUserTrap:
	cmp	[si].trapKind, STATE_OFF
	je	@@compareNextUser
	cmp	di, word ptr [si].trapAt
	jne	@@compareNextUser
	cmp	dx, word ptr [si].trapAt+2
	jne	@@compareNextUser
	or	[si].trapKind, STATE_STEP
	jmp	short @@isTrapEnd
@@compareNextUser:
	add	si, TRAP_SIZE
	loop	@@compareUserTrap
@@noTrapThere:
	or	cl, 1	; clears the zero flag; CX is 0
@@isTrapEnd:
	pop	ds
	pop	es
	ret

; runs the one instruction under the step trap where the program stands, and puts the trap back
passStepTrap:
	mov	si, hitStepTrap
	mov	es, word ptr stepTraps+2
	les	di, es:[si].trapAt
	call	findCode
	jb	@@trapPassed
	cmp	byte ptr es:[di], INT3_CODE
	jne	@@trapPassed
	mov	al, [si].trapByte
	mov	es:[di], al
	mov	holdEntry, 1
	call	runOne
	mov	holdEntry, 0
	mov	si, hitStepTrap
	mov	es, word ptr stepTraps+2	; not used: the trap is read with DS, which is the same
	les	di, [si].trapAt
	mov	al, es:[di]
	mov	[si].trapByte, al
	mov	byte ptr es:[di], INT3_CODE
@@trapPassed:
	ret

; The program has stopped: at a step trap?  Carry: no.  Zero flag: yes, and it goes on.  Else AX, DX are the file and line
atStepTrap:
	mov	cx, stepTrapCount
	jcxz	@@notStepTrap
	mov	di, word ptr stepTraps
	mov	es, word ptr stepTraps+2
	mov	ax, stopped.rIP
	mov	dx, stopped.rCS
@@findStepTrap:
	scasw
	je	@@sameOffset
@@notThisStepTrap:
	add	di, TRAP_SIZE - 2
	loop	@@findStepTrap
@@notStepTrap:
	stc
	ret
@@sameOffset:
	push	es
	mov	es, es:[di]
	call	findCode
	mov	bx, es
	pop	es
	jb	@@notThisStepTrap
	cmp	dx, bx
	jne	@@notThisStepTrap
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
	jb	@@byteBack
	cmp	byte ptr [si], INT3_CODE
	jne	@@byteBack
	mov	al, es:[di].trapByte
	mov	[si], al
@@byteBack:
	pop	ds

; what to do at a step trap of the kind BX (trapActions).  Zero flag: the program goes on.  Else AX, DX are the file and line
doTrap:
	shl	bx, 1	; stopAgain calls it, with BX the kind
	jmp	trapActions[bx]

stopAgain	label	near
; back at the start of the line.  The second time the program stops; see toStart
	inc	timesAtStart
	mov	al, kindAtStart
	cmp	al, NO_TRAP
	jne	@@hadTrap
	cmp	timesAtStart, 2
	je	@@secondTime
	call	passStepTrap
	xor	al, al
	ret
@@secondTime:
	jmp	stopLine
@@hadTrap:
	cbw	; first what the other trap was for
	mov	bx, ax
	push	stopped.rIP
	call	doTrap
	pop	bx
	push	ax
	push	dx
	pushf
	cmp	bx, stopped.rIP
	jne	@@againDone
	mov	di, hitStepTrap
	mov	es, word ptr stepTraps+2
	push	ds
	lds	si, es:[di].trapAt
	cmp	byte ptr [si], INT3_CODE
	je	@@trapSetAgain
	mov	al, [si]
	mov	byte ptr [si], INT3_CODE
	mov	es:[di].trapByte, al
@@trapSetAgain:
	pop	ds
	call	passStepTrap
	mov	kindAtStart, NO_TRAP
@@againDone:
	popf
	pop	dx
	pop	ax
	mov	timesAtStart, 1
	ret

stopJumpAny	label	near
; a jump whose target is only known now: when it is in the line, the planning goes on from there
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
	mov	es, word ptr markStart+2
	test	es:[bx], dx
	jne	@@stayedInside
	mov	si, stopped.rIP
	call	planFrom
@@stayedInside:
	xor	al, al
	ret

stopCallAny	label	near
	call	passStepTrap
	jmp	short stopLine
stopReturn	label	near
; runs the return.  Where it comes back to, a step goes on as a trace
	mov	holdEntry, 1
	call	runOne
	mov	holdEntry, 0
	cmp	stepWay, HOW_STEP
	jne	stopLine
	mov	stepWay, HOW_TRACE

; which line is this?  Without one the program goes on, and the screen is shown
stopLine	label	near
	push	codeSegment
	push	stopped.rIP
	push	ds
	mov	ax, offset foundStart
	push	ax
	push	ds
	mov	ax, offset foundSize
	push	ax
	CALL_ASKER	askForLine
	cmp	hitKind, TRAP_CALL_ANY
	jne	@@report
	mov	bx, ax
	or	bx, dx
	je	showScreen
@@report:
	push	ax
	push	dx
	call	dropStepTraps
	pop	dx
	pop	ax
	mov	bx, ax
	or	bx, dx
	jne	@@reported
	CALL_ASKER	askForScreen
	xor	ax, ax
	xor	dx, dx
@@reported:
	ret

stopDS	label	near
; memory is touched: the screen is shown when the segment can be the BIOS's data or the video memory
	mov	ax, stopped.rDS
@@checkSegment:
	push	ax
	mov	di, hitStepTrap
	push	ds
	mov	ds, word ptr stepTraps+2
	les	si, [di].trapAt
	call	findCode
	cmp	byte ptr es:[si], INT3_CODE
	jne	@@checkValue
	mov	al, [di].trapByte
	mov	es:[si], al
@@checkValue:
	pop	ds
	pop	ax
	cmp	ax, BIOS_DATA_END
	jb	showScreen
	cmp	ax, VIDEO_START
	jb	@@noScreen
	cmp	ax, VIDEO_END
	jb	showScreen
@@noScreen:
	xor	al, al
	ret
stopDS_ES	label	near
	mov	ax, stopped.rDS
	cmp	ax, VIDEO_START
	jae	@@checkSegment
	cmp	ax, BIOS_DATA_END
	jb	@@checkSegment
stopES	label	near
	mov	ax, stopped.rES
	jmp	@@checkSegment

showScreen	label	near
; the screen is shown once; after that the traps that are only for it are not needed
	cmp	screenShown, 0
	jne	@@screenDone
	CALL_ASKER	askForScreen
	mov	screenShown, 1
	mov	cx, stepTrapCount
	push	ds
	lds	si, stepTraps
@@dropScreenTrap:
	cmp	[si].trapKind, TRAP_INT
	ja	@@dropNextScreen
	les	di, [si].trapAt
	cmp	byte ptr es:[di], INT3_CODE
	jne	@@dropNextScreen
	mov	al, [si].trapByte
	mov	es:[di], al
@@dropNextScreen:
	add	si, TRAP_SIZE
	loop	@@dropScreenTrap
	pop	ds
@@screenDone:
	xor	al, al
	ret

; like dropStepTraps, for programInterrupted; the traps stay in the table, and overlays are not looked for
clearStepTraps:
	mov	cx, stepTrapCount
	jcxz	@@stepTrapsCleared
	push	ds
	lds	si, stepTraps
@@clearStepTrap:
	les	di, [si].trapAt
	cmp	byte ptr es:[di], INT3_CODE
	jne	@@clearNextStep
	mov	al, [si].trapByte
	mov	es:[di], al
@@clearNextStep:
	add	si, TRAP_SIZE
	loop	@@clearStepTrap
	pop	ds
@@stepTrapsCleared:
	ret

; leaveDebugger(int code): the program has ended.  Goes back to the caller of runUntilStop, with file 0 and the exit code as
; line, or file -1 after Ctrl-Break
leaveDebugger:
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
	mov	ds, serverData
	push	dx
	call	unhookVectors
	call	exchangeVectors
	call	clearUserTraps
	call	dropStepTraps
	xor	ax, ax
	pop	dx
	xor	dh, dh
	cmp	breakFlags, 0
ifdef	BC30
	jne	@@wasBreak
	jmp	giveResult
@@wasBreak:
else
	je	@@leaveNow
endif
	mov	dx, ax
	dec	ax
@@leaveNow:
	jmp	giveResult

ifdef	BC30
	INCLUDE	VECTORS.INC

endif
; foundStart and foundSize become the line; its segment the one where the code is
keepLine:
	les	ax, dword ptr foundStart
	mov	lineStart, ax
	mov	lineStart+2, es
	mov	stubSegment, es
	call	findCode
	jb	@@lineKept
	mov	lineStart+2, es
@@lineKept:
	mov	ax, foundSize
	mov	lineSize, ax
	ret
trapPlace	dd	0	; of the trap that setUserTraps is at

; puts the traps of the user into the program
setUserTraps:
	mov	onTrap, 0
	mov	cx, trapCount
	mov	userTrapCount, cx
	jcxz	@@toUserTrapsSet
	les	bx, trapsAt
	mov	word ptr userTraps, bx
	mov	word ptr userTraps+2, es
@@setUserTrap:
	push	cx
	push	bx
	push	es
	mov	ax, word ptr es:[bx].trapAt
	mov	word ptr cs:trapPlace, ax
	mov	ax, word ptr es:[bx].trapAt+2
	mov	word ptr cs:trapPlace+2, ax
	mov	ax, word ptr cs:trapPlace
	cmp	ax, stopped.rIP
	jne	@@setIt
	push	es
	mov	es, word ptr cs:trapPlace+2
	call	findCode
	mov	ax, es
	pop	es
	jb	@@setIt
	cmp	ax, stopped.rCS
	jne	@@setIt
; the program stands on it
	xor	al, al	; STATE_OFF
	cmp	stepWay, HOW_RUN
	jne	@@keepState
	cmp	onTrap, 0
	jne	@@keepState
	pop	es
	pop	bx
	push	bx
	push	es
	mov	onTrap, 1
	lea	ax, [bx].trapByte
	mov	word ptr passedByte, ax
	mov	word ptr passedByte+2, es
	les	di, cs:trapPlace
	jmp	short @@isOn
@@toUserTrapsSet:
	jmp	short @@userTrapsSet
@@setIt:
	les	di, cs:trapPlace
	push	es
	call	findCode
	jb	@@overlayAway
	mov	ah, es:[di]
	mov	byte ptr es:[di], INT3_CODE
@@overlayAway:
	pop	es
@@isOn:
	mov	al, STATE_ON
	mov	dx, es
@@keepState:
	pop	es
	pop	bx
	mov	es:[bx].trapKind, al
	mov	es:[bx].trapByte, ah
	pop	cx
	add	bx, TRAP_SIZE
	dec	cx
	je	@@userTrapsSet
	jmp	@@setUserTrap
@@userTrapsSet:
	ret

; takes them out
clearUserTraps:
	mov	cx, trapCount
	jcxz	@@userTrapsCleared
	push	ds
	lds	si, trapsAt
@@clearUserTrap:
	cmp	[si].trapKind, STATE_OFF
	je	@@clearNextUser
	mov	di, word ptr [si].trapAt
	mov	es, word ptr [si].trapAt+2
	call	findCode
	cmp	byte ptr es:[di], INT3_CODE
	jne	@@clearNextUser
	mov	al, [si].trapByte
	mov	es:[di], al
@@clearNextUser:
	add	si, TRAP_SIZE
	loop	@@clearUserTrap
	pop	ds
@@userTrapsCleared:
	ret

; the instruction at ES:DI: AX what it means (FLOW_), CX the length with prefixes, ES:DI the target of a direct jump or
; call.  DX counts the prefixes
decode:
	xor	dx, dx
	mov	seenPrefix, dx
@@decodeByte:
	mov	bx, es:[di]
	mov	si, offset opcodes
	mov	cx, OPCODE_COUNT
@@tryOpcode:
	lodsw
	and	ax, bx
	cmp	ax, [si]
	je	@@foundOpcode
	add	si, 4
	loop	@@tryOpcode
	mov	cx, 1
	xor	ax, ax
	ret
@@foundOpcode:
	mov	cl, [si+2]
	xor	ch, ch
	mov	al, [si+3]
	xor	ah, ah
	and	cl, cl
	jle	@@notNumber
	add	cx, dx
decoded	label	near
	ret
@@notNumber:
	je	gotPrefix
	dec	ch
	mov	si, cx
	neg	si
	add	si, offset sizeActions
	jmp	word ptr cs:[si]
sizeActions	dw	offset gotPrefix
	dw	offset shortTarget
	dw	offset nearTarget
	dw	offset farTarget
	dw	offset decoded
	dw	offset decoded
	dw	offset withModrm
	dw	offset withModrmByte
	dw	offset withValue
	dw	offset withValuePush
	dw	offset withValueMov
	dw	offset withModrmValue
	dw	offset withModrmAlu
	dw	offset withModrmImul
	dw	offset withModrmLong
	dw	offset stringES
	dw	offset stringDS
	dw	offset stringBoth
	dw	offset floatSegment
	dw	offset withOffset

; the actions of sizeActions.  A prefix
gotPrefix	label	near
; bug: ES: is tested for twice.  The second should be SS: (36h); an operand with SS: counts as one in DS
	mov	al, es:[di]
	inc	di
	inc	dx
	cmp	al, 26h
	je	@@prefixES
	cmp	al, 2Eh
	je	@@prefixCS
	cmp	al, 26h
	jne	@@decodeByte
@@prefixCS:
	mov	seenPrefix, PREFIX_CS
	jmp	@@decodeByte
@@prefixES:
	mov	seenPrefix, FLOW_ES
	jmp	@@decodeByte
shortTarget	label	near
	mov	bx, ax
	mov	al, es:[di+1]
	cbw
	xchg	bx, ax
	lea	di, [bx+di+2]
	mov	cx, 2
	add	cx, dx
	ret
nearTarget	label	near
	mov	bx, es:[di+1]
	lea	di, [bx+di+3]
	mov	cx, 3
	add	cx, dx
	ret
farTarget	label	near
	les	di, dword ptr es:[di+1]
	mov	cx, 5
	add	cx, dx
	ret
floatSegment	label	near
; INT 3Ch: a floating point instruction with a segment, whose code is in the byte behind
	inc	di
	inc	dx
	mov	bl, es:[di+1]
	and	bl, 0F0h
	cmp	bl, 20h
	jne	withModrmLong
	inc	dx
	add	cx, dx
	ret
withModrmLong	label	near
	inc	di
	jmp	short withModrmByte
withModrmImul	label	near
	test	byte ptr es:[di], 2
	jne	withModrmByte
	inc	dx
	jmp	short withModrmByte
withModrmAlu	label	near
	test	byte ptr es:[di], 2
	jne	withModrmByte
withModrmValue	label	near
	inc	dx
	test	byte ptr es:[di], 1
	je	withModrm
withModrmByte	label	near
	inc	dx

; the length of an operand in a register or memory
withModrm	label	near
; an operand in memory matters, but not with BP, on the stack, nor with an offset alone
	and	ax, ax
	jne	@@addModrm
	mov	cx, seenPrefix
	and	cx, cx
	jl	@@addModrm
	mov	bl, es:[di+1]
	cmp	bl, 0C0h
	jae	@@addModrm
	jcxz	@@noPrefix
	or	ax, cx
	jmp	short @@addModrm
@@noPrefix:
	and	bl, 0C7h
	cmp	bl, 6
	je	@@addModrm
	and	bl, 7
	cmp	bl, 2
	je	@@addModrm
	cmp	bl, 3
	je	@@addModrm
	cmp	bl, 6
	je	@@addModrm
	or	ax, FLOW_DS
@@addModrm:
	mov	bl, es:[di+1]
	and	bl, 0C7h
	mov	cx, 2
	cmp	bl, 0C0h
	jae	@@addPrefixes
	mov	cx, 4
	cmp	bl, 80h
	jae	@@addPrefixes
	cmp	bl, 6
	je	@@addPrefixes
	dec	cx
	cmp	bl, 40h
	jae	@@addPrefixes
	dec	cx
@@addPrefixes:
	add	cx, dx
	ret
withValue	label	near
	mov	cx, 2
	test	byte ptr es:[di], 1
	je	@@valueDone
	inc	cx
@@valueDone:
	ret
withValuePush	label	near
	mov	cx, 2
	test	byte ptr es:[di], 2
	jne	@@pushDone
	inc	cx
@@pushDone:
	ret
withValueMov	label	near
	mov	cx, 2
	test	byte ptr es:[di], 8
	je	@@movDone
	inc	cx
@@movDone:
	ret

; strings, and MOV between AL or AX and memory
stringES	label	near
ifdef	BC30
	mov	cx, 1
touchesES	label	near		; CX: the length
	mov	ax, FLOW_ES
	add	cx, dx
else
	mov	ax, FLOW_ES
	mov	cx, dx
	inc	cx
endif
	ret
stringDS	label	near
	mov	cx, 1
	jmp	short @@bySegment
withOffset	label	near
	mov	cx, 3
@@bySegment:
	mov	ax, seenPrefix
	cmp	ax, FLOW_ES
ifdef	BC30
	je	touchesES
else
	je	stringES			; bug: a MOV with an offset gets the length 1 there; not in 3.0
endif
	inc	ax
	je	@@bySegmentEnd
	mov	ax, FLOW_DS
@@bySegmentEnd:
	add	cx, dx	; with CS: AX is 0 now
	ret
stringBoth	label	near
	mov	ax, seenPrefix
	cmp	ax, FLOW_ES
	je	stringES
	inc	ax
	je	stringES
	mov	ax, FLOW_DS_ES
	mov	cx, dx
	inc	cx
	ret

; runs one instruction of the program, or an INT of the floating point emulator with the code behind it
runOne:
	les	di, dword ptr stopped.rIP
	cmp	byte ptr es:[di], INT_CODE
	je	@@isInterrupt
@@runTraced:
	call	hookTrace
	call	traceOne
	call	unhookTrace
	ret
@@isInterrupt:
	cmp	byte ptr es:[di+1], FIRST_FLOAT
	jb	@@runTraced
	cmp	byte ptr es:[di+1], LAST_FLOAT
	ja	@@runTraced
	call	decode
	les	di, dword ptr stopped.rIP
	add	di, cx
	push	word ptr es:[di]
	push	es
	push	di
	mov	byte ptr es:[di], INT3_CODE
	CALL_ASKER	askForScreen
	call	enterProgram
	CALL_FAR	switchToProgram
	call	leaveProgram
	pop	di
	pop	es
	pop	ax
	mov	es:[di], al
	ret

; runs one instruction with the trace flag.  Those that would lose the flag or show it are done here instead.  It also goes
; on through an overlay's stub, to the code itself
traceOne:
	les	di, dword ptr stopped.rIP
	mov	al, es:[di]
	cmp	al, INT3_CODE
	je	@@passOwnInt3
	cmp	al, IRET_CODE
	je	@@doIret
	cmp	al, PUSHF_CODE
	je	@@doPushf
	cmp	al, POPF_CODE
	je	@@doPopf
	cmp	al, INT_CODE
	je	@@toInterrupt
	or	stopped.rFlags, TRACE_FLAG
	push	expected
	mov	expected, EXPECT_TRACE
	CALL_FAR	switchToProgram
	pop	expected
	inc	stopped.rIP	; the handler has taken one off, which is right for INT 3
	jmp	@@afterOne
@@toInterrupt:
	jmp	short @@doInterrupt
@@passOwnInt3:
	inc	stopped.rIP
	ret
@@doIret:
	mov	es, stopped.rSS
	mov	bx, stopped.rSP
	mov	ax, es:[bx]
	mov	cx, es:[bx+2]
	mov	dx, es:[bx+4]
	mov	stopped.rIP, ax
	mov	stopped.rCS, cx
	mov	stopped.rFlags, dx
	add	stopped.rSP, 6
	jmp	short @@afterOne
@@doPushf:
	sub	stopped.rSP, 2
	mov	bx, stopped.rSP
	mov	es, stopped.rSS
	mov	ax, stopped.rFlags
	mov	es:[bx], ax
	inc	stopped.rIP
	ret
@@doPopf:
	mov	bx, stopped.rSP
	mov	es, stopped.rSS
	mov	ax, es:[bx]
	and	ax, not TRACE_FLAG
	mov	stopped.rFlags, ax
	add	stopped.rSP, 2
	inc	stopped.rIP
	ret
@@doInterrupt:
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
	add	bx, offset programVectors
	test	breakFlags, BREAK_END
	je	@@haveVector
	xor	ax, ax
	mov	ds, ax
	sub	bx, offset programVectors
@@haveVector:
	mov	ax, [bx]
	mov	dx, [bx+2]
	pop	ds
	mov	stopped.rIP, ax
	mov	stopped.rCS, dx
@@afterOne:
	les	di, dword ptr stopped.rIP
	cmp	word ptr es:[0], INT_3F
	je	@@inStub
	mov	ax, es
	CALL_ASKER	mapOverlay
	mov	codeSegment, ax
	ret
@@inStub:
	test	breakFlags, BREAK_END
	jne	@@oneDone
	cmp	word ptr es:[di], INT_3F
	je	@@loadOverlay
	cmp	byte ptr es:[di], FAR_JUMP_CODE
	jne	@@oneDone
	mov	codeSegment, es
	les	ax, dword ptr es:[di+1]
	mov	stopped.rIP, ax
	mov	stopped.rCS, es
	ret
; the overlay manager must load it.  overlayHook puts an INT 3 at the entry when holdEntry is set
@@loadOverlay:
	call	unhookTrace
	call	enterProgram
	CALL_FAR	switchToProgram
	call	leaveProgram
	call	hookTrace
	cmp	entryByte, 0FFFFh
	je	@@oneDone
	les	di, entryAt
	cmp	byte ptr es:[di], INT3_CODE
	jne	@@oneDone
	mov	al, byte ptr entryByte
	stosb
@@oneDone:
	ret
enterProgram	label	near
; before switchToProgram: DOS's current prefix and the vectors become the program's
@@enterProgram:
	mov	ah, DOS_GET_PSP
	int	21h
	mov	ownPsp, bx
	mov	es, bx
	mov	ax, parentDosStack
	mov	es:[PSP_STACK], ax
	mov	ax, parentDosStack+2
	mov	es:[PSP_STACK+2], ax
	mov	bx, programPsp
	mov	ah, DOS_SET_PSP
	int	21h
	cli
	call	exchangeVectors
	call	hookVectors
	mov	expected, EXPECT_INT3
	ret
leaveProgram	label	near
; and the loader's again
@@leaveProgram:
	call	unhookVectors
	call	exchangeVectors
	mov	expected, EXPECT_NONE
	sti
	mov	ah, DOS_GET_PSP
	int	21h
	mov	programPsp, bx
	mov	bx, ownPsp
	mov	ah, DOS_SET_PSP
	int	21h
	ret

ifdef	BC30
; the interrupt vectors in memory change places with programVectors
exchangeVectors:
	push	ds
	push	ds
	pop	es
	mov	di, offset programVectors
	xor	si, si
	mov	ds, si
	mov	cx, VECTOR_WORDS
	cli
	cld
@@exchange:
	mov	ax, [si]
	mov	dx, es:[di]
	mov	es:[di], ax
	mov	[si], dx
	add	si, 2
	add	di, 2
	loop	@@exchange
	sti
	pop	ds
	ret
else
; the interrupt vectors in memory change places with programVectors, by way of the stack.  Interrupts are off
exchangeVectors:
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
	mov	si, offset programVectors
	mov	es, ax
	mov	di, ax
	mov	cx, VECTOR_WORDS
	rep	movsw
	mov	si, sp
	push	ss
	pop	ds
	mov	di, offset programVectors
	mov	es, dx
	mov	cx, VECTOR_WORDS
	rep	movsw
	mov	es, dx
	mov	ds, dx
	mov	sp, bx
	ret

endif

; puts the handlers of HOOKS.ASM into the vectors that they watch
hookVectors:
	push	ds
	mov	ax, seg watchedVectors
	mov	ds, ax
	xor	ax, ax
	mov	es, ax
	mov	si, offset watchedVectors
	mov	cx, WATCHED_VECTORS
@@hookVector:
	lodsw
	mov	di, ax
	mov	ax, es:[di]
	mov	[si], ax
	mov	ax, es:[di+2]
	mov	[si+2], ax
	add	si, 4
	movsw
	mov	ax, seg watchedVectors
	stosw
	loop	@@hookVector
	pop	ds
	ret

; takes them out again.  A vector that has been changed to something above the program's prefix stays
unhookVectors:
	mov	bx, programPsp
	push	ds
	mov	dx, seg watchedVectors
	mov	ds, dx
	xor	ax, ax
	mov	es, ax
	mov	si, offset watchedVectors
	mov	cx, WATCHED_VECTORS
@@unhookVector:
	lodsw
	mov	di, ax
	cmp	dx, es:[di+2]
	jne	@@changedVector
	mov	ax, [si+4]
	cmp	ax, es:[di]
	jne	@@changedVector
@@putVector:
	movsw
	movsw
	inc	si
	inc	si
	loop	@@unhookVector
	pop	ds
	ret
@@changedVector:
	cmp	es:[di+2], bx
	jb	@@putVector
	mov	ds, dx
	add	si, 6
	loop	@@unhookVector
	pop	ds
	ret

; loads the program's registers and goes on there.  A handler of HOOKS.ASM comes back to the caller
switchToProgram:
	cli
	mov	handlerSP, sp
	mov	handlerSS, ss
	mov	handlerBP, bp
	mov	bx, offset stopped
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

ifdef	BC30
	INCLUDE	HANDLERS.INC

endif
; Ctrl-Break: HOOKS.ASM jumps here, with the interrupt's frame, DS and BX of the program on the stack.  Goes on
; instruction by instruction to the next start of a line, and ends runUntilStop with the line negative
programInterrupted:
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
	mov	ss, ownSS
	mov	sp, ownSP
	sti
	mov	bp, ownBP
	test	breakFlags, BREAK_END
	jne	@@breakAgain
	mov	breakFlags, BREAK_END or BREAK_SEEN
	sti
	call	clearUserTraps
	call	clearStepTraps
	mov	lineFound, 1
	mov	lineFound+2, 0
@@findModule:
	mov	ax, word ptr ds:stopped.rCS
	CALL_ASKER	mapOverlay
	mov	stubSegment, ax
	CALL_ASKER	askForLines
	or	ax, ax
	jne	@@runToLine
	mov	ax, stopped.rCS
@@runToModule:
	push	ax
	call	@@traceAfterBreak
	pop	ax
	jne	@@breakAgain
	cmp	ax, stopped.rCS
	je	@@runToModule
	jmp	@@findModule
@@runToLine:
	push	stubSegment
	push	stopped.rIP
	push	ds
	mov	ax, offset foundStart
	push	ax
	push	ds
	mov	ax, offset foundSize
	push	ax
	CALL_ASKER	askForLine
	mov	bx, ax
	or	bx, dx
	jne	@@gotLine
@@notAtStart:
	mov	ax, stopped.rCS
	push	ax
	call	@@traceAfterBreak
	pop	ax
	jne	@@breakAgain
	cmp	ax, stopped.rCS
	je	@@runToLine
	jmp	@@findModule
@@breakAgain:
	neg	lineFound+2
	mov	breakFlags, 0
	jmp	short @@interrupted
@@gotLine:
	mov	lineFound, ax
	mov	lineFound+2, dx
	mov	ax, foundStart
	cmp	ax, stopped.rIP
	jne	@@notAtStart
	mov	ax, foundStart+2
	cmp	ax, stopped.rCS
	jne	@@notAtStart
@@interrupted:
	mov	ah, DOS_GET_PSP
	int	21h
	mov	programPsp, bx
	mov	bx, ownPsp
	mov	ah, DOS_SET_PSP
	int	21h
	call	unhookVectors
	call	exchangeVectors
	sti
	neg	lineFound
	jmp	giveLine
; one instruction after Ctrl-Break; DOS and the BIOS run whole.  Zero flag clear: Ctrl-Break was pressed again
@@traceAfterBreak:
	mov	di, stopped.rIP
	mov	es, stopped.rCS
	cmp	word ptr es:[di], INT_21
	je	@@systemCall
	cmp	word ptr es:[di], INT_13
	je	@@systemCall
	cmp	word ptr es:[di], INT_10
	je	@@systemCall
	push	expected
	mov	expected, EXPECT_TRACE
	call	traceOne
	pop	expected
; bug: keyboardHandler is in the segment of HOOKS.ASM, not in this one, so @@inKeyboard never does its work
	cmp	stopped.rIP, offset keyboardHandler
	je	@@inKeyboard
@@pressedAgain:
	test	breakFlags, BREAK_PRESSED
	ret
@@inKeyboard:
	mov	bx, cs
	cmp	bx, stopped.rCS
	jne	@@pressedAgain
	push	expected
	mov	expected, EXPECT_TRACE
	CALL_FAR	switchToProgram
	pop	expected
	jmp	@@pressedAgain
@@systemCall:
	mov	inSystem, 1
	inc	di
	inc	di
	mov	al, es:[di]
	mov	byte ptr es:[di], INT3_CODE
	push	ax
@@notBehind:
	push	es	; again when it has stopped somewhere else
	push	di
	push	expected
	mov	expected, EXPECT_INT3
	CALL_FAR	switchToProgram
	pop	expected
	pop	di
	pop	es
	mov	dx, es
	cmp	dx, stopped.rCS
	jne	@@notBehind
	cmp	di, stopped.rIP
	jne	@@notBehind
	pop	ax
	mov	es:[di], al
	mov	inSystem, 0
	test	breakFlags, BREAK_PRESSED
	ret

; for traceOne: only INT 1 leads to HOOKS.ASM; the other vectors are the loader's
hookTrace:
	mov	si, 1 * 4
	mov	di, offset watchedVectors + WATCH_OLD
	mov	ax, offset traceHandler
	push	ds
	xor	bx, bx
	mov	ds, bx
	mov	dx, seg watchedVectors
	mov	es, dx
	movsw
	movsw
	pop	ds
	mov	es, bx
	lea	di, [si-4]
	cli
	stosw
	mov	ax, seg watchedVectors
	stosw
	sti
	push	ds
	pop	es
	ret

; and back
unhookTrace:
	mov	di, 1 * 4
	mov	si, offset watchedVectors + WATCH_OLD
	mov	ax, offset traceHandler
	push	ds
	xor	bx, bx
	mov	es, bx
	cmp	ax, es:[di]
	jne	@@traceUnhooked
	mov	ax, seg watchedVectors
	mov	ds, ax
	cli
	movsw
	movsw
	sti
@@traceUnhooked:
	pop	ds
	push	ds
	pop	es
	ret

ifdef	BC30
; What this code asks the IDE.  The requests 1 to 5 are answered in RUNDEBUG.ASM.

; long askForLine(void far *address, long far *start, int far *size): pascal; the line of the source, and its code
askForLine:
	push	bp
	mov	bp, sp
	mov	ax, [bp+10h]
	CALL_FAR	mapOverlay
	mov	dx, ax
	mov	ax, [bp+0Eh]
	mov	bx, ASK_LINE
	CALL_FAR	askTask
	push	ax
	les	bx, [bp+6]
	mov	ax, cx
	mov	es:[bx], ax
	les	bx, [bp+0Ah]
	mov	ax, si
	mov	es:[bx+2], ax
	mov	ax, di
	mov	es:[bx], ax
	pop	ax
	pop	bp
	retf	0Ch

; shows the program's screen
askForScreen:
	cmp	taskIsProtected, 0
	je	@@itself
	mov	bx, ASK_SCREEN
	CALL_FAR	askTask
	jmp	short @@done
@@itself:
	call	STARTSTEPPING
@@done:
	retf

; has the module of the function at segment AX lines?
askForLines:
	cmp	taskIsProtected, 0
	je	@@itself
	mov	bx, ASK_HAS_LINES
	CALL_FAR	askTask
	jmp	short @@done
@@itself:
	push	ax
	call	HASLINES
@@done:
	retf

; is the trap at DX:AX one to stop at?  AX 0: no, its condition is false or its pass count not reached
askToBreak:
	cmp	taskIsProtected, 0
	je	@@itself
	mov	bx, ASK_BREAK
	CALL_FAR	askTask
	jmp	short @@done
@@itself:
	push	dx
	push	ax
	call	MUSTBREAKHERE
@@done:
	retf

; The IDE can give a function that knows overlays (serveHook).  It gets a segment in AX and gives the one that the symbols have for it,
; or 0; then AX stays
mapOverlay:
	cmp	hasOverlayMap, 0
	je	@@mapped
	push	si
	push	di
	push	ax
	call	overlayMap
	pop	bx
	pop	di
	pop	si
	and	ax, ax
	jne	@@mapped
	xchg	ax, bx
@@mapped:
	retf

; tells the IDE that the program has ended
tellEnd:
	cmp	taskIsProtected, 0
	je	@@itself
	mov	bx, TELL_END
	CALL_FAR	askTask
	jmp	short @@done
@@itself:
	call	FORGETPROGRAM
@@done:
	retf
else
; What the loader asks the task.  askTask gives the machine back to the task,
; and comes back when the task has answered; ES:DI is `asked`.

; long askForLine(void far *address, long far *start, int far *size): pascal; the line of the source, and its code
askForLine:
	push	bp
	mov	bp, sp
	push	ds
	pop	es
	mov	di, offset asked
	mov	ax, [bp+0Ch]
	mov	[di].qAX, ax
	mov	ax, [bp+0Eh]
	CALL_ASKER	mapOverlay
	mov	[di].qDX, ax
	mov	[di].qBX, ASK_LINE
	call	far ptr askTask
	les	bx, [bp+4]
	mov	ax, [di].qCX
	mov	es:[bx], ax
	les	bx, [bp+8]
	mov	ax, [di].qSI
	mov	es:[bx+2], ax
	mov	ax, [di].qDI
	mov	es:[bx], ax
	mov	ax, [di].qAX
	mov	dx, [di].qDX
	pop	bp
	ret	0Ch

; shows the program's screen
askForScreen:
	push	ds
	pop	es
	mov	di, offset asked
	mov	[di].qBX, ASK_SCREEN
	call	far ptr askTask
	ret

; has the module of the function at segment AX lines?
askForLines:
	push	ds
	pop	es
	mov	di, offset asked
	mov	[di].qBX, ASK_HAS_LINES
	mov	[di].qAX, ax
	call	far ptr askTask
	mov	ax, [di].qAX
	ret

; is the trap at DX:AX one to stop at?  AX 0: no, its condition is false or its pass count not reached
askToBreak:
	push	ds
	pop	es
	mov	di, offset asked
	mov	[di].qBX, ASK_BREAK
	mov	[di].qAX, ax
	mov	[di].qDX, dx
	call	far ptr askTask
	mov	ax, [di].qAX
	ret

; The task can give a function that knows overlays (serveHook).  It gets a segment in AX and gives the one that the symbols have for it,
; or 0; then AX stays
mapOverlay:
	cmp	hasOverlayMap, 0
	je	@@mapped
	push	si
	push	di
	push	ax
	call	overlayMap
	pop	bx
	pop	di
	pop	si
	and	ax, ax
	jne	@@mapped
	xchg	ax, bx
@@mapped:
	ret

; tells the task that the program has ended
tellEnd:
	mov	si, offset served
	push	ds
	pop	es
	mov	di, offset asked
	mov	cx, REQUEST_WORDS
	rep	movsw
	push	ds
	pop	es
	mov	di, offset asked
	mov	[di].qBX, TELL_END
	call	far ptr askTask
	retf
endif
DEBUGGER_TEXT	ENDS
	END
