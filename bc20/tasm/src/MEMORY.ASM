; MEMORY.ASM: memory blocks, given out by segment (ALLOC_BLOCK, FREE_BLOCK) or, for small ones, by
; handle (ALLOC_HANDLE, HANDLE_ADDRESS). HEAP_INIT takes over the memory that DOS gave. When there
; is none left, what can be done without is freed (RECLAIM_MEMORY), and then the assembly ends.
	.286
	locals
	include	RECORDS.INC
	include	CONST.INC
	include	ERRNUM.INC
CODE0	segment byte public 'CODE'
CODE0	ends
DATA	segment byte public 'DATA'
DATA	ends
BSS	segment byte public 'BSS'
BSS	ends
DGROUP	group	DATA,BSS
; what this module gives the others
	public	HEAP_INIT, FAR_NULL_RETF, HEAP_FREE_PARAS, ALLOC_EXACT, FREE_BLOCK, LARGEST_FREE_BLOCK
	public	ALLOC_BLOCK, ALLOC_HANDLE, FREE_HANDLE, HANDLE_ADDRESS, ADDRESS_HANDLE, XREF_POOL_FORGET
	public	XREF_POOL_FREE
; routines of the other modules
	extrn	RECLAIM_MEMORY:far
; the variables and tables of DATA.ASM this module uses
	extrn	FATAL_ERROR_CODE:abs, FATAL_EXIT_SP:abs, FIRST_HANDLE_TABLE:abs, FREE_LIST:abs
	extrn	HANDLE_FREE_LIST:abs, LAST_HANDLE_TABLE:abs, XREF_POOL_LEFT:abs, XREF_POOL_NEXT:abs
C0F9B	segment byte public 'CODE'
	assume	cs:C0F9B
; HEAP_INIT: TASM's heap: one free block (AX, CX paragraphs), no handle tables yet.
HEAP_INIT:	mov	word ptr ds:[FREE_LIST], ax
	mov	es, ax
	xor	ax, ax
	mov	word ptr es:[FBLK_NEXT], ax
	mov	word ptr es:[FBLK_PARAS], cx
	mov	word ptr ds:[HANDLE_FREE_LIST], ax
	mov	word ptr ds:[FIRST_HANDLE_TABLE], ax
	mov	word ptr ds:[LAST_HANDLE_TABLE], ax
	retf
; FAR_NULL_RETF: a lone RETF (far return) between HEAP_INIT and HEAP_FREE_PARAS. Its only caller,
; ASSEMBLE_FILE_SETS (after FAR_ASSEMBLE_DONE), thus does nothing there; it is not next to
; FAR_RESET_OPERANDS (in CODE0) and resets nothing.
FAR_NULL_RETF:	retf
; HEAP_FREE_PARAS: AX = the free heap memory in paragraphs: the free small blocks on the handle
; tables' free list (HANDLE_FREE_LIST, sizes in doublewords) and the unused end of the last handle
; table (LAST_HANDLE_TABLE: its paragraphs at +6 times 4, less the doublewords used at +4),
; divided by 4, plus the free blocks on FREE_LIST (paragraphs at +2); far. FREE_ALL_POOLS returns
; it for the "Remaining memory" line, and SOURCE_INIT sizes the source buffers from it.
HEAP_FREE_PARAS:	xor	ax, ax
	mov	cx, word ptr ds:[HANDLE_FREE_LIST]
@@1:	jcxz	@@4
	mov	di, cx
	mov	es, word ptr ds:[FIRST_HANDLE_TABLE]
@@2:	sub	di, word ptr es:[HTAB_USED]
	jb	@@3
	mov	es, word ptr es:[HTAB_NEXT]
	jmp	@@2
@@3:	add	di, word ptr es:[HTAB_USED]
	shl	di, 1
	shl	di, 1
	add	ax, word ptr es:[di+HFREE_SIZE]
	mov	cx, word ptr es:[di]
	jmp	@@1
@@4:	mov	cx, word ptr ds:[LAST_HANDLE_TABLE]
	jcxz	@@5
	mov	es, cx
	mov	cx, word ptr es:[HTAB_PARAS]
	shl	cx, 1
	shl	cx, 1
	sub	cx, word ptr es:[HTAB_USED]
	add	ax, cx
@@5:	shr	ax, 1
	shr	ax, 1
	mov	cx, word ptr ds:[FREE_LIST]
@@6:	jcxz	@@7
	mov	es, cx
	add	ax, word ptr es:[FBLK_PARAS]
	mov	cx, word ptr es:[FBLK_NEXT]
	jmp	@@6
@@7:	retf
; ALLOC_EXACT: AX = the segment of a block of exactly AX paragraphs from the free list
; (FREE_LIST), split off the front of a larger one when needed. When none fits, it tries
; RECLAIM_MEMORY and then TRIM_HANDLE_TABLE and retries. If both fail it is fatal error 1 (out of
; memory) through FATAL_EXIT_SP; it never returns with carry. Other registers are kept.
ALLOC_EXACT:	push	bx
	push	cx
	push	dx
	push	es
	push	ds
@@1:	mov	bx, FREE_LIST
@@2:	mov	cx, word ptr [bx]
	jcxz	@@3
	mov	es, cx
	cmp	word ptr es:[FBLK_PARAS], ax
	je	@@5
	jae	@@4
	mov	ds, cx
	mov	bx, FBLK_NEXT
	jmp	@@2
@@3:	pop	ds
	push	ds
	call	far ptr RECLAIM_MEMORY
	jae	@@1
	push	ax
	call	TRIM_HANDLE_TABLE
	pop	ax
	jae	@@1
	mov	byte ptr ds:[FATAL_ERROR_CODE], 1
	mov	sp, word ptr ds:[FATAL_EXIT_SP]
	retf
@@4:	add	cx, ax
	mov	word ptr [bx], cx
	mov	ds, cx
	mov	bx, word ptr es:[FBLK_NEXT]
	mov	word ptr ds:[FBLK_NEXT], bx
	mov	bx, word ptr es:[FBLK_PARAS]
	sub	bx, ax
	mov	word ptr ds:[FBLK_PARAS], bx
	jmp	short @@6
@@5:	mov	ax, word ptr es:[FBLK_NEXT]
	mov	word ptr [bx], ax
@@6:	mov	ax, es
	pop	ds
	pop	es
	pop	dx
	pop	cx
	pop	bx
	retf
; FREE_BLOCK: give the DX paragraphs at segment AX back to the free list at FREE_LIST, joined with
; their neighbours.
FREE_BLOCK:	push	ax
	push	bx
	push	cx
	push	dx
	push	ds
	push	es
	add	dx, ax
	mov	bx, FREE_LIST
@@1:	mov	cx, word ptr [bx]
@@2:	mov	es, cx
	jcxz	@@5
	cmp	dx, cx
	jb	@@5
	je	@@4
	add	cx, word ptr es:[FBLK_PARAS]
	cmp	cx, ax
	je	@@3
	push	es
	pop	ds
	mov	bx, FBLK_NEXT
	jmp	@@1
@@3:	mov	ax, es
	mov	cx, word ptr es:[FBLK_NEXT]
	mov	word ptr [bx], cx
	jmp	@@2
@@4:	add	dx, word ptr es:[FBLK_PARAS]
	mov	cx, word ptr es:[FBLK_NEXT]
	mov	word ptr [bx], cx
	jmp	@@2
@@5:	mov	word ptr [bx], ax
	sub	dx, ax
	mov	ds, ax
	mov	word ptr ds:[FBLK_PARAS], dx
	mov	word ptr ds:[FBLK_NEXT], es
	pop	es
	pop	ds
	pop	dx
	pop	cx
	pop	bx
	pop	ax
	retf
; LARGEST_FREE_BLOCK: AX = the size in paragraphs of the largest block on the free list (FREE_LIST),
; 0 when the list is empty; far. CX and ES are changed.
LARGEST_FREE_BLOCK:	xor	ax, ax
	mov	cx, word ptr ds:[FREE_LIST]
@@1:	jcxz	@@3
	mov	es, cx
	cmp	ax, word ptr es:[FBLK_PARAS]
	jae	@@2
	mov	ax, word ptr es:[FBLK_PARAS]
@@2:	mov	cx, word ptr es:[FBLK_NEXT]
	jmp	@@1
@@3:	retf
; ALLOC_BLOCK: a block from the free list (FREE_LIST), first fit on AX paragraphs (the least
; wanted). From the first free block of at least AX paragraphs it takes CX paragraphs (the size
; wanted), or only AX when that block is smaller than CX. It returns AX = the segment and CX = the
; paragraphs given. When none fits, it tries RECLAIM_MEMORY and then TRIM_HANDLE_TABLE, then fatal
; error 1 (out of memory) through FATAL_EXIT_SP.
ALLOC_BLOCK:	push	bx
	push	dx
	push	si
	push	es
	push	ds
	mov	si, cx
@@1:	mov	bx, FREE_LIST
@@2:	mov	cx, word ptr [bx]
	jcxz	@@3
	mov	es, cx
	cmp	word ptr es:[FBLK_PARAS], ax
	je	@@6
	jae	@@4
	mov	ds, cx
	mov	bx, FBLK_NEXT
	jmp	@@2
@@3:	pop	ds
	push	ds
	call	far ptr RECLAIM_MEMORY
	jae	@@1
	push	ax
	push	si
	call	TRIM_HANDLE_TABLE
	pop	si
	pop	ax
	jae	@@1
	mov	byte ptr ds:[FATAL_ERROR_CODE], 1
	mov	sp, word ptr ds:[FATAL_EXIT_SP]
	retf
@@4:	cmp	word ptr es:[FBLK_PARAS], si
	je	@@7
	jae	@@5
	mov	si, ax
@@5:	add	cx, si
	mov	word ptr [bx], cx
	mov	ds, cx
	mov	bx, word ptr es:[FBLK_NEXT]
	mov	word ptr ds:[FBLK_NEXT], bx
	mov	bx, word ptr es:[FBLK_PARAS]
	sub	bx, si
	mov	word ptr ds:[FBLK_PARAS], bx
	jmp	short @@8
@@6:	mov	si, ax
@@7:	mov	ax, word ptr es:[FBLK_NEXT]
	mov	word ptr [bx], ax
@@8:	mov	ax, es
	mov	cx, si
	pop	ds
	pop	es
	pop	si
	pop	dx
	pop	bx
	retf
; ALLOC_HANDLE, FREE_HANDLE: a small block of AX bytes (rounded up to doublewords) from the handle
; tables' free list (HANDLE_FREE_LIST), or else from the end of the last handle table (a new table
; is made by ALLOC_HANDLE_SPACE when it is full). Returns AX = its handle and ES:DI = its address.
; Fatal error 2 (out of string space) when the handle numbers run out. FREE_HANDLE gives one back.
ALLOC_HANDLE:	add	ax, 3
	shr	ax, 1
	shr	ax, 1
	push	bx
	push	cx
	push	dx
	push	ds
	mov	bx, HANDLE_FREE_LIST
@@1:	mov	cx, word ptr [bx]
	jcxz	@@4
	mov	di, cx
	mov	es, word ptr ss:[FIRST_HANDLE_TABLE]
@@2:	sub	di, word ptr es:[HTAB_USED]
	jb	@@3
	mov	es, word ptr es:[HTAB_NEXT]
	jmp	@@2
@@3:	add	di, word ptr es:[HTAB_USED]
	shl	di, 1
	shl	di, 1
	cmp	word ptr es:[di+HFREE_SIZE], ax
	je	@@8
	jae	@@9
	push	es
	pop	ds
	mov	bx, di
	add	bx, HFREE_NEXT
	jmp	@@1
@@4:	pop	ds
	push	ds
@@5:	mov	cx, word ptr ds:[LAST_HANDLE_TABLE]
	jcxz	@@6
	mov	es, cx
	mov	cx, word ptr es:[HTAB_PARAS]
	shl	cx, 1
	shl	cx, 1
	sub	cx, word ptr es:[HTAB_USED]
	cmp	cx, ax
	jae	@@7
	push	ax
	call	TRIM_HANDLE_TABLE
	pop	ax
@@6:	push	ax
	call	ALLOC_HANDLE_SPACE
	pop	ax
	jmp	@@5
@@7:	add	ax, word ptr es:[HTAB_USED]
	mov	cx, ax
	xchg	word ptr es:[HTAB_USED], ax
	add	ax, word ptr es:[HTAB_BASE]
	add	cx, word ptr es:[HTAB_BASE]
	jae	@@10
	mov	byte ptr ds:[FATAL_ERROR_CODE], 2
	mov	sp, word ptr ds:[FATAL_EXIT_SP]
	stc
	retf
@@8:	mov	ax, word ptr es:[di]
	mov	word ptr [bx], ax
	mov	ax, cx
	jmp	short @@13
@@9:	sub	word ptr es:[di+HFREE_SIZE], ax
	mov	ax, word ptr es:[di+HFREE_SIZE]
	add	ax, cx
@@10:	mov	di, ax
	mov	es, word ptr ss:[FIRST_HANDLE_TABLE]
@@11:	sub	di, word ptr es:[HTAB_USED]
	jb	@@12
	mov	es, word ptr es:[HTAB_NEXT]
	jmp	@@11
@@12:	add	di, word ptr es:[HTAB_USED]
	shl	di, 1
	shl	di, 1
@@13:	pop	ds
	pop	dx
	pop	cx
	pop	bx
	retf
; FREE_HANDLE: give back the small block AX of DX bytes (in doublewords) to the handle tables' free
; list
; (HANDLE_FREE_LIST), joined with free neighbours; far.
FREE_HANDLE:	add	dx, 3
	shr	dx, 1
	shr	dx, 1
	push	bx
	push	cx
	push	si
	push	di
	push	es
	push	ds
	add	dx, ax
	mov	bx, HANDLE_FREE_LIST
@@1:	mov	cx, word ptr [bx]
@@2:	jcxz	@@7
	mov	di, cx
	mov	es, word ptr ss:[FIRST_HANDLE_TABLE]
@@3:	sub	di, word ptr es:[HTAB_USED]
	jb	@@4
	mov	es, word ptr es:[HTAB_NEXT]
	jmp	@@3
@@4:	add	di, word ptr es:[HTAB_USED]
	shl	di, 1
	shl	di, 1
	cmp	dx, cx
	jb	@@7
	jne	@@5
	add	dx, word ptr es:[di+HFREE_SIZE]
	mov	cx, word ptr es:[di]
	mov	word ptr [bx], cx
	jmp	@@2
@@5:	mov	si, cx
	add	si, word ptr es:[di+HFREE_SIZE]
	cmp	si, ax
	jne	@@6
	mov	ax, cx
	mov	cx, word ptr es:[di]
	mov	word ptr [bx], cx
	jmp	@@2
@@6:	push	es
	pop	ds
	mov	bx, di
	add	bx, HFREE_NEXT
	jmp	@@1
@@7:	mov	word ptr [bx], ax
	sub	dx, ax
	mov	di, ax
	mov	es, word ptr ss:[FIRST_HANDLE_TABLE]
@@8:	sub	di, word ptr es:[HTAB_USED]
	jb	@@9
	mov	es, word ptr es:[HTAB_NEXT]
	jmp	@@8
@@9:	add	di, word ptr es:[HTAB_USED]
	shl	di, 1
	shl	di, 1
	mov	word ptr es:[di+HFREE_SIZE], dx
	mov	word ptr es:[di], cx
	pop	ds
	pop	es
	pop	di
	pop	si
	pop	cx
	pop	bx
	retf
; HANDLE_ADDRESS, ADDRESS_HANDLE: a small block's handle AX as an address ES:DI, through the
; chain of handle tables at FIRST_HANDLE_TABLE; and back.
HANDLE_ADDRESS:	mov	di, ax
	mov	es, word ptr ds:[FIRST_HANDLE_TABLE]
@@1:	sub	di, word ptr es:[HTAB_USED]
	jb	@@2
	mov	es, word ptr es:[HTAB_NEXT]
	jmp	@@1
@@2:	add	di, word ptr es:[HTAB_USED]
	shl	di, 1
	shl	di, 1
	retf
ADDRESS_HANDLE:	mov	ax, di
	shr	ax, 1
	shr	ax, 1
	add	ax, word ptr es:[HTAB_BASE]
	retf
; ALLOC_HANDLE_SPACE: room for a new handle table, reclaiming memory (RECLAIM_MEMORY) until it fits.
ALLOC_HANDLE_SPACE:	add	ax, 5
	shr	ax, 1
	shr	ax, 1
	mov	dx, ax
@@1:	push	cs
	call	LARGEST_FREE_BLOCK
	cmp	ax, dx
	jae	@@2
	push	dx
	call	far ptr RECLAIM_MEMORY
	pop	dx
	jae	@@1
@@2:	cmp	ax, 1000h
	jb	@@3
	mov	ax, 1000h
@@3:	mov	dx, ax
	push	cs
	call	ALLOC_EXACT
	mov	cx, word ptr ds:[LAST_HANDLE_TABLE]
	jcxz	@@4
	mov	es, cx
	mov	word ptr es:[HTAB_NEXT], ax
	mov	cx, word ptr es:[HTAB_BASE]
	add	cx, word ptr es:[HTAB_USED]
	jmp	short @@5
@@4:	mov	word ptr ds:[FIRST_HANDLE_TABLE], ax
	xor	cx, cx
@@5:	mov	word ptr ds:[LAST_HANDLE_TABLE], ax
	mov	es, ax
	mov	word ptr es:[HTAB_NEXT], 0
	mov	word ptr es:[HTAB_BASE], cx
	mov	word ptr es:[HTAB_PARAS], dx
	mov	word ptr es:[HTAB_USED], 2
	ret
; TRIM_HANDLE_TABLE: give back the unused end of the last handle table (LAST_HANDLE_TABLE) to the
; free list. Carry clear when something was freed. Carry set when there is no table or it has no
; unused paragraphs.
TRIM_HANDLE_TABLE:	mov	cx, word ptr ds:[LAST_HANDLE_TABLE]
	jcxz	@@1
	mov	es, cx
	mov	ax, word ptr es:[HTAB_USED]
	add	ax, 3
	shr	ax, 1
	shr	ax, 1
	cmp	ax, word ptr es:[HTAB_PARAS]
	je	@@1
	mov	dx, word ptr es:[HTAB_PARAS]
	mov	word ptr es:[HTAB_PARAS], ax
	sub	dx, ax
	mov	bx, es
	add	ax, bx
	push	cs
	call	FREE_BLOCK
	clc
	ret
@@1:	stc
	ret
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
C0F9B	ends

	end
