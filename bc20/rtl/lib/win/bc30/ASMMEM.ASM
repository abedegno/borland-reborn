; opts: /T
; library: CWIN
; ASMMEM.ASM: the far heap. Windows has at most 8192 global blocks for all programs together, so small blocks are cut
; out of pools: global blocks of 4 KB, or as much as the first block in it needs. A block of 4 KB or more gets a global
; block of its own, and so does every block while __WinAllocFlag asks for one that is cleared or shared. Such a block has
; offset 0, and one in a pool has not: this is how they are told apart.
	LOCALS

	EXTRN	GET_TEMP_BLOCK:FAR, RLS_TEMP_BLOCK:FAR, SIZ_TEMP_BLOCK:FAR	; WINMEM.ASM
	EXTRN	_GetSubAllocClientData:FAR					; SUBALLOC.CPP
	EXTRN	__WinAllocFlag:WORD

Heap		STRUC			; SUBALLOC.CPP's heapState
firstPool	dd	?
poolCount	dw	?
Heap		ENDS

Pool		STRUC			; the head of a pool
next		dd	?		; the pools are in a list, the newest first
previous	dd	?
poolSize	dw	?
firstFree	dw	?		; its free blocks are in a list, by address
freeBytes	dw	?
Pool		ENDS

Block		STRUC			; the head of a block in a pool
blockSize	dw	?		; with this head; 1 more while the block is free
link		dw	?		; free: the next free block's offset, or 0; in use: the pool's offset
Block		ENDS

BLOCK_HEAD	EQU	size Block
POOL_SIZE	EQU	1000h
POOL_USED	EQU	10h		; what a pool has beside its free bytes: its head and the 0 at its end
LARGEST		EQU	POOL_SIZE - POOL_USED	; the largest block that goes into a pool of the usual size

MEM_TEXT	SEGMENT	PARA PUBLIC 'CODE'
MEM_TEXT	ENDS
_DATA	SEGMENT	PARA PUBLIC 'DATA'
_DATA	ENDS
_BSS	SEGMENT	PARA PUBLIC 'BSS'
_BSS	ENDS
DGROUP	GROUP	_DATA, _BSS

MEM_TEXT	SEGMENT
	ASSUME	CS:MEM_TEXT, DS:DGROUP
	PUBLIC	INITMEM, STOPMEM, _GETMEM, _SIZMEM, _RLSMEM

; ES:DI = the program's Heap; DX and AX are kept
getHeap	PROC	NEAR
	push	dx
	push	ax
	call	_GetSubAllocClientData
	mov	es, dx
	mov	di, ax
	pop	ax
	pop	dx
	ret
getHeap	ENDP

; begins with an empty heap
INITMEM	PROC	FAR
	push	es
	push	di
	call	getHeap
	xor	ax, ax
	mov	word ptr es:[di.firstPool], ax
	mov	word ptr es:[di.firstPool+2], ax
	mov	es:[di.poolCount], ax
	pop	di
	pop	es
	ret
INITMEM	ENDP

; frees all pools
STOPMEM	PROC	FAR
heapPtr	EQU	dword ptr [bp-4]
	inc	bp
	push	bp
	mov	bp, sp
	sub	sp, 4
	push	si
	push	di
	push	es
	push	di
	call	getHeap
	mov	word ptr heapPtr+2, es
	mov	word ptr heapPtr, di
	les	di, es:[di.firstPool]
	jmp	short @@check
@@free:	push	word ptr es:[di.next]
	push	word ptr es:[di.next+2]
	call	RLS_TEMP_BLOCK
	pop	es
	pop	di
@@check: mov	ax, es
	or	ax, di
	jnz	@@free
	les	di, heapPtr
	mov	word ptr es:[di.firstPool], ax
	mov	word ptr es:[di.firstPool+2], ax
	mov	es:[di.poolCount], ax
	pop	di				; bug: ES and DI were pushed after them, so SI becomes ES
	pop	si
	mov	sp, bp
	pop	bp
	dec	bp
	ret
STOPMEM	ENDP

; ES:DI = DX:AX = a new block of DX:AX bytes, or 0
_GETMEM	PROC	FAR
need	EQU	word ptr [bp-2]			; the size with its head, a multiple of 4
heapPtr	EQU	dword ptr [bp-8]
bytesHigh EQU	word ptr [bp-0Ah]
bytesLow EQU	word ptr [bp-0Ch]
	inc	bp
	push	bp
	mov	bp, sp
	sub	sp, 0Ch
	mov	bytesHigh, dx
	mov	bytesLow, ax
	cmp	__WinAllocFlag, 0
	jne	@@alone
	add	ax, BLOCK_HEAD+3
	adc	dx, 0
	and	al, 0FCh
	cmp	dx, 0
	jne	@@alone
	mov	need, ax
	call	getHeap
	mov	word ptr heapPtr+2, es
	mov	word ptr heapPtr, di
	mov	ax, es
	or	ax, di
	jz	@@alone
	mov	ax, need
@@search: les	di, heapPtr
	les	di, es:[di.firstPool]
	jmp	short @@check
@@alone: jmp	@@own
@@found: jmp	@@return
@@pool:	cmp	es:[di.freeBytes], ax
	jb	@@next
	call	takeBlock
	jc	@@found
@@next:	les	di, es:[di.next]
@@check: mov	dx, es
	or	dx, di
	jnz	@@pool

	mov	ax, need			; no pool has room: a new one
	cmp	ax, LARGEST
	ja	@@big
	mov	ax, POOL_SIZE
@@make:	push	ax
	xor	dx, dx
	call	GET_TEMP_BLOCK
	mov	es, dx
	mov	di, ax
	pop	bx
	mov	ax, es
	or	ax, di
	jz	@@fail
	push	ds
	lds	si, heapPtr			; put it at the front of the list
	lds	si, [si.firstPool]
	mov	word ptr es:[di.next], si
	mov	word ptr es:[di.next+2], ds
	mov	ax, ds
	or	ax, si
	jz	@@first
	mov	word ptr [si.previous], di
	mov	word ptr [si.previous+2], es
@@first: lds	si, heapPtr
	inc	[si.poolCount]
	mov	word ptr [si.firstPool], di
	mov	word ptr [si.firstPool+2], es
	pop	ds
	xor	ax, ax
	mov	word ptr es:[di.previous], ax
	mov	word ptr es:[di.previous+2], ax
	mov	es:[bx+di-2], ax		; a size of 0 ends the pool
	mov	es:[di.poolSize], bx
	sub	bx, POOL_USED
	mov	es:[di.freeBytes], bx
	lea	si, [di+size Pool]		; the rest is one free block
	mov	es:[di.firstFree], si
	inc	bx
	mov	es:[si.blockSize], bx
	mov	es:[si.link], ax
	mov	ax, need
	jmp	@@search
@@big:	xor	dx, dx
	add	ax, POOL_USED+0FFh
	adc	dx, 0
	cmp	dx, 0
	jne	@@own
	xor	al, al
	jmp	short @@make
@@fail:	jmp	short @@result

@@own:	mov	dx, bytesHigh
	mov	ax, bytesLow
	call	GET_TEMP_BLOCK
	or	ax, ax
	jnz	@@odd
@@result: mov	es, dx
	mov	di, ax
@@return: mov	sp, bp
	pop	bp
	dec	bp
	ret
@@odd:	call	RLS_TEMP_BLOCK			; not at offset 0: it could not be told from one in a pool
	xor	dx, dx				; bug: ES:DI is not set to the block yet, so another may be freed
	xor	ax, ax
	jmp	short @@result
_GETMEM	ENDP

; looks for AX bytes in the pool ES:DI: carry set and ES:DI = the block, or carry clear. Free blocks that follow each
; other are joined on the way.
takeBlock	PROC	NEAR
	mov	bx, es:[di.firstFree]
	lea	dx, [di.firstFree]		; DX: where the offset of the block BX is
@@try:	mov	si, es:[bx.blockSize]
	dec	si
	cmp	ax, si
	jbe	@@take
	mov	cx, es:[bx+si.blockSize]
	test	cl, 1
	jz	@@next
	dec	cx				; the block behind it is free, too
	add	es:[bx.blockSize], cx
	mov	cx, es:[bx+si.link]
	mov	es:[bx.link], cx
	jmp	short @@try
@@next:	lea	dx, [bx.link]
	mov	bx, es:[bx.link]
	or	bx, bx
	jnz	@@try
	ret
@@take:	sub	es:[di.freeBytes], ax
	mov	cx, es:[bx.blockSize]
	dec	cx
	sub	cx, ax
	jz	@@whole
	mov	dx, di				; use its end
	mov	di, bx
	add	di, cx
	mov	es:[di.blockSize], ax
	mov	es:[di.link], dx
	inc	cx
	mov	es:[bx.blockSize], cx
	add	di, BLOCK_HEAD
	stc
	ret
@@whole: dec	es:[bx.blockSize]		; no longer free
	mov	cx, es:[bx.link]
	mov	es:[bx.link], di
	mov	di, dx
	mov	es:[di], cx
	lea	di, [bx+BLOCK_HEAD]
	stc
	ret
takeBlock	ENDP

; DX:AX = the size of the block ES:DI
_SIZMEM	PROC	FAR
	or	di, di
	jz	@@own
	sub	di, BLOCK_HEAD
	xor	dx, dx
	mov	ax, es:[di.blockSize]
	sub	ax, BLOCK_HEAD
	ret
@@own:	call	SIZ_TEMP_BLOCK
	ret
_SIZMEM	ENDP

; frees the block ES:DI
_RLSMEM	PROC	FAR
heapPtr	EQU	dword ptr [bp-4]
	inc	bp
	push	bp
	mov	bp, sp
	sub	sp, 4
	or	di, di
	jz	@@alone
	push	es
	push	di
	call	getHeap
	mov	word ptr heapPtr+2, es
	mov	word ptr heapPtr, di
	pop	di
	pop	es
	sub	di, BLOCK_HEAD
	mov	bx, es:[di.link]		; BX: its pool
	mov	ax, es:[di.blockSize]
	add	es:[bx.freeBytes], ax
	mov	ax, es:[bx.poolSize]
	sub	ax, POOL_USED
	cmp	ax, es:[bx.freeBytes]
	je	@@empty
@@keep:	inc	es:[di.blockSize]		; free: put it in the list, by address
	lea	dx, [bx.firstFree]
	mov	si, es:[bx.firstFree]
	jmp	short @@check
@@alone: jmp	short @@own
@@look:	cmp	si, di
	ja	@@insert
	lea	dx, [si.link]
	mov	si, es:[si.link]
@@check: or	si, si
	jnz	@@look
@@insert: mov	es:[di.link], si
	mov	si, dx
	mov	es:[si], di
	jmp	short @@return

@@empty: push	es				; nothing in the pool is in use: free it, if it is not the only one
	push	di
	les	di, heapPtr
	cmp	es:[di.poolCount], 1
	pop	di
	pop	es
	jbe	@@keep
	push	ds
	lds	si, es:[bx.next]
	mov	ax, ds
	mov	di, word ptr es:[bx.previous]
	mov	dx, word ptr es:[bx.previous+2]
	or	ax, si
	jz	@@last
	mov	word ptr [si.previous], di
	mov	word ptr [si.previous+2], dx
@@last:	mov	cx, ds
	mov	ds, dx
	or	dx, di
	jz	@@front
	mov	word ptr [di.next], si
	mov	word ptr [di.next+2], cx
	pop	ds
@@release: mov	di, bx
	call	RLS_TEMP_BLOCK
	push	es
	push	di
	les	di, heapPtr
	dec	es:[di.poolCount]
	pop	di
	pop	es
	jmp	short @@return
@@front: pop	ds
	push	es
	push	di
	les	di, heapPtr
	mov	word ptr es:[di.firstPool], si
	mov	word ptr es:[di.firstPool+2], cx
	pop	di
	pop	es
	pop	si				; bug: nothing was pushed for this. What is pushed next goes over heapPtr,
						; so poolCount stays as it is. The word that is counted down in its
						; place is in DGROUP, at the released pool's segment + 4
	jmp	short @@release
	jmp	short @@return			; match: never reached
@@own:	call	RLS_TEMP_BLOCK
@@return: mov	sp, bp
	pop	bp
	dec	bp
	ret
_RLSMEM	ENDP
MEM_TEXT	ENDS
	END
