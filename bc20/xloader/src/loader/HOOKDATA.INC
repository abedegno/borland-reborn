; HOOKDATA.INC: the data in the code segment of the debugger's interrupt handlers (HOOKS.ASM; in 3.0 DEBUGGER.ASM).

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
