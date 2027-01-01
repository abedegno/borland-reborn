; /* target: ovr380 */
; /* place: EDIT0_TEXT ovr380:06E5 */
; /* opts: /ml /m3 */
; /* in 3.0: 65 at 0700 */
; EDITFILE.ASM: a text as if it were an open file: the compiler and the help read what is in the editor without
; saving it. Each end of a line counts as two characters, CR and LF. One text can be open five times, one within
; the other.

	locals
	include EDIT.INC

	extrn	EK_LOAD_EDIT:far, EK_LOAD_SEGMENT:far

FILE		struc			; filePlace and what is behind it, as outerFiles keeps it
filePlaces	dd	?
fileOffsets	dw	?
fileLines	dw	?
FILE		ends
OUTER_FILES	equ	4

unused1		equ	dword ptr [bp-4]	; not used
seekLow		equ	word ptr [bp-2]	; the place that was reached
seekHigh	equ	word ptr [bp-4]
readTo		equ	word ptr [bp-2]
readLeft	equ	word ptr [bp-4]
readLength	equ	word ptr [bp-6]	; of the present line

EDIT0_TEXT	segment	byte public 'CODE'
	assume	cs:EDIT0_TEXT, ds:nothing, ss:DGROUP
; the other modules of this segment
	extrn	EK_FIND_A_LINE:far
	public	EK_COUNT_TEXT_LINES, MCMD_COUNT_LINES, MCMD_FILE_CLOSE, MCMD_OPEN_TEXT
	public	MCMD_READ_TEXT, MCMD_SEEK

; AX = the number of lines, 0FFFFh when there are more
CountTextLines	proc	near
	mov	dx, ds:textsEnd
	mov	bx, offset texts
	sub	ax, ax
	jmp	@@begin
@@next:
	add	ax, [bx].textLines
	jb	@@tooMany
	add	bx, size TEXT
@@begin:
	cmp	bx, dx
	jb	@@next
	jmp	@@leave
@@tooMany:
	mov	ax, -1
@@leave:
	ret
CountTextLines	endp

; command: the text is an open file, at its beginning. result -1: it is open five times
MCMD_OPEN_TEXT	proc	far
	EDITPROC	4
	cmp	ds:fileLine, 0
	je	@@begin
	mov	cx, OUTER_FILES
	mov	di, offset outerFiles
@@next:
	cmp	word ptr [di].filePlaces, 0	; free when it is at place 0: one that was only opened is lost
	jne	@@taken
	cmp	word ptr [di].filePlaces+2, 0
	je	@@found
@@taken:
	add	di, size FILE
	loop	@@next
	mov	ds:result, NOT_DONE
	jmp	@@leave
@@found:
	push	cx
	push	ds
	pop	es
	mov	cx, size FILE / 2
	mov	si, offset filePlace
	cld
	rep movsw
	pop	cx
@@begin:
	sub	ax, ax
	mov	word ptr ds:filePlace, ax
	mov	word ptr ds:filePlace+2, ax
	mov	ds:fileOffset, ax
	inc	ax
	mov	ds:fileLine, ax
@@leave:
	LEAVEPROC
MCMD_OPEN_TEXT	endp

; command: closes it; the one that was open before goes on
MCMD_FILE_CLOSE	proc	far
	EDITPROC	4
	cmp	ds:fileLine, 0
	je	@@leave
	mov	cx, OUTER_FILES
	mov	si, offset outerFiles + (OUTER_FILES-1)*size FILE
@@next:
	cmp	[si].fileLines, 0
	jne	@@found
	sub	si, size FILE
	loop	@@next
	push	ds
	pop	es
	sub	ax, ax
	mov	cx, size FILE / 2
	mov	di, offset filePlace
	cld
	rep stosw
	jmp	@@leave
@@found:
	push	ds
	pop	es
	mov	di, offset filePlace
	mov	cx, size FILE / 2
	cld
	rep movsw
; and its place in the list is free; SI is behind it
	sub	ax, ax
	mov	cx, size FILE
	mov	di, si
	sub	di, cx
	shr	cx, 1
	cld
	rep stosw
@@leave:
	LEAVEPROC
MCMD_FILE_CLOSE	endp

; command: argument = a long, and from where: 0 the beginning, 1 the present place, 2 the end
MCMD_SEEK	proc	far
	EDITPROC	4
	cmp	ds:fileLine, 0
	jne	@@open
	jmp	@@leave
@@open:
	cmp	ds:argument+4, 1
	je	@@relative
	jl	@@fromBegin
	mov	ax, -1
	mov	dx, 7fffh
	jmp	@@absolute
@@fromBegin:
	mov	ax, ds:argument
	mov	dx, ds:argument+2
@@absolute:
	mov	word ptr ds:filePlace, ax
	mov	word ptr ds:filePlace+2, dx
	sub	ax, ax
	mov	ds:fileOffset, ax
	mov	seekLow, ax
	mov	seekHigh, ax
	inc	ax
	mov	ds:fileLine, ax
	jmp	@@search
@@relative:
	mov	ax, word ptr ds:filePlace
	mov	dx, word ptr ds:filePlace+2
	mov	seekLow, ax
	mov	seekHigh, dx
	add	ax, ds:argument
	adc	dx, ds:argument+2
	mov	word ptr ds:filePlace, ax
	mov	word ptr ds:filePlace+2, dx
@@search:
	mov	ax, seekHigh
	cmp	ax, word ptr ds:filePlace+2
	jg	@@store
	jl	@@next
	mov	ax, seekLow
	cmp	ax, word ptr ds:filePlace
	jae	@@store
; AX = characters from the present place to the next line
@@next:
	mov	ax, ds:fileLine
	call	EK_FIND_A_LINE
	call	EK_LOAD_SEGMENT
	jb	@@failed
	cmp	dx, bx
	je	@@behind
	mov	ax, es:[bx].lineLength
	inc	ax
	inc	ax
	sub	ax, ds:fileOffset
	sub	dx, dx
	mov	ds:fileOffset, dx
	add	ax, seekLow
	adc	dx, seekHigh
	cmp	dx, word ptr ds:filePlace+2	; a long; the comparison is without sign
	jb	@@following
	ja	@@inside
	cmp	ax, word ptr ds:filePlace
	ja	@@inside
	je	@@atEnd
@@following:
	mov	seekLow, ax
	mov	seekHigh, dx
	inc	ds:fileLine
	jmp	@@next
@@inside:
	mov	ax, word ptr ds:filePlace
	sub	ax, seekLow
	mov	ds:fileOffset, ax
	add	seekLow, ax
; a relative place backwards ends here, with fileLine and fileOffset as they were
@@store:
	jmp	@@set
@@atEnd:
	mov	seekLow, ax
	mov	seekHigh, dx
	inc	ds:fileLine
	jmp	@@setPlace
@@failed:
	sub	ax, ax
	mov	ds:fileOffset, ax
	mov	seekLow, ax
	mov	seekHigh, ax
	inc	ax
	mov	ds:fileLine, ax
	jmp	@@set
@@behind:
	mov	ds:fileOffset, 0
	call	CountTextLines
	inc	ax
	mov	ds:fileLine, ax
@@set:
	mov	ax, seekLow
	mov	dx, seekHigh
@@setPlace:
	mov	word ptr ds:filePlace, ax
	mov	word ptr ds:filePlace+2, dx
@@leave:
	LEAVEPROC
MCMD_SEEK	endp

; command: argument = the word of a segment, the offset there, and the size. result = how many bytes it read
MCMD_READ_TEXT	proc	far
	EDITPROC	8
	cmp	ds:fileLine, 0
	jne	@@open
	mov	ds:result, NOT_DONE
	jmp	@@leave
@@open:
	mov	ax, ds:argument+6
	mov	readLeft, ax
	mov	ax, ds:argument+4
	mov	readTo, ax
@@next:
	mov	cx, readLeft
	jcxz	@@jumpDone
	jmp	@@line
@@jumpDone:
	jmp	@@done
@@jumpEnd:
	jmp	@@end
@@line:
	mov	ax, ds:fileLine
	push	cx
	call	EK_FIND_A_LINE
	call	EK_LOAD_SEGMENT
	pop	cx
	jb	@@jumpEnd
	cmp	dx, bx
	je	@@jumpEnd
	lea	si, [bx].lineText
	add	si, ds:fileOffset
	mov	ax, es:[bx].lineLength
	mov	readLength, ax
	mov	dx, es
	les	di, dword ptr ds:argument
	mov	es, es:[di]
	mov	di, readTo
	sub	ax, ds:fileOffset
	jbe	@@lineEnd
	cmp	cx, ax
	jbe	@@fits
	mov	cx, ax
@@fits:
	sub	readLeft, cx
	add	ds:fileOffset, cx
	push	ds
	mov	ds, dx
	cld
	shr	cx, 1
	rep movsw
	rcl	cx, 1
	rep movsb
	pop	ds
; the line is out: its end comes, a CR and then an LF, of which fileOffset says what was read
@@lineEnd:
	mov	cx, readLeft
	jcxz	@@end
ifndef	TC101
	call	CountTextLines
	cmp	ax, ds:fileLine
	jbe	@@end
endif
	mov	ax, ds:fileOffset
	cmp	ax, readLength
	je	@@return
	dec	ax
	cmp	ax, readLength
	je	@@feed
	jmp	@@nextLine
@@return:
	mov	al, 13
	inc	ds:fileOffset
	stosb
	loop	@@feed
	jmp	@@done
@@feed:
	mov	al, 10
	stosb
	dec	cx
@@nextLine:
	inc	ds:fileLine
	mov	ds:fileOffset, 0
	mov	readLeft, cx
	mov	readTo, di
	jmp	@@next
@@done:
	mov	readLeft, cx
@@end:
	mov	ax, ds:argument+6
	sub	ax, readLeft
	mov	ds:result, ax
	add	word ptr ds:filePlace, ax
	adc	word ptr ds:filePlace+2, 0
@@leave:
	LEAVEPROC
MCMD_READ_TEXT	endp

; CountTextLines for other modules
EK_COUNT_TEXT_LINES	proc	far
	EDITPROC
	call	CountTextLines
	LEAVEPROC
EK_COUNT_TEXT_LINES	endp

; the same as a command
MCMD_COUNT_LINES	proc	far
	EDITPROC
	call	CountTextLines
	mov	ds:result, ax
	LEAVEPROC
MCMD_COUNT_LINES	endp

EDIT0_TEXT	ends
	end
