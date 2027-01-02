; /* target: ovr382 */
; /* place: EDIT2_TEXT ovr382:1449 */
; /* opts: /ml /m3 */
; /* in 3.0: 67 at 1503 */
; EDITFIND.ASM: searches for a text, and for the other one of a pair of brackets, quotes or comments.
;
; In a regular expression . is any character, [abc], [a-z] and [^a] are sets, * and + repeat what is before them,
; ^ as the first character and $ as the last one are the beginning and the end of a line, and \ takes the special
; meaning from the next character.

	locals
	include EDIT.INC
	include KEYTABLE.INC

	extrn	EK_BLOCK_VISIBLE:far, EK_CENTER_FIX_SCREEN_POS:far, EK_FIND_A_LINE:far
	extrn	EK_FIND_CURSOR:far, EK_FIND_CURSOR_LINE:far, EK_GET_COLUMN:far, EK_LOAD_EDIT:far
ifdef	TC101
	extrn	EK_GROW_BUFFER:far, EK_LOAD_SEGMENT:far
else
	extrn	EK_LOAD_SEGMENT:far, EK_WIDTH_OF_LINE:far
endif

; findOptions
FIND_BACKWARD	equ	1
FIND_ENTIRE	equ	2		; from the beginning of the text, or of the block, not from the cursor
FIND_BLOCK	equ	4		; in the block only
FIND_NO_CASE	equ	8		; capitals and small letters are the same
FIND_REGULAR	equ	10h
FIND_WORDS	equ	20h		; whole words only
ifndef	TC101
MAX_PATTERN	equ	160
endif
ifdef	TC101
PATTERN_SEG	equ	ds		; the pattern is behind the list of TEXTs in EDITDATA
else
PATTERN_SEG	equ	ss
endif

; partKind: of a part of a regular expression
PART_SET	equ	1
PART_REPEATED	equ	2
PART_LINE_END	equ	4
PART_ANY	equ	10h

; variables of MCMD_SEARCH
patternLength	equ	word ptr [bp-2]
searchOptions	equ	word ptr [bp-4]	; FIND_
textLeft	equ	word ptr [bp-6]	; characters up to the end of the line in the direction of the search
setPlace	equ	word ptr [bp-8]	; where the present part of the pattern begins
setEnd		equ	word ptr [bp-0ah]	; behind it
patternPlace	equ	word ptr [bp-0ch]
patternLeft	equ	word ptr [bp-0eh]
partKind	equ	word ptr [bp-10h]	; PART_
startColumn	equ	word ptr [bp-12h]
textLimit	equ	word ptr [bp-14h]
textPlace	equ	word ptr [bp-16h]	; behind the first character that fits
direction	equ	word ptr [bp-18h]	; 1 or -1
lastLineRead	equ	word ptr [bp-1ah]	; 0: all is in one line
searchLine	equ	word ptr [bp-1ch]
foundBegin	equ	word ptr [bp-1eh]	; columns
foundEnd	equ	word ptr [bp-20h]
ifdef	TC101
cursorColumn	equ	word ptr [bp-22h]	; the cursor at the beginning
cursorLine	equ	word ptr [bp-24h]
lineEnd		equ	word ptr [bp-26h]
foundLine	equ	word ptr [bp-28h]	; the line where the found text ends
else
lineEnd		equ	word ptr [bp-22h]
foundLine	equ	word ptr [bp-24h]	; the line where the found text ends
ifdef	BC30
beginColumn	equ	word ptr [bp-26h]	; where the search begins
beginLine	equ	word ptr [bp-28h]
SEARCH_ROOM	equ	0c8h
else
SEARCH_ROOM	equ	0c4h
endif
pattern		equ	byte ptr [bp-SEARCH_ROOM]	; MAX_PATTERN bytes
endif
; variables of MCMD_MATCH_PAIR_RIGHT and MCMD_MATCH_PAIR_LEFT
backward	equ	word ptr [bp-2]
oldColumn	equ	word ptr [bp-4]
oldLine		equ	word ptr [bp-6]
charsBefore	equ	word ptr [bp-8]	; the cursor in its line
charsBehind	equ	word ptr [bp-0ah]
goBack		equ	word ptr [bp-0ch]
nested		equ	word ptr [bp-0eh]
depth		equ	word ptr [bp-10h]
otherPair	equ	word ptr [bp-12h]	; the two characters that are looked for
thisPair	equ	word ptr [bp-14h]	; those at the cursor

EDIT2_TEXT	segment	byte public 'CODE'
	assume	cs:EDIT2_TEXT, ds:nothing, ss:DGROUP
; the other modules of this segment
ifdef	TC101
	extrn	EK_CURSOR_CHAR_LEFT:far, EK_END_CURSOR:far, MCMD_CURSOR_CHAR_RIGHT:far
else
	extrn	EK_CURSOR_CHAR_LEFT:far, EK_CURSOR_CHAR_RIGHT:far, EK_END_CURSOR:far
endif
ifdef	BC30
	extrn	EK_MOVE_TO_TEMP_POS:far, EK_SET_TEMP_POS:far
endif
	extrn	EK_IS_WORD_CHARACTER:far, MCMD_MOVE_TO_TEMP_POS:far, MCMD_SET_TEMP_POS:far
	public	MCMD_MATCH_PAIR_LEFT, MCMD_MATCH_PAIR_RIGHT, MCMD_SEARCH

; With FIND_NO_CASE: jump to TARGET when the character AL is no small letter, or no capital. In 3.0 AL has small letters only,
; but may be any letter of Windows
JUMP_NOT_SMALL	macro	target
ifdef	BC30
	call	IsLetter
	jae	target
else
	cmp	al, 'a'
	jb	target
	cmp	al, 'z'
	ja	target
endif
	endm

ifdef	BC30
; Is AL a letter, with those of Windows? Carry: yes
IsLetter	proc	near
	cmp	al, 0feh
	ja	@@no
	cmp	al, 0f7h		; the sign for division
	je	@@no
	ja	@@yes
	cmp	al, 0e0h
	jae	@@yes
	cmp	al, 0deh
	ja	@@no
	cmp	al, 0d7h		; and for multiplication
	je	@@no
	ja	@@yes
	cmp	al, 0c0h
	jae	@@yes
	cmp	al, 'z'
	ja	@@no
	cmp	al, 'a'
	jae	@@yes
	cmp	al, 'Z'
	ja	@@no
	cmp	al, 'A'
	jb	@@no
@@yes:
	stc
	ret
@@no:
	clc
	ret
IsLetter	endp
endif

; SI = the pattern on the stack, AL = its first character
BeginPattern	proc	near
	mov	ax, patternLength
	mov	patternLeft, ax
ifdef	TC101
	mov	si, ds:textsEnd
else
	lea	si, pattern
endif
	mov	patternPlace, si
	mov	al, byte ptr PATTERN_SEG:[si]
	ret
BeginPattern	endp

; Takes the next part of the regular expression: AL = its character, AH = * or + behind it, or 0. Carry: there
; is no more
NextPart	proc	near
	cld
	mov	partKind, 0
	mov	cx, patternLeft
	mov	si, patternPlace
	jcxz	@@none
	mov	setPlace, si
	lods	byte ptr PATTERN_SEG:[si]
	dec	cx
	mov	setEnd, si
	mov	patternPlace, si
	jcxz	@@plain
	cmp	al, '['
	je	@@set
	cmp	al, '\'
	jne	@@plain
	lods	byte ptr PATTERN_SEG:[si]
	dec	cx
	mov	setEnd, si
	mov	patternPlace, si
	jcxz	@@single
	jmp	@@checkRepeat
@@plain:
	cmp	al, '.'
	jne	@@checkRepeat
	or	partKind, PART_ANY
@@checkRepeat:
	jcxz	@@lastPart
	mov	ah, byte ptr PATTERN_SEG:[si]
	cmp	ah, '*'
	je	@@repeated
	cmp	ah, '+'
	je	@@repeated
@@single:
	mov	patternLeft, cx
	mov	ah, 0
	clc
	ret
@@lastPart:
	mov	patternLeft, cx
	mov	ah, 0
	cmp	al, '$'
	je	@@lineEnd
	clc
	ret
@@lineEnd:
	or	partKind, PART_LINE_END
	ret
@@none:
	stc
	ret
@@repeated:
	or	partKind, PART_REPEATED
	dec	cx
	mov	patternLeft, cx
	inc	si
	mov	patternPlace, si
	clc
	ret
ifdef	BC30
; a ] as the first character belongs to the set
@@set:
	lods	byte ptr PATTERN_SEG:[si]
	cmp	al, '^'
	loopne	@@inSet
	jne	@@notClosed
	lods	byte ptr PATTERN_SEG:[si]
	jmp	@@nextInSet
@@inSet:
	lods	byte ptr PATTERN_SEG:[si]
	cmp	al, ']'
@@nextInSet:
	loopne	@@inSet
	je	@@setClosed
@@notClosed:
else
@@set:
	lods	byte ptr PATTERN_SEG:[si]
	cmp	al, ']'
	loopne	@@set
	je	@@setClosed
endif
	mov	si, setEnd		; no ]: the [ is a character like others
	jmp	@@checkRepeat
@@setClosed:
	or	partKind, PART_SET
	mov	patternLeft, cx
	mov	setEnd, si
	mov	patternPlace, si
	jmp	@@checkRepeat
NextPart	endp

; Is the character at ES:DI in the set? Carry: no
InSet	proc	near
	mov	si, setPlace
	mov	al, es:[di]
	test	searchOptions, FIND_NO_CASE
	je	@@haveChar
ifdef	BC30
	call	IsLetter
	jae	@@haveChar
	or	al, 20h
else
	cmp	al, 'A'
	jb	@@haveChar
	cmp	al, 'Z'
	ja	@@haveChar
	xor	al, 20h
endif
@@haveChar:
	mov	dx, setEnd
	dec	dx
	cmp	byte ptr PATTERN_SEG:[si+1], '^'
	jne	@@next
	inc	si
@@next:
	inc	si
	cmp	si, dx
	jae	@@notFound
ifdef	BC30
; the first character, and one before a ], is always itself
	cmp	al, byte ptr PATTERN_SEG:[si]
	je	@@found
@@following:
	inc	si
	cmp	si, dx
	jae	@@notFound
	cmp	byte ptr PATTERN_SEG:[si+1], ']'
	je	@@single
	cmp	byte ptr PATTERN_SEG:[si], '-'
	je	@@range
@@single:
	cmp	al, byte ptr PATTERN_SEG:[si]
	jne	@@following
else
	cmp	byte ptr PATTERN_SEG:[si], '-'
	je	@@range
	cmp	al, byte ptr PATTERN_SEG:[si]
	jne	@@next
endif
@@found:
	mov	si, setPlace
	cmp	byte ptr PATTERN_SEG:[si+1], '^'
	je	@@no
@@yes:
	clc
	ret
@@range:
	cmp	al, PATTERN_SEG:[si-1]
	jb	@@skipEnd
	cmp	al, byte ptr PATTERN_SEG:[si+1]
	jbe	@@found
@@skipEnd:
	inc	si
ifdef	BC30
	jmp	@@following
else
	jmp	@@next
endif
@@notFound:
	mov	si, setPlace
	cmp	byte ptr PATTERN_SEG:[si+1], '^'
	je	@@yes
@@no:
	stc
	ret
InSet	endp

; The first character of the pattern is found, and ES:DI is behind it (or before it, FIND_BACKWARD). Does the
; rest fit, from SI on? Carry: no, and DI and CX are as before
MatchText	proc	near
	mov	ax, searchLine
	mov	foundLine, ax
	mov	textPlace, dx
	lea	ax, [bx].lineText
	mov	dx, di
	sub	dx, ax
	mov	foundBegin, dx
	add	ax, es:[bx].lineLength
	mov	lineEnd, ax
	mov	lastLineRead, 0
	cld
	mov	ax, cx
	mov	cx, patternLength
	push	ax
	dec	cx
ifdef	TC101
	je	@@jumpCheck
else
	je	@@checkBlock
endif
@@next:
	lods	byte ptr PATTERN_SEG:[si]	; CR in the pattern: the end of the line, and the text goes on in the next one
	cmp	al, 13
	jne	@@inLine
ifdef	TC101
	jmp	@@endOfLine
@@jumpCheck:
	jmp	@@checkBlock
@@jumpNext:
	jmp	@@next
@@endOfLine:
endif
	cmp	di, lineEnd
	jne	@@differs
	inc	foundLine
	mov	ax, foundLine
	mov	lastLineRead, ax
	push	cx
	push	si
	call	EK_FIND_A_LINE
	call	EK_LOAD_SEGMENT
	pop	si
	pop	cx
	jb	@@differs
	cmp	bx, dx
	je	@@differs
	lea	di, [bx].lineText
	mov	ax, di
	add	ax, es:[bx].lineLength
	mov	lineEnd, ax
	jmp	@@fits
@@inLine:
	cmp	di, lineEnd
	jae	@@differs
	test	searchOptions, FIND_NO_CASE
	je	@@withCase
	JUMP_NOT_SMALL	@@withCase
	xor	al, es:[di]
	inc	di
	and	al, 0dfh
	jne	@@differs
@@fits:
ifdef	TC101
	loop	@@jumpNext
else
	loop	@@next
endif
	jmp	@@checkBlock
@@withCase:
	scasb
	je	@@fits
@@differs:
	cmp	lastLineRead, 0
	je	@@restore
	mov	ax, searchLine		; back to the line where it began
	call	EK_FIND_A_LINE
	call	EK_LOAD_SEGMENT
@@restore:
	mov	di, textPlace
	pop	cx
	stc
	ret
@@checkBlock:
	test	searchOptions, FIND_BLOCK
	je	@@checkWord
; not behind the end of the block
	mov	ax, ds:win.endLine
	cmp	ax, foundLine
	jb	@@differs
	ja	@@checkWord
	lea	ax, [bx].lineText
	mov	si, di
	sub	si, ax
	cmp	si, ds:win.endColumn
	jae	@@differs
@@checkWord:
	test	searchOptions, FIND_WORDS
	je	@@found
	cmp	lastLineRead, 0
	jne	@@differs
; no character of a word may be before it or behind it
	mov	si, di
	sub	si, patternLength
	dec	si
	lea	ax, [bx].lineText
	cmp	si, ax
ifdef	BC30
	jb	@@checkEnd
else
	jbe	@@checkEnd
endif
	push	di
	mov	di, bx
	mov	bx, si
	call	EK_IS_WORD_CHARACTER
	call	EK_LOAD_EDIT
	mov	bx, di
	pop	di
	jne	@@differs
@@checkEnd:
	xchg	bx, di
	call	EK_IS_WORD_CHARACTER
	call	EK_LOAD_EDIT
	xchg	bx, di
	jne	@@differs
@@found:
	pop	ax
	mov	dx, di
	sub	dx, bx
	sub	dx, LINE_HEAD-1
	mov	foundEnd, dx
	mov	dx, textPlace
	clc
	ret
MatchText	endp

; Does the character at ES:DI fit the part in AL? Carry: no
MatchOne	proc	near
	test	partKind, PART_SET or PART_ANY
	jne	@@special
	cmp	al, es:[di]
	je	@@yes
	test	searchOptions, FIND_NO_CASE
	je	@@no
	JUMP_NOT_SMALL	@@no
	xor	al, 20h
	cmp	al, es:[di]
	je	@@yes
	jmp	@@no
@@special:
	test	partKind, PART_SET
	je	@@any
	call	InSet
	jae	@@yes
	jmp	@@no
@@any:
	test	partKind, PART_ANY
	jne	@@yes
@@no:
	stc
	ret
@@yes:
	clc
	ret
MatchOne	endp

; Does the text at ES:DI fit the rest of the regular expression? DI = where it ends then. Carry: no. It calls
; itself for what is behind a repeated part, and first tries as many characters as possible
MatchPattern	proc	near
	push	di
	push	cx
	push	si
	push	textLeft
	push	partKind
	push	patternPlace
	push	patternLeft
	push	setPlace
	push	setEnd
	push	di
	mov	ax, patternLeft
	test	ax, ax
	je	@@yes
	mov	ax, textLimit
	sub	ax, di
	je	@@no
	jg	@@haveLeft
	neg	ax
@@haveLeft:
	mov	textLeft, ax
	jns	@@next
	call	NextPart		; not reached: AX is positive here
	jb	@@yes
	jmp	@@no
@@next:
	call	NextPart
	jb	@@yes
	test	partKind, PART_LINE_END
	jne	@@lineEnd
	test	partKind, PART_REPEATED
	jne	@@repeated
	call	MatchOne
	jb	@@no
	add	di, direction
	dec	textLeft
	jl	@@no
	jmp	@@next
@@repeated:
	cmp	ah, '*'
	je	@@many
	call	MatchOne		; + needs one
	jb	@@no
	add	di, direction
	dec	textLeft
	jle	@@no
@@many:
	push	textLeft
	sub	di, direction
	inc	textLeft
@@more:
	add	di, direction
	dec	textLeft
	jle	@@tryRest
	call	MatchOne
	jae	@@more
@@tryRest:
	pop	si
	pop	ax
	push	di
@@fewer:
	call	MatchPattern
	jae	@@leave
	sub	di, direction
	inc	textLeft
	cmp	si, textLeft
	jae	@@fewer
	jmp	@@no
@@yes:
	clc
	jmp	@@leave
@@no:
	stc
	jmp	@@leave
@@lineEnd:
	cmp	textLeft, 0
	jne	@@no
	lea	ax, [bx].lineText
	add	ax, es:[bx].lineLength
	cmp	ax, di
	jne	@@no
	jmp	@@yes
@@leave:
	pop	ax
	pop	setEnd
	pop	setPlace
	pop	patternLeft
	pop	patternPlace
	pop	partKind
	pop	textLeft
	pop	si
	pop	cx
	jb	@@failed
	pop	ax
	ret
@@failed:
	pop	di
	ret
MatchPattern	endp

; Searches in the line at ES:BX, from ES:DI on, CX characters and one. Carry: not found
SearchLine	proc	near
	test	searchOptions, FIND_REGULAR
	je	@@plain
	jmp	@@regular
@@plain:
	dec	cx
	jle	@@none
ifdef	TC101
	mov	si, ds:textsEnd
else
	lea	si, pattern
endif
	cld
	cmp	byte ptr PATTERN_SEG:[si], 13	; the pattern begins with the end of a line
	jne	@@characters
	add	di, cx
	mov	dx, di
	inc	patternLength
	call	MatchText
	jb	@@notHere
	dec	patternLength
	inc	foundBegin
	jmp	@@found
@@notHere:
	dec	patternLength
	jmp	@@none
@@characters:
	test	searchOptions, FIND_BACKWARD
	je	@@nextForward
	add	di, cx
	dec	di
@@nextBackward:
	jcxz	@@none
; the first character of the pattern, then the rest
ifdef	TC101
	mov	si, ds:textsEnd
else
	lea	si, pattern
endif
	cld
	lods	byte ptr PATTERN_SEG:[si]
	test	searchOptions, FIND_NO_CASE
	je	@@withCaseBackward
	JUMP_NOT_SMALL	@@withCaseBackward
	mov	ah, al
@@nextNoCase:
	mov	al, es:[di]
	dec	di
	xor	al, ah			; the same letter: only bit 5 can differ
	and	al, 0dfh
	loopne	@@nextNoCase
	je	@@candidateBackward
@@none:
	stc
	ret
@@withCaseBackward:
	std
	repne scasb
	cld
	jne	@@none
@@candidateBackward:
	mov	dx, di
	inc	di
	inc	di
	call	MatchText
	jb	@@nextBackward
	jmp	@@found
@@nextForward:
	jcxz	@@none
ifdef	TC101
	mov	si, ds:textsEnd
else
	lea	si, pattern
endif
	cld
	lods	byte ptr PATTERN_SEG:[si]
	test	searchOptions, FIND_NO_CASE
	je	@@withCase
	JUMP_NOT_SMALL	@@withCase
	mov	ah, al
@@nextNoCaseForward:
	mov	al, es:[di]
	inc	di
	xor	al, ah
	and	al, 0dfh
	loopne	@@nextNoCaseForward
	je	@@candidate
@@jumpNone:
	jmp	@@none
@@withCase:
	repne scasb
	jne	@@jumpNone
@@candidate:
	mov	dx, di
	call	MatchText
	jb	@@nextForward
@@found:
	clc
	ret
@@regular:
	test	cx, cx
	jl	@@jumpNone2
	mov	ax, searchLine
	mov	foundLine, ax
	mov	ax, di
	sub	ax, bx
	sub	ax, LINE_HEAD-1
	mov	foundBegin, ax
	mov	ax, di
	add	ax, cx
	dec	ax
	mov	textLimit, ax
	call	BeginPattern
	cmp	al, '^'
	jne	@@checkLineEnd
; ^ fits at the beginning of the line only
	lea	ax, [bx].lineText
	cmp	di, ax
	jne	@@jumpNone2
	inc	patternPlace
	dec	patternLeft
	je	@@foundRegular
	call	MatchPattern
	jb	@@jumpNone2
	jmp	@@foundRegular
@@checkLineEnd:
	cmp	al, '$'
	jne	@@anywhere
; a $ alone
	dec	patternLeft
	jne	@@jumpNone2
	mov	ax, es:[bx].lineLength
	inc	ax
	mov	foundBegin, ax
	lea	di, [bx].lineZero
	add	di, ax
	cmp	di, textLimit
	jne	@@jumpNone2
	jmp	@@foundRegular
@@anywhere:
	cmp	direction, 1
	je	@@nextRegular
	dec	di
	xchg	textLimit, di
	dec	di
@@nextRegularBackward:
	mov	ax, di
	sub	ax, bx
	sub	ax, 3
	mov	foundBegin, ax
	call	BeginPattern
	call	MatchPattern
	jae	@@foundRegular
	mov	di, ax
	dec	di
	cmp	di, textLimit
	ja	@@nextRegularBackward
@@jumpNone2:
	jmp	@@none
@@nextRegular:
	mov	ax, di
	sub	ax, bx
	sub	ax, LINE_HEAD-1
	mov	foundBegin, ax
	call	BeginPattern
	call	MatchPattern
	jae	@@foundRegular
	mov	di, ax
	inc	di
	cmp	di, textLimit
	jb	@@nextRegular
	jmp	@@jumpNone2
@@foundRegular:
	mov	ax, di
	sub	ax, bx
	sub	ax, LINE_HEAD-1
	cmp	direction, 1
	je	@@setEnd
	inc	ax
	xchg	foundBegin, ax
@@setEnd:
	mov	foundEnd, ax
	ret
SearchLine	endp

; command: argument = a FIND. The cursor goes behind what is found, or before it (FIND_BACKWARD); foundColumn and
; tempColumn, tempLine have the other end. result -1: not found
MCMD_SEARCH	proc	far
ifdef	TC101
	EDITPROC	28h
else
	EDITPROC	SEARCH_ROOM
endif
	call	MCMD_SET_TEMP_POS
	call	EK_LOAD_EDIT
ifdef	TC101
	mov	ax, ds:win.tempLine
	mov	cursorLine, ax
	mov	ax, ds:win.tempColumn
	mov	cursorColumn, ax
endif
	les	bx, dword ptr ds:argument
	mov	ax, es:[bx].findOptions
	mov	searchOptions, ax
	test	ax, FIND_BACKWARD
	je	@@prepare
	test	ax, FIND_ENTIRE
	jne	@@prepare
	mov	ax, ds:win.line		; nothing is before the beginning of the text
	or	ax, ds:win.column
	dec	ax
	je	@@jumpNone
@@prepare:
	mov	al, es:[bx].findLength
	mov	ah, 0
	mov	patternLength, ax
ifdef	TC101
	add	ax, ax
	call	EK_GROW_BUFFER
	call	EK_LOAD_EDIT
	mov	cx, patternLength
	mov	di, ds:textsEnd
else
	mov	cx, ax
	lea	di, pattern
endif
	lea	si, [bx].findText
	jcxz	@@jumpNone
	push	ds
ifndef	TC101
	push	ss
endif
	push	es
	pop	ds
	pop	es
	cld
@@nextChar:
	lodsb
	cmp	al, 10			; the end of a line is CR alone
	jne	@@checkCase
	dec	patternLength
	jmp	@@copied
@@checkCase:
	test	searchOptions, FIND_NO_CASE
	je	@@copy
ifdef	BC30
	call	IsLetter
	jae	@@copy
	or	al, 20h
else
	cmp	al, 'A'
	jl	@@copy
	cmp	al, 'Z'
	jg	@@copy
	xor	al, 20h
endif
@@copy:
	stosb
@@copied:
	loop	@@nextChar
	jmp	@@haveText
@@jumpNone:
	jmp	@@none
@@haveText:
ifdef	TC101
	push	es
else
	push	ss
endif
	pop	ds
	test	searchOptions, FIND_REGULAR
	je	@@ready
	mov	direction, 1
	test	searchOptions, FIND_BACKWARD
	je	@@ready
	mov	cx, patternLength
	mov	si, di
	sub	si, cx
	cmp	byte ptr [si], '^'
	je	@@ready
	cmp	byte ptr [di-1], '$'
	je	@@ready
; Backwards the parts are matched from the last one to the first: put them into that order. The begin of
; each part goes on the stack
	mov	patternLeft, cx
	mov	patternPlace, di
	shr	cx, 1
	rep movsw
	rcl	cx, 1
	rep movsb
	mov	ax, -1
	mov	direction, ax
	push	ax
@@nextPart:
	push	patternPlace
	call	NextPart
	jae	@@nextPart		; NextPart left it in patternPlace
ifdef	TC101
	mov	di, ds:textsEnd
else
	lea	di, pattern
endif
	pop	cx
@@turn:
	pop	ax
	cmp	ax, -1
	je	@@ready
	sub	cx, ax
	mov	si, ax
	cld
	rep movsb
	mov	cx, ax
	jmp	@@turn
ifdef	TC101
@@ready:
else
@@ready:
	pop	ds
endif
	push	ds:win.column
	push	ds:win.line
	test	searchOptions, FIND_BLOCK
	jne	@@inBlock
	jmp	@@all
@@inBlock:
	call	EK_BLOCK_VISIBLE
	call	EK_LOAD_EDIT
	je	@@nothing
	test	searchOptions, FIND_ENTIRE
	je	@@fromCursor
	test	searchOptions, FIND_BACKWARD
	je	@@blockBegin
	mov	ax, ds:win.endColumn
	mov	ds:win.tempColumn, ax
	mov	ax, ds:win.endLine
	mov	ds:win.tempLine, ax
	jmp	@@jumpStart
@@blockBegin:
	mov	ax, ds:win.blockColumn
	mov	ds:win.tempColumn, ax
	mov	ax, ds:win.blockLine
	mov	ds:win.tempLine, ax
	jmp	@@jumpStart
@@nothing:
	pop	ds:win.line
	pop	ds:win.column
	jmp	@@none
@@fromCursor:
	test	searchOptions, FIND_BACKWARD
	je	@@forward
	call	MCMD_SET_TEMP_POS
	call	EK_LOAD_EDIT
	mov	ax, ds:win.tempLine
	mov	bx, ds:win.tempColumn
	cmp	ax, ds:win.blockLine
	jb	@@nothing
	ja	@@checkEnd
	cmp	bx, ds:win.blockColumn
	jb	@@nothing
@@checkEnd:
	cmp	ax, ds:win.endLine
	jb	@@jumpStart
	je	@@sameLine
	mov	ax, ds:win.endLine
	mov	ds:win.tempLine, ax
	jmp	@@toBlockEnd
@@sameLine:
	cmp	bx, ds:win.endColumn
	jbe	@@jumpStart
@@toBlockEnd:
	mov	bx, ds:win.endColumn
	mov	ds:win.tempColumn, bx
@@jumpStart:
	jmp	@@start
@@jumpNothing:
	jmp	@@nothing
@@forward:
	call	MCMD_SET_TEMP_POS
	call	EK_LOAD_EDIT
	mov	ax, ds:win.tempLine
	mov	bx, ds:win.tempColumn
	cmp	ax, ds:win.endLine
	ja	@@jumpNothing
	jb	@@checkBegin
	cmp	bx, ds:win.endColumn
	jae	@@jumpNothing
@@checkBegin:
	cmp	ax, ds:win.blockLine
	ja	@@start
	je	@@sameLineBegin
	mov	ax, ds:win.blockLine
	mov	ds:win.tempLine, ax
	jmp	@@toBlockBegin
@@sameLineBegin:
	cmp	bx, ds:win.blockColumn
	jae	@@checkColumn
@@toBlockBegin:
	mov	bx, ds:win.blockColumn
	mov	ds:win.tempColumn, bx
	jmp	@@start
@@all:
	test	searchOptions, FIND_ENTIRE
	je	@@atCursor
	test	searchOptions, FIND_BACKWARD
	je	@@textBegin
	call	EK_END_CURSOR
	jmp	@@startHere
@@textBegin:
	mov	ax, 1
	mov	ds:win.tempColumn, ax
	mov	ds:win.tempLine, ax
	jmp	@@start
@@atCursor:
	test	searchOptions, FIND_BACKWARD
	jne	@@startHere
; behind the end of the line: from its end
@@checkColumn:
ifdef	TC101
	call	MCMD_CURSOR_CHAR_RIGHT
	call	EK_LOAD_EDIT
	mov	ax, ds:win.column
	dec	ax
	jle	@@startHere
	mov	ds:win.column, ax
elseifndef	BC30
	call	EK_WIDTH_OF_LINE
	call	EK_LOAD_EDIT
	inc	ax
	cmp	ax, ds:win.column
	jae	@@startHere
	call	EK_CURSOR_CHAR_RIGHT
	call	EK_LOAD_EDIT
endif
@@startHere:
	call	MCMD_SET_TEMP_POS
	call	EK_LOAD_EDIT
@@start:
ifdef	BC30
	mov	ax, ds:win.tempColumn
	mov	beginColumn, ax
	mov	ax, ds:win.tempLine
	mov	beginLine, ax
else
	mov	ax, ds:win.tempLine
endif
	mov	searchLine, ax
	pop	ds:win.line
	pop	ds:win.column
@@nextLine:
	mov	ax, ds:win.tempLine
	push	ax
	call	EK_FIND_A_LINE
	call	EK_LOAD_SEGMENT
	pop	ax
	jb	@@none
ifndef	BC30
	cmp	bx, dx
	je	@@none
endif
	mov	cx, es:[bx].lineLength
	inc	cx
	test	searchOptions, FIND_BACKWARD
	jne	@@backward
	push	ds:win.tempColumn
	pop	startColumn
	test	searchOptions, FIND_BLOCK
	je	@@searchLineNow
	cmp	ax, ds:win.endLine
	ja	@@none
	jne	@@searchLineNow
	mov	cx, ds:win.endColumn
	jmp	@@searchLineNow
@@backward:
	mov	startColumn, 1
	cmp	cx, ds:win.tempColumn
	jbe	@@checkBlock
	mov	cx, ds:win.tempColumn
@@checkBlock:
	test	searchOptions, FIND_BLOCK
	je	@@searchLineNow
	cmp	ax, ds:win.blockLine
	ja	@@searchLineNow
	jb	@@none
	mov	di, ds:win.blockColumn
	mov	startColumn, di
	jmp	@@searchLineNow
@@following:
	test	searchOptions, FIND_BACKWARD
	jne	@@lineBefore
	inc	ds:win.tempLine
ifdef	BC30
	je	@@none
endif
	inc	searchLine
	mov	ds:win.tempColumn, 1
@@jumpNext:
	jmp	@@nextLine
@@lineBefore:
	mov	ds:win.tempColumn, -1
	dec	ds:win.tempLine
ifdef	BC30
	je	@@none
endif
	dec	searchLine
	jne	@@jumpNext
@@none:
	mov	ax, -1
	mov	ds:result, ax
	mov	ds:foundColumn, ax
	jmp	@@leave
@@searchLineNow:
	lea	di, [bx+4]
	add	di, startColumn
	sub	cx, startColumn
	inc	cx
	call	SearchLine
	jb	@@following
	call	EK_LOAD_EDIT
	mov	ax, searchLine
	mov	dx, foundBegin
	mov	si, foundLine
	mov	di, foundEnd
	test	searchOptions, FIND_BACKWARD
	je	@@place
	xchg	si, ax
	xchg	dx, di
@@place:
ifdef	TC101
	cmp	si, cursorLine
	jne	@@found
	cmp	di, cursorColumn
	jne	@@found
; The same place as before: one character further, and search again. If that is not possible, nothing is found
	push	ds:win.column
	push	ds:win.line
	test	searchOptions, FIND_BACKWARD
	je	@@again
	call	EK_CURSOR_CHAR_LEFT
	call	EK_LOAD_EDIT
	jmp	@@moved
@@again:
	call	MCMD_CURSOR_CHAR_RIGHT
	call	EK_LOAD_EDIT
@@moved:
	pop	ax
	pop	dx
	cmp	ax, ds:win.line
	jne	@@retry
	cmp	dx, ds:win.column
	jne	@@retry
	jmp	@@none
@@retry:
	push	dx
	push	ax
	jmp	@@startHere
@@found:
	push	ax
	push	dx
	mov	ds:win.tempLine, si
	mov	ds:win.tempColumn, di
	call	MCMD_MOVE_TO_TEMP_POS
	call	EK_LOAD_EDIT
	pop	ds:foundColumn
	pop	ds:win.tempLine
	sub	ax, ax
elseifdef	BC30
	cmp	si, beginLine
	jne	@@found
	cmp	di, beginColumn
	jne	@@found
; Where the search began: one character further, and search again. If that is not possible, nothing is found
	push	ds:win.column
	push	ds:win.line
	mov	ds:win.tempLine, si
	mov	ds:win.tempColumn, di
	call	EK_MOVE_TO_TEMP_POS
	test	searchOptions, FIND_BACKWARD
	je	@@again
	call	EK_CURSOR_CHAR_LEFT
	jmp	@@moved
@@again:
	call	EK_CURSOR_CHAR_RIGHT
@@moved:
	call	EK_SET_TEMP_POS
	call	EK_LOAD_EDIT
	pop	ds:win.line
	pop	ds:win.column
	mov	ax, ds:win.tempLine
	mov	searchLine, ax
	cmp	ax, beginLine
	jne	@@retry
	mov	ax, ds:win.tempColumn
	cmp	ax, beginColumn
	jne	@@retry
	jmp	@@none
@@retry:
	jmp	@@nextLine
@@found:
	push	ax
	push	dx
	mov	ds:win.tempLine, si
	mov	ds:win.tempColumn, di
	call	MCMD_MOVE_TO_TEMP_POS
	call	EK_LOAD_EDIT
	pop	ds:foundColumn
	pop	ds:win.tempLine
	sub	ax, ax
else
	push	ds:win.column
	push	ds:win.line
	push	ax
	push	dx
	mov	ds:win.tempLine, si
	mov	ds:win.tempColumn, di
	call	MCMD_MOVE_TO_TEMP_POS
	call	EK_LOAD_EDIT
	pop	ds:foundColumn
	pop	ds:win.tempLine
	pop	ax
	pop	dx
	cmp	ax, ds:win.line
	jne	@@found
	cmp	dx, ds:win.column
	jne	@@found
	mov	ds:win.line, ax
	mov	ds:win.column, dx
; The same place as before: one character further, and search again. If that is not possible, nothing is found
	push	dx
	push	ax
	test	searchOptions, FIND_BACKWARD
	je	@@again
	call	EK_CURSOR_CHAR_LEFT
	call	EK_LOAD_EDIT
	jmp	@@moved
@@again:
	call	EK_CURSOR_CHAR_RIGHT
	call	EK_LOAD_EDIT
@@moved:
	pop	ax
	pop	dx
	cmp	ax, ds:win.line
	jne	@@retry
	cmp	dx, ds:win.column
	jne	@@retry
	jmp	@@none
@@retry:
	push	dx
	push	ax
	jmp	@@startHere
@@found:
	sub	ax, ax
endif
@@leave:
	cmp	ax, 0
	LEAVEPROC
MCMD_SEARCH	endp

; AL = the character at the cursor, AH = the next one, 0 at the end of the line
TwoChars	proc	near
	sub	ax, ax
	mov	cx, charsBehind
	jcxz	@@leave
	mov	al, es:[bx]
	dec	cx
	je	@@leave
	mov	ah, es:[bx+1]
@@leave:
	clc
	ret
TwoChars	endp

; the same, and ES:BX and charsBefore and charsBehind are set. Carry: no text
CharsAtCursor	proc	near
	call	EK_FIND_CURSOR
	call	EK_LOAD_SEGMENT
	jb	@@leave
	mov	ax, bx
	sub	ax, di
	sub	ax, LINE_HEAD
	mov	charsBefore, ax
	neg	ax
	add	ax, es:[di].lineLength
	mov	charsBehind, ax
	call	TwoChars
@@leave:
	ret
CharsAtCursor	endp

; goes to the beginning of the next line. Sign flag: there is none
NextPairLine	proc	near
	inc	ds:win.line
	mov	ax, ds:win.line
	push	ax
	call	EK_FIND_CURSOR_LINE
	call	EK_LOAD_SEGMENT
	pop	ax
	jb	@@leave
	cmp	ax, ds:win.line
	je	@@found
	mov	ax, -1
	and	ax, ax
	jmp	@@leave
@@found:
	mov	charsBefore, 0
	mov	ax, es:[bx].lineLength
	mov	charsBehind, ax
	add	bx, LINE_HEAD
	sub	ax, ax
@@leave:
	ret
NextPairLine	endp

; goes on by one character. AX as TwoChars. Sign flag or carry: the end of the text
NextPairChar	proc	near
	inc	bx
	inc	charsBefore
	dec	charsBehind
	jns	@@inLine
	call	NextPairLine
	jb	@@leave
	js	@@leave
@@inLine:
	call	TwoChars
@@leave:
	ret
NextPairChar	endp

; goes to the end of the line before
PreviousPairLine	proc	near
	dec	ds:win.line
	jne	@@found
	mov	ax, -1
	and	ax, ax
	jmp	@@leave
@@found:
	call	EK_FIND_CURSOR_LINE
	call	EK_LOAD_SEGMENT
	jb	@@leave
	mov	charsBehind, 0
	mov	ax, es:[bx].lineLength
	mov	charsBefore, ax
	add	bx, LINE_HEAD
	add	bx, ax
	sub	ax, ax
@@leave:
	ret
PreviousPairLine	endp

; Is AX what CX has? Carry: no. With CH = 0 only the first character counts
SamePair	proc	near
	cmp	cl, al
	jne	@@no
	test	ch, ch
	je	@@yes
	cmp	ch, ah
	jne	@@no
@@yes:
	ret
@@no:
	stc
	ret
SamePair	endp

; goes back by one character
PreviousPairChar	proc	near
	dec	bx
	inc	charsBehind
	dec	charsBefore
	jns	@@inLine
	call	PreviousPairLine
	jb	@@leave
	js	@@leave
@@inLine:
	call	TwoChars
@@leave:
	ret
PreviousPairChar	endp

; The cursor goes to the other one of the pair. AX = 0: forward, 1: backward, for those that look the same at
; both ends. Carry: the end of the text. The cursor stays when nothing is found
MatchPair	proc	near
	mov	backward, ax
	mov	ax, ds:win.column
	mov	oldColumn, ax
	mov	ax, ds:win.line
	mov	oldLine, ax
	sub	ax, ax
	mov	goBack, ax
	mov	nested, ax
	call	CharsAtCursor
	jb	@@jumpEndOfText
	les	bx, ds:win.keyTable
ifndef	BC30
	mov	es, es:[bx]
endif
	mov	bx, es:[keyPairs]
@@nextPair:
	test	es:[bx].pairKind, LAST_PAIR
	je	@@comparePair
	jmp	@@notFound
@@comparePair:
	mov	cx, word ptr es:[bx].pairOpen1
	mov	dx, word ptr es:[bx].pairClose1
	call	SamePair
	jae	@@found
	xchg	cx, dx
	call	SamePair
	jae	@@close
	add	bx, size PAIR
	jmp	@@nextPair
@@jumpEndOfText:
	jmp	@@endOfText
@@close:
	inc	goBack
@@found:
	mov	al, es:[bx].pairKind
	and	ax, NESTED
	mov	nested, ax
	mov	otherPair, dx
	mov	thisPair, cx
	cmp	cx, dx
	jne	@@search
	mov	ax, backward		; quotes: as the command says
	mov	goBack, ax
	mov	nested, 0
@@search:
	call	CharsAtCursor
	cmp	nested, 0
	jne	@@nestedPair
	mov	cx, thisPair
	test	ch, ch
	je	@@next
	cmp	goBack, 0
	jne	@@backOne
	call	NextPairChar
	jmp	@@next
@@backOne:
	call	PreviousPairChar
@@next:
	cmp	goBack, 0
	jne	@@back
	call	NextPairChar
	jmp	@@check
@@back:
	call	PreviousPairChar
@@check:
	jb	@@endOfText
	cmp	ax, -1
	je	@@notFound
	mov	cx, otherPair
	call	SamePair
	jb	@@next
@@here:
	push	bx
	call	EK_FIND_CURSOR
	call	EK_LOAD_SEGMENT
	pop	bx
	call	EK_GET_COLUMN
	call	EK_LOAD_EDIT
	mov	ds:win.column, ax
	call	EK_CENTER_FIX_SCREEN_POS
	call	EK_LOAD_EDIT
	clc
	jmp	@@leave
@@notFound:
	clc
	jmp	@@restore
@@endOfText:
	stc
@@restore:
	mov	ax, oldColumn
	mov	ds:win.column, ax
	mov	ax, oldLine
	mov	ds:win.line, ax
@@leave:
	ret
; depth counts the pairs that are open
@@nestedPair:
	mov	depth, 1
	mov	cx, thisPair
@@skipSecond:
	test	ch, ch
	je	@@nextNested
	cmp	goBack, 0
	jne	@@skipBack
	call	NextPairChar
	jmp	@@nextNested
@@skipBack:
	call	PreviousPairChar
@@nextNested:
	cmp	goBack, 0
	jne	@@backNested
	call	NextPairChar
	jmp	@@checkNested
@@backNested:
	call	PreviousPairChar
@@checkNested:
	jb	@@endOfText
	cmp	ax, -1
	je	@@notFound
	mov	cx, otherPair
	call	SamePair
	jb	@@sameAgain
	dec	depth
	je	@@here
	jmp	@@skipSecond
@@sameAgain:
	mov	cx, thisPair
	call	SamePair
	jb	@@nextNested
	inc	depth
	jmp	@@skipSecond
MatchPair	endp

; command
MCMD_MATCH_PAIR_RIGHT	proc	far
	EDITPROC	14h
	sub	ax, ax
	call	MatchPair
	LEAVEPROC
MCMD_MATCH_PAIR_RIGHT	endp

; command
MCMD_MATCH_PAIR_LEFT	proc	far
	EDITPROC	14h
	mov	ax, 1
	call	MatchPair
	LEAVEPROC
MCMD_MATCH_PAIR_LEFT	endp

EDIT2_TEXT	ends
	end
