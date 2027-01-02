; HOOKS.ASM: the interrupts of the program that is being debugged.  DEBUGGER.ASM lets the program run; the handlers here stop it.
; The real-mode IDE has the same code in ../../../bc/src/debugger/TRAPINTS.ASM, and the names here are that file's.
;
; INT 1 and INT 3 save the program's registers, take the stack of whoever let the program go on, and return to him.  The
; keyboard's INT 9 is watched for Ctrl-Break.  INT 10h, 13h and 21h are counted while they work (inSystem): Ctrl-Break must not
; stop the program inside DOS or the BIOS, so it waits until they come back.
;
; The code is in three include files, because in 3.0's IDE it is part of DEBUGGER.ASM's segment, and not in one piece.
	.286p
	LOCALS
	INCLUDE	LOADER.INC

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

	INCLUDE	HOOKDATA.INC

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

	INCLUDE	VECTORS.INC

	INCLUDE	HANDLERS.INC

	db	5 dup (0)	; to the next paragraph
HOOKS_TEXT	ENDS

; the server functions: the first and the last number, and where they are.  This is DEBUGGER.ASM's entry, and PROGRAM.ASM has the
; second one.  It is in this file because its relocation comes behind the ones of HOOKS_TEXT in the original programs
SERVER_TABLES	SEGMENT PARA PUBLIC 'CODE'
serverTable	DW	1000h, 1001h
		DD	serveDebugger
SERVER_TABLES	ENDS
	END
