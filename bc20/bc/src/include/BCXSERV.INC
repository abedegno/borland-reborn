; BCXSERV.INC: what BCX.EXE, the loader of the protected-mode IDE, does for the debugger. The program that is debugged runs in real
; mode, and so does the part of the debugger that starts, steps and stops it: that is in the loader (bc20/xloader/src/loader,
; DEBUGGER.ASM and PROGRAM.ASM). INT 41h with the function in BX calls it.

SERVER		EQU	41h
SERVE_RUN	EQU	1000h		; AX how, ES:DI and CX the traps. BX is 0 when the program has stopped, or a request of the loader's
SERVE_HOOK	EQU	1001h		; DX:AX the function that finds a symbol table's overlay, CL whether there is one
SERVE_INIT	EQU	1100h		; ES:DI two far pointers of the IDE's; gives the addresses of the loader's data
SERVE_LOAD	EQU	1101h		; ES:DI and CX the program's name, SI and DX the command line
SERVE_ATTACH	EQU	1102h		; the loaded program is to be debugged
SERVE_START	EQU	1103h		; the loaded program runs to its end; AX is its exit code
SERVE_END	EQU	1104h		; ends the program

ifdef	BC30
; 3.0 has no loader. That code is in BC.EXE, in segments that the DOS extender runs in real mode, and a far call gets there.
; serveDebugger has SERVE_RUN and SERVE_HOOK, serveProgram the others
CALL_SERVER	MACRO	function
	push	noStack			; SS and SP for real mode: 0, so the extender gives a stack (inferred)
	push	noStack
	mov	ownSS, ss
	mov	ownSP, sp
	mov	ownBP, bp
	call	FAR PTR function
	add	sp, 4
	ENDM
endif

; BX for SERVE_RUN when it goes on after a request
REQUEST_DONE	EQU	0FFFFh
