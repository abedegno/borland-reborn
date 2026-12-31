; POOLS.ASM: the pools of the tables: far-heap blocks that grow; the larger tables have four of them.
	include	LINKER.INC

PA_SIZE	equ	4	; argument: bytes to allocate

CODE_BEGIN
sub_6240:	call	DATA_REPORT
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
sub_62A9:	push	si
	mov	si, bx
	mov	bx, word ptr [si+2]
	sub	di, bx
	push	di
	jmp	@@2
@@1:	mov	bx, word ptr [si+6]
	push	bx
	add	bx, 38h
	cmp	bx, si
	pop	bx
	je	@@5
	add	si, 8
	mov	word ptr [bx+6], si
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
sub_62D9:	push	si
	mov	si, bx
	push	word ptr [si]
	mov	bx, word ptr [si+2]
	sub	di, bx
	push	di
	jmp	@@2
@@1:	mov	bx, word ptr [si+6]
	push	bx
	add	bx, 8
	cmp	bx, si
	pop	bx
	je	@@5
	mov	ax, word ptr [bx]
	push	ax
	sub	ax, word ptr [bx+2]
	sub	di, ax
	pop	ax
	mov	word ptr [bx+2], ax
	add	si, 8
	mov	word ptr [bx+6], si
@@2:	push	di
	mov	di, si
	call	ALLOC_FROM_POOL
	jae	@@3
	pop	di
	pop	ax
	push	ax
	push	bp
	mov	bp, sp
	mov	word ptr [bp+2], 0
	pop	bp
	push	di
	jmp	@@1
@@3:	pop	ax
	pop	di
	mov	cx, word ptr [si]
	sub	cx, di
	shr	cx, 1
	mov	ax, -1
	repne	stosw
	mov	di, word ptr [si+2]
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
sub_6337:	mov	bx, word ptr [si+6]
	cmp	ax, 7FC0h
	jb	@@1
	cmp	cx, 7FC0h
	jb	@@2
	sub	cx, 7FC0h
	shl	cx, 1
	mov	word ptr [bx+2], cx
	ret
@@1:	shl	cx, 1
	mov	word ptr [bx+2], cx
	ret
@@2:	mov	word ptr [bx+2], 0
	sub	bx, 8
	mov	word ptr [bx+6], bx
	shl	cx, 1
	mov	word ptr [bx+2], cx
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
	mov	bx, NAME_POOL_TOP-2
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
; (RESIZE_POOL_BLOCK). FAIL_OUT_OF_MEMORY when the limit is already FF80h or the resize fails.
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
	call	far ptr LOADBLOCK
	call	far ptr SETBLOCKSIZE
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
; SET_UP_POOL: a new 80h-byte pool in the far heap (POOL_INIT) for the list at DI.
SET_UP_POOL:	push	cx
	push	di
	mov	word ptr [di+PL_FREE], 0
	mov	ax, 80h
	mov	word ptr [di], ax
	add	di, 4
	push	ds
	push	di
	push	ax
	call	far ptr NEWBLOCK
	pop	di
	pop	cx
	ret
sub_643D:	call	SET_UP_POOL
	call	sub_644D
	add	di, 8
	call	SET_UP_POOL
	call	sub_644D
	ret
sub_644D:	push	di
	mov	es, word ptr [di+4]
	mov	cx, word ptr [di]
	shr	cx, 1
	mov	ax, -1
	xor	di, di
	repne	stosw
	pop	di
	ret
; INIT_ALL_POOLS: a far-heap pool (SET_UP_POOL) for each pool record from the name pools to the sort list; then for the
; 4-pool name, module and symbol tables start the pools' PL_FREE so a
; handle's low two bits pick its pool (0..3; names 2..5), and point each PL_CURRENT at the
; table's first record. POOLS_OUT_OF_MEMORY when a pool cannot be made.
INIT_ALL_POOLS:	mov	di, NAME_POOL_TOP-2
@@1:	call	SET_UP_POOL
	and	ax, ax
	je	@@2
	jmp	POOLS_OUT_OF_MEMORY
@@2:	add	di, 8
	cmp	di, 9D6h
	jb	@@1
	mov	word ptr ds:[SYMBOL_POOL0_FREE], 0
	mov	word ptr ds:[SYMBOL_POOL1_FREE], 1
	mov	word ptr ds:[SYMBOL_POOL2_FREE], 2
	mov	word ptr ds:[SYMBOL_POOL3_FREE], 3
	mov	word ptr ds:[SYMBOL_POOL_CURRENT], SYMBOL_POOL0_FREE-2
	mov	word ptr ds:[SYMBOL_POOL1_BASE], SYMBOL_POOL0_FREE-2
	mov	word ptr ds:[SYMBOL_POOL2_BASE], SYMBOL_POOL0_FREE-2
	mov	word ptr ds:[SYMBOL_POOL3_BASE], SYMBOL_POOL0_FREE-2
	mov	word ptr ds:[NAME_POOL_TOP], 8
	mov	word ptr ds:[V_08D0], 9
	mov	word ptr ds:[V_08D8], 0Ah
	mov	word ptr ds:[V_08E0], 0Bh
	mov	word ptr ds:[V_08E8], 0Ch
	mov	word ptr ds:[V_08F0], 0Dh
	mov	word ptr ds:[V_08F8], 0Eh
	mov	word ptr ds:[V_0900], 0Fh
	mov	word ptr ds:[NAME_POOL_SEGMENTS+2], 8C6h
	mov	word ptr ds:[V_08D4], 8C6h
	mov	word ptr ds:[V_08DC], 8C6h
	mov	word ptr ds:[V_08E4], 8C6h
	mov	word ptr ds:[V_08EC], 8C6h
	mov	word ptr ds:[V_08F4], 8C6h
	mov	word ptr ds:[V_08FC], 8C6h
	mov	word ptr ds:[V_0904], 8C6h
	mov	word ptr ds:[V_0A08], 0
	mov	word ptr ds:[V_0A10], 0
	mov	word ptr ds:[V_0A0C], 0A06h
	mov	word ptr ds:[V_0A14], 0A06h
	mov	word ptr ds:[V_0A18], 0
	mov	word ptr ds:[V_0A20], 0
	mov	word ptr ds:[V_0A1C], 0A16h
	mov	word ptr ds:[V_0A24], 0A16h
	mov	word ptr ds:[MODULE_POOL_TOP], 0
	mov	word ptr ds:[V_0910], 1
	mov	word ptr ds:[MODULE_POOL2_FREE], 2
	mov	word ptr ds:[V_0920], 3
	mov	word ptr ds:[MODULE_LIST_CURRENT_POOL], 906h
	mov	word ptr ds:[V_0914], 906h
	mov	word ptr ds:[V_091C], 906h
	mov	word ptr ds:[V_0924], 906h
	mov	word ptr ds:[V_0948], 0
	mov	word ptr ds:[V_0950], 1
	mov	word ptr ds:[V_0958], 2
	mov	word ptr ds:[V_0960], 3
	mov	word ptr ds:[NAME_LIST_CURRENT_POOL], 946h
	mov	word ptr ds:[NAME_LIST_CURRENT_POOL+8], 946h
	mov	word ptr ds:[NAME_LIST_CURRENT_POOL+16], 946h
	mov	word ptr ds:[NAME_LIST_CURRENT_POOL+24], 946h
	mov	word ptr ds:[V_0968], 0
	mov	word ptr ds:[MODULE_POOL1_FREE], 1
	mov	word ptr ds:[V_0978], 2
	mov	word ptr ds:[MODULE_POOL3_FREE], 3
	mov	word ptr ds:[V_096C], 966h
	mov	word ptr ds:[MODULE_POOL1_BASE], 966h
	mov	word ptr ds:[MODULE_POOL2_BASE], 966h
	mov	word ptr ds:[MODULE_POOL3_BASE], 966h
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
sub_6623:	push	ax
	push	si
	cmp	word ptr [si], 0
	je	@@2
	mov	ax, word ptr [si+2]
	mov	word ptr [si], ax
	add	si, 8
	mov	ax, bx
	add	ax, 20h
	cmp	si, ax
	jb	@@1
	sub	si, 8
@@1:	mov	word ptr [bx+6], si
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
	call	far ptr SETBLOCKSIZE
	jmp	@@2
@@1:	call	far ptr DISPOSEBLOCK
@@2:	and	ax, ax
	jne	@@4
@@3:	pop	di
	pop	si
	ret
@@4:	call	FAIL_OUT_OF_MEMORY
SHRINK_ALL_POOLS:	cmp	byte ptr ds:[NE_SEGMENT_ALIGNMENT+2], 1
	je	@@1
; SHRINK_ALL_POOLS: trim every table (from the name pools to the sort list; four of them first keep 4 more bytes)
; and gather the free space.
	add	word ptr ds:[NAME_POOL_TOP], 4
	add	word ptr ds:[NAME_POOL_TOP+8], 4
	add	word ptr ds:[NAME_POOL_TOP+16], 4
	add	word ptr ds:[NAME_POOL_TOP+24], 4
	add	word ptr ds:[V_08E8], 4
	add	word ptr ds:[V_08F0], 4
	add	word ptr ds:[V_08F8], 4
	add	word ptr ds:[V_0900], 4
@@1:	mov	di, NAME_POOL_TOP-2
	cmp	byte ptr ds:[NE_SEGMENT_ALIGNMENT+2], 1
	jne	@@2
	add	di, 40h
@@2:	call	TRIM_TABLE
	add	di, 8
	cmp	di, 9D6h
	jb	@@2
	call	far ptr COMPACTHEAP
	ret
CODE_END
	end
