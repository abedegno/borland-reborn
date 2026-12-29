; /* target: ovr380 */
; /* place: EDIT0_TEXT ovr380:126A */
; /* opts: /ml /m3 */
; EDITCMDS.ASM: the table of the commands, and the keys that stand for them.
;
; The table of keys (EDITKEYS.ASM has the default one, and TEMC makes others) gives a macro for each key: the
; numbers of commands, up to EndMacro. Some commands read their argument from the macro. A key without a macro is
; a character for the text, or not ours, and then the IDE gets it back with result -1.

	locals
	include EDIT.INC

_BSS	segment	word public 'BSS'
	extrn	editData:dword
_BSS	ends

	extrn	BackspaceDelete:far, BottomOfScreen:far, ClearText:far, CopyBlock:far
	extrn	CursorCharLeft:far, CursorCharRight:far, CursorDown:far, CursorLeft:far
	extrn	CursorOffset:far, CursorRight:far, CursorSwitchedLeft:far, CursorSwitchedRight:far
	extrn	CursorUp:far, DeleteBlock:far, DeleteChar:far, DeleteLine:far, DeleteToEOL:far
	extrn	DeleteWord:far, EndCursor:far, EndUndoGroup:far, FixCursorPos:far, FixScreenPos:far
	extrn	GotoOldLine:far, GotoPosition:far, HideBlock:far, HighlightBlock:far, HomeCursor:far
	extrn	IndentBlock:far, InsertKey:far, InsertPlain:far, InsertString:far, InsertText:far
	extrn	LeftOfLine:far, LoadEdit:far, LoadTextFile:far, MarkBufModified:far
	extrn	MarkBufUnModified:far, MatchPairBackward:far, MatchPairForward:far, MoveBlock:far
	extrn	MoveToBlockBeg:far, MoveToBlockEnd:far, MoveToMark:far, MoveToPrevPos:far
	extrn	MoveToTempPos:far, NumberLines:far, OldLineNumber:far, OutdentBlock:far, PageDown:far
	extrn	PageScreenDown:far, PageScreenUp:far, PageUp:far, ReadBlock:far, ReadCharAtTemp:far
	extrn	ReDo:far, ReplaceFound:far, RightOfLine:far, RightOfWord:far, ScrollScreenDown:far
	extrn	ScrollScreenUp:far, Search:far, SetAutoIndent:far, SetAutoOutdent:far, SetBlockBeg:far
	extrn	SetBlockEnd:far, SetCursorThroughTabMode:far, SetInsertMode:far, SetMark:far
	extrn	SetOptimalFillMode:far, SetPrevPos:far, SetTabbingMode:far, SetTempPos:far
	extrn	SmartTab:far, SwapPrevPos:far, ToggleAutoIndent:far, ToggleAutoOutdent:far
	extrn	ToggleCursorThroughTabMode:far, ToggleHideBlock:far, ToggleInsert:far
	extrn	ToggleOptimalFillMode:far, ToggleTabbingMode:far, TopOfScreen:far, UnDo:far
	extrn	WordLeft:far, WordRight:far, WriteBlock:far, WriteTextFile:far

COMMANDS	equ	98
KEYTABLE	struc
keySize		dw	?
keyPairs	dw	?		; what MatchPairForward knows
wordChars	db	32 dup (?)	; a set of characters
commandKeys	db	32 dup (?)	; and of the keys in the first list
keyOffset	dw	?		; the lists: this and the next word for each
keyCount	dw	?
KEYTABLE	ends

KEYENTRY	struc
keyChar		db	?
keyShift	db	?		; SAME_
keyMacro	dw	?		; offset
KEYENTRY	ends
SAME_CTRL	equ	1		; of the keys after the first: Ctrl and the letter is the same as the letter
SAME_CASE	equ	2

LITERAL		equ	80h		; keyList: LiteralKey was the last command

EDIT0_TEXT	segment	byte public 'CODE'
	assume	cs:EDIT0_TEXT, ds:EDITDATA, ss:DGROUP
; the other modules of this segment
	extrn	CenterFixScreenPos:far, CountLinesCommand:far, FileClose:far, FileOpen:far
	extrn	FileRead:far, FileSeek:far, FullPaintScreen:far, JoinTexts:far, PackTextsCommand:far
	extrn	PaintIfNoKey:far, PaintScreen:far, ShowCursor:far, SmartRefreshScreen:far
	public	DoCommand, EndMacro, KeyCommand, LiteralKey, NextKeyTable, NextMacroByte, NoCommand
	public	ReturnCommand

; The commands. The names are those of TEMC where it has one. The number of a command is what TEMC writes, and the
; IDE calls CallEditor with it
commands	label	dword
	dd	NoCommand		; 0
	dd	EndMacro		; 1
	dd	NextKeyTable		; 2
	dd	ReturnCommand		; 3
	dd	LoadTextFile		; 4
	dd	WriteTextFile		; 5
	dd	ReadBlock		; 6
	dd	WriteBlock		; 7
	dd	FullPaintScreen		; 8
	dd	PaintScreen		; 9
	dd	SmartRefreshScreen	; 10
	dd	Search			; 11
	dd	NumberLines		; 12
	dd	PackTextsCommand	; 13
	dd	ClearText		; 14
	dd	GotoOldLine		; 15
	dd	OldLineNumber		; 16
	dd	CursorRight		; 17
	dd	CursorLeft		; 18
	dd	CursorCharRight		; 19
	dd	CursorCharLeft		; 20
	dd	CursorUp		; 21
	dd	CursorDown		; 22
	dd	WordLeft		; 23
	dd	WordRight		; 24
	dd	ScrollScreenUp		; 25
	dd	ScrollScreenDown	; 26
	dd	PageScreenUp		; 27
	dd	PageScreenDown		; 28
	dd	LeftOfLine		; 29
	dd	RightOfLine		; 30
	dd	TopOfScreen		; 31
	dd	BottomOfScreen		; 32
	dd	HomeCursor		; 33
	dd	EndCursor		; 34
	dd	ToggleInsert		; 35
	dd	SetInsertMode		; 36
	dd	DeleteLine		; 37
	dd	DeleteToEOL		; 38
	dd	DeleteWord		; 39
	dd	DeleteChar		; 40
	dd	BackspaceDelete		; 41
	dd	SetBlockBeg		; 42
	dd	SetBlockEnd		; 43
	dd	HighlightBlock		; 44
	dd	ToggleHideBlock		; 45
	dd	MoveToBlockBeg		; 46
	dd	MoveToBlockEnd		; 47
	dd	CopyBlock		; 48
	dd	MoveBlock		; 49
	dd	DeleteBlock		; 50
	dd	SetPrevPos		; 51
	dd	SwapPrevPos		; 52
	dd	MoveToPrevPos		; 53
	dd	MoveToMark		; 54
	dd	SetMark			; 55
	dd	InsertText		; 56
	dd	LiteralKey		; 57
	dd	FileSeek		; 58
	dd	FileRead		; 59
	dd	CountLinesCommand	; 60
	dd	FixCursorPos		; 61
	dd	FixScreenPos		; 62
	dd	CenterFixScreenPos	; 63
	dd	ReplaceFound		; 64
	dd	SetTempPos		; 65
	dd	MoveToTempPos		; 66
	dd	ReadCharAtTemp		; 67
	dd	InsertString		; 68
	dd	IndentBlock		; 69
	dd	OutdentBlock		; 70
	dd	ToggleAutoIndent	; 71
	dd	SetAutoIndent		; 72
	dd	ToggleAutoOutdent	; 73
	dd	SetAutoOutdent		; 74
	dd	RightOfWord		; 75
	dd	MatchPairForward	; 76
	dd	MatchPairBackward	; 77
	dd	HideBlock		; 78
	dd	SetTabbingMode		; 79
	dd	ToggleTabbingMode	; 80
	dd	SetOptimalFillMode	; 81
	dd	ToggleOptimalFillMode	; 82
	dd	SmartTab		; 83
	dd	CursorSwitchedRight	; 84
	dd	CursorSwitchedLeft	; 85
	dd	PageUp			; 86
	dd	PageDown		; 87
	dd	CursorOffset		; 88
	dd	ToggleCursorThroughTabMode	; 89
	dd	SetCursorThroughTabMode	; 90
	dd	UnDo			; 91
	dd	ReDo			; 92
	dd	FileOpen		; 93
	dd	FileClose		; 94
	dd	MarkBufModified		; 95
	dd	MarkBufUnModified	; 96
	dd	GotoPosition		; 97

; does what the key in key stands for. AX = the result of CallEditor
KeyCommand	proc	far
	EDITPROC
	sub	ax, ax
	mov	result, ax
	mov	failures, al
	les	bx, win.keyTable
	mov	es, es:[bx]
	mov	ax, key
	cmp	ax, 0effh		; Ctrl-Backspace, as some BIOSes give it
	jne	@@notCtrlBack
	mov	ah, 1bh
	jmp	@@noScan
@@notCtrlBack:
	cmp	ax, 372ah		; the grey keys *, - and +, Backspace and Tab: like those without a character
	je	@@noScan
	cmp	ax, 4a2dh
	je	@@noScan
	cmp	ax, 4e2bh
	je	@@noScan
	cmp	ax, 0e08h
	je	@@noScan
	cmp	ax, 0f09h
	jne	@@haveKey
	mov	ah, al
@@noScan:
	sub	al, al
	mov	key, ax
@@haveKey:
	sub	bx, bx
	xchg	keyList, bl
	mov	blockBreaks, bl
@@search:
	shl	bl, 1
	jne	@@list
	jae	@@firstKey
	jmp	@@literal
@@firstKey:
	test	al, al
	jne	@@inSet
	mov	al, byte ptr key+1
	mov	bx, 2
	jmp	@@list
@@inSet:
	sub	ah, ah			; the first list has the keys of the set only
	mov	si, ax
	mov	cl, 3
	shr	si, cl
	mov	ah, 80h
	mov	cl, al
	and	cl, 7
	shr	ah, cl
	and	ah, es:commandKeys[si]
	jne	@@list
	jmp	@@insert
; BX = the list. AL = the key, and with it AH = Ctrl and the letter, DL = as AL but for a letter, then the same
; as AH, DH = the small letter
@@list:
	shl	bx, 1
	mov	cx, es:keyCount[bx]
	mov	bx, es:keyOffset[bx]
	jcxz	@@notFound
	mov	ah, al
	mov	dx, ax
	cmp	al, 1
	jb	@@nextEntry
	cmp	al, 'Z'-40h
	jbe	@@letter
	cmp	al, 1fh
	jbe	@@control
	cmp	al, 'A'
	jb	@@nextEntry
	cmp	al, 'Z'
	jbe	@@letter
	cmp	al, '['
	jb	@@nextEntry
	cmp	al, '^'
	jbe	@@control
	cmp	al, 'a'
	jb	@@nextEntry
	cmp	al, 'z'
	ja	@@nextEntry
@@letter:
	and	dl, 1fh
	mov	ah, dl
	or	ah, 40h
	or	dh, 60h
	jmp	@@nextEntry
@@control:
	and	dl, 1fh
	mov	ah, dl
	or	ah, 40h
	jmp	@@nextEntry
@@nextEntry:
	test	es:[bx].keyShift, SAME_CTRL
	jne	@@withCtrl
	cmp	al, 1fh
	jbe	@@compare
	test	es:[bx].keyShift, SAME_CASE
	jne	@@withCtrl
@@compare:
	cmp	al, es:[bx].keyChar
	jne	@@notThis
@@jumpFound:
	jmp	@@found
@@notThis:
	add	bx, size KEYENTRY
	loop	@@nextEntry
	jmp	@@notFound
@@withCtrl:
	cmp	ah, es:[bx].keyChar
	je	@@jumpFound
	cmp	dh, es:[bx].keyChar
	je	@@jumpFound
	test	es:[bx].keyShift, SAME_CTRL
	je	@@notThisEither
	cmp	dl, es:[bx].keyChar
	je	@@jumpFound
@@notThisEither:
	add	bx, size KEYENTRY
	loop	@@nextEntry
; a grey key without a command is its character
@@notFound:
	mov	ah, '*'
	cmp	al, '7'
	je	@@greyKey
	mov	ah, '-'
	cmp	al, 'J'
	je	@@greyKey
	mov	ah, '+'
	cmp	al, 'N'
	je	@@greyKey
	mov	ah, 8
	cmp	al, 0eh
	je	@@greyKey
	mov	ah, 9
	cmp	al, 0fh
	jne	@@unknown
@@greyKey:
	mov	al, ah
	sub	ah, ah
	mov	key, ax
	sub	bh, bh
	mov	bl, blockBreaks
	jmp	@@search
@@unknown:
	call	JoinTexts		; a key of a list after the first, or without a character
	call	LoadEdit
	mov	ax, -1
	mov	result, ax
	jmp	@@leave
@@insert:
	cmp	blockBreaks, 0
	jne	@@notFound
	call	EndUndoGroup
	call	InsertKey
	jb	@@jumpDone
	jmp	@@inserted
@@literal:
	call	EndUndoGroup
	call	InsertPlain
	jb	@@jumpDone
@@inserted:
	call	ShowCursor
	call	JoinTexts
	call	EndUndoGroup
	call	PaintIfNoKey
	call	LoadEdit
@@jumpDone:
	jmp	@@finish
@@found:
	mov	al, es:[bx].keyShift
	mov	keyModifier, al
	mov	ax, es:[bx].keyMacro
	mov	macroPlace, ax
	call	EndUndoGroup
	call	LoadEdit
@@nextCommand:
	les	bx, win.keyTable	; the macro
	mov	es, es:[bx]
	mov	bx, macroPlace
	mov	al, es:[bx]
	inc	macroPlace
	mov	ah, 0
	cmp	al, 1
	jbe	@@command
; after LiteralKey the next byte is a character
	test	keyList, LITERAL
	je	@@command
	and	keyList, low (not LITERAL)
	mov	byte ptr key, al
	call	InsertPlain
	jmp	@@done
@@command:
	cmp	ax, COMMANDS
	jb	@@known
	jmp	@@nextCommand
@@known:
	shl	ax, 1
	shl	ax, 1
	mov	bx, ax
	cld
	call	commands[bx]
@@done:
	push	ss
	pop	ds
	lds	bx, ds:editData
	mov	ds, [bx]
	mov	ax, result
	test	ax, ax
	je	@@nextCommand
@@finish:
	sub	ax, ax
	mov	al, failures
	test	al, al
	je	@@noFailure
	push	ax
	call	ShowCursor
	call	JoinTexts
	call	FullPaintScreen
	call	LoadEdit
	pop	ax
	mov	result, ax
	mov	failures, al
	mov	ax, -2
	jmp	@@leave
@@noFailure:
	mov	ax, result
	cmp	ax, -2
	jne	@@leave
	sub	ax, ax
@@leave:
	LEAVEPROC
KeyCommand	endp

; command: leaves with the next word of the macro, whose high byte is first, as the result
ReturnCommand	proc	far
	EDITPROC
	call	NextMacroByte
	mov	ah, al
	call	NextMacroByte
	call	LoadEdit
	xchg	ah, al
	mov	result, ax
	LEAVEPROC
ReturnCommand	endp

; command: the end of a macro
EndMacro	proc	far
	EDITPROC
	call	JoinTexts
	call	EndUndoGroup
	call	PaintIfNoKey
	call	LoadEdit
	mov	result, -2
	LEAVEPROC
EndMacro	endp

; does the command key. AX = the result of CallEditor
DoCommand	proc	far
	EDITPROC
	sub	ax, ax
	mov	result, ax
	mov	failures, al
	mov	al, byte ptr key
	mov	ah, 0
	cmp	ax, COMMANDS
	jb	@@known
	mov	ax, -1
	jmp	@@leave
@@known:
	shl	ax, 1
	shl	ax, 1
	mov	bx, ax
	cld
	call	commands[bx]
	push	ss
	pop	ds
	lds	bx, ds:editData
	mov	ds, [bx]
	sub	ax, ax
	mov	al, failures
	test	al, al
	je	@@noFailure
	push	ax
	call	JoinTexts
	call	FullPaintScreen
	call	LoadEdit
	pop	ax
	mov	result, ax
	mov	failures, al
	mov	ax, -2
	jmp	@@leave
@@noFailure:
	mov	ax, result
	cmp	ax, -2
	jne	@@leave
	sub	ax, ax
@@leave:
	LEAVEPROC
DoCommand	endp

; command: the next key is looked for in the list whose number follows in the macro
NextKeyTable	proc	far
	EDITPROC
	call	NextMacroByte
	call	LoadEdit
	mov	keyList, al
	LEAVEPROC
NextKeyTable	endp

; command: the next key is a character
LiteralKey	proc	far
	EDITPROC
	mov	keyList, LITERAL
	LEAVEPROC
LiteralKey	endp

; command 0: does nothing
NoCommand	proc	far
	EDITPROC
	LEAVEPROC
NoCommand	endp

; AL = the next byte of the macro
NextMacroByte	proc	far
	EDITPROC
	push	es
	les	bx, win.keyTable
	mov	es, es:[bx]
	mov	bx, macroPlace
	mov	al, es:[bx]
	pop	es
	inc	macroPlace
	LEAVEPROC
NextMacroByte	endp

EDIT0_TEXT	ends
	end
