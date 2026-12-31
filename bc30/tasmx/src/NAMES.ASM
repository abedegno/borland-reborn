; NAMES.ASM: the table of names in memory (SYMBOLS_INIT, ALLOC_HASH_TABLE), the search for a name
; (FIND_OR_ADD_SYMBOL), the keywords put into it (LOAD_KEYWORDS, FIND_KEYWORDS), and the walks
; through the names and the members of types for the symbol tables (WALK_SYMBOLS,
; WALK_STRUC_MEMBERS).
	.286p
	locals
	include	RECORDS.INC
	include	CONST.INC
	include	ERRNUM.INC
	public	ALLOC_HASH_TABLE, CALL_WALK_ROUTINE, FIND_KEYWORDS, FIND_OR_ADD_SYMBOL
	public	FIND_SYMBOL_OR_NUMBER, FREE_HASH_TABLE, LOAD_KEYWORDS, NUMBER_SYMBOL
	public	RECLAIM_SYMBOL_POOLS, SYMBOLS_INIT, TEXT_MACRO_BY_NAME, WALK_RECORD_FIELDS
	public	WALK_STRUC_MEMBERS, WALK_SYMBOLS, WALK_TABLE_MEMBERS
SEG1	segment byte public 'CODE'
	extrn	FAR_LOAD_VALUE:far
SEG1	ends
SEG2	segment byte public 'CODE'
	extrn	ALLOC_BLOCK:far, DOS_ALLOC_SEGMENT:far, DOS_FREE_SEGMENT:far, FREE_BLOCK:far
	extrn	HANDLE_ADDRESS:far, SMALL_HANDLE_ADDRESS:far
SEG2	ends
SEG3	segment byte public 'CODE'
SEG3	ends
	extrn	HASH_SLOTS_LEFT:abs, HASH_SLOT_MASK:abs, HASH_TABLE_PARAS:abs, HASH_TABLE_SEG:abs
	extrn	HASH_TABLE_SLOTS:abs, LEXER_FLAGS:abs, MODEL_AND_LANGUAGE:abs, NAME_BUFFER:abs
	extrn	SIGNIFICANT_LENGTH:abs, SIGNIFICANT_NAME_END:abs, SYMBOL_DATA_POOL_LEFT:abs
	extrn	SYMBOL_DATA_POOL_NEXT:abs, SYMBOL_POOL_LEFT:abs, SYMBOL_POOL_NEXT:abs
	extrn	WALK_SYMBOLS_ROUTINE:abs
SEG2	segment byte public 'CODE'
	assume	cs:SEG2
; SYMBOLS_INIT: clear the symbol tables' state before a source file is assembled (ASSEMBLE_INIT):
; the symbol and symbol data pools, the hash table, LEXER_FLAGS and the pointer type caches. It also
; keeps the significant name length (/mv) within 15..255 and sets SIGNIFICANT_NAME_END from it.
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
	call	far ptr DOS_FREE_SEGMENT
@@1:	retf
; ALLOC_HASH_TABLE: the symbol hash table made for the size from /kh (AX, kept between 1000 and
; 32767): the slot count is the power of two above AX's top bit (HASH_TABLE_SLOTS, HASH_SLOTS_LEFT),
; its byte-offset mask goes to HASH_SLOT_MASK, and the table (slots/8 paragraphs, DOS_ALLOC_SEGMENT)
; is allocated at HASH_TABLE_SEG and cleared.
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
	shr	ax, 3
	mov	word ptr ds:[HASH_TABLE_PARAS], ax
	call	far ptr DOS_ALLOC_SEGMENT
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
; FIND_SYMBOL_OR_NUMBER: FIND_OR_ADD_SYMBOL, but NUMBER_SYMBOL for a name that begins with a digit.
FIND_SYMBOL_OR_NUMBER:	mov	al, byte ptr [bx]
	cmp	al, '0'
	jb	FIND_OR_ADD_SYMBOL
	cmp	al, '9'
	ja	FIND_OR_ADD_SYMBOL
; NUMBER_SYMBOL: the symbol for the digits at BX, CX characters, made a KIND_DIGIT_NAME (a number in
; the line's tokens); AX, DX and ES:BP the symbol.
NUMBER_SYMBOL:	call	far ptr FIND_OR_ADD_SYMBOL
	mov	ax, dx
	call	far ptr HANDLE_ADDRESS
	mov	byte ptr es:[bp+SYM_KIND], KIND_DIGIT_NAME
	retf
; FIND_OR_ADD_SYMBOL: DX = the global symbol with the name at BX, CX characters (HASH_LOOKUP), made
; when it is new (NEW_SYMBOL); AX its SYM_TOKEN. SI kept.
FIND_OR_ADD_SYMBOL:	push	si
	call	far ptr FAR_HASH_LOOKUP
	jb	@@1
	mov	dx, word ptr es:[bp]
	mov	ax, dx
	call	far ptr HANDLE_ADDRESS
	mov	ax, word ptr es:[bp+SYM_TOKEN]
	pop	si
	retf
@@1:	call	far ptr FAR_SYMBOL_POOL_ALLOC
	xor	dx, dx
	call	far ptr FAR_NEW_SYMBOL
	pop	si
	retf
; TEXT_MACRO_BY_NAME: ES:DI = the text, CX characters, of the text macro with the name at SI, CX
; characters. Carry, CX 0, when it is not a text macro; an undefined name is marked used
; (UNDEF_FLAGS 2).
TEXT_MACRO_BY_NAME:	mov	bx, si
	call	far ptr FIND_OR_ADD_SYMBOL
	mov	ax, dx
	call	far ptr HANDLE_ADDRESS
	xor	cx, cx
	mov	al, byte ptr es:[bp+SYM_KIND]
	and	al, KIND_MASK
	jne	@@1
	or	byte ptr es:[bp+UNDEF_FLAGS], 2
	stc
	retf
@@1:	cmp	al, KIND_TEXT_MACRO
	je	@@2
	stc
	retf
@@2:	call	far ptr FAR_SYMBOL_DATA
	mov	ax, word ptr es:[bp+TEXT_HANDLE]
	mov	cx, word ptr es:[bp+TEXT_LENGTH]
	call	far ptr SMALL_HANDLE_ADDRESS
	clc
	retf
; LOAD_KEYWORDS: the CX counted names at BX made reserved words (SYMF_RESERVED), each with a symbol
; in one new block (AX, the first one's segment), one after the other two paragraphs apart. A name
; that is in the table already would stop the program in an endless loop.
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
	call	far ptr FAR_HASH_LOOKUP
@@2:	jae	@@2
	pop	ax
	call	far ptr FAR_NEW_SYMBOL
	call	far ptr HANDLE_ADDRESS
	or	byte ptr es:[bp+SYM_DEBUG_TYPE+1], SYMF_RESERVED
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
; FIND_KEYWORDS: the symbols of the CX counted names at BX, into the word table at DI. A count with
; 80h gives the character that follows instead; with 40h the name's public form is made too
; (DECORATE_PUBLIC_NAME, MODEL_AND_LANGUAGE being MODELF_LANGUAGE_GIVEN, with MODELF_UNDERSCORE when
; 20h is set). AL's 10h bit (SYMF_RESERVED) marks each as a reserved word.
FIND_KEYWORDS:	and	al, SYMF_RESERVED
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
	mov	ax, dx
	call	far ptr HANDLE_ADDRESS
	pop	ax
	pop	cx
	pop	bx
	or	byte ptr es:[bp+SYM_DEBUG_TYPE+1], al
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
	call	far ptr FAR_DECORATE_PUBLIC_NAME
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
; WALK_SYMBOLS, CALL_WALK_ROUTINE: call the near routine SI of this segment for each symbol
; (FOR_EACH_SYMBOL through FAR_WALK_SYMBOLS); CALL_WALK_ROUTINE is the far entry that calls it
; (WALK_SYMBOLS_ROUTINE).
WALK_SYMBOLS:	mov	word ptr ds:[WALK_SYMBOLS_ROUTINE], si
	call	far ptr FAR_WALK_SYMBOLS
	ret
CALL_WALK_ROUTINE:	call	word ptr ds:[WALK_SYMBOLS_ROUTINE]
	retf
; WALK_STRUC_MEMBERS: call SI for each member in use of the structure ES:BP: ES:BP the member, DX:AX
; its offset, BL its type code, CX its type symbol.
WALK_STRUC_MEMBERS:	call	far ptr FAR_SYMBOL_DATA
	mov	cx, word ptr es:[bp+STRUCD_MEMBERS]
@@1:	jcxz	@@3
	mov	ax, cx
	call	far ptr HANDLE_ADDRESS
	push	word ptr es:[bp+SMNODE_NEXT]
	cmp	byte ptr es:[bp+SMNODE_ACTIVE], 0
	je	@@2
	mov	ax, word ptr es:[bp+SMNODE_OFFSET]
	mov	dx, word ptr es:[bp+SMNODE_OFFSET+2]
	mov	bl, byte ptr es:[bp+SMNODE_KIND]
	mov	cx, word ptr es:[bp+SMNODE_TYPE_SYMBOL]
	push	ax
	mov	ax, word ptr es:[bp+SMNODE_MEMBER]
	call	far ptr HANDLE_ADDRESS
	pop	ax
	push	si
	call	si
	pop	si
@@2:	pop	cx
	jmp	@@1
@@3:	ret
; WALK_TABLE_MEMBERS: call SI for each member of the TABLE ES:BP: ES:BP the member, DX:AX its
; offset, BL its type code, BH not 0 for a static one, CX its type symbol, DI an operand with its
; value (0 for none).
WALK_TABLE_MEMBERS:	call	far ptr FAR_SYMBOL_DATA
	mov	cx, word ptr es:[bp+TABD_MEMBERS]
@@1:	jcxz	@@2
	mov	ax, cx
	call	far ptr HANDLE_ADDRESS
	mov	di, bp
	add	di, TNODE_VALUE
	push	es
	push	bp
	push	si
	call	far ptr FAR_LOAD_VALUE
	pop	si
	pop	bp
	pop	es
	mov	di, ax
	mov	ax, word ptr es:[bp+TNODE_OFFSET]
	mov	dx, word ptr es:[bp+TNODE_OFFSET+2]
	mov	bl, byte ptr es:[bp+TNODE_KIND]
	mov	bh, byte ptr es:[bp+TNODE_STATIC]
	mov	cx, word ptr es:[bp+TNODE_TYPE_SYMBOL]
	push	word ptr es:[bp+TNODE_NEXT]
	push	ax
	mov	ax, word ptr es:[bp+TNODE_MEMBER]
	call	far ptr HANDLE_ADDRESS
	pop	ax
	push	si
	call	si
	pop	si
	pop	cx
	jmp	@@1
@@2:	ret
; WALK_RECORD_FIELDS: call SI for each field of the record ES:BP: ES:BP the field, CL its width, CH
; how far it is shifted up from bit 0, BL the record's width.
WALK_RECORD_FIELDS:	call	far ptr FAR_SYMBOL_DATA
	mov	bl, byte ptr es:[bp+REC_WIDTH]
	mov	cx, word ptr es:[bp+REC_FIELDS]
@@1:	jcxz	@@2
	mov	ax, cx
	call	far ptr HANDLE_ADDRESS
	push	word ptr es:[bp+RFNODE_NEXT]
	mov	ax, word ptr es:[bp+RFNODE_FIELD]
	call	far ptr HANDLE_ADDRESS
	mov	cl, byte ptr es:[bp+FIELD_WIDTH]
	mov	ch, bl
	sub	ch, byte ptr es:[bp+FIELD_START]
	sub	ch, cl
	push	bx
	push	si
	call	si
	pop	si
	pop	bx
	pop	cx
	jmp	@@1
@@2:	ret
SEG2	ends
; declared after their use, for the order of the relocations (README.md, "How Borland built it")
SEG1	segment byte public 'CODE'
	extrn	FAR_HASH_LOOKUP:far, FAR_SYMBOL_POOL_ALLOC:far, FAR_NEW_SYMBOL:far
	extrn	FAR_SYMBOL_DATA:far, FAR_DECORATE_PUBLIC_NAME:far, FAR_WALK_SYMBOLS:far
SEG1	ends
	end
