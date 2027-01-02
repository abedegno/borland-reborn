; /* target: ovr382 */
; /* place: EDIT2_TEXT ovr382:11E9 */
; /* opts: /ml /m3 */
; /* in 3.0: 67 at 129F */
; EDITWRIT.ASM: writes the text or the block to a file

	locals
	include EDIT.INC

_DATA	segment	word public 'DATA'
	extrn	SAVINGROOM:word
_DATA	ends

	extrn	EK_BLOCK_VISIBLE:far, EK_COUNT_TEXT_LINES:far, EK_ERROR:far, EK_FIND_A_LINE:far
	extrn	EK_FREE_BLOCK:far, EK_LOAD_EDIT:far, EK_LOAD_SEGMENT:far, EK_NEW_BLOCK:far
ifdef	TC101
	extrn	KEEPNODEINMEMORY:far, WRITETEXTPART:far
else
	extrn	KEEPNODEINMEMORY:far, MCMD_MARK_BUF_UNMODIFIED:far, WRITETEXTPART:far
endif

PRINTER		equ	4		; the handle of PRN
CLIPBOARD	equ	0fff0h		; not a handle of DOS, see WRITETEXTPART

; variables on the stack, set up by the far procedures and used by all
writeLine	equ	word ptr [bp-2]	; the line that is written
firstSkipped	equ	word ptr [bp-4]	; characters of the first line that are not
firstLineOut	equ	word ptr [bp-6]	; from here
lastLength	equ	word ptr [bp-8]	; characters of the last line
lastLineOut	equ	word ptr [bp-0ah]	; to here
bufferEnd	equ	word ptr [bp-0ch]	; the place in the buffer
writeResult	equ	word ptr [bp-0eh]
ifdef	TC101
writeBuffer	equ	dword ptr [bp-12h]	; the word of its block
else
columnOut	equ	word ptr [bp-10h]
tabWidth	equ	word ptr [bp-12h]
fileHandle	equ	word ptr [bp-14h]
bufferSize	equ	word ptr [bp-16h]
bufferLimit	equ	word ptr [bp-18h]	; less than a tab is free behind it
writeBuffer	equ	dword ptr [bp-1ch]	; the word of its block
writeFailures	equ	byte ptr [bp-1eh]
expandTabs	equ	byte ptr [bp-20h]
endif

EDIT2_TEXT	segment	byte public 'CODE'
	assume	cs:EDIT2_TEXT, ds:nothing, ss:DGROUP
; the other modules of this segment
	extrn	EK_OPTIMAL_FILL:far, EK_TRIM_END_OF_LINE:far
	public	MCMD_BLOCK_WRITE, MCMD_WRITE_FILE

ifdef	TC101
; writes the buffer, which is filled up to bufferEnd, and empties it. Zero flag: all was written
FlushBuffer	proc	near
	cmp	ds:argument, CLIPBOARD
	jne	@@write
	push	ds
	push	ss
	pop	ds
	assume	ds:DGROUP
	cmp	SAVINGROOM, 0
	pop	ds
	assume	ds:nothing
	jne	@@write
	mov	ax, NO_ROOM
	or	ds:failures, al
	sub	ax, ax
	jmp	@@written
@@write:
	push	ds:argument
	les	bx, writeBuffer
	push	es
	push	bx
	push	bufferEnd
	push	ss
	pop	ds
	call	WRITETEXTPART
	call	EK_LOAD_EDIT
@@written:
	cmp	ax, bufferEnd
	mov	bufferEnd, 0
	ret
FlushBuffer	endp

; Writes from firstLineOut to lastLineOut to the handle in argument. Carry: failed, result = -1. Between two
; lines comes CR LF
WriteLines	proc	near
	sub	ax, ax
	mov	writeResult, ax
	mov	word ptr writeBuffer, ax
	mov	word ptr writeBuffer+2, ax
	call	EK_NEW_BLOCK
	call	EK_LOAD_EDIT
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
@@nextLine:
	mov	ax, writeLine
	call	EK_FIND_A_LINE
	call	EK_LOAD_SEGMENT
	jb	@@jumpEndOfText
	cmp	bx, dx
	je	@@jumpEndOfText
	mov	ax, es:[bx].lineLength
	inc	ax
	inc	ax
	add	ax, bufferEnd
	cmp	ax, ds:textSize
	jb	@@room
	call	FlushBuffer
	je	@@nextLine
	jmp	@@failed
@@jumpEndOfText:
	jmp	@@endOfText
@@room:
	lea	si, [bx].lineText
	push	ds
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
	JUMP_PRESENT	<word ptr es:[di]>, @@loaded, direct
	mov	bx, word ptr writeBuffer
	mov	dx, word ptr writeBuffer+2
	call	EK_FREE_BLOCK
	jmp	EK_ERROR
@@loaded:
	mov	es, es:[di]
	mov	di, bufferEnd
	sub	ax, ax
	xchg	firstSkipped, ax	; only the first time
	add	si, ax
	sub	cx, ax
	jae	@@characters
	sub	cx, cx
@@characters:
	shr	cx, 1
	rep movsw
	rcl	cx, 1
	rep movsb
	mov	ax, writeLine
	cmp	ax, lastLineOut
	je	@@following
	mov	ax, 10*256+13
	stosw
@@following:
	mov	bufferEnd, di
	pop	ds
	mov	ax, writeLine
	inc	writeLine
	cmp	ax, lastLineOut
	jae	@@endOfText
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
	call	EK_FREE_BLOCK
@@leaveLoaded:
	call	EK_LOAD_EDIT
	mov	ax, writeResult
	test	ax, ax
	je	@@leave
	mov	ds:result, ax
	stc
@@leave:
	ret
WriteLines	endp
else
; writes the buffer, which is filled up to DI. Zero flag: all was written. ES:DI = the empty buffer
FlushBuffer	proc	near
	push	cx
	push	si
	mov	bufferEnd, di
	cmp	fileHandle, CLIPBOARD
	jne	@@write
	push	ss
	pop	ds
	assume	ds:DGROUP
	cmp	SAVINGROOM, 0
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
	call	WRITETEXTPART
	call	EK_LOAD_SEGMENT
	push	es
	pop	ds
	assume	ds:nothing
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
	test	ds:win.options, WRITE_BLANKS
	je	@@checkPrinter
	inc	expandTabs
@@checkPrinter:
	mov	ax, ds:argument
	cmp	ax, PRINTER
	jne	@@haveMode
	inc	expandTabs
@@haveMode:
	mov	fileHandle, ax
	mov	ax, ds:win.tabSize
	mov	tabWidth, ax
	mov	ax, ds:textSize
	mov	bufferSize, ax
	call	EK_NEW_BLOCK
	call	EK_LOAD_EDIT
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
	call	EK_FIND_A_LINE
	call	EK_LOAD_SEGMENT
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
	JUMP_PRESENT	<word ptr es:[di]>, @@loaded, direct
	mov	bx, word ptr writeBuffer
	mov	dx, word ptr writeBuffer+2
	call	EK_FREE_BLOCK
	jmp	EK_ERROR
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
	mov	al, ' '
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
	call	EK_FREE_BLOCK
@@leaveLoaded:
	call	EK_LOAD_EDIT
	mov	ax, writeResult
	test	ax, ax
	je	@@leave
	mov	ds:result, ax
	stc
@@leave:
	ret
WriteLines	endp
endif

; command: writes all the text to the handle in argument. It counts as saved then
MCMD_WRITE_FILE	proc	far
ifdef	TC101
	EDITPROC	12h
else
	EDITPROC	20h
endif
ifdef	TC101
	test	ds:status, MODIFIED or MODIFIED_NOW
	je	@@tidy
	mov	ax, ds:win.line
	cmp	ax, ds:win.restoreLine
	jb	@@tidy
	cmp	ax, ds:win.restoreEndLine
	ja	@@tidy
else
	push	ds:win.options
	and	ds:win.options, not REPLACE_BLOCK
	test	ds:status, MODIFIED
	je	@@tidy
endif
	call	EK_OPTIMAL_FILL
	call	EK_TRIM_END_OF_LINE
	call	EK_LOAD_EDIT
@@tidy:
	sub	ax, ax
	mov	firstSkipped, ax
	mov	lastLength, -1
	mov	firstLineOut, 1
	call	EK_COUNT_TEXT_LINES
	call	EK_LOAD_EDIT
	mov	lastLineOut, ax
	call	WriteLines
	jb	@@failed
ifdef	TC101
	and	ds:status, low (not (MODIFIED or MODIFIED_NOW))
@@failed:
else
	call	MCMD_MARK_BUF_UNMODIFIED
	call	EK_LOAD_EDIT
@@failed:
	pop	ds:win.options
endif
	LEAVEPROC
MCMD_WRITE_FILE	endp

; command: writes the block
MCMD_BLOCK_WRITE	proc	far
ifdef	TC101
	EDITPROC	12h
else
	EDITPROC	20h
endif
ifdef	TC101
	test	ds:status, MODIFIED or MODIFIED_NOW
	je	@@tidy
	mov	ax, ds:win.line
	cmp	ax, ds:win.restoreLine
	jb	@@tidy
	cmp	ax, ds:win.restoreEndLine
	ja	@@tidy
else
	call	EK_BLOCK_VISIBLE
	call	EK_LOAD_EDIT
	je	@@leave
	push	ds:win.options
	and	ds:win.options, not REPLACE_BLOCK
	test	ds:status, MODIFIED
	je	@@tidy
endif
	call	EK_OPTIMAL_FILL
	call	EK_TRIM_END_OF_LINE
@@tidy:
ifdef	TC101
	call	EK_BLOCK_VISIBLE
	call	EK_LOAD_EDIT
	je	@@leave
endif
	mov	ax, ds:win.blockColumn
	dec	ax
	mov	firstSkipped, ax
	mov	ax, ds:win.blockLine
	mov	firstLineOut, ax
	mov	ax, ds:win.endColumn
	dec	ax
	mov	lastLength, ax
	mov	ax, ds:win.endLine
	mov	lastLineOut, ax
	call	WriteLines
ifndef	TC101
	pop	ds:win.options
endif
@@leave:
	LEAVEPROC
MCMD_BLOCK_WRITE	endp

EDIT2_TEXT	ends
	end
