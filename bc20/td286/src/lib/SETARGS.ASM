; td286: seg001
; td286 bc30: seg001
; td286 part: 0627-0731
; td286 bc30 part: 06AA-07B4
; td286l: 0000
; td286l part: 0352-044C
; td286l bc30: 0000
; td286l bc30 part: 033C-0436
; td286l opts: /ml /dTD286L
; SETARGS.ASM: makes argc and argv from the command line at start-up, a module of the library's segment (its name
; in the library is SETARGV; ../td has a changed one of its own under that name). The strings and the array stay
; on the stack, above main's frame. It is Turbo C's module for the medium model (SETARGV.ASM of Turbo C 1.5 is the
; nearest released source, and the labels are its labels) with one change for protected mode: the code segment
; cannot be written, so the caller's words are stored through the selector that addresses the same bytes as data.
; A code selector here has bit 3 set, and the data selector for the same segment is the one without it.
; Inferred: that this change is A.I. Architects'; the name of DATA_ALIAS.

PSPCmd		EQU	80h			; the command tail in the program segment prefix
CODE_BIT	EQU	8			; in a selector: the code's; without it, the same bytes as data

DGROUP	GROUP	_DATA
	EXTRN	_abort:FAR

_DATA	SEGMENT	WORD PUBLIC 'DATA'
	EXTRN	__argc:WORD, __argv:WORD
	EXTRN	__psp:WORD, __envseg:WORD, __envLng:WORD
	EXTRN	__osmajor:BYTE
_DATA	ENDS

_TEXT	SEGMENT	BYTE PUBLIC 'CODE'
	ASSUME	CS:_TEXT, DS:DGROUP

SavedReturn	DD	?
SavedDS		DW	?
SavedBP		DW	?

	PUBLIC	__setargv
__setargv	PROC	FAR
	; save the caller's context and the return address
ifdef TD286L				; the real-mode program writes into its code as the library's module does
	pop	WORD PTR SavedReturn
	pop	WORD PTR SavedReturn + 2
	mov	SavedDS, ds
else
	push	cs
	pop	es
	mov	ax, es
	and	ax, CODE_BIT
	jz	DataAlias
	mov	ax, es
	and	ax, NOT CODE_BIT
	mov	es, ax
DataAlias:
	pop	WORD PTR es:SavedReturn
	pop	WORD PTR es:SavedReturn + 2
	mov	es:SavedDS, ds
endif
	cld

	; the size of the command line
	mov	es, __psp
	mov	si, PSPCmd			; es:si = command line
ifdef TD286L				; an older form of the module, with the same effect: AX is the size
	xor	ah, ah
else
	xor	ax, ax
endif
	lods	BYTE PTR es:[si]
	inc	ax				; with the carriage return
	mov	bp, es
	xchg	dx, si				; bp:dx = command line
	xchg	bx, ax				; bx = its size

	; the size of the program's name, which is behind the environment from DOS 3 on
	mov	si, __envLng
	add	si, 2				; si = offset of the name
	mov	cx, 1				; cx = size of the name, with its 0
	cmp	__osmajor, 3
	jb	NoProgramName
	mov	es, __envseg
	mov	di, si
	mov	cl, 7Fh
	xor	al, al
	repnz	scasb
	jcxz	BadProgName
	xor	cl, 7Fh
NoProgramName:

	; room for the arguments
	sub	sp, 2				; so that nothing is at SS:FFFF
	mov	ax, 1
	add	ax, bx
	add	ax, cx
	and	ax, NOT 1
	mov	di, sp
	sub	di, ax
	jb	BadProgName
	mov	sp, di				; ss:di = where the command line goes

	; the program's name
	mov	ax, es
	mov	ds, ax
	mov	ax, ss
	mov	es, ax
	push	cx
	dec	cx
	rep	movsb
	xor	al, al
	stosb

	; the command line
	mov	ds, bp
	xchg	si, dx				; ds:si = command line
	xchg	bx, cx				; cx = its size, with the carriage return
	mov	ax, bx
	mov	dx, ax				; ax = bx = dx = 0
	inc	bx				; bx = number of arguments, 1 at least
Processing:
	call	NextChar
	ja	NotQuote			; not a quote, and there are more
InString:
	jb	BuildArgv			; the command line is empty now
	call	NextChar
	ja	InString
NotQuote:
	cmp	al, ' '
	je	EndArgument
	cmp	al, 13
	je	EndArgument
	cmp	al, 9
	jne	Processing
EndArgument:
	xor	al, al				; space, return and tab end an argument
	jmp	SHORT Processing

; al = the character before. Gives the next one in al; zero flag: it is a quote, and al = 0; carry: the command
; line has ended, and al = 0
NextChar	PROC	NEAR
	or	ax, ax
	jz	NextChar0
	inc	dx				; dx = length of the arguments
	stosb
	or	al, al
	jnz	NextChar0
	inc	bx				; bx = number of arguments
NextChar0:
	xchg	ah, al
	xor	al, al
	stc
	jcxz	NextChar2
	lodsb
	dec	cx
	sub	al, '"'
	jz	NextChar2
	add	al, '"'
	cmp	al, '\'
	jne	NextChar1
	cmp	BYTE PTR ds:[si], '"'
	jne	NextChar1			; only a quote loses the backslash in front of it
	lodsb
	dec	cx
NextChar1:
	or	si, si				; carry and zero flag off
NextChar2:
	ret
NextChar	ENDP

BadProgName:
	jmp	_abort

; the array argv
BuildArgv:
	pop	cx
	add	cx, dx				; cx = size of the arguments
	mov	ds, SavedDS
	mov	__argc, bx
	inc	bx				; argv ends with a null pointer
	add	bx, bx
	mov	si, sp
	mov	bp, sp
	sub	bp, bx
	jb	BadProgName
	mov	sp, bp				; ss:bp = argv
	mov	__argv, bp
SetArgvX:
	jcxz	SetLastArg
	mov	[bp], si
	add	bp, 2
CopyArg:
	lods	BYTE PTR ss:[si]
	or	al, al
	loopnz	CopyArg
	jz	SetArgvX
SetLastArg:
	xor	ax, ax
	mov	[bp], ax
	jmp	DWORD PTR SavedReturn
__setargv	ENDP
_TEXT	ENDS
	END
