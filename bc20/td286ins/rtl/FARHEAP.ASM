; opts: /T /ml
; farmalloc, farfree, farrealloc: the far heap, for the large model; malloc, free and realloc too.
;
; An older version of ../../rtl/lib/helpers/FARHEAP.ASM: it differs in moveBlock and at the end of
; farrealloc, and in where the entry points save the registers.
;
; The heap is one run of blocks between __first and __last, grown and shrunk with __sbrk and __brk.
; A block starts on a paragraph and has its size in paragraphs, so it is named by its segment. Free
; blocks are in a ring; __rover is the one to look at first. The last block is never free.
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

; call one of the public functions, which are far
CallHere	MACRO	function
	push	cs
	call	NEAR PTR function
	ENDM

_TEXT	SEGMENT PARA PUBLIC 'CODE'
	ASSUME	CS:_TEXT, DS:NOTHING

	PUBLIC	___first, ___last, ___rover
	PUBLIC	_farmalloc, _farfree, _farrealloc, _malloc, _free, _realloc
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
	pop	ax
	pop	ax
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
	cli
	mov	ss, ax
	mov	es, ss:[FREE_NEXT]
	mov	ss:[FREE_NEXT], ds
	mov	ds:[FREE_PREV], ss
	mov	ss, bx
	sti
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
_free	LABEL	FAR
_farfree	PROC	FAR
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
_farfree	ENDP

; make the first block, of ax paragraphs; returns its data's address or 0 in dx:ax
startHeap	PROC	NEAR
	push	ax
	mov	ds, callerDS
	xor	ax, ax
	push	ax
	push	ax
	call	__sbrk			; where does the heap start?
	pop	bx
	pop	bx
	and	ax, 15
	jz	@@aligned
	mov	dx, 16
	sub	dx, ax
	xor	ax, ax
	mov	ds, callerDS
	push	ax
	push	dx
	call	__sbrk
	pop	bx
	pop	bx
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
	pop	bx
	pop	bx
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
	pop	bx
	pop	bx
	pop	bx
	cmp	ax, -1
	je	@@fail
	mov	cx, ___last
	mov	___last, dx
	mov	ds, dx
	mov	ds:[BLOCK_SIZE], bx
	mov	ds:[BLOCK_PREV], cx
	mov	ax, HEADER
	ret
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

; malloc(size): farmalloc with a 16 bit size
_malloc	PROC	FAR
	ARG	nearSize:WORD
	push	bp
	mov	bp, sp
	push	si
	push	di
	mov	callerDS, ds
	xor	dx, dx
	mov	ax, nearSize
	jmp	SHORT mallocCommon
_malloc	ENDP

; farmalloc(size): the first free block that is large enough, or new memory
_farmalloc	PROC	FAR
	ARG	farSize:DWORD
	push	bp
	mov	bp, sp
	push	si
	push	di
	mov	callerDS, ds
	mov	dx, WORD PTR farSize+2
	mov	ax, WORD PTR farSize
mallocCommon:
	mov	cx, ax
	or	cx, dx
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
_farmalloc	ENDP

; farrealloc's larger block: allocate the wanted size, copy block bx there and free it; returns the
; new data's address or 0 in dx:ax
moveBlock	PROC	NEAR
	push	bx
	mov	si, wantHigh
	push	si
	mov	si, wantLow
	push	si
	CallHere	_farmalloc
	pop	bx
	pop	bx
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
	mov	ax, dx			; bug: 1FFFh paragraphs are 128 KB, and rep movsw goes round after 64.
	and	ax, 1FFFh		; bug: and with a multiple of 2000h left this is 0, and the loop has no end
	mov	cx, ax
	shl	cx, 1
	shl	cx, 1
	shl	cx, 1
	rep movsw
	sub	dx, ax
	jz	@@copied
	mov	ax, es
	add	ax, 2000h
	mov	es, ax
	mov	ax, ds
	add	ax, 2000h
	mov	ds, ax
	jmp	SHORT @@copy64K
@@copied:
	mov	ds, callerDS
	CallHere	_farfree
	pop	dx
	pop	dx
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
	pop	dx
	pop	dx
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
	pop	dx
	pop	dx
	pop	dx
	mov	ax, HEADER
	ret
cutBlock	ENDP

; realloc(block, size): farrealloc with a 16 bit size
_realloc	PROC	FAR
	push	bp
	mov	bp, sp
	push	si
	push	di
	mov	callerDS, ds
	xor	dx, dx
	jmp	SHORT reallocCommon
_realloc	ENDP

; farrealloc(block, size)
; bug: unlike farmalloc, no check for a megabyte or more, which wraps to a smaller size.
_farrealloc	PROC	FAR
	ARG	oldBlock:DWORD, newSize:DWORD
	push	bp
	mov	bp, sp
	push	si
	push	di
	mov	callerDS, ds
	mov	dx, WORD PTR newSize+2
reallocCommon:
	mov	ax, WORD PTR newSize
	mov	bx, WORD PTR oldBlock+2
	mov	wantHigh, dx
	mov	wantLow, ax
	or	bx, bx
	jz	@@malloc
	mov	cx, ax
	or	cx, dx
	jz	@@free
	add	ax, ROUND_UP
	adc	dx, 0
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
	jmp	SHORT @@drop
@@free:
	push	bx
	push	ax
	CallHere	_farfree	; bug: and returns what that left in dx:ax, not NULL
@@drop:
	pop	di
	pop	di
@@done:
	mov	ds, callerDS
	pop	di
	pop	si
	pop	bp
	ret
_farrealloc	ENDP
_TEXT	ENDS
	END
