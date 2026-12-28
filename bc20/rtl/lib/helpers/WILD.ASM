; opts: /T
; _wildargv: SETARGV for programs linked with WILDARGS.OBJ. It makes argc and argv from the command
; line, and replaces arguments with * or ? in them by the names of the files they fit.
;
; The arguments go to a buffer from sbrk that grows as needed; the array goes to the stack.
	INCLUDE	RULES.ASI

PSP_TAIL	EQU	80h		; the command tail in the program segment prefix
DOS_SET_DTA	EQU	1Ah
DOS_GET_DTA	EQU	2Fh
DOS_FIND_FIRST	EQU	4Eh
DOS_FIND_NEXT	EQU	4Fh
FIRST_SIZE	EQU	80h		; the buffer's size at first
GROW_SIZE	EQU	100h		; and what is added to it

; flags in BH for an argument
HAS_WILD	EQU	1
HAS_ESCAPE	EQU	2		; it had \", so * and ? are plain characters

; the work area on the stack, at BP
Work		STRUC
buffer		DD	?		; the strings
bufferSize	DW	?
bufferEnd	DW	?
argument	DW	?		; the argument in the command tail
output		DW	?		; and in the buffer
pattern		DD	?
names		DD	?		; where the next file name goes
pathLength	DW	?		; of the pattern's drive and directory
matches		DW	?
callerDTA	DD	?
; DOS's answer to a search
dtaHeader	DB	30 DUP (?)
dtaName		DB	14 DUP (?)
Work		ENDS

ExtSym@		_C0argc, WORD, __CDECL__	; what C0 gives to main
dPtrExt@	_C0argv, __CDECL__
ExtSym@		_psp, WORD, __CDECL__
	EXTRN	__envseg:WORD
	EXTRN	__envLng:WORD
	EXTRN	__osmajor:BYTE
ExtProc@	abort, __CDECL__

Data_Seg@
ExtSym@		_argc, WORD, __CDECL__
dPtrExt@	_argv, __CDECL__
; the caller's words, taken off the stack so that the array can stay there
returnAddr	DW	?
callerWord	DW	?		; C0's DS
callerReturn	DW	?
saveSI		DW	?
saveDI		DW	?
Data_EndS@

ExtProc@	sbrk, __CDECL__

; did sbrk fail?
CheckSbrk	MACRO	failed
IF LDATA
	and	ax, dx
ENDIF
	cmp	ax, -1
	je	failed
	ENDM

Code_Seg@
	ASSUME	DS:DGROUP
saveDS	DW	?

fail:
	jmp	abort@

	PUBLIC	__wildargv
__wildargv	PROC	NEAR
	pop	returnAddr
	pop	callerWord
	pop	callerReturn
	mov	cs:saveDS, ds
	mov	saveSI, si
	mov	saveDI, di
	cld
	mov	es, _psp@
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
	jcxz	fail
	xor	cl, 127			; cx = length with the final 0
@@haveName:
	push	ax
	mov	ax, cx
	inc	ax
	and	ax, NOT 1
	mov	di, sp
	sub	di, ax
	jb	fail
	mov	sp, di
	push	es
	pop	ds
	push	ss
	pop	es
	dec	cx
	rep movsb
	xor	al, al
	stosb

	mov	cx, bp
	dec	bx
	sub	sp, SIZE Work
	mov	bp, sp
	push	dx
	push	cx
	push	bx
	mov	ax, FIRST_SIZE
	mov	[bp].bufferSize, ax
IFNDEF __HUGE__
	mov	ds, cs:saveDS
ENDIF
	push	ax
	call	sbrk@
	pop	cx
	pop	cx			; the command tail: cx = length
	pop	ds			; ds:si = text
	pop	si
	mov	WORD PTR [bp].buffer, ax
IF LDATA
	mov	WORD PTR [bp].buffer+2, dx
ELSE
	mov	WORD PTR [bp].buffer+2, ss
ENDIF
	CheckSbrk @@noMemory
	; bug: where data is far, ax has been changed by the check: it is offset AND segment
	add	ax, [bp].bufferSize
	mov	[bp].bufferEnd, ax
	mov	ah, DOS_GET_DTA
	int	21h
	mov	WORD PTR [bp].callerDTA, bx
	mov	WORD PTR [bp].callerDTA+2, es
	push	ds
	push	ss
	pop	ds
	lea	dx, [bp].dtaHeader
	mov	ah, DOS_SET_DTA
	int	21h
	pop	ds
	les	di, [bp].buffer
	xor	dx, dx			; dx = arguments so far

@@nextArgument:
	mov	[bp].output, di
	xor	bh, bh
@@skipBlanks:
	mov	[bp].argument, si
	call	fetch
	jb	@@end
	je	@@store
	cmp	al, ' '
	je	@@skipBlanks
	cmp	al, 9
	je	@@skipBlanks
	cmp	al, 0Dh
	je	@@skipBlanks
	cmp	al, '"'
	je	@@quoted
@@store:
	call	store
	call	fetch
	jb	@@endArgument
	je	@@store
	cmp	al, ' '
	je	@@endArgument
	cmp	al, 9
	je	@@endArgument
	cmp	al, 0Dh
	je	@@endArgument
	cmp	al, '"'
	jne	@@store
@@endArgument:
	call	finish
	jmp	SHORT @@nextArgument

@@noMemory:
	jmp	abort@

@@quoted:				; no wild cards here
	call	fetch
	jb	@@endQuoted
	je	@@storeQuoted
	cmp	al, '"'
	je	@@endQuoted
@@storeQuoted:
	call	store
	jmp	SHORT @@quoted
@@endQuoted:
	xor	al, al
	call	store
	inc	dx
	jmp	SHORT @@nextArgument

@@end:
	mov	ax, di			; give back what is left of the buffer
	sub	ax, [bp].bufferEnd
	jz	@@fullBuffer
	push	dx
	push	di
IFNDEF __HUGE__
	mov	ds, cs:saveDS
ENDIF
	push	ax
	call	sbrk@
	pop	cx
	pop	di
	pop	dx
@@fullBuffer:
	lds	si, [bp].buffer
	mov	cx, di
	sub	cx, si
	inc	dx			; the program's name
	jmp	makeArray
__wildargv	ENDP

; Fetches a character of the command tail in AL. Returns "below" at the end, "equal" for a \", and
; "above" otherwise. Notes in BH if there is a wild card.
fetch	PROC	NEAR
	jcxz	@@atEnd
	lodsb
	dec	cx
	cmp	al, '\'
	je	@@backslash
	cmp	al, '?'
	je	@@wildCard
	cmp	al, '*'
	je	@@wildCard
@@above:
	or	ah, 1
	ret
@@wildCard:
	test	bh, bh
	jnz	@@above
	or	bh, HAS_WILD		; "above" as well
	ret
@@backslash:
	jcxz	@@above
	cmp	BYTE PTR [si], '"'
	jne	@@above
	lodsb
	dec	cx
	mov	bh, HAS_ESCAPE
	xor	ah, ah
	ret
@@atEnd:
	stc
	ret
fetch	ENDP

; Stores the names of the files that fit the pattern at DS:SI from ES:DI on. Returns their number
; in CX.
expand	PROC	NEAR
	push	ds
	mov	WORD PTR [bp].pattern, si
	mov	WORD PTR [bp].pattern+2, ds
	mov	WORD PTR [bp].names, di
	mov	WORD PTR [bp].names+2, es
	mov	[bp].matches, 0
	mov	bx, si			; bx = where the file name starts
@@findPath:
	lodsb
	and	al, al
	jz	@@havePath
	cmp	al, '\'
	je	@@nameStarts
	cmp	al, ':'
	je	@@nameStarts
	cmp	al, '\'			; bug: a second time; '/' is not taken for a separator
	jne	@@findPath
@@nameStarts:
	mov	bx, si
	jmp	SHORT @@findPath
@@havePath:
	sub	bx, WORD PTR [bp].pattern
	mov	[bp].pathLength, bx
	mov	ah, DOS_FIND_FIRST
	mov	cx, 0
	lds	dx, [bp].pattern
	int	21h
	jc	@@noMore
@@nextFile:
	inc	[bp].matches
	les	di, [bp].names
	mov	cx, [bp].pathLength
	jcxz	@@pathDone
	lds	si, [bp].pattern
@@copyPath:
	lodsb
	call	store
	loop	@@copyPath
@@pathDone:
	lea	si, [bp].dtaName
@@copyName:
	lods	BYTE PTR ss:[si]
	push	ax
	call	store
	pop	ax
	and	al, al
	jnz	@@copyName
	mov	WORD PTR [bp].names, di
	mov	ah, DOS_FIND_NEXT
	int	21h
	jnc	@@nextFile
@@noMore:
	mov	cx, [bp].matches
	les	di, [bp].names
	pop	ds
	ret
expand	ENDP

; stores AL in the buffer at ES:DI, and makes the buffer larger if it is full
store	PROC	NEAR
	cmp	di, [bp].bufferEnd
	jae	@@grow
	stosb
	ret
@@grow:
	push	ds
	push	es
	push	si
	push	di
	push	ax
	push	bx
	push	cx
	push	dx
IFNDEF __HUGE__
	mov	ds, cs:saveDS
ENDIF
	mov	ax, GROW_SIZE
	add	[bp].bufferSize, ax
	add	[bp].bufferEnd, ax
	push	ax
	call	sbrk@
	pop	cx
	CheckSbrk noMemory
	pop	dx
	pop	cx
	pop	bx
	pop	ax
	pop	di
	pop	si
	pop	es
	pop	ds
	stosb
	ret
store	ENDP

noMemory:
	jmp	abort@

; Ends the argument, and replaces it by file names if it has wild cards and there are any.
finish	PROC	NEAR
	push	bx
	xor	al, al
	call	store
	pop	bx
	test	bh, HAS_WILD
	jnz	@@wild
	inc	dx
	ret
@@wild:
	push	cx
	push	[si]
	mov	BYTE PTR [si], 0	; the pattern keeps the blank after it; DOS ignores that
	xchg	si, [bp].argument
	push	di
	mov	di, [bp].output
	push	dx
	call	expand
	pop	dx
	pop	bx
	and	cx, cx
	jnz	@@expanded
	mov	di, bx			; no such files: leave the argument as it is
	mov	cx, 1
@@expanded:
	add	dx, cx
	mov	si, [bp].argument
	pop	[si]
	pop	cx
	ret
finish	ENDP

; Makes the array below the work area's place: DX = argc, DS:SI = the strings, CX = their length.
makeArray	PROC	NEAR
	push	ds
	push	dx
	lds	dx, [bp].callerDTA
	mov	ah, DOS_SET_DTA
	int	21h
	pop	dx
	pop	ds
	add	sp, SIZE Work
	mov	es, cs:saveDS
	ASSUME	DS:NOTHING, ES:DGROUP
	mov	_argc@, dx
	inc	dx			; for the null pointer at the end
	shl	dx, 1
IF LDATA
	shl	dx, 1
ENDIF
	mov	bx, sp			; the program's name
	mov	bp, sp
	sub	bp, dx
	jb	noMemory
	mov	sp, bp
	mov	WORD PTR _argv@, bp
IF LDATA
	mov	WORD PTR _argv@+2, ss
ENDIF
	mov	[bp], bx
IF LDATA
	mov	[bp+2], ss
ENDIF
	add	bp, dPtrSize
@@nextPointer:
	jcxz	@@allDone
	mov	[bp], si
IF LDATA
	mov	[bp+2], ds
ENDIF
	add	bp, dPtrSize
@@skipString:
	lodsb
	or	al, al
	loopnz	@@skipString
	jz	@@nextPointer
@@allDone:
	xor	ax, ax
	mov	[bp], ax
IF LDATA
	mov	[bp+2], ax
ENDIF
	mov	ds, cs:saveDS
	mov	ds, cs:saveDS		; match: twice
	ASSUME	DS:DGROUP, ES:NOTHING
	mov	si, saveSI
	mov	di, saveDI
	push	callerReturn
	push	callerWord
	mov	ax, _argc@
	mov	_C0argc@, ax
IF LDATA
	mov	ax, WORD PTR _argv@+2
	mov	WORD PTR _C0argv@+2, ax
ENDIF
	mov	ax, WORD PTR _argv@
	mov	WORD PTR _C0argv@, ax
	jmp	returnAddr
makeArray	ENDP
Code_EndS@
	END
