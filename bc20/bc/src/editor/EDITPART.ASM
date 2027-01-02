; /* target: ovr381 */
; /* place: EDIT1_TEXT ovr381:0CAC */
; /* opts: /ml /m3 */
; /* in 3.0: 66 at 0D29 */
; EDITPART.ASM: divides a block

	locals
	include EDIT.INC

	extrn	EK_FIND_CURSOR_LINE:far, EK_LOAD_EDIT:far, EK_SPLIT_SEGMENT:far

EDIT1_TEXT	segment	byte public 'CODE'
	assume	cs:EDIT1_TEXT, ds:nothing, ss:DGROUP
; the other modules of this segment
	extrn	EK_ADD_SEGMENT:far
	public	EK_DIVIDE_SEGMENT

; the line of the cursor and all behind it go to another block, so that there is room before it. Carry: failed
EK_DIVIDE_SEGMENT	proc	far
	EDITPROC
	call	EK_FIND_CURSOR_LINE
	jb	@@leave
	cmp	bx, size NEAR_LINE	; it is the first one already
	je	@@leave
	call	EK_SPLIT_SEGMENT
	jae	@@leave
	call	EK_ADD_SEGMENT		; the next block has no room for them: a new one
	jb	@@leave
	call	EK_SPLIT_SEGMENT
	jae	@@leave
@@leave:
	LEAVEPROC
EK_DIVIDE_SEGMENT	endp

EDIT1_TEXT	ends
	end
