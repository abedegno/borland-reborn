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
	add	sp, 4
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
	pushf
	cli
	mov	ss, ax
	mov	es, ss:[FREE_NEXT]
	mov	ss:[FREE_NEXT], ds
	mov	ds:[FREE_PREV], ss
	mov	ss, bx
	popf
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
	mov	es, WORD PTR block+2
	mov	ah, 49h
	int	21h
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
	add	sp, 4
	and	ax, 15
	jz	@@aligned
	mov	dx, 16
	sub	dx, ax
	xor	ax, ax
	mov	ds, callerDS
	push	ax
	push	dx
	call	__sbrk
	add	sp, 4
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
	add	sp, 4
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
	add	sp, 4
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
	mov	cx, ax
	or	cx, dx
	jnz	@@some
	jmp	SHORT @@done
@@some:
	clc
	REPT	4			; dx:ax = paragraphs
	shr	dx, 1
	rcr	ax, 1
	ENDM
	mov	bx, ax
	inc	bx
	mov	ax, 4800h
	int	21h
	xchg	dx, ax
	jnc	@@got
	xor	dx, dx
@@got:
	xor	ax, ax
@@done:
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
	add	sp, 4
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
	add	sp, 4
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
	add	sp, 4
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
	add	sp, 4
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
; bug: unlike farmalloc, no check for a megabyte or more, which wraps to a smaller size.
PubProc@	farrealloc, __CDECL__
	ARG	oldBlock:DWORD, newSize:DWORD
	push	bp
	mov	bp, sp
	mov	dx, WORD PTR newSize+2
reallocCommon:
	mov	ax, WORD PTR newSize
	mov	bx, WORD PTR oldBlock+2
	REPT	4			; dx:ax = paragraphs
	shr	dx, 1
	rcr	ax, 1
	ENDM
	mov	es, bx
	mov	bx, ax
	mov	ax, 4A00h		; make the block larger or smaller where it is
	push	bx
	push	es
	int	21h
	pop	es
	pop	ax
	jnc	@@done			; bug: dx is the new size, not the block's segment
	xor	dx, dx
	jmp	SHORT @@done

; not used: a new block, a copy, and the old block given back
	push	es
	mov	ax, 4800h
	int	21h
	pop	cx
	jnc	@@copy
	xor	dx, dx
	jmp	SHORT @@done
@@copy:
	push	ds
	mov	ds, cx
	push	si
	push	di
	xor	si, si
	mov	di, si
	mov	es, ax
	.286p
	lsl	cx, cx
	.8086
	add	cx, 1
	rcr	cx, 1
	cld
	rep movsw
	rcl	cx, 1
	rep movsb
	pop	di
	pop	si
	push	es
	push	ds
	pop	es
	mov	ah, 49h
	int	21h
	pop	dx
	pop	ds
@@done:
	xor	ax, ax
	pop	bp
	ret
EndProc@	farrealloc, __CDECL__
Code_EndS@
	END
