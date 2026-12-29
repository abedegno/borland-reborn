; /* target: seg111 */
; /* place: EDITRES_TEXT seg111:0002 */
; /* opts: /ml /m3 */
; EDITMEM.ASM: the part of the editor engine that finds its data in memory. It is resident, because the overlays
; of the engine call it all the time, and because it loads blocks that the heap has swapped out: the overlay
; that called it must not go away meanwhile.
;
; The class of this segment is not CODE: in the linker's table of BC.EXE it is not marked as code.

	locals
	include EDIT.INC

_BSS	segment	word public 'BSS'
	extrn	EDITBLOCKSLEFT:word
	extrn	editData:dword
	extrn	errorFrame:word
_BSS	ends

	extrn	DROPEDITBLOCK:far, HEAP_MODE_SET_BIT13:far, LOCK_HEAP_NODE:far
	extrn	OVR_SEGMENT_TO_STUB:far, TAKEEDITBLOCK:far, UNLOCK_HEAP_NODE:far

EDITRES_TEXT	segment	byte public 'code'
	assume	cs:EDITRES_TEXT, ds:EDITDATA, ss:DGROUP
; the other modules of this segment
	extrn	ClearUndo:far
	public	ClearText, EditError, FreeBlock, LoadEdit, LoadText, NewBlock, SpreadNumbers

; DS = the segment of the engine's data. Keeps the other registers and the flags
LoadEdit	proc	far
	push	ss
	pop	ds
	push	bx
	lds	bx, ds:editData
	mov	ds, [bx]
	pop	bx
	ret
LoadEdit	endp

; gives the call up: back to CallEditor, which clears the text and returns -2. Jumped to when a block cannot be
; brought into memory
EditError	proc	far
	push	ss
	pop	ds
	mov	sp, ds:errorFrame	; see CallEditor: its BP is on the stack
	pop	bp
	ret
EditError	endp

; DS = the engine's data, ES = the block of the present TEXT, which is brought into memory. ES stays when there
; is no TEXT. Keeps the other registers and the flags
LoadText	proc	far
	push	bp
	mov	bp, sp
	push	ss
	pop	ds
	pushf
	push	ax
	push	bx
	lds	bx, ds:editData
	mov	ds, [bx]
	mov	bx, current
	cmp	bx, textsEnd
	jae	@@leave
	les	bx, [bx].textBlock
	mov	ax, es
	or	ax, bx
	je	@@leave
	mov	ax, es:[bx]
	cmp	ax, SWAPPED_OUT
	jbe	@@1
	jmp	@@loaded
@@1:
	push	dx
	push	si
	push	di
	push	ss
	pop	ds
	push	es
	push	bx
	push	es
	push	bx
; the caller is in an overlay as a rule. It must stay in memory while the heap makes room
	mov	ax, [bp+4]		; the segment of the caller
	call	OVR_SEGMENT_TO_STUB
	push	ax			; 0: a resident caller
	or	ax, ax
	je	@@locked
	push	ax
	mov	ax, STUB_BLOCK
	push	ax
	call	LOCK_HEAP_NODE
@@locked:
	pop	si
	call	HEAP_MODE_SET_BIT13
	or	si, si
	je	@@unlocked
	push	si
	mov	cx, STUB_BLOCK
	push	cx
	call	UNLOCK_HEAP_NODE
@@unlocked:
	lds	bx, ds:editData
	mov	ds, [bx]
	pop	bx
	pop	es
	pop	di
	pop	si
	pop	dx
	mov	ax, es:[bx]
	cmp	ax, SWAPPED_OUT
	ja	@@loaded
	jmp	EditError
@@loaded:
	mov	es, ax
@@leave:
	pop	bx
	pop	ax
	popf
	LEAVEPROC
LoadText	endp

; DX:AX = the word of a new block of textSize zero bytes. Carry: there is none, and the engine may go on as long
; as the IDE has blocks that it can take back (EDITBLOCKSLEFT)
NewBlock	proc	far
	EDITPROC
	push	di
	push	textSize
	push	textSize
	push	ss
	pop	ds
	call	TAKEEDITBLOCK
	mov	bx, ax
	or	bx, dx
	je	@@none
	mov	es, dx
	mov	di, ax
	mov	bx, es:[di]
	cmp	bx, SWAPPED_OUT
	ja	@@clear
	push	dx
	push	ax
	push	dx
	push	ax
	call	HEAP_MODE_SET_BIT13
	pop	ax
	pop	dx
	mov	es, dx
	mov	di, ax
	mov	bx, es:[di]
	cmp	bx, SWAPPED_OUT
	jbe	@@giveUp
@@clear:
	xor	di, di
	mov	es, bx
	mov	bx, ax
	sub	ax, ax
	pop	cx
	shr	cx, 1
	cld
	rep stosw
	mov	ax, bx
	pop	di
	clc
	jmp	@@leave
@@none:
	pop	ax
	pop	di
	cmp	ds:EDITBLOCKSLEFT, 0
	je	@@1
@@giveUp:
	jmp	EditError
@@1:
	sub	ax, ax
	sub	dx, dx
	stc
@@leave:
	LEAVEPROC
NewBlock	endp

; frees the block of the word DX:BX
FreeBlock	proc	far
	push	bp
	mov	bp, sp
	push	dx
	push	bx
	push	ss
	pop	ds
	call	DROPEDITBLOCK
	LEAVEPROC
FreeBlock	endp

; frees all blocks of the text and the records for undo
ClearText	proc	far
	EDITPROC
	push	cs
	call	near ptr ClearUndo
	call	LoadEdit
	sub	ax, ax
	mov	word ptr keptText, ax
	mov	word ptr keptText+2, ax
	mov	bx, offset texts
	mov	current, bx
	inc	ax
	mov	firstLine, ax
	mov	win.line, ax
	mov	win.column, ax
	mov	win.topLine, ax
	mov	win.leftColumn, ax
@@next:
	cmp	bx, textsEnd
	jae	@@done
	push	bx
	mov	dx, word ptr [bx].textBlock+2
	mov	bx, word ptr [bx].textBlock
	call	FreeBlock		; changes DS
	call	LoadEdit
	pop	bx
	add	bx, size TEXT
	jmp	@@next
@@done:
	mov	textsEnd, offset texts
	LEAVEPROC
ClearText	endp

; The TEXT at BX loses its number: its lines get their own, because one is about to be inserted or deleted.
; ES = its block
SpreadNumbers	proc	far
	cmp	bx, textsEnd
	jae	@@leave
	cmp	[bx].textNumber, 0
	je	@@leave
	push	ax
	push	bx
	push	cx
	push	dx
	sub	ax, ax
	xchg	[bx].textNumber, ax
	mov	cx, [bx].textLines
	jcxz	@@done
	mov	bx, 4
	mov	dx, textSize
	sub	dx, 2
@@next:
	cmp	bx, dx
	jae	@@done
	mov	es:[bx].lineNumber, ax
	inc	ax
	add	bx, es:[bx].lineLength
	add	bx, LINE_HEAD+1
	and	bl, low (not 1)
	loop	@@next
@@done:
	pop	dx
	pop	cx
	pop	bx
	pop	ax
@@leave:
	ret
SpreadNumbers	endp

EDITRES_TEXT	ends
	end
