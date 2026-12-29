; PROGRAM.ASM: server functions 1100h to 1106h: loading a real-mode program for the protected-mode IDE, starting it, giving it to the
; debugger, and ending it.  The real-mode IDE has the same code in ../../../bc/src/debugger/LOADPROG.ASM, and the names here are that file's.
;
; DOS keeps in every program's prefix, at 2Eh, the stack of the program's last call.  When a loaded
; program ends, DOS goes on with the stack of its parent's prefix, and that must be the one of the load.  So
; keepDosStack and putDosStack save the two words and bring them back.  The address where DOS goes on is
; in the loaded program's prefix, at 0Ah; it is set here, and the loader's own stack is back a little later.
	.286p
	LOCALS
	INCLUDE	LOADER.INC

DOS_PARSE_NAME	EQU	2901h		; pass over separators in front
DOS_VERSION	EQU	30h
DOS_LOAD	EQU	4B01h
DOS_END		EQU	4C00h
DOS_END_CODE	EQU	4Dh
DOS_SET_PSP	EQU	50h
DOS_GET_PSP	EQU	51h

NO_FILE		EQU	2		; errors of DOS
NO_MEMORY	EQU	8

PSP_RETURN	EQU	0Ah		; in the program segment prefix: where DOS goes on after the program
PSP_STACK	EQU	2Eh		; the stack at the last call of DOS
PSP_FCB1	EQU	5Ch
PSP_FCB2	EQU	6Ch
PSP_TAIL	EQU	80h
PSP_BYTES	EQU	100h
PSP_SIZE	EQU	10h		; paragraphs

PROGRAM_LOADED	EQU	2		; programState
PROGRAM_ENDED	EQU	3

INIT_BYTES	EQU	8		; two far pointers, taskData and taskRegistersAt

	PUBLIC	programPrefix
	PUBLIC	serveInit, serveLoad, serveAttach, serveStart, serveEnd, serveOverlayHook, serveCall

SERVER_DATA	SEGMENT BYTE PUBLIC 'CODE'	; DEBUGGER.ASM
	EXTRN	servedTask:WORD, loaderPsp:WORD, loaderEnvironment:WORD, served:requestRegisters, programFunctions:WORD
	EXTRN	stopped:registers, programRegisters:DWORD, registersCopy:registers, taskRegisters:DWORD
	EXTRN	debuggedPsp:WORD, loadBlock:WORD, programStack:WORD, programStart:DWORD, loaderSP:WORD, loaderSS:WORD
	EXTRN	loaderDosStack:WORD, programPath:BYTE, loadStack:WORD, programState:WORD, pspBefore:WORD
	EXTRN	taskData:DWORD, taskRegistersAt:DWORD
SERVER_DATA	ENDS

	EXTRN	overlayHook:FAR, prepareVectors:FAR	; HOOKS.ASM
	EXTRN	sendRegisters:FAR, leaveDebugger:FAR, forgetProgram:FAR	; DEBUGGER.ASM
	EXTRN	_KERNEL_READ_LINEAR:FAR		; KERNEL.ASM

;
; The task's own prefix in DOS, which is the parent of the programs that it loads.  The kernel makes it when the task begins; the block
; of memory for it comes from DOS_ALLOC_HOOK (KERNEL.ASM), which gives out this one, so the loader knows where it is.
PROGRAM_PREFIX	SEGMENT PARA PUBLIC 'CODE'
programPrefix	DB	PSP_BYTES DUP (0)
PROGRAM_PREFIX	ENDS

; serveInit gives the task the address.  What it is for is not known; the IDE does not use it (serverBlock in LOADPROG.ASM)
SERVER_BLOCK	SEGMENT PARA PUBLIC 'CODE'
		DB	20h DUP (0)
SERVER_BLOCK	ENDS

PROGRAM_TEXT	SEGMENT BYTE PUBLIC 'CODE'
	ASSUME	CS:PROGRAM_TEXT, DS:SERVER_DATA

; server functions 1100h to 1106h; BX counts from the first one
serveProgram:
	shl	bx, 1
	call	programFunctions[bx]
	retf

; function 1100h: ES:DI two far pointers of the task, of which the second is where it wants the registers of the program.  Gives the
; addresses of the loader's data: DX:AX SERVER_BLOCK, CX:BX `stopped`, DI:SI registersCopy
serveInit:
	mov	si, offset served
	push	ds
	mov	ax, offset taskData
	push	ax
	mov	ax, INIT_BYTES
	push	ax
	xor	ax, ax
	push	ax
	push	[si].qDI
	push	[si].qES
	push	servedTask
	call	far ptr _KERNEL_READ_LINEAR
	add	sp, 0Eh
	les	ax, taskRegistersAt
	mov	word ptr taskRegisters, ax
	mov	word ptr taskRegisters+2, es
	mov	served.qAX, 0
	mov	served.qDX, SERVER_BLOCK
	mov	served.qBX, offset stopped
	mov	served.qCX, SERVER_DATA
	mov	served.qSI, offset registersCopy
	mov	served.qDI, SERVER_DATA
	ret

; function 1101h: ES:DI the program's path, CX its length; SI the task's prefix with the command line, DX its length.  AX as loadProgram
serveLoad:
	mov	si, offset served
	push	ds
	mov	ax, offset programPath
	push	ax
	push	[si].qCX
	xor	ax, ax
	push	ax
	push	[si].qDI
	push	[si].qES
	push	servedTask
	call	far ptr _KERNEL_READ_LINEAR
	add	sp, 0Eh
	mov	si, offset served
	push	PROGRAM_PREFIX
	mov	ax, PSP_TAIL
	push	ax
	push	[si].qDX
	xor	bx, bx
	push	bx
	push	ax
	push	[si].qSI
	push	servedTask
	call	far ptr _KERNEL_READ_LINEAR
	add	sp, 0Eh
	push	ds
	mov	ax, offset programPath
	push	ax
	call	far ptr loadProgram
	mov	served.qAX, ax
	ret

; function 1102h: the loaded program is to be debugged.  AX is the paragraph of its first segment
serveAttach:
	call	far ptr startDebugging
	mov	served.qAX, ax
	call	far ptr sendRegisters
	ret

; function 1103h: runs the loaded program to its end.  AX is its exit code
serveStart:
	call	far ptr startProgram
	mov	served.qAX, ax
	ret

; function 1104h: ends the debugged program
serveEnd:
	call	far ptr endProgram
	ret

; function 1105h: DX:AX the address of overlayHook, for the overlay manager of the program
serveOverlayHook:
	mov	served.qAX, offset overlayHook
	mov	served.qDX, seg overlayHook
	ret

; function 1106h: calls the real-mode function at DX:CX with AX, and gives its AX back
serveCall:
	mov	ax, served.qAX
	push	served.qDX
	push	served.qCX
	mov	bx, sp
	call	dword ptr ss:[bx]
	add	sp, 4
	mov	served.qAX, ax
	ret

; loadCommandLine(char far *arguments): puts the tail into the loader's own prefix, and makes the two file control blocks from
; it.  Not called here: the IDE does this in its own prefix, and serveLoad copies the tail
loadCommandLine:
	push	bp
	mov	bp, sp
	push	si
	push	di
	push	ds
	mov	es, loaderPsp
	mov	di, PSP_TAIL + 1
	lds	si, [bp+6]
	xor	cx, cx
	cld
@@copyTail:
	lodsb
	or	al, al
	je	@@tailEnd
	stosb
	inc	cx
	cmp	cx, 126
	jl	@@copyTail
@@tailEnd:
	mov	al, 13
	stosb
	mov	es:[PSP_TAIL], cl
	push	es
	pop	ds
	mov	si, PSP_TAIL + 1
	mov	di, PSP_FCB1
	mov	ax, DOS_PARSE_NAME
	int	21h
	mov	di, PSP_FCB2
	mov	ax, DOS_PARSE_NAME
	int	21h
	pop	ds
	pop	di
	pop	si
	pop	bp
	retf	4

keepDosStack:
	mov	es, loaderPsp
	mov	ax, es:[PSP_STACK]
	mov	loaderDosStack, ax
	mov	ax, es:[PSP_STACK+2]
	mov	loaderDosStack+2, ax
	ret

putDosStack:
	mov	es, loaderPsp
	mov	ax, loaderDosStack
	mov	es:[PSP_STACK], ax
	mov	ax, loaderDosStack+2
	mov	es:[PSP_STACK+2], ax
	ret

; int loadProgram(char far *path): 0; -2 not found, -4 not enough memory, -6 another error
loadProgram:
	push	bp
	mov	bp, sp
	push	si
	push	di
	mov	ah, DOS_GET_PSP
	int	21h
	mov	pspBefore, bx
	mov	bx, PROGRAM_PREFIX
	mov	ah, DOS_SET_PSP
	int	21h
	mov	bx, offset loadBlock
	push	ds
	pop	es
	mov	di, bx
	mov	dx, PROGRAM_PREFIX
	cld
	mov	ax, loaderEnvironment
	stosw
	mov	ax, PSP_TAIL
	stosw
	mov	ax, dx
	stosw
	mov	ax, PSP_FCB1
	stosw
	mov	ax, dx
	stosw
	mov	ax, PSP_FCB2
	stosw
	mov	ax, dx
	stosw
; The stack in the prefix was meant here, but DS is SERVER_DATA: these are two words of `served`.  Before DOS 2.10 they even go into
; the prefix
	push	word ptr ds:[PSP_STACK]
	push	word ptr ds:[PSP_STACK+2]
	mov	loaderSP, sp
	mov	loaderSS, ss
	mov	sp, offset loadStack
	lds	dx, [bp+6]
	mov	ax, DOS_LOAD
	int	21h
	mov	dx, SERVER_DATA
	mov	ds, dx
	cli
	mov	ss, loaderSS
	mov	sp, loaderSP
	sti
	pushf
	push	ax
	mov	ah, DOS_VERSION
	int	21h
	xchg	al, ah
	cmp	ax, 20Ah
	jge	@@dosKeepsIt
	mov	ax, PROGRAM_PREFIX
	mov	es, ax
	mov	ax, word ptr ds:[PSP_STACK]
	mov	es:[PSP_STACK], ax
	mov	ax, word ptr ds:[PSP_STACK+2]
	mov	es:[PSP_STACK+2], ax
@@dosKeepsIt:
	pop	ax
	popf
	pop	word ptr ds:[PSP_STACK+2]
	pop	word ptr ds:[PSP_STACK]
	jb	@@failed
	add	programStack, 2	; DOS has pushed AX for the program there
	call	keepDosStack
	mov	ax, 0
	jmp	short @@loaded
@@failed:
	xchg	dx, ax
	mov	ax, -2
	cmp	dl, NO_FILE
	je	@@loaded
	mov	al, -4
	cmp	dl, NO_MEMORY
	je	@@loaded
	mov	al, -6
@@loaded:
	pop	di
	pop	si
	pop	bp
	retf	4

; int startProgram(void): runs the loaded program to its end; the result is its exit code
startProgram:
	push	bp
	mov	bp, sp
	push	si
	push	di
	mov	ah, DOS_GET_PSP	; the loaded program's: DOS_LOAD has made it the current one
	int	21h
	call	putDosStack
	mov	loaderSS, ss
	mov	loaderSP, sp
	cli
	mov	ss, programStack+2
	mov	sp, programStack
	sti
	les	ax, programStart
	push	es
	push	ax
	mov	ds, bx
	mov	es, bx
	mov	word ptr ds:[PSP_RETURN], offset afterProgram
	mov	ds:[PSP_RETURN+2], cs
	retf

afterProgram:
	mov	ax, SERVER_DATA
	mov	ds, ax
	cli
	mov	ss, loaderSS
	mov	sp, loaderSP
	sti
	mov	bx, loaderPsp
	mov	ah, DOS_SET_PSP
	int	21h
	mov	ah, DOS_END_CODE
	int	21h
	pop	di
	pop	si
	pop	bp
	retf

; unsigned startDebugging(void): gives the loaded program to the debugger, with registers as DOS would
; start it; the result is the paragraph of its first segment
startDebugging:
	push	bp
	mov	bp, sp
	push	si
	push	di
	mov	ah, DOS_GET_PSP
	int	21h
	mov	debuggedPsp, bx
	les	di, programRegisters
	cld
	xor	ax, ax
	mov	cx, 7	; AX to BP
	rep	stosw
	mov	ax, bx
	stosw	; DS
	stosw	; ES
	mov	ax, word ptr programStart
	stosw
	mov	ax, word ptr programStart+2
	stosw
	pushf
	pop	ax
	stosw
	mov	ax, programStack
	stosw
	mov	ax, programStack+2
	stosw
	mov	es, bx
	mov	word ptr es:[PSP_RETURN], offset afterDebugged
	mov	es:[PSP_RETURN+2], cs
	push	bx
	call	prepareVectors
	mov	bx, loaderPsp
	mov	ah, DOS_SET_PSP
	int	21h
	mov	programState, PROGRAM_LOADED
	mov	ax, debuggedPsp
	add	ax, PSP_SIZE
	pop	di
	pop	si
	pop	bp
	retf

; the debugged program has ended by itself
; bug: SP is loaded from loadStack, not with its address.  The word there is the first one of taskRegisters.  The IDE has a variable
; with the address in this place
afterDebugged:
	mov	ax, SERVER_DATA
	mov	ds, ax
	cli
	mov	ss, ax
	mov	sp, loadStack
	sti
	mov	bx, loaderPsp
	mov	ah, DOS_SET_PSP
	int	21h
	mov	ah, DOS_END_CODE
	int	21h
	push	ax
	xor	ax, ax
	mov	debuggedPsp, ax
	call	leaveDebugger

; endProgram(void): ends the debugged program, if there is one, by a DOS_END in its name
endProgram:
	push	bp
	mov	bp, sp
	push	si
	push	di
	mov	bx, debuggedPsp
	or	bx, bx
	je	noProgram
	call	putDosStack
	push	bp
	mov	loaderSS, ss
	mov	loaderSP, sp
	mov	es, bx
	mov	word ptr es:[PSP_RETURN], offset ended
	mov	word ptr es:[PSP_RETURN+2], cs
	mov	ah, DOS_SET_PSP
	int	21h
	mov	ax, DOS_END
	int	21h

ended:
	mov	ax, SERVER_DATA
	mov	ds, ax
	cli
	mov	ss, loaderSS
	mov	sp, loaderSP
	sti
	mov	bx, loaderPsp
	mov	ah, DOS_SET_PSP
	int	21h
	pop	bp
	call	forgetProgram
	xor	ax, ax
	mov	debuggedPsp, ax
noProgram	label	near
	mov	programState, PROGRAM_ENDED
	pop	di
	pop	si
	pop	bp
	retf

; to the next paragraph
ifdef	TLINKX
	db	7 dup (0)
endif
ifdef	BCCX
	db	11 dup (0)
endif
ifdef	BCX
	db	13 dup (0)
endif
PROGRAM_TEXT	ENDS

SERVER_TABLES	SEGMENT BYTE PUBLIC 'CODE'
		DW	1100h, 1106h		; as in HOOKS.ASM
		DD	serveProgram
SERVER_TABLES	ENDS
	END
