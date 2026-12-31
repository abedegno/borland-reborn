; opts: /T
; farheapcheck, farheapchecknode, farheapfillfree, farheapcheckfree, farheapwalk: checks of the far
; heap that FARHEAP keeps. Where data is far they are heapcheck and so on as well.
IFDEF TC101
PARA_CODE	equ	1
ENDIF
	INCLUDE	CODERULE.ASI

; a block, as in FARHEAP
BLOCK_SIZE	EQU	0		; in paragraphs
BLOCK_PREV	EQU	2		; 0: the block is free
FREE_PREV	EQU	4
FREE_NEXT	EQU	6
FREE_BELOW	EQU	8		; a free block's BLOCK_PREV
FREE_HEADER	EQU	10

; results, as in alloc.h
HEAPEMPTY	EQU	1
HEAPOK		EQU	2
FREEENTRY	EQU	3
USEDENTRY	EQU	4
HEAPEND		EQU	5
HEAPCORRUPT	EQU	-1
BADNODE		EQU	-2
BADVALUE	EQU	-3

; struct farheapinfo
HI_PTR		EQU	0
HI_SIZE		EQU	4
HI_IN_USE	EQU	8

	EXTRN	__brk:NEAR		; match: not used
	EXTRN	__sbrk:NEAR
	EXTRN	___first:WORD, ___last:WORD, ___rover:WORD	; in FARHEAP's code segment

; the function's other name where data is far
Alias	MACRO	name
IF LDATA
PubSym@	name, <LABEL DIST>, __CDECL__
ENDIF
	ENDM

Code_Seg@
	ASSUME	DS:NOTHING

; farheapcheck(): walks all blocks, then the ring of free ones, and compares the free paragraphs
	Alias	heapcheck
PubProc@	farheapcheck, __CDECL__
	push	si
	push	di
	push	bp
	push	ds
	mov	ax, cs:___first
	or	ax, ax
	jnz	@@haveHeap
	jmp	@@empty
@@haveHeap:
	xor	bx, bx
	push	bx
	push	bx
	call	__sbrk
	add	sp, 4
	or	ax, ax
	jz	@@breakAligned
	jmp	@@corrupt
@@breakAligned:
	mov	bx, cs:___last		; the last block must end at the break
	mov	ds, bx
	add	bx, ds:[BLOCK_SIZE]
	cmp	bx, dx
	je	@@endRight
	jmp	@@corrupt
@@endRight:
	mov	ax, cs:___first
	xor	cx, cx			; free paragraphs by walking the blocks
	mov	dx, cx			; and by walking the ring
	mov	ds, ax
	add	ax, ds:[BLOCK_SIZE]
	mov	es, ax
@@block:				; ds = a block, es = the one above
	cmp	WORD PTR ds:[BLOCK_PREV], 0
	jne	@@used
	add	cx, ds:[BLOCK_SIZE]
	mov	si, ds
	cmp	si, cs:___last
	je	@@ring
	cmp	WORD PTR es:[BLOCK_PREV], 0
	jne	@@used
	jmp	@@corrupt		; two free blocks side by side
@@used:
	mov	si, ds
	mov	di, es
	cmp	si, cs:___last
	je	@@ring
	cmp	si, di
	je	@@corrupt
	cmp	WORD PTR ds:[BLOCK_SIZE], 0
	je	@@corrupt
	cmp	di, cs:___first
	jbe	@@corrupt
	cmp	di, cs:___last
	ja	@@corrupt
	cmp	WORD PTR es:[BLOCK_PREV], 0
	je	@@aboveFree
	cmp	es:[BLOCK_PREV], si
	jmp	SHORT @@linked
@@aboveFree:
	cmp	es:[FREE_BELOW], si
@@linked:
	jne	@@corrupt
	mov	ds, di
	add	di, ds:[BLOCK_SIZE]
	mov	es, di
	jmp	SHORT @@block

@@ring:
	mov	ax, cs:___rover
	or	ax, ax
	jz	@@compare
	mov	ds, ax
	mov	si, ax
@@free:
	cmp	WORD PTR ds:[BLOCK_PREV], 0
	jne	@@corrupt
	cmp	si, cs:___first
	jb	@@corrupt
	cmp	si, cs:___last
	jae	@@corrupt
	add	dx, ds:[BLOCK_SIZE]
	mov	es, ds:[FREE_NEXT]
	mov	di, es
	cmp	di, ax
	je	@@compare
	cmp	si, di
	je	@@corrupt
	cmp	es:[FREE_PREV], si
	jne	@@corrupt
	mov	si, es
	mov	ds, si
	jmp	SHORT @@free

@@corrupt:
	mov	ax, HEAPCORRUPT
	jmp	SHORT @@done
@@empty:
	mov	ax, HEAPEMPTY
	jmp	SHORT @@done
@@compare:
	cmp	cx, dx
	jne	@@corrupt
	mov	ax, HEAPOK
@@done:
	pop	ds
	pop	bp
	pop	di
	pop	si
	ret
EndProc@	farheapcheck, __CDECL__

; farheapchecknode(node): walks the blocks up to this one, and tells whether it is free or used
; bug in 2.0: it fetches __last but never compares with it, so for an address that is no block it walks on
; past the heap until something looks wrong.
	Alias	heapchecknode
PubProc@	farheapchecknode, __CDECL__
	ARG	node:DWORD
	push	bp
	mov	bp, sp
	push	si
	push	di
	push	ds
	mov	ax, WORD PTR node+2
	mov	si, cs:___first
	or	si, si
	jz	@@badNode
	mov	di, cs:___last
	mov	bx, si
@@nodeBlock:
	mov	ds, bx
	cmp	bx, ax
	je	@@found
	cmp	WORD PTR ds:[BLOCK_PREV], 0
	je	@@nodeFree
	cmp	ds:[BLOCK_PREV], si
	jb	@@nodeCorrupt
	jmp	SHORT @@nodeNext
@@nodeFree:
	cmp	ds:[FREE_BELOW], si
	jb	@@nodeCorrupt
@@nodeNext:
IFDEF BC30
	cmp	bx, di
	je	@@badNode		; that was the last block
	ja	@@nodeCorrupt
ENDIF
	mov	cx, bx
	add	bx, ds:[BLOCK_SIZE]
	cmp	bx, cx
	jne	@@nodeBlock
@@nodeCorrupt:
	mov	ax, HEAPCORRUPT
	jmp	SHORT @@nodeDone
@@badNode:
	mov	ax, BADNODE
	jmp	SHORT @@nodeDone
@@found:
	cmp	WORD PTR ds:[BLOCK_PREV], 0
	jne	@@foundUsed
	mov	ax, FREEENTRY
	jmp	SHORT @@nodeDone
@@foundUsed:
	mov	ax, USEDENTRY
@@nodeDone:
	pop	ds
	pop	di
	pop	si
	pop	bp
	ret
EndProc@	farheapchecknode, __CDECL__

; farheapfillfree(value): fills the free blocks behind their headers
	Alias	heapfillfree
PubProc@	farheapfillfree, __CDECL__
	ARG	fillValue:WORD
	push	bp
	mov	bp, sp
	push	si
	push	di
	cmp	cs:___first, 0
	je	@@fillEmpty
	mov	bx, cs:___rover
	or	bx, bx
	jz	@@fillOk
	cld
	mov	ax, fillValue
@@fill:
	mov	es, bx
	mov	dx, es:[BLOCK_SIZE]
	mov	si, es:[FREE_NEXT]
	mov	di, FREE_HEADER
	mov	cx, (16-FREE_HEADER)/2
@@fillParagraph:
	rep stosw
	xor	di, di
	mov	cx, 8
	inc	bx
	mov	es, bx
	dec	dx
	jnz	@@fillParagraph
	cmp	si, cs:___rover
	je	@@fillOk
	or	si, si
	jz	@@fillCorrupt
	mov	bx, si
	jmp	SHORT @@fill
@@fillCorrupt:
	mov	ax, HEAPCORRUPT
	jmp	SHORT @@fillDone
@@fillEmpty:
	mov	ax, HEAPEMPTY
	jmp	SHORT @@fillDone
@@fillOk:
	mov	ax, HEAPOK
@@fillDone:
	pop	di
	pop	si
	pop	bp
	ret
EndProc@	farheapfillfree, __CDECL__

; farheapcheckfree(value): are the free blocks still filled with the value?
	Alias	heapcheckfree
PubProc@	farheapcheckfree, __CDECL__
	ARG	checkValue:WORD
	push	bp
	mov	bp, sp
	push	si
	push	di
	cmp	cs:___first, 0
	je	@@checkEmpty
	mov	bx, cs:___rover
	or	bx, bx
	jz	@@checkOk
	mov	ax, checkValue
	cld
@@check:
	mov	es, bx
	mov	dx, es:[BLOCK_SIZE]
	mov	si, es:[FREE_NEXT]
	mov	di, FREE_HEADER
	mov	cx, (16-FREE_HEADER)/2
@@checkParagraph:
	repe scasw
	jne	@@badValue
	xor	di, di
	mov	cx, 8
	inc	bx
	mov	es, bx
	dec	dx
	jnz	@@checkParagraph
	cmp	si, cs:___rover
	je	@@checkOk
	or	si, si
	jz	@@checkCorrupt
	mov	bx, si
	jmp	SHORT @@check
@@badValue:
	mov	ax, BADVALUE
	jmp	SHORT @@checkDone
@@checkCorrupt:
	mov	ax, HEAPCORRUPT
	jmp	SHORT @@checkDone
@@checkEmpty:
	mov	ax, HEAPEMPTY
	jmp	SHORT @@checkDone
@@checkOk:
	mov	ax, HEAPOK
@@checkDone:
	pop	di
	pop	si
	pop	bp
	ret
EndProc@	farheapcheckfree, __CDECL__

; farheapwalk(info): fills in info for the block after the one it holds, or the first
	Alias	heapwalk
PubProc@	farheapwalk, __CDECL__
	ARG	info:DWORD
	push	bp
	mov	bp, sp
	push	si
	push	di
	mov	di, WORD PTR info
IF LDATA
	push	ds
	mov	bx, WORD PTR info+2
	cmp	di, 0FFF0h
	jb	@@fits
	inc	bx			; keep info's last fields from wrapping round the segment
	sub	di, 16
@@fits:
	mov	ds, bx
ENDIF
	mov	bx, [di+HI_PTR+2]
	or	bx, bx
	jz	@@walkFirst
	cmp	bx, cs:___last
	je	@@walkEnd
	or	bx, bx
	jnz	@@walkNext
@@walkFirst:
	mov	bx, cs:___first
	or	bx, bx
	jz	@@walkEmpty
	mov	es, bx
	jmp	SHORT @@walkBlock
@@walkNext:
	mov	es, bx
	add	bx, es:[BLOCK_SIZE]
	mov	es, bx
@@walkBlock:
	mov	[di+HI_PTR+2], es
	mov	WORD PTR [di+HI_PTR], 4
	mov	ax, es:[BLOCK_SIZE]
	mov	bx, 16
	mul	bx
	mov	[di+HI_SIZE], ax
	mov	[di+HI_SIZE+2], dx
	mov	WORD PTR [di+HI_IN_USE], 0
	cmp	WORD PTR es:[BLOCK_PREV], 0
	je	@@walkFree
	inc	WORD PTR [di+HI_IN_USE]
@@walkFree:
	mov	ax, HEAPOK
	jmp	SHORT @@walkDone
@@walkEmpty:
	mov	ax, HEAPEMPTY
	jmp	SHORT @@walkDone
@@walkEnd:
	mov	ax, HEAPEND
@@walkDone:
IF LDATA
	pop	ds
ENDIF
	pop	di
	pop	si
	pop	bp
	ret
EndProc@	farheapwalk, __CDECL__
Code_EndS@
	END
