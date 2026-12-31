; opts: /T
; farmalloc, farfree, farrealloc: the far heap; malloc, free and realloc too where data is far.
;
; The heap is one run of blocks between __first and __last, grown and shrunk with __sbrk and __brk.
; A block starts on a paragraph and has its size in paragraphs, so it is named by its segment. Free
; blocks are in a ring; __rover is the one to look at first. The last block is never free.
IFDEF TC101
PARA_CODE	equ	1
ENDIF
	INCLUDE	CODERULE.ASI
	LOCALS

; a block, at offset 0 of its segment
BLOCK_SIZE	EQU	0		; in paragraphs, with the header
BLOCK_PREV	EQU	2		; segment of the block below; 0: this block is free
FREE_PREV	EQU	4		; the ring, in free blocks only: this is where the user's data
FREE_NEXT	EQU	6		; starts in the others
FREE_BELOW	EQU	8		; a free block's BLOCK_PREV
HEADER		EQU	4
ROUND_UP	EQU	HEADER+15

	EXTRN	__brk:NEAR, __sbrk:NEAR

; call one of the public functions, which are far in the large code models
CallHere	MACRO	function
IF LPROG
	push	cs
ENDIF
	call	NEAR PTR function
	ENDM

; take two words off the stack; 2.0 pops them into a register it does not need
DropTwo	MACRO	reg
IFDEF BC30
	add	sp, 4
ELSE
	pop	reg
	pop	reg
ENDIF
	ENDM

Code_Seg@
	ASSUME	DS:NOTHING

	PUBLIC	___first, ___last, ___rover
___first	DW	0
___last		DW	0
___rover	DW	0
callerDS	DW	?
wantHigh	DW	?			; farrealloc's size
wantLow		DW	?

; give the last block (dx) back, and the block below it if that is free
freeLast	PROC	NEAR
	cmp	dx, ___first
	je	@@empty
	mov	ds, dx
	mov	ds, ds:[BLOCK_PREV]
	cmp	WORD PTR ds:[BLOCK_PREV], 0
	je	@@prevFree
	mov	___last, ds
	jmp	SHORT @@shrink
@@prevFree:
	mov	ax, ds
	cmp	ax, ___first
	je	@@onlyFree
	mov	ax, ds:[FREE_BELOW]
	mov	___last, ax
	push	ds
	xor	ax, ax
	push	ax
	call	unlinkFree
	mov	ds, callerDS
	jmp	SHORT @@setBreak
@@onlyFree:
	mov	dx, ___first
@@empty:
	mov	___first, 0
	mov	___last, 0
	mov	___rover, 0
@@shrink:
	mov	ds, callerDS
	push	dx
	xor	ax, ax
	push	ax
@@setBreak:
	call	__brk
	DropTwo	ax
	ret
freeLast	ENDP

; free block dx, which is not the last one, and join it with the free blocks around it
freeMiddle	PROC	NEAR
	mov	ds, dx
	push	ds
	mov	es, ds:[BLOCK_PREV]
	mov	WORD PTR ds:[BLOCK_PREV], 0
	mov	ds:[FREE_BELOW], es
	cmp	dx, ___first
	je	@@alone
	cmp	WORD PTR es:[BLOCK_PREV], 0
	jne	@@alone
	mov	ax, ds:[BLOCK_SIZE]
	pop	bx
	push	es			; the joined block starts there
	add	es:[BLOCK_SIZE], ax
	mov	cx, es
	add	dx, ax
	mov	es, dx
	cmp	WORD PTR es:[BLOCK_PREV], 0
	jne	@@nextUsed
	mov	es:[FREE_BELOW], cx
	jmp	SHORT @@next
@@nextUsed:
	mov	es:[BLOCK_PREV], cx
	jmp	SHORT @@next
@@alone:
	call	linkFree
@@next:
	pop	es
	mov	ax, es
	add	ax, es:[BLOCK_SIZE]
	mov	ds, ax
	cmp	WORD PTR ds:[BLOCK_PREV], 0
	je	@@joinNext
	ret
@@joinNext:
	mov	ax, ds:[BLOCK_SIZE]
	add	es:[BLOCK_SIZE], ax
	mov	ax, es
	mov	bx, ds
	add	bx, ds:[BLOCK_SIZE]
	mov	es, bx
	mov	es:[BLOCK_PREV], ax
	; go on: take the block above out of the ring

; take ds out of the ring of free blocks
unlinkFree	LABEL	NEAR
	mov	bx, ds
	cmp	bx, ds:[FREE_NEXT]
	je	@@onlyOne
	mov	es, ds:[FREE_NEXT]
	mov	ds, ds:[FREE_PREV]
	mov	ds:[FREE_NEXT], es
	mov	es:[FREE_PREV], ds
	mov	___rover, ds
	mov	ds, bx
	ret
@@onlyOne:
	mov	___rover, 0
	ret
freeMiddle	ENDP

; put ds in the ring of free blocks, after __rover
linkFree	PROC	NEAR
	mov	ax, ___rover
	or	ax, ax
	jz	@@first
	mov	bx, ss			; SS serves as a third data segment for a moment
IFDEF BC30
	pushf				; bug in 2.0: it always leaves interrupts on
ENDIF
	cli
	mov	ss, ax
	mov	es, ss:[FREE_NEXT]
	mov	ss:[FREE_NEXT], ds
	mov	ds:[FREE_PREV], ss
	mov	ss, bx
IFDEF BC30
	popf
ELSE
	sti
ENDIF
	mov	es:[FREE_PREV], ds
	mov	ds:[FREE_NEXT], es
	ret
@@first:
	mov	___rover, ds
	mov	ds:[FREE_PREV], ds
	mov	ds:[FREE_NEXT], ds
	ret
linkFree	ENDP

; farfree(block), free(block)
IF LDATA
PubSym@		free, <LABEL DIST>, __CDECL__
ENDIF
PubProc@	farfree, __CDECL__
	ARG	block:DWORD
	push	bp
	mov	bp, sp
	push	si
	push	di
	mov	callerDS, ds
	mov	dx, WORD PTR block+2
	or	dx, dx
	jz	@@done
	cmp	dx, ___last
	jne	@@middle
	call	freeLast
	jmp	SHORT @@done
@@middle:
	call	freeMiddle
@@done:
	mov	ds, callerDS
	pop	di
	pop	si
	pop	bp
	ret
EndProc@	farfree, __CDECL__

; make the first block, of ax paragraphs; returns its data's address or 0 in dx:ax
startHeap	PROC	NEAR
	push	ax
	mov	ds, callerDS
	xor	ax, ax
	push	ax
	push	ax
	call	__sbrk			; where does the heap start?
	DropTwo	bx
	and	ax, 15
	jz	@@aligned
	mov	dx, 16
	sub	dx, ax
	xor	ax, ax
	mov	ds, callerDS
	push	ax
	push	dx
	call	__sbrk
	DropTwo	bx
@@aligned:
	pop	ax
	push	ax
	xor	bx, bx			; bx:ax = bytes
	mov	bl, ah
	mov	cl, 4
	shr	bx, cl
	shl	ax, cl
	mov	ds, callerDS
	push	bx
	push	ax
	call	__sbrk
	DropTwo	bx
	pop	bx
	cmp	ax, -1
	je	@@fail
	mov	___first, dx
	mov	___last, dx
	mov	ds, dx
	mov	ds:[BLOCK_SIZE], bx
	mov	ds:[BLOCK_PREV], dx	; itself, as 0 would make it free
	mov	ax, HEADER
	ret
@@fail:
	xor	ax, ax
	cwd
	ret
startHeap	ENDP

; add a last block of ax paragraphs; returns its data's address or 0 in dx:ax
growHeap	PROC	NEAR
	push	ax
	xor	bx, bx			; bx:ax = bytes
	mov	bl, ah
	mov	cl, 4
	shr	bx, cl
	shl	ax, cl
	mov	ds, callerDS
	push	bx
	push	ax
	call	__sbrk
	DropTwo	bx
	pop	bx
	cmp	ax, -1
	je	@@fail
IFDEF BC30
	and	ax, 15			; the program itself may have moved the break off a paragraph
	jnz	@@align
@@aligned:
ENDIF
	mov	cx, ___last
	mov	___last, dx
	mov	ds, dx
	mov	ds:[BLOCK_SIZE], bx
	mov	ds:[BLOCK_PREV], cx
	mov	ax, HEADER
	ret
IFDEF BC30
@@align:				; get the bytes up to the next one too, and start there
	push	bx
	push	dx
	neg	ax
	add	ax, 16
	xor	bx, bx
	push	bx
	push	ax
	call	__sbrk
	DropTwo	bx
	pop	dx
	pop	bx
	cmp	ax, -1
	je	@@fail
	inc	dx
	jmp	SHORT @@aligned
ENDIF
@@fail:
	xor	ax, ax
	cwd
	ret
growHeap	ENDP

; cut a used block of ax paragraphs off the end of the free block dx (ds too); returns its data's
; address in dx:ax
splitFree	PROC	NEAR
	mov	bx, dx
	sub	ds:[BLOCK_SIZE], ax
	add	dx, ds:[BLOCK_SIZE]
	mov	ds, dx
	mov	ds:[BLOCK_SIZE], ax
	mov	ds:[BLOCK_PREV], bx
	mov	bx, dx
	add	bx, ds:[BLOCK_SIZE]
	mov	ds, bx
	mov	ds:[BLOCK_PREV], dx
	mov	ax, HEADER
	ret
splitFree	ENDP

IF LDATA
; malloc(size): farmalloc with a 16 bit size
PubProc@	malloc, __CDECL__
	ARG	nearSize:WORD
	push	bp
	mov	bp, sp
	xor	dx, dx
	mov	ax, nearSize
	jmp	SHORT mallocCommon
EndProc@	malloc, __CDECL__
ENDIF

; farmalloc(size): the first free block that is large enough, or new memory
PubProc@	farmalloc, __CDECL__
	ARG	farSize:DWORD
	push	bp
	mov	bp, sp
	mov	dx, WORD PTR farSize+2
	mov	ax, WORD PTR farSize
mallocCommon:
IFDEF BC30
	mov	cx, ax
	or	cx, dx
	push	si
	push	di
	mov	callerDS, ds
ELSE
	push	si
	push	di
	mov	callerDS, ds
	mov	cx, ax
	or	cx, dx
ENDIF
	jz	@@done
	add	ax, ROUND_UP
	adc	dx, 0
	jc	@@fail
	test	dx, 0FFF0h
	jnz	@@fail			; a megabyte or more
	mov	cl, 4
	shr	ax, cl
	shl	dx, cl
	or	ah, dl			; ax = paragraphs
	mov	dx, ___first
	or	dx, dx
	jz	@@noHeap
	mov	dx, ___rover
	or	dx, dx
	jz	@@grow
	mov	bx, dx
@@search:
	mov	ds, dx
	cmp	ds:[BLOCK_SIZE], ax
	jae	@@found
	mov	dx, ds:[FREE_NEXT]
	cmp	dx, bx
	jne	@@search
@@grow:
	call	growHeap
	jmp	SHORT @@done
@@noHeap:
	call	startHeap
	jmp	SHORT @@done
@@split:
	call	splitFree
	jmp	SHORT @@done
@@fail:
	xor	ax, ax
	cwd
	jmp	SHORT @@done
@@found:
	ja	@@split
	call	unlinkFree
	mov	bx, ds:[FREE_BELOW]
	mov	ds:[BLOCK_PREV], bx	; in use
	mov	ax, HEADER
@@done:
	mov	ds, callerDS
	pop	di
	pop	si
	pop	bp
	ret
EndProc@	farmalloc, __CDECL__

; farrealloc's larger block: allocate the wanted size, copy block bx there and free it; returns the
; new data's address or 0 in dx:ax
moveBlock	PROC	NEAR
	push	bx
	mov	si, wantHigh
	push	si
	mov	si, wantLow
	push	si
	CallHere	_farmalloc
	DropTwo	bx
	or	dx, dx
	jnz	@@copy
	pop	bx
	ret
@@copy:
	pop	ds			; the old block
	mov	es, dx
	push	es
	push	ds			; for farfree, which does not look at the offset
	push	bx
	mov	dx, ds:[BLOCK_SIZE]
	cld
	dec	dx
	mov	di, HEADER		; the rest of the first paragraph
	mov	si, di
	mov	cx, (16-HEADER)/2
	rep movsw
	or	dx, dx
	jz	@@copied
	mov	ax, es
	inc	ax
	mov	es, ax
	mov	ax, ds
	inc	ax
	mov	ds, ax
@@copy64K:
	xor	di, di
	mov	si, di
	mov	cx, dx
	cmp	cx, 1000h
	jbe	@@words
	mov	cx, 1000h
@@words:
	shl	cx, 1
	shl	cx, 1
	shl	cx, 1
	rep movsw
	sub	dx, 1000h
	jbe	@@copied
	mov	ax, es
	add	ax, 1000h
	mov	es, ax
	mov	ax, ds
	add	ax, 1000h
	mov	ds, ax
	jmp	SHORT @@copy64K
@@copied:
	mov	ds, callerDS
	CallHere	_farfree
	DropTwo	dx
	pop	dx			; the new block
	mov	ax, HEADER
	ret
moveBlock	ENDP

; farrealloc's smaller block: cut block bx of cx paragraphs down to ax; returns its data's address
; in dx:ax
cutBlock	PROC	NEAR
	cmp	bx, ___last
	je	@@last
	mov	di, bx			; make a used block of the rest, and free it
	add	di, ax
	mov	es, di
	mov	si, cx
	sub	si, ax
	mov	es:[BLOCK_SIZE], si
	mov	es:[BLOCK_PREV], bx
	push	es
	push	ax
	mov	es, bx
	mov	es:[BLOCK_SIZE], ax
	mov	dx, bx
	add	dx, cx
	mov	es, dx
	cmp	WORD PTR es:[BLOCK_PREV], 0
	je	@@nextFree
	mov	es:[BLOCK_PREV], di
	jmp	SHORT @@freeRest
@@nextFree:
	mov	es:[FREE_BELOW], di
@@freeRest:
	mov	si, bx
	CallHere	_farfree
	DropTwo	dx
	mov	dx, si
	mov	ax, HEADER
	ret
@@last:
	push	bx
	mov	es, bx
	mov	es:[BLOCK_SIZE], ax
	add	bx, ax
	push	bx
	xor	ax, ax
	push	ax
	call	__brk
	DropTwo	dx
	pop	dx
	mov	ax, HEADER
	ret
cutBlock	ENDP

IF LDATA
; realloc(block, size): farrealloc with a 16 bit size
PubProc@	realloc, __CDECL__
	push	bp
	mov	bp, sp
	xor	dx, dx
	jmp	SHORT reallocCommon
EndProc@	realloc, __CDECL__
ENDIF

; farrealloc(block, size)
; bug in 2.0: unlike farmalloc, no check for a megabyte or more, which wraps to a smaller size.
PubProc@	farrealloc, __CDECL__
	ARG	oldBlock:DWORD, newSize:DWORD
	push	bp
	mov	bp, sp
	mov	dx, WORD PTR newSize+2
reallocCommon:
	mov	ax, WORD PTR newSize
	mov	bx, WORD PTR oldBlock+2
	push	si
	push	di
	mov	callerDS, ds
	mov	wantHigh, dx
	mov	wantLow, ax
	or	bx, bx
	jz	@@malloc
	mov	cx, ax
	or	cx, dx
	jz	@@free
	add	ax, ROUND_UP
	adc	dx, 0
IFDEF BC30
	jc	@@fail
	test	dx, 0FFF0h
	jnz	@@fail
ENDIF
	mov	cl, 4
	shr	ax, cl
	shl	dx, cl
	or	ah, dl			; ax = paragraphs
	mov	es, bx
	mov	cx, es:[BLOCK_SIZE]
	cmp	cx, ax
	jb	@@larger
	ja	@@smaller
	mov	dx, bx
	mov	ax, HEADER
	jmp	SHORT @@done
@@smaller:
	call	cutBlock
	jmp	SHORT @@done
@@larger:
	call	moveBlock
	jmp	SHORT @@done
@@malloc:
	push	dx
	push	ax
	CallHere	_farmalloc
IFDEF BC30
	add	sp, 4
	jmp	SHORT @@done
ELSE
	jmp	SHORT @@drop
ENDIF
@@free:
	push	bx
	push	ax
	CallHere	_farfree
IFDEF BC30
	add	sp, 4
@@fail:
ENDIF
	xor	ax, ax
	cwd
IFNDEF BC30
@@drop:
	pop	di
	pop	di
ENDIF
@@done:
	mov	ds, callerDS
	pop	di
	pop	si
	pop	bp
	ret
EndProc@	farrealloc, __CDECL__
Code_EndS@
	END
