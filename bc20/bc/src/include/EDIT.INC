; EDIT.INC: the data of the editor engine (EDIT*.ASM).
;
; The engine keeps nothing in DGROUP but three variables of EDITCALL.ASM. For each text it has a segment of data,
; EDITDATA below, in a block of the heap, and DS is that segment in all its procedures. The block can move
; whenever the heap is called, so a procedure calls EK_LOAD_EDIT when it begins and again after each far call: the
; caller gets registers back, but never DS.
;
; A text is a list of blocks of up to textSize bytes. EDITDATA has the list, texts, a TEXT for each. A block
; begins with a NEAR_LINE, and then come the lines, each at an even offset: a LINE and its characters, without
; the end of the line.
;
; Lines and columns count from 1. Most procedures give their answer in registers, and in the carry flag that
; there is none.
;
; EDITDATA is a structure, and its fields are reached with ds: (ds:current). As a segment at 0 it would give the
; object a fixup for each of them, and TASM would then write the relocations in another order.
;
; For the same reason some modules have their EXTRN lines behind the code. TASM writes the fixups of names that
; are not declared yet when the source is read again, and puts them in front of others, so the place of an EXTRN
; shows in the relocation table of BC.EXE.
;
; Public names: MCMD_ is a command of the table in EDITCMDS.ASM, EK_ a function for the other modules. The order of
; the entries in the stubs of the overlays comes from these names, so a new name can change BC.EXE.

DGROUP	group	_DATA
ifdef	EDIT_VARIABLES			; EDITCALL.ASM: its variables begin at a paragraph
_DATA	segment	para public 'DATA'
else
_DATA	segment	word public 'DATA'
endif
_DATA	ends

SWAPPED_OUT	equ	1000h		; a word of the heap that is not above it is no segment: the block is on disk
ifdef	BC30
	.286p
; AX and the zero flag say whether the block with the selector at PLACE is in memory; zero: the heap has it on disk. 3.0 runs in
; protected mode, and the present bit of the descriptor tells it. The selector of a block that is not there must not be loaded
IS_PRESENT	macro	place
	xor	ax, ax
	lar	ax, place
	and	ax, 8000h
	endm
endif

; jump to TARGET when the block with the segment at PLACE is in memory, or when it is not. They change AX, but not in 2.0
; with DIRECT, which compares PLACE itself
JUMP_PRESENT	macro	place, target, direct
ifdef	BC30
	IS_PRESENT	<place>
	jne	target
else
ifnb	<direct>
	cmp	place, SWAPPED_OUT
else
	mov	ax, place
	cmp	ax, SWAPPED_OUT
endif
	ja	target
endif
	endm

JUMP_ABSENT	macro	place, target, direct
ifdef	BC30
	IS_PRESENT	<place>
	je	target
else
ifnb	<direct>
	cmp	place, SWAPPED_OUT
else
	mov	ax, place
	cmp	ax, SWAPPED_OUT
endif
	jbe	target
endif
	endm

	include	HEAPNAME.INC

; DX:REG = the far pointer at PLACE. 3.0 does not load ES with it when it is not needed there: a selector that is not valid any more
; must not be loaded
FAR_POINTER	macro	reg, place
ifdef	BC30
	mov	dx, word ptr place+2
	mov	reg, word ptr place
else
	les	reg, place
	mov	dx, es
endif
	endm

; pushes it. 2.0 changes ES:BX
PUSH_POINTER	macro	place
ifdef	BC30
	push	word ptr place+2
	push	word ptr place
else
	les	bx, place
	push	es
	push	bx
endif
	endm
MOST_EDIT_DATA	equ	8000h		; bytes that EDITDATA can grow to
MOST_COLUMNS	equ	4000h		; the cursor stays left of this column
STUB_BLOCK	equ	0eh		; in the stub of an overlay: the word that the heap has for its code

; An editor window as the rest of the IDE sees it (editorWindow in EDITOR.H). CallEditor copies it into EDITDATA
; and back again
EDWINDOW	struc
pageNumber	dw	?		; for USEPAGE; negative: not on the screen
keyTable	dd	?		; the word that has the segment of the key table (EDITKEYS.ASM)
columns		dw	?		; the size
rows		dw	?
paintedTop	dw	?		; topLine and leftColumn as the screen shows them
paintedLeft	dw	?
textColour	db	?
blockColour	db	?
runColour	db	?, ?		; for runLine
redraw		dw	?		; DRAW_
options		dw	?		; INSERT_MODE and the others
tabSize		dw	?
edit		dd	?		; the word that has the segment of EDITDATA, 0: no text yet
repaintFrom	db	?		; the rows that are still to paint; the end is not one of them
repaintTo	db	?
rowLength	db	50 dup (?)	; characters of each row that are not blank
ifdef	TC101
restoreLength	dw	?		; what MCMD_RESTORE_LINE puts back, see EDITUNDO.ASM: how many characters, -1: nothing
restoreText	dd	?		; the word that has the segment of them
endif
errorRoutine	dd	?		; called with an error number, or 0
ifdef	BC30
macroPlace	dw	?		; the next command of the macro; not 0: the IDE has one of its commands to do, then the macro goes on
endif
leftColumn	dw	?		; the corner of the window in the text
topLine		dw	?
column		dw	?		; the cursor
line		dw	?
prevColumn	dw	?		; places in the text that move with it when lines are inserted or deleted.
prevLine	dw	?		; There are PLACES of them from here on. Column 0: not set
blockColumn	dw	?		; where the block begins
blockLine	dw	?
endColumn	dw	?		; the character behind it
endLine		dw	?
tempColumn	dw	?
tempLine	dw	?
savedColumn	dw	?
savedLine	dw	?
ifdef	TC101
restoreColumn	dw	?		; what the user has made of the line since
restoreLine	dw	?
restoreEndColumn	dw	?
restoreEndLine	dw	?
endif
marks		dw	20 dup (?)	; MCMD_SET_MARK: column and line of the marks 0 to 9
EDWINDOW	ends
ifdef	TC101
PLACES		equ	17
else
PLACES		equ	15
endif

; redraw
DRAW_LINE	equ	4		; paintLine
DRAW_BELOW	equ	8		; from it to the bottom
DRAW_FROM_ABOVE	equ	10h		; and the line above it
DRAW_ALL	equ	20h
JOIN_TEXTS	equ	40h		; there may be blocks that fit into one
DRAW_ANY	equ	DRAW_LINE or DRAW_BELOW or DRAW_FROM_ABOVE or DRAW_ALL

; options
OVERWRITE_MODE	equ	1		; a character takes the place of the one at the cursor
AUTO_INDENT	equ	2
TAB_MODE	equ	4		; the Tab key gives a tab, not blanks
HIDE_BLOCK	equ	8
EXTENDING	equ	10h		; 3.0, from MCMD_EXTEND_BLOCK_BEG to MCMD_EXTEND_BLOCK_END: REPLACE_BLOCK does not count
AUTO_OUTDENT	equ	20h
NO_UNDO		equ	40h		; write no records
KEEP_PLACES	equ	80h		; the engine edits by itself: leave the ends of lines and the cursor alone
OPTIMAL_FILL	equ	100h		; tabs in the blanks that a line begins with
CURSOR_IN_TABS	equ	200h		; the cursor can stand inside a tab
GROUP_UNDO	equ	400h		; undo commands of the same kind together
WRITE_BLANKS	equ	800h		; blanks for tabs in what is written
ifdef	BC30
REPLACE_BLOCK	equ	1000h		; the block is a selection: moving the cursor hides it. Typing too, or, with OVERWRITE_BLOCK, it replaces it
OVERWRITE_BLOCK	equ	2000h
else
REPLACE_BLOCK	equ	1000h		; the block is a selection: typing replaces it, moving hides it
endif
SHOW_SYNTAX	equ	4000h		; 3.0: words in colours (inferred); nothing sets it, and it does nothing yet

TEXT		struc
textEnd		dw	?		; offset behind the last line
textLines	dw	?		; how many
textNumber	dw	?		; lineNumber of the first when they are consecutive, else 0 and each line has its own
ifdef	BC30
textState	db	?, ?		; lineZero of its first line (inferred: EDITREAD.ASM writes it, and nothing reads it)
endif
textBlock	dd	?		; the word that has the segment
TEXT		ends

NEAR_LINE	struc			; a line that was looked for last
nearOffset	dw	?
nearLines	dw	?		; how many lines are before it, or NO_NEAR_LINE
NEAR_LINE	ends
ifdef	TC101
NO_NEAR_LINE	equ	0ffffh		; nearLines when none is known: more than any line
else
NO_NEAR_LINE	equ	0
endif

LINE		struc
lineLength	dw	?
lineNumber	dw	?		; its number when MCMD_NUMBER_LINES was called last, 0: a new line
lineZero	db	?
lineText	db	?		; the first character, at 5
LINE		ends
LINE_HEAD	equ	lineText
ifdef	BC30
MAX_LINE	equ	3ffh		; characters, and columns
else
MAX_LINE	equ	0ffah		; characters
endif

POS		struc
posColumn	dw	?
posLine		dw	?
POS		ends

MARK		struc			; a line that something outside of the editor has marked
markState	dw	?		; column; 0 and less: none; DELETED
markLine	dw	?
markColour	db	?, ?
MARK		ends
DELETED		equ	-2		; posColumn and markState: the line, or this part of it, was deleted

FIND		struc			; the argument of MCMD_SEARCH and MCMD_REPLACE_FOUND
findOptions	dw	?		; FIND_
findLength	db	?
findText	db	?
FIND		ends

EDITDATA	struc
win		EDWINDOW <>
status		db	?		; MODIFIED and the others
blockBreaks	db	?		; BREAK_ in EDITBLK.ASM; in EDITCMDS.ASM the list that a key was not found in
runLine		dw	?		; the line in runColour, 0: none
paintLine	dw	?
textSize	dw	?		; of a block with text: 2000h
trackedLines	dd	?		; the word that has the segment of a list of MARKs, or 0. A word before them
colouredLines	dd	?		; counts them. These have a colour as well: breakArray
keyList		db	?		; the list of the key table for the next key; 80h: the key is a character
keyModifier	db	?
editSize	dw	?		; of this segment
textsEnd	dw	?		; behind the last TEXT
current		dw	?		; the TEXT of the line that was looked for last
firstLine	dw	?		; and the number of its first line
foundColumn	dw	?		; MCMD_SEARCH: the other end of what it found, up to tempColumn; -1: nothing
keptText	dd	?		; a block that the heap must keep in memory
ifndef	BC30
macroPlace	dw	?		; offset in the key table: the next command
endif
result		dw	?		; for the caller; not 0: stop
ifndef	TC101
undoOldest	dd	?		; the records for undo, see EDITUNDO.ASM: the first block
undoNow		dd	?		; the block and place of the present record
undoOffset	dw	?
undoBlocks	db	?		; how many blocks
endif
failures	db	?		; LINE_TOO_LONG and the others
ifdef	TC101
		db	3 dup (?)	; nothing uses them
endif
filePlace	dd	?		; EDITFILE.ASM: the offset of the next byte that is read,
fileOffset	dw	?		; and where it is: in this line. The end of a line is two characters
fileLine	dw	?		; 0: not open
outerFiles	dw	16 dup (?)	; and four more, for one within the other
callWindow	dd	?		; the arguments of CallEditor
key		dw	?		; its command, a key, or the character to insert
argument	dw	5 dup (?)
texts		dw	?		; TEXTs up to textsEnd
EDITDATA	ends

; result, and what CallEditor returns
NOT_DONE	equ	-1
ENGINE_ERROR	equ	-2		; errorRoutine was told
MACRO_DONE	equ	-2		; result only: the macro is at its end, and CallEditor returns 0

; status
MODIFIED	equ	1		; the text is not as it was read or written last
MODIFIED_NOW	equ	2		; this has changed: the frame of the window shows it
KEY_WAITS	equ	4		; painting stopped because a key was pressed
UNDO_READ	equ	8		; the present record is read
UNDOING		equ	10h		; the last command was MCMD_UNDO

; failures
LINE_TOO_LONG	equ	1
TOO_MANY_LINES	equ	2
READ_ERROR	equ	4
NO_ROOM		equ	8
FILE_ERROR	equ	10h
TOO_MANY_TEXTS	equ	20h

ifdef	BC30
; AX, a column, is not more than MAX_LINE
LIMIT_COLUMN	macro
	local	inside
	cmp	ax, MAX_LINE
	jbe	inside
	mov	ax, MAX_LINE
inside:
	endm
endif

; begins a far procedure; FRAME: bytes for variables
EDITPROC	macro	frame
	push	bp
	mov	bp, sp
	ifnb	<frame>
	sub	sp, frame
	endif
	call	EK_LOAD_EDIT
	endm

; ends it; ARGS: bytes of arguments
LEAVEPROC	macro	args
	mov	sp, bp
	pop	bp
	ret	args
	endm

ifdef	TC101
; 1.01 has no undo, so a command (MCMD_) is also what the editor itself calls. In 2.0 the function without the undo has a name of its own
EK_CURSOR_CHAR_RIGHT	equ	<MCMD_CURSOR_CHAR_RIGHT>
EK_CURSOR_CHAR_LEFT	equ	<MCMD_CURSOR_CHAR_LEFT>
EK_CURSOR_RIGHT	equ	<MCMD_CURSOR_RIGHT>
EK_CURSOR_SWITCHED_RIGHT	equ	<MCMD_CURSOR_SWITCHED_RIGHT>
EK_CURSOR_LEFT	equ	<MCMD_CURSOR_LEFT>
EK_CURSOR_SWITCHED_LEFT	equ	<MCMD_CURSOR_SWITCHED_LEFT>
EK_HOME_CURSOR	equ	<MCMD_HOME_CURSOR>
EK_END_CURSOR	equ	<MCMD_END_CURSOR>
EK_DELETE_CHARACTER	equ	<MCMD_DELETE_CHARACTER>
EK_DELETE_TO_END_OF_LINE	equ	<MCMD_DELETE_TO_END_OF_LINE>
EK_DELETE_LINE	equ	<MCMD_DELETE_LINE>
EK_SET_TEMP_POS	equ	<MCMD_SET_TEMP_POS>
EK_MOVE_TO_BLOCK_BEG	equ	<MCMD_MOVE_TO_BLOCK_BEG>
EK_MOVE_TO_BLOCK_END	equ	<MCMD_MOVE_TO_BLOCK_END>
EK_MOVE_TO_TEMP_POS	equ	<MCMD_MOVE_TO_TEMP_POS>
endif
