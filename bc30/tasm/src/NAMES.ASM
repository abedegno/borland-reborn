; NAMES.ASM: the table of names in memory (SYMBOLS_INIT, ALLOC_HASH_TABLE), the search for a name
; (FIND_OR_ADD_SYMBOL) and the keywords put into it (LOAD_KEYWORDS); then the program's entry, which
; makes DGROUP the data and the stack before the command line is read.
	.286
	locals
	include	RECORDS.INC
	include	CONST.INC
	include	ERRNUM.INC
	public	ALLOC_HASH_TABLE, FIND_KEYWORDS, FIND_OR_ADD_SYMBOL, FIND_SYMBOL_OR_NUMBER
	public	FREE_HASH_TABLE, LOAD_KEYWORDS, L_C0F9B_1A11, L_C0F9B_1A20, L_C0F9B_1A5B, L_C0F9B_1AA1
	public	PUSH_SOURCE, RECLAIM_SYMBOL_POOLS, SYMBOLS_INIT, sub_C0F9B_1949, sub_C0F9B_1A1B
CODE0	segment byte public 'CODE'
	extrn	sub_CODE0_0070:far, sub_CODE0_0081:far, sub_CODE0_1C8C:far
	extrn	sub_CODE0_1D12:far, sub_CODE0_30E5:far, sub_CODE0_3170:far
CODE0	ends
C0F9B	segment byte public 'CODE'
	extrn	ALLOC_BLOCK:far, ALLOC_EXACT:far, FREE_BLOCK:far, HANDLE_ADDRESS:far
C0F9B	ends
	extrn	HASH_SLOTS_LEFT:abs, HASH_SLOT_MASK:abs, HASH_TABLE_PARAS:abs, HASH_TABLE_SEG:abs
	extrn	HASH_TABLE_SLOTS:abs, LEXER_FLAGS:abs, MODEL_AND_LANGUAGE:abs, NAME_BUFFER:abs
	extrn	SIGNIFICANT_LENGTH:abs, SIGNIFICANT_NAME_END:abs, SYMBOL_DATA_POOL_LEFT:abs
	extrn	SYMBOL_DATA_POOL_NEXT:abs, SYMBOL_POOL_LEFT:abs, SYMBOL_POOL_NEXT:abs, V_4308:abs
CODE0	segment byte public 'CODE'
	assume	cs:CODE0
CODE0	ends
C0F9B	segment byte public 'CODE'
	assume	cs:C0F9B
; SYMBOLS_INIT: clear the symbol tables' state before a source file is assembled (ASSEMBLE_INIT):
; the symbol and symbol data pools, the hash table, LEXER_FLAGS and the pointer type caches. It
; also keeps the significant name length (/mv) within 15..255 and sets SIGNIFICANT_NAME_END from
; it.
SYMBOLS_INIT:	xor	ax, ax
	mov	word ptr ds:[SYMBOL_POOL_LEFT], ax
	mov	word ptr ds:[SYMBOL_DATA_POOL_LEFT], ax
	mov	word ptr ds:[HASH_TABLE_SEG], ax
	mov	byte ptr ds:[LEXER_FLAGS], al
	mov	ax, word ptr ds:[SIGNIFICANT_LENGTH]
	cmp	ax, 0Fh
	jae	@@1
	mov	ax, 0Fh
@@1:	cmp	ax, 100h
	jb	@@2
	mov	ax, 0FFh
@@2:	mov	word ptr ds:[SIGNIFICANT_LENGTH], ax
	add	ax, NAME_BUFFER
	mov	word ptr ds:[SIGNIFICANT_NAME_END], ax
	retf
; FREE_HASH_TABLE: free the symbol hash table (HASH_TABLE_SEG, HASH_TABLE_PARAS paragraphs).
FREE_HASH_TABLE:	mov	ax, word ptr ds:[HASH_TABLE_SEG]
	and	ax, ax
	je	@@1
	mov	dx, word ptr ds:[HASH_TABLE_PARAS]
	call	far ptr FREE_BLOCK
@@1:	retf
; ALLOC_HASH_TABLE: the symbol hash table made for the size from /kh (AX, kept between 1000 and
; 32767): the slot count is the power of two above AX's top bit (HASH_TABLE_SLOTS,
; HASH_SLOTS_LEFT), its byte-offset mask goes to HASH_SLOT_MASK, and the table (slots/8 paragraphs,
; ALLOC_EXACT) is allocated at HASH_TABLE_SEG and cleared.
ALLOC_HASH_TABLE:	cmp	ax, 3E8h
	jae	@@1
	mov	ax, 3E8h
@@1:	cmp	ax, 7FFFh
	jb	@@2
	mov	ax, 7FFFh
@@2:	mov	cl, 0FFh
@@3:	inc	cl
	shl	ax, 1
	jae	@@3
	mov	ax, 0FFFFh
	shr	ax, cl
	mov	word ptr ds:[HASH_SLOT_MASK], ax
	shl	word ptr ds:[HASH_SLOT_MASK], 1
	inc	ax
	mov	word ptr ds:[HASH_TABLE_SLOTS], ax
	mov	word ptr ds:[HASH_SLOTS_LEFT], ax
	shr	ax, 1
	shr	ax, 1
	shr	ax, 1
	mov	word ptr ds:[HASH_TABLE_PARAS], ax
	call	far ptr ALLOC_EXACT
	mov	word ptr ds:[HASH_TABLE_SEG], ax
	mov	cx, word ptr ds:[HASH_TABLE_SLOTS]
	mov	es, word ptr ds:[HASH_TABLE_SEG]
	xor	ax, ax
	mov	bx, ax
@@4:	mov	word ptr es:[bx], ax
	inc	bx
	inc	bx
	loop	@@4
	retf
; RECLAIM_SYMBOL_POOLS: RECLAIM_MEMORY's step: the unused rest of the symbol data pool given back,
; or else the symbol block pool's (carry when neither has any left).
RECLAIM_SYMBOL_POOLS:	mov	dx, word ptr ds:[SYMBOL_DATA_POOL_LEFT]
	and	dx, dx
	je	@@1
	mov	word ptr ds:[SYMBOL_DATA_POOL_LEFT], 0
	mov	ax, word ptr ds:[SYMBOL_DATA_POOL_NEXT]
	call	far ptr FREE_BLOCK
	clc
	retf
@@1:	mov	dx, word ptr ds:[SYMBOL_POOL_LEFT]
	and	dx, dx
	je	@@2
	mov	word ptr ds:[SYMBOL_POOL_LEFT], 0
	mov	ax, word ptr ds:[SYMBOL_POOL_NEXT]
	call	far ptr FREE_BLOCK
	clc
	retf
@@2:	stc
	retf
FIND_SYMBOL_OR_NUMBER:	mov	al, byte ptr [bx]
	cmp	al, 30h
	jb	FIND_OR_ADD_SYMBOL
	cmp	al, 39h
	ja	FIND_OR_ADD_SYMBOL
PUSH_SOURCE:	call	far ptr FIND_OR_ADD_SYMBOL
	mov	ax, dx
	mov	es, ax
	mov	byte ptr es:[7], 0Bh
	retf
FIND_OR_ADD_SYMBOL:	push	si
	call	far ptr sub_CODE0_30E5
	jb	@@1
	mov	dx, word ptr es:[bp]
	mov	es, dx
	mov	ax, word ptr es:[0Ch]
	pop	si
	retf
@@1:	call	far ptr sub_CODE0_1D12
	xor	dx, dx
	call	far ptr sub_CODE0_3170
	pop	si
	retf
sub_C0F9B_1949:	mov	bx, si
	call	far ptr FIND_OR_ADD_SYMBOL
	mov	es, dx
	xor	cx, cx
	mov	al, byte ptr es:[SYM_KIND]
	and	al, KIND_MASK
	jne	@@1
	or	byte ptr es:[UNDEF_FLAGS], 2
	stc
	retf
@@1:	cmp	al, 1
	je	@@2
	stc
	retf
@@2:	call	far ptr sub_CODE0_1C8C
	mov	ax, word ptr es:[0Ch]
	mov	cx, word ptr es:[0Eh]
	call	far ptr HANDLE_ADDRESS
	clc
	retf
LOAD_KEYWORDS:	mov	ax, cx
	shl	ax, 1
	push	cx
	mov	cx, ax
	call	far ptr ALLOC_BLOCK
	pop	cx
	push	ax
@@1:	push	cx
	push	bx
	mov	cl, byte ptr [bx]
	xor	ch, ch
	inc	bx
	push	ax
	call	far ptr sub_CODE0_30E5
@@2:	jae	@@2
	pop	ax
	call	far ptr sub_CODE0_3170
	mov	es, ax
	or	byte ptr es:[9], SYMF_RESERVED
	add	ax, 2
	pop	bx
	mov	cl, byte ptr [bx]
	xor	ch, ch
	inc	bx
	add	bx, cx
	pop	cx
	loop	@@1
	pop	ax
	retf
; FIND_KEYWORDS: the symbols of the CX counted names at BX, into the word table at DI (a name
; with 80h in its count is a number instead); AL's 40h bit marks each as reserved.
FIND_KEYWORDS:	and	al, 10h
@@1:	push	cx
	push	di
	mov	cl, byte ptr [bx]
	inc	bx
	xor	ch, ch
	test	cl, 80h
	je	@@2
	mov	dl, byte ptr [bx]
	xor	dh, dh
	jmp	short @@4
@@2:	push	bx
	push	cx
	push	ax
	and	cl, 1Fh
	call	far ptr FIND_OR_ADD_SYMBOL
	mov	es, dx
	pop	ax
	pop	cx
	pop	bx
	or	byte ptr es:[9], al
	test	cl, 40h
	je	@@4
	mov	byte ptr ds:[MODEL_AND_LANGUAGE], MODELF_LANGUAGE_GIVEN
	test	cl, 20h
	je	@@3
	or	byte ptr ds:[MODEL_AND_LANGUAGE], MODELF_UNDERSCORE
@@3:	push	ax
	push	bx
	push	cx
	push	dx
	mov	cx, bx
	call	far ptr sub_CODE0_0081
	pop	dx
	pop	cx
	pop	bx
	pop	ax
@@4:	and	cl, 1Fh
	add	bx, cx
	pop	di
	pop	cx
	mov	word ptr [di], dx
	add	di, 2
	loop	@@1
	retf
L_C0F9B_1A11:	mov	word ptr ds:[V_4308], si
	call	far ptr sub_CODE0_0070
	ret
sub_C0F9B_1A1B:	call	word ptr ds:[V_4308]
	retf
L_C0F9B_1A20:	call	far ptr sub_CODE0_1C8C
	mov	cx, word ptr es:[0Ah]
@@1:	jcxz	@@3
	mov	es, cx
	push	word ptr es:[0]
	cmp	byte ptr es:[0Dh], 0
	je	@@2
	mov	ax, word ptr es:[4]
	mov	dx, word ptr es:[6]
	mov	bl, byte ptr es:[0Ch]
	mov	cx, word ptr es:[0Ah]
	mov	es, word ptr es:[2]
	push	si
	call	si
	pop	si
@@2:	pop	cx
	jmp	@@1
@@3:	ret
L_C0F9B_1A5B:	call	far ptr sub_CODE0_1C8C
	mov	cx, word ptr es:[8]
@@1:	jcxz	@@2
	mov	es, cx
	mov	di, 16h
	push	es
	push	si
	call	far ptr sub_CODE0_007D
	pop	si
	pop	es
	mov	di, ax
	mov	ax, word ptr es:[8]
	mov	dx, word ptr es:[0Ah]
	mov	bl, byte ptr es:[0Eh]
	mov	bh, byte ptr es:[0Fh]
	mov	cx, word ptr es:[0Ch]
	push	word ptr es:[SMNODE_NEXT]
	mov	es, word ptr es:[SMNODE_MEMBER]
	push	si
	call	si
	pop	si
	pop	cx
	jmp	@@1
@@2:	ret
L_C0F9B_1AA1:	call	far ptr sub_CODE0_1C8C
	mov	bl, byte ptr es:[REC_WIDTH]
	mov	cx, word ptr es:[REC_FIELDS]
@@1:	jcxz	@@2
	mov	es, cx
	push	word ptr es:[RFNODE_NEXT]
	mov	es, word ptr es:[RFNODE_FIELD]
	mov	cl, byte ptr es:[FIELD_WIDTH]
	mov	ch, bl
	sub	ch, byte ptr es:[FIELD_START]
	sub	ch, cl
	push	bx
	push	si
	call	si
	pop	si
	pop	bx
	pop	cx
	jmp	@@1
@@2:	ret
C0F9B	ends
CODE0	segment
	extrn	sub_CODE0_007D:far
CODE0	ends
	end
