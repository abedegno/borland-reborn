; MEMORY.ASM: memory blocks. A block is known by its handle, and HANDLE_ADDRESS makes that a far
; pointer; there are large blocks (ALLOC_BLOCK) and small ones (ALLOC_HANDLE), in segments that
; HEAP_INIT starts with and that are added as needed. When the segments run out, the assembly ends.
	.286p
	locals
	include	RECORDS.INC
	include	CONST.INC
	include	ERRNUM.INC
	public	ADDRESS_HANDLE, ALLOC_BLOCK, DOS_ALLOC_SEGMENT, ALLOC_HANDLE, DOS_FREE_SEGMENT
	public	DOS_LARGEST_BLOCK, DOS_RESIZE_SEGMENT, FAR_NULL_RETF, FREE_BLOCK, FREE_HANDLE
	public	FREE_HEAP_SEGMENTS, HANDLE_ADDRESS, HEAP_FREE_PARAS, HEAP_INIT, LARGEST_FREE_BLOCK
	public	SMALL_ADDRESS_HANDLE, SMALL_HANDLE_ADDRESS, XREF_POOL_FREE, XREF_POOL_RESET
	public	FREE_SEGMENT_LIST
SEG1	segment byte public 'CODE'
	extrn	RECLAIM_MEMORY:far, RETURN_CARRY_FAR:far
SEG1	ends
SEG2	segment word public 'CODE'
SEG2	ends
SEG3	segment byte public 'CODE'
SEG3	ends
	extrn	FATAL_ERROR_CODE:abs, FATAL_EXIT_SP:abs, HEAP_FREE_CHAIN:abs, HEAP_SEGMENTS:abs
	extrn	HEAP_SEGMENT_COUNT:abs, SMALL_HEAP_FREE_CHAIN:abs, SMALL_HEAP_SEGMENTS:abs
	extrn	SMALL_HEAP_SEGMENT_COUNT:abs, XREF_POOL_LEFT:abs, XREF_POOL_NEXT:abs
SEG2	segment word public 'CODE'
	assume	cs:SEG2
; HEAP_INIT: the heap started: HEAP_SEGMENTS and SMALL_HEAP_SEGMENTS cleared; a block of 0FFFh
; paragraphs as entry 1 of HEAP_SEGMENTS (one free block, handle 1000h), and one of 64 KB as entry 0
; of SMALL_HEAP_SEGMENTS (one free block at offset 8, small handle 1).
HEAP_INIT:	push	ds
	pop	es
	xor	ax, ax
	mov	di, HEAP_SEGMENTS
	mov	cx, 10h
	rep stosw
	mov	di, SMALL_HEAP_SEGMENTS
	mov	cx, 8
	rep stosw
	mov	ax, 0FFFh
	call	far ptr DOS_ALLOC_SEGMENT
	mov	word ptr ds:[HEAP_SEGMENTS], 0
	mov	word ptr ds:[HEAP_SEGMENTS+2], ax
	mov	word ptr ds:[HEAP_SEGMENT_COUNT], 2
	mov	word ptr ds:[HEAP_FREE_CHAIN], 1000h
	mov	es, ax
	mov	word ptr es:[FBLK_NEXT], 0
	mov	word ptr es:[FBLK_PARAS], 0FFFh
	mov	ax, 1000h
	call	far ptr DOS_ALLOC_SEGMENT
	mov	word ptr ds:[SMALL_HEAP_SEGMENTS], ax
	mov	es, ax
	mov	ax, 1
	mov	word ptr ds:[SMALL_HEAP_SEGMENT_COUNT], ax
	mov	word ptr ds:[SMALL_HEAP_FREE_CHAIN], ax
	mov	word ptr es:[8+HFREE_NEXT], 0
	mov	word ptr es:[8+HFREE_SIZE], 1FFFh
	retf
; FREE_HEAP_SEGMENTS: give back the heap's blocks (HEAP_SEGMENTS 1 up) and the small block heap's,
; each through DOS_FREE_SEGMENT.
FREE_HEAP_SEGMENTS:	mov	si, HEAP_SEGMENTS+2
	mov	cx, word ptr ds:[HEAP_SEGMENT_COUNT]
	dec	cx
	call	FREE_SEGMENT_LIST
	mov	si, SMALL_HEAP_SEGMENTS
	mov	cx, word ptr ds:[SMALL_HEAP_SEGMENT_COUNT]
	call	FREE_SEGMENT_LIST
; FAR_NULL_RETF: a lone far return, which TASM's main program calls where TASMX's calls
; FREE_HEAP_SEGMENTS.
FAR_NULL_RETF:	retf
; FREE_SEGMENT_LIST: the CX segments listed at SI given back (DOS_FREE_SEGMENT).
FREE_SEGMENT_LIST:	lodsw
	call	far ptr DOS_FREE_SEGMENT
	cld
	loop	FREE_SEGMENT_LIST
	ret
; HEAP_FREE_PARAS: AX = the heap's free paragraphs: 1000h for each entry of HEAP_SEGMENTS not yet
; allocated, and the free blocks of HEAP_FREE_CHAIN.
HEAP_FREE_PARAS:	mov	cx, 10h
	sub	cx, word ptr ds:[HEAP_SEGMENT_COUNT]
	shl	cx, 0Ch
	mov	ax, word ptr ds:[HEAP_FREE_CHAIN]
@@1:	and	ax, ax
	je	@@2
	call	far ptr HANDLE_ADDRESS
	add	cx, word ptr es:[bp+FBLK_PARAS]
	mov	ax, word ptr es:[bp+FBLK_NEXT]
	jmp	@@1
@@2:	mov	ax, cx
	retf
; DOS_ALLOC_SEGMENT: AX = a selector to AX paragraphs of new memory (INT 21h function 48h). When
; there is none, RETURN_CARRY_FAR is asked for memory (it never has any), then the fatal error 1
; ("Out of memory") back at FATAL_EXIT_SP.
DOS_ALLOC_SEGMENT:	push	bx
@@1:	push	ax
	mov	bx, ax
	mov	ax, FN_ALLOC*256
	int	21h
	cld
	jb	@@2
	pop	bx
	pop	bx
	retf
@@2:	push	cx
	push	dx
	push	es
	push	si
	push	di
	call	far ptr RETURN_CARRY_FAR
	pop	di
	pop	si
	pop	es
	pop	dx
	pop	cx
	pop	ax
	jae	@@1
	mov	byte ptr ds:[FATAL_ERROR_CODE], 1
	mov	sp, word ptr ds:[FATAL_EXIT_SP]
	retf
; DOS_FREE_SEGMENT: give back the memory at the selector AX (INT 21h function 49h); ES = AX.
DOS_FREE_SEGMENT:	mov	es, ax
	mov	ax, FN_FREE*256
	int	21h
	retf
; DOS_RESIZE_SEGMENT: the memory at the selector AX resized to CX paragraphs (INT 21h function 4Ah);
; ES = AX, carry when it fails.
DOS_RESIZE_SEGMENT:	push	bx
	push	ax
	mov	es, ax
	mov	bx, cx
	mov	ah, FN_SETBLOCK
	int	21h
	pop	ax
	pop	bx
	retf
; DOS_LARGEST_BLOCK: AX = the largest memory DOS can allocate, in paragraphs (INT 21h function 48h
; for 0FFFFh paragraphs).
DOS_LARGEST_BLOCK:	mov	ax, FN_ALLOC*256
	mov	bx, 0FFFFh
	int	21h
	cld
	mov	ax, bx
	retf
; LARGEST_FREE_BLOCK: AX = the largest heap block ALLOC_BLOCK can give, in paragraphs: 1000h while a
; HEAP_SEGMENTS entry is unused, else the largest free block's size.
LARGEST_FREE_BLOCK:	cmp	word ptr ds:[HEAP_SEGMENT_COUNT], 10h
	jne	@@4
	xor	cx, cx
	mov	ax, word ptr ds:[HEAP_FREE_CHAIN]
@@1:	and	ax, ax
	je	@@3
	call	far ptr HANDLE_ADDRESS
	mov	ax, word ptr es:[bp+FBLK_PARAS]
	cmp	cx, ax
	jae	@@2
	mov	cx, ax
@@2:	mov	ax, word ptr es:[bp+FBLK_NEXT]
	jmp	@@1
@@3:	mov	ax, cx
	retf
@@4:	mov	ax, 1000h
	retf
; ALLOC_BLOCK: a heap block, first fit on AX paragraphs (the least wanted): from the first block on
; [HEAP_FREE_CHAIN] of at least AX paragraphs it takes CX paragraphs (the size wanted) from its top,
; or only AX when that block is smaller than CX (the whole block when it is exactly AX or CX). It
; returns AX = the block's handle and CX = the paragraphs given. When none fits, a new
; 0FFFh-paragraph block is added (HEAP_SEGMENTS entries 1 to 15: 15 at most, HEAP_INIT's included)
; and the search repeated, then RECLAIM_MEMORY, then fatal error 1 (out of memory) back at
; [FATAL_EXIT_SP].
ALLOC_BLOCK:	push	bx
	push	dx
	push	si
	push	bp
	push	es
	push	ds
@@1:	mov	bx, HEAP_FREE_CHAIN
@@2:	mov	dx, word ptr [bx]
	and	dx, dx
	je	@@3
	mov	si, dx
	rol	si, 4
	mov	bp, si
	and	bp, -10h
	and	si, 0Fh
	shl	si, 1
	mov	si, word ptr ss:[si+HEAP_SEGMENTS]
	mov	es, si
	cmp	word ptr es:[bp+FBLK_PARAS], ax
	je	@@5
	jae	@@7
	mov	ds, si
	mov	bx, bp
	jmp	@@2
@@3:	mov	si, word ptr ss:[HEAP_SEGMENT_COUNT]
	cmp	si, 10h
	je	@@4
	mov	dx, ds
	pop	ds
	push	ax
	mov	ax, 0FFFh
	call	far ptr DOS_ALLOC_SEGMENT
	push	es
	mov	es, ax
	mov	word ptr es:[FBLK_NEXT], 0
	mov	word ptr es:[FBLK_PARAS], 0FFFh
	mov	es, dx
	mov	word ptr es:[bx], si
	ror	word ptr es:[bx], 4
	pop	es
	shl	si, 1
	mov	word ptr [si+HEAP_SEGMENTS], ax
	inc	word ptr ds:[HEAP_SEGMENT_COUNT]
	pop	ax
	push	ds
	jmp	@@1
@@4:	pop	ds
	push	ds
	call	far ptr RECLAIM_MEMORY
	jae	@@1
	mov	sp, word ptr ds:[FATAL_EXIT_SP]
	mov	byte ptr ds:[FATAL_ERROR_CODE], 1
	stc
	retf
@@5:	mov	cx, ax
@@6:	mov	ax, word ptr es:[bp+FBLK_NEXT]
	mov	word ptr [bx], ax
	mov	ax, dx
	jmp	short @@9
@@7:	cmp	word ptr es:[bp+FBLK_PARAS], cx
	je	@@6
	jae	@@8
	mov	cx, ax
@@8:	sub	word ptr es:[bp+FBLK_PARAS], cx
	mov	ax, dx
	add	ax, word ptr es:[bp+FBLK_PARAS]
@@9:	pop	ds
	pop	es
	pop	bp
	pop	si
	pop	dx
	pop	bx
	retf
; FREE_BLOCK: the heap block of handle AX, DX paragraphs, put back on [HEAP_FREE_CHAIN] in handle
; order, joined to the free blocks either side of it in the same selector's block.
FREE_BLOCK:	pusha
	push	es
	push	ds
	add	dx, ax
	mov	bx, HEAP_FREE_CHAIN
@@1:	mov	cx, word ptr [bx]
@@2:	mov	di, cx
	jcxz	@@5
	mov	si, cx
	rol	si, 4
	mov	bp, si
	and	bp, -10h
	and	si, 0Fh
	shl	si, 1
	mov	si, word ptr ss:[si+HEAP_SEGMENTS]
	mov	es, si
	cmp	dx, cx
	jb	@@5
	je	@@4
	add	cx, word ptr es:[bp+FBLK_PARAS]
	cmp	cx, ax
	je	@@3
	mov	cx, es
	mov	ds, cx
	mov	bx, bp
	jmp	@@1
@@3:	xor	ch, ah
	and	ch, 0F0h
	jne	@@5
	mov	ax, di
	mov	cx, word ptr es:[bp+FBLK_NEXT]
	mov	word ptr [bx], cx
	jmp	@@2
@@4:	xor	ch, dh
	and	ch, 0F0h
	jne	@@5
	add	dx, word ptr es:[bp+FBLK_PARAS]
	mov	cx, word ptr es:[bp+FBLK_NEXT]
	mov	word ptr [bx], cx
	jmp	@@2
@@5:	mov	word ptr [bx], ax
	sub	dx, ax
	mov	si, ax
	rol	si, 4
	mov	bp, si
	and	bp, -10h
	and	si, 0Fh
	shl	si, 1
	mov	si, word ptr ss:[si+HEAP_SEGMENTS]
	mov	es, si
	mov	word ptr es:[bp+FBLK_PARAS], dx
	mov	word ptr es:[bp+FBLK_NEXT], di
	pop	ds
	pop	es
	popa
	retf
; HANDLE_ADDRESS: ES:BP = the address of the handle AX: the handle rotated left 4, its low 4 bits
; pick the selector from HEAP_SEGMENTS, the rest is the offset (the handle's low 12 bits times 16).
HANDLE_ADDRESS:	push	bx
	mov	bx, ax
	rol	bx, 4
	mov	bp, bx
	and	bp, -10h
	and	bx, 0Fh
	shl	bx, 1
	mov	es, word ptr ss:[bx+HEAP_SEGMENTS]
	pop	bx
	retf
; ADDRESS_HANDLE: AX = the handle of the address ES:BP (BP a paragraph boundary): ES:BP's place in
; HEAP_SEGMENTS in the top 4 bits, BP / 16 in the low 12.
ADDRESS_HANDLE:	push	bx
	push	cx
	xor	cx, cx
	mov	bx, HEAP_SEGMENTS
	mov	ax, es
@@1:	cmp	ax, word ptr ss:[bx]
	je	@@2
	add	bx, 2
	inc	cx
	jmp	@@1
@@2:	mov	ax, cx
	or	ax, bp
	ror	ax, 4
	pop	cx
	pop	bx
	retf
; ALLOC_HANDLE: AX = the small handle of a new block of AX bytes (rounded up to 8), ES:DI its
; address: from the end of the first free block that is big enough. When none is, another 64 KB
; segment is allocated, 8 at most; then the fatal error 2.
ALLOC_HANDLE:	push	bx
	push	cx
	push	dx
	push	si
	push	ds
	add	ax, 7
	shr	ax, 3
@@1:	mov	bx, SMALL_HEAP_FREE_CHAIN
@@2:	mov	dx, word ptr [bx]
	and	dx, dx
	je	@@3
	mov	si, dx
	rol	si, 3
	mov	di, si
	and	di, -8
	and	si, 7
	shl	si, 1
	mov	si, word ptr ss:[si+SMALL_HEAP_SEGMENTS]
	mov	es, si
	cmp	word ptr es:[di+HFREE_SIZE], ax
	je	@@5
	jae	@@6
	mov	ds, si
	mov	bx, di
	jmp	@@2
@@3:	mov	si, word ptr ss:[SMALL_HEAP_SEGMENT_COUNT]
	cmp	si, 8
	je	@@4
	mov	dx, ds
	pop	ds
	push	ax
	mov	ax, 1000h
	call	far ptr DOS_ALLOC_SEGMENT
	push	es
	mov	es, ax
	mov	word ptr es:[HFREE_NEXT], 0
	mov	word ptr es:[HFREE_SIZE], 1FFFh
	mov	es, dx
	mov	word ptr es:[bx], si
	ror	word ptr es:[bx], 3
	pop	es
	shl	si, 1
	mov	word ptr [si+SMALL_HEAP_SEGMENTS], ax
	inc	word ptr ds:[SMALL_HEAP_SEGMENT_COUNT]
	pop	ax
	push	ds
	jmp	@@1
@@4:	push	ss
	pop	ds
	mov	sp, word ptr ds:[FATAL_EXIT_SP]
	mov	byte ptr ds:[FATAL_ERROR_CODE], 2
	stc
	retf
@@5:	mov	cx, ax
	mov	ax, word ptr es:[di+HFREE_NEXT]
	mov	word ptr [bx], ax
	mov	ax, dx
	jmp	short @@7
@@6:	sub	word ptr es:[di+HFREE_SIZE], ax
	mov	ax, dx
	add	ax, word ptr es:[di+HFREE_SIZE]
	mov	si, ax
	rol	si, 3
	mov	di, si
	and	di, -8
	and	si, 7
	shl	si, 1
	mov	si, word ptr ss:[si+SMALL_HEAP_SEGMENTS]
	mov	es, si
@@7:	pop	ds
	pop	si
	pop	dx
	pop	cx
	pop	bx
	retf
; FREE_HANDLE: the DX bytes of the small handle AX given back to SMALL_HEAP_FREE_CHAIN, which is in
; the order of the handles, and joined to the free blocks before and after it in the same segment.
FREE_HANDLE:	push	ax
	push	bx
	push	cx
	push	dx
	push	si
	push	di
	push	bp
	push	es
	push	ds
	add	dx, 7
	shr	dx, 3
	add	dx, ax
	mov	bx, SMALL_HEAP_FREE_CHAIN
@@1:	mov	cx, word ptr [bx]
@@2:	mov	di, cx
	jcxz	@@5
	mov	si, cx
	rol	si, 3
	mov	bp, si
	and	bp, -8
	and	si, 7
	shl	si, 1
	mov	si, word ptr ss:[si+SMALL_HEAP_SEGMENTS]
	mov	es, si
	cmp	dx, cx
	jb	@@5
	je	@@4
	add	cx, word ptr es:[bp+HFREE_SIZE]
	cmp	cx, ax
	je	@@3
	mov	cx, es
	mov	ds, cx
	mov	bx, bp
	jmp	@@1
@@3:	xor	ch, ah
	and	ch, 0E0h
	jne	@@5
	mov	ax, di
	mov	cx, word ptr es:[bp+HFREE_NEXT]
	mov	word ptr [bx], cx
	jmp	@@2
@@4:	xor	ch, dh
	and	ch, 0E0h
	jne	@@5
	add	dx, word ptr es:[bp+HFREE_SIZE]
	mov	cx, word ptr es:[bp+HFREE_NEXT]
	mov	word ptr [bx], cx
	jmp	@@2
@@5:	mov	word ptr [bx], ax
	sub	dx, ax
	mov	si, ax
	rol	si, 3
	mov	bp, si
	and	bp, -8
	and	si, 7
	shl	si, 1
	mov	si, word ptr ss:[si+SMALL_HEAP_SEGMENTS]
	mov	es, si
	mov	word ptr es:[bp+HFREE_SIZE], dx
	mov	word ptr es:[bp+HFREE_NEXT], di
	pop	ds
	pop	es
	pop	bp
	pop	di
	pop	si
	pop	dx
	pop	cx
	pop	bx
	pop	ax
	retf
; SMALL_HANDLE_ADDRESS: ES:DI = the address of the small handle AX: rotated left 3, its low 3 bits
; pick the selector from SMALL_HEAP_SEGMENTS, the rest is the offset (a multiple of 8).
SMALL_HANDLE_ADDRESS:	push	bx
	mov	bx, ax
	rol	bx, 3
	mov	di, bx
	and	di, -8
	and	bx, 7
	shl	bx, 1
	mov	es, word ptr [bx+SMALL_HEAP_SEGMENTS]
	pop	bx
	retf
; SMALL_ADDRESS_HANDLE: AX = the small handle of the address ES:DI, the reverse of
; SMALL_HANDLE_ADDRESS.
SMALL_ADDRESS_HANDLE:	push	bx
	push	cx
	xor	cx, cx
	mov	bx, SMALL_HEAP_SEGMENTS
	mov	ax, es
@@1:	cmp	ax, word ptr [bx]
	je	@@2
	add	bx, 2
	inc	cx
	jmp	@@1
@@2:	mov	ax, cx
	or	ax, di
	ror	ax, 3
	pop	cx
	pop	bx
	retf
	retf
; XREF_POOL_RESET, XREF_POOL_FREE: the cross-reference entry pool forgotten (XREF_POOL_LEFT 0,
; before a pass), or its unused part given back (FREE_BLOCK; carry when there is none).
XREF_POOL_RESET:	mov	word ptr ds:[XREF_POOL_LEFT], 0
	retf
XREF_POOL_FREE:	mov	dx, word ptr ds:[XREF_POOL_LEFT]
	and	dx, dx
	je	@@1
	mov	word ptr ds:[XREF_POOL_LEFT], 0
	mov	ax, word ptr ds:[XREF_POOL_NEXT]
	call	far ptr FREE_BLOCK
	clc
	retf
@@1:	stc
	retf
SEG2	ends
	end
