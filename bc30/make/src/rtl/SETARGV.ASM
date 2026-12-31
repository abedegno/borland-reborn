; opts: /T
; SETARGV: makes argc and argv from the command line at start-up. The strings and the array stay on
; the stack, above main's frame.
	INCLUDE	RULES.ASI

PSP_TAIL	EQU	80h		; the command tail in the program segment prefix

	PUBLIC	__setargv__		; named by the program to pull this module in
__setargv__	EQU	0

ExtSym@		_C0argc, WORD, __CDECL__	; what C0 gives to main
dPtrExt@	_C0argv, __CDECL__
ExtSym@		_psp, WORD, __CDECL__
	EXTRN	__envseg:WORD
	EXTRN	__envLng:WORD
	EXTRN	__osmajor:BYTE
ExtProc@	abort, __CDECL__

Init_Seg@				; C0 calls setArguments before main
	DB	0			; near call
	DB	16			; priority
	DW	OFFSET _TEXT:setArguments
	DW	?
Init_EndS@

Data_Seg@
PubSym@		_argc, <DW	0>, __CDECL__
dPtrPub@	_argv, 0, __CDECL__
; the caller's words, taken off the stack so that the arguments can stay there
returnAddr	DW	?
callerWord	DW	?		; C0's DS
callerReturn	DW	?
saveSI		DW	?
saveDI		DW	?
Data_EndS@

	EXTRN	CSalias@:WORD		; in C0
Code_Seg@
	ASSUME	DS:DGROUP
saveDS	DW	?

setArguments	PROC	NEAR
	pop	returnAddr
	pop	callerWord
	pop	callerReturn
	mov	es, cs:CSalias@		; the code segment as data
	mov	es:saveDS, ds
	mov	saveSI, si
	mov	saveDI, di
	cld
	mov	es, __psp
	mov	si, PSP_TAIL
	xor	ah, ah
	lods	BYTE PTR es:[si]
	inc	ax			; count the carriage return too
	mov	bp, es
	xchg	dx, si			; bp:dx = command tail, bx = its length
	xchg	bx, ax

	; from DOS 3 on the program's name is behind the environment
	mov	si, __envLng
	inc	si
	inc	si
	mov	cx, 1			; before that, argv[0] is an empty string
	cmp	__osmajor, 3
	jb	@@haveName
	mov	es, __envseg
	mov	di, si
	mov	cl, 127
	xor	al, al
	repne scasb
	jcxz	@@fail
	xor	cl, 127			; cx = length with the final 0
@@haveName:
	push	ax			; a spare word above the strings
	mov	ax, cx
	add	ax, bx
	inc	ax
	and	ax, NOT 1
	mov	di, sp
	sub	di, ax
	jb	@@fail
	mov	sp, di
	push	es
	pop	ds
	push	ss
	pop	es
	push	cx
	dec	cx
	rep movsb
	xor	al, al
	stosb

	; copy the command tail, with a 0 after each argument
	mov	ds, bp
	xchg	si, dx
	xchg	bx, cx
	mov	ax, bx			; 0: no characters yet
	mov	dx, ax			; dx = characters stored
	inc	bx			; bx = argc
@@nextChar:
	call	storeAndFetch
	ja	@@plain
@@quoteOrEnd:
	jb	@@end
	; bug (seen by running): a quote always ends the argument before it, and "" gives no argument at all
@@quoted:
	call	storeAndFetch
	ja	@@quoteOrEnd		; still inside
@@plain:
	cmp	al, ' '
	je	@@separator
	cmp	al, 0Dh
	je	@@separator
	cmp	al, 9
	jne	@@nextChar
@@separator:
	xor	al, al
	jmp	SHORT @@nextChar
setArguments	ENDP

; Stores the character in AL, unless it is a 0 and the one before (AH) was too, and fetches the
; next from DS:SI. Returns "above" for a character, "below" at the end, "equal" for a quote.
storeAndFetch	PROC	NEAR
	or	ax, ax
	jz	@@stored
	inc	dx
	stosb
	or	al, al
	jnz	@@stored
	inc	bx			; that was the end of an argument
@@stored:
	xchg	ah, al
	xor	al, al
	stc				; "below"
	jcxz	@@return
	lodsb
	dec	cx
	sub	al, '"'
	jz	@@return		; "equal"
	add	al, '"'
	cmp	al, '\'
	jne	@@above
	cmp	BYTE PTR [si], '"'
	jne	@@above
	lodsb				; \" is a quote as a character
	dec	cx
@@above:
	or	si, si
@@return:
	ret
storeAndFetch	ENDP

makeArray	PROC	NEAR
@@fail:
	jmp	abort@

	; make the array below the strings
@@end:
	pop	cx
	add	cx, dx			; characters in all the strings
	mov	ds, cs:saveDS
	mov	__argc, bx
	inc	bx			; for the null pointer at the end
	add	bx, bx
IF LDATA
	add	bx, bx
ENDIF
	mov	si, sp
	mov	bp, sp
	sub	bp, bx
	jb	@@fail
	mov	sp, bp
	mov	WORD PTR __argv, bp
IF LDATA
	mov	WORD PTR __argv+2, ss
ENDIF
@@nextArgument:
	jcxz	@@allDone
	mov	[bp], si
IF LDATA
	mov	[bp+2], ss
ENDIF
	add	bp, dPtrSize
@@skipString:
	lods	BYTE PTR ss:[si]
	or	al, al
	loopnz	@@skipString
	jz	@@nextArgument
@@allDone:
	xor	ax, ax
	mov	[bp], ax
IF LDATA
	mov	[bp+2], ax
ENDIF
	mov	ds, cs:saveDS
	mov	si, saveSI
	mov	di, saveDI
	push	callerReturn
	push	callerWord
	mov	ax, __argc
	mov	_C0argc@, ax
IF LDATA
	mov	ax, WORD PTR __argv+2
	mov	WORD PTR _C0argv@+2, ax
ENDIF
	mov	ax, WORD PTR __argv
	mov	WORD PTR _C0argv@, ax
	jmp	returnAddr
makeArray	ENDP
Code_EndS@
	END
