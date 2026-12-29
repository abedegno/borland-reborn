; /* target: ovr380 */
; /* place: EDIT0_TEXT ovr380:126A */
; /* opts: /ml /m3 */
; EDITCMDS.ASM: the table of the commands, and the keys that stand for them.
;
; The table of keys (EDITKEYS.ASM has the default one, and TEMC makes others) gives a macro for each key: the
; numbers of commands, up to MCMD_MACRO_END. Some commands read their argument from the macro. A key without a
; macro is a character for the text, or not ours, and then the IDE gets it back with result -1.

	locals
	include EDIT.INC

_DATA	segment	word public 'DATA'
	extrn	editData:dword
_DATA	ends

	extrn	EK_END_UNDO_GROUP:far, EK_INSERT_LITERAL:far, EK_LOAD_EDIT:far, EK_TYPE_CHAR:far
	extrn	MCMD_BACKSPACE_DELETE:far, MCMD_BLOCK_WRITE:far, MCMD_BOTTOM_OF_SCREEN:far
	extrn	MCMD_CLEAR_TEXT:far, MCMD_COPY_BLOCK:far, MCMD_CURSOR_CHAR_LEFT:far
	extrn	MCMD_CURSOR_CHAR_RIGHT:far, MCMD_CURSOR_DOWN:far, MCMD_CURSOR_LEFT:far
	extrn	MCMD_CURSOR_RIGHT:far, MCMD_CURSOR_SWITCHED_LEFT:far
	extrn	MCMD_CURSOR_SWITCHED_RIGHT:far, MCMD_CURSOR_UP:far, MCMD_DELETE_BLOCK:far
	extrn	MCMD_DELETE_CHARACTER:far, MCMD_DELETE_LINE:far, MCMD_DELETE_TO_END_OF_LINE:far
	extrn	MCMD_DELETE_WORD:far, MCMD_END_CURSOR:far, MCMD_FIX_CURSOR_POS:far
	extrn	MCMD_FIX_SCREEN_POS:far, MCMD_GET_CURSOR:far, MCMD_GO_TO_POSITION:far
	extrn	MCMD_GOTO_OLD_LINE:far, MCMD_HIDE_BLOCK:far, MCMD_HOME_CURSOR:far
	extrn	MCMD_INDENT_BLOCK:far, MCMD_INSERT_STRING:far, MCMD_INSERT_TEXT:far
	extrn	MCMD_LEFT_OF_LINE:far, MCMD_MARK_BUF_MODIFIED:far, MCMD_MARK_BUF_UNMODIFIED:far
	extrn	MCMD_MATCH_PAIR_LEFT:far, MCMD_MATCH_PAIR_RIGHT:far, MCMD_MOVE_BLOCK:far
	extrn	MCMD_MOVE_TO_BLOCK_BEG:far, MCMD_MOVE_TO_BLOCK_END:far, MCMD_MOVE_TO_MARK:far
	extrn	MCMD_MOVE_TO_PREV_POS:far, MCMD_MOVE_TO_TEMP_POS:far, MCMD_NUMBER_LINES:far
	extrn	MCMD_OLD_LINE_NUMBER:far, MCMD_OUTDENT_BLOCK:far, MCMD_PAGE_DOWN:far
	extrn	MCMD_PAGE_UP:far, MCMD_READ_BLOCK:far, MCMD_READ_CHAR_AT_TEMP:far
	extrn	MCMD_READ_FILE:far, MCMD_REDO:far, MCMD_REPLACE_FOUND:far
	extrn	MCMD_RIGHT_OF_LINE:far, MCMD_RIGHT_OF_WORD:far, MCMD_SCROLL_DOWN:far
	extrn	MCMD_SCROLL_FORWARD_PAGE:far, MCMD_SCROLL_PRIOR_PAGE:far, MCMD_SCROLL_UP:far
	extrn	MCMD_SEARCH:far, MCMD_SET_AUTO_INDENT:far, MCMD_SET_AUTO_OUTDENT:far
	extrn	MCMD_SET_BLOCK_BEG:far, MCMD_SET_BLOCK_END:far, MCMD_SET_CURSOR_THROUGH_TABS:far
	extrn	MCMD_SET_INSERT_MODE:far, MCMD_SET_MARK:far, MCMD_SET_OPTIMAL_FILL_MODE:far
	extrn	MCMD_SET_PREV_POS:far, MCMD_SET_TABBING_MODE:far, MCMD_SET_TEMP_POS:far
	extrn	MCMD_SHOW_BLOCK:far, MCMD_SMART_TAB:far, MCMD_SWAP_PREV_POS:far
	extrn	MCMD_TOGGLE_AUTO_INDENT:far, MCMD_TOGGLE_AUTO_OUTDENT:far
	extrn	MCMD_TOGGLE_CURSOR_THROUGH_TABS:far, MCMD_TOGGLE_HIDE_BLOCK:far
	extrn	MCMD_TOGGLE_INSERT:far, MCMD_TOGGLE_OPTIMAL_FILL_MODE:far
	extrn	MCMD_TOGGLE_TABBING_MODE:far, MCMD_TOP_OF_SCREEN:far, MCMD_UNDO:far
	extrn	MCMD_WORD_LEFT:far, MCMD_WORD_RIGHT:far, MCMD_WRITE_FILE:far

COMMANDS	equ	98
KEYTABLE	struc
keySize		dw	?
keyPairs	dw	?		; what MCMD_MATCH_PAIR_RIGHT knows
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

LITERAL		equ	80h		; keyList: MCMD_INSERT_LITERAL was the last command

EDIT0_TEXT	segment	byte public 'CODE'
	assume	cs:EDIT0_TEXT, ds:EDITDATA, ss:DGROUP
; the other modules of this segment
	extrn	EK_CENTER_FIX_SCREEN_POS:far, EK_COMBINE_TWO_SEGMENTS:far
	extrn	EK_PAINT_IF_NO_KEY:far, MCMD_CENTER_FIX_SCREEN_POS:far, MCMD_COUNT_LINES:far
	extrn	MCMD_FILE_CLOSE:far, MCMD_FULL_PAINT_SCREEN:far, MCMD_OPEN_TEXT:far
	extrn	MCMD_PACK_SEGMENTS:far, MCMD_PAINT_SCREEN:far, MCMD_READ_TEXT:far, MCMD_SEEK:far
	extrn	MCMD_SMART_REFRESH_SCREEN:far
	public	EK_DO_KEY, EK_NEXT_COMMAND_BYTE, EK_RUN_CMD, MCMD_INSERT_LITERAL, MCMD_MACRO_END
	public	MCMD_NEXT_KEY_TABLE, MCMD_NOP, MCMD_RETURN

; The commands. The names are those of TEMC where it has one. The number of a command is what TEMC writes, and the
; IDE calls CallEditor with it
commands	label	dword
	dd	MCMD_NOP		; 0
	dd	MCMD_MACRO_END		; 1
	dd	MCMD_NEXT_KEY_TABLE	; 2
	dd	MCMD_RETURN		; 3
	dd	MCMD_READ_FILE		; 4
	dd	MCMD_WRITE_FILE		; 5
	dd	MCMD_READ_BLOCK		; 6
	dd	MCMD_BLOCK_WRITE	; 7
	dd	MCMD_FULL_PAINT_SCREEN	; 8
	dd	MCMD_PAINT_SCREEN	; 9
	dd	MCMD_SMART_REFRESH_SCREEN	; 10
	dd	MCMD_SEARCH		; 11
	dd	MCMD_NUMBER_LINES	; 12
	dd	MCMD_PACK_SEGMENTS	; 13
	dd	MCMD_CLEAR_TEXT		; 14
	dd	MCMD_GOTO_OLD_LINE	; 15
	dd	MCMD_OLD_LINE_NUMBER	; 16
	dd	MCMD_CURSOR_RIGHT	; 17
	dd	MCMD_CURSOR_LEFT	; 18
	dd	MCMD_CURSOR_CHAR_RIGHT	; 19
	dd	MCMD_CURSOR_CHAR_LEFT	; 20
	dd	MCMD_CURSOR_UP		; 21
	dd	MCMD_CURSOR_DOWN	; 22
	dd	MCMD_WORD_LEFT		; 23
	dd	MCMD_WORD_RIGHT		; 24
	dd	MCMD_SCROLL_UP		; 25
	dd	MCMD_SCROLL_DOWN	; 26
	dd	MCMD_SCROLL_PRIOR_PAGE	; 27
	dd	MCMD_SCROLL_FORWARD_PAGE	; 28
	dd	MCMD_LEFT_OF_LINE	; 29
	dd	MCMD_RIGHT_OF_LINE	; 30
	dd	MCMD_TOP_OF_SCREEN	; 31
	dd	MCMD_BOTTOM_OF_SCREEN	; 32
	dd	MCMD_HOME_CURSOR	; 33
	dd	MCMD_END_CURSOR		; 34
	dd	MCMD_TOGGLE_INSERT	; 35
	dd	MCMD_SET_INSERT_MODE	; 36
	dd	MCMD_DELETE_LINE	; 37
	dd	MCMD_DELETE_TO_END_OF_LINE	; 38
	dd	MCMD_DELETE_WORD	; 39
	dd	MCMD_DELETE_CHARACTER	; 40
	dd	MCMD_BACKSPACE_DELETE	; 41
	dd	MCMD_SET_BLOCK_BEG	; 42
	dd	MCMD_SET_BLOCK_END	; 43
	dd	MCMD_SHOW_BLOCK		; 44
	dd	MCMD_TOGGLE_HIDE_BLOCK	; 45
	dd	MCMD_MOVE_TO_BLOCK_BEG	; 46
	dd	MCMD_MOVE_TO_BLOCK_END	; 47
	dd	MCMD_COPY_BLOCK		; 48
	dd	MCMD_MOVE_BLOCK		; 49
	dd	MCMD_DELETE_BLOCK	; 50
	dd	MCMD_SET_PREV_POS	; 51
	dd	MCMD_SWAP_PREV_POS	; 52
	dd	MCMD_MOVE_TO_PREV_POS	; 53
	dd	MCMD_MOVE_TO_MARK	; 54
	dd	MCMD_SET_MARK		; 55
	dd	MCMD_INSERT_TEXT	; 56
	dd	MCMD_INSERT_LITERAL	; 57
	dd	MCMD_SEEK		; 58
	dd	MCMD_READ_TEXT		; 59
	dd	MCMD_COUNT_LINES	; 60
	dd	MCMD_FIX_CURSOR_POS	; 61
	dd	MCMD_FIX_SCREEN_POS	; 62
	dd	MCMD_CENTER_FIX_SCREEN_POS	; 63
	dd	MCMD_REPLACE_FOUND	; 64
	dd	MCMD_SET_TEMP_POS	; 65
	dd	MCMD_MOVE_TO_TEMP_POS	; 66
	dd	MCMD_READ_CHAR_AT_TEMP	; 67
	dd	MCMD_INSERT_STRING	; 68
	dd	MCMD_INDENT_BLOCK	; 69
	dd	MCMD_OUTDENT_BLOCK	; 70
	dd	MCMD_TOGGLE_AUTO_INDENT	; 71
	dd	MCMD_SET_AUTO_INDENT	; 72
	dd	MCMD_TOGGLE_AUTO_OUTDENT	; 73
	dd	MCMD_SET_AUTO_OUTDENT	; 74
	dd	MCMD_RIGHT_OF_WORD	; 75
	dd	MCMD_MATCH_PAIR_RIGHT	; 76
	dd	MCMD_MATCH_PAIR_LEFT	; 77
	dd	MCMD_HIDE_BLOCK		; 78
	dd	MCMD_SET_TABBING_MODE	; 79
	dd	MCMD_TOGGLE_TABBING_MODE	; 80
	dd	MCMD_SET_OPTIMAL_FILL_MODE	; 81
	dd	MCMD_TOGGLE_OPTIMAL_FILL_MODE	; 82
	dd	MCMD_SMART_TAB		; 83
	dd	MCMD_CURSOR_SWITCHED_RIGHT	; 84
	dd	MCMD_CURSOR_SWITCHED_LEFT	; 85
	dd	MCMD_PAGE_UP		; 86
	dd	MCMD_PAGE_DOWN		; 87
	dd	MCMD_GET_CURSOR		; 88
	dd	MCMD_TOGGLE_CURSOR_THROUGH_TABS	; 89
	dd	MCMD_SET_CURSOR_THROUGH_TABS	; 90
	dd	MCMD_UNDO		; 91
	dd	MCMD_REDO		; 92
	dd	MCMD_OPEN_TEXT		; 93
	dd	MCMD_FILE_CLOSE		; 94
	dd	MCMD_MARK_BUF_MODIFIED	; 95
	dd	MCMD_MARK_BUF_UNMODIFIED	; 96
	dd	MCMD_GO_TO_POSITION	; 97

; does what the key in key stands for. AX = the result of CallEditor
EK_DO_KEY	proc	far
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
	call	EK_COMBINE_TWO_SEGMENTS	; a key of a list after the first, or without a character
	call	EK_LOAD_EDIT
	mov	ax, -1
	mov	result, ax
	jmp	@@leave
@@insert:
	cmp	blockBreaks, 0
	jne	@@notFound
	call	EK_END_UNDO_GROUP
	call	EK_TYPE_CHAR
	jb	@@jumpDone
	jmp	@@inserted
@@literal:
	call	EK_END_UNDO_GROUP
	call	EK_INSERT_LITERAL
	jb	@@jumpDone
@@inserted:
	call	EK_CENTER_FIX_SCREEN_POS
	call	EK_COMBINE_TWO_SEGMENTS
	call	EK_END_UNDO_GROUP
	call	EK_PAINT_IF_NO_KEY
	call	EK_LOAD_EDIT
@@jumpDone:
	jmp	@@finish
@@found:
	mov	al, es:[bx].keyShift
	mov	keyModifier, al
	mov	ax, es:[bx].keyMacro
	mov	macroPlace, ax
	call	EK_END_UNDO_GROUP
	call	EK_LOAD_EDIT
@@nextCommand:
	les	bx, win.keyTable	; the macro
	mov	es, es:[bx]
	mov	bx, macroPlace
	mov	al, es:[bx]
	inc	macroPlace
	mov	ah, 0
	cmp	al, 1
	jbe	@@command
; after MCMD_INSERT_LITERAL the next byte is a character
	test	keyList, LITERAL
	je	@@command
	and	keyList, low (not LITERAL)
	mov	byte ptr key, al
	call	EK_INSERT_LITERAL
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
	assume	ds:DGROUP
	lds	bx, editData
	mov	ds, [bx]
	assume	ds:EDITDATA
	mov	ax, result
	test	ax, ax
	je	@@nextCommand
@@finish:
	sub	ax, ax
	mov	al, failures
	test	al, al
	je	@@noFailure
	push	ax
	call	EK_CENTER_FIX_SCREEN_POS
	call	EK_COMBINE_TWO_SEGMENTS
	call	MCMD_FULL_PAINT_SCREEN
	call	EK_LOAD_EDIT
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
EK_DO_KEY	endp

; command: leaves with the next word of the macro, whose high byte is first, as the result
MCMD_RETURN	proc	far
	EDITPROC
	call	EK_NEXT_COMMAND_BYTE
	mov	ah, al
	call	EK_NEXT_COMMAND_BYTE
	call	EK_LOAD_EDIT
	xchg	ah, al
	mov	result, ax
	LEAVEPROC
MCMD_RETURN	endp

; command: the end of a macro
MCMD_MACRO_END	proc	far
	EDITPROC
	call	EK_COMBINE_TWO_SEGMENTS
	call	EK_END_UNDO_GROUP
	call	EK_PAINT_IF_NO_KEY
	call	EK_LOAD_EDIT
	mov	result, -2
	LEAVEPROC
MCMD_MACRO_END	endp

; does the command key. AX = the result of CallEditor
EK_RUN_CMD	proc	far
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
	assume	ds:DGROUP
	lds	bx, editData
	mov	ds, [bx]
	assume	ds:EDITDATA
	sub	ax, ax
	mov	al, failures
	test	al, al
	je	@@noFailure
	push	ax
	call	EK_COMBINE_TWO_SEGMENTS
	call	MCMD_FULL_PAINT_SCREEN
	call	EK_LOAD_EDIT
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
EK_RUN_CMD	endp

; command: the next key is looked for in the list whose number follows in the macro
MCMD_NEXT_KEY_TABLE	proc	far
	EDITPROC
	call	EK_NEXT_COMMAND_BYTE
	call	EK_LOAD_EDIT
	mov	keyList, al
	LEAVEPROC
MCMD_NEXT_KEY_TABLE	endp

; command: the next key is a character
MCMD_INSERT_LITERAL	proc	far
	EDITPROC
	mov	keyList, LITERAL
	LEAVEPROC
MCMD_INSERT_LITERAL	endp

; command 0: does nothing
MCMD_NOP	proc	far
	EDITPROC
	LEAVEPROC
MCMD_NOP	endp

; AL = the next byte of the macro
EK_NEXT_COMMAND_BYTE	proc	far
	EDITPROC
	push	es
	les	bx, win.keyTable
	mov	es, es:[bx]
	mov	bx, macroPlace
	mov	al, es:[bx]
	pop	es
	inc	macroPlace
	LEAVEPROC
EK_NEXT_COMMAND_BYTE	endp

EDIT0_TEXT	ends
	end
