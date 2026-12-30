; opts: /T
; malloc, free, realloc: the near heap of the small data models.
;
; The heap is one run of blocks between _first and _last, grown and shrunk with __sbrk and __brk. A
; block's size is even, so bit 0 of it marks a block in use. Free blocks are in a ring; _rover is
; the one to look at first. The last block is never free: freeing it lowers the break instead.
IFDEF TC101
PARA_CODE	equ	1
ENDIF
	INCLUDE	CODERULE.ASI
	LOCALS

; a block
BLOCK_SIZE	EQU	0		; with the header; bit 0: in use
BLOCK_PREV	EQU	2		; the block below it
FREE_PREV	EQU	4		; the ring, in free blocks only: this is where the user's data
FREE_NEXT	EQU	6		; starts in the others
USED		EQU	1
HEADER		EQU	4
SMALLEST	EQU	8

IF LDATA EQ 0		; with far data malloc is farmalloc, and the module is empty

	EXTRN	___brk:NEAR, ___sbrk:NEAR

Data_Seg@
dPtrPub@	_first, 0, __CDECL__
dPtrPub@	_last, 0, __CDECL__
dPtrPub@	_rover, 0, __CDECL__
Data_EndS@
IFDEF TC101
DGROUP	GROUP	_DATA
ENDIF

; call one of the public functions, which are far in the medium model
CallHere	MACRO	function
IF LPROG
	push	cs
ENDIF
	call	NEAR PTR function
	ENDM

Code_Seg@
	ASSUME	DS:DGROUP

; free(block)
PubProc@	free, __CDECL__
	push	si
	push	di
	mov	si, sp
	mov	bx, [si+4+cPtrSize]
	sub	bx, HEADER
	jb	@@done			; free(NULL)
	cmp	bx, __last
	je	@@last
	call	freeMiddle
	jmp	SHORT @@done
@@last:
	call	freeLast
@@done:
	pop	di
	pop	si
	ret
EndProc@	free, __CDECL__

; give the last block (bx) back, and the block below it if that is free
freeLast	PROC	NEAR
	cmp	__first, bx
	je	@@empty
	mov	si, [bx+BLOCK_PREV]
	test	BYTE PTR [si+BLOCK_SIZE], USED
	jz	@@prevFree
	mov	__last, si
	jmp	SHORT @@shrink
@@prevFree:
	cmp	si, __first
	je	@@onlyFree
	mov	bx, si
	call	unlinkFree
	mov	ax, [bx+BLOCK_PREV]
	mov	__last, ax
	jmp	SHORT @@shrink
@@onlyFree:
	mov	bx, si
@@empty:
	xor	ax, ax
	mov	__first, ax
	mov	__last, ax
	mov	__rover, ax
@@shrink:
	push	bx
	call	___brk
	pop	bx
	ret
freeLast	ENDP

; free block bx, which is not the last one, and join it with the free blocks around it
freeMiddle	PROC	NEAR
	dec	WORD PTR [bx+BLOCK_SIZE]	; clear USED
	cmp	bx, __first
	je	@@alone
	mov	si, [bx+BLOCK_PREV]
	mov	ax, [si+BLOCK_SIZE]
	test	al, USED
	jnz	@@alone
	add	ax, [bx+BLOCK_SIZE]
	mov	[si+BLOCK_SIZE], ax
	mov	di, [bx+BLOCK_SIZE]
	add	di, bx
	mov	[di+BLOCK_PREV], si
	mov	bx, si
	jmp	SHORT @@next
@@alone:
	call	linkFree
@@next:
	mov	di, [bx+BLOCK_SIZE]
	add	di, bx
	mov	ax, [di+BLOCK_SIZE]
	test	al, USED
	jz	@@joinNext
	ret
@@joinNext:
	add	[bx+BLOCK_SIZE], ax
	mov	si, di
	add	si, ax
	mov	[si+BLOCK_PREV], bx
	mov	bx, di
	; go on: take the block above out of the ring

; take bx out of the ring of free blocks
unlinkFree	LABEL	NEAR
	mov	di, [bx+FREE_NEXT]
	cmp	bx, di
	je	@@onlyOne
	mov	__rover, di
	mov	si, [bx+FREE_PREV]
	mov	[di+FREE_PREV], si
	mov	[si+FREE_NEXT], di
	ret
@@onlyOne:
	mov	__rover, 0
	ret
freeMiddle	ENDP

; put bx in the ring of free blocks, after _rover
linkFree	PROC	NEAR
	mov	si, __rover
	or	si, si
	jz	@@first
	mov	di, [si+FREE_NEXT]
	mov	[si+FREE_NEXT], bx
	mov	[di+FREE_PREV], bx
	mov	[bx+FREE_NEXT], di
	mov	[bx+FREE_PREV], si
	ret
@@first:
	mov	__rover, bx
	mov	[bx+FREE_PREV], bx
	mov	[bx+FREE_NEXT], bx
	ret
linkFree	ENDP

; malloc(size): the first free block that is large enough, or new memory
PubProc@	malloc, __CDECL__
	push	si
	push	di
	mov	si, sp
	mov	ax, [si+4+cPtrSize]
	or	ax, ax
	jz	@@done
	add	ax, HEADER+1		; the header, and up to an even size
	jc	@@fail
	and	ax, NOT 1
	cmp	ax, SMALLEST
	jae	@@sizeDone
	mov	ax, SMALLEST
@@sizeDone:
	cmp	__first, 0
	je	@@noHeap
	mov	bx, __rover
	or	bx, bx
	jz	@@grow
	mov	dx, bx
@@search:
	cmp	[bx+BLOCK_SIZE], ax
	jae	@@found
	mov	bx, [bx+FREE_NEXT]
	cmp	bx, dx
	jne	@@search
@@grow:
	call	growHeap
	jmp	SHORT @@done
@@split:
	call	splitFree
	jmp	SHORT @@done
@@noHeap:
	call	startHeap
	jmp	SHORT @@done
@@fail:
	xor	ax, ax
	jmp	SHORT @@done
@@found:
	mov	si, ax
	add	si, SMALLEST
	cmp	[bx+BLOCK_SIZE], si
	jae	@@split			; what is left can be a block of its own
	call	unlinkFree
	inc	WORD PTR [bx+BLOCK_SIZE]	; set USED
	mov	ax, bx
	add	ax, HEADER
@@done:
	pop	di
	pop	si
	ret
EndProc@	malloc, __CDECL__

; make the first block, of ax bytes; returns its data's address or 0 in ax
startHeap	PROC	NEAR
	push	ax
	xor	ax, ax
	push	ax
	push	ax
	call	___sbrk			; where does the heap start?
	pop	bx
	pop	bx
	and	ax, 1
	jz	@@even
	xor	dx, dx
	push	dx
	push	ax
	call	___sbrk
	pop	bx
	pop	bx
@@even:
	pop	ax
	push	ax
	xor	bx, bx
	push	bx
	push	ax
	call	___sbrk
	pop	bx
	pop	bx
	cmp	ax, -1
	je	@@fail
	mov	bx, ax
	mov	__first, bx
	mov	__last, bx
	pop	ax
	inc	ax			; USED
	mov	[bx+BLOCK_SIZE], ax
	add	bx, HEADER
	mov	ax, bx
	ret
@@fail:
	pop	bx
	xor	ax, ax
	ret
startHeap	ENDP

; add a last block of ax bytes; returns its data's address or 0 in ax
growHeap	PROC	NEAR
	push	ax
	xor	bx, bx
	push	bx
	push	ax
	call	___sbrk
	pop	bx
	pop	bx
	cmp	ax, -1
	je	@@fail
	mov	bx, ax
	mov	ax, __last
	mov	[bx+BLOCK_PREV], ax
	mov	__last, bx
	pop	ax
	inc	ax			; USED
	mov	[bx+BLOCK_SIZE], ax
	add	bx, HEADER
	mov	ax, bx
	ret
@@fail:
	pop	ax
	xor	ax, ax
	ret
growHeap	ENDP

; cut a used block of ax bytes off the end of free block bx; returns its data's address in ax
splitFree	PROC	NEAR
	sub	[bx+BLOCK_SIZE], ax
	mov	si, bx
	add	si, [bx+BLOCK_SIZE]
	mov	di, si
	add	di, ax
	inc	ax			; USED
	mov	[si+BLOCK_SIZE], ax
	mov	[si+BLOCK_PREV], bx
	mov	[di+BLOCK_PREV], si
	add	si, HEADER
	mov	ax, si
	ret
splitFree	ENDP

; realloc's larger block: allocate ax bytes, copy block bx there and free it; returns the new
; data's address or 0 in bx
moveBlock	PROC	NEAR
oldBlock	EQU	<[bp-2]>	; then the new data's address
	mov	bp, sp
	push	bx
	push	ax
	push	cx
	push	ax
	CallHere	_malloc
	pop	bx
	mov	bx, ax
	or	ax, ax
	jz	@@done
	push	ds
	pop	es
	cld
	mov	di, ax
	mov	si, oldBlock
	mov	cx, [si+BLOCK_SIZE]
	add	si, HEADER
	push	si
	sub	cx, HEADER+USED
	shr	cx, 1
	rep movsw
	mov	oldBlock, ax
	CallHere	_free
	pop	bx
	mov	bx, oldBlock
@@done:
	add	sp, 6
	ret
moveBlock	ENDP

; realloc's smaller block: cut block bx of cx bytes down to dx; returns its data's address in bx
cutBlock	PROC	NEAR
	mov	ax, dx
	add	dx, SMALLEST
	cmp	dx, cx
	ja	@@done			; too little to make a block of
	mov	dx, cx
	cmp	bx, __last
	jne	@@middle
	mov	[bx+BLOCK_SIZE], ax
	inc	WORD PTR [bx+BLOCK_SIZE]	; USED
	add	ax, bx
	push	bx
	push	ax
	call	___brk
	pop	bx
	pop	bx
	jmp	SHORT @@done
@@middle:
	mov	di, bx
	add	di, ax
	mov	[di+BLOCK_PREV], bx
	sub	dx, ax
	sub	[bx+BLOCK_SIZE], dx
	mov	si, di
	add	si, dx
	mov	[si+BLOCK_PREV], di
	inc	dx			; USED, for freeMiddle
	mov	[di+BLOCK_SIZE], dx
	mov	cx, bx
	mov	bx, di
	call	freeMiddle
	mov	bx, cx
@@done:
	add	bx, HEADER
	ret
cutBlock	ENDP

; realloc(block, size)
PubProc@	realloc, __CDECL__
	push	si
	push	di
	push	bp
	mov	bp, sp
	mov	bx, [bp+6+cPtrSize]
	mov	ax, [bp+8+cPtrSize]
	or	ax, ax
	jz	@@free
	or	bx, bx
	jz	@@malloc
	sub	bx, HEADER
	mov	cx, [bx+BLOCK_SIZE]
	dec	cx			; without USED
	; bug: unlike malloc, no check for a size over 65530, which wraps to a tiny block
	mov	dx, ax
	add	dx, HEADER+1
	and	dx, NOT 1
	cmp	dx, SMALLEST
	jae	@@sizeDone
	mov	dx, SMALLEST
@@sizeDone:
	cmp	cx, dx
	jb	@@larger
	ja	@@smaller
	add	bx, HEADER
	jmp	SHORT @@return
@@smaller:
	call	cutBlock
	jmp	SHORT @@return
@@larger:
	call	moveBlock
@@return:
	mov	ax, bx
	jmp	SHORT @@done
@@malloc:
	push	ax
	CallHere	_malloc
	jmp	SHORT @@drop
@@free:
	push	bx
	CallHere	_free
	xor	ax, ax
@@drop:
	pop	bx
@@done:
	pop	bp
	pop	di
	pop	si
	ret
EndProc@	realloc, __CDECL__
Code_EndS@

ELSE
IFNDEF TC101

Code_Seg@
Code_EndS@
Data_Seg@
Data_EndS@

ENDIF
ENDIF
	END
