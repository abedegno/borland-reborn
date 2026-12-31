; OPERTEXT.ASM: the registers' and types' symbols (REGISTERS_INIT), the memory for operands, and an
; operand written as text for the listing (WRITE_OPERAND_TEXT).
	.286p
	locals
	include	RECORDS.INC
	include	CONST.INC
	include	ERRNUM.INC
	public	CALL_FAR_TERM, COUNT_TERM, FAR_FOR_EACH_MULTIPLIER_TERM, FAR_WRITE_OPERAND
	public	FIELD_OPERANDS_AND_SHIFT, FOR_EACH_MULTIPLIER_TERM, KEPT_OPERANDS_INIT
	public	NARROW_FLAG_OPERANDS, NARROW_LEFT_OPERAND, NARROW_OPERAND, RECLAIM_KEPT_OPERANDS
	public	REGISTERS_INIT, REGISTER_HALVES, RESET_OPERANDS, SHIFTS_BEAT_IMUL, WIDEN_REGISTER
	public	WRITE_BASE_NAMES, WRITE_FRAME_NAME, WRITE_NAME_PLUS_OFFSET, WRITE_OFFSET_OPERAND
	public	WRITE_OPERAND, WRITE_OPERAND_BY_KIND, WRITE_SEGMENT_OPERAND
SEG1	segment byte public 'CODE'
	extrn	FAR_ASSUME_NOTHING_ALL:far, FAR_CALL_TERM_ROUTINE:far, FAR_COPY_OPERAND_FROM_DS:far
	extrn	FAR_DEFINE_EQUALS_VALUE:far, FAR_ERROR_REPORT_AX_CLEAR:far, FAR_IS_PLAIN_REGISTER:far
	extrn	FAR_NEW_OPERAND:far, FAR_TERM_SYMBOL:far
SEG1	ends
SEG2	segment byte public 'CODE'
	extrn	ADDRESS_HANDLE:far, ERROR_REPORT_FAR:far, FIND_KEYWORDS:far, FIND_OR_ADD_SYMBOL:far
	extrn	FREE_BLOCK:far, HANDLE_ADDRESS:far, LIST_NUMBER:far, LOAD_KEYWORDS:far
	extrn	PUT_CODE_CHAR:far, LIST_CODE_TEXT:far
SEG2	ends
SEG3	segment byte public 'CODE'
SEG3	ends
	extrn	DEFAULT_SEGMENT_REG:abs, DOT_TYPE_NAME:abs, FASTIMUL_SHIFT_TOTAL:abs
	extrn	FASTIMUL_TERM_COUNT:abs, FASTIMUL_TERM_ROUTINE:abs, FIELD_GIVEN_REGISTER:abs
	extrn	FIELD_MASK:abs, FIELD_MASK_HIGH:abs, FIELD_RECORD_OPERAND:abs
	extrn	FIELD_REGISTER_OPERAND:abs, FIELD_SHIFT:abs, FIRST_REGISTER_SYMBOL:abs
	extrn	FIRST_TYPE_SYMBOL:abs, KEPT_OPERAND_LEFT:abs, KEPT_OPERAND_NEXT:abs, KW_OFFSET:abs
	extrn	LEFT_OPERAND:abs, MODE_FLAGS:abs, NARROW_BITS:abs, NARROW_BITS_BYTE_1:abs
	extrn	NARROW_BITS_BYTE_3:abs, NARROW_BITS_HIGH:abs, OPERAND_BLOCK_LIST:abs
	extrn	OPERAND_POOL_LEFT:abs, OPERAND_POOL_NEXT:abs, OPERAND_TEXT_HANDLERS:abs
	extrn	REGISTER_NAMES:abs, REGISTER_PARTS:abs, REGISTER_SYMBOLS:abs, REG_DS:abs
	extrn	RIGHT_OPERAND:abs, SEGMENT_SYMBOLS:abs, SEGREG_AND_FPU_NAMES:abs, SYMBOLS_CLEARED:abs
	extrn	TYPE_NAMES:abs
SEG2	segment byte public 'CODE'
	assume	cs:SEG2
; KEPT_OPERANDS_INIT: no room left in the block of kept operands (KEPT_OPERAND_LEFT), so the first
; STORE_VALUE that needs some takes a new block; far.
KEPT_OPERANDS_INIT:	xor	ax, ax
	mov	word ptr ds:[KEPT_OPERAND_LEFT], ax
	retf
; REGISTERS_INIT: the operand pool made empty, and the symbols that the assembler refers to by slots
; looked up: the registers (REGISTER_NAMES, at REGISTER_SYMBOLS), the types (TYPE_NAMES), the
; segment registers and the emulator's names (SEGREG_AND_FPU_NAMES, at SEGMENT_SYMBOLS); every
; segment register assumed to nothing; the one name at DOT_TYPE_NAME made an "=" equate of the
; number after it, and DS the default segment register; far.
REGISTERS_INIT:	xor	ax, ax
	mov	word ptr ds:[OPERAND_BLOCK_LIST], ax
	mov	word ptr ds:[OPERAND_POOL_LEFT], ax
	mov	di, SYMBOLS_CLEARED
	push	ds
	pop	es
	mov	cx, 0Dh
	rep stosw
	mov	bx, REGISTER_NAMES
	mov	cx, 2Ch
	call	far ptr LOAD_KEYWORDS
	mov	word ptr ds:[FIRST_REGISTER_SYMBOL], ax
	mov	bx, TYPE_NAMES
	mov	cx, 0Ah
	call	far ptr LOAD_KEYWORDS
	mov	word ptr ds:[FIRST_TYPE_SYMBOL], ax
	mov	di, REGISTER_SYMBOLS
	mov	bx, REGISTER_NAMES
	mov	cx, 2Ch
	xor	al, al
	call	far ptr FIND_KEYWORDS
	mov	di, SEGMENT_SYMBOLS
	mov	bx, SEGREG_AND_FPU_NAMES
	mov	cx, 1Bh
	xor	al, al
	call	far ptr FIND_KEYWORDS
	call	far ptr FAR_ASSUME_NOTHING_ALL
	mov	si, DOT_TYPE_NAME+6
	mov	bx, DOT_TYPE_NAME
	mov	cx, 1
@@1:	push	cx
	mov	cl, byte ptr [bx]
	inc	bx
	push	bx
	xor	ch, ch
	push	cx
	call	far ptr FIND_OR_ADD_SYMBOL
	pop	cx
	pop	bx
	add	bx, cx
	push	ax
	call	far ptr FAR_NEW_OPERAND
	pop	dx
	lodsb
	cbw
	mov	word ptr es:[bp+OPND_VALUE], ax
	call	far ptr ADDRESS_HANDLE
	push	ax
	mov	ax, dx
	call	far ptr HANDLE_ADDRESS
	pop	ax
	push	si
	push	bx
	call	far ptr FAR_DEFINE_EQUALS_VALUE
	pop	bx
	pop	si
	pop	cx
	loop	@@1
	mov	ax, word ptr ds:[REG_DS]	; "DS"
	mov	word ptr ds:[DEFAULT_SEGMENT_REG], ax
	retf
; RECLAIM_KEPT_OPERANDS: the unused paragraphs of the block of kept operands (KEPT_OPERAND_NEXT,
; KEPT_OPERAND_LEFT; the operands that STORE_VALUE keeps for symbols) given back to the heap: carry
; clear when there were some, set when not; far.
RECLAIM_KEPT_OPERANDS:	mov	dx, word ptr ds:[KEPT_OPERAND_LEFT]
	and	dx, dx
	je	@@1
	mov	word ptr ds:[KEPT_OPERAND_LEFT], 0
	mov	ax, word ptr ds:[KEPT_OPERAND_NEXT]
	call	far ptr FREE_BLOCK
	clc
	retf
@@1:	stc
	retf
; RESET_OPERANDS: the operand pool started again from its first (oldest) block: the newer blocks
; chained before it on OPERAND_BLOCK_LIST are freed, and OPERAND_POOL_NEXT and OPERAND_POOL_LEFT are
; set to that block's space after its one-paragraph header; nothing when there is no block; far. The
; statement dispatchers call it for every line.
RESET_OPERANDS:	mov	cx, word ptr ds:[OPERAND_BLOCK_LIST]
	jcxz	@@1
	mov	ax, cx
	call	far ptr HANDLE_ADDRESS
	mov	ax, word ptr es:[bp+OPOOL_NEXT]
	and	ax, ax
	jne	@@2
	mov	ax, cx
	inc	ax
	mov	word ptr ds:[OPERAND_POOL_NEXT], ax
	mov	ax, word ptr es:[bp+OPOOL_PARAS]
	dec	ax
	mov	word ptr ds:[OPERAND_POOL_LEFT], ax
@@1:	retf
@@2:	mov	word ptr ds:[OPERAND_BLOCK_LIST], ax
	mov	ax, cx
	mov	dx, word ptr es:[bp+OPOOL_PARAS]
	call	far ptr FREE_BLOCK
	jmp	RESET_OPERANDS
; FAR_WRITE_OPERAND: WRITE_OPERAND as a far routine (LIST_EQUATE).
FAR_WRITE_OPERAND:	call	WRITE_OPERAND
	retf
; WRITE_OPERAND: the operand ES:BP as text into the listing's code field: "OFFSET " when
; OPSTF_OFFSET is set, and "[...]" around a memory operand (OPNDF_MEMORY) or one written in brackets
; (OPSTF_BRACKETS); ES:BP is kept.
WRITE_OPERAND:	test	byte ptr es:[bp+OPND_STATE], OPSTF_OFFSET
	je	@@1
	push	es
	push	bp
	mov	ax, word ptr ds:[KW_OFFSET]
	call	far ptr HANDLE_ADDRESS
	call	far ptr FAR_GET_SYMBOL_NAME
	call	far ptr LIST_CODE_TEXT
	mov	al, ' '
	call	far ptr PUT_CODE_CHAR
	pop	bp
	pop	es
@@1:	test	word ptr es:[bp+OPND_FLAGS], OPNDF_MEMORY+OPSTF_BRACKETS*100h
	je	WRITE_OPERAND_BY_KIND
	push	es
	push	bp
	mov	al, '['
	call	far ptr PUT_CODE_CHAR
	pop	bp
	pop	es
	call	WRITE_OPERAND_BY_KIND
	push	es
	push	bp
	mov	al, ']'
	call	far ptr PUT_CODE_CHAR
	pop	bp
	pop	es
	ret
; WRITE_OPERAND_BY_KIND: the operand ES:BP as text by its address kind (OPND_RELOC, low 3 bits): the
; routine from OPERAND_TEXT_HANDLERS.
WRITE_OPERAND_BY_KIND:	mov	al, byte ptr es:[bp+OPND_RELOC]
	and	al, 7
	xor	ah, ah
	shl	ax, 1
	mov	bx, ax
	jmp	word ptr [bx+OPERAND_TEXT_HANDLERS]
; WRITE_SEGMENT_OPERAND, WRITE_BASE_NAMES, WRITE_FRAME_NAME: WRITE_OPERAND_TEXT's parts: a
; "segment:offset" operand, its base and index registers' names (and "*n"), its frame or group's
; name.
WRITE_SEGMENT_OPERAND:	call	WRITE_FRAME_NAME
	push	es
	push	bp
	mov	al, ':'
	call	far ptr PUT_CODE_CHAR
	pop	bp
	pop	es
; WRITE_OFFSET_OPERAND: an operand with no segment part: its base and index registers and its
; offset.
WRITE_OFFSET_OPERAND:	test	byte ptr es:[bp+OPND_FLAGS], OPNDF_REGISTER
	je	@@1
	call	WRITE_BASE_NAMES
	mov	ax, word ptr es:[bp+OPND_VALUE]
	or	ax, word ptr es:[bp+OPND_VALUE_HIGH]
	je	@@2
	cmp	byte ptr es:[bp+OPND_VALUE_TOP], 0
	jne	@@1
	push	es
	push	bp
	mov	al, '+'
	call	far ptr PUT_CODE_CHAR
	pop	bp
	pop	es
@@1:	test	byte ptr es:[bp+OPND_FLAGS], OPNDF_NUMBER_IS_TEXT
	jne	@@3
	mov	ax, word ptr es:[bp+OPND_VALUE]
	mov	dx, word ptr es:[bp+OPND_VALUE_HIGH]
	mov	cl, byte ptr es:[bp+OPND_VALUE_TOP]
	mov	ch, byte ptr es:[bp+OPND_RELOC]
	push	es
	push	bp
	call	far ptr LIST_NUMBER
	pop	bp
	pop	es
@@2:	ret
@@3:	push	es
	push	bp
	mov	ax, word ptr es:[bp+OPND_NUMBER_NAME]
	call	far ptr HANDLE_ADDRESS
	call	far ptr FAR_GET_SYMBOL_NAME
	call	far ptr LIST_CODE_TEXT
	pop	bp
	pop	es
	ret
; WRITE_NAME_PLUS_OFFSET: for address kind 4 (a segment value; OPERAND_TEXT_HANDLERS entry 4): the
; name of the operand's frame (OPND_FRAME) and "+n" for a nonzero value, written as text.
WRITE_NAME_PLUS_OFFSET:	mov	ax, word ptr es:[bp+OPND_FRAME]
	push	es
	push	bp
	call	far ptr HANDLE_ADDRESS
	call	far ptr FAR_GET_SYMBOL_NAME
	call	far ptr LIST_CODE_TEXT
	pop	bp
	pop	es
	mov	ax, word ptr es:[bp+OPND_VALUE]
	or	ax, word ptr es:[bp+OPND_VALUE_HIGH]
	je	@@1
	push	es
	push	bp
	mov	al, '+'
	call	far ptr PUT_CODE_CHAR
	pop	bp
	pop	es
	mov	ax, word ptr es:[bp+OPND_VALUE]
	mov	dx, word ptr es:[bp+OPND_VALUE_HIGH]
	mov	cl, byte ptr es:[bp+OPND_VALUE_TOP]
	push	es
	push	bp
	call	far ptr LIST_NUMBER
	pop	bp
	pop	es
@@1:	ret
WRITE_BASE_NAMES:	push	es
	push	bp
	mov	ax, word ptr es:[bp+OPND_BASE]
	call	far ptr HANDLE_ADDRESS
	call	far ptr FAR_GET_SYMBOL_NAME
	call	far ptr LIST_CODE_TEXT
	pop	bp
	pop	es
	test	byte ptr es:[bp+OPND_FLAGS], OPNDF_SCALE
	je	@@1
	push	es
	push	bp
	mov	al, '*'
	call	far ptr PUT_CODE_CHAR
	pop	bp
	pop	es
	mov	ax, word ptr es:[bp+OPND_SCALE]
	xor	dx, dx
	mov	cx, dx
	push	es
	push	bp
	call	far ptr LIST_NUMBER
	pop	bp
	pop	es
@@1:	test	byte ptr es:[bp+OPND_FLAGS], OPNDF_INDEX
	je	@@2
	push	es
	push	bp
	mov	al, '+'
	call	far ptr PUT_CODE_CHAR
	pop	bp
	pop	es
	push	es
	push	bp
	mov	ax, word ptr es:[bp+OPND_INDEX]
	call	far ptr HANDLE_ADDRESS
	call	far ptr FAR_GET_SYMBOL_NAME
	call	far ptr LIST_CODE_TEXT
	pop	bp
	pop	es
@@2:	ret
WRITE_FRAME_NAME:	mov	ax, word ptr es:[bp+OPND_OVERRIDE]
	and	ax, ax
	jne	@@1
	mov	ax, word ptr es:[bp+OPND_FRAME]
@@1:	push	es
	push	bp
	call	far ptr HANDLE_ADDRESS
	call	far ptr FAR_GET_SYMBOL_NAME
	call	far ptr LIST_CODE_TEXT
	pop	bp
	pop	es
	cmp	word ptr es:[bp+OPND_SEGMENT_VALUE], 0
	je	@@2
	push	es
	push	bp
	mov	al, '+'
	call	far ptr PUT_CODE_CHAR
	pop	bp
	pop	es
	mov	ax, word ptr es:[bp+OPND_SEGMENT_VALUE]
	cwd
	mov	cl, dl
	push	es
	push	bp
	call	far ptr LIST_NUMBER
	pop	bp
	pop	es
@@2:	ret
; NARROW_OPERAND: a smaller part of the operand ES:BP that still holds all the bits set in DX:AX: a
; register is replaced by the part of it that holds them (REGISTER_PARTS: AL, AH or AX for EAX), a
; memory word or doubleword by its byte or word at the right address (a new operand). ES = the part
; and DX:AX = the bits moved down to its bit 0, carry clear; carry set and DX:AX as given when no
; smaller part holds them all.
NARROW_OPERAND:	mov	word ptr ds:[NARROW_BITS], ax
	mov	word ptr ds:[NARROW_BITS_HIGH], dx
	call	far ptr FAR_IS_PLAIN_REGISTER
	jne	@@8
	mov	bx, REGISTER_PARTS
@@1:	mov	di, word ptr [bx]
	and	di, di
	je	@@9
	mov	ax, word ptr [di]
	cmp	ax, word ptr es:[bp+OPND_BASE]
	je	@@2
	add	bx, 4
	jmp	@@1
@@2:	mov	di, word ptr [bx+2]
@@3:	cmp	word ptr [di], 0
	je	@@9
	mov	ax, word ptr [di+RPART_BITS]
	and	ax, word ptr ds:[NARROW_BITS]
	jne	@@4
	mov	ax, word ptr [di+RPART_BITS_HIGH]
	and	ax, word ptr ds:[NARROW_BITS_HIGH]
	je	@@5
@@4:	add	di, RPART_ENTRY
	jmp	@@3
@@5:	mov	ax, word ptr ds:[NARROW_BITS]
	mov	dx, word ptr ds:[NARROW_BITS_HIGH]
	mov	bl, byte ptr [di+RPART_SHIFT]
	and	bl, bl
	je	@@7
@@6:	mov	al, ah
	mov	ah, dl
	mov	dl, dh
	xor	dh, dh
	dec	bl
	jne	@@6
@@7:	mov	di, word ptr [di]
	push	ax
	push	dx
	mov	ax, word ptr [di]
	mov	dx, ax
	call	far ptr FAR_TERM_SYMBOL
	pop	dx
	pop	ax
	clc
	ret
@@8:	xor	dx, dx
	mov	al, byte ptr es:[bp+OPND_SIZE]
	cmp	al, TC_WORD
	je	@@11
	cmp	al, TC_DWORD
	je	@@14
@@9:	stc
@@10:	mov	ax, word ptr ds:[NARROW_BITS]
	mov	dx, word ptr ds:[NARROW_BITS_HIGH]
	ret
@@11:	cmp	byte ptr ds:[NARROW_BITS_BYTE_1], dl
	je	@@12
	cmp	byte ptr ds:[NARROW_BITS], dl
	jne	@@9
	mov	al, byte ptr ds:[NARROW_BITS_BYTE_1]
	mov	byte ptr ds:[NARROW_BITS], al
	mov	byte ptr ds:[NARROW_BITS_BYTE_1], dl
	mov	ax, 1
	jmp	short @@13
@@12:	xor	ax, ax
@@13:	mov	bl, TC_BYTE
	jmp	short @@18
@@14:	cmp	word ptr ds:[NARROW_BITS_HIGH], dx
	je	@@16
	cmp	word ptr ds:[NARROW_BITS], dx
	je	@@15
	cmp	byte ptr ds:[NARROW_BITS_BYTE_3], dl
	jne	@@9
	cmp	byte ptr ds:[NARROW_BITS], dl
	jne	@@9
	mov	ax, word ptr ds:[NARROW_BITS_BYTE_1]
	mov	word ptr ds:[NARROW_BITS], ax
	mov	word ptr ds:[NARROW_BITS_HIGH], dx
	mov	ax, 1
	jmp	short @@17
@@15:	mov	ax, word ptr ds:[NARROW_BITS_HIGH]
	mov	word ptr ds:[NARROW_BITS], ax
	mov	word ptr ds:[NARROW_BITS_HIGH], dx
	mov	ax, 2
	jmp	short @@17
@@16:	xor	ax, ax
@@17:	mov	bl, TC_WORD
@@18:	push	ax
	push	bx
	push	dx
	push	es
	push	bp
	call	far ptr FAR_NEW_OPERAND
	mov	di, bp
	pop	si
	pop	ds
	call	far ptr FAR_COPY_OPERAND_FROM_DS
	pop	dx
	pop	bx
	pop	ax
	mov	byte ptr es:[bp+OPND_SIZE], bl
	add	word ptr es:[bp+OPND_VALUE], ax
	adc	word ptr es:[bp+OPND_VALUE_HIGH], dx
	adc	byte ptr es:[bp+OPND_VALUE_TOP], dl
	clc
	jmp	@@10
; NARROW_FLAG_OPERANDS: the operands of SETFLAG, MASKFLAG, FLIPFLAG and TESTFLAG (LEFT_OPERAND and
; the constant RIGHT_OPERAND) made as small as the constant's bits allow (NARROW_LEFT_OPERAND); DL
; nonzero (MASKFLAG): the bits that count are the constant's 0 bits, so it is inverted before and
; after. A relocatable constant is left alone; far.
NARROW_FLAG_OPERANDS:	les	bp, dword ptr ds:[RIGHT_OPERAND]
	test	byte ptr es:[bp+OPND_FLAGS], OPNDF_RELOCATABLE
	jne	@@3
	and	dl, dl
	mov	ax, word ptr es:[bp+OPND_VALUE]
	mov	dx, word ptr es:[bp+OPND_VALUE_HIGH]
	je	@@1
	not	ax
	not	dx
	call	NARROW_LEFT_OPERAND
	not	ax
	not	dx
	jmp	short @@2
@@1:	call	NARROW_LEFT_OPERAND
@@2:	mov	word ptr es:[bp+OPND_VALUE], ax
	mov	word ptr es:[bp+OPND_VALUE_HIGH], dx
@@3:	retf
; NARROW_LEFT_OPERAND: LEFT_OPERAND replaced by the smallest part that holds the bits DX:AX
; (NARROW_OPERAND, repeated), RIGHT_OPERAND given the same size; DX:AX = the bits moved down, ES =
; RIGHT_OPERAND; CX is kept.
NARROW_LEFT_OPERAND:	les	bp, dword ptr ds:[LEFT_OPERAND]
	push	cx
@@1:	call	NARROW_OPERAND
	jae	@@1
	pop	cx
	mov	word ptr ds:[LEFT_OPERAND], bp
	mov	word ptr ds:[LEFT_OPERAND+2], es
	mov	bl, byte ptr es:[bp+OPND_SIZE]
	les	bp, dword ptr ds:[RIGHT_OPERAND]
	mov	byte ptr es:[bp+OPND_SIZE], bl
	ret
; REGISTER_HALVES: the two byte registers of the word register ES:BP: CX the low one's symbol and DX
; the high one's, carry clear; carry set when ES:BP is no plain register or has no such halves; far.
REGISTER_HALVES:	call	far ptr FAR_IS_PLAIN_REGISTER
	jne	@@3
	mov	bx, REGISTER_PARTS
@@1:	mov	di, word ptr [bx]
	and	di, di
	je	@@3
	mov	ax, word ptr [di]
	cmp	ax, word ptr es:[bp+OPND_BASE]
	je	@@2
	add	bx, 4
	jmp	@@1
@@2:	mov	di, word ptr [bx+2]
	cmp	word ptr [di], 0
	je	@@3
	cmp	word ptr [di+RPART_ENTRY], 0
	je	@@3
	mov	bx, word ptr [di]
	mov	cx, word ptr [bx]
	mov	bx, word ptr [di+RPART_ENTRY]
	mov	dx, word ptr [bx]
	retf
@@3:	stc
	retf
; WIDEN_REGISTER: ES = the larger register whose low part is the register ES:BP (AX for AL, EAX for
; AX), a new operand; carry set when there is none.
WIDEN_REGISTER:	mov	ax, word ptr es:[bp+OPND_BASE]
	mov	bx, REGISTER_PARTS
@@1:	cmp	word ptr [bx], 0
	je	@@5
	mov	di, word ptr [bx+2]
@@2:	cmp	word ptr [di], 0
	je	@@4
	cmp	byte ptr [di+RPART_SHIFT], 0
	jne	@@3
	push	di
	mov	di, word ptr [di]
	cmp	word ptr [di], ax
	pop	di
	je	@@6
@@3:	add	di, RPART_ENTRY
	jmp	@@2
@@4:	add	bx, 4
	jmp	@@1
@@5:	stc
	ret
@@6:	mov	bx, word ptr [bx]
	mov	ax, word ptr [bx]
	mov	dx, ax
	call	far ptr FAR_TERM_SYMBOL
	clc
	ret
; FIELD_OPERANDS_AND_SHIFT: SETFIELD's and GETFIELD's operands made ready: LEFT_OPERAND (the record)
; goes to FIELD_RECORD_OPERAND, RIGHT_OPERAND (the register with the value) to
; FIELD_REGISTER_OPERAND and FIELD_GIVEN_REGISTER, DX:AX is the field's mask. The value's register
; is widened to the record's size (E_ILLEGAL_REGISTER when that cannot be done), then both are
; narrowed while the mask allows it. FIELD_SHIFT = the field's distance from bit 0 and DX:AX = the
; mask moved down to bit 0; carry set after an error or for a mask of 0; far.
FIELD_OPERANDS_AND_SHIFT:	mov	word ptr ds:[FIELD_MASK], ax
	mov	word ptr ds:[FIELD_MASK_HIGH], dx
	les	bp, dword ptr ds:[LEFT_OPERAND]
	mov	word ptr ds:[FIELD_RECORD_OPERAND], bp
	mov	word ptr ds:[FIELD_RECORD_OPERAND+2], es
	les	bp, dword ptr ds:[RIGHT_OPERAND]
	mov	word ptr ds:[FIELD_REGISTER_OPERAND], bp
	mov	word ptr ds:[FIELD_REGISTER_OPERAND+2], es
	mov	word ptr ds:[FIELD_GIVEN_REGISTER], bp
	mov	word ptr ds:[FIELD_GIVEN_REGISTER+2], es
@@1:	les	bp, dword ptr ds:[FIELD_RECORD_OPERAND]
	mov	al, byte ptr es:[bp+OPND_SIZE]
	les	bp, dword ptr ds:[FIELD_REGISTER_OPERAND]
	cmp	al, byte ptr es:[bp+OPND_SIZE]
	je	@@3
	call	WIDEN_REGISTER
	jb	@@2
	mov	word ptr ds:[FIELD_REGISTER_OPERAND], bp
	mov	word ptr ds:[FIELD_REGISTER_OPERAND+2], es
	jmp	@@1
@@2:	mov	cx, E_ILLEGAL_REGISTER
	call	far ptr ERROR_REPORT_FAR
	stc
	retf
@@3:	les	bp, dword ptr ds:[FIELD_RECORD_OPERAND]
	mov	ax, word ptr ds:[FIELD_MASK]
	mov	dx, word ptr ds:[FIELD_MASK_HIGH]
	call	NARROW_OPERAND
	jb	@@5
	push	es
	push	bp
	les	bp, dword ptr ds:[FIELD_REGISTER_OPERAND]
	call	NARROW_OPERAND
	jb	@@4
	mov	word ptr ds:[FIELD_REGISTER_OPERAND], bp
	mov	word ptr ds:[FIELD_REGISTER_OPERAND+2], es
	pop	bp
	pop	es
	mov	word ptr ds:[FIELD_RECORD_OPERAND], bp
	mov	word ptr ds:[FIELD_RECORD_OPERAND+2], es
	mov	word ptr ds:[FIELD_MASK], ax
	mov	word ptr ds:[FIELD_MASK_HIGH], dx
	jmp	@@3
@@4:	pop	ax
	pop	ax
@@5:	mov	ax, word ptr ds:[FIELD_MASK]
	mov	dx, word ptr ds:[FIELD_MASK_HIGH]
	mov	cx, 20h
@@6:	shr	dx, 1
	rcr	ax, 1
	jb	@@7
	loop	@@6
	stc
	retf
@@7:	rcl	ax, 1
	rcl	dx, 1
	mov	word ptr ds:[FIELD_MASK], ax
	mov	word ptr ds:[FIELD_MASK_HIGH], dx
	sub	cl, 20h
	neg	cl
	mov	byte ptr ds:[FIELD_SHIFT], cl
	mov	ax, word ptr ds:[FIELD_MASK]
	mov	dx, word ptr ds:[FIELD_MASK_HIGH]
	clc
	retf
; SHIFTS_BEAT_IMUL: whether FASTIMUL by the constant ES:BP is done with shifts and additions (carry
; set) or with IMUL (carry clear). Without .186 always shifts, there is no IMUL by a constant. Else
; the constant's terms are counted (FOR_EACH_MULTIPLIER_TERM): with .386 shifts for fewer than 3
; terms; without it when 5 times the terms and one more, plus all the shift counts, come to less
; than 20. A relocatable constant is an error (E_RELATIVE_ILLEGAL); far.
SHIFTS_BEAT_IMUL:	test	byte ptr es:[bp+OPND_FLAGS], OPNDF_RELOCATABLE
	je	@@1
	mov	ax, E_RELATIVE_ILLEGAL
	call	far ptr FAR_ERROR_REPORT_AX_CLEAR
@@1:	testflag	word ptr ds:[MODE_FLAGS], MODEF_P186
	je	@@3
	xor	al, al
	mov	byte ptr ds:[FASTIMUL_SHIFT_TOTAL], al
	mov	byte ptr ds:[FASTIMUL_TERM_COUNT], al
	mov	bx, offset COUNT_TERM
	call	FOR_EACH_MULTIPLIER_TERM
	testflag	word ptr ds:[MODE_FLAGS], MODEF_P386
	jne	@@2
	mov	cl, byte ptr ds:[FASTIMUL_TERM_COUNT]
	xor	ch, ch
	inc	cx
	mov	ax, cx
	shl	cx, 2
	add	ax, cx
	add	al, byte ptr ds:[FASTIMUL_SHIFT_TOTAL]
	adc	ah, 0
	cmp	ax, 14h
	retf
@@2:	cmp	byte ptr ds:[FASTIMUL_TERM_COUNT], 3
	retf
@@3:	stc
	retf
; COUNT_TERM: a FOR_EACH_MULTIPLIER_TERM routine: the term counted (FASTIMUL_TERM_COUNT) and its
; shift added up (FASTIMUL_SHIFT_TOTAL).
COUNT_TERM:	add	byte ptr ds:[FASTIMUL_SHIFT_TOTAL], cl
	inc	byte ptr ds:[FASTIMUL_TERM_COUNT]
	ret
; FAR_FOR_EACH_MULTIPLIER_TERM: FOR_EACH_MULTIPLIER_TERM with a routine BX of the segment SEG1
; (FASTIMUL_TERM_ROUTINE, called through CALL_FAR_TERM); far.
FAR_FOR_EACH_MULTIPLIER_TERM:	mov	word ptr ds:[FASTIMUL_TERM_ROUTINE], bx
	mov	bx, offset CALL_FAR_TERM
	call	FOR_EACH_MULTIPLIER_TERM
	retf
; CALL_FAR_TERM: the term passed on to [FASTIMUL_TERM_ROUTINE].
CALL_FAR_TERM:	call	far ptr FAR_CALL_TERM_ROUTINE
	ret
; FOR_EACH_MULTIPLIER_TERM: the constant in the operand ES:BP as a sum of powers of two with signs,
; from the lowest: for each term the routine BX is called with CL = how far to shift since the term
; before and CH = 0 to add it or 0FFh to subtract it. A run of ones is taken as a power of two less
; another (7 is 8 - 1).
FOR_EACH_MULTIPLIER_TERM:	mov	ax, word ptr es:[bp+OPND_VALUE]
	mov	dx, word ptr es:[bp+OPND_VALUE_HIGH]
	xor	cx, cx
@@1:	mov	di, ax
	or	di, dx
	je	@@5
@@2:	sar	dx, 1
	rcr	ax, 1
	jb	@@3
	inc	cl
	jmp	@@2
@@3:	test	al, 1
	je	@@4
	test	al, 6
	je	@@4
	not	ch
	not	ax
	not	dx
@@4:	push	dx
	push	ax
	push	bx
	push	cx
	call	bx
	pop	cx
	pop	bx
	pop	ax
	pop	dx
	mov	cl, 1
	jmp	@@1
@@5:	ret
SEG2	ends
; declared after their use, for the order of the relocations (README.md, "How Borland built it")
SEG1	segment byte public 'CODE'
	extrn	FAR_GET_SYMBOL_NAME:far
SEG1	ends
	end
