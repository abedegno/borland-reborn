; td286l: 0000
; td286l part: 0000-0352
; td286l data: _DATA=0000 _EMUSEG=0604 _CRTSEG=0608 _BSS~061A _BSSEND~1688
; td286l bc30: 0000
; td286l bc30 part: 0000-033C
; td286l bc30 data: _DATA=0000 _CRTSEG=05EA _BSS~05FC _BSSEND~1818
; td286l bc30 opts: /ml /dBC30
; td286l bc30 assembler: 2.51
; C0REAL.ASM: the start-up module of TD286L, the real-mode program in front of TD286.EXE's protected-mode image, and
; the first module of its library's segment. It is the start-up module of Turbo C for the small data models (C0.ASM of
; Turbo C 1.5 is the nearest released source, and the labels are its labels where the code is the same;
; ../lib/C0.ASM is the variant that the protected-mode image has), with three things that the library's has not:
;   - the option -m<n> or /m<n> of the command line, read before anything else, sets the size of the stack to n KB
;     less one byte (40 at least, 64 at most), which in this model is the room that the near heap can grow into;
;   - _exit() tells TD386, the monitor of the 386's virtual mode, that the program ends (INT 0FFh with BX = 10h),
;     if the byte behind __8087 is set;
;   - a routine at the end takes an interrupt that is followed by one byte, and goes on in the routine whose address
;     is in a table of 128 words, counted backwards from its last word. The table holds NOPs in the file.
; So the module is the debugger's own, the one of the real-mode Turbo Debugger of that time, and not the library's.
; Inferred: that last sentence; the names of the labels that are not Turbo C's; the name _monitorRuns, which is
; Turbo Debugger's for such a byte; what the table is for (no instruction in this module stores to it).
; The assembler: Turbo Assembler 1.01 gives these bytes (proved). Nothing here shows the number of passes: the data
; stand in front of the code, so no length of a text is used before it is known, where ../lib/C0.ASM has NOPs.
; Borland built C0 with Microsoft's assembler (BUILD-C0.BAT of Turbo C 1.5), which was not tried.

_TEXT	SEGMENT	BYTE PUBLIC 'CODE'
_TEXT	ENDS
_DATA	SEGMENT	PARA PUBLIC 'DATA'
_DATA	ENDS
_EMUSEG	SEGMENT	WORD COMMON 'DATA'
_EMUSEG	ENDS
_CRTSEG	SEGMENT	WORD COMMON 'DATA'
_CRTSEG	ENDS
_CVTSEG	SEGMENT	WORD PUBLIC 'DATA'
_CVTSEG	ENDS
_SCNSEG	SEGMENT	WORD PUBLIC 'DATA'
_SCNSEG	ENDS
_BSS	SEGMENT	WORD PUBLIC 'BSS'
_BSS	ENDS
_BSSEND	SEGMENT	BYTE PUBLIC 'BSSEND'
_BSSEND	ENDS
_STACK	SEGMENT	PARA STACK 'STACK'		; proved by the header; the program sets its stack itself
	DB	80h DUP (?)
_STACK	ENDS

DGROUP	GROUP	_DATA, _EMUSEG, _CRTSEG, _CVTSEG, _SCNSEG, _BSS, _BSSEND
	ASSUME	CS:_TEXT, DS:DGROUP

	EXTRN	_main:FAR, __setargv:FAR, __setenvp:FAR, _exit:FAR
	EXTRN	__stklen:WORD, __heaplen:WORD

PSPHigh		EQU	2			; the program segment prefix: the segment behind the program's memory,
PSPEnv		EQU	2Ch			; the environment's segment,
PSPCmd		EQU	80h			; and the command tail
MINSTACK	EQU	100h			; bytes

DOS		EQU	21h
DOS_SET_VECTOR	EQU	25h
DOS_VERSION	EQU	30h
DOS_GET_VECTOR	EQU	35h
DOS_WRITE	EQU	40h
DOS_SET_BLOCK	EQU	4Ah
DOS_EXIT	EQU	4Ch
STDERR		EQU	2
MONITOR		EQU	0FFh			; TD386's interrupt
MONITOR_END	EQU	10h			; its function, in BX: the program ends
LEAST_KB	EQU	40			; what -m may give
MOST_KB		EQU	64
ROUTINES	EQU	128			; in the table of TakeRoutine

; the lengths of the texts: known here where the code uses them. In 3.0's module they are not, as in ../lib/C0.ASM, and the assembler left a
; NOP at each use
LENGTHS	MACRO
lgth_CopyRight	EQU	end_CopyRight - CopyRight
lgth_NullCheck	EQU	end_NullCheck - NullCheck
lgth_ZeroDivMSG	EQU	end_ZeroDivMSG - ZeroDivMSG
lgth_abortMSG	EQU	end_abortMSG - abortMSG
	ENDM

; ---- the data, in front of the code. The copyright text must not be moved or changed without changing
; the check for null pointers
_DATA	SEGMENT
CopyRight	DB	4 DUP (0)
		DB	'Turbo-C - Copyright (c) 1987 Borland Intl.', 0
end_CopyRight	LABEL	BYTE
IFNDEF BC30
CheckSum	EQU	0D36h
ENDIF
NullCheck	DB	'Null pointer assignment', 13, 10
end_NullCheck	LABEL	BYTE
ZeroDivMSG	DB	'Divide error', 13, 10
end_ZeroDivMSG	LABEL	BYTE
abortMSG	DB	'Abnormal program termination', 13, 10
end_abortMSG	LABEL	BYTE

	PUBLIC	_ZeroDivVector, __argc, __argv, _environ, __envLng, __envseg, __envSize, __psp
	PUBLIC	__version, __osmajor, __osminor, _errno, __8087, _monitorRuns
	PUBLIC	___heapbase, ___brklvl, ___heaptop, __heapbase, __brklvl, __heaptop
_ZeroDivVector	DD	0
__argc		DW	0
__argv		DW	0
_environ	DW	0
__envLng	DW	0
__envseg	DW	0
__envSize	DW	0
__psp		DW	0
__version	LABEL	WORD
__osmajor	DB	0
__osminor	DB	0
_errno		DW	0
__8087		DW	0
_monitorRuns	DB	0			; the program runs under TD386: _exit() tells it of the end

; memory
___heapbase	DW	DGROUP:edata@
___brklvl	DW	DGROUP:edata@
___heaptop	DW	DGROUP:edata@
__heapbase	DD	0
__brklvl	DD	0
__heaptop	DD	0
_DATA	ENDS
IFNDEF BC30
	LENGTHS
ENDIF

_TEXT	SEGMENT

; At the start DS and ES point to the program segment prefix.
STARTX	PROC	NEAR
	mov	dx, DGROUP
	mov	cs:DGROUP@, dx
	mov	ah, DOS_VERSION
	int	DOS
	mov	bp, ds:[PSPHigh]
	mov	bx, ds:[PSPEnv]
	mov	ds, dx
	mov	__version, ax
	mov	__psp, es
	mov	__envseg, bx
	mov	WORD PTR __heaptop + 2, bp
	mov	__8087, -1

	; capture "Divide error"
	call	CaptureZero

	; Look for a "87" environment variable, and use this loop to count the environment variables and to
	; compute the environment's size. A variable ends with a 0, and a variable of no length ends the
	; environment, which cannot be more than 32 KB.
	les	di, DWORD PTR __envLng
	mov	ax, di
	mov	bx, ax
	mov	cx, 7FFFh
IsIt87Var:
	cmp	WORD PTR es:[di], '78'
	jne	GetVarLng
	mov	dx, es:[di+2]
	cmp	dl, '='
	jne	GetVarLng
	and	dh, NOT ' '
	inc	__8087
	cmp	dh, 'Y'
	jne	GetVarLng
	inc	__8087
GetVarLng:
	repnz	scasb
	jcxz	InitFailed			; a bad environment
	inc	bx				; bx = number of variables
IFNDEF BC30					; without this it looks at the first variable only
	cmp	es:[di], al
	jne	IsIt87Var
ENDIF
	or	ch, 10000000b
	neg	cx
	mov	__envLng, cx
	mov	cx, 1
	shl	bx, cl
	add	bx, 8
	and	bx, NOT 7
	mov	__envSize, bx

IFNDEF BC30
	; install the floating point software
	push	cs				; as a far call
	call	ds:[__emu1st]
ENDIF

	; the option -m<n> or /m<n>, when it is the first one: n KB for the stack. cx = characters left
	mov	es, __psp
	mov	si, PSPCmd
	lods	BYTE PTR es:[si]
	cbw
	mov	cx, ax
NextCharacter:
	jcxz	NoOption
	dec	cx
	lods	BYTE PTR es:[si]
	cmp	al, ' '
	je	NextCharacter
	cmp	al, '-'
	je	Option
	cmp	al, '/'
	jne	NoOption
Option:
	jcxz	NoOption
	lods	BYTE PTR es:[si]
	dec	cx
	cmp	al, 'm'
	je	Number
SkipOption:					; another option: on to the next word
	jcxz	NoOption
	lods	BYTE PTR es:[si]
	dec	cx
	cmp	al, ' '
	je	NextCharacter
	jmp	SkipOption
Number:
	xor	bx, bx
NextDigit:
	lods	BYTE PTR es:[si]
	sub	al, '0'
	cmp	al, 0
	jl	EndOfNumber
	cmp	al, 9
	jg	EndOfNumber
	cbw
	shl	bx, 1				; bx = 10 * bx + the digit
	jc	TooLarge
	mov	dx, bx
	shl	bx, 1
	jc	TooLarge
	shl	bx, 1
	jc	TooLarge
	add	bx, dx
	jc	TooLarge
	add	bx, ax
	jc	TooLarge
	jmp	NextDigit

; all errors of the start arrive here
InitFailed:
	jmp	NEAR PTR _abort

TooLarge:
	mov	bx, 0
EndOfNumber:
	cmp	bx, MOST_KB
	ja	TooLarge
	cmp	bx, 0
	je	InBytes
	cmp	bx, LEAST_KB
	jae	InBytes
	mov	bx, LEAST_KB
InBytes:
	mov	cl, 10
	shl	bx, cl
	dec	bx				; no number, 0 or too much: 0FFFFh, all that there can be
	cmp	bx, 0
	je	NoOption
	mov	__stklen, bx
NoOption:

	; Determine the amount of memory that we need to keep
	mov	dx, ds
	sub	bp, dx				; bp = remaining size in paragraphs
	mov	di, __stklen			; di = requested stack size
	mov	bx, MINSTACK
	cmp	di, bx
	ja	AskedStackOK
	mov	di, bx
AskedStackOK:
	add	bx, OFFSET DGROUP:edata@
	jb	InitFailed			; the data segment can not be more than 64 KB
	add	di, OFFSET DGROUP:edata@
	jb	AllOfIt
	add	di, __heaplen
	jnb	InParagraphs
AllOfIt:
	mov	di, __stklen
InParagraphs:
	mov	cl, 4
	shr	di, cl
	inc	di				; di = what is wanted, in paragraphs
	shr	bx, cl
	inc	bx				; bx = the least that will do
	cmp	bp, di
	ja	ExcessOfMemory
	cmp	bp, bx
	mov	di, bp				; less is there: all of it is taken
	ja	ExcessOfMemory
ExcessOfMemory:
	mov	bx, di
	add	bx, dx
	mov	WORD PTR __heapbase + 2, bx
	mov	WORD PTR __brklvl + 2, bx
	mov	ax, __psp
	sub	bx, ax
	mov	es, ax
	mov	ah, DOS_SET_BLOCK
	int	DOS

	; the stack is the top of the data
	shl	di, cl
	mov	ss, dx
	mov	sp, di

IFDEF BC30
	call	__setargv			; before the data are cleared, so it keeps nothing there
ENDIF

	; clear the uninitialised data
	xor	ax, ax
	mov	es, cs:DGROUP@
	mov	di, OFFSET DGROUP:bdata@
	mov	cx, OFFSET DGROUP:edata@
	sub	cx, di
	rep	stosb

; exit(main(argc, argv, environ))
IFNDEF BC30
	call	__setargv
	call	__setenvp
ENDIF
	push	_environ
	push	__argv
	push	__argc
	xor	bp, bp
	call	_main
	push	ax
	call	_exit
STARTX	ENDP

; _exit(code): ends the program at once
	PUBLIC	__exit
__exit	PROC	FAR
	mov	ds, cs:DGROUP@
IFDEF BC30
	call	FAR PTR __restorezero		; the assembler makes PUSH CS, a near call and a NOP of it
ELSE
	push	cs				; as a far call
	call	NEAR PTR __restorezero

	; restore the vectors that __emu1st took
	push	cs				; as a far call
	call	ds:[__emuLast]
ENDIF

	; a changed copyright text means that something was stored through a null pointer
	xor	ax, ax
	mov	si, ax
	mov	cx, lgth_CopyRight
	cld
ComputeChecksum:
	add	al, [si]
	adc	ah, 0
	inc	si
	loop	ComputeChecksum
	sub	ax, CheckSum
	jz	ExitToDOS
	mov	cx, lgth_NullCheck
	mov	dx, OFFSET DGROUP:NullCheck
	call	ErrorDisplay
ExitToDOS:
	mov	bp, sp
	cmp	_monitorRuns, 0
	je	NoMonitor
	mov	bx, MONITOR_END
	int	MONITOR
NoMonitor:
	mov	ah, DOS_EXIT
	mov	al, [bp+4]
	int	DOS
__exit	ENDP

; ---- the "Divide error" interrupt
ZeroDivision	PROC	FAR
	mov	cx, lgth_ZeroDivMSG
	mov	dx, OFFSET DGROUP:ZeroDivMSG
	jmp	SHORT MsgExit3
ZeroDivision	ENDP

CaptureZero	PROC	NEAR
	push	ds
	mov	ax, DOS_GET_VECTOR SHL 8
	int	DOS
	mov	WORD PTR _ZeroDivVector, bx
	mov	WORD PTR _ZeroDivVector + 2, es
	mov	ax, DOS_SET_VECTOR SHL 8
	mov	dx, cs
	mov	ds, dx
	mov	dx, OFFSET ZeroDivision
	int	DOS
	pop	ds
	ret
CaptureZero	ENDP

	PUBLIC	__restorezero
__restorezero	PROC	FAR
	push	ds
	mov	ax, DOS_SET_VECTOR SHL 8
	lds	dx, _ZeroDivVector
	int	DOS
	pop	ds
	ret
__restorezero	ENDP

; ---- what the tables call when no module has put its own routine there
IFNDEF BC30
NoEmulator	PROC	FAR
	mov	__8087, 0
	ret
NoEmulator	ENDP
ENDIF

NoConsole	PROC	FAR
	ret
NoConsole	ENDP

; writes the cx bytes at ds:dx to the standard error file
ErrorDisplay	PROC	NEAR
	mov	ah, DOS_WRITE
	mov	bx, STDERR
	int	DOS
	ret
ErrorDisplay	ENDP

	PUBLIC	_abort
_abort	PROC	FAR
	mov	cx, lgth_abortMSG
	mov	dx, OFFSET DGROUP:abortMSG
MsgExit3:
	mov	ds, cs:DGROUP@
	call	ErrorDisplay
	mov	ax, 3
	push	ax
	push	cs				; as a far call
	call	NEAR PTR __exit			; _exit(3)
_abort	ENDP

; ---- An interrupt handler: the byte behind the INT instruction is the number of a routine, and the handler goes on
; there as if the routine had been called near from behind that byte, with the flags of before the interrupt. On
; the stack are BX and BP, then the return address and the flags that the interrupt has pushed; the words are moved
; so that the flags come off first, with POPF, and RET takes the routine's address, which leaves the address behind
; the byte for the routine's own return. Number n is the n-th word before Routine0
	PUBLIC	TakeRoutine
TakeRoutine	PROC	NEAR
	sti
	push	bx
	push	bp
	mov	bp, sp
	push	es
	mov	bx, [bp+4]			; the offset behind the INT
	xchg	bx, [bp+6]			; its segment
	xchg	bx, [bp+8]			; the flags
	xchg	bx, [bp+2]			; bx as it was
	mov	[bp+4], bx
	les	bx, [bp+6]
	inc	WORD PTR [bp+6]			; past the byte
	mov	bl, es:[bx]
	mov	bh, 0
	shl	bx, 1
	neg	bx
	mov	bx, cs:[bx+Routine0]
	xchg	bx, [bp+4]
	pop	es
	pop	bp
	popf
	ret
TakeRoutine	ENDP

IFNDEF BC30
	nop					; the table is on an even address
ENDIF
	DW	(ROUTINES - 1) DUP (9090h)	; NOPs in the file
Routine0	DW	9090h			; number 0 is the last word

	PUBLIC	DGROUP@
DGROUP@	DW	0				; DGROUP, for code that has lost DS
_TEXT	ENDS

IFNDEF BC30
_EMUSEG	SEGMENT
__emu1st	DW	NoEmulator
__emuLast	DW	NoEmulator
_EMUSEG	ENDS
ENDIF

_CRTSEG	SEGMENT
__crt1st	DW	NoConsole
_CRTSEG	ENDS

_CVTSEG	SEGMENT
	PUBLIC	__RealCvtVector
__RealCvtVector	LABEL	WORD
_CVTSEG	ENDS

_SCNSEG	SEGMENT
	PUBLIC	__ScanTodVector
__ScanTodVector	LABEL	WORD
_SCNSEG	ENDS

_BSS	SEGMENT
bdata@	LABEL	BYTE
_BSS	ENDS

_BSSEND	SEGMENT
edata@	LABEL	BYTE
_BSSEND	ENDS
IFDEF BC30
	LENGTHS
CheckSum	EQU	0D36h
ENDIF
	END	STARTX
