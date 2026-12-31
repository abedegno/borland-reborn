; opts: /T
; _spawn(path, command, environment): runs a program and waits for it, for the spawn functions.
; Returns its exit code, or -1 with errno set. The function is near in every model.
	INCLUDE	RULES.ASI

DOS_PARSE_NAME	EQU	29h
DOS_EXEC	EQU	4B00h
DOS_GET_CODE	EQU	4Dh
PSP_TAIL	EQU	80h		; the command tail in the program segment prefix

; DOS's parameter block for running a program
ExecBlock	STRUC
execEnv		DW	?
execTail	DD	?
execFCB1	DD	?
execFCB2	DD	?
ExecBlock	ENDS

	EXTRN	__IOERROR:NEAR		; pascal; it sets errno and returns -1
	EXTRN	__psp:WORD

	EXTRN	CSalias@:WORD		; in C0
Code_Seg@
	ASSUME	DS:DGROUP
savedSP	DW	?
savedSS	DW	?

; the huge model has __psp in a data segment that need not be DS
LoadDS	MACRO
IFDEF __HUGE__
	mov	ax, SEG __psp
	mov	ds, ax
ENDIF
	ENDM

	PUBLIC	__spawn
__spawn	PROC	NEAR
IF LDATA
	ARG	path:DWORD, command:DWORD, envOff:WORD, envSeg:WORD
ELSE
	ARG	path:WORD, command:WORD, envOff:WORD
ENDIF
	LOCAL	block:ExecBlock, fcb2:BYTE:16, fcb1:BYTE:16 = LOCALS_SIZE
	push	bp
	mov	bp, sp
	sub	sp, LOCALS_SIZE
	push	si
	push	ds
	push	di
	push	es
	push	ss
	pop	es
	mov	ax, envOff		; the environment starts on a paragraph
IF LDATA
	mov	dx, envSeg
ELSE
	mov	dx, ds
	or	ax, ax
	jz	@@noEnvironment		; 0: the program gets a copy of ours
ENDIF
	mov	cl, 4
	shr	ax, cl
	add	ax, dx
@@noEnvironment:
	mov	block.execEnv, ax
IF LDATA
	push	ds
	lds	si, command
ELSE
	mov	si, command
ENDIF
	mov	WORD PTR block.execTail, si
	mov	WORD PTR block.execTail+2, ds
	mov	ax, DOS_PARSE_NAME*256+1	; the first two arguments, as file names
	lea	di, fcb1
	mov	WORD PTR block.execFCB1, di
	mov	WORD PTR block.execFCB1+2, es
	inc	si			; past the length
	int	21h
@@skipFirst:				; 3.0: past the first argument, whatever DOS made of it
	mov	al, [si]
	cmp	al, ' '
	je	@@second
	cmp	al, 9
	je	@@second
	cmp	al, 13
	je	@@second
	inc	si
	jmp	SHORT @@skipFirst
@@second:
	mov	ax, DOS_PARSE_NAME*256+1
	lea	di, fcb2
	mov	WORD PTR block.execFCB2, di
	mov	WORD PTR block.execFCB2+2, es
	int	21h
IF LDATA
	pop	ds
	push	ds
ENDIF
	; copy the path over our own command tail
	push	es
	LoadDS
	mov	es, __psp
	LDS_	si, path
	mov	di, PSP_TAIL
	mov	cx, 127
	cld
@@copyPath:
	lodsb
	test	al, al
	jz	@@copied
	stosb
	loop	@@copyPath
	mov	al, 0
@@copied:
	stosb
	pop	es
IF LDATA
	pop	ds
ENDIF
	push	bp
	push	ds
	lea	bx, block
	LoadDS
	mov	ds, __psp
	mov	dx, PSP_TAIL
	mov	ax, DOS_EXEC
	push	WORD PTR ss:[2Eh]	; kept over the call
	push	WORD PTR ss:[30h]
	push	es
	mov	es, cs:CSalias@		; the code segment as data
	mov	es:savedSS, ss		; DOS 2 keeps no register but CS:IP
	mov	es:savedSP, sp
	add	WORD PTR es:savedSP, 2	; as it is after the pop
	pop	es
	int	21h
	cli
	mov	ss, cs:savedSS
	mov	sp, cs:savedSP
	sti
	pop	WORD PTR ss:[30h]
	pop	WORD PTR ss:[2Eh]
	pop	ds
	pop	bp
	jnc	@@ran
	push	ax
	call	__IOERROR
	jmp	SHORT @@done
@@ran:
	mov	ah, DOS_GET_CODE
	int	21h
@@done:
	pop	es
	pop	di
	pop	ds
	pop	si
	mov	sp, bp
	pop	bp
	ret
__spawn	ENDP
Code_EndS@
	END
