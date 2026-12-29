; /* target: seg001 */
; /* opts: /ml */
; /* at: 072D */
; SETARGV.ASM: makes argc and argv from the command line at start-up, a module of the library's segment
; from 072D to 0841. The strings and the array stay on the stack, above main's frame.
; The released one is ../../rtl/lib/helpers/SETARGV.ASM. There a quote starts an argument with spaces
; in it. Here a quote is a character like any other, and blanks always end an argument; what is left of the
; test, a SUB and an ADD, does nothing. \" still loses its backslash.

PSP_TAIL	EQU	80h		; the command tail in the program segment prefix

NEAR_CALL	EQU	0		; _INIT_: a near function
PRIORITY	EQU	16

	PUBLIC	__setargv__		; named by the program to pull this module in
__setargv__	EQU	0

DGROUP	GROUP	_DATA
	EXTRN	_abort:FAR

_DATA	SEGMENT	WORD PUBLIC 'DATA'
	EXTRN	__C0argc:WORD, __C0argv:WORD	; what C0 gives to main
	EXTRN	__psp:WORD, __envseg:WORD, __envLng:WORD
	EXTRN	__osmajor:BYTE
	PUBLIC	__argc, __argv
__argc		DW	0
__argv		DW	0
; the caller's words, taken off the stack so that the arguments can stay there
returnAddr	DW	?
callerWord	DW	?		; C0's DS
callerReturn	DW	?
saveSI		DW	?
saveDI		DW	?
_DATA	ENDS

_TEXT	SEGMENT	BYTE PUBLIC 'CODE'
	ASSUME	CS:_TEXT, DS:DGROUP
saveDS	DW	?

setArguments	PROC	NEAR
	pop	returnAddr
	pop	callerWord
	pop	callerReturn
	mov	cs:saveDS, ds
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
	jb	haveName
	mov	es, __envseg
	mov	di, si
	mov	cl, 127
	xor	al, al
	repne scasb
	jcxz	fail
	xor	cl, 127			; cx = length with the final 0
haveName:
	push	ax			; a spare word above the strings
	mov	ax, 1			; to an even size
	add	ax, bx
	add	ax, cx
	and	ax, NOT 1
	mov	di, sp
	sub	di, ax
	jb	fail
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
nextChar:
	call	storeAndFetch
	ja	plain
endOrQuote:
	jb	end
	; not reached: storeAndFetch never returns "equal"
	call	storeAndFetch
	ja	endOrQuote
plain:
	cmp	al, ' '
	je	separator
	cmp	al, 0Dh
	je	separator
	cmp	al, 9
	jne	nextChar
separator:
	xor	al, al
	jmp	SHORT nextChar
setArguments	ENDP

; Stores the character in AL, unless it is a 0 and the one before (AH) was too, and fetches the
; next from DS:SI. Returns "above" for a character and "below" at the end.
storeAndFetch	PROC	NEAR
	or	ax, ax
	jz	stored
	inc	dx
	stosb
	or	al, al
	jnz	stored
	inc	bx			; that was the end of an argument
stored:
	xchg	ah, al
	xor	al, al
	stc				; "below"
	jcxz	return
	lodsb
	dec	cx
	sub	al, '"'			; without the jump for a quote that the released version has here
	add	al, '"'
	cmp	al, '\'
	jne	above
	cmp	BYTE PTR [si], '"'
	jne	above
	lodsb				; \" is a quote as a character
	dec	cx
above:
	or	si, si
return:
	ret
storeAndFetch	ENDP

makeArray	PROC	NEAR
fail:
	jmp	_abort

	; make the array below the strings
end:
	pop	cx
	add	cx, dx			; characters in all the strings
	mov	ds, cs:saveDS
	mov	__argc, bx
	inc	bx			; for the null pointer at the end
	add	bx, bx
	mov	si, sp
	mov	bp, sp
	sub	bp, bx
	jb	fail
	mov	sp, bp
	mov	__argv, bp
nextArgument:
	jcxz	allDone
	mov	[bp], si
	add	bp, 2
skipString:
	lods	BYTE PTR ss:[si]
	or	al, al
	loopnz	skipString
	jz	nextArgument
allDone:
	xor	ax, ax
	mov	[bp], ax
	mov	ds, cs:saveDS
	mov	si, saveSI
	mov	di, saveDI
	push	callerReturn
	push	callerWord
	mov	ax, __argc
	mov	__C0argc, ax
	mov	ax, __argv
	mov	__C0argv, ax
	jmp	returnAddr
makeArray	ENDP
_TEXT	ENDS

_INIT_	SEGMENT	WORD PUBLIC 'INITDATA'	; C0 calls setArguments before main
	DB	NEAR_CALL
	DB	PRIORITY
	DW	OFFSET _TEXT:setArguments
	DW	0
_INIT_	ENDS
	END
