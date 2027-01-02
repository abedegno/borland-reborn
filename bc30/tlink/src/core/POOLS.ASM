; POOLS.ASM: the pools of the tables: far-heap blocks that grow; the larger tables have four of them.
	include	LINKER.INC

PA_SIZE	equ	4	; argument: bytes to allocate

CODE_BEGIN
; FAIL_TABLE_LIMIT: report the pools (DATA_REPORT) and stop with "Table limit exceeded".
FAIL_TABLE_LIMIT:	call	DATA_REPORT
	xor	ax, ax
	push	ax
	mov	ax, M_TABLE_LIMIT
	push	ax
	call	FATAL
ALLOC_FROM_POOL:	push	bp
	mov	bp, sp
	push	si
	mov	si, di
	mov	di, 0FF80h
	sub	di, word ptr [bp+PA_SIZE]
	cmp	di, word ptr [si+PL_FREE]
	jbe	@@2
ifdef	IDE
	push	si
	lea	si, [si+4]
	call	TOUCH_HEAP_BLOCK
	pop	si
endif
@@1:	les	di, dword ptr [si+PL_FREE]
	add	di, word ptr [bp+PA_SIZE]
	cmp	di, word ptr [si]
	jbe	@@3
	call	GROW_POOL
	jmp	@@1
@@2:	stc
	jmp	@@4
@@3:	xchg	word ptr [si+PL_FREE], di
	clc
@@4:	pop	si
	pop	bp
	ret	2
; POOL_ALLOC_CHAIN: the slow path of a 4-pool table's allocation: DI is the end the caller
; computed (PL_FREE+size, past PL_LIMIT) for the current record BX, so the size is
; DI-[BX+PL_FREE]. ALLOC_FROM_POOL from BX, or when it is full from the next record (8 bytes on, up
; to the fourth), which becomes the first record's PL_CURRENT. ES:DI the space; carry when the
; fourth pool is full too.
POOL_ALLOC_CHAIN:	push	si
	mov	si, bx
	mov	bx, word ptr [si+PL_FREE]
	sub	di, bx
	push	di
	jmp	@@2
@@1:	mov	bx, word ptr [si+PL_CURRENT]
	push	bx
	add	bx, 18h
	cmp	bx, si
	pop	bx
	je	@@5
	add	si, 8
	mov	word ptr [bx+PL_CURRENT], si
@@2:	push	di
	mov	di, si
	call	ALLOC_FROM_POOL
	jae	@@3
	pop	di
	push	di
	jmp	@@1
@@3:	clc
@@4:	pop	si
	pop	si
	ret
@@5:	stc
	jmp	@@4
; NAME_POOL_ALLOC_CHAIN: POOL_ALLOC_CHAIN for the eight pools of the names.
NAME_POOL_ALLOC_CHAIN:	push	si
	mov	si, bx
	mov	bx, word ptr [si+PL_FREE]
	sub	di, bx
	push	di
	jmp	@@2
@@1:	mov	bx, word ptr [si+PL_CURRENT]
	push	bx
	add	bx, 7*POOL_STEP
	cmp	bx, si
	pop	bx
	je	@@5
	add	si, POOL_STEP
	mov	word ptr [bx+PL_CURRENT], si
@@2:	push	di
	mov	di, si
	call	ALLOC_FROM_POOL
	jae	@@3
	pop	di
	push	di
	jmp	@@1
@@3:	clc
@@4:	pop	si
	pop	si
	ret
@@5:	stc
	jmp	@@4
; WORD_TABLE_ALLOC: the same for a word table in two pools (type and list references), whose new words become FFFFh
; ("none"). What is left of the first pool counts as used when the second one starts.
WORD_TABLE_ALLOC:	push	si
	mov	si, bx
	push	word ptr [si]
	mov	bx, word ptr [si+PL_FREE]
	sub	di, bx
	push	di
	jmp	@@2
@@1:	mov	bx, word ptr [si+PL_CURRENT]
	push	bx
	add	bx, POOL_STEP
	cmp	bx, si
	pop	bx
	je	@@5
	mov	ax, word ptr [bx]
	push	ax
	sub	ax, word ptr [bx+PL_FREE]
	sub	di, ax
	pop	ax
	mov	word ptr [bx+PL_FREE], ax
	add	si, POOL_STEP
	mov	word ptr [bx+PL_CURRENT], si
@@2:	push	di
	mov	di, si
	call	ALLOC_FROM_POOL
	jae	@@3
	pop	di
	pop	ax
	PUSH_CONSTANT	<0>
	push	di
	jmp	@@1
@@3:	pop	ax
	pop	di
	mov	cx, word ptr [si]
	sub	cx, di
	shr	cx, 1
	mov	ax, -1
	repne	stosw
	mov	di, word ptr [si+PL_FREE]
	dec	di
	dec	di
	clc
	pop	si
	ret
@@4:	pop	si
	pop	si
	ret
@@5:	pop	si
	stc
	jmp	@@4
; SET_WORD_TABLE_END: the word table with the current pool record at [SI+PL_CURRENT] now ends after CX words, AX
; having been its last index: set PL_FREE, going back to the first pool when they fit there.
SET_WORD_TABLE_END:	mov	bx, word ptr [si+PL_CURRENT]
	cmp	ax, WORD_TABLE_HALF
	jb	@@1
	cmp	cx, WORD_TABLE_HALF
	jb	@@2
	sub	cx, WORD_TABLE_HALF
	shl	cx, 1
	mov	word ptr [bx+PL_FREE], cx
	ret
@@1:	shl	cx, 1
	mov	word ptr [bx+PL_FREE], cx
	ret
@@2:	mov	word ptr [bx+PL_FREE], 0
	sub	bx, POOL_STEP
	mov	word ptr [bx+PL_CURRENT], bx
	shl	cx, 1
	mov	word ptr [bx+PL_FREE], cx
	ret
; PRINT_HEX_PAIR: print two hex words separated by ", " and end the line (nothing calls this
; entry).
PRINT_HEX_PAIR:	call	WRITE_HEXWORD
	call	PUT_INLINE
	db	2, ', '
	pop	dx
	pop	ax
	push	dx
	call	WRITE_HEXWORD
	call	END_LINE
	ret
; DATA_REPORT: put "Internal linker data" and then a line for each pool record from the name pools to the word table of names
; (PL_LIMIT, PL_FREE, PL_SEG, PL_CURRENT in hex) in the output buffer.
DATA_REPORT:	push	ax
	push	bx
	push	cx
	push	dx
	push	si
	push	di
	mov	di, word ptr ds:[OUTPUT_POINTER]
	call	END_LINE
	call	PUT_INLINE
	db	14h, 'Internal linker data'
	call	END_LINE
	mov	bx, NAME_POOLS
@@1:	mov	ax, word ptr [bx]
	call	WRITE_HEXWORD
	call	PUT_INLINE
	db	1, ' '
	mov	ax, word ptr [bx+PL_FREE]
	call	WRITE_HEXWORD
	call	PUT_INLINE
	db	1, ' '
	mov	ax, word ptr [bx+PL_SEG]
	call	WRITE_HEXWORD
	call	PUT_INLINE
	db	1, ' '
	mov	ax, word ptr [bx+PL_CURRENT]
	call	WRITE_HEXWORD
	call	END_LINE
	add	bx, 8
	cmp	bx, IMAGE_PAGE_SEGS
	jb	@@1
	mov	word ptr ds:[OUTPUT_POINTER], di
	pop	di
	pop	si
	pop	dx
	pop	cx
	pop	bx
	pop	ax
	ret
; GROW_POOL: (ALLOC_FROM_POOL) enlarge the pool whose POOL_REC is SI: PL_LIMIT becomes
; 2*limit+80h, or limit+1000h from F80h on, and the block at PL_SEG is resized
; (SETBLOCKSIZE). FAIL_OUT_OF_MEMORY when the limit is already FF80h or the resize fails.
GROW_POOL:	push	ax
	push	bx
	push	cx
	push	dx
	push	di
	push	si
	push	bp
	mov	ax, word ptr [si]
	cmp	ax, 0FF80h
	jae	@@3
	cmp	ax, DATA_BUFFER_STEP-80h
	jae	@@1
	add	ax, ax
	add	ax, 80h
	jmp	@@2
@@1:	add	ax, DATA_BUFFER_STEP
@@2:	mov	di, ax
	xchg	word ptr [si], di
	push	ds
	lea	si, [si+PL_SEG]
	push	si
	push	ax
	push	ds
	push	si
	OUTCALL	LOADBLOCK
	OUTCALL	SETBLOCKSIZE
	and	ax, ax
	jne	@@3
	pop	bp
	pop	si
	pop	di
	pop	dx
	pop	cx
	pop	bx
	pop	ax
	ret
@@3:	call	FAIL_OUT_OF_MEMORY
; SET_UP_POOL: a new 80h-byte pool in the far heap (NEWBLOCK) for the list at DI.
SET_UP_POOL:	push	cx
	push	di
	mov	word ptr [di+PL_FREE], 0
	mov	ax, 80h
	mov	word ptr [di], ax
	add	di, 4
	push	ds
	push	di
ifdef	IDE
	push	ds
	push	di
endif
	push	ax
	OUTCALL	NEWBLOCK
ifdef	IDE
	OUTCALL	SWAPBLOCK
endif
	pop	di
	pop	cx
	ret
; SET_UP_WORD_TABLE: make the two pools of the word table at DI, filled with FFFFh.
SET_UP_WORD_TABLE:	call	SET_UP_POOL
	call	CLEAR_WORD_POOL
	add	di, POOL_STEP
	call	SET_UP_POOL
	call	CLEAR_WORD_POOL
	ret
; CLEAR_WORD_POOL: fill the pool of record DI with FFFFh.
CLEAR_WORD_POOL:	push	di
	mov	es, word ptr [di+PL_SEG]
	mov	cx, word ptr [di]
	shr	cx, 1
	mov	ax, -1
	xor	di, di
	repne	stosw
	pop	di
	ret
; INIT_ALL_POOLS: a far-heap pool (SET_UP_POOL) for each pool record from the name pools to the sort list; then for the
; tables of several pools start each pool's PL_FREE so that a
; handle's low bits pick its pool (two bits, 0..3; three for the names, 0..7), and point each PL_CURRENT at the
; table's first record. POOLS_OUT_OF_MEMORY when a pool cannot be made.
INIT_ALL_POOLS:	mov	di, NAME_POOLS
@@1:	call	SET_UP_POOL
	and	ax, ax
	je	@@2
	jmp	POOLS_OUT_OF_MEMORY
@@2:	add	di, 8
	cmp	di, MODREF_POOL
	jb	@@1
	mov	word ptr ds:[SYMBOL_POOLS+PL_FREE], 0
	mov	word ptr ds:[SYMBOL_POOLS+1*POOL_STEP+PL_FREE], 1
	mov	word ptr ds:[SYMBOL_POOLS+2*POOL_STEP+PL_FREE], 2
	mov	word ptr ds:[SYMBOL_POOLS+3*POOL_STEP+PL_FREE], 3
	mov	word ptr ds:[SYMBOL_POOLS+PL_CURRENT], SYMBOL_POOLS
	mov	word ptr ds:[SYMBOL_POOLS+1*POOL_STEP+PL_CURRENT], SYMBOL_POOLS
	mov	word ptr ds:[SYMBOL_POOLS+2*POOL_STEP+PL_CURRENT], SYMBOL_POOLS
	mov	word ptr ds:[SYMBOL_POOLS+3*POOL_STEP+PL_CURRENT], SYMBOL_POOLS
	mov	word ptr ds:[NAME_POOLS+PL_FREE], 8
	mov	word ptr ds:[NAME_POOLS+1*POOL_STEP+PL_FREE], 9
	mov	word ptr ds:[NAME_POOLS+2*POOL_STEP+PL_FREE], 0Ah
	mov	word ptr ds:[NAME_POOLS+3*POOL_STEP+PL_FREE], 0Bh
	mov	word ptr ds:[NAME_POOLS+4*POOL_STEP+PL_FREE], 0Ch
	mov	word ptr ds:[NAME_POOLS+5*POOL_STEP+PL_FREE], 0Dh
	mov	word ptr ds:[NAME_POOLS+6*POOL_STEP+PL_FREE], 0Eh
	mov	word ptr ds:[NAME_POOLS+7*POOL_STEP+PL_FREE], 0Fh
	mov	word ptr ds:[NAME_POOLS+PL_CURRENT], NAME_POOLS
	mov	word ptr ds:[NAME_POOLS+1*POOL_STEP+PL_CURRENT], NAME_POOLS
	mov	word ptr ds:[NAME_POOLS+2*POOL_STEP+PL_CURRENT], NAME_POOLS
	mov	word ptr ds:[NAME_POOLS+3*POOL_STEP+PL_CURRENT], NAME_POOLS
	mov	word ptr ds:[NAME_POOLS+4*POOL_STEP+PL_CURRENT], NAME_POOLS
	mov	word ptr ds:[NAME_POOLS+5*POOL_STEP+PL_CURRENT], NAME_POOLS
	mov	word ptr ds:[NAME_POOLS+6*POOL_STEP+PL_CURRENT], NAME_POOLS
	mov	word ptr ds:[NAME_POOLS+7*POOL_STEP+PL_CURRENT], NAME_POOLS
	mov	word ptr ds:[TYPE_REF_POOLS+PL_FREE], 0
	mov	word ptr ds:[TYPE_REF_POOLS+1*POOL_STEP+PL_FREE], 0
	mov	word ptr ds:[TYPE_REF_POOLS+PL_CURRENT], TYPE_REF_POOLS
	mov	word ptr ds:[TYPE_REF_POOLS+1*POOL_STEP+PL_CURRENT], TYPE_REF_POOLS
	mov	word ptr ds:[LIST_REF_POOLS+PL_FREE], 0
	mov	word ptr ds:[LIST_REF_POOLS+1*POOL_STEP+PL_FREE], 0
	mov	word ptr ds:[LIST_REF_POOLS+PL_CURRENT], LIST_REF_POOLS
	mov	word ptr ds:[LIST_REF_POOLS+1*POOL_STEP+PL_CURRENT], LIST_REF_POOLS
	mov	word ptr ds:[MODULE_POOLS+PL_FREE], 0
	mov	word ptr ds:[MODULE_POOLS+1*POOL_STEP+PL_FREE], 1
	mov	word ptr ds:[MODULE_POOLS+2*POOL_STEP+PL_FREE], 2
	mov	word ptr ds:[MODULE_POOLS+3*POOL_STEP+PL_FREE], 3
	mov	word ptr ds:[MODULE_POOLS+PL_CURRENT], MODULE_POOLS
	mov	word ptr ds:[MODULE_POOLS+1*POOL_STEP+PL_CURRENT], MODULE_POOLS
	mov	word ptr ds:[MODULE_POOLS+2*POOL_STEP+PL_CURRENT], MODULE_POOLS
	mov	word ptr ds:[MODULE_POOLS+3*POOL_STEP+PL_CURRENT], MODULE_POOLS
	mov	word ptr ds:[TYPE_POOLS+PL_FREE], 0
	mov	word ptr ds:[TYPE_POOLS+1*POOL_STEP+PL_FREE], 1
	mov	word ptr ds:[TYPE_POOLS+2*POOL_STEP+PL_FREE], 2
	mov	word ptr ds:[TYPE_POOLS+3*POOL_STEP+PL_FREE], 3
	mov	word ptr ds:[TYPE_POOLS+PL_CURRENT], TYPE_POOLS
	mov	word ptr ds:[TYPE_POOLS+1*POOL_STEP+PL_CURRENT], TYPE_POOLS
	mov	word ptr ds:[TYPE_POOLS+2*POOL_STEP+PL_CURRENT], TYPE_POOLS
	mov	word ptr ds:[TYPE_POOLS+3*POOL_STEP+PL_CURRENT], TYPE_POOLS
	mov	word ptr ds:[MEMBER_LIST_POOLS+PL_FREE], 0
	mov	word ptr ds:[MEMBER_LIST_POOLS+1*POOL_STEP+PL_FREE], 1
	mov	word ptr ds:[MEMBER_LIST_POOLS+2*POOL_STEP+PL_FREE], 2
	mov	word ptr ds:[MEMBER_LIST_POOLS+3*POOL_STEP+PL_FREE], 3
	mov	word ptr ds:[MEMBER_LIST_POOLS+PL_CURRENT], MEMBER_LIST_POOLS
	mov	word ptr ds:[MEMBER_LIST_POOLS+1*POOL_STEP+PL_CURRENT], MEMBER_LIST_POOLS
	mov	word ptr ds:[MEMBER_LIST_POOLS+2*POOL_STEP+PL_CURRENT], MEMBER_LIST_POOLS
	mov	word ptr ds:[MEMBER_LIST_POOLS+3*POOL_STEP+PL_CURRENT], MEMBER_LIST_POOLS
	ret
POOLS_OUT_OF_MEMORY:	call	FAIL_OUT_OF_MEMORY
; INIT_FOUR_POOLS: four pools for the list at DI (numbered 0..3).
INIT_FOUR_POOLS:	push	cx
	push	di
	mov	cx, 4
@@1:	call	SET_UP_POOL
	and	ax, ax
	jne	POOLS_OUT_OF_MEMORY
	add	di, 8
	loop	@@1
	pop	di
	mov	word ptr [di+PL_FREE], 0
	mov	word ptr [di+8+PL_FREE], 1
	mov	word ptr [di+10h+PL_FREE], 2
	mov	word ptr [di+18h+PL_FREE], 3
	mov	word ptr [di+PL_CURRENT], di
	mov	word ptr [di+8+PL_CURRENT], di
	mov	word ptr [di+10h+PL_CURRENT], di
	mov	word ptr [di+18h+PL_CURRENT], di
	pop	cx
	ret
; CLEAR_LIST_POOLS: empty the four pools of the list at DI.
CLEAR_LIST_POOLS:	mov	word ptr [di+PL_FREE], 0
	mov	word ptr [di+8+PL_FREE], 0
	mov	word ptr [di+10h+PL_FREE], 0
	mov	word ptr [di+18h+PL_FREE], 0
	ret
; FREE_FOUR_POOLS: give back the four pools of the list at DI.
FREE_FOUR_POOLS:	push	cx
	push	di
	mov	cx, 4
@@1:	push	cx
	call	TRIM_TABLE
	pop	cx
	add	di, 8
	loop	@@1
	pop	di
	pop	cx
	ret
; CLOSE_POOL: the pool SI of the four-pool table BX gets no more entries: its limit becomes its used part, and the
; next pool becomes the current one.
CLOSE_POOL:	push	ax
	push	si
	cmp	word ptr [si], 0
	je	@@2
	mov	ax, word ptr [si+PL_FREE]
	mov	word ptr [si], ax
	add	si, POOL_STEP
	mov	ax, bx
	add	ax, 4*POOL_STEP
	cmp	si, ax
	jb	@@1
	sub	si, POOL_STEP
@@1:	mov	word ptr [bx+PL_CURRENT], si
@@2:	pop	si
	pop	ax
	ret
; TRIM_TABLE: give back the unused tail of the table whose 8-byte record is at DI.
TRIM_TABLE:	push	si
	push	di
	cmp	word ptr [di], 0
	je	@@3
	mov	ax, word ptr [di+PL_FREE]
	mov	word ptr [di], ax
	lea	di, [di+PL_SEG]
	push	ds
	push	di
	and	ax, ax
	je	@@1
	push	ax
	OUTCALL	SETBLOCKSIZE
	jmp	@@2
@@1:	OUTCALL	DISPOSEBLOCK
@@2:	and	ax, ax
	jne	@@4
@@3:	pop	di
	pop	si
	ret
@@4:	call	FAIL_OUT_OF_MEMORY
; SHRINK_ALL_POOLS: trim every table (from the name pools to the sort list; four of them first keep 4 more bytes)
; and gather the free space.
SHRINK_ALL_POOLS:	cmp	byte ptr ds:[SHARE_DEBUG_TYPES], 1
	je	@@1
	add	word ptr ds:[NAME_POOLS+PL_FREE], 4
	add	word ptr ds:[NAME_POOLS+1*POOL_STEP+PL_FREE], 4
	add	word ptr ds:[NAME_POOLS+2*POOL_STEP+PL_FREE], 4
	add	word ptr ds:[NAME_POOLS+3*POOL_STEP+PL_FREE], 4
	add	word ptr ds:[NAME_POOLS+4*POOL_STEP+PL_FREE], 4
	add	word ptr ds:[NAME_POOLS+5*POOL_STEP+PL_FREE], 4
	add	word ptr ds:[NAME_POOLS+6*POOL_STEP+PL_FREE], 4
	add	word ptr ds:[NAME_POOLS+7*POOL_STEP+PL_FREE], 4
@@1:	mov	di, NAME_POOLS
	cmp	byte ptr ds:[SHARE_DEBUG_TYPES], 1
	jne	@@2
	add	di, 40h
@@2:	call	TRIM_TABLE
	add	di, 8
	cmp	di, MODREF_POOL
	jb	@@2
	OUTCALL	COMPACTHEAP
	ret
CODE_END
	end
