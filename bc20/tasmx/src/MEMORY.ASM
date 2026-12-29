; MEMORY.ASM: memory blocks. A block is known by its handle, and HANDLE_ADDRESS makes that a far
; pointer; there are large blocks (ALLOC_BLOCK) and small ones (ALLOC_HANDLE), in segments that
; HEAP_INIT starts with and that are added as needed.
	.286p
	locals
	include	RECORDS.INC
	include	CONST.INC
	include	ERRNUM.INC
; what this module gives the others
	public	HEAP_INIT, FREE_HEAP_SEGMENTS, HEAP_FREE_SPACE, DOS_ALLOC_SEGMENT, DOS_FREE_SEGMENT
	public	DOS_RESIZE_SEGMENT, DOS_LARGEST_BLOCK, LARGEST_FREE_BLOCK, ALLOC_BLOCK, FREE_BLOCK
	public	HANDLE_ADDRESS, ADDRESS_HANDLE, ALLOC_HANDLE, FREE_HANDLE, SMALL_HANDLE_ADDRESS
	public	SMALL_ADDRESS_HANDLE, XREF_POOL_FORGET, XREF_POOL_FREE
; routines of the other modules
	extrn	RECLAIM_MEMORY:near, RETURN_CARRY_FAR:near
; the variables and tables of DATA.ASM this module uses
	extrn	FATAL_ERROR_CODE:abs, FATAL_EXIT_SP:abs, HEAP_FREE_CHAIN:abs, HEAP_SEGMENTS:abs
	extrn	HEAP_SEGMENT_COUNT:abs, SMALL_HEAP_FREE_CHAIN:abs, SMALL_HEAP_SEGMENTS:abs
	extrn	SMALL_HEAP_SEGMENT_COUNT:abs, XREF_POOL_LEFT:abs, XREF_POOL_NEXT:abs
SEG2	segment byte public 'CODE'
	assume	cs:SEG2
; HEAP_INIT: the heap started: HEAP_SEGMENTS and SMALL_HEAP_SEGMENTS cleared; a 0FFFh-paragraph
; block as HEAP_SEGMENTS entry 1 (one free block, handle 1000h) and a 64K block as small entry 0
; (one free block at offset 4, small handle 1).
HEAP_INIT:	push	ds
	pop	es
	xor	ax, ax
	mov	di, HEAP_SEGMENTS
	mov	cx, 10h
	rep stosw
	mov	di, SMALL_HEAP_SEGMENTS
	mov	cx, 4
	rep stosw
	mov	ax, 0FFFh
	push	cs
	call	DOS_ALLOC_SEGMENT
	mov	word ptr ds:[HEAP_SEGMENTS], 0
	mov	word ptr ds:[HEAP_SEGMENTS+2], ax
	mov	word ptr ds:[HEAP_SEGMENT_COUNT], 2
	mov	word ptr ds:[HEAP_FREE_CHAIN], 1000h
	mov	es, ax
	mov	word ptr es:[0], 0
	mov	word ptr es:[2], 0FFFh
	mov	ax, 1000h
	push	cs
	call	DOS_ALLOC_SEGMENT
	mov	word ptr ds:[SMALL_HEAP_SEGMENTS], ax
	mov	es, ax
	mov	ax, 1
	mov	word ptr ds:[SMALL_HEAP_SEGMENT_COUNT], ax
	mov	word ptr ds:[SMALL_HEAP_FREE_CHAIN], ax
	mov	word ptr es:[4], 0
	mov	word ptr es:[6], 3FFFh
	retf
; FREE_HEAP_SEGMENTS: give back the heap's blocks (HEAP_SEGMENTS 1 up) and the small block heap's,
; each through DOS_FREE_SEGMENT.
FREE_HEAP_SEGMENTS:	mov	si, HEAP_SEGMENTS+2
	mov	cx, word ptr ds:[HEAP_SEGMENT_COUNT]
	dec	cx
	call	@@1
	mov	si, SMALL_HEAP_SEGMENTS
	mov	cx, word ptr ds:[SMALL_HEAP_SEGMENT_COUNT]
	call	@@1
; FAR_NULL_RETF: FREE_HEAP_SEGMENTS's far return. Nothing refers to the name here: TASM's main calls
; a lone RETF of this name where TASMX's calls FREE_HEAP_SEGMENTS.
FAR_NULL_RETF	label	near
	retf
@@1:	lodsw
	push	cs
	call	DOS_FREE_SEGMENT
	cld
	loop	@@1
	ret
; HEAP_FREE_SPACE: AX = the heap's free paragraphs: 1000h for each HEAP_SEGMENTS entry not yet
; allocated, plus the sizes of the free blocks on [HEAP_FREE_CHAIN].
HEAP_FREE_SPACE:	mov	cx, 10h
	sub	cx, word ptr ds:[HEAP_SEGMENT_COUNT]
	shl	cx, 0Ch
	mov	ax, word ptr ds:[HEAP_FREE_CHAIN]
@@1:	and	ax, ax
	je	@@2
	push	cs
	call	HANDLE_ADDRESS
	add	cx, word ptr es:[bp+2]
	mov	ax, word ptr es:[bp]
	jmp	@@1
@@2:	mov	ax, cx
	retf
; DOS_ALLOC_SEGMENT: AX = a selector to AX paragraphs of new memory (INT 21h function 48h); when
; there is none, the fatal error 1 ("Out of memory") back at [FATAL_EXIT_SP].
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
	push	cs
	call	HANDLE_ADDRESS
	mov	ax, word ptr es:[bp+2]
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
	push	cs
	call	DOS_ALLOC_SEGMENT
	push	es
	mov	es, ax
	mov	word ptr es:[0], 0
	mov	word ptr es:[2], 0FFFh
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
@@6:	mov	ax, word ptr es:[bp]
	mov	word ptr [bx], ax
	mov	ax, dx
	jmp	short @@9
@@7:	cmp	word ptr es:[bp+2], cx
	je	@@6
	jae	@@8
	mov	cx, ax
@@8:	sub	word ptr es:[bp+2], cx
	mov	ax, dx
	add	ax, word ptr es:[bp+2]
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
	add	cx, word ptr es:[bp+2]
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
	mov	cx, word ptr es:[bp]
	mov	word ptr [bx], cx
	jmp	@@2
@@4:	xor	ch, dh
	and	ch, 0F0h
	jne	@@5
	add	dx, word ptr es:[bp+HFREE_SIZE]
	mov	cx, word ptr es:[bp]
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
	mov	word ptr es:[bp+HFREE_SIZE], dx
	mov	word ptr es:[bp], di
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
; ADDRESS_HANDLE: AX = the handle of the address ES:BP (BP a paragraph boundary): ES's place in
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
; ALLOC_HANDLE: AX = the small handle of a new small heap block of AX bytes (rounded to 4 byte
; units), ES:DI its address: the first free block big enough, cut from its top; a new 64K block
; allocated when none is (at most 4); else the fatal error 2.
ALLOC_HANDLE:	push	bx
	push	cx
	push	dx
	push	si
	push	ds
	add	ax, 3
	shr	ax, 2
@@1:	mov	bx, SMALL_HEAP_FREE_CHAIN
@@2:	mov	dx, word ptr [bx]
	and	dx, dx
	je	@@3
	mov	si, dx
	rol	si, 2
	mov	di, si
	and	di, -4
	and	si, 3
	shl	si, 1
	mov	si, word ptr ss:[si+SMALL_HEAP_SEGMENTS]
	mov	es, si
	cmp	word ptr es:[di+2], ax
	je	@@5
	jae	@@6
	mov	ds, si
	mov	bx, di
	jmp	@@2
@@3:	mov	si, word ptr ss:[SMALL_HEAP_SEGMENT_COUNT]
	cmp	si, 4
	je	@@4
	mov	dx, ds
	pop	ds
	push	ax
	mov	ax, 1000h
	push	cs
	call	DOS_ALLOC_SEGMENT
	push	es
	mov	es, ax
	mov	word ptr es:[0], 0
	mov	word ptr es:[2], 3FFFh
	mov	es, dx
	mov	word ptr es:[bx], si
	ror	word ptr es:[bx], 2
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
	mov	ax, word ptr es:[di]
	mov	word ptr [bx], ax
	mov	ax, dx
	jmp	short @@7
@@6:	sub	word ptr es:[di+2], ax
	mov	ax, dx
	add	ax, word ptr es:[di+2]
	mov	si, ax
	rol	si, 2
	mov	di, si
	and	di, -4
	and	si, 3
	shl	si, 1
	mov	si, word ptr ss:[si+SMALL_HEAP_SEGMENTS]
	mov	es, si
@@7:	pop	ds
	pop	si
	pop	dx
	pop	cx
	pop	bx
	retf
; FREE_HANDLE: the small heap block of small handle AX, DX bytes, put back on
; [SMALL_HEAP_FREE_CHAIN] in handle order, joined to the free blocks either side of it in the same
; 64K block.
FREE_HANDLE:	push	ax
	push	bx
	push	cx
	push	dx
	push	si
	push	di
	push	bp
	push	es
	push	ds
	add	dx, 3
	shr	dx, 2
	add	dx, ax
	mov	bx, SMALL_HEAP_FREE_CHAIN
@@1:	mov	cx, word ptr [bx]
@@2:	mov	di, cx
	jcxz	@@5
	mov	si, cx
	rol	si, 2
	mov	bp, si
	and	bp, -4
	and	si, 3
	shl	si, 1
	mov	si, word ptr ss:[si+SMALL_HEAP_SEGMENTS]
	mov	es, si
	cmp	dx, cx
	jb	@@5
	je	@@4
	add	cx, word ptr es:[bp+2]
	cmp	cx, ax
	je	@@3
	mov	cx, es
	mov	ds, cx
	mov	bx, bp
	jmp	@@1
@@3:	xor	ch, ah
	and	ch, 0C0h
	jne	@@5
	mov	ax, di
	mov	cx, word ptr es:[bp+HTAB_BASE]
	mov	word ptr [bx], cx
	jmp	@@2
@@4:	xor	ch, dh
	and	ch, 0C0h
	jne	@@5
	add	dx, word ptr es:[bp+2]
	mov	cx, word ptr es:[bp]
	mov	word ptr [bx], cx
	jmp	@@2
@@5:	mov	word ptr [bx], ax
	sub	dx, ax
	mov	si, ax
	rol	si, 2
	mov	bp, si
	and	bp, -4
	and	si, 3
	shl	si, 1
	mov	si, word ptr ss:[si+SMALL_HEAP_SEGMENTS]
	mov	es, si
	mov	word ptr es:[bp+2], dx
	mov	word ptr es:[bp], di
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
; SMALL_HANDLE_ADDRESS: ES:DI = the address of the small handle AX: the handle rotated left 2, its
; low 2 bits pick the selector from SMALL_HEAP_SEGMENTS, the rest is the offset (the low 14 bits
; times 4).
SMALL_HANDLE_ADDRESS:	push	bx
	mov	bx, ax
	rol	bx, 2
	mov	di, bx
	and	di, -4
	and	bx, 3
	shl	bx, 1
	mov	es, word ptr [bx+SMALL_HEAP_SEGMENTS]
	pop	bx
	retf
; SMALL_ADDRESS_HANDLE: AX = the small handle of the address ES:DI (DI a multiple of 4): ES's place
; in SMALL_HEAP_SEGMENTS in the top 2 bits, DI / 4 in the low 14.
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
	ror	ax, 2
	pop	cx
	pop	bx
	retf
	retf
	db	0	; a zero byte to a word boundary: the end of an original module (inferred)

; XREF_POOL_FORGET, XREF_POOL_FREE: the cross-reference entry pool forgotten (before a pass), or its
; unused part freed.
XREF_POOL_FORGET:	mov	word ptr ds:[XREF_POOL_LEFT], 0
	retf
XREF_POOL_FREE:	mov	dx, word ptr ds:[XREF_POOL_LEFT]
	and	dx, dx
	je	@@1
	mov	word ptr ds:[XREF_POOL_LEFT], 0
	mov	ax, word ptr ds:[XREF_POOL_NEXT]
	push	cs
	call	FREE_BLOCK
	clc
	retf
@@1:	stc
	retf
SEG2	ends

	end
