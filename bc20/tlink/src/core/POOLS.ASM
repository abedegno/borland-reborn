; /* target: ovr323 */ /* place: CODE0 ovr323:414D */ /* bcx place: CODE0 ovr323:4141 */ /* opts: /ml /m2 /dIDE */ (for BC.EXE: bc20/bc/tools/ideasm.py, for BCX.OVY: bc20/bcx/tools/ovycheck.py)
; POOLS.ASM: the pools of the tables: far-heap blocks that grow; the larger tables have four of them.
	include	LINKER.INC

CODE_BEGIN
; FAIL_POOL_FULL: DATA_REPORT, then fatal message 8.
FAIL_POOL_FULL:
ifdef	IDE3
	STOP	M_TABLE_LIMIT	; what follows is never reached
endif
	call	DATA_REPORT	;@054E0
ifdef	TC101
	call	FATAL_INLINE	;~047D3
	db	20, 'Table limit exceeded'	;~047D6
else
	xor	ax, ax	;@054E3
	push	ax	;@054E5
	mov	ax, M_TABLE_LIMIT	;@054E6
	push	ax	;@054E9
	call	FATAL	;@054EA
endif
; ALLOC_FROM_POOL: [bp+PA_SIZE] (a stacked word) bytes from the pool whose POOL_REC is DI:
; ES:DI = PL_SEG:PL_FREE, PL_FREE advanced; the pool's block is grown (GROW_POOL) when
; the space passes PL_LIMIT. Carry set, nothing taken, when the pool would reach FF80h bytes.
; ALLOC_FROM_POOL frame: push bp / mov bp,sp, no locals; ret 2. Each caller pushes the byte count.
PA_SIZE	equ	4	; argument: bytes to allocate
ALLOC_FROM_POOL:	push	bp	;@054ED
	mov	bp, sp	;@054EE
	push	si	;@054F0
	mov	si, di	;@054F1
	mov	di, 0FF80h	;@054F3
	sub	di, word ptr [bp+PA_SIZE]	;@054F6
	cmp	di, word ptr [si+PL_FREE]	;@054F9
	jbe	@@2	;@054FC
ifdef	IDE
	push	si	;+416B
	lea	si, [si+4]	;+416C
	call	TOUCH_HEAP_BLOCK	;+416F
	pop	si	;+4172
endif
@@1:	les	di, dword ptr [si+PL_FREE]	;@054FE
	add	di, word ptr [bp+PA_SIZE]	;@05501
	cmp	di, word ptr [si]	;@05504
	jbe	@@3	;@05506
	call	GROW_POOL	;@05508
	jmp	@@1	;@0550B
@@2:	stc	;@0550D
	jmp	short @@4	;@0550E
@@3:	xchg	word ptr [si+PL_FREE], di	;@05510
	clc	;@05513
@@4:	pop	si	;@05514
	pop	bp	;@05515
	ret	2	;@05516
; POOL_ALLOC_CHAIN: the slow path of a 4-pool table's allocation: DI is the end the caller
; computed (PL_FREE+size, past PL_LIMIT) for the current record BX, so the size is
; DI-[BX+PL_FREE]. ALLOC_FROM_POOL from BX, or when it is full from the next record (8 bytes on, up
; to the fourth), which becomes the first record's PL_CURRENT. ES:DI the space; carry when the
; fourth pool is full too.
POOL_ALLOC_CHAIN:	push	si	;@05519
	mov	si, bx	;@0551A
	mov	bx, word ptr [si+PL_FREE]	;@0551C
	sub	di, bx	;@0551F
	push	di	;@05521
	jmp	short @@2	;@05522
@@1:	mov	bx, word ptr [si+PL_CURRENT]	;@05524
	push	bx	;@05527
	add	bx, 18h	;@05528
	cmp	bx, si	;@0552B
	pop	bx	;@0552D
	je	@@5	;@0552E
	add	si, 8	;@05530
	mov	word ptr [bx+PL_CURRENT], si	;@05533
@@2:	push	di	;@05536
	mov	di, si	;@05537
	call	ALLOC_FROM_POOL	;@05539
	jae	@@3	;@0553C
	pop	di	;@0553E
	push	di	;@0553F
	jmp	@@1	;@05540
@@3:	clc	;@05542
@@4:	pop	si	;@05543
	pop	si	;@05544
	ret	;@05545
@@5:	stc	;@05546
	jmp	@@4	;@05547
; PRINT_HEX_PAIR: print two hex words separated by ", " and end the line (nothing calls this
; entry).
PRINT_HEX_PAIR:	call	WRITE_HEXWORD	;@05549
	call	PUT_INLINE	;@0554C
ifdef	IDE
	add	ch, byte ptr [si]	;+41C4
	and	byte ptr [bp+si+58h], bl	;+41C6
else
	db	2, 2Ch, 20h	;@0554F
	pop	dx	;@05552
	pop	ax	;@05553
endif
	push	dx	;@05554
	call	WRITE_HEXWORD	;@05555
	call	END_LINE	;@05558
	ret	;@0555B
; DATA_REPORT: put "Internal linker data" and then a line for each pool record from the name pools to the word table of names
; (PL_LIMIT, PL_FREE, PL_SEG, PL_CURRENT in hex) in the output buffer.
ifdef	TC101
DATA_REPORT:
else
DATA_REPORT:	push	ax	;@0555C
	push	bx	;@0555D
	push	cx	;@0555E
	push	dx	;@0555F
	push	si	;@05560
	push	di	;@05561
endif
	mov	di, word ptr ds:[OUTPUT_POINTER]	;@05562
	call	END_LINE	;@05566
	call	PUT_INLINE	;@05569
ifdef	TC101
	db	20, 'Linker internal Data'	;~04864
else
	db	14h, 'Internal linker data'	;@0556C
endif
	call	END_LINE	;@05581
ifdef	TC101
	call	PUT_INLINE	;~0487C
	db	4, 'TEXT'	;~0487F
	call	PUT_INLINE	;~04884
	db	2, 9, 9	;~04887
	mov	ax, word ptr ds:[NAME_POOL_TOP-2]	;~0488A
	sub	dx, dx	;~0488D
	add	ax, word ptr ds:[NAME_POOL_TOP-2+8]	;~0488F
	adc	dl, dh	;~04893
	add	ax, word ptr ds:[NAME_POOL_TOP-2+10h]	;~04895
	adc	dl, dh	;~04899
	add	ax, word ptr ds:[NAME_POOL_TOP-2+18h]	;~0489B
	adc	dl, dh	;~0489F
	push	ax	;~048A1
	xchg	dx, ax	;~048A2
	call	PRINT_HEX_PAIR	;~048A3
else
	mov	bx, NAME_POOL_TOP-2	;@05584
@@1:	mov	ax, word ptr [bx]	;@05587
	call	WRITE_HEXWORD	;@05589
endif
	call	PUT_INLINE	;@0558C
ifdef	TC101
	db	4, 'PUBS'	;~048A9
	call	PUT_INLINE	;~048AE
	db	2, 9, 9	;~048B1
	mov	ax, word ptr ds:[SYMBOL_POOL0_FREE-2]	;~048B4
	sub	dx, dx	;~048B7
	add	ax, word ptr ds:[SYMBOL_POOL_CURRENT+2]	;~048B9
	adc	dl, dh	;~048BD
	add	ax, word ptr ds:[SYMBOL_POOL1_BASE+2]	;~048BF
	adc	dl, dh	;~048C3
	add	ax, word ptr ds:[SYMBOL_POOL2_BASE+2]	;~048C5
	adc	dl, dh	;~048C9
	push	ax	;~048CB
	xchg	dx, ax	;~048CC
	call	PRINT_HEX_PAIR	;~048CD
else
	db	1, 20h	;@0558F
	mov	ax, word ptr [bx+PL_FREE]	;@05591
	call	WRITE_HEXWORD	;@05594
endif
	call	PUT_INLINE	;@05597
ifdef	TC101
	db	2, 'LS'	;~048D3
	call	PUT_INLINE	;~048D6
	db	2, 9, 9	;~048D9
	nop	;~048DC
	push	word ptr ds:[SEGDEF_TABLE_END]	;~048DD
	mov	ax, word ptr ds:[SYMBOL_POOL3_BASE+2]	;~048E1
	call	PRINT_HEX_PAIR	;~048E4
else
	db	1, 20h	;@0559A
	mov	ax, word ptr [bx+PL_SEG]	;@0559C
	call	WRITE_HEXWORD	;@0559F
endif
	call	PUT_INLINE	;@055A2
ifdef	TC101
	db	3, 'EXT'	;~048EA
	call	PUT_INLINE	;~048EE
	db	2, 9, 9	;~048F1
	nop	;~048F4
	push	word ptr ds:[EXTERN_TABLE_END]	;~048F5
	mov	ax, word ptr ds:[EXTERN_TABLE_LIMIT]	;~048F9
	call	PRINT_HEX_PAIR	;~048FC
	call	PUT_INLINE	;~048FF
	db	1, 4Dh	;~04902
	call	PUT_INLINE	;~04904
	db	2, 9, 9	;~04907
	nop	;~0490A
	push	word ptr ds:[CURRENT_MODULE_NUMBER]	;~0490B
	mov	ax, word ptr ds:[CURRENT_MODULE_NUMBER-2]	;~0490F
	call	PRINT_HEX_PAIR	;~04912
	call	PUT_INLINE	;~04915
	db	5, 'PSEGS'	;~04918
	call	PUT_INLINE	;~0491E
	db	2, 9, 9	;~04921
	nop	;~04924
	push	word ptr ds:[GROUP_TABLE_END]	;~04925
	mov	ax, word ptr ds:[GROUP_TABLE_END-2]	;~04929
	call	PRINT_HEX_PAIR	;~0492C
	call	PUT_INLINE	;~0492F
	db	4, 'PERM'	;~04932
	call	PUT_INLINE	;~04937
	db	2, 9, 9	;~0493A
	nop	;~0493D
	push	word ptr ds:[SORT_LIST_END]	;~0493E
	mov	ax, word ptr ds:[SORT_LIST_END-2]	;~04942
	call	PRINT_HEX_PAIR	;~04945
else
	db	1, 20h	;@055A5
	mov	ax, word ptr [bx+PL_CURRENT]	;@055A7
	call	WRITE_HEXWORD	;@055AA
	call	END_LINE	;@055AD
	add	bx, 8	;@055B0
	cmp	bx, IMAGE_PAGE_SEGS	;@055B3
	jb	@@1	;@055B7
endif
	mov	word ptr ds:[OUTPUT_POINTER], di	;@055B9
ifndef	TC101
	pop	di	;@055BD
	pop	si	;@055BE
	pop	dx	;@055BF
	pop	cx	;@055C0
	pop	bx	;@055C1
	pop	ax	;@055C2
endif
	ret	;@055C3
; GROW_POOL: (ALLOC_FROM_POOL) enlarge the pool whose POOL_REC is SI: PL_LIMIT becomes
; 2*limit+80h, or limit+1000h from F80h on, and the block at PL_SEG is resized
; (RESIZE_POOL_BLOCK). FAIL_OUT_OF_MEMORY when the limit is already FF80h or the resize fails.
GROW_POOL:	push	ax	;@055C4
	push	bx	;@055C5
	push	cx	;@055C6
	push	dx	;@055C7
	push	di	;@055C8
	push	si	;@055C9
	push	bp	;@055CA
	mov	ax, word ptr [si]	;@055CB
	cmp	ax, 0FF80h	;@055CD
	jae	@@3	;@055D0
	cmp	ax, DATA_BUFFER_STEP-80h	;@055D2
	jae	@@1	;@055D5
	add	ax, ax	;@055D7
	add	ax, 80h	;@055D9
	jmp	short @@2	;@055DC
@@1:	add	ax, DATA_BUFFER_STEP	;@055DE
@@2:	mov	di, ax	;@055E1
	xchg	word ptr [si], di	;@055E3
	push	ds	;@055E5
	lea	si, [si+PL_SEG]	;@055E6
	push	si	;@055E9
	push	ax	;@055EA
	push	ds	;@055EB
	push	si	;@055EC
	OUTCALL	HEAP_MODE_SET_BIT13	;@055ED
	OUTCALL	RESIZE_POOL_BLOCK	;@055F2
	and	ax, ax	;@055F7
	jne	@@3	;@055F9
	pop	bp	;@055FB
	pop	si	;@055FC
	pop	di	;@055FD
	pop	dx	;@055FE
	pop	cx	;@055FF
	pop	bx	;@05600
	pop	ax	;@05601
	ret	;@05602
@@3:	jmp	FAIL_OUT_OF_MEMORY	;@05603
; SET_UP_POOL: a new 80h-byte pool in the far heap (POOL_INIT) for the list at DI.
ifdef	TC101
SET_UP_POOL:
else
SET_UP_POOL:	push	cx	;@05606
endif
	push	di	;@05607
	mov	word ptr [di+PL_FREE], 0	;@05608
	mov	ax, 80h	;@0560D
	mov	word ptr [di], ax	;@05610
	add	di, 4	;@05612
	push	ds	;@05615
	push	di	;@05616
ifdef	IDE
	push	ds	;+42AE
	push	di	;+42AF
endif
	push	ax	;@05617
	OUTCALL	POOL_INIT	;@05618
ifdef	IDE
	OUTCALL	HEAP_MODE_SET_BIT5	;+42C7
endif
	pop	di	;@0561D
ifndef	TC101
	pop	cx	;@0561E
endif
	ret	;@0561F
; INIT_ALL_POOLS: a far-heap pool (SET_UP_POOL) for each pool record from the name pools to the sort list; then for the
; 4-pool name, module and symbol tables start the pools' PL_FREE so a
; handle's low two bits pick its pool (0..3; names 2..5), and point each PL_CURRENT at the
; table's first record. POOLS_OUT_OF_MEMORY when a pool cannot be made.
INIT_ALL_POOLS:	mov	di, NAME_POOL_TOP-2	;@05620
@@1:	call	SET_UP_POOL	;@05623
	and	ax, ax	;@05626
ifdef	TC101
	jne	POOLS_OUT_OF_MEMORY	;~049AF
else
	je	@@2	;@05628
	jmp	POOLS_OUT_OF_MEMORY	;@0562A
endif
@@2:	add	di, 8	;@0562D
	cmp	di, MODREF_TABLE_SIZE-10	;@05630
	jbe	@@1	;@05634
	mov	word ptr ds:[SYMBOL_POOL0_FREE], 0	;@05636
	mov	word ptr ds:[SYMBOL_POOL1_FREE], 1	;@0563C
	mov	word ptr ds:[SYMBOL_POOL2_FREE], 2	;@05642
	mov	word ptr ds:[SYMBOL_POOL3_FREE], 3	;@05648
	mov	word ptr ds:[SYMBOL_POOL_CURRENT], SYMBOL_POOL0_FREE-2	;@0564E
	mov	word ptr ds:[SYMBOL_POOL1_BASE], SYMBOL_POOL0_FREE-2	;@05654
	mov	word ptr ds:[SYMBOL_POOL2_BASE], SYMBOL_POOL0_FREE-2	;@0565A
	mov	word ptr ds:[SYMBOL_POOL3_BASE], SYMBOL_POOL0_FREE-2	;@05660
	mov	word ptr ds:[NAME_POOL_TOP], 2	;@05666
	mov	word ptr ds:[NAME_POOL_TOP+8], 3	;@0566C
	mov	word ptr ds:[NAME_POOL_TOP+16], 4	;@05672
	mov	word ptr ds:[NAME_POOL_TOP+24], 5	;@05678
	mov	word ptr ds:[NAME_LIST_CURRENT_POOL], NAME_POOL_TOP-2	;@0567E
	mov	word ptr ds:[NAME_LIST_CURRENT_POOL+8], NAME_POOL_TOP-2	;@05684
	mov	word ptr ds:[NAME_LIST_CURRENT_POOL+16], NAME_POOL_TOP-2	;@0568A
	mov	word ptr ds:[NAME_LIST_CURRENT_POOL+24], NAME_POOL_TOP-2	;@05690
ifndef	TC101
	mov	word ptr ds:[MODULE_POOL_TOP], 0	;@05696
	mov	word ptr ds:[MODULE_POOL1_FREE], 1	;@0569C
	mov	word ptr ds:[MODULE_POOL2_FREE], 2	;@056A2
	mov	word ptr ds:[MODULE_POOL3_FREE], 3	;@056A8
	mov	word ptr ds:[MODULE_LIST_CURRENT_POOL], MODULE_POOLS	;@056AE
	mov	word ptr ds:[MODULE_POOL1_BASE], MODULE_POOLS	;@056B4
	mov	word ptr ds:[MODULE_POOL2_BASE], MODULE_POOLS	;@056BA
	mov	word ptr ds:[MODULE_POOL3_BASE], MODULE_POOLS	;@056C0
endif
	ret	;@056C6
; POOLS_OUT_OF_MEMORY: a pool could not be made: FAIL_OUT_OF_MEMORY.
POOLS_OUT_OF_MEMORY:	jmp	FAIL_OUT_OF_MEMORY	;@056C7
ifndef	TC101
; INIT_FOUR_POOLS: four pools for the list at DI (numbered 0..3).
INIT_FOUR_POOLS:	push	cx	;@056CA
	push	di	;@056CB
	mov	cx, 4	;@056CC
@@1:	call	SET_UP_POOL	;@056CF
	and	ax, ax	;@056D2
	jne	POOLS_OUT_OF_MEMORY	;@056D4
	add	di, 8	;@056D6
	loop	@@1	;@056D9
	pop	di	;@056DB
	mov	word ptr [di+PL_FREE], 0	;@056DC
	mov	word ptr [di+8+PL_FREE], 1	;@056E1
	mov	word ptr [di+10h+PL_FREE], 2	;@056E6
	mov	word ptr [di+18h+PL_FREE], 3	;@056EB
	mov	word ptr [di+PL_CURRENT], di	;@056F0
	mov	word ptr [di+8+PL_CURRENT], di	;@056F3
	mov	word ptr [di+10h+PL_CURRENT], di	;@056F6
	mov	word ptr [di+18h+PL_CURRENT], di	;@056F9
	pop	cx	;@056FC
	ret	;@056FD
; CLEAR_LIST_POOLS: empty the four pools of the list at DI.
CLEAR_LIST_POOLS:	mov	word ptr [di+PL_FREE], 0	;@056FE
	mov	word ptr [di+8+PL_FREE], 0	;@05703
	mov	word ptr [di+10h+PL_FREE], 0	;@05708
	mov	word ptr [di+18h+PL_FREE], 0	;@0570D
	ret	;@05712
; FREE_FOUR_POOLS: give back the four pools of the list at DI.
FREE_FOUR_POOLS:	push	cx	;@05713
	push	di	;@05714
	mov	cx, 4	;@05715
@@1:	push	cx	;@05718
	call	TRIM_TABLE	;@05719
	pop	cx	;@0571C
	add	di, 8	;@0571D
	loop	@@1	;@05720
	pop	di	;@05722
	pop	cx	;@05723
	ret	;@05724
endif
; TRIM_TABLE: give back the unused tail of the table whose 8-byte record is at DI.
TRIM_TABLE:	push	si	;@05725
	push	di	;@05726
	cmp	word ptr [di], 0	;@05727
	je	@@3	;@0572A
	mov	ax, word ptr [di+PL_FREE]	;@0572C
	mov	word ptr [di], ax	;@0572F
	lea	di, [di+PL_SEG]	;@05731
	push	ds	;@05734
	push	di	;@05735
	and	ax, ax	;@05736
	je	@@1	;@05738
	push	ax	;@0573A
	OUTCALL	RESIZE_POOL_BLOCK	;@0573B
	jmp	short @@2	;@05740
@@1:	OUTCALL	FREE_HANDLE_BLOCK	;@05742
@@2:	and	ax, ax	;@05747
	jne	@@4	;@05749
@@3:	pop	di	;@0574B
	pop	si	;@0574C
	ret	;@0574D
@@4:	jmp	FAIL_OUT_OF_MEMORY	;@0574E
; SHRINK_ALL_POOLS: trim every table (from the name pools to the sort list; four of them first keep 4 more bytes)
; and gather the free space.
ifdef	TC101
SHRINK_ALL_POOLS:	add	word ptr ds:[NAME_POOL_TOP], 2	;~04A4A
	add	word ptr ds:[NAME_POOL_TOP+8], 2	;~04A4F
	add	word ptr ds:[NAME_POOL_TOP+16], 2	;~04A54
	add	word ptr ds:[NAME_POOL_TOP+24], 2	;~04A59
else
SHRINK_ALL_POOLS:	add	word ptr ds:[NAME_POOL_TOP], 4	;@05751
	add	word ptr ds:[NAME_POOL_TOP+8], 4	;@05756
	add	word ptr ds:[NAME_POOL_TOP+16], 4	;@0575B
	add	word ptr ds:[NAME_POOL_TOP+24], 4	;@05760
endif
	mov	di, NAME_POOL_TOP-2	;@05765
@@1:	call	TRIM_TABLE	;@05768
	add	di, 8	;@0576B
	cmp	di, MODREF_TABLE_SIZE-10	;@0576E
	jbe	@@1	;@05772
	OUTCALL	GATHER_ALL_FREE_SPACE	;@05774
	ret	;@05779
CODE_END
	end
