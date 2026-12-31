; td286: seg001
; td286 bc30: seg001
; td286 part: 0000-018E
; td286 bc30 part: 0000-018E
; td286 bc30 data: _DATA=0000 _EMUSEG=938E _CRTSEG~9392 _BSS~9394 _BSSEND~B7DC
; td286 bc30 selectors: _CRTSEG=0DAF
; td286 data: _DATA=0000 _EMUSEG=85A0 _CRTSEG~85A4 _BSS~85A6 _BSSEND~A46E
; td286 selectors: _CRTSEG=0CFF
; C0.ASM: the start-up module, the first of the library's segment. It is the medium model's module of Turbo C 2.0
; (C0.ASM of Turbo C 1.5 is the nearest released source, and the labels are its labels), changed for a program
; that A.I. Architects' kernel runs in protected mode:
;   - the code segment cannot be written, so the word that holds DGROUP for the handlers, DGROUP@, is in the data;
;   - the kernel gives the memory, so nothing is computed from the PSP and nothing is given back to DOS. The stack is
;     the top of DGROUP. One request to the kernel, INT 21h with AH = E8h, gives the first block of the far heap;
;   - the library's modules have a segment each, so the console's start-up routine cannot be called near through
;     __crt1st: unless that is still the dummy here, it is called far by its name;
;   - the texts have one more, "No space for margin"; no instruction was found that names it.
; Each segment has a selector of its own in this program, also those of DGROUP. The instruction that loads _CRTSEG's
; has 0CFFh, one of three selectors for the paragraph where _EMUSEG and _CRTSEG lie; the line `td286 selectors'
; gives it to the check, which cannot know which of the three is whose.
; The segment _STACK, 80h bytes as in Borland's module, is proved by the header of the program: its SS is a selector
; for the paragraph behind _BSSEND and its SP 80h. The module itself sets the stack pointer to the top of DGROUP.
; Inferred: what the kernel's request asks (a new selector, in AX, for CX:DX bytes: so TKERNEL's source says of its
; own function E8h, and that kernel is a relative of this one); the names of the two variables behind __heaptop
; and of the console's routine, which are not Borland's.
; The assembler made one pass: a constant that is defined further down left a NOP behind the instruction, and so
; did the jump over InitFailed. Turbo Assembler 1.01 gives these bytes; Borland built C0 with Microsoft's assembler
; (BUILD-C0.BAT of Turbo C 1.5), which was not tried.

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
_STACK	SEGMENT	PARA STACK 'STACK'
	DB	80h DUP (?)
_STACK	ENDS

DGROUP	GROUP	_DATA, _EMUSEG, _CRTSEG, _CVTSEG, _SCNSEG, _BSS, _BSSEND
	ASSUME	CS:_TEXT, DS:DGROUP

	EXTRN	_main:FAR, __setargv:FAR, __setenvp:FAR, _exit:FAR
	EXTRN	__c0crtinit:FAR			; the console's start-up routine

PSPEnv		EQU	2Ch			; the environment's segment in the program segment prefix

DOS		EQU	21h
DOS_SET_VECTOR	EQU	25h
DOS_VERSION	EQU	30h
DOS_GET_VECTOR	EQU	35h
DOS_WRITE	EQU	40h
DOS_EXIT	EQU	4Ch
KERNEL_MEMORY	EQU	0E8h			; the kernel's; AL = 0: a new selector, in AX, for CX:DX bytes
FIRST_BLOCK	EQU	8000h			; bytes of the far heap's first block
STDERR		EQU	2

_TEXT	SEGMENT

; At the start DS and ES point to the program segment prefix.
STARTX	PROC	NEAR
	sti
	mov	dx, DGROUP
	mov	ah, DOS_VERSION
	int	DOS
	mov	bx, ds:[PSPEnv]
	mov	ds, dx
	mov	DGROUP@, dx
	mov	__version, ax
	mov	__psp, es
	mov	__envseg, bx

	; the stack is the top of the data
	mov	ax, DGROUP
	mov	ss, ax
	mov	sp, 0FFFEh

	mov	al, 0
	xor	cx, cx
	mov	dx, FIRST_BLOCK
	mov	ah, KERNEL_MEMORY
	int	DOS
	mov	WORD PTR firstBlock + 2, ax
	mov	WORD PTR firstBlock, 0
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
	cmp	es:[di], al
	jne	IsIt87Var
	or	ch, 10000000b
	neg	cx
	mov	__envLng, cx
	mov	cx, 1
	shl	bx, cl
	add	bx, 8
	and	bx, NOT 7
	mov	__envSize, bx

	; install the floating point software
	push	cs				; as a far call
	call	ds:[__emu1st]
	jmp	PrepareMain

; all errors of the start arrive here
InitFailed:
	jmp	NEAR PTR _abort

PrepareMain:
	call	__setargv
	call	__setenvp

	; clear the uninitialised data
	push	ds
	mov	ax, DGROUP
	mov	ds, ax
	xor	ax, ax
	mov	es, DGROUP@
	pop	ds
	mov	di, OFFSET DGROUP:bdata@
	mov	cx, OFFSET DGROUP:edata@
	sub	cx, di
	rep	stosb

	; set up the console: near when no module has replaced the dummy, else far in the module's own segment
	push	ds
	push	ax
	mov	ax, _CRTSEG
	mov	ds, ax
	ASSUME	DS:_CRTSEG
	lea	ax, NoConsole
	cmp	ax, __crt1st
	jne	HasConsole
	pop	ax
	push	cs				; as a far call
	call	WORD PTR __crt1st
	pop	ds
	jmp	CallMain
HasConsole:
	pop	ax
	pop	ds
	ASSUME	DS:DGROUP
	call	__c0crtinit

; exit(main(argc, argv, environ))
CallMain:
	push	_environ
	push	__argv
	push	__argc
	call	_main
	push	ax
	call	_exit
STARTX	ENDP

; _exit(code): ends the program at once
	PUBLIC	__exit
__exit	PROC	FAR
	mov	ax, DGROUP
	mov	ds, ax
	mov	ds, DGROUP@
	call	FAR PTR __restorezero

	; restore the vectors that __emu1st took
	push	cs				; as a far call
	call	ds:[__emuLast]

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
NoEmulator	PROC	FAR
	mov	__8087, 0
	ret
NoEmulator	ENDP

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
	mov	ax, DGROUP
	mov	ds, ax
	mov	ds, DGROUP@
	call	ErrorDisplay
	mov	ax, 3
	push	ax
	call	__exit				; _exit(3)
_abort	ENDP
_TEXT	ENDS

; ---- the data. The copyright text must not be moved or changed without changing the check for null pointers
_DATA	SEGMENT
CopyRight	DB	4 DUP (0)
		DB	'Turbo-C - Copyright (c) 1987 Borland Intl.', 0
lgth_CopyRight	EQU	$ - CopyRight
CheckSum	EQU	0D36h
NullCheck	DB	'Null pointer assignment', 13, 10
lgth_NullCheck	EQU	$ - NullCheck
ZeroDivMSG	DB	'Divide error', 13, 10
lgth_ZeroDivMSG	EQU	$ - ZeroDivMSG
abortMSG	DB	'Abnormal program termination', 13, 10
lgth_abortMSG	EQU	$ - abortMSG
		DB	'No space for margin', 13, 10, '$'	; nothing uses it

	PUBLIC	_ZeroDivVector, __argc, __argv, _environ, __envLng, __envseg, __envSize, __psp
	PUBLIC	__version, __osmajor, __osminor, _errno, __8087, DGROUP@
	PUBLIC	___heapbase, ___brklvl, ___heaptop, __heapbase, __brklvl, __heaptop
	PUBLIC	__heapSelector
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
DGROUP@		DW	0			; DGROUP, for code that has lost DS

; memory
___heapbase	DW	DGROUP:edata@
___brklvl	DW	DGROUP:edata@
___heaptop	DW	DGROUP:edata@
__heapbase	DD	0
__brklvl	DD	0
__heaptop	DD	0
		DB	6 DUP (0)
__heapSelector	DW	0			; what SPAWN.ASM gives the kernel to have the far heap made smaller; no
						; instruction of the program stores to it by its address
firstBlock	DD	0			; the far heap's first block, from the kernel; only stored here
_DATA	ENDS

_EMUSEG	SEGMENT
__emu1st	DW	NoEmulator
__emuLast	DW	NoEmulator
_EMUSEG	ENDS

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
	DW	10h				; what for is not known. Nothing reads it here
_BSSEND	ENDS
	END	STARTX
