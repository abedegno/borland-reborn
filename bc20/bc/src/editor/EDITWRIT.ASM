; /* target: ovr382 */
; /* place: EDIT2_TEXT ovr382:11E9 */
; /* opts: /ml /m3 */
; EDITWRIT.ASM: writes the text or the block to a file

	locals
	include EDIT.INC

_BSS	segment	word public 'BSS'
	extrn	SAVINGROOM:word
_BSS	ends

	extrn	BlockVisible:far, CountLines:far, EditError:far, FindLine:far, FreeBlock:far
	extrn	KEEPNODEINMEMORY:far, LoadEdit:far, LoadText:far, MarkBufUnModified:far, NewBlock:far
	extrn	WRITEEDITTEXT:far

PRINTER		equ	4		; the handle of PRN
CLIPBOARD	equ	0fff0h		; not a handle of DOS, see WRITEEDITTEXT

; variables on the stack, set up by the far procedures and used by all
writeLine	equ	word ptr [bp-2]	; the line that is written
firstSkipped	equ	word ptr [bp-4]	; characters of the first line that are not
firstLineOut	equ	word ptr [bp-6]	; from here
lastLength	equ	word ptr [bp-8]	; characters of the last line
lastLineOut	equ	word ptr [bp-0ah]	; to here
bufferEnd	equ	word ptr [bp-0ch]	; the place in the buffer
writeResult	equ	word ptr [bp-0eh]
columnOut	equ	word ptr [bp-10h]
tabWidth	equ	word ptr [bp-12h]
fileHandle	equ	word ptr [bp-14h]
bufferSize	equ	word ptr [bp-16h]
bufferLimit	equ	word ptr [bp-18h]	; less than a tab is free behind it
writeBuffer	equ	dword ptr [bp-1ch]	; the word of its block
writeFailures	equ	byte ptr [bp-1eh]
expandTabs	equ	byte ptr [bp-20h]

EDIT2_TEXT	segment	byte public 'CODE'
	assume	cs:EDIT2_TEXT, ds:EDITDATA, ss:DGROUP
; the other modules of this segment
	extrn	FillWithTabs:far, TrimLine:far
	public	WriteBlock, WriteTextFile

; writes the buffer, which is filled up to DI. Zero flag: all was written. ES:DI = the empty buffer
FlushBuffer	proc	near
	push	cx
	push	si
	mov	bufferEnd, di
	cmp	fileHandle, CLIPBOARD
	jne	@@write
	push	ss
	pop	ds
	cmp	ds:SAVINGROOM, 0
	jne	@@write
	mov	ax, NO_ROOM
	or	writeFailures, al
	sub	ax, ax
	jmp	@@written
@@write:
	push	fileHandle
	les	bx, writeBuffer
	push	es
	push	bx
	push	di
	push	ss
	pop	ds
	call	WRITEEDITTEXT
	call	LoadText
	push	es
	pop	ds
	les	di, writeBuffer
	mov	es, es:[di]
	sub	di, di
	push	di
	add	di, bufferSize
	sub	di, tabWidth
	dec	di
	mov	bufferLimit, di
	pop	di
@@written:
	cmp	ax, bufferEnd
	mov	bufferEnd, di
	pop	si
	pop	cx
	ret
FlushBuffer	endp

; Writes from firstLineOut to lastLineOut to the handle in argument. Carry: failed, result = -1. Between two
; lines comes CR LF
WriteLines	proc	near
	mov	ax, firstLineOut
	cmp	ax, lastLineOut
	jb	@@notEmpty
	ja	@@jumpLeave
	mov	ax, firstSkipped
	cmp	ax, lastLength
	jb	@@notEmpty
@@jumpLeave:
	jmp	@@leave
@@notEmpty:
	sub	ax, ax
	mov	writeResult, ax
	mov	word ptr writeBuffer, ax
	mov	word ptr writeBuffer+2, ax
	mov	writeFailures, al
	mov	expandTabs, al
	test	win.options, WRITE_BLANKS
	je	@@checkPrinter
	inc	expandTabs
@@checkPrinter:
	mov	ax, argument
	cmp	ax, PRINTER
	jne	@@haveMode
	inc	expandTabs
@@haveMode:
	mov	fileHandle, ax
	mov	ax, win.tabSize
	mov	tabWidth, ax
	mov	ax, textSize
	mov	bufferSize, ax
	call	NewBlock
	call	LoadEdit
	jae	@@allocated
	jmp	@@failed
@@allocated:
	mov	word ptr writeBuffer, ax
	mov	word ptr writeBuffer+2, dx
	push	dx
	push	ax
	push	ss
	pop	ds
	call	KEEPNODEINMEMORY
	mov	ax, firstLineOut
	mov	writeLine, ax
	mov	bufferEnd, 0
	sub	di, di
@@nextLine:
	mov	ax, writeLine
	call	FindLine
	call	LoadText
	jb	@@jumpEndOfText
	cmp	bx, dx
	jne	@@line
@@jumpEndOfText:
	jmp	@@endOfText
@@line:
	lea	si, [bx].lineText
	push	es
	pop	ds
	mov	cx, [bx].lineLength
	mov	ax, writeLine
	cmp	ax, lastLineOut
	jne	@@haveLength
	mov	ax, lastLength
	cmp	ax, cx
	jae	@@haveLength
	mov	cx, ax			; the last line may end earlier
@@haveLength:
	les	di, writeBuffer
	cmp	word ptr es:[di], 1000h
	ja	@@loaded
	mov	bx, word ptr writeBuffer
	mov	dx, word ptr writeBuffer+2
	call	FreeBlock
	jmp	EditError
@@loaded:
	mov	es, es:[di]
	mov	ax, bufferSize
	mov	di, bufferEnd
	sub	ax, tabWidth
	dec	ax
	mov	bufferLimit, ax
	sub	ax, ax
	xchg	firstSkipped, ax	; only the first time
	add	si, ax
	sub	cx, ax
	jae	@@characters
	sub	cx, cx
@@characters:
	mov	columnOut, 0
@@nextChar:
	cmp	di, bufferLimit
	jb	@@room
	call	FlushBuffer
	jne	@@failed
@@room:
	jcxz	@@lineEnd
	lodsb
	cmp	expandTabs, 0
	je	@@store
	cmp	al, 9
	je	@@tab
@@store:
	stosb
	inc	columnOut
	jmp	@@stored
@@tab:
	push	cx
	sub	dx, dx
	mov	ax, columnOut
	mov	cx, tabWidth
	div	cx
	sub	cx, dx
	add	columnOut, cx
	mov	al, 20h
	rep stosb
	pop	cx
@@stored:
	loop	@@nextChar
@@lineEnd:
	mov	ax, writeLine
	cmp	ax, lastLineOut
	je	@@following
	mov	ax, 10*256+13
	stosw
@@following:
	mov	ax, writeLine
	inc	writeLine
	cmp	ax, lastLineOut
	jae	@@endOfText
	mov	bufferEnd, di
	jmp	@@nextLine
@@endOfText:
	call	FlushBuffer
	je	@@free
@@failed:
	mov	writeResult, -1
@@free:
	mov	bx, word ptr writeBuffer
	mov	dx, word ptr writeBuffer+2
	mov	ax, bx
	or	ax, dx
	je	@@leaveLoaded
	call	FreeBlock
@@leaveLoaded:
	call	LoadEdit
	mov	ax, writeResult
	test	ax, ax
	je	@@leave
	mov	result, ax
	stc
@@leave:
	ret
WriteLines	endp

; command: writes all the text to the handle in argument. It counts as saved then
WriteTextFile	proc	far
	EDITPROC	20h
	push	win.options
	and	win.options, not REPLACE_BLOCK
	test	status, MODIFIED
	je	@@tidy
	call	FillWithTabs
	call	TrimLine
	call	LoadEdit
@@tidy:
	sub	ax, ax
	mov	firstSkipped, ax
	mov	lastLength, -1
	mov	firstLineOut, 1
	call	CountLines
	call	LoadEdit
	mov	lastLineOut, ax
	call	WriteLines
	jb	@@failed
	call	MarkBufUnModified
	call	LoadEdit
@@failed:
	pop	win.options
	LEAVEPROC
WriteTextFile	endp

; command: writes the block
WriteBlock	proc	far
	EDITPROC	20h
	call	BlockVisible
	call	LoadEdit
	je	@@leave
	push	win.options
	and	win.options, not REPLACE_BLOCK
	test	status, MODIFIED
	je	@@tidy
	call	FillWithTabs
	call	TrimLine
@@tidy:
	mov	ax, win.blockColumn
	dec	ax
	mov	firstSkipped, ax
	mov	ax, win.blockLine
	mov	firstLineOut, ax
	mov	ax, win.endColumn
	dec	ax
	mov	lastLength, ax
	mov	ax, win.endLine
	mov	lastLineOut, ax
	call	WriteLines
	pop	win.options
@@leave:
	LEAVEPROC
WriteBlock	endp

EDIT2_TEXT	ends
	end
