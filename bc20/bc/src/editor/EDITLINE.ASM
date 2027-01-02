; /* target: ovr380 */
; /* place: EDIT0_TEXT ovr380:1708 */
; /* opts: /ml /m3 */
; /* in 3.0: 65 at 1768 */
; EDITLINE.ASM: where is a line? The line that was looked for last is remembered twice: its TEXT in EDITDATA, and
; its offset in the first words of the block (NEAR_LINE).

	locals
	include EDIT.INC

	extrn	EK_LOAD_EDIT:far, EK_LOAD_SEGMENT:far

EDIT0_TEXT	segment	byte public 'CODE'
	assume	cs:EDIT0_TEXT, ds:nothing, ss:DGROUP
; the other modules of this segment
	extrn	EK_CHECK_PLACE:far, EK_CURRENT_SEGMENT:far
	public	EK_FIND_A_LINE, EK_FIND_CURSOR_LINE, EK_FIND_LINE_SEGMENT

; ES:BX = line AX, DX = the end of its block, and its TEXT is the present one. Carry: there is no such line, and
; BX = DX
LookForLine	proc	near
	call	EK_FIND_LINE_SEGMENT
	call	EK_LOAD_EDIT
	jb	@@none
	cmp	cx, [bx].textLines	; CX = the lines before it in the block
	je	@@none
	push	cx
	call	EK_CURRENT_SEGMENT
	call	EK_LOAD_SEGMENT
	pop	cx
	jb	@@none
	sub	si, si
	mov	dx, [bx].textEnd
	mov	bx, size NEAR_LINE
	mov	ax, cx
ifndef	TC101
	cmp	es:[si].nearLines, 0
	je	@@haveStart
endif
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
	mov	word ptr es:[nearLines], NO_NEAR_LINE	; fewer lines than the TEXT says
@@failed:
	stc
@@leave:
	ret
LookForLine	endp

; the line of the cursor, which gets a place that exists
EK_FIND_CURSOR_LINE	proc	far
	EDITPROC
	call	EK_CHECK_PLACE
	call	EK_LOAD_EDIT
	mov	ax, ds:win.line
	call	LookForLine
	LEAVEPROC
EK_FIND_CURSOR_LINE	endp

; LookForLine for other modules
EK_FIND_A_LINE	proc	far
	EDITPROC
	call	LookForLine
	LEAVEPROC
EK_FIND_A_LINE	endp

; the TEXT with line AX becomes the present one. BX = it, CX = the lines before AX in it. Carry: there is no text
; at all. After the last line: the last TEXT, and CX = all its lines
EK_FIND_LINE_SEGMENT	proc	far
	EDITPROC
ifdef	BC30
	test	ax, ax			; there is no line 0
	je	@@noLine
else
	cmp	ax, 1			; 0 counts as 1
	adc	al, 0
endif
	mov	cx, ax
	mov	bx, ds:current
	mov	dx, ds:firstLine
	cmp	bx, ds:textsEnd
	jb	@@backward
	cmp	bx, offset texts
	ja	@@first
@@noLine:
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
	cmp	ax, ds:textsEnd
	jae	@@behind
	add	dx, [bx].textLines
	mov	bx, ax
	jmp	@@forward
@@behind:
	mov	cx, [bx].textLines
@@found:
	mov	ds:current, bx
	mov	ds:firstLine, dx
	clc
@@leave:
	LEAVEPROC
EK_FIND_LINE_SEGMENT	endp

EDIT0_TEXT	ends
	end
