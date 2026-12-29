; /* target: ovr381 */
; /* place: EDIT1_TEXT ovr381:0CAC */
; /* opts: /ml /m3 */
; EDITPART.ASM: divides a block

	locals
	include EDIT.INC

	extrn	FindCursorLine:far, LoadEdit:far, SplitText:far

EDIT1_TEXT	segment	byte public 'CODE'
	assume	cs:EDIT1_TEXT, ds:EDITDATA, ss:DGROUP
; the other modules of this segment
	extrn	AddText:far
	public	DivideText

; the line of the cursor and all behind it go to another block, so that there is room before it. Carry: failed
DivideText	proc	far
	EDITPROC
	call	FindCursorLine
	jb	@@leave
	cmp	bx, size NEAR_LINE	; it is the first one already
	je	@@leave
	call	SplitText
	jae	@@leave
	call	AddText			; the next block has no room for them: a new one
	jb	@@leave
	call	SplitText
	jae	@@leave
@@leave:
	LEAVEPROC
DivideText	endp

EDIT1_TEXT	ends
	end
