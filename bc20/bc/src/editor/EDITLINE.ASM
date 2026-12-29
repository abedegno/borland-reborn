; /* target: ovr380 */
; /* place: EDIT0_TEXT ovr380:1708 */
; /* opts: /ml /m3 */
; EDITLINE.ASM: where is a line? The line that was looked for last is remembered twice: its TEXT in EDITDATA, and
; its offset in the first words of the block (NEAR_LINE).

	locals
	include EDIT.INC

	extrn	LoadEdit:far, LoadText:far

EDIT0_TEXT	segment	byte public 'CODE'
	assume	cs:EDIT0_TEXT, ds:EDITDATA, ss:DGROUP
; the other modules of this segment
	extrn	CheckPlace:far, CurrentText:far
	public	FindCursorLine, FindLine, FindText

; ES:BX = line AX, DX = the end of its block, and its TEXT is the present one. Carry: there is no such line, and
; BX = DX
LookForLine	proc	near
	call	FindText
	call	LoadEdit
	jb	@@none
	cmp	cx, [bx].textLines	; CX = the lines before it in the block
	je	@@none
	push	cx
	call	CurrentText
	call	LoadText
	pop	cx
	jb	@@none
	sub	si, si
	mov	dx, [bx].textEnd
	mov	bx, size NEAR_LINE
	mov	ax, cx
	cmp	es:[si].nearLines, 0
	je	@@haveStart
	cmp	ax, es:[si].nearLines	; it is before the one that is known
	jb	@@haveStart
	mov	bx, es:[si].nearOffset
	sub	cx, es:[si].nearLines
	je	@@good
@@haveStart:
	mov	es:[nearLines], ax
	jcxz	@@store
@@next:
	cmp	bx, dx
	jae	@@broken
	add	bx, es:[bx].lineLength
	add	bx, LINE_HEAD+1
	and	bl, low (not 1)
	loop	@@next
@@store:
	mov	es:[nearOffset], bx
@@good:
	clc
	jmp	@@leave
@@none:
	mov	bx, dx
	jmp	@@failed
@@broken:
	mov	word ptr es:[nearLines], 0	; fewer lines than the TEXT says
@@failed:
	stc
@@leave:
	ret
LookForLine	endp

; the line of the cursor, which gets a place that exists
FindCursorLine	proc	far
	EDITPROC
	call	CheckPlace
	call	LoadEdit
	mov	ax, win.line
	call	LookForLine
	LEAVEPROC
FindCursorLine	endp

; LookForLine for other modules
FindLine	proc	far
	EDITPROC
	call	LookForLine
	LEAVEPROC
FindLine	endp

; the TEXT with line AX becomes the present one. BX = it, CX = the lines before AX in it. Carry: there is no text
; at all. After the last line: the last TEXT, and CX = all its lines
FindText	proc	far
	EDITPROC
	cmp	ax, 1			; 0 counts as 1
	adc	al, 0
	mov	cx, ax
	mov	bx, current
	mov	dx, firstLine
	cmp	bx, textsEnd
	jb	@@backward
	cmp	bx, offset texts
	ja	@@first
	stc
	jmp	@@leave
@@backward:
	cmp	cx, dx
	jae	@@forward
	cmp	bx, offset texts
	jbe	@@first
	sub	bx, size TEXT
	sub	dx, [bx].textLines
	jae	@@backward
@@first:
	mov	bx, offset texts
	mov	dx, 1
	jmp	@@backward
@@forward:
	sub	cx, dx
	cmp	cx, [bx].textLines
	jb	@@found
	add	cx, dx
	mov	ax, bx
	add	ax, size TEXT
	cmp	ax, textsEnd
	jae	@@behind
	add	dx, [bx].textLines
	mov	bx, ax
	jmp	@@forward
@@behind:
	mov	cx, [bx].textLines
@@found:
	mov	current, bx
	mov	firstLine, dx
	clc
@@leave:
	LEAVEPROC
FindText	endp

EDIT0_TEXT	ends
	end
