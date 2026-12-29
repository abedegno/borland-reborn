; /* target: ovr382 */
; /* place: EDIT2_TEXT ovr382:1449 */
; /* opts: /ml /m3 */
; EDITFIND.ASM: searches for a text, and for the other one of a pair of brackets, quotes or comments.
;
; In a regular expression . is any character, [abc], [a-z] and [^a] are sets, * and + repeat what is before them,
; ^ at the begin and $ at the end are the begin and the end of a line, and \ takes the special meaning from the
; next character.

	locals
	include EDIT.INC

	extrn	EK_BLOCK_VISIBLE:far, EK_CENTER_FIX_SCREEN_POS:far, EK_FIND_A_LINE:far
	extrn	EK_FIND_CURSOR:far, EK_FIND_CURSOR_LINE:far, EK_GET_COLUMN:far, EK_LOAD_EDIT:far
	extrn	EK_LOAD_SEGMENT:far, EK_WIDTH_OF_LINE:far

FIND		struc			; the argument of MCMD_SEARCH
findOptions	dw	?		; FIND_
findLength	db	?
findText	db	?
FIND		ends
FIND_BACKWARD	equ	1
FIND_ENTIRE	equ	2		; from the begin of the text, or of the block, not from the cursor
FIND_BLOCK	equ	4		; in the block only
FIND_NO_CASE	equ	8		; capitals and small letters are the same
FIND_REGULAR	equ	10h
FIND_WORDS	equ	20h		; whole words only
MAX_PATTERN	equ	160

; partKind: of a part of a regular expression
PART_SET	equ	1
PART_REPEATED	equ	2
PART_LINE_END	equ	4
PART_ANY	equ	10h

PAIR		struc			; in the table of keys
pairKind	db	?		; 1: such pairs can be inside of each other; 2: the end of the list
pairOpen	db	?, ?		; one character or two
pairClose	db	?, ?
PAIR		ends
NESTED		equ	1
LAST_PAIR	equ	2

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
lineEnd		equ	word ptr [bp-22h]
foundLine	equ	word ptr [bp-24h]	; the line where the found text ends
pattern		equ	byte ptr [bp-0c4h]	; MAX_PATTERN bytes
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
	assume	cs:EDIT2_TEXT, ds:EDITDATA, ss:DGROUP
; the other modules of this segment
	extrn	EK_CURSOR_CHAR_LEFT:far, EK_CURSOR_CHAR_RIGHT:far, EK_END_CURSOR:far
	extrn	EK_IS_WORD_CHARACTER:far, MCMD_MOVE_TO_TEMP_POS:far, MCMD_SET_TEMP_POS:far
	public	MCMD_MATCH_PAIR_LEFT, MCMD_MATCH_PAIR_RIGHT, MCMD_SEARCH

; SI = the pattern on the stack, AL = its first character
BeginPattern	proc	near
	mov	ax, patternLength
	mov	patternLeft, ax
	lea	si, pattern
	mov	patternPlace, si
	mov	al, byte ptr ss:[si].lineLength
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
	lods	byte ptr ss:[si]
	dec	cx
	mov	setEnd, si
	mov	patternPlace, si
	jcxz	@@plain
	cmp	al, '['
	je	@@set
	cmp	al, '\'
	jne	@@plain
	lods	byte ptr ss:[si]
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
	mov	ah, byte ptr ss:[si].lineLength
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
@@set:
	lods	byte ptr ss:[si]
	cmp	al, ']'
	loopne	@@set
	je	@@setClosed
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
	cmp	al, 'A'
	jb	@@haveChar
	cmp	al, 'Z'
	ja	@@haveChar
	xor	al, 20h
@@haveChar:
	mov	dx, setEnd
	dec	dx
	cmp	byte ptr ss:[si].lineLength+1, 5eh
	jne	@@next
	inc	si
@@next:
	inc	si
	cmp	si, dx
	jae	@@notFound
	cmp	byte ptr ss:[si].lineLength, 2dh
	je	@@range
	cmp	al, byte ptr ss:[si].lineLength
	jne	@@next
@@found:
	mov	si, setPlace
	cmp	byte ptr ss:[si].lineLength+1, 5eh
	je	@@no
@@yes:
	clc
	ret
@@range:
	cmp	al, ss:[si-1]
	jb	@@skipEnd
	cmp	al, byte ptr ss:[si].lineLength+1
	jbe	@@found
@@skipEnd:
	inc	si
	jmp	@@next
@@notFound:
	mov	si, setPlace
	cmp	byte ptr ss:[si].lineLength+1, 5eh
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
	je	@@checkBlock
@@next:
	lods	byte ptr ss:[si]	; CR in the pattern: the end of the line, and the text goes on in the next one
	cmp	al, 13
	jne	@@inLine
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
	cmp	al, 'a'
	jb	@@withCase
	cmp	al, 'z'
	ja	@@withCase
	xor	al, es:[di]
	inc	di
	and	al, 0dfh
	jne	@@differs
@@fits:
	loop	@@next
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
	mov	ax, win.endLine
	cmp	ax, foundLine
	jb	@@differs
	ja	@@checkWord
	lea	ax, [bx].lineText
	mov	si, di
	sub	si, ax
	cmp	si, win.endColumn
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
	jbe	@@checkEnd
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
	sub	dx, 4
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
	cmp	al, 'a'
	jb	@@no
	cmp	al, 'z'
	ja	@@no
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
	lea	si, pattern
	cld
	cmp	byte ptr ss:[si].lineLength, 0dh	; the pattern begins with the end of a line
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
	lea	si, pattern
	cld
	lods	byte ptr ss:[si]
	test	searchOptions, FIND_NO_CASE
	je	@@withCaseBackward
	cmp	al, 'a'
	jb	@@withCaseBackward
	cmp	al, 'z'
	ja	@@withCaseBackward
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
	lea	si, pattern
	cld
	lods	byte ptr ss:[si]
	test	searchOptions, FIND_NO_CASE
	je	@@withCase
	cmp	al, 'a'
	jb	@@withCase
	cmp	al, 'z'
	ja	@@withCase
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
	sub	ax, 4
	mov	foundBegin, ax
	mov	ax, di
	add	ax, cx
	dec	ax
	mov	textLimit, ax
	call	BeginPattern
	cmp	al, '^'
	jne	@@checkLineEnd
; ^ fits at the begin of the line only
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
	sub	ax, 4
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
	sub	ax, 4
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
	EDITPROC	0c4h
	call	MCMD_SET_TEMP_POS
	call	EK_LOAD_EDIT
	les	bx, dword ptr argument
	mov	ax, es:[bx].findOptions
	mov	searchOptions, ax
	test	ax, 1
	je	@@prepare
	test	ax, 2
	jne	@@prepare
	mov	ax, win.line		; nothing is before the begin of the text
	or	ax, win.column
	dec	ax
	je	@@jumpNone
@@prepare:
	mov	al, es:[bx].findLength
	mov	ah, 0
	mov	patternLength, ax
	mov	cx, ax
	lea	di, pattern
	lea	si, [bx].findText
	jcxz	@@jumpNone
	push	ds
	push	ss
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
	cmp	al, 'A'
	jl	@@copy
	cmp	al, 'Z'
	jg	@@copy
	xor	al, 20h
@@copy:
	stosb
@@copied:
	loop	@@nextChar
	jmp	@@haveText
@@jumpNone:
	jmp	@@none
@@haveText:
	push	ss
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
	lea	di, pattern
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
@@ready:
	pop	ds
	push	win.column
	push	win.line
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
	mov	ax, win.endColumn
	mov	win.tempColumn, ax
	mov	ax, win.endLine
	mov	win.tempLine, ax
	jmp	@@jumpStart
@@blockBegin:
	mov	ax, win.blockColumn
	mov	win.tempColumn, ax
	mov	ax, win.blockLine
	mov	win.tempLine, ax
	jmp	@@jumpStart
@@nothing:
	pop	win.line
	pop	win.column
	jmp	@@none
@@fromCursor:
	test	searchOptions, FIND_BACKWARD
	je	@@forward
	call	MCMD_SET_TEMP_POS
	call	EK_LOAD_EDIT
	mov	ax, win.tempLine
	mov	bx, win.tempColumn
	cmp	ax, win.blockLine
	jb	@@nothing
	ja	@@checkEnd
	cmp	bx, win.blockColumn
	jb	@@nothing
@@checkEnd:
	cmp	ax, win.endLine
	jb	@@jumpStart
	je	@@sameLine
	mov	ax, win.endLine
	mov	win.tempLine, ax
	jmp	@@toBlockEnd
@@sameLine:
	cmp	bx, win.endColumn
	jbe	@@jumpStart
@@toBlockEnd:
	mov	bx, win.endColumn
	mov	win.tempColumn, bx
@@jumpStart:
	jmp	@@start
@@jumpNothing:
	jmp	@@nothing
@@forward:
	call	MCMD_SET_TEMP_POS
	call	EK_LOAD_EDIT
	mov	ax, win.tempLine
	mov	bx, win.tempColumn
	cmp	ax, win.endLine
	ja	@@jumpNothing
	jb	@@checkBegin
	cmp	bx, win.endColumn
	jae	@@jumpNothing
@@checkBegin:
	cmp	ax, win.blockLine
	ja	@@start
	je	@@sameLineBegin
	mov	ax, win.blockLine
	mov	win.tempLine, ax
	jmp	@@toBlockBegin
@@sameLineBegin:
	cmp	bx, win.blockColumn
	jae	@@checkColumn
@@toBlockBegin:
	mov	bx, win.blockColumn
	mov	win.tempColumn, bx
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
	mov	win.tempColumn, ax
	mov	win.tempLine, ax
	jmp	@@start
@@atCursor:
	test	searchOptions, FIND_BACKWARD
	jne	@@startHere
; behind the end of the line: from its end
@@checkColumn:
	call	EK_WIDTH_OF_LINE
	call	EK_LOAD_EDIT
	inc	ax
	cmp	ax, win.column
	jae	@@startHere
	call	EK_CURSOR_CHAR_RIGHT
	call	EK_LOAD_EDIT
@@startHere:
	call	MCMD_SET_TEMP_POS
	call	EK_LOAD_EDIT
@@start:
	mov	ax, win.tempLine
	mov	searchLine, ax
	pop	win.line
	pop	win.column
@@nextLine:
	mov	ax, win.tempLine
	push	ax
	call	EK_FIND_A_LINE
	call	EK_LOAD_SEGMENT
	pop	ax
	jb	@@none
	cmp	bx, dx
	je	@@none
	mov	cx, es:[bx].findOptions
	inc	cx
	test	searchOptions, FIND_BACKWARD
	jne	@@backward
	push	win.tempColumn
	pop	startColumn
	test	searchOptions, FIND_BLOCK
	je	@@searchLineNow
	cmp	ax, win.endLine
	ja	@@none
	jne	@@searchLineNow
	mov	cx, win.endColumn
	jmp	@@searchLineNow
@@backward:
	mov	startColumn, 1
	cmp	cx, win.tempColumn
	jbe	@@checkBlock
	mov	cx, win.tempColumn
@@checkBlock:
	test	searchOptions, FIND_BLOCK
	je	@@searchLineNow
	cmp	ax, win.blockLine
	ja	@@searchLineNow
	jb	@@none
	mov	di, win.blockColumn
	mov	startColumn, di
	jmp	@@searchLineNow
@@following:
	test	searchOptions, FIND_BACKWARD
	jne	@@lineBefore
	inc	win.tempLine
	inc	searchLine
	mov	win.tempColumn, 1
@@jumpNext:
	jmp	@@nextLine
@@lineBefore:
	mov	win.tempColumn, -1
	dec	win.tempLine
	dec	searchLine
	jne	@@jumpNext
@@none:
	mov	ax, -1
	mov	result, ax
	mov	foundColumn, ax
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
	push	win.column
	push	win.line
	push	ax
	push	dx
	mov	win.tempLine, si
	mov	win.tempColumn, di
	call	MCMD_MOVE_TO_TEMP_POS
	call	EK_LOAD_EDIT
	pop	foundColumn
	pop	win.tempLine
	pop	ax
	pop	dx
	cmp	ax, win.line
	jne	@@found
	cmp	dx, win.column
	jne	@@found
	mov	win.line, ax
	mov	win.column, dx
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
	cmp	ax, win.line
	jne	@@retry
	cmp	dx, win.column
	jne	@@retry
	jmp	@@none
@@retry:
	push	dx
	push	ax
	jmp	@@startHere
@@found:
	sub	ax, ax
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
	sub	ax, 5
	mov	charsBefore, ax
	neg	ax
	add	ax, es:[di].lineLength
	mov	charsBehind, ax
	call	TwoChars
@@leave:
	ret
CharsAtCursor	endp

; goes to the begin of the next line. Sign flag: there is none
NextPairLine	proc	near
	inc	win.line
	mov	ax, win.line
	push	ax
	call	EK_FIND_CURSOR_LINE
	call	EK_LOAD_SEGMENT
	pop	ax
	jb	@@leave
	cmp	ax, win.line
	je	@@found
	mov	ax, -1
	and	ax, ax
	jmp	@@leave
@@found:
	mov	charsBefore, 0
	mov	ax, es:[bx].lineLength
	mov	charsBehind, ax
	add	bx, 5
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
	dec	win.line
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
	add	bx, 5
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
	mov	ax, win.column
	mov	oldColumn, ax
	mov	ax, win.line
	mov	oldLine, ax
	sub	ax, ax
	mov	goBack, ax
	mov	nested, ax
	call	CharsAtCursor
	jb	@@jumpEndOfText
	les	bx, win.keyTable
	mov	es, es:[bx]
	mov	bx, es:[2]		; KEYTABLE.keyPairs
@@nextPair:
	test	es:[bx].pairKind, LAST_PAIR
	je	@@comparePair
	jmp	@@notFound
@@comparePair:
	mov	cx, word ptr es:[bx].pairOpen
	mov	dx, word ptr es:[bx].pairClose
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
	mov	win.column, ax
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
	mov	win.column, ax
	mov	ax, oldLine
	mov	win.line, ax
@@leave:
	ret
; depth counts the pairs that are open
@@nestedPair:
	mov	depth, PART_SET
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
