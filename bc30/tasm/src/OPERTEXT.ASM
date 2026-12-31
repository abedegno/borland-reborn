; OPERTEXT.ASM: the registers' and types' symbols (REGISTERS_INIT), the memory for operands, and an
; operand written as text for the listing (WRITE_OPERAND_TEXT).
	.286
	locals
	include	RECORDS.INC
	include	CONST.INC
	include	ERRNUM.INC
	public	REGISTERS_INIT, R_C0F9B_65C4, R_C0F9B_65D8, SET_SUBTITLE, WRITE_BASE_NAMES
	public	WRITE_FRAME_NAME, WRITE_NAME_PLUS_OFFSET, WRITE_OFFSET_OPERAND, WRITE_SEGMENT_OPERAND
	public	sub_C0F9B_60BC, sub_C0F9B_614E, sub_C0F9B_6167, sub_C0F9B_6196, sub_C0F9B_619A
	public	sub_C0F9B_61D4, sub_C0F9B_6307, sub_C0F9B_6412, sub_C0F9B_6445, sub_C0F9B_6463
	public	sub_C0F9B_649B, sub_C0F9B_64D6, sub_C0F9B_6576, sub_C0F9B_65CD, sub_C0F9B_65DE
	extrn	R_CODE0_F2B3:near, R_CODE0_F401:near
CODE0	segment byte public 'CODE'
	extrn	sub_CODE0_48AA:far, sub_CODE0_48B2:far, sub_CODE0_48B6:far
	extrn	sub_CODE0_950F:far, sub_CODE0_9513:far, sub_CODE0_9517:far
	extrn	sub_CODE0_951F:far
CODE0	ends
C0F9B	segment byte public 'CODE'
	extrn	ERROR_REPORT_FAR:far, FIND_KEYWORDS:far, FIND_OR_ADD_SYMBOL:far, FREE_BLOCK:far
	extrn	LIST_CODE_TEXT:far, LOAD_KEYWORDS:far, PUT_CODE_CHAR:far, sub_C0F9B_07FD:far
C0F9B	ends
	extrn	DEFAULT_SEGMENT_REG:abs, DOT_TYPE_NAME:abs, FIRST_REGISTER_SYMBOL:abs
	extrn	FIRST_TYPE_SYMBOL:abs, IDEAL_FIRST_KEYWORD:abs, KEPT_OPERAND_LEFT:abs
	extrn	KEPT_OPERAND_NEXT:abs, KW_OFFSET:abs, LEFT_OPERAND:abs, MASM_KEYWORD_LIMIT:abs
	extrn	MODE_FLAGS:abs, NAMED_KEYWORD_COUNT:abs, NAMED_KEYWORD_TABLE:abs
	extrn	OPERAND_BLOCK_LIST:abs, OPERAND_POOL_LEFT:abs, OPERAND_POOL_NEXT:abs
	extrn	OPERAND_TEXT_HANDLERS:abs, REGISTER_NAMES:abs, REGISTER_SYMBOLS:abs, REG_DS:abs
	extrn	RIGHT_OPERAND:abs, SEGMENT_SYMBOLS:abs, SEGREG_AND_FPU_NAMES:abs
	extrn	STATEMENT_DISPATCHER:abs, STRUC_IS_UNION:abs, SYMBOLS_CLEARED:abs, TYPE_NAMES:abs
	extrn	V_1E9F:abs, V_2A32:abs, V_2A7A:abs, V_6DCE:abs, V_721C:abs, V_721E:abs, V_7220:abs
	extrn	V_7222:abs, V_722C:abs, V_722D:abs, V_722E:abs, V_722F:abs, V_7230:abs, V_7232:abs
	extrn	V_7234:abs, V_7235:abs, V_7236:abs, V_7306:abs
CODE0	segment byte public 'CODE'
	assume	cs:CODE0
CODE0	ends
C0F9B	segment byte public 'CODE'
	assume	cs:C0F9B
sub_C0F9B_60BC:	xor	ax, ax
	mov	word ptr ds:[KEPT_OPERAND_LEFT], ax
	retf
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
	call	far ptr sub_CODE0_48B6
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
	call	far ptr sub_CODE0_48AA
	pop	dx
	lodsb
	cbw
	mov	word ptr es:[OPND_VALUE], ax
	mov	ax, es
	mov	es, dx
	push	si
	push	bx
	call	far ptr sub_CODE0_48B2
	pop	bx
	pop	si
	pop	cx
	loop	@@1
	mov	ax, word ptr ds:[REG_DS]	; "DS"
	mov	word ptr ds:[DEFAULT_SEGMENT_REG], ax
	retf
sub_C0F9B_614E:	mov	dx, word ptr ds:[KEPT_OPERAND_LEFT]
	and	dx, dx
	je	@@1
	mov	word ptr ds:[KEPT_OPERAND_LEFT], 0
	mov	ax, word ptr ds:[KEPT_OPERAND_NEXT]
	call	far ptr FREE_BLOCK
	clc
	retf
@@1:	stc
	retf
; RESET_OPERANDS: start the operand pool again from its first (oldest) block: the newer blocks
; chained before it on OPERAND_BLOCK_LIST are freed, and OPERAND_POOL_NEXT and OPERAND_POOL_LEFT
; are set to that block's space after its one-paragraph header.
sub_C0F9B_6167:	mov	cx, word ptr ds:[OPERAND_BLOCK_LIST]
	jcxz	@@1
	mov	es, cx
	mov	ax, word ptr es:[OPOOL_NEXT]
	and	ax, ax
	jne	@@2
	mov	ax, cx
	inc	ax
	mov	word ptr ds:[OPERAND_POOL_NEXT], ax
	mov	ax, word ptr es:[OPOOL_PARAS]
	dec	ax
	mov	word ptr ds:[OPERAND_POOL_LEFT], ax
@@1:	retf
@@2:	mov	word ptr ds:[OPERAND_BLOCK_LIST], ax
	mov	ax, cx
	mov	dx, word ptr es:[2]
	call	far ptr FREE_BLOCK
	jmp	sub_C0F9B_6167
sub_C0F9B_6196:	call	sub_C0F9B_619A
	retf
sub_C0F9B_619A:	test	byte ptr es:[5], 10h
	je	@@1
	push	es
	mov	es, word ptr ds:[KW_OFFSET]
	call	far ptr sub_CODE0_48AE
	call	far ptr LIST_CODE_TEXT
	mov	al, 20h
	call	far ptr PUT_CODE_CHAR
	pop	es
@@1:	test	word ptr es:[4], 8080h
	je	sub_C0F9B_61D4
	push	es
	mov	al, 5Bh
	call	far ptr PUT_CODE_CHAR
	pop	es
	call	sub_C0F9B_61D4
	push	es
	mov	al, 5Dh
	call	far ptr PUT_CODE_CHAR
	pop	es
	ret
sub_C0F9B_61D4:	mov	al, byte ptr es:[OPND_RELOC]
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
	mov	al, ':'
	call	far ptr PUT_CODE_CHAR
	pop	es
; WRITE_OFFSET_OPERAND: an operand with no segment part: its base and index registers and its
; offset.
WRITE_OFFSET_OPERAND:	test	byte ptr es:[OPND_FLAGS], OPNDF_REGISTER
	je	@@1
	call	WRITE_BASE_NAMES
	mov	ax, word ptr es:[OPND_VALUE]
	or	ax, word ptr es:[OPND_VALUE_HIGH]
	je	@@2
	cmp	byte ptr es:[OPND_VALUE_TOP], 0
	jne	@@1
	push	es
	mov	al, '+'
	call	far ptr PUT_CODE_CHAR
	pop	es
@@1:	test	byte ptr es:[OPND_FLAGS], OPNDF_NUMBER_IS_TEXT
	jne	@@3
	mov	ax, word ptr es:[OPND_VALUE]
	mov	dx, word ptr es:[OPND_VALUE_HIGH]
	mov	cl, byte ptr es:[OPND_VALUE_TOP]
	mov	ch, byte ptr es:[OPND_RELOC]
	push	es
	call	far ptr sub_C0F9B_07FD
	pop	es
@@2:	ret
@@3:	push	es
	mov	es, word ptr es:[OPND_NUMBER_NAME]
	call	far ptr sub_CODE0_48AE
	call	far ptr LIST_CODE_TEXT
	pop	es
	ret
; WRITE_NAME_PLUS_OFFSET: for address kind 4 (a segment value; OPERAND_TEXT_HANDLERS entry 4): the
; name of the operand's frame (OPND_FRAME) and "+n" for a nonzero value, written as text.
WRITE_NAME_PLUS_OFFSET:	mov	ax, word ptr es:[OPND_FRAME]
	push	es
	mov	es, ax
	call	far ptr sub_CODE0_48AE
	call	far ptr LIST_CODE_TEXT
	pop	es
	mov	ax, word ptr es:[OPND_VALUE]
	or	ax, word ptr es:[OPND_VALUE_HIGH]
	je	@@1
	push	es
	mov	al, '+'
	call	far ptr PUT_CODE_CHAR
	pop	es
	mov	ax, word ptr es:[OPND_VALUE]
	mov	dx, word ptr es:[OPND_VALUE_HIGH]
	mov	cl, byte ptr es:[OPND_VALUE_TOP]
	push	es
	call	far ptr sub_C0F9B_07FD
	pop	es
@@1:	ret
WRITE_BASE_NAMES:	push	es
	mov	es, word ptr es:[OPND_BASE]
	call	far ptr sub_CODE0_48AE
	call	far ptr LIST_CODE_TEXT
	pop	es
	test	byte ptr es:[OPND_FLAGS], OPNDF_SCALE
	je	@@1
	push	es
	mov	al, '*'
	call	far ptr PUT_CODE_CHAR
	pop	es
	mov	ax, word ptr es:[OPND_SCALE]
	xor	dx, dx
	mov	cx, dx
	push	es
	call	far ptr sub_C0F9B_07FD
	pop	es
@@1:	test	byte ptr es:[OPND_FLAGS], OPNDF_INDEX
	je	@@2
	push	es
	mov	al, '+'
	call	far ptr PUT_CODE_CHAR
	pop	es
	push	es
	mov	es, word ptr es:[OPND_INDEX]
	call	far ptr sub_CODE0_48AE
	call	far ptr LIST_CODE_TEXT
	pop	es
@@2:	ret
; WRITE_FRAME_NAME: the name of the operand's override (OPND_OVERRIDE), else of its frame
; (OPND_FRAME), written, then "+n" for a nonzero segment part OPND_SEGMENT_VALUE.
WRITE_FRAME_NAME:	mov	ax, word ptr es:[OPND_OVERRIDE]
	and	ax, ax
	jne	@@1
	mov	ax, word ptr es:[OPND_FRAME]
@@1:	push	es
	mov	es, ax
	call	far ptr sub_CODE0_48AE
	call	far ptr LIST_CODE_TEXT
	pop	es
	cmp	word ptr es:[16h], 0
	je	@@2
	push	es
	mov	al, 2Bh
	call	far ptr PUT_CODE_CHAR
	pop	es
	mov	ax, word ptr es:[16h]
	cwd
	mov	cl, dl
	push	es
	call	far ptr sub_C0F9B_07FD
	pop	es
@@2:	ret
sub_C0F9B_6307:	mov	word ptr ds:[V_722C], ax
	mov	word ptr ds:[V_722E], dx
	call	far ptr sub_CODE0_9513
	jne	@@8
	mov	bx, V_1E9F
@@1:	mov	di, word ptr [bx]
	and	di, di
	je	@@9
	mov	ax, word ptr [di]
	cmp	ax, word ptr es:[0Eh]
	je	@@2
	add	bx, 4
	jmp	@@1
@@2:	mov	di, word ptr [bx+2]
@@3:	cmp	word ptr [di], 0
	je	@@9
	mov	ax, word ptr [di+2]
	and	ax, word ptr ds:[V_722C]
	jne	@@4
	mov	ax, word ptr [di+4]
	and	ax, word ptr ds:[V_722E]
	je	@@5
@@4:	add	di, 7
	jmp	@@3
@@5:	mov	ax, word ptr ds:[V_722C]
	mov	dx, word ptr ds:[V_722E]
	mov	bl, byte ptr [di+6]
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
	call	far ptr sub_CODE0_9517
	pop	dx
	pop	ax
	clc
	ret
@@8:	xor	dx, dx
	mov	al, byte ptr es:[0]
	cmp	al, 2
	je	@@11
	cmp	al, 3
	je	@@14
@@9:	stc
@@10:	mov	ax, word ptr ds:[V_722C]
	mov	dx, word ptr ds:[V_722E]
	ret
@@11:	cmp	byte ptr ds:[V_722D], dl
	je	@@12
	cmp	byte ptr ds:[V_722C], dl
	jne	@@9
	mov	al, byte ptr ds:[V_722D]
	mov	byte ptr ds:[V_722C], al
	mov	byte ptr ds:[V_722D], dl
	mov	ax, 1
	jmp	short @@13
@@12:	xor	ax, ax
@@13:	mov	bl, 1
	jmp	short @@18
@@14:	cmp	word ptr ds:[V_722E], dx
	je	@@16
	cmp	word ptr ds:[V_722C], dx
	je	@@15
	cmp	byte ptr ds:[V_722F], dl
	jne	@@9
	cmp	byte ptr ds:[V_722C], dl
	jne	@@9
	mov	ax, word ptr ds:[V_722D]
	mov	word ptr ds:[V_722C], ax
	mov	word ptr ds:[V_722E], dx
	mov	ax, 1
	jmp	short @@17
@@15:	mov	ax, word ptr ds:[V_722E]
	mov	word ptr ds:[V_722C], ax
	mov	word ptr ds:[V_722E], dx
	mov	ax, 2
	jmp	short @@17
@@16:	xor	ax, ax
@@17:	mov	bl, 2
@@18:	push	ax
	push	bx
	push	dx
	push	es
	call	far ptr sub_CODE0_48AA
	pop	ds
	call	far ptr sub_CODE0_950F
	pop	dx
	pop	bx
	pop	ax
	mov	byte ptr es:[0], bl
	add	word ptr es:[0Ah], ax
	adc	word ptr es:[0Ch], dx
	adc	byte ptr es:[24h], dl
	clc
	jmp	@@10
sub_C0F9B_6412:	mov	es, word ptr ds:[RIGHT_OPERAND]
	test	byte ptr es:[4], 4
	jne	@@3
	and	dl, dl
	mov	ax, word ptr es:[0Ah]
	mov	dx, word ptr es:[0Ch]
	je	@@1
	not	ax
	not	dx
	call	sub_C0F9B_6445
	not	ax
	not	dx
	jmp	short @@2
@@1:	call	sub_C0F9B_6445
@@2:	mov	word ptr es:[0Ah], ax
	mov	word ptr es:[0Ch], dx
@@3:	retf
sub_C0F9B_6445:	mov	es, word ptr ds:[LEFT_OPERAND]
	push	cx
@@1:	call	sub_C0F9B_6307
	jae	@@1
	pop	cx
	mov	word ptr ds:[LEFT_OPERAND], es
	mov	bl, byte ptr es:[0]
	mov	es, word ptr ds:[RIGHT_OPERAND]
	mov	byte ptr es:[0], bl
	ret
sub_C0F9B_6463:	call	far ptr sub_CODE0_9513
	jne	@@3
	mov	bx, V_1E9F
@@1:	mov	di, word ptr [bx]
	and	di, di
	je	@@3
	mov	ax, word ptr [di]
	cmp	ax, word ptr es:[0Eh]
	je	@@2
	add	bx, 4
	jmp	@@1
@@2:	mov	di, word ptr [bx+2]
	cmp	word ptr [di], 0
	je	@@3
	cmp	word ptr [di+7], 0
	je	@@3
	mov	bx, word ptr [di]
	mov	cx, word ptr [bx]
	mov	bx, word ptr [di+7]
	mov	dx, word ptr [bx]
	retf
@@3:	stc
	retf
sub_C0F9B_649B:	mov	ax, word ptr es:[0Eh]
	mov	bx, V_1E9F
@@1:	cmp	word ptr [bx], 0
	je	@@5
	mov	di, word ptr [bx+2]
@@2:	cmp	word ptr [di], 0
	je	@@4
	cmp	byte ptr [di+6], 0
	jne	@@3
	push	di
	mov	di, word ptr [di]
	cmp	word ptr [di], ax
	pop	di
	je	@@6
@@3:	add	di, 7
	jmp	@@2
@@4:	add	bx, 4
	jmp	@@1
@@5:	stc
	ret
@@6:	mov	bx, word ptr [bx]
	mov	ax, word ptr [bx]
	mov	dx, ax
	call	far ptr sub_CODE0_9517
	clc
	ret
sub_C0F9B_64D6:	mov	word ptr ds:[V_7230], ax
	mov	word ptr ds:[V_7232], dx
	mov	es, word ptr ds:[LEFT_OPERAND]
	mov	word ptr ds:[V_721C], es
	mov	es, word ptr ds:[RIGHT_OPERAND]
	mov	word ptr ds:[V_721E], es
	mov	word ptr ds:[V_7220], es
@@1:	mov	es, word ptr ds:[V_721C]
	mov	al, byte ptr es:[0]
	mov	es, word ptr ds:[V_721E]
	cmp	al, byte ptr es:[0]
	je	@@3
	call	sub_C0F9B_649B
	jb	@@2
	mov	word ptr ds:[V_721E], es
	jmp	@@1
@@2:	mov	cx, E_ILLEGAL_REGISTER
	call	far ptr ERROR_REPORT_FAR
	stc
	retf
@@3:	mov	es, word ptr ds:[V_721C]
	mov	ax, word ptr ds:[V_7230]
	mov	dx, word ptr ds:[V_7232]
	call	sub_C0F9B_6307
	jb	@@5
	push	es
	mov	es, word ptr ds:[V_721E]
	call	sub_C0F9B_6307
	jb	@@4
	mov	word ptr ds:[V_721E], es
	pop	es
	mov	word ptr ds:[V_721C], es
	mov	word ptr ds:[V_7230], ax
	mov	word ptr ds:[V_7232], dx
	jmp	@@3
@@4:	pop	ax
@@5:	mov	ax, word ptr ds:[V_7230]
	mov	dx, word ptr ds:[V_7232]
	mov	cx, 20h
@@6:	shr	dx, 1
	rcr	ax, 1
	jb	@@7
	loop	@@6
	stc
	retf
@@7:	rcl	ax, 1
	rcl	dx, 1
	mov	word ptr ds:[V_7230], ax
	mov	word ptr ds:[V_7232], dx
	sub	cl, 20h
	neg	cl
	mov	byte ptr ds:[V_7222], cl
	mov	ax, word ptr ds:[V_7230]
	mov	dx, word ptr ds:[V_7232]
	clc
	retf
sub_C0F9B_6576:	test	byte ptr es:[4], 4
	je	@@1
	mov	ax, E_RELATIVE_ILLEGAL
	call	far ptr sub_CODE0_951B
@@1:	testflag	word ptr ds:[MODE_FLAGS], MODEF_P186
	je	@@3
	xor	al, al
	mov	byte ptr ds:[V_7234], al
	mov	byte ptr ds:[V_7235], al
	mov	bx, offset R_C0F9B_65C4
	call	sub_C0F9B_65DE
	testflag	word ptr ds:[MODE_FLAGS], MODEF_P386
	jne	@@2
	mov	cl, byte ptr ds:[V_7235]
	xor	ch, ch
	inc	cx
	mov	ax, cx
	shl	cx, 1
	shl	cx, 1
	add	ax, cx
	add	al, byte ptr ds:[V_7234]
	adc	ah, 0
	cmp	ax, 14h
	retf
@@2:	cmp	byte ptr ds:[V_7235], 3
	retf
@@3:	stc
	retf
R_C0F9B_65C4:	add	byte ptr ds:[V_7234], cl
	inc	byte ptr ds:[V_7235]
	ret
sub_C0F9B_65CD:	mov	word ptr ds:[V_7236], bx
	mov	bx, offset R_C0F9B_65D8
	call	sub_C0F9B_65DE
	retf
R_C0F9B_65D8:	call	far ptr sub_CODE0_951F
	ret
sub_C0F9B_65DE:	mov	ax, word ptr es:[0Ah]
	mov	dx, word ptr es:[0Ch]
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
SET_SUBTITLE:	mov	word ptr ds:[V_6DCE], 0
	testflag	word ptr ds:[MODE_FLAGS], MODEF_IDEAL
	jne	@@1
	mov	word ptr ds:[STATEMENT_DISPATCHER], offset R_CODE0_F2B3
	mov	bl, byte ptr ds:[STRUC_IS_UNION+1]
	xor	bh, bh
	shl	bx, 1
	shl	bx, 1
	shl	bx, 1
	mov	di, bx
	add	di, V_2A32
	mov	ax, word ptr [di]
	add	ax, word ptr ds:[V_7306]
	mov	word ptr ds:[IDEAL_FIRST_KEYWORD], ax
	mov	ax, word ptr [di+2]
	mov	word ptr ds:[MASM_KEYWORD_LIMIT], ax
	mov	ax, word ptr [di+4]
	mov	word ptr ds:[NAMED_KEYWORD_TABLE], ax
	mov	ax, word ptr [di+6]
	mov	word ptr ds:[NAMED_KEYWORD_COUNT], ax
	retf
@@1:	mov	word ptr ds:[STATEMENT_DISPATCHER], offset R_CODE0_F401
	mov	bl, byte ptr ds:[STRUC_IS_UNION+1]
	xor	bh, bh
	shl	bx, 1
	shl	bx, 1
	mov	di, bx
	add	di, V_2A7A
	mov	ax, word ptr [di]
	add	ax, word ptr ds:[V_7306]
	mov	word ptr ds:[IDEAL_FIRST_KEYWORD], ax
	mov	ax, word ptr [di+2]
	mov	word ptr ds:[MASM_KEYWORD_LIMIT], ax
	retf
C0F9B	ends
CODE0	segment
	extrn	sub_CODE0_48AE:far
CODE0	ends
CODE0	segment
	extrn	sub_CODE0_951B:far
CODE0	ends
	end
