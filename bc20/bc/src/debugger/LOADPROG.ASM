; /* target: seg039 */
; /* place: LOADPROG_TEXT seg039:0001 */
; /* place: _DATA DS:2594 */
; /* place: _BSS DS:9E80 */
; /* opts: /mu */
; LOADPROG.ASM: loading a program, starting it, and ending it.  The IDE loads every program itself (INT 21h,
; 4B01h: load, do not start), the user's program for the debugger as well as others that it only runs.
;
; DOS keeps in every program's prefix, at 2Eh, the stack of the program's last call.  When a loaded
; program ends, DOS goes on with the stack of the IDE's prefix, and that must be the one of the load.  So
; keepDosStack and putDosStack save the two words and bring them back.  The address where DOS goes on is
; in the loaded program's prefix, at 0Ah; it is set here, and the IDE's own stack is back a little later.
;
; In BCX.OVY, the protected-mode IDE, haveExtended is set and BCX.EXE does all this in real mode (BCXSERV.INC).
;
; All functions are far and pascal, and called from C.

ifdef	BCX
	INCLUDE	BCXSERV.INC
SERVED		MACRO	real			; to the label REAL when the IDE runs without the loader
	cmp	haveExtended, 0
	je	real
	ENDM
endif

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
PSP_SIZE	EQU	10h		; paragraphs

PROGRAM_LOADED	EQU	2		; DEBUG_PROGRAM_STATE
PROGRAM_ENDED	EQU	3

DGROUP	GROUP	_DATA, _BSS

_OVRDATA_	SEGMENT	PARA PUBLIC 'OVRINFO'	; the overlay manager's data
	EXTRN	OVR_EXT_MEMORY_END:WORD
_OVRDATA_	ENDS
_OVRGROUP_	GROUP	_OVRDATA_

_DATA	SEGMENT	WORD PUBLIC 'DATA'
	EXTRN	ENVIRONMENT_SEG:WORD, PROGRAM_PSP:WORD, DEBUG_PROGRAM_STATE:WORD
	EXTRN	debuggerStack:WORD	; SP for the load and after the debugged program
	EXTRN	programRegisters:DWORD	; to its registers: AX to BP, DS, ES, IP, CS, flags, SP, SS
ifdef	BCX
	EXTRN	haveExtended:BYTE, programKept:WORD, stopped:WORD
endif

	PUBLIC	debuggedPsp
debuggedPsp	DW	0			; the debugged program's prefix, or 0
ifdef	BCX
ourData		DD	programKept, stopped	; for SERVE_INIT, which uses only the second one: the registers go there
endif
_DATA	ENDS

_BSS	SEGMENT	WORD PUBLIC 'BSS'
; the parameter block of DOS_LOAD
loadBlock	LABEL	WORD
		DW	7 DUP (?)	; environment; tail; first and second file control block
programSP	DW	?		; from here on DOS fills it in
programSS	DW	?
programStart	DD	?

ownSP		DW	?		; the IDE's, while the program has the machine
dosStack	DW	2 DUP (?)	; from the IDE's prefix
ifdef	BCX
	PUBLIC	serverBlock, serverRegisters, serverCopy
; the loader's data, from SERVE_INIT
serverBlock	DD	?		; 20h bytes
serverRegisters	DD	?		; the program's registers
serverCopy	DD	?		; room for them once more
endif
ifndef	BCX
	PUBLIC	programRoom
programRoom	DD	?		; for PROGRESS.C and DEBUGRUN.C: the free memory before the program was loaded
else
	EXTRN	programRoom:DWORD	; not of this module: in BCX.OVY it lies in front of MENU.C's data, and this data elsewhere
endif
_BSS	ENDS

	EXTRN	prepareVectors:FAR
	EXTRN	forgetProgram:FAR
	EXTRN	leaveDebugger:FAR	; with the exit code; does not return

LOADPROG_TEXT	SEGMENT	BYTE PUBLIC 'CODE'
	ASSUME	CS:LOADPROG_TEXT, DS:DGROUP

	PUBLIC	loadCommandLine, loadProgram, startProgram, startDebugging, endProgram

; loadCommandLine(char far *arguments): puts the tail into the IDE's own prefix, where loadProgram's
; block points to, and makes the two file control blocks from it.
loadCommandLine	PROC	FAR
	push	bp
	mov	bp, sp
	push	si
	push	di
	push	ds
	mov	es, PROGRAM_PSP
	mov	di, PSP_TAIL + 1
	lds	si, [bp+6]
	xor	cx, cx
	cld
copyTail:
	lodsb
	or	al, al
	je	tailEnd
	stosb
	inc	cx
ifdef	TC101
	jmp	short copyTail			; nothing stops a tail that is too long for the prefix
else
	cmp	cx, 126
	jl	copyTail
endif
tailEnd:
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
	ret	4
loadCommandLine	ENDP

keepDosStack	PROC	NEAR
	mov	es, PROGRAM_PSP
	mov	ax, es:[PSP_STACK]
	mov	dosStack, ax
	mov	ax, es:[PSP_STACK+2]
	mov	dosStack+2, ax
	ret
keepDosStack	ENDP

putDosStack	PROC	NEAR
	mov	es, PROGRAM_PSP
	mov	ax, dosStack
	mov	es:[PSP_STACK], ax
	mov	ax, dosStack+2
	mov	es:[PSP_STACK+2], ax
	ret
putDosStack	ENDP

ifdef	BCX
; asks the loader where its data are
initServer	PROC	NEAR
	push	ds
	pop	es
	mov	di, OFFSET DGROUP:ourData
	mov	bx, SERVE_INIT
	int	SERVER
	mov	WORD PTR serverBlock, ax
	mov	WORD PTR serverBlock+2, dx
	mov	WORD PTR serverRegisters, bx
	mov	WORD PTR serverRegisters+2, cx
	mov	WORD PTR serverCopy, si
	mov	WORD PTR serverCopy+2, di
	ret
initServer	ENDP
endif

; int loadProgram(char far *path): 0; -2 not found, -4 not enough memory, -6 another error
loadProgram	PROC	FAR
	push	bp
	mov	bp, sp
ifdef	BCX
	SERVED	loadHere
	push	si
	push	di
	call	initServer
	les	di, [bp+6]
	mov	cx, 0FFFFh
	cld
	xor	al, al
	repne	scasb
	neg	cx			; the length with the 0, and one more
	les	di, [bp+6]
	push	ds
	mov	ds, PROGRAM_PSP
	mov	si, ds			; the command line that loadCommandLine has made
	mov	dl, ds:[PSP_TAIL]
	pop	ds
	xor	dh, dh
	inc	dx			; for the count, the 13 at the end, and one more
	inc	dx
	inc	dx
	mov	bx, SERVE_LOAD
	int	SERVER
	pop	di
	pop	si
	pop	bp
	ret	4
loadHere:
endif
	push	si
	push	di
	mov	bx, OFFSET DGROUP:loadBlock
	push	ds
	pop	es
	mov	di, bx
	mov	dx, PROGRAM_PSP
	cld
	mov	ax, ENVIRONMENT_SEG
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
; bug (read, not run): the stack in the prefix was meant here, but DS is DGROUP: these are two words of the
; overlay manager, which has its end of extended memory there.  Before DOS 2.10 they even go into the prefix.
	ASSUME	DS:_OVRGROUP_
	push	OVR_EXT_MEMORY_END
	push	OVR_EXT_MEMORY_END+2
	ASSUME	DS:DGROUP
	mov	ownSP, sp
	mov	sp, debuggerStack
	lds	dx, [bp+6]
	mov	ax, DOS_LOAD
	int	21h
	mov	dx, DGROUP
	mov	ds, dx
	cli
	mov	ss, dx
	mov	sp, ownSP
	sti
	pushf
	push	ax
	mov	ah, DOS_VERSION
	int	21h
	xchg	al, ah
	cmp	ax, 20Ah
	jge	dosKeepsIt
	mov	es, PROGRAM_PSP
	ASSUME	DS:_OVRGROUP_
	mov	ax, OVR_EXT_MEMORY_END
	mov	es:[PSP_STACK], ax
	mov	ax, OVR_EXT_MEMORY_END+2
	ASSUME	DS:DGROUP
	mov	es:[PSP_STACK+2], ax
dosKeepsIt:
	pop	ax
	popf
	ASSUME	DS:_OVRGROUP_
	pop	OVR_EXT_MEMORY_END+2
	pop	OVR_EXT_MEMORY_END
	ASSUME	DS:DGROUP
	jb	failed
	add	programSP, 2		; DOS has pushed AX for the program there
	call	keepDosStack
	mov	ax, 0
	jmp	SHORT loaded
failed:
	xchg	dx, ax
	mov	ax, -2
	cmp	dl, NO_FILE
	je	loaded
	mov	al, -4
	cmp	dl, NO_MEMORY
	je	loaded
	mov	al, -6
loaded:
	pop	di
	pop	si
	pop	bp
	ret	4
loadProgram	ENDP

; int startProgram(void): runs the loaded program to its end; the result is its exit code, with how it ended in
; the high byte
startProgram	PROC	FAR
ifdef	BCX
	SERVED	startHere
	push	si
	push	di
	call	initServer
	mov	bx, SERVE_START
	int	SERVER
	pop	di
	pop	si
	ret
startHere:
endif
	push	bp
	mov	bp, sp
	push	si
	push	di
	mov	ah, DOS_GET_PSP		; the loaded program's: DOS_LOAD has made it the current one
	int	21h
	call	putDosStack
	mov	ownSP, sp
	cli
	mov	ss, programSS
	mov	sp, programSP
	sti
	les	ax, programStart
	push	es
	push	ax
	mov	ds, bx
	mov	es, bx
	mov	WORD PTR ds:[PSP_RETURN], OFFSET afterProgram
	mov	ds:[PSP_RETURN+2], cs
	ret				; to the program

afterProgram:
	mov	ax, DGROUP
	mov	ds, ax
	cli
	mov	ss, ax
	mov	sp, ownSP
	sti
	mov	ah, DOS_END_CODE
	int	21h
	pop	di
	pop	si
	pop	bp
	ret
startProgram	ENDP

; unsigned startDebugging(void): gives the loaded program to the debugger, with registers as DOS would
; start it; the result is the paragraph of its first segment
startDebugging	PROC	FAR
ifdef	BCX
	SERVED	debugHere
	push	si
	push	di
	call	initServer
	mov	bx, SERVE_ATTACH
	int	SERVER
	mov	DEBUG_PROGRAM_STATE, PROGRAM_LOADED
	pop	di
	pop	si
	ret
debugHere:
endif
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
	mov	cx, 7			; AX to BP
	rep	stosw
	mov	ax, bx
	stosw				; DS
	stosw				; ES
	mov	ax, WORD PTR programStart
	stosw
	mov	ax, WORD PTR programStart+2
	stosw
	pushf
	pop	ax
	stosw
	mov	ax, programSP
	stosw
	mov	ax, programSS
	stosw
	mov	es, bx
	mov	WORD PTR es:[PSP_RETURN], OFFSET afterDebugged
	mov	es:[PSP_RETURN+2], cs
	push	bx
	call	prepareVectors
	mov	bx, PROGRAM_PSP
	mov	ah, DOS_SET_PSP
	int	21h
	mov	DEBUG_PROGRAM_STATE, PROGRAM_LOADED
	mov	ax, debuggedPsp
	add	ax, PSP_SIZE
	pop	di
	pop	si
	pop	bp
	ret

afterDebugged:				; the debugged program has ended by itself
	mov	ax, DGROUP
	mov	ds, ax
	cli
	mov	ss, ax
	mov	sp, debuggerStack
	sti
	mov	ah, DOS_END_CODE
	int	21h
	push	ax
	call	forgetProgram
	xor	ax, ax
	mov	debuggedPsp, ax
	call	leaveDebugger
startDebugging	ENDP

; endProgram(void): ends the debugged program, if there is one, by a DOS_END in its name
endProgram	PROC	FAR
ifdef	BCX
	SERVED	endHere
	push	si
	push	di
	mov	bx, SERVE_END
	int	SERVER
	cmp	bx, 5			; the loader's request to forget the program; there is no other here
	jne	@@ended
	call	forgetProgram
	mov	bx, REQUEST_DONE
	int	SERVER
@@ended:
	mov	DEBUG_PROGRAM_STATE, PROGRAM_ENDED
	pop	di
	pop	si
	ret
endHere:
endif
	push	bp
	mov	bp, sp
	push	si
	push	di
	mov	bx, debuggedPsp
	or	bx, bx
	je	noProgram
	call	putDosStack
	push	bp
	mov	ownSP, sp
	mov	es, bx
	mov	WORD PTR es:[PSP_RETURN], OFFSET ended
	mov	es:[PSP_RETURN+2], cs
	mov	ah, DOS_SET_PSP
	int	21h
	mov	ax, DOS_END
	int	21h
ended:
	mov	ax, DGROUP
	mov	ds, ax
	cli
	mov	ss, ax
	mov	sp, ownSP
	sti
	pop	bp
	call	forgetProgram
	xor	ax, ax
	mov	debuggedPsp, ax
noProgram:
	mov	DEBUG_PROGRAM_STATE, PROGRAM_ENDED
	pop	di
	pop	si
	pop	bp
	ret
endProgram	ENDP

LOADPROG_TEXT	ENDS
	END
