; segment: 20 at 0000
; in BCC: 48 at 1320
; in the IDE: 147 at 17D0
; opts: /ml
; HEAPLIST.ASM: the small blocks of HEAP_ALLOC.  They are cut from chunks of 1 KB, or more for a large block, which come from
; GET_HEAP_CHUNK; the chunks are a list in both directions, the newest one first.
; A block has a header of 4 bytes, and its size without the header is a multiple of 4:
;	used	the size; the offset of the chunk
;	free	the size + 1, so that it is odd; the offset of the next free block, 0 in the last one
; The free blocks are in the order of their addresses.  Those that lie side by side are joined when a block is looked for.  The
; word after the last block is 0, as if a used block were there.
		.286

CHUNK		struc
next		dd	?
previous	dd	?
chunk_size	dw	?
first_free	dw	?		; the offset of the first free block
free_bytes	dw	?		; in all free blocks
CHUNK		ends
FIRST_BLOCK	equ	size CHUNK	; the offset of the first block in a chunk
HEADER		equ	4
CHUNK_BYTES	equ	400h
CHUNK_COST	equ	10h		; of a chunk: the record above and the word at the end

; the header
block_size	equ	0
block_link	equ	2

DGROUP		group	_DATA, _BSS
_DATA		segment	para public 'DATA'	; empty, but what follows begins at a paragraph
_DATA		ends
_BSS		segment	para public 'BSS'
CHUNKS		dd	?			; the first chunk
CHUNK_COUNT	dw	?
_BSS		ends

		extrn	GET_HEAP_CHUNK:far, FREE_HEAP_CHUNK:far

HEAPLIST_TEXT	segment	para public 'LATE_CODE'
		assume	cs:HEAPLIST_TEXT, ds:DGROUP

		public	HEAP_LIST_INIT
HEAP_LIST_INIT	proc	far
		xor	ax, ax
		mov	word ptr CHUNKS, ax
		mov	word ptr CHUNKS+2, ax
		mov	CHUNK_COUNT, ax
		ret
HEAP_LIST_INIT	endp

; gives all the chunks back
		public	HEAP_LIST_FREE
HEAP_LIST_FREE	proc	far
		push	si
		push	di
		les	di, CHUNKS
		jmp	short test_chunk
free_chunk:	push	word ptr es:[di]	; next, its halves the other way round
		push	word ptr es:[di+2]
		call	FREE_HEAP_CHUNK		; the chunk at ES:DI
		pop	es
		pop	di
test_chunk:	mov	ax, es
		or	ax, di
		jne	free_chunk
		mov	word ptr CHUNKS, ax
		mov	word ptr CHUNKS+2, ax
		mov	CHUNK_COUNT, ax
		pop	di
		pop	si
		ret
HEAP_LIST_FREE	endp

; AX: the size.  Returns the block in ES:DI; changes all registers but BP
		public	HEAP_LIST_ALLOC
HEAP_LIST_ALLOC	proc	far
		push	bp
		mov	bp, sp
		sub	sp, 4
		add	ax, 7			; the header, and up to a multiple of 4
		and	al, 0FCh
		mov	[bp-2], ax
search:		les	di, CHUNKS
		jmp	short look

found:		add	sp, 4
		pop	bp
		ret

try_chunk:	cmp	es:[di].free_bytes, ax
		jb	next_chunk
		call	ALLOC_IN_CHUNK
		jc	found
next_chunk:	les	di, es:[di].next
look:		mov	dx, es
		or	dx, di
		jne	try_chunk

		; no chunk has room: make a new one
		mov	ax, [bp-2]
		cmp	ax, CHUNK_BYTES-CHUNK_COST
		ja	large
		mov	ax, CHUNK_BYTES
new_chunk:	push	ax			; the size
		call	GET_HEAP_CHUNK
		mov	es, dx
		mov	di, ax
		pop	bx
		push	ds
		lds	si, CHUNKS
		mov	word ptr es:[di].next, si
		mov	word ptr es:[di].next+2, ds
		mov	ax, ds
		or	ax, si
		je	only_chunk
		mov	word ptr [si].previous, di
		mov	word ptr [si].previous+2, es
only_chunk:	pop	ds
		inc	CHUNK_COUNT
		mov	word ptr CHUNKS, di
		mov	word ptr CHUNKS+2, es
		xor	ax, ax
		mov	word ptr es:[di].previous, ax
		mov	word ptr es:[di].previous+2, ax
		mov	es:[bx+di-2], ax
		mov	es:[di].chunk_size, bx
		sub	bx, CHUNK_COST
		mov	es:[di].free_bytes, bx
		lea	si, [di+FIRST_BLOCK]
		mov	es:[di].first_free, si
		inc	bx			; one free block
		mov	es:[si+block_size], bx
		mov	es:[si+block_link], ax
		mov	ax, [bp-2]
		jmp	search

large:		add	ax, CHUNK_COST+0FFh	; up to a multiple of 100h
		xor	al, al
		jmp	short new_chunk
HEAP_LIST_ALLOC	endp

; AX: the size with the header.  ES:DI is the chunk; returns the block in ES:DI and sets the carry flag, or does not.  Takes the
; end of a block that is larger.
ALLOC_IN_CHUNK	proc	near
		mov	bx, es:[di].first_free
		lea	dx, [di].first_free	; where the offset of the block BX stands
try_block:	mov	si, es:[bx+block_size]
		dec	si
		cmp	ax, si
		jbe	take
		mov	cx, es:[bx+si]		; the block after it
		test	cl, 1
		je	next_block
		dec	cx			; is free, too: join them
		add	es:[bx+block_size], cx
		mov	cx, es:[bx+si+block_link]
		mov	es:[bx+block_link], cx
		jmp	short try_block
next_block:	lea	dx, [bx+block_link]
		mov	bx, es:[bx+block_link]
		or	bx, bx
		jne	try_block
		ret				; OR has cleared the carry flag

take:		sub	es:[di].free_bytes, ax
		mov	cx, es:[bx+block_size]
		dec	cx
		sub	cx, ax
		je	take_all
		mov	dx, di
		mov	di, bx
		add	di, cx
		mov	es:[di+block_size], ax
		mov	es:[di+block_link], dx
		inc	cx
		mov	es:[bx+block_size], cx
		add	di, HEADER
		stc
		ret

take_all:	dec	word ptr es:[bx+block_size]	; no longer free
		mov	cx, es:[bx+block_link]
		mov	es:[bx+block_link], di
		mov	di, dx
		mov	es:[di], cx
		lea	di, [bx+HEADER]
		stc
		ret
ALLOC_IN_CHUNK	endp

; ES:DI: the block
		public	HEAP_LIST_DISPOSE
HEAP_LIST_DISPOSE proc	far
		sub	di, HEADER
		mov	bx, es:[di+block_link]
		mov	ax, es:[di+block_size]
		add	es:[bx].free_bytes, ax
		mov	ax, es:[bx].chunk_size
		sub	ax, CHUNK_COST
		cmp	ax, es:[bx].free_bytes
		je	all_free
put_back:	inc	word ptr es:[di+block_size]	; free
		lea	dx, [bx].first_free	; find its place in the list
		mov	si, es:[bx].first_free
		jmp	short test_end
compare:	cmp	si, di
		ja	insert
		lea	dx, [si+block_link]
		mov	si, es:[si+block_link]
test_end:	or	si, si
		jne	compare
insert:		mov	es:[di+block_link], si
		mov	si, dx
		mov	es:[si], di
		ret

all_free:	cmp	CHUNK_COUNT, 1		; the last chunk stays
		jbe	put_back
		push	ds
		lds	si, es:[bx].next
		mov	ax, ds
		mov	di, word ptr es:[bx].previous
		mov	dx, word ptr es:[bx].previous+2
		or	ax, si
		je	no_next
		mov	word ptr [si].previous, di
		mov	word ptr [si].previous+2, dx
no_next:	mov	cx, ds
		mov	ds, dx
		or	dx, di
		je	was_first
		mov	word ptr [di].next, si
		mov	word ptr [di].next+2, cx
		pop	ds
give_back:	mov	di, bx
		call	FREE_HEAP_CHUNK
		dec	CHUNK_COUNT
		ret
was_first:	pop	ds
		mov	word ptr CHUNKS, si
		mov	word ptr CHUNKS+2, cx
		jmp	short give_back
		ret				; never reached
HEAP_LIST_DISPOSE endp
HEAPLIST_TEXT	ends
		end
