; /* target: seg048 */
; /* place: HANDLES_TEXT seg048:0002 */
; /* place: _BSS DS:9FF8 */
; /* place: _OVRDATA_ seg112:0000 */
; /* opts: /mu */
; HANDLES.ASM: memory by handle. (The protected-mode IDE, BCX: below, at FIRST_HANDLE.) A handle is a number from FIRST_HANDLE up. It stands for a word in the handle
; table, and that word is what the heap (bcc/src/heap) wants for a block: the segment while the block is in
; memory, a small number while it is swapped out. Handle = FIRST_HANDLE + offset of the word / 2.
; A segment in a program for real mode is never that high, so a far pointer can have a handle for its segment.
;
; The words that no block uses form a chain: each has the offset of the next, the last one 0. The word at 0 is
; not used.
;
; All functions are far and pascal; they are described for C in HANDLES.H.

	locals
ifdef	BCX
; Segments are selectors here, and these end in 7 or 0fh. The handles are 7007h, 700fh and so on, four for each byte of the
; offset, so that they look like selectors too; no descriptor table is that long
FIRST_HANDLE	equ	7007h
TABLE_WORDS	equ	200h
else
FIRST_HANDLE	equ	0f000h
TABLE_WORDS	equ	400h
endif
SWAPPED_OUT	equ	1000h		; not above it: the word is no segment
STUB_BLOCK	equ	0eh		; in the stub of an overlay: the word that the heap has for its code
NO_HANDLE	equ	0ffffh

DGROUP	group	_DATA, _BSS
_DATA	segment	word public 'DATA'
_DATA	ends
_BSS	segment	word public 'BSS'
outOfHandles	dd	?		; called when the chain is empty, or 0
firstFree	dw	?		; offset of the first free word
handleTable	dw	?		; the segment of the table; itself a word of the heap
_BSS	ends

_OVRDATA_ segment para public 'OVRINFO'	; the data of the overlays begin here, behind the resident code
_OVRDATA_ ends

	extrn	POOL_INIT:far, RESIZE_POOL_BLOCK:far, FREE_HANDLE_BLOCK:far
	extrn	HEAP_MODE_SET_BIT5:far, HEAP_MODE_SET_BIT13:far, FIX_HEAP_NODE_LOW:far
	extrn	LOCK_HEAP_NODE:far, UNLOCK_HEAP_NODE:far
	extrn	OVR_SEGMENT_TO_STUB:far, OVR_ENSURE_IMAGE_LOADED:far
	extrn	memoryShort:far		; 0596:2E02: the heap's status, 0 is good; allocHandle and others return it
	extrn	heapBlockSize:far	; 0596:2CA2
	extrn	keepNodeInMemory:far	; 0596:45DA
	extrn	unfixHeapNode:far	; 0596:45F6
	extrn	imageSize:far		; 0AAB:0015

HANDLES_TEXT	segment	byte public 'CODE'
	assume	cs:HANDLES_TEXT, ds:DGROUP
	public	initHandles, allocHandle, freeHandle, resizeHandle, blockSize, unlockHandle
	public	allowSwap, forbidSwap, handleAddress, lockHandle, handleWord, handleOfWord, unfixHandle
	public	farAddress, farBlockSize

; AX = the offset of the word of the handle in AX
OFFSET_OF_WORD	macro
	sub	ax, FIRST_HANDLE
ifdef	BCX
	shr	ax, 1
	shr	ax, 1
else
	shl	ax, 1
endif
	endm

; and back: AX = the handle whose word is at offset AX
HANDLE_OF_OFFSET	macro
ifdef	BCX
	shl	ax, 1
	shl	ax, 1
else
	shr	ax, 1
endif
	add	ax, FIRST_HANDLE
	endm

; push the address of the word of the handle in AX, for a function of the heap
PUSH_WORD	macro
	OFFSET_OF_WORD
	push	handleTable
	push	ax
	endm

; void initHandles(void (far *outOfHandles)(void)): makes the table and the chain
initHandles	proc	far
	push	bp
	mov	bp, sp
	push	di
	les	ax, [bp+6]
	mov	word ptr outOfHandles, ax
	mov	word ptr outOfHandles+2, es
	push	ds
	mov	ax, offset DGROUP:handleTable
	push	ax
	mov	ax, TABLE_WORDS*2
	push	ax
	call	POOL_INIT
	call	memoryShort
	or	ax, ax
	jne	@@failed
	push	ds
	mov	ax, offset DGROUP:handleTable
	push	ax
	call	FIX_HEAP_NODE_LOW
	mov	firstFree, 2
	sub	ax, ax
	mov	di, ax
	mov	es, handleTable
	mov	cx, TABLE_WORDS
	dec	cx
	cld
@@next:
	inc	ax
	inc	ax
	stosw
	loop	@@next
	sub	ax, ax
	stosw
@@failed:
	pop	di
	pop	bp
	ret	4
initHandles	endp

; AX = a handle out of the chain, or NO_HANDLE
takeHandle	proc	far
	push	bp
	mov	bp, sp
	mov	ax, firstFree
	or	ax, ax
	je	@@none
	xchg	bx, ax
	mov	es, handleTable
	mov	ax, es:[bx]
	mov	firstFree, ax
	xchg	bx, ax
	HANDLE_OF_OFFSET
	jmp	short @@leave
@@none:
	mov	ax, word ptr outOfHandles
	or	ax, word ptr outOfHandles+2
	je	@@failed
	call	outOfHandles
@@failed:
	mov	ax, NO_HANDLE
@@leave:
	pop	bp
	ret
takeHandle	endp

; giveBackHandle(unsigned handle): into the chain again
giveBackHandle	proc	far
	push	bp
	mov	bp, sp
	mov	bx, [bp+6]
	sub	bx, FIRST_HANDLE
ifdef	BCX
	shr	bx, 1
	shr	bx, 1
else
	shl	bx, 1
endif
	mov	ax, firstFree
	mov	es, handleTable
	mov	es:[bx], ax
	mov	firstFree, bx
	pop	bp
	ret	2
giveBackHandle	endp

; unsigned allocHandle(unsigned size): NO_HANDLE when there is no memory. The handle is lost then
allocHandle	proc	far
	push	bp
	mov	bp, sp
	call	takeHandle
	cmp	ax, NO_HANDLE
	je	@@leave
	push	ax
	PUSH_WORD
	push	word ptr [bp+6]
	call	POOL_INIT
	call	memoryShort
	or	ax, ax
	pop	ax
	je	@@leave
	mov	ax, NO_HANDLE
@@leave:
	pop	bp
	ret	2
allocHandle	endp

; void freeHandle(unsigned handle)
freeHandle	proc	far
	push	bp
	mov	bp, sp
	mov	ax, [bp+6]
	push	ax			; for giveBackHandle
	PUSH_WORD
	call	FREE_HANDLE_BLOCK
	call	giveBackHandle
	pop	bp
	ret	2
freeHandle	endp

; int resizeHandle(unsigned handle, unsigned size): the heap's status, 0 is good
resizeHandle	proc	far
	push	bp
	mov	bp, sp
	push	word ptr [bp+8]
	call	far ptr handleAddress		; brings the block into memory
	mov	ax, [bp+8]
	PUSH_WORD
	push	word ptr [bp+6]
	call	RESIZE_POOL_BLOCK
	call	memoryShort
	pop	bp
	ret	4
resizeHandle	endp

; unsigned blockSize(unsigned handle)
blockSize	proc	far
	push	bp
	mov	bp, sp
	push	word ptr [bp+6]
	call	far ptr handleAddress
	mov	ax, [bp+6]
	PUSH_WORD
	call	heapBlockSize
	push	ax
	call	memoryShort		; the result is not looked at
	pop	ax
	pop	bp
	ret	2
blockSize	endp

; void unlockHandle(unsigned handle): from now on the heap may swap the block out
unlockHandle	proc	far
	push	bp
	mov	bp, sp
	mov	ax, [bp+6]
	PUSH_WORD
	call	HEAP_MODE_SET_BIT5
	pop	bp
	ret	2
unlockHandle	endp

; void allowSwap(unsigned handle): the same once more
allowSwap	proc	far
	push	bp
	mov	bp, sp
	mov	ax, [bp+6]
	PUSH_WORD
	call	HEAP_MODE_SET_BIT5
	pop	bp
	ret	2
allowSwap	endp

; void forbidSwap(unsigned handle)
forbidSwap	proc	far
	push	bp
	mov	bp, sp
	mov	ax, [bp+6]
	PUSH_WORD
	call	keepNodeInMemory
	pop	bp
	ret	2
forbidSwap	endp

; void far *blockAddress(void far *p): a handle in the segment becomes the segment where the block is now. A block
; that is swapped out comes back; the caller's code must stay in memory meanwhile, when it is in an overlay.
; [bp+4] is the segment of the caller, also when handleAddress or farAddress jumps here
blockAddress	proc	far
	push	bp
	mov	bp, sp
	push	si
	mov	ax, [bp+8]
	cmp	ax, FIRST_HANDLE
	jb	@@leave
	OFFSET_OF_WORD
	xchg	bx, ax
	mov	es, handleTable
	mov	ax, es:[bx]
	cmp	ax, SWAPPED_OUT
	ja	@@leave
	push	es
	push	bx
	push	es			; for HEAP_MODE_SET_BIT13
	push	bx
	mov	ax, [bp+4]
	call	OVR_SEGMENT_TO_STUB	; 0: the caller is resident
	push	ax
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
	pop	bx
	pop	es
	mov	ax, es:[bx]
@@leave:
	mov	dx, ax
	mov	ax, [bp+6]
	pop	si
	pop	bp
	ret	4
blockAddress	endp

; void far *handleAddress(unsigned handle): the same as blockAddress with the offset 0
handleAddress	proc	far
	push	bp
	mov	bp, sp
	mov	sp, bp
	pop	bp
	pop	ax			; where to return to
	pop	dx
	xor	cx, cx			; the offset, behind the handle
	push	cx
	push	dx
	push	ax
	jmp	blockAddress
handleAddress	endp

; void far *lockHandle(unsigned handle): the block stays at this address until unfixHandle
lockHandle	proc	far
	push	bp
	mov	bp, sp
	mov	ax, [bp+6]
	OFFSET_OF_WORD
	mov	es, handleTable
	push	ax
	push	es
	push	es
	push	ax
	call	FIX_HEAP_NODE_LOW
	pop	es
	pop	bx
	mov	dx, es:[bx]
	sub	ax, ax
	pop	bp
	ret	2
lockHandle	endp

; unsigned far *handleWord(unsigned handle): the word in the table, which functions of the heap take
handleWord	proc	far
	push	bp
	mov	bp, sp
	mov	ax, [bp+6]
	OFFSET_OF_WORD
	mov	dx, handleTable
	pop	bp
	ret	2
handleWord	endp

; unsigned handleOfWord(unsigned far *word): the other way
handleOfWord	proc	far
	push	bp
	mov	bp, sp
	mov	ax, [bp+6]
	HANDLE_OF_OFFSET
	pop	bp
	ret	4
handleOfWord	endp

; void unfixHandle(unsigned handle): the heap may move the block again
unfixHandle	proc	far
	push	bp
	mov	bp, sp
	mov	ax, [bp+6]
	PUSH_WORD
	call	unfixHeapNode
	pop	bp
	ret	2
unfixHandle	endp

; void far *farAddress(void far *p): where P is now. Its segment may be a handle, the stub of an overlay
; that holds data (between the resident code and DGROUP), or an ordinary segment
farAddress	proc	far
	push	bp
	mov	bp, sp
	mov	ax, [bp+6]
	mov	dx, [bp+8]
	cmp	dx, FIRST_HANDLE
	jb	@@noHandle
	mov	sp, bp
	pop	bp
	jmp	blockAddress
@@noHandle:
	cmp	dx, seg _OVRDATA_
	jbe	@@leave
	cmp	dx, DGROUP
	jae	@@data
	mov	sp, bp
	pop	bp
	jmp	OVR_ENSURE_IMAGE_LOADED
@@data:
	mov	ax, [bp+6]
	mov	dx, [bp+8]
@@leave:
	pop	bp
	ret	4
farAddress	endp

; unsigned farBlockSize(void far *p): the size of the block or overlay that P is in. For an ordinary segment 0
; or, below the overlays, the segment itself
farBlockSize	proc	far
	push	bp
	mov	bp, sp
	mov	ax, [bp+8]
	cmp	ax, FIRST_HANDLE
	jb	@@noHandle
	push	ax
	call	blockSize
	jmp	short @@leave
@@noHandle:
	cmp	ax, seg _OVRDATA_
	jbe	@@leave
	cmp	ax, DGROUP
	jae	@@data
	xor	dx, dx
	push	ax
	push	dx
	call	imageSize
	jmp	@@leave
@@data:
	xor	ax, ax
@@leave:
	pop	bp
	ret	4
farBlockSize	endp

HANDLES_TEXT	ends
	end
