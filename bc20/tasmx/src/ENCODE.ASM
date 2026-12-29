; ENCODE.ASM: the bytes of data items and instructions. DATA_ITEM_ routines emit one item of DB to
; DT, RESERVE_ routines leave room for a "?". Each kind of instruction has an ENC_ or FPU_ routine
; that takes its operands, checks their kinds and sizes (NEED_, MATCH_, SIZE_) and emits prefixes,
; opcode, address bytes and fixups (the EMIT_ routines). The routine of each instruction by name is
; in INSTRUCT.ASM.
; A mark like (*1) in a comment stands beside another place in this program's code or data that a
; comment names: "ROUTINE (*1)" is the line marked (*1) in or near ROUTINE.
	.286p
	locals
	include	RECORDS.INC
	include	CONST.INC
	include	ERRNUM.INC
; what this module gives the others
	public	DATA_ITEM_DB, DATA_ITEM_DW, DATA_ITEM_DD, DATA_ITEM_DQ, DATA_ITEM_DF, DATA_ITEM_DT
	public	RESERVE_1, RESERVE_2, RESERVE_4, RESERVE_6, RESERVE_8, RESERVE_10, EMIT_OPCODE, EMIT_FWAIT
	public	FPU_TBYTE_OPERAND, FPU_MEMORY_OPERAND, FPU_MEMORY_NOWAIT, ENC_FNSTSW, ENC_FSTSW
	public	FPU_WORD_OPERAND, FPU_WORD_NOWAIT, FPU_REAL_OPERAND, FPU_LOAD_STORE_REAL
	public	FPU_INTEGER_LOAD_STORE, FPU_INTEGER_OPERAND, FPU_NO_OPERANDS_BODY, EMIT_CH_CL
	public	FPU_ONE_OPERAND, ENC_FPU_POP_BODY, FPU_TWO_OPERANDS, ENC_LOOP_BODY, ENC_LOOP_16_BODY
	public	ENC_LOOP_32_BODY, ENC_JCC_BODY, ENC_JMP, ENC_CALL, ENC_IN_OUT, ENC_NO_OPERANDS_W_BODY
	public	EMIT_OPCODE_CL, ENC_PREFIX_BODY, ENC_SEGMENT_PREFIX_BODY, EMIT_OPCODES_CL_CH, ENC_MOVS
	public	ENC_STRING_LOAD_BODY, ENC_XLAT_OPERAND, ENC_LOAD_FAR_BODY, ENC_LEA, RET_OPERAND
	public	ENC_ASCII_ADJUST_BODY, ENC_ONE_OPERAND_BODY, ENC_SHIFT_ROTATE_BODY, ENC_INT, ENC_ESC
	public	ENC_INC_DEC_BODY, ENC_XCHG, ENC_TEST, ENC_MOV, ENC_ARITHMETIC_BODY, ENC_PUSH, ENC_POP
	public	ENC_ENTER, ENC_ENTERW, ENC_ENTERD, INS_IMUL_3_OPERANDS, INS_IMUL_2_OPERANDS, ENC_INS
	public	ENC_DESCRIPTOR_TABLE_BODY, ENC_SYSTEM_SEGMENT_EMIT, ENC_BOUND, INS_ARPL_BODY
	public	ENC_LOAD_ACCESS_BODY, ENC_BIT_TEST_BODY, ENC_BIT_SCAN_BODY, ENC_MOVE_EXTEND_BODY
	public	ENC_SETCC_BODY, ENC_DOUBLE_SHIFT_EMIT, ENC_386_NO_OPERANDS_BODY, ENC_LOAD_FAR_386_BODY
	public	ENC_BSWAP, ENC_EXCHANGE_ADD_BODY, ENC_INVLPG, OPERAND_BASE_SEGMENT, NEED_POINTER
	public	ERROR_NOT_SCALAR, WARN_NEEDS_BRACKETS, CHECK_OPERAND_SIZE, PUSH_OPERAND_SIZE
	public	NEED_POINTER_SIZE, SAME_SIZE_IF_KNOWN, CHECK_NO_REGISTERS, NEED_ABSOLUTE, NEED_PLAIN_VALUE
	public	SIZE_FROM_TYPE, OPERAND_FRAME, ERROR_CLEAR_REGISTERS, ERROR_REPORT_CLEAR, CHECK_UNSIGNED_16
	public	CHECK_SIGNED_16, CHECK_RANGE_32, VALUE_ERROR, CHECK_VALUE_SIGN
; routines of the other modules
	extrn	CHECK_POINTER_KIND:near, CLEAR_EMITTED:near, CURRENT_LOCATION:near, DEFAULT_SEG_DS:near
	extrn	DEFAULT_SEG_ES:near, EMIT_3WORDS:near, EMIT_BYTE:near, EMIT_BYTES:near, EMIT_DWORD:near
	extrn	EMIT_LONG_VALUE:near, EMIT_OVERRIDE_BYTE:near, EMIT_PREFIX_BYTE:near
	extrn	EMIT_SIZE_PREFIX_BYTE:near, EMIT_WORD:near, ERROR_REPORT:near, FLUSH_EMITTED:near
	extrn	FLUSH_EMITTED_ANY:near, IS_ADDRESS_SYMBOL:near, IS_EXTERNAL_SYMBOL:near
	extrn	IS_REGISTER_SYMBOL:near, MAKE_MEMORY_OPERAND:near, MARK_REFERENCED:near, NEED_SCALAR:near
	extrn	NEW_OPERAND:near, NOTE_EMULATOR_FIXUP:near, NOTE_FIXUP_KIND:near, NOTE_UNDEFINED:near
	extrn	NUMBER_VALUE:near, NUMBER_VALUE_DWORD:near, NUMBER_VALUE_PWORD:near, NUMBER_VALUE_QWORD:near
	extrn	NUMBER_VALUE_TBYTE:near, OPERAND_AS_POINTER:near, OPERAND_VALUE_FORM:near
	extrn	OUTERMOST_SEGMENT:near, RESERVE_BYTES:near, RESOLVE_OPERAND:near, SEGMENT_FRAME_SYMBOL:near
	extrn	SEGMENT_USE32_FLAG:near, SYMBOL_CURRENT_VALUE:near, SYMBOL_NAME:near
	extrn	ADDRESS_HANDLE:far, HANDLE_ADDRESS:far, NEW_OBJ_EXTERN:far, SMALL_ADDRESS_HANDLE:far
; the variables and tables of DATA.ASM this module uses
	extrn	ADDR_REG_CODES:abs, ADDR_RM_CODES:abs, CURRENT_SEGMENT:abs, CURRENT_STRUCTURE:abs
	extrn	DEFAULT_SEGMENT_REG:abs, DEST_WRITTEN_FLAG:abs, EMU_FIDRQQ:abs, EMU_FIWRQQ:abs
	extrn	FIRST_REGISTER_SYMBOL:abs, FPU_SEG_FIXUPS_1:abs, FPU_SEG_FIXUPS_2:abs, LEFT_OPERAND:abs
	extrn	LINE_STATUS_FLAGS:abs, LOCATION_COUNTER:abs, MIDDLE_OPERAND:abs, MODEL_AND_LANGUAGE:abs
	extrn	MODE_FLAGS:abs, MOV_SPECIAL_OPCODES:abs, OPTION_FLAGS:abs, PASS_FLAGS:abs, REG_AX:abs
	extrn	REG_BP:abs, REG_CL:abs, REG_CS:abs, REG_DX:abs, REG_EAX:abs, REG_ES:abs, REG_SS:abs
	extrn	RIGHT_OPERAND:abs, SEGMENT_PREFIXES:abs, SEGMENT_SYMBOLS:abs, SIZE_CODES_BY_TYPE:abs
	extrn	SIZE_CODES_SPECIAL:abs, WARNING_FLAGS:abs
SEG1	segment word public 'CODE'
	assume	cs:SEG1
; DATA_ITEM_DB, DATA_ITEM_DW, DATA_ITEM_DD, DATA_ITEM_DQ, DATA_ITEM_DF, DATA_ITEM_DT: one item of
; DB (a byte, or a string's bytes), DW, DD, DQ, DF or DT emitted: AX its size in bytes; for an
; address or a PTR-typed value BH its pointer kind (1 near, 2 far, 3 near 32-bit, 4 far 48-bit)
; with BL and DI the type it points to (ITEM_TYPE), kept by the caller in DATA_PTR_TARGET_CODE and
; DATA_PTR_TARGET for the debug pointer type; BH 0 for a plain value.
DATA_ITEM_DB:	call	START_OPERAND_ONLY
	call	NEED_SCALAR
	test	byte ptr es:[bp+OPND_FLAGS], OPNDF_NUMBER_IS_TEXT
	je	@@4
	call	NEED_ABSOLUTE
	mov	ah, byte ptr es:[bp+OPND_FLAGS]
	and	ah, OPNDF_NEGATIVE
	push	ax
	mov	ax, word ptr es:[bp+OPND_NUMBER_NAME]
	call	far ptr HANDLE_ADDRESS
	pop	ax
	call	SYMBOL_NAME
	call	NUMBER_VALUE
	push	cx
	jcxz	@@3
	cld
@@1:	mov	al, byte ptr [bx]
	inc	bx
	push	bx
	call	EMIT_BYTE
	pop	bx
	cmp	word ptr ds:[CURRENT_STRUCTURE], 0
	je	@@2
	push	bx
	push	cx
	call	FLUSH_EMITTED_ANY
	pop	cx
	pop	bx
	push	bx
	call	CLEAR_EMITTED
	pop	bx
@@2:	loop	@@1
@@3:	call	FLUSH_EMITTED_ANY
	pop	ax
	xor	bh, bh
	ret
@@4:	call	BYTE_VALUE
	call	EMIT_IMM8
	call	FLUSH_EMITTED_ANY
	mov	ax, 1
	xor	bh, bh
	ret
DATA_ITEM_DW:	call	START_ONE_OPERAND
	test	byte ptr es:[bp+OPND_SIZE], TC_TYPED
	jne	@@6
	call	NEED_SCALAR
	call	WORD_VALUE
	call	EMIT_IMM16
	push	es
	push	bp
	call	FLUSH_EMITTED_ANY
	pop	bp
	pop	es
	mov	ax, 2
	test	byte ptr es:[bp+OPND_STATE], OPSTF_PTR_TYPE
	jne	@@5
	xor	bh, bh
	ret
@@5:	mov	bh, 1
	jmp	ITEM_TYPE_OVERRIDE
@@6:	call	WORD_ADDRESS_VALUE
	call	EMIT_IMM16
	push	es
	push	bp
	call	FLUSH_EMITTED_ANY
	pop	bp
	pop	es
	mov	ax, 2
	mov	bh, 1
	jmp	ITEM_TYPE
; DATA_ITEM_DD: one DD item: a number (or real) as 4 bytes, a 32-bit immediate, or an address: a
; 32-bit offset under 32-bit addressing, else a 16-bit far address; AX = 4, BH the pointer kind
; for the debug type (2 far, 3 near 32-bit; also for a PTR-typed immediate), 0 for a plain value.
DATA_ITEM_DD	label	near
	call	START_OPERAND_ONLY
	test	byte ptr es:[bp+OPND_STATE], OPSTF_OFFSET
	jne	@@7
	test	byte ptr es:[bp+OPND_SIZE], TC_TYPED
	jne	@@11
@@7:	call	NEED_SCALAR
	test	byte ptr es:[bp+OPND_FLAGS], OPNDF_NUMBER_IS_TEXT
	je	@@8
	call	NEED_ABSOLUTE
	mov	ah, byte ptr es:[bp+OPND_FLAGS]
	and	ah, OPNDF_NEGATIVE
	push	ax
	mov	ax, word ptr es:[bp+OPND_NUMBER_NAME]
	call	far ptr HANDLE_ADDRESS
	pop	ax
	call	SYMBOL_NAME
	call	NUMBER_VALUE_DWORD
	les	bp, dword ptr ds:[LEFT_OPERAND]
	call	EMIT_4_BYTES
	call	FLUSH_EMITTED_ANY
	mov	ax, 4
	xor	bh, bh
	ret
@@8:	call	NEED_PLAIN_VALUE
	call	EMIT_IMM32
	push	es
	push	bp
	call	FLUSH_EMITTED_ANY
	pop	bp
	pop	es
	test	byte ptr es:[bp+OPND_STATE], OPSTF_PTR_TYPE
	jne	@@9
	mov	ax, 4
	xor	bh, bh
	ret
@@9:	call	IS_32BIT_OPERAND
	mov	bh, 2
	jae	@@10
	mov	bh, 3
@@10:	mov	ax, 4
	jmp	ITEM_TYPE_OVERRIDE
@@11:	call	RESOLVE_OPERAND
	call	IS_32BIT_ADDRESSING
	jae	@@12
	call	DWORD_ADDRESS_VALUE
	call	EMIT_IMM32
	push	es
	push	bp
	call	FLUSH_EMITTED_ANY
	pop	bp
	pop	es
	mov	ax, 4
	mov	bh, 3
	jmp	ITEM_TYPE
@@12:	call	FAR16_OFFSET_VALUE
	call	EMIT_FAR_16
	push	es
	push	bp
	call	FLUSH_EMITTED_ANY
	pop	bp
	pop	es
	mov	ax, 4
	mov	bh, 2
	jmp	ITEM_TYPE
DATA_ITEM_DQ	label	near
	call	START_OPERAND_ONLY
	call	NEED_SCALAR
	test	byte ptr es:[bp+OPND_FLAGS], OPNDF_NUMBER_IS_TEXT
	je	@@13
	call	NEED_ABSOLUTE
	mov	ah, byte ptr es:[bp+OPND_FLAGS]
	and	ah, OPNDF_NEGATIVE
	push	ax
	mov	ax, word ptr es:[bp+OPND_NUMBER_NAME]
	call	far ptr HANDLE_ADDRESS
	pop	ax
	call	SYMBOL_NAME
	call	NUMBER_VALUE_QWORD
	les	bp, dword ptr ds:[LEFT_OPERAND]
	call	EMIT_8_BYTES
	call	FLUSH_EMITTED_ANY
	mov	ax, 8
	xor	bh, bh
	ret
@@13:	call	NEED_PLAIN_VALUE
	call	EMIT_QWORD_ADDRESS
	call	FLUSH_EMITTED_ANY
	mov	ax, 8
	xor	bh, bh
	ret
DATA_ITEM_DF	label	near
	call	START_OPERAND_ONLY
	test	byte ptr es:[bp+OPND_STATE], OPSTF_OFFSET
	jne	@@14
	test	byte ptr es:[bp+OPND_SIZE], TC_TYPED
	jne	@@17
@@14:	call	NEED_SCALAR
	test	byte ptr es:[bp+OPND_FLAGS], OPNDF_NUMBER_IS_TEXT
	je	@@15
	call	NEED_ABSOLUTE
	mov	ah, byte ptr es:[bp+OPND_FLAGS]
	and	ah, OPNDF_NEGATIVE
	push	ax
	mov	ax, word ptr es:[bp+OPND_NUMBER_NAME]
	call	far ptr HANDLE_ADDRESS
	pop	ax
	call	SYMBOL_NAME
	call	NUMBER_VALUE_PWORD
	les	bp, dword ptr ds:[LEFT_OPERAND]
	call	EMIT_6_BYTES
	call	FLUSH_EMITTED_ANY
	mov	ax, 6
	xor	bh, bh
	ret
@@15:	call	NEED_PLAIN_VALUE
	call	EMIT_PWORD_ADDRESS
	push	es
	push	bp
	call	FLUSH_EMITTED_ANY
	pop	bp
	pop	es
	mov	ax, 6
	test	byte ptr es:[bp+OPND_STATE], OPSTF_PTR_TYPE
	jne	@@16
	xor	bh, bh
	ret
@@16:	mov	bh, 4
	jmp	short ITEM_TYPE_OVERRIDE
@@17:	call	CHECK_NO_REGISTERS
	call	EMIT_FAR_32
	push	es
	push	bp
	call	FLUSH_EMITTED_ANY
	pop	bp
	pop	es
	mov	ax, 6
	mov	bh, 4
	jmp	short ITEM_TYPE
DATA_ITEM_DT	label	near
	call	START_OPERAND_ONLY
	call	NEED_SCALAR
	test	byte ptr es:[bp+OPND_FLAGS], OPNDF_NUMBER_IS_TEXT
	je	@@18
	call	NEED_ABSOLUTE
	mov	ah, byte ptr es:[bp+OPND_FLAGS]
	and	ah, OPNDF_NEGATIVE
	push	ax
	mov	ax, word ptr es:[bp+OPND_NUMBER_NAME]
	call	far ptr HANDLE_ADDRESS
	pop	ax
	call	SYMBOL_NAME
	call	NUMBER_VALUE_TBYTE
	les	bp, dword ptr ds:[LEFT_OPERAND]
	call	EMIT_10_BYTES
	call	FLUSH_EMITTED_ANY
	mov	ax, 0Ah
	xor	bh, bh
	ret
@@18:	call	NEED_PLAIN_VALUE
	call	EMIT_TBYTE_ADDRESS
	call	FLUSH_EMITTED_ANY
	mov	ax, 0Ah
	xor	bh, bh
	ret
; ITEM_TYPE_OVERRIDE, ITEM_TYPE: a data item's target type for its debug pointer type: BL the type
; code (the size code less 60h) and DI the type, from its PTR type (OPND_PTR_SIZE, OPND_PTR_TYPE)
; or from its own (OPND_SIZE, OPND_TYPE).
ITEM_TYPE_OVERRIDE	label	near
@@19:	mov	bl, byte ptr es:[bp+OPND_PTR_SIZE]
	sub	bl, 60h
	mov	di, word ptr es:[bp+OPND_PTR_TYPE]
	ret
ITEM_TYPE	label	near
@@20:	mov	bl, byte ptr es:[bp+OPND_SIZE]
	sub	bl, 60h
	mov	di, word ptr es:[bp+OPND_TYPE]
	ret

; RESERVE_1, RESERVE_2, RESERVE_4, RESERVE_6, RESERVE_8, RESERVE_10: a "?" value of DB, DW, DD,
; DF/DP, DQ or DT.
RESERVE_1:	mov	ax, 1
	xor	cx, cx
	push	ax
	call	RESERVE_BYTES
	pop	ax
	mov	cx, 0
	ret
RESERVE_2:	mov	ax, 2
	xor	cx, cx
	push	ax
	call	RESERVE_BYTES
	pop	ax
	mov	cx, 0
	ret
RESERVE_4:	mov	ax, 4
	xor	cx, cx
	push	ax
	call	RESERVE_BYTES
	pop	ax
	mov	cx, 0
	ret
RESERVE_6:	mov	ax, 6
	xor	cx, cx
	push	ax
	call	RESERVE_BYTES
	pop	ax
	mov	cx, 0
	ret
RESERVE_8:	mov	ax, 8
	xor	cx, cx
	push	ax
	call	RESERVE_BYTES
	pop	ax
	mov	cx, 0
	ret
RESERVE_10:	mov	ax, 0Ah
	xor	cx, cx
	push	ax
	call	RESERVE_BYTES
	pop	ax
	mov	cx, 0
	ret

; EMIT_OPCODE: an instruction of one byte, CL: emitted on a line of its own.
EMIT_OPCODE:	call	CLEAR_EMITTED
	mov	al, cl
	call	EMIT_BYTE
	jmp	FLUSH_EMITTED_ANY

; EMIT_FWAIT: FWAIT (9Bh); in emulation mode (MODEF_EMUL, EMUL or /e) NOP and FWAIT (90h 9Bh)
; with the emulator's fixup (FIWRQQ).
EMIT_FWAIT:	call	CLEAR_EMITTED
	test	word ptr ds:[MODE_FLAGS], MODEF_EMUL
	jne	@@1
	mov	al, 9Bh
	call	EMIT_BYTE
	jmp	FLUSH_EMITTED
@@1:	mov	di, EMU_FIWRQQ
	call	EMULATOR_FIXUP
	mov	al, 90h
	call	EMIT_BYTE
	mov	al, 9Bh
	call	EMIT_BYTE
	jmp	FLUSH_EMITTED

; FPU_TBYTE_OPERAND: see the comment at FPU_REAL_OPERAND, below.
FPU_TBYTE_OPERAND:	call	START_ONE_OPERAND
	call	WARN_NEEDS_BRACKETS
	call	SIZE_TBYTE
	call	ERROR_IMMEDIATE
	call	EMIT_FPU_OPCODE
	jmp	FLUSH_EMITTED

; FPU_MEMORY_OPERAND: see the comment at FPU_REAL_OPERAND, below.
FPU_MEMORY_OPERAND:	call	START_ONE_OPERAND
	call	WARN_NEEDS_BRACKETS
	call	ERROR_IMMEDIATE
	test	cl, 10h
	je	@@1
	call	EMIT_FWAIT_IF
@@1:	call	EMIT_FPU_OPCODE
	jmp	FLUSH_EMITTED

; FPU_MEMORY_NOWAIT: see the comment at FPU_REAL_OPERAND, below.
FPU_MEMORY_NOWAIT:	call	START_ONE_OPERAND
	call	WARN_NEEDS_BRACKETS
	call	ERROR_IMMEDIATE
	call	ERROR_CANT_EMULATE
	call	EMIT_OPCODE_CH
	jmp	FLUSH_EMITTED

; ENC_FNSTSW: the encoder of FNSTSW: a word operand ("Can't emulate" under emulation); FNSTSW AX
; as DF E0 when MODEF_P287 is set (287 or later, inferred); otherwise a memory word with the
; opcode CH and no FWAIT.
ENC_FNSTSW:	call	START_ONE_OPERAND
	call	WARN_NEEDS_BRACKETS
	call	SIZE_WORD
	call	ERROR_CANT_EMULATE
	test	word ptr ds:[MODE_FLAGS], MODEF_P287
	je	@@1
	mov	al, byte ptr es:[bp+OPND_FLAGS]
	and	al, OPNDF_REGISTER+OPNDF_MEMORY
	xor	al, OPNDF_REGISTER
	jne	@@1
	mov	ax, word ptr es:[bp+OPND_BASE]
	cmp	ax, word ptr ds:[REG_AX]
	jne	@@1
	call	NEED_REGISTER
	mov	al, 0DFh
	call	EMIT_BYTE
	mov	al, 0E0h
	call	EMIT_BYTE
	jmp	FLUSH_EMITTED
@@1:	call	ERROR_IMMEDIATE
	call	EMIT_OPCODE_CH
	jmp	FLUSH_EMITTED

; ENC_FSTSW: the encoder of FSTSW: a word operand; with MODEF_P287 (287 or later, inferred)
; FSTSW AX is 9B DF E0 (with the emulator's fixup under emulation) and a memory word gets an
; explicit FWAIT (none under emulation) before EMIT_FPU_OPCODE; without it only the memory form,
; EMIT_FPU_OPCODE supplying the FWAIT.
ENC_FSTSW:	call	START_ONE_OPERAND
	call	WARN_NEEDS_BRACKETS
	call	SIZE_WORD
	test	word ptr ds:[MODE_FLAGS], MODEF_P287
	je	@@4
	mov	al, byte ptr es:[bp+OPND_FLAGS]
	and	al, OPNDF_REGISTER+OPNDF_MEMORY
	xor	al, OPNDF_REGISTER
	jne	@@2
	mov	ax, word ptr es:[bp+OPND_BASE]
	cmp	ax, word ptr ds:[REG_AX]
	jne	@@3
	call	NEED_REGISTER
	test	word ptr ds:[MODE_FLAGS], MODEF_EMUL
	je	@@1
	mov	di, EMU_FIDRQQ
	call	EMULATOR_FIXUP
@@1:	mov	al, 9Bh
	call	EMIT_BYTE
	mov	al, 0DFh
	call	EMIT_BYTE
	mov	al, 0E0h
	call	EMIT_BYTE
	jmp	FLUSH_EMITTED
@@2:	test	word ptr ds:[MODE_FLAGS], MODEF_EMUL
	jne	@@4
@@3:	mov	al, 9Bh
	call	EMIT_BYTE
@@4:	call	ERROR_IMMEDIATE
	call	EMIT_FPU_OPCODE
	jmp	FLUSH_EMITTED

; FPU_WORD_OPERAND: see the comment at FPU_REAL_OPERAND, below.
FPU_WORD_OPERAND:	call	START_ONE_OPERAND
	call	WARN_NEEDS_BRACKETS
	call	SIZE_WORD
	call	ERROR_IMMEDIATE
	test	cl, 10h
	je	@@1
	call	EMIT_FWAIT_IF
@@1:	call	EMIT_FPU_OPCODE
	jmp	FLUSH_EMITTED

; FPU_WORD_NOWAIT: see the comment at FPU_REAL_OPERAND, below.
FPU_WORD_NOWAIT:	call	START_ONE_OPERAND
	call	WARN_NEEDS_BRACKETS
	call	SIZE_WORD
	call	ERROR_IMMEDIATE
	call	ERROR_CANT_EMULATE
	call	EMIT_OPCODE_CH
	jmp	FLUSH_EMITTED

; FPU_REAL_OPERAND, FPU_LOAD_STORE_REAL, FPU_INTEGER_LOAD_STORE, FPU_INTEGER_OPERAND,
; FPU_TBYTE_OPERAND, FPU_WORD_OPERAND, FPU_WORD_NOWAIT, FPU_MEMORY_OPERAND, FPU_MEMORY_NOWAIT: the
; coprocessor encoders' operand forms: a doubleword or quadword real; a real or ten bytes (FLD,
; FSTP; ten bytes use opcode DBh); an integer of a word to a quadword (FILD, FISTP); a word or
; doubleword integer; ten bytes (FBLD, FBSTP); a word (control/status word), with or without the
; wait; a memory block (environment, state), with or without the wait.
FPU_REAL_OPERAND:	call	START_ONE_OPERAND
	call	WARN_NEEDS_BRACKETS
	call	NEED_REAL_SIZE
	call	ERROR_IMMEDIATE
	call	EMIT_FPU_SIZED
	jmp	FLUSH_EMITTED
FPU_LOAD_STORE_REAL:	call	START_ONE_OPERAND
	call	WARN_NEEDS_BRACKETS
	call	NEED_REAL_OR_TBYTE
	call	ERROR_IMMEDIATE
	cmp	byte ptr es:[bp+OPND_SIZE], TC_TBYTE
	jne	@@1
	mov	ch, 0DBh
	call	EMIT_FPU_OPCODE
	jmp	FLUSH_EMITTED
@@1:	mov	cl, ch
	mov	ch, 0D9h
	call	EMIT_FPU_SIZED
	jmp	FLUSH_EMITTED
FPU_INTEGER_LOAD_STORE:	call	START_ONE_OPERAND
	call	WARN_NEEDS_BRACKETS
	call	NEED_INTEGER_SIZE
	call	ERROR_IMMEDIATE
	cmp	byte ptr es:[bp+OPND_SIZE], TC_QWORD
	jne	@@1
	mov	ch, 0DBh
	call	EMIT_FPU_SIZED
	jmp	FLUSH_EMITTED
@@1:	mov	cl, ch
	mov	ch, 0DBh
	call	EMIT_FPU_SIZED
	jmp	FLUSH_EMITTED
FPU_INTEGER_OPERAND:	call	START_ONE_OPERAND
	call	WARN_NEEDS_BRACKETS
	call	NEED_WORD_OR_DWORD
	call	ERROR_IMMEDIATE
	call	EMIT_FPU_SIZED
	jmp	FLUSH_EMITTED

; FPU_NO_OPERANDS_BODY: a coprocessor instruction without memory operand, the two opcode bytes CH,
; CL (the no-operand instructions, and the forms with ST(1) implied): under /e the emulator's
; fixup (slot EMU_FIDRQQ) and an FWAIT; otherwise an FWAIT, left out when a 287 or 387 is selected
; (MODEF_P287, set by .287 and .387 and also by .286 and later) except for the DBh group
; (FCLEX, FDISI, FENI, FINIT, FSETPM), which always gets one; then CH and CL on a line of their
; own.
FPU_NO_OPERANDS_BODY:	call	CLEAR_EMITTED
	test	word ptr ds:[MODE_FLAGS], MODEF_EMUL
	je	@@1
	mov	di, EMU_FIDRQQ
	call	EMULATOR_FIXUP
	jmp	short @@2
@@1:	cmp	ch, 0DBh
	je	@@2
	test	word ptr ds:[MODE_FLAGS], MODEF_P287
	jne	@@3
@@2:	mov	al, 9Bh
	call	EMIT_BYTE
@@3:	mov	al, ch
	call	EMIT_BYTE
	mov	al, cl
	call	EMIT_BYTE
	jmp	FLUSH_EMITTED

; EMIT_CH_CL: the opcode bytes CH, CL on a line of their own.
EMIT_CH_CL:	call	CLEAR_EMITTED
	mov	al, ch
	call	EMIT_BYTE
	mov	al, cl
	call	EMIT_BYTE
	jmp	FLUSH_EMITTED

; FPU_ONE_OPERAND, FPU_TWO_OPERANDS, FPU_TWO_OPERANDS_BODY: FPU instructions with one or two stack
; registers.
FPU_ONE_OPERAND:	call	START_ONE_OPERAND
	call	ERROR_NOT_SCALAR
	call	FPU_REGISTER_NUMBER
	call	EMIT_FPU_REGISTER_FORM
	jmp	FLUSH_EMITTED

; ENC_FPU_POP_BODY: the encoding ENC_FPU_POP chooses (its operands checked, the bytes emitted).
ENC_FPU_POP_BODY:	call	START_TWO_OPERANDS
	call	ERROR_NOT_SCALAR
	call	FPU_REGISTER_NUMBER
	mov	dh, cl
	push	dx
	cmp	byte ptr es:[bp+OPND_VALUE], 0
	je	FPU_TWO_OPERANDS_BODY
	mov	ax, E_INVALID_OPERANDS
	call	ERROR_REPORT_AX
	mov	byte ptr es:[bp+OPND_VALUE], 0
	jmp	short FPU_TWO_OPERANDS_BODY
FPU_TWO_OPERANDS:	push	dx
	call	START_TWO_OPERANDS
	call	ERROR_NOT_SCALAR
	call	FPU_REGISTER_NUMBER
; FPU_TWO_OPERANDS_BODY: FPU_TWO_OPERANDS with the right operand's register in CL: the left
; operand's register, then ST as one of the two and the bytes emitted.
FPU_TWO_OPERANDS_BODY:	les	bp, dword ptr ds:[LEFT_OPERAND]
	call	ERROR_NOT_SCALAR
	call	FPU_REGISTER_NUMBER
	pop	dx
	cmp	byte ptr es:[bp+OPND_VALUE], 0
	je	@@1
	les	bp, dword ptr ds:[RIGHT_OPERAND]
	cmp	byte ptr es:[bp+OPND_VALUE], 0
	jne	@@2
	or	ch, 4
	mov	dh, cl
	les	bp, dword ptr ds:[LEFT_OPERAND]
	mov	al, byte ptr es:[bp+OPND_VALUE]
	les	bp, dword ptr ds:[RIGHT_OPERAND]
	mov	byte ptr es:[bp+OPND_VALUE], al
@@1:	mov	cl, dh
	les	bp, dword ptr ds:[RIGHT_OPERAND]
	call	EMIT_FPU_REGISTER_FORM
	jmp	FLUSH_EMITTED
@@2:	mov	ax, E_INVALID_OPERANDS
	call	ERROR_REPORT_AX
	jmp	FLUSH_EMITTED

; ERROR_CANT_EMULATE: under /e, "Can't emulate 8087 instruction".
ERROR_CANT_EMULATE:	test	word ptr ds:[MODE_FLAGS], MODEF_EMUL
	jne	@@1
	ret
@@1:	mov	ax, E_CANT_EMULATE_8087
	jmp	ERROR_REPORT_AX

; EMIT_FWAIT_IF: an FWAIT (9Bh) only when a 287 or 387 is selected (MODEF_P287, set by .287
; and .387 and also by .286 and later) and not under /e: there EMIT_FPU_OPCODE leaves its own
; FWAIT out, so the instructions whose CL bit 4 asks for a wait (FPU_MEMORY_OPERAND,
; FPU_WORD_OPERAND) get one this way.
EMIT_FWAIT_IF:	test	word ptr ds:[MODE_FLAGS], MODEF_P287
	je	@@1
	test	word ptr ds:[MODE_FLAGS], MODEF_EMUL
	jne	@@1
	mov	al, 9Bh
	jmp	EMIT_BYTE
@@1:	ret

; ENC_LOOP_BODY: the body of ENC_LOOP.
ENC_LOOP_BODY:	call	START_ONE_OPERAND
	call	NEED_CODE_TARGET
	jmp	short LOOP_EMIT

; ENC_LOOP_16_BODY: the encoding ENC_LOOP_16 chooses (its operands checked, the bytes emitted).
ENC_LOOP_16_BODY:	call	START_ONE_OPERAND
	call	NEED_CODE_TARGET
	call	EMIT_ADSIZE_16
	jmp	short LOOP_EMIT

; ENC_LOOP_32_BODY: the encoding ENC_LOOP_32 chooses (its operands checked, the bytes emitted).
ENC_LOOP_32_BODY:	call	START_ONE_OPERAND
	call	NEED_CODE_TARGET
	call	EMIT_ADSIZE_32
; LOOP_EMIT: emit the loop or JCXZ instruction CL to the target ES:BP: a short jump, unless JUMPS
; is on (MODEF_JUMPS) and the target is not SHORT (TC_TYPED+TC_SHORT). Then a far target
; (TC_TYPED+TC_FAR) that JUMP_WITHIN_SEGMENT does not place in this segment (always so without
; SMART) gets CL with displacement 2, a short JMP over the next instruction, and a far JMP (EAh),
; whatever its distance; any other target that SHORT_JUMP_REACHES finds out of short range gets the
; same with a near JMP (E9h); the rest keep the short jump.
LOOP_EMIT:	test	word ptr ds:[MODE_FLAGS], MODEF_JUMPS
	je	@@2
	mov	al, byte ptr es:[bp+OPND_SIZE]
	cmp	al, TC_TYPED+TC_SHORT
	je	@@2
	cmp	al, TC_TYPED+TC_FAR
	jne	@@1
	call	JUMP_WITHIN_SEGMENT
	jae	@@1
	mov	al, cl
	call	EMIT_BYTE
	mov	al, 2
	call	EMIT_BYTE
	mov	al, 0EBh
	call	EMIT_BYTE
	call	OPERAND_ADDRESS_SIZE
	add	al, 3
	call	EMIT_BYTE
	mov	cl, 0EAh
	call	EMIT_FAR_DIRECT
	jmp	FLUSH_EMITTED
@@1:	call	SHORT_JUMP_REACHES
	jae	@@2
	mov	al, cl
	call	EMIT_BYTE
	mov	al, 2
	call	EMIT_BYTE
	mov	al, 0EBh
	call	EMIT_BYTE
	call	OPERAND_ADDRESS_SIZE
	inc	al
	call	EMIT_BYTE
	mov	cl, 0E9h
	call	EMIT_RELATIVE_JUMP
	jmp	FLUSH_EMITTED
@@2:	call	EMIT_SHORT_JUMP
	jmp	FLUSH_EMITTED

; ENC_JCC_BODY: the encoding ENC_JCC chooses (its operands checked, the bytes emitted).
ENC_JCC_BODY:	call	START_ONE_OPERAND
	call	NEED_CODE_TARGET
	test	word ptr ds:[MODE_FLAGS], MODEF_JUMPS+MODEF_P386
	je	@@1
	mov	al, byte ptr es:[bp+OPND_SIZE]
	cmp	al, TC_TYPED+TC_SHORT
	je	@@1
	cmp	al, TC_TYPED+TC_FAR
	jne	@@2
	call	JUMP_WITHIN_SEGMENT
	jae	@@2
	mov	al, cl
	xor	al, 1
	call	EMIT_BYTE
	call	OPERAND_ADDRESS_SIZE
	add	al, 3
	call	EMIT_BYTE
	mov	cl, 0EAh
	call	EMIT_FAR_DIRECT
	jmp	FLUSH_EMITTED
@@1:	call	EMIT_SHORT_JUMP
	jmp	FLUSH_EMITTED
@@2:	call	SHORT_JUMP_REACHES
	jae	@@1
	test	word ptr ds:[MODE_FLAGS], MODEF_P386
	jne	@@3
	mov	al, cl
	xor	al, 1
	call	EMIT_BYTE
	call	OPERAND_ADDRESS_SIZE
	inc	al
	call	EMIT_BYTE
	mov	cl, 0E9h
	call	EMIT_RELATIVE_JUMP
	jmp	FLUSH_EMITTED
@@3:	mov	al, 0Fh
	call	EMIT_BYTE
; JCC_NEAR_386: a 386 near conditional jump (0F 8x).
JCC_NEAR_386	label	near
	xor	cl, 0F0h
	call	EMIT_RELATIVE_JUMP
	jmp	FLUSH_EMITTED

; ENC_JMP: the encoder of JMP.
ENC_JMP:	call	START_ONE_OPERAND
	test	byte ptr es:[bp+OPND_FLAGS], OPNDF_MEMORY
	jne	@@1
	call	JMP_TARGET_KIND
	jae	@@2
@@1:	call	WARN_NEEDS_BRACKETS
	call	NEED_JUMP_SIZE
	call	NEED_REG_OR_MEMORY
	mov	cl, 20h
	call	INDIRECT_JUMP_FORM
	jmp	FLUSH_EMITTED
@@2:	mov	al, byte ptr es:[bp+OPND_SIZE]
	cmp	al, TC_TYPED+TC_SHORT
	je	@@5
	cmp	al, TC_TYPED+TC_FAR
	jne	@@4
	test	word ptr ds:[MODE_FLAGS], MODEF_NOQUIRKS
	mov	bx, offset JUMP_WITHIN_SEGMENT_ANY
	je	@@3
	mov	bx, offset JUMP_WITHIN_SEGMENT
@@3:	call	bx
	jae	@@4
	mov	cl, 0EAh
	call	EMIT_FAR_DIRECT
	jmp	FLUSH_EMITTED
@@4:	call	SHORT_JUMP_REACHES
	jae	@@5
	mov	cl, 0E9h
	call	EMIT_RELATIVE_JUMP
	jmp	FLUSH_EMITTED
@@5:	mov	cl, 0EBh
	call	EMIT_SHORT_JUMP
	jmp	FLUSH_EMITTED

; ENC_CALL: the encoder of CALL (from INS_CALL): an operand in memory, or one CALL_TARGET_KIND
; sends the indirect way, is checked (WARN_NEEDS_BRACKETS, NEED_JUMP_SIZE: a word, doubleword or
; quadword, or six bytes under .386) and emitted as FFh /2 or /3 (INDIRECT_JUMP_FORM, CL = 10h); a
; far label (TC_TYPED+TC_FAR) gives a far CALL (9Ah), or under SMART with the target in this segment
; (JUMP_WITHIN_SEGMENT) PUSH CS (0Eh) and a near CALL; any other label a near CALL (E8h).
ENC_CALL:	call	START_ONE_OPERAND
	test	byte ptr es:[bp+OPND_FLAGS], OPNDF_MEMORY
	jne	@@1
	call	CALL_TARGET_KIND
	jae	@@2
@@1:	call	WARN_NEEDS_BRACKETS
	call	NEED_JUMP_SIZE
	call	NEED_REG_OR_MEMORY
	mov	cl, 10h
	call	INDIRECT_JUMP_FORM
	jmp	FLUSH_EMITTED
@@2:	cmp	byte ptr es:[bp+OPND_SIZE], TC_TYPED+TC_FAR
	jne	@@4
	call	JUMP_WITHIN_SEGMENT
	jae	@@3
	mov	cl, 9Ah
	call	EMIT_FAR_DIRECT
	jmp	FLUSH_EMITTED
@@3:	mov	al, 0Eh
	call	EMIT_BYTE
@@4:	mov	cl, 0E8h
	call	EMIT_RELATIVE_JUMP
	jmp	FLUSH_EMITTED

; ENC_IN_OUT: the encoder of IN, OUT.
ENC_IN_OUT:	call	START_TWO_OPERANDS
	les	bp, dword ptr ds:[LEFT_OPERAND]
	call	ERROR_NOT_SCALAR
	call	NEED_REGISTER_SIZE
	call	NEED_REGISTER
	test	byte ptr es:[bp+OPND_FLAGS], OPNDF_REGISTER
	je	@@4
	mov	ax, word ptr es:[bp+OPND_BASE]
	call	REGISTER_NUMBER
	and	al, al
	jne	@@2
	les	bp, dword ptr ds:[RIGHT_OPERAND]
	call	ERROR_NOT_SCALAR
	mov	al, byte ptr es:[bp+OPND_FLAGS]
	and	al, OPNDF_REGISTER+OPNDF_MEMORY
	xor	al, OPNDF_REGISTER
	jne	@@1
	call	NEED_REGISTER
	mov	ax, word ptr es:[bp+OPND_BASE]
	cmp	ax, word ptr ds:[REG_DX]
	jne	@@3
	or	cl, 8
	les	bp, dword ptr ds:[LEFT_OPERAND]
	call	EMIT_OPERAND_SIZE
	call	EMIT_SIZED_OPCODE
	jmp	FLUSH_EMITTED
@@1:	call	BYTE_VALUE
	les	bp, dword ptr ds:[LEFT_OPERAND]
	call	EMIT_OPERAND_SIZE
	call	EMIT_SIZED_OPCODE
	les	bp, dword ptr ds:[RIGHT_OPERAND]
	call	EMIT_IMM8
	jmp	FLUSH_EMITTED
@@2:	mov	ax, E_REGISTER_MUST_BE_AL_OR_AX
	jmp	short @@4
@@3:	mov	ax, E_REGISTER_MUST_BE_DX
@@4:	call	ERROR_REPORT_AX
	jmp	FLUSH_EMITTED

; ENC_NO_OPERANDS_W_BODY: the body of the 16-bit no-operand encoders.
ENC_NO_OPERANDS_W_BODY:	call	CLEAR_EMITTED
	call	EMIT_OPSIZE_16
	mov	al, cl
	call	EMIT_BYTE
	jmp	FLUSH_EMITTED

; EMIT_OPCODE_CL: emit the one-byte opcode CL on a line of its own (many encoders end here).
EMIT_OPCODE_CL:	call	CLEAR_EMITTED
	mov	al, cl
	call	EMIT_BYTE
	jmp	FLUSH_EMITTED

; ENC_PREFIX_BODY: the body of ENC_PREFIX.
ENC_PREFIX_BODY:	call	CLEAR_EMITTED
	mov	al, cl
	call	EMIT_PREFIX_BYTE
	jmp	FLUSH_EMITTED

; ENC_SEGMENT_PREFIX_BODY: the body of ENC_SEGMENT_PREFIX.
ENC_SEGMENT_PREFIX_BODY:	call	CLEAR_EMITTED
	mov	al, cl
	call	EMIT_OVERRIDE_BYTE
	jmp	FLUSH_EMITTED

; EMIT_OPCODES_CL_CH: emit the two opcode bytes CL, CH on a line of their own.
EMIT_OPCODES_CL_CH:	call	CLEAR_EMITTED
	mov	al, cl
	call	EMIT_BYTE
	mov	al, ch
	call	EMIT_BYTE
	jmp	FLUSH_EMITTED

; ENC_MOVS: the encoder of MOVS and CMPS (opcode CL, A4h or A6h), with AX:DI = the ES:DI operand
; and ES:BP = the DS:SI one (INS_CMPS swaps its operands to get this): the sizes matched, no
; immediates, the ES:DI operand checked against an override (CHECK_SEGMENT_OVERRIDE with ES the
; default), then the DS:SI operand's override and the sized opcode (STRING_OPERAND).
ENC_MOVS:	call	START_TWO_OPERANDS
	les	bp, dword ptr ds:[LEFT_OPERAND]
	call	WARN_NEEDS_BRACKETS
	les	bp, dword ptr ds:[RIGHT_OPERAND]
	call	WARN_NEEDS_BRACKETS
	call	MATCH_SIZES
	les	bp, dword ptr ds:[LEFT_OPERAND]
	call	ERROR_IMMEDIATE
	les	bp, dword ptr ds:[RIGHT_OPERAND]
	call	ERROR_IMMEDIATE
	call	EMIT_OPERAND_SIZE
	les	bp, dword ptr ds:[LEFT_OPERAND]
	call	DEFAULT_SEG_ES
	call	CHECK_SEGMENT_OVERRIDE
	call	DEFAULT_SEG_DS
	les	bp, dword ptr ds:[RIGHT_OPERAND]
	call	STRING_OPERAND
	jmp	FLUSH_EMITTED

; ENC_STRING_LOAD_BODY: the body of ENC_STRING_LOAD.
ENC_STRING_LOAD_BODY:	call	START_ONE_OPERAND
	call	WARN_NEEDS_BRACKETS
	call	NEED_REGISTER_SIZE
	call	ERROR_IMMEDIATE
	call	EMIT_OPERAND_SIZE
	call	STRING_OPERAND
	jmp	FLUSH_EMITTED

; ENC_XLAT_OPERAND: XLAT with a byte memory operand (D7h, its segment override kept).
ENC_XLAT_OPERAND:	call	START_ONE_OPERAND
	call	WARN_NEEDS_BRACKETS
	call	SIZE_BYTE
	call	ERROR_IMMEDIATE
	mov	cl, 0D7h
	call	STRING_OPERAND
	jmp	FLUSH_EMITTED

; ENC_LOAD_FAR_BODY: the body of ENC_LOAD_FAR.
ENC_LOAD_FAR_BODY:	call	START_TWO_OPERANDS
	les	bp, dword ptr ds:[RIGHT_OPERAND]
	call	WARN_NEEDS_BRACKETS
	les	bp, dword ptr ds:[LEFT_OPERAND]
	call	ERROR_NOT_SCALAR
	call	MATCH_FAR_PTR_RIGHT
	les	bp, dword ptr ds:[LEFT_OPERAND]
	call	NEED_REGISTER
	mov	ch, cl
	call	REGISTER_FIELD_SHIFTED
	call	EMIT_OPERAND_SIZE
	les	bp, dword ptr ds:[RIGHT_OPERAND]
	call	ERROR_IMMEDIATE
	call	EMIT_OPCODE_CH
	jmp	FLUSH_EMITTED

; ENC_LEA: the encoder of LEA.
ENC_LEA:	call	START_TWO_OPERANDS
	les	bp, dword ptr ds:[RIGHT_OPERAND]
	call	WARN_NEEDS_BRACKETS
	les	bp, dword ptr ds:[LEFT_OPERAND]
	call	ERROR_NOT_SCALAR
	call	NEED_WORD_SIZE
	call	NEED_REGISTER
	call	REGISTER_FIELD_SHIFTED
	call	EMIT_OPERAND_SIZE
	les	bp, dword ptr ds:[RIGHT_OPERAND]
	call	ERROR_IMMEDIATE
	call	OPERAND_SEGMENT
	test	word ptr ds:[MODE_FLAGS], MODEF_SMART
	je	@@3
	call	IS_32BIT_ADDRESSING
	les	bp, dword ptr ds:[LEFT_OPERAND]
	jb	@@1
	cmp	byte ptr es:[bp+OPND_SIZE], TC_WORD
	jmp	short @@2
@@1:	cmp	byte ptr es:[bp+OPND_SIZE], TC_DWORD
@@2:	les	bp, dword ptr ds:[RIGHT_OPERAND]
	jne	@@3
	test	byte ptr es:[bp+OPND_FLAGS], OPNDF_REGISTER
	je	@@4
@@3:	call	EMIT_ADSIZE
	mov	ch, 8Dh
	call	EMIT_OPCODE_MODRM
	jmp	FLUSH_EMITTED
@@4:	mov	al, cl
	mov	cl, 3
	shr	al, cl
	or	al, 0B8h
	call	EMIT_BYTE
	call	EMIT_ADDRESS_OFFSET
	jmp	FLUSH_EMITTED

; RET_OPERAND: a RET, RETN or RETF with a pop count (opcode CL, C2h or CAh): the count must be a
; word constant; a count of 0 gives the one-byte form CL or 1 (C3h, CBh), any other CL and the
; count word.
RET_OPERAND:	call	START_ONE_OPERAND
	call	ERROR_NOT_SCALAR
	call	WORD_VALUE
	xor	ax, ax
	call	VALUE_EQUALS_AX
	jae	@@1
	mov	al, cl
	call	EMIT_BYTE
	call	EMIT_IMM16
	jmp	FLUSH_EMITTED
@@1:	mov	al, cl
	or	al, 1
	call	EMIT_BYTE
	jmp	FLUSH_EMITTED

; ENC_ASCII_ADJUST_BODY: the encoding ENC_ASCII_ADJUST chooses (its operands checked, the bytes
; emitted).
ENC_ASCII_ADJUST_BODY:	call	START_ONE_OPERAND
	call	ERROR_NOT_SCALAR
	call	BYTE_VALUE
	mov	al, cl
	call	EMIT_BYTE
	call	EMIT_IMM8
	jmp	FLUSH_EMITTED

; ENC_ONE_OPERAND_BODY: the body of ENC_ONE_OPERAND.
ENC_ONE_OPERAND_BODY:	call	START_ONE_OPERAND
	test	cl, 20h
	jne	@@1
	mov	byte ptr ds:[DEST_WRITTEN_FLAG], 0FFh
@@1:	call	WARN_NEEDS_BRACKETS
	call	NEED_REGISTER_SIZE
	call	NEED_REG_OR_MEMORY
	call	EMIT_OPERAND_SIZE
	mov	ch, 0F6h
	call	EMIT_OPCODE_CH_SIZED
	jmp	FLUSH_EMITTED

; ENC_SHIFT_ROTATE_BODY: the encoding ENC_SHIFT_ROTATE chooses (reg field CL; DEST_WRITTEN_FLAG
; set): the left operand a byte, word or doubleword register or memory; a count of CL gives D2h; a
; constant 1 gives D0h; another constant C0h and the byte, under .186 and later (MODEF_P186);
; before .186 a forward-referenced count is taken as 1, another constant gives "Rotate count out
; of range"; a register other than CL gives "Rotate count must be constant or CL".
ENC_SHIFT_ROTATE_BODY:	call	START_TWO_OPERANDS
	mov	byte ptr ds:[DEST_WRITTEN_FLAG], 0FFh
	les	bp, dword ptr ds:[LEFT_OPERAND]
	call	WARN_NEEDS_BRACKETS
	call	NEED_REGISTER_SIZE
	call	NEED_REG_OR_MEMORY
	call	EMIT_OPERAND_SIZE
	les	bp, dword ptr ds:[RIGHT_OPERAND]
	call	ERROR_NOT_SCALAR
	mov	al, byte ptr es:[bp+OPND_FLAGS]
	and	al, OPNDF_REGISTER+OPNDF_MEMORY
	xor	al, OPNDF_REGISTER
	jne	@@1
	call	NEED_REGISTER
	mov	ax, word ptr es:[bp+OPND_BASE]
	cmp	ax, word ptr ds:[REG_CL]
	jne	@@4
	les	bp, dword ptr ds:[LEFT_OPERAND]
	mov	ch, 0D2h
	call	EMIT_OPCODE_CH_SIZED
	jmp	FLUSH_EMITTED
@@1:	call	BYTE_VALUE
	mov	ax, 1
	call	VALUE_EQUALS_AX
	jae	@@2
	test	word ptr ds:[MODE_FLAGS], MODEF_P186
	je	@@3
	mov	ch, 0C0h
	les	bp, dword ptr ds:[LEFT_OPERAND]
	call	EMIT_OPCODE_CH_SIZED
	les	bp, dword ptr ds:[RIGHT_OPERAND]
	call	EMIT_IMM8
	jmp	FLUSH_EMITTED
@@2:	les	bp, dword ptr ds:[LEFT_OPERAND]
	mov	ch, 0D0h
	call	EMIT_OPCODE_CH_SIZED
	jmp	FLUSH_EMITTED
@@3:	cmp	word ptr es:[bp+OPND_SYMBOL], 0
	jne	@@2
	mov	ax, E_SHIFT_COUNT_OUT_OF_RANGE
	jmp	short @@5
@@4:	mov	ax, E_SHIFT_COUNT_NOT_CL
@@5:	call	ERROR_REPORT_AX
	jmp	FLUSH_EMITTED

; ENC_INT: the encoder of INT.
ENC_INT:	call	START_ONE_OPERAND
	call	ERROR_NOT_SCALAR
	call	BYTE_VALUE
	mov	ax, 3
	call	VALUE_EQUALS_AX
	jb	@@1
	mov	al, 0CCh
	call	EMIT_BYTE
	jmp	FLUSH_EMITTED
@@1:	mov	al, 0CDh
	call	EMIT_BYTE
	call	EMIT_IMM8
	jmp	FLUSH_EMITTED

; ENC_ESC: the encoder of ESC.
ENC_ESC:	call	START_TWO_OPERANDS
	les	bp, dword ptr ds:[LEFT_OPERAND]
	call	ERROR_NOT_SCALAR
	call	ESC_OPCODE_VALUE
	les	bp, dword ptr ds:[RIGHT_OPERAND]
	call	WARN_NEEDS_BRACKETS
	call	NEED_REG_OR_MEMORY
	les	bp, dword ptr ds:[LEFT_OPERAND]
	mov	al, byte ptr es:[bp+OPND_VALUE]
	mov	ch, al
	shr	ch, 1
	shr	ch, 1
	shr	ch, 1
	or	ch, 0D8h
	and	al, 7
	shl	al, 1
	shl	al, 1
	shl	al, 1
	mov	cl, al
	les	bp, dword ptr ds:[RIGHT_OPERAND]
	call	EMIT_OPCODE_CH
	jmp	FLUSH_EMITTED

; ENC_INC_DEC_BODY: the body of ENC_INC_DEC.
ENC_INC_DEC_BODY:	call	START_ONE_OPERAND
	mov	byte ptr ds:[DEST_WRITTEN_FLAG], 0FFh
	call	WARN_NEEDS_BRACKETS
	call	NEED_REGISTER_SIZE
	call	NEED_REG_OR_MEMORY
	call	EMIT_OPERAND_SIZE
	cmp	byte ptr es:[bp+OPND_SIZE], TC_BYTE
	je	@@1
	mov	al, byte ptr es:[bp+OPND_FLAGS]
	and	al, OPNDF_REGISTER+OPNDF_MEMORY
	xor	al, OPNDF_REGISTER
	jne	@@1
	call	REGISTER_FIELD
	or	al, 40h
	or	al, cl
	call	EMIT_BYTE
	jmp	FLUSH_EMITTED
@@1:	mov	ch, 0FEh
	call	EMIT_OPCODE_CH_SIZED
	jmp	FLUSH_EMITTED

; ENC_XCHG: the encoder of XCHG.
ENC_XCHG:	call	START_TWO_OPERANDS
	les	bp, dword ptr ds:[LEFT_OPERAND]
	call	WARN_NEEDS_BRACKETS
	les	bp, dword ptr ds:[RIGHT_OPERAND]
	call	WARN_NEEDS_BRACKETS
	call	MATCH_SIZES
	les	bp, dword ptr ds:[LEFT_OPERAND]
	mov	al, byte ptr es:[bp+OPND_FLAGS]
	and	al, OPNDF_REGISTER+OPNDF_MEMORY
	xor	al, OPNDF_REGISTER
	jne	@@1
	les	bp, dword ptr ds:[RIGHT_OPERAND]
	mov	al, byte ptr es:[bp+OPND_FLAGS]
	and	al, OPNDF_REGISTER+OPNDF_MEMORY
	xor	al, OPNDF_REGISTER
	jne	@@2
	cmp	byte ptr es:[bp+OPND_SIZE], TC_BYTE
	je	@@2
	mov	ax, word ptr es:[bp+OPND_BASE]
	call	REGISTER_NUMBER
	and	al, al
	jne	@@2
@@1:	mov	di, word ptr ds:[LEFT_OPERAND]
	mov	ax, word ptr ds:[LEFT_OPERAND+2]
	xchg	word ptr ds:[RIGHT_OPERAND], di
	xchg	word ptr ds:[RIGHT_OPERAND+2], ax
	mov	word ptr ds:[LEFT_OPERAND], di
	mov	word ptr ds:[LEFT_OPERAND+2], ax
@@2:	les	bp, dword ptr ds:[LEFT_OPERAND]
	call	NEED_REGISTER
	call	EMIT_OPERAND_SIZE
	les	bp, dword ptr ds:[RIGHT_OPERAND]
	call	NEED_REG_OR_MEMORY
	mov	al, byte ptr es:[bp+OPND_FLAGS]
	and	al, OPNDF_REGISTER+OPNDF_MEMORY
	xor	al, OPNDF_REGISTER
	jne	@@3
	les	bp, dword ptr ds:[LEFT_OPERAND]
	cmp	byte ptr es:[bp+OPND_SIZE], TC_BYTE
	je	@@3
	mov	ax, word ptr es:[bp+OPND_BASE]
	call	REGISTER_NUMBER
	and	al, al
	jne	@@3
	les	bp, dword ptr ds:[RIGHT_OPERAND]
	call	REGISTER_FIELD
	or	al, 90h
	call	EMIT_BYTE
	jmp	FLUSH_EMITTED
@@3:	mov	byte ptr ds:[DEST_WRITTEN_FLAG], 0FFh
	les	bp, dword ptr ds:[LEFT_OPERAND]
	call	REGISTER_FIELD_SHIFTED
	mov	ch, 86h
	les	bp, dword ptr ds:[RIGHT_OPERAND]
	call	EMIT_OPCODE_CH_SIZED
	jmp	FLUSH_EMITTED

; ENC_TEST: the encoder of TEST.
ENC_TEST:	call	START_TWO_OPERANDS
	les	bp, dword ptr ds:[LEFT_OPERAND]
	call	WARN_NEEDS_BRACKETS
	call	SOURCE_IS_IMMEDIATE
	jb	@@1
	les	bp, dword ptr ds:[RIGHT_OPERAND]
	call	ERROR_NOT_SCALAR
	call	MATCH_SIZES_OR_IMMEDIATE
	les	bp, dword ptr ds:[RIGHT_OPERAND]
	call	VALUE_BY_SIZE
	les	bp, dword ptr ds:[LEFT_OPERAND]
	call	NEED_REG_OR_MEMORY
	call	EMIT_OPERAND_SIZE
	mov	al, byte ptr es:[bp+OPND_FLAGS]
	and	al, OPNDF_REGISTER+OPNDF_MEMORY
	xor	al, OPNDF_REGISTER
	jne	@@3
	mov	ax, word ptr es:[bp+OPND_BASE]
	call	REGISTER_NUMBER
	and	al, al
	jne	@@3
	les	bp, dword ptr ds:[RIGHT_OPERAND]
	mov	cl, 0A8h
	call	EMIT_SIZED_IMMEDIATE
	jmp	FLUSH_EMITTED
@@1:	les	bp, dword ptr ds:[RIGHT_OPERAND]
	call	WARN_NEEDS_BRACKETS
	call	MATCH_SIZES
	les	bp, dword ptr ds:[LEFT_OPERAND]
	mov	al, byte ptr es:[bp+OPND_FLAGS]
	and	al, OPNDF_REGISTER+OPNDF_MEMORY
	xor	al, OPNDF_REGISTER
	je	@@2
	mov	di, word ptr ds:[LEFT_OPERAND]
	mov	ax, word ptr ds:[LEFT_OPERAND+2]
	xchg	word ptr ds:[RIGHT_OPERAND], di
	xchg	word ptr ds:[RIGHT_OPERAND+2], ax
	mov	word ptr ds:[LEFT_OPERAND], di
	mov	word ptr ds:[LEFT_OPERAND+2], ax
@@2:	les	bp, dword ptr ds:[LEFT_OPERAND]
	call	NEED_REGISTER
	call	REGISTER_FIELD_SHIFTED
	call	EMIT_OPERAND_SIZE
	les	bp, dword ptr ds:[RIGHT_OPERAND]
	call	NEED_REG_OR_MEMORY
	mov	ch, 84h
	call	EMIT_OPCODE_CH_SIZED
	jmp	FLUSH_EMITTED
@@3:	xor	cl, cl
	mov	ch, 0F6h
	les	bp, dword ptr ds:[LEFT_OPERAND]
	call	EMIT_OPCODE_CH_SIZED
	les	bp, dword ptr ds:[RIGHT_OPERAND]
	call	EMIT_IMMEDIATE
	jmp	FLUSH_EMITTED

; ENC_MOV: the encoder of MOV.
ENC_MOV:	call	START_TWO_OPERANDS
	les	bp, dword ptr ds:[LEFT_OPERAND]
	call	WARN_NEEDS_BRACKETS
	call	SOURCE_IS_IMMEDIATE
	les	bp, dword ptr ds:[RIGHT_OPERAND]
	jae	@@1
	jmp	short @@4
@@1:	call	ERROR_NOT_SCALAR
	call	MATCH_SIZES_OR_IMMEDIATE
	les	bp, dword ptr ds:[RIGHT_OPERAND]
	call	VALUE_BY_SIZE
	les	bp, dword ptr ds:[LEFT_OPERAND]
	call	NEED_REG_OR_MEMORY
	call	EMIT_OPERAND_SIZE
	mov	al, byte ptr es:[bp+OPND_FLAGS]
	and	al, OPNDF_REGISTER+OPNDF_MEMORY
	xor	al, OPNDF_REGISTER
	jne	@@3
	call	REGISTER_FIELD
	or	al, 0B0h
	mov	cl, al
	les	bp, dword ptr ds:[RIGHT_OPERAND]
	cmp	byte ptr es:[bp+OPND_SIZE], TC_BYTE
	je	@@2
	or	cl, 8
@@2:	mov	al, cl
	call	EMIT_BYTE
	call	EMIT_IMMEDIATE
	jmp	FLUSH_EMITTED
@@3:	mov	byte ptr ds:[DEST_WRITTEN_FLAG], 0FFh
	xor	cl, cl
	mov	ch, 0C6h
	les	bp, dword ptr ds:[LEFT_OPERAND]
	call	EMIT_OPCODE_CH_SIZED
	les	bp, dword ptr ds:[RIGHT_OPERAND]
	call	EMIT_IMMEDIATE
	jmp	FLUSH_EMITTED
@@4:	call	WARN_NEEDS_BRACKETS
	les	bp, dword ptr ds:[LEFT_OPERAND]
	xor	cl, cl
	mov	al, byte ptr es:[bp+OPND_FLAGS]
	and	al, OPNDF_REGISTER+OPNDF_MEMORY
	xor	al, OPNDF_REGISTER
	jne	@@5
	les	bp, dword ptr ds:[RIGHT_OPERAND]
	mov	al, byte ptr es:[bp+OPND_FLAGS]
	and	al, OPNDF_REGISTER+OPNDF_MEMORY
	xor	al, OPNDF_REGISTER
	jne	@@6
	mov	ax, word ptr es:[bp+OPND_BASE]
	call	REGISTER_NUMBER
	cmp	al, 8
	jb	@@6
@@5:	mov	byte ptr ds:[DEST_WRITTEN_FLAG], 0FFh
	mov	cl, 2
	mov	di, word ptr ds:[LEFT_OPERAND]
	mov	ax, word ptr ds:[LEFT_OPERAND+2]
	xchg	word ptr ds:[RIGHT_OPERAND], di
	xchg	word ptr ds:[RIGHT_OPERAND+2], ax
	mov	word ptr ds:[LEFT_OPERAND], di
	mov	word ptr ds:[LEFT_OPERAND+2], ax
@@6:	xor	cl, 2
	les	bp, dword ptr ds:[RIGHT_OPERAND]
	call	NEED_REG_OR_MEMORY
	les	bp, dword ptr ds:[LEFT_OPERAND]
	call	NEED_REGISTER
	mov	ax, word ptr es:[bp+OPND_BASE]
	call	REGISTER_NUMBER
	and	al, al
	je	@@8
	sub	al, 8
	jae	@@10
@@7:	call	MATCH_SIZES
	les	bp, dword ptr ds:[LEFT_OPERAND]
	mov	ch, cl
	or	ch, 88h
	call	REGISTER_FIELD_SHIFTED
	call	EMIT_OPERAND_SIZE
	les	bp, dword ptr ds:[RIGHT_OPERAND]
	call	EMIT_OPCODE_CH_SIZED
	jmp	FLUSH_EMITTED
@@8:	les	bp, dword ptr ds:[RIGHT_OPERAND]
	mov	al, byte ptr es:[bp+OPND_FLAGS]
	and	al, OPNDF_REGISTER+OPNDF_MEMORY
	xor	al, OPNDF_MEMORY
	jne	@@7
	call	MATCH_SIZES
	les	bp, dword ptr ds:[RIGHT_OPERAND]
	call	EMIT_OPERAND_SIZE
	call	EMIT_SEGMENT_PREFIX
	xor	cl, 2
	or	cl, 0A0h
	cmp	byte ptr es:[bp+OPND_SIZE], TC_BYTE
	je	@@9
	or	cl, 1
@@9:	mov	al, cl
	call	EMIT_BYTE
	call	EMIT_ADDRESS_OFFSET
	jmp	FLUSH_EMITTED
@@10:	cmp	byte ptr es:[bp+OPND_SIZE], TC_DWORD
	je	@@16
	cmp	al, 1
	je	@@15
@@11:	mov	ch, cl
	mov	cl, 3
	shl	al, cl
	or	ch, 8Ch
	mov	cl, al
	les	bp, dword ptr ds:[LEFT_OPERAND]
	call	SIZE_WORD
	les	bp, dword ptr ds:[RIGHT_OPERAND]
	mov	al, byte ptr es:[bp+OPND_FLAGS]
	and	al, OPNDF_REGISTER+OPNDF_MEMORY
	xor	al, OPNDF_REGISTER
	jne	@@13
	cmp	byte ptr ds:[DEST_WRITTEN_FLAG], 0
	jne	@@12
	call	NEED_WORD_386
	jmp	short @@14
@@12:	call	NEED_WORD_SIZE
	call	EMIT_OPERAND_SIZE
	jmp	short @@14
@@13:	test	word ptr ds:[MODE_FLAGS], MODEF_NOQUIRKS
	je	@@14
	call	SIZE_WORD
@@14:	call	EMIT_OPCODE_CH
	jmp	FLUSH_EMITTED
@@15:	cmp	byte ptr ds:[DEST_WRITTEN_FLAG], 0
	jne	@@11
	mov	cx, E_INVALID_OPERANDS
	call	ERROR_REPORT
	jmp	FLUSH_EMITTED
@@16:	test	word ptr ds:[MODE_FLAGS], MODEF_P386
	je	@@17
	test	word ptr ds:[MODE_FLAGS], MODEF_PRIVILEGED
	je	@@17
	push	ax
	call	MATCH_SIZES
	les	bp, dword ptr ds:[RIGHT_OPERAND]
	call	NEED_REGISTER
	pop	bx
	xor	bh, bh
	shl	bx, 1
	mov	ch, cl
	xor	cl, cl
	or	cx, word ptr [bx+MOV_SPECIAL_OPCODES]
	call	EMIT_0F_OPCODE
	jmp	FLUSH_EMITTED
@@17:	mov	ax, E_WRONG_PROCESSOR
	call	ERROR_REPORT_AX
	jmp	FLUSH_EMITTED

; ENC_ARITHMETIC_BODY: the encoding ENC_ARITHMETIC chooses (its operands checked, the bytes
; emitted).
ENC_ARITHMETIC_BODY:	call	START_TWO_OPERANDS
	les	bp, dword ptr ds:[LEFT_OPERAND]
	call	WARN_NEEDS_BRACKETS
	call	SOURCE_IS_IMMEDIATE
	les	bp, dword ptr ds:[RIGHT_OPERAND]
	jae	@@2
	call	WARN_NEEDS_BRACKETS
	call	MATCH_SIZES
	les	bp, dword ptr ds:[LEFT_OPERAND]
	mov	al, byte ptr es:[bp+OPND_FLAGS]
	and	al, OPNDF_REGISTER+OPNDF_MEMORY
	xor	al, OPNDF_REGISTER
	je	@@1
	mov	al, cl
	xor	al, 38h
	mov	byte ptr ds:[DEST_WRITTEN_FLAG], al
	or	cl, 2
	mov	di, word ptr ds:[LEFT_OPERAND]
	mov	ax, word ptr ds:[LEFT_OPERAND+2]
	xchg	word ptr ds:[RIGHT_OPERAND], di
	xchg	word ptr ds:[RIGHT_OPERAND+2], ax
	mov	word ptr ds:[LEFT_OPERAND], di
	mov	word ptr ds:[LEFT_OPERAND+2], ax
@@1:	xor	cl, 2
	les	bp, dword ptr ds:[RIGHT_OPERAND]
	call	NEED_REG_OR_MEMORY
	les	bp, dword ptr ds:[LEFT_OPERAND]
	call	NEED_REGISTER
	mov	ch, cl
	call	REGISTER_FIELD_SHIFTED
	les	bp, dword ptr ds:[RIGHT_OPERAND]
	call	EMIT_OPERAND_SIZE
	call	EMIT_OPCODE_CH_SIZED
	jmp	FLUSH_EMITTED
@@2:	call	ERROR_NOT_SCALAR
	call	MATCH_SIZES_OR_IMMEDIATE
	les	bp, dword ptr ds:[RIGHT_OPERAND]
	call	VALUE_BY_SIZE
	call	EMIT_OPERAND_SIZE
	les	bp, dword ptr ds:[LEFT_OPERAND]
	call	NEED_REG_OR_MEMORY
	mov	al, byte ptr es:[bp+OPND_FLAGS]
	and	al, OPNDF_REGISTER+OPNDF_MEMORY
	xor	al, OPNDF_REGISTER
	jne	@@4
	mov	ax, word ptr es:[bp+OPND_BASE]
	call	REGISTER_NUMBER
	and	al, al
	jne	@@4
	mov	ax, word ptr es:[bp+OPND_BASE]
	cmp	ax, word ptr ds:[REG_EAX]
	jne	@@3
	les	bp, dword ptr ds:[RIGHT_OPERAND]
	call	IS_SIGNED_BYTE
	jae	@@4
@@3:	les	bp, dword ptr ds:[RIGHT_OPERAND]
	or	cl, 4
	call	EMIT_SIZED_IMMEDIATE
	jmp	FLUSH_EMITTED
@@4:	mov	al, cl
	xor	al, 38h
	mov	byte ptr ds:[DEST_WRITTEN_FLAG], al
	les	bp, dword ptr ds:[RIGHT_OPERAND]
	mov	ch, 80h
	cmp	byte ptr es:[bp+OPND_SIZE], TC_BYTE
	je	@@7
	or	ch, 1
	test	word ptr ds:[MODE_FLAGS], MODEF_SMART
	jne	@@5
	cmp	cl, 20h
	je	@@6
	cmp	cl, 8
	je	@@6
	cmp	cl, 30h
	je	@@6
@@5:	call	IS_SIGNED_BYTE
	jb	@@6
	or	ch, 2
	jmp	short @@7
@@6:	les	bp, dword ptr ds:[LEFT_OPERAND]
	call	EMIT_OPCODE_CH
	les	bp, dword ptr ds:[RIGHT_OPERAND]
	call	EMIT_IMMEDIATE
	jmp	FLUSH_EMITTED
@@7:	les	bp, dword ptr ds:[LEFT_OPERAND]
	call	EMIT_OPCODE_CH
	les	bp, dword ptr ds:[RIGHT_OPERAND]
	call	EMIT_IMM8
	jmp	FLUSH_EMITTED

; ENC_PUSH: the encoder of PUSH.
ENC_PUSH:	call	START_ONE_OPERAND
	test	byte ptr es:[bp+OPND_SIZE], TC_TYPED
	jne	@@1
	test	byte ptr es:[bp+OPND_FLAGS], OPNDF_REGISTER+OPNDF_MEMORY
	je	@@5
@@1:	mov	al, byte ptr es:[bp+OPND_FLAGS]
	and	al, OPNDF_REGISTER+OPNDF_MEMORY
	xor	al, OPNDF_REGISTER
	jne	@@4
	call	WARN_NEEDS_BRACKETS
	call	NEED_WORD_SIZE
	call	NEED_REGISTER
	mov	ax, word ptr es:[bp+OPND_BASE]
	call	REGISTER_NUMBER
	sub	al, 8
	jae	@@2
	mov	cl, al
	call	EMIT_OPERAND_SIZE
	mov	al, cl
	add	al, 8
	or	al, 50h
	call	EMIT_BYTE
	jmp	FLUSH_EMITTED
@@2:	mov	cl, al
	call	SIZE_WORD
	mov	al, cl
	shl	al, 1
	shl	al, 1
	shl	al, 1
	cmp	al, 20h
	jae	@@3
	or	al, 6
	call	EMIT_BYTE
	jmp	FLUSH_EMITTED
@@3:	mov	cl, al
	mov	al, 0Fh
	call	EMIT_BYTE
	mov	al, cl
	or	al, 80h
	call	EMIT_BYTE
	jmp	FLUSH_EMITTED
@@4:	jmp	@@9
@@5:	les	bp, dword ptr ds:[LEFT_OPERAND]
	test	byte ptr es:[bp+OPND_STATE], OPSTF_BRACKETS
	je	@@6
	test	word ptr ds:[WARNING_FLAGS], WARNF_PQK
	je	@@6
	mov	ax, E_BRACKETS_IGNORED+ERRF_WARNING
	call	ERROR_REPORT_AX
@@6:	call	ERROR_NOT_SCALAR
	call	PUSH_OPERAND_SIZE
	test	word ptr ds:[MODE_FLAGS], MODEF_P186
	je	@@8
	call	EMIT_OPERAND_SIZE
	mov	cl, 68h
	call	VALUE_BY_SIZE
	call	IS_SIGNED_BYTE
	jb	@@7
	or	cl, 2
	mov	al, cl
	call	EMIT_BYTE
	call	EMIT_IMM8
	jmp	FLUSH_EMITTED
@@7:	mov	al, cl
	call	EMIT_BYTE
	call	EMIT_IMMEDIATE
	jmp	FLUSH_EMITTED
@@8:	test	word ptr ds:[MODE_FLAGS], MODEF_SMART
	je	@@12
	call	WORD_VALUE
	mov	al, 50h
	call	EMIT_BYTE
	mov	al, 55h
	call	EMIT_BYTE
	mov	al, 8Bh
	call	EMIT_BYTE
	mov	al, 0ECh
	call	EMIT_BYTE
	mov	al, 0C7h
	call	EMIT_BYTE
	mov	al, 46h
	call	EMIT_BYTE
	mov	al, 2
	call	EMIT_BYTE
	call	EMIT_IMM16
	mov	al, 5Dh
	call	EMIT_BYTE
	jmp	FLUSH_EMITTED
@@9:	call	WARN_NEEDS_BRACKETS
	call	NEED_POINTER_SIZE
	mov	al, byte ptr es:[bp+OPND_SIZE]
	test	word ptr ds:[MODE_FLAGS], MODEF_P386
	jne	@@10
	cmp	al, TC_DWORD
	jne	@@11
	mov	ax, 2
	mov	byte ptr es:[bp+OPND_SIZE], TC_WORD
	jmp	short @@13
@@10:	cmp	al, 5
	jne	@@11
	mov	ax, 4
	mov	byte ptr es:[bp+OPND_SIZE], TC_DWORD
	jmp	short @@13
@@11:	call	EMIT_OPERAND_SIZE
	mov	cx, 0FF30h
	call	EMIT_OPCODE_CH
	jmp	FLUSH_EMITTED
@@12:	mov	cx, E_NEEDS_SMART
	call	ERROR_REPORT
	jmp	FLUSH_EMITTED
@@13:	test	word ptr ds:[MODE_FLAGS], MODEF_SMART
	je	@@12
	push	si
	push	ax
	push	es
	push	bp
	call	NEW_OPERAND
	pop	si
	pop	ds
	pop	ax
	push	ds
	push	si
	add	si, 0
	mov	di, bp
	add	di, 0
	mov	cx, 28h
	rep movsb
	push	ss
	pop	ds
	mov	byte ptr es:[bp+OPND_SIZE], TC_WORD
	add	word ptr es:[bp+OPND_VALUE], ax
	adc	word ptr es:[bp+OPND_VALUE_HIGH], 0
	adc	byte ptr es:[bp+OPND_VALUE_TOP], 0
	call	EMIT_OPERAND_SIZE
	mov	cx, 0FF30h
	call	EMIT_OPCODE_CH
	call	FLUSH_EMITTED
	call	CLEAR_EMITTED
	pop	bp
	pop	es
	call	EMIT_OPERAND_SIZE
	mov	cx, 0FF30h
	call	EMIT_OPCODE_CH
	pop	si
	jmp	FLUSH_EMITTED

; ENC_POP: the encoder of POP.
ENC_POP:	call	START_ONE_OPERAND
	call	WARN_NEEDS_BRACKETS
	call	NEED_POINTER_SIZE
	mov	al, byte ptr es:[bp+OPND_FLAGS]
	and	al, OPNDF_REGISTER+OPNDF_MEMORY
	xor	al, OPNDF_REGISTER
	jne	@@5
	call	NEED_REGISTER
	mov	ax, word ptr es:[bp+OPND_BASE]
	call	REGISTER_NUMBER
	sub	al, 8
	jae	@@1
	add	al, 8
	mov	cl, al
	call	EMIT_OPERAND_SIZE
	mov	al, cl
	or	al, 58h
	call	EMIT_BYTE
	jmp	FLUSH_EMITTED
@@1:	mov	cl, al
	call	SIZE_WORD
	mov	al, cl
	cmp	al, 1
	je	@@2
	shl	al, 1
	shl	al, 1
	shl	al, 1
	cmp	al, 20h
	jae	@@3
	or	al, 7
	call	EMIT_BYTE
	jmp	FLUSH_EMITTED
@@2:	mov	cx, E_INVALID_OPERANDS
	call	ERROR_REPORT
	jmp	FLUSH_EMITTED
@@3:	test	word ptr ds:[MODE_FLAGS], MODEF_P386
	je	@@4
	mov	cl, al
	mov	al, 0Fh
	call	EMIT_BYTE
	mov	al, cl
	or	al, 81h
	call	EMIT_BYTE
	jmp	FLUSH_EMITTED
@@4:	mov	cx, E_WRONG_PROCESSOR
	call	ERROR_REPORT
	jmp	FLUSH_EMITTED
@@5:	mov	byte ptr ds:[DEST_WRITTEN_FLAG], 0FFh
	call	NEED_REG_OR_MEMORY
	mov	al, byte ptr es:[bp+OPND_SIZE]
	test	word ptr ds:[MODE_FLAGS], MODEF_P386
	jne	@@6
	cmp	al, TC_DWORD
	jne	@@7
	mov	byte ptr es:[bp+OPND_SIZE], TC_WORD
	mov	ax, 2
	jmp	short @@9
@@6:	cmp	al, 5
	jne	@@7
	mov	byte ptr es:[bp+OPND_SIZE], TC_DWORD
	mov	ax, 4
	jmp	short @@9
@@7:	call	EMIT_OPERAND_SIZE
	mov	cx, 8F00h
	call	EMIT_OPCODE_CH
	jmp	FLUSH_EMITTED
@@8:	mov	cx, E_NEEDS_SMART
	call	ERROR_REPORT
	jmp	FLUSH_EMITTED
@@9:	test	word ptr ds:[MODE_FLAGS], MODEF_SMART
	je	@@8
	push	si
	push	ax
	push	es
	push	bp
	call	NEW_OPERAND
	pop	si
	pop	ds
	pop	ax
	push	ds
	push	si
	add	si, 0
	mov	di, bp
	add	di, 0
	mov	cx, 28h
	rep movsb
	mov	byte ptr es:[bp+OPND_SIZE], TC_WORD
	add	word ptr es:[bp+OPND_VALUE], ax
	adc	word ptr es:[bp+OPND_VALUE_HIGH], 0
	adc	byte ptr es:[bp+OPND_VALUE_TOP], 0
	mov	ax, es
	mov	di, bp
	pop	bp
	pop	es
	push	ax
	push	di
	push	ss
	pop	ds
	call	EMIT_OPERAND_SIZE
	mov	cx, 8F00h
	call	EMIT_OPCODE_CH
	call	FLUSH_EMITTED
	call	CLEAR_EMITTED
	pop	bp
	pop	es
	call	EMIT_OPERAND_SIZE
	mov	cx, 8F00h
	call	EMIT_OPCODE_CH
	pop	si
	jmp	FLUSH_EMITTED

; ENC_ENTER: the encoder of ENTER.
ENC_ENTER:	call	START_TWO_OPERANDS
; ENTER_OPERANDS: ENC_ENTER with the operands started: C8h, the frame size (left, a word), the
; nesting level (right, a byte).
ENTER_OPERANDS:	les	bp, dword ptr ds:[RIGHT_OPERAND]
	call	ERROR_NOT_SCALAR
	call	BYTE_VALUE
	les	bp, dword ptr ds:[LEFT_OPERAND]
	call	ERROR_NOT_SCALAR
	call	WORD_VALUE
	mov	al, 0C8h
	call	EMIT_BYTE
	call	EMIT_IMM16
	les	bp, dword ptr ds:[RIGHT_OPERAND]
	call	EMIT_IMM8
	jmp	FLUSH_EMITTED

; ENC_ENTERW: the encoder of ENTERW.
ENC_ENTERW:	call	START_TWO_OPERANDS
	call	EMIT_OPSIZE_16
	jmp	ENTER_OPERANDS

; ENC_ENTERD: the encoder of ENTERD.
ENC_ENTERD:	call	START_TWO_OPERANDS
	call	EMIT_OPSIZE_32
	jmp	ENTER_OPERANDS

; INS_IMUL_3_OPERANDS, INS_IMUL_2_OPERANDS: IMUL with three operands (reg, r/m, immediate), or two.
INS_IMUL_3_OPERANDS:	call	START_THREE_OPERANDS
	mov	byte ptr ds:[DEST_WRITTEN_FLAG], 0FFh
	les	bp, dword ptr ds:[LEFT_OPERAND]
	call	WARN_NEEDS_BRACKETS
	call	NEED_REGISTER
	les	bp, dword ptr ds:[MIDDLE_OPERAND]
	call	WARN_NEEDS_BRACKETS
	call	NEED_REG_OR_MEMORY
	les	bp, dword ptr ds:[RIGHT_OPERAND]
	call	ERROR_NOT_SCALAR
	call	IMUL_SIZES
	les	bp, dword ptr ds:[RIGHT_OPERAND]
	call	VALUE_BY_SIZE
	call	EMIT_OPERAND_SIZE
	mov	ch, 69h
	call	IS_SIGNED_BYTE
	jb	@@1
	or	ch, 2
	les	bp, dword ptr ds:[LEFT_OPERAND]
	call	REGISTER_FIELD_SHIFTED
	les	bp, dword ptr ds:[MIDDLE_OPERAND]
	call	EMIT_OPCODE_CH
	les	bp, dword ptr ds:[RIGHT_OPERAND]
	call	EMIT_IMM8
	jmp	FLUSH_EMITTED
@@1:	les	bp, dword ptr ds:[LEFT_OPERAND]
	call	REGISTER_FIELD_SHIFTED
	les	bp, dword ptr ds:[MIDDLE_OPERAND]
	call	EMIT_OPCODE_CH
	les	bp, dword ptr ds:[RIGHT_OPERAND]
	call	EMIT_IMMEDIATE
	jmp	FLUSH_EMITTED
INS_IMUL_2_OPERANDS:	call	START_TWO_OPERANDS
	mov	byte ptr ds:[DEST_WRITTEN_FLAG], 0FFh
	les	bp, dword ptr ds:[LEFT_OPERAND]
	call	WARN_NEEDS_BRACKETS
	call	SOURCE_IS_IMMEDIATE
	les	bp, dword ptr ds:[RIGHT_OPERAND]
	jb	@@2
	call	ERROR_NOT_SCALAR
	call	MATCH_WORD_SIZES
	les	bp, dword ptr ds:[LEFT_OPERAND]
	call	NEED_REGISTER
	les	bp, dword ptr ds:[RIGHT_OPERAND]
	call	VALUE_BY_SIZE
	call	EMIT_OPERAND_SIZE
	mov	ch, 69h
	call	IS_SIGNED_BYTE
	jb	@@1
	or	ch, 2
	les	bp, dword ptr ds:[LEFT_OPERAND]
	call	REGISTER_FIELD_SHIFTED
	call	EMIT_OPCODE_CH
	les	bp, dword ptr ds:[RIGHT_OPERAND]
	call	EMIT_IMM8
	jmp	FLUSH_EMITTED
@@1:	les	bp, dword ptr ds:[LEFT_OPERAND]
	call	REGISTER_FIELD_SHIFTED
	call	EMIT_OPCODE_CH
	les	bp, dword ptr ds:[RIGHT_OPERAND]
	call	EMIT_IMMEDIATE
	jmp	FLUSH_EMITTED
@@2:	test	word ptr ds:[MODE_FLAGS], MODEF_P386
	je	@@3
	call	WARN_NEEDS_BRACKETS
	call	SAME_WORD_SIZES
	les	bp, dword ptr ds:[LEFT_OPERAND]
	call	EMIT_OPERAND_SIZE
	call	REGISTER_FIELD_SHIFTED
	mov	ch, 0AFh
	les	bp, dword ptr ds:[RIGHT_OPERAND]
	call	EMIT_0F_OPCODE
	jmp	FLUSH_EMITTED
@@3:	mov	cx, E_WRONG_PROCESSOR
	call	ERROR_REPORT
	jmp	FLUSH_EMITTED

; ENC_INS: the encoder of INS and OUTS (opcode CL, 6Ch or 6Eh), with AX:DI = the string operand
; and ES:BP = the port, which must be DX (else "Register must be DX", 65h) (INS_OUTS swaps its
; operands to get this): the string operand sized (a byte, word, or doubleword under .386), then
; its override and the sized opcode (STRING_OPERAND).
ENC_INS:	call	START_TWO_OPERANDS
	les	bp, dword ptr ds:[RIGHT_OPERAND]
	call	ERROR_NOT_SCALAR
	les	bp, dword ptr ds:[LEFT_OPERAND]
	call	WARN_NEEDS_BRACKETS
	call	NEED_REGISTER_SIZE
	call	ERROR_IMMEDIATE
	call	EMIT_OPERAND_SIZE
	les	bp, dword ptr ds:[RIGHT_OPERAND]
	call	NEED_REGISTER
	test	byte ptr es:[bp+OPND_FLAGS], OPNDF_REGISTER
	je	@@1
	mov	ax, word ptr es:[bp+OPND_BASE]
	cmp	ax, word ptr ds:[REG_DX]
	jne	@@1
	les	bp, dword ptr ds:[LEFT_OPERAND]
	call	STRING_OPERAND
	jmp	FLUSH_EMITTED
@@1:	mov	ax, E_REGISTER_MUST_BE_DX
	call	ERROR_REPORT_AX
	jmp	FLUSH_EMITTED

; ENC_DESCRIPTOR_TABLE_BODY: the encoding ENC_DESCRIPTOR_TABLE chooses (its operands checked, the
; bytes emitted).
ENC_DESCRIPTOR_TABLE_BODY:	call	START_ONE_OPERAND
	call	WARN_NEEDS_BRACKETS
	call	NEED_QWORD_OR_PWORD
	call	ERROR_IMMEDIATE
	test	word ptr ds:[MODE_FLAGS], MODEF_P386
	je	@@1
	mov	al, byte ptr es:[bp+OPND_STATE]
	test	al, OPSTF_ADDR32
	jne	@@2
	test	al, OPSTF_ADDR16
	jne	@@1
	mov	ax, word ptr ds:[CURRENT_SEGMENT]
	and	ax, ax
	je	@@1
	call	SEGMENT_USE32_FLAG
	jne	@@2
@@1:	call	EMIT_OPSIZE_16
	jmp	short @@3
@@2:	call	EMIT_OPSIZE_32
@@3:	call	EMIT_0F_OPCODE
	jmp	FLUSH_EMITTED

; ENC_SYSTEM_SEGMENT_EMIT: the encoding ENC_SYSTEM_SEGMENT_BODY chooses (its operands checked, the
; bytes emitted).
ENC_SYSTEM_SEGMENT_EMIT:	call	START_ONE_OPERAND
	call	WARN_NEEDS_BRACKETS
	call	SIZE_WORD
	call	NEED_REG_OR_MEMORY
	call	EMIT_0F_OPCODE
	jmp	FLUSH_EMITTED

; ENC_BOUND: the encoder of BOUND.
ENC_BOUND:	call	START_TWO_OPERANDS
	les	bp, dword ptr ds:[LEFT_OPERAND]
	call	WARN_NEEDS_BRACKETS
	les	bp, dword ptr ds:[RIGHT_OPERAND]
	call	WARN_NEEDS_BRACKETS
	test	word ptr ds:[MODE_FLAGS], MODEF_IDEAL
	jne	@@1
	call	MATCH_WIDER_RIGHT
	jmp	short @@2
@@1:	call	SAME_WORD_SIZES
@@2:	les	bp, dword ptr ds:[RIGHT_OPERAND]
	call	NEED_REG_OR_MEMORY
	les	bp, dword ptr ds:[LEFT_OPERAND]
	call	NEED_REGISTER
	mov	ch, cl
	call	REGISTER_FIELD_SHIFTED
	call	EMIT_OPERAND_SIZE
	les	bp, dword ptr ds:[RIGHT_OPERAND]
	call	EMIT_OPCODE_CH
	jmp	FLUSH_EMITTED

; INS_ARPL_BODY: the encoding INS_ARPL chooses (its operands checked, the bytes emitted).
INS_ARPL_BODY:	call	START_TWO_OPERANDS
	les	bp, dword ptr ds:[LEFT_OPERAND]
	call	WARN_NEEDS_BRACKETS
	call	SIZE_WORD
	les	bp, dword ptr ds:[RIGHT_OPERAND]
	call	WARN_NEEDS_BRACKETS
	call	SIZE_WORD
	call	NEED_REG_OR_MEMORY
	les	bp, dword ptr ds:[LEFT_OPERAND]
	call	NEED_REGISTER
	mov	ch, cl
	call	REGISTER_FIELD_SHIFTED
	les	bp, dword ptr ds:[RIGHT_OPERAND]
	call	EMIT_OPCODE_CH
	jmp	FLUSH_EMITTED

; ENC_LOAD_ACCESS_BODY: the encoding ENC_LOAD_ACCESS chooses (its operands checked, the bytes
; emitted).
ENC_LOAD_ACCESS_BODY:	call	START_TWO_OPERANDS
	les	bp, dword ptr ds:[LEFT_OPERAND]
	call	WARN_NEEDS_BRACKETS
	les	bp, dword ptr ds:[RIGHT_OPERAND]
	call	WARN_NEEDS_BRACKETS
	call	SAME_WORD_SIZES
	les	bp, dword ptr ds:[RIGHT_OPERAND]
	call	NEED_REG_OR_MEMORY
	les	bp, dword ptr ds:[LEFT_OPERAND]
	call	NEED_REGISTER
	mov	ch, cl
	call	REGISTER_FIELD_SHIFTED
	call	EMIT_OPERAND_SIZE
	les	bp, dword ptr ds:[RIGHT_OPERAND]
	call	EMIT_0F_OPCODE
	jmp	FLUSH_EMITTED

; ENC_BIT_TEST_BODY: the encoding ENC_BIT_TEST chooses (its operands checked, the bytes emitted).
ENC_BIT_TEST_BODY:	call	START_TWO_OPERANDS
	test	cl, 18h
	je	@@1
	mov	byte ptr ds:[DEST_WRITTEN_FLAG], 0FFh
@@1:	les	bp, dword ptr ds:[LEFT_OPERAND]
	call	WARN_NEEDS_BRACKETS
	call	NEED_REG_OR_MEMORY
	les	bp, dword ptr ds:[RIGHT_OPERAND]
	call	ERROR_NOT_SCALAR
	test	byte ptr es:[bp+OPND_FLAGS], OPNDF_REGISTER
	jne	@@2
	call	BYTE_VALUE
	mov	ch, 0BAh
	les	bp, dword ptr ds:[LEFT_OPERAND]
	call	NEED_WORD_SIZE
	call	EMIT_OPERAND_SIZE
	call	EMIT_0F_OPCODE
	les	bp, dword ptr ds:[RIGHT_OPERAND]
	call	EMIT_IMM8
	jmp	FLUSH_EMITTED
@@2:	call	SAME_WORD_SIZES
	les	bp, dword ptr ds:[RIGHT_OPERAND]
	call	NEED_REGISTER
	mov	ch, cl
	or	ch, 83h
	call	REGISTER_FIELD_SHIFTED
	call	EMIT_OPERAND_SIZE
	les	bp, dword ptr ds:[LEFT_OPERAND]
	call	EMIT_0F_OPCODE
	jmp	FLUSH_EMITTED

; ENC_BIT_SCAN_BODY: the encoding ENC_BIT_SCAN chooses (its operands checked, the bytes emitted).
ENC_BIT_SCAN_BODY:	call	START_TWO_OPERANDS
	les	bp, dword ptr ds:[RIGHT_OPERAND]
	call	WARN_NEEDS_BRACKETS
	call	NEED_REG_OR_MEMORY
	les	bp, dword ptr ds:[LEFT_OPERAND]
	call	ERROR_NOT_SCALAR
	call	NEED_REGISTER
	call	SAME_WORD_SIZES
	les	bp, dword ptr ds:[LEFT_OPERAND]
	mov	ch, cl
	call	REGISTER_FIELD_SHIFTED
	call	EMIT_OPERAND_SIZE
	les	bp, dword ptr ds:[RIGHT_OPERAND]
	call	EMIT_0F_OPCODE
	jmp	FLUSH_EMITTED

; ENC_MOVE_EXTEND_BODY: the encoding ENC_MOVE_EXTEND chooses (its operands checked, the bytes
; emitted).
ENC_MOVE_EXTEND_BODY:	call	START_TWO_OPERANDS
	les	bp, dword ptr ds:[RIGHT_OPERAND]
	call	WARN_NEEDS_BRACKETS
	call	NEED_REG_OR_MEMORY
	les	bp, dword ptr ds:[LEFT_OPERAND]
	call	ERROR_NOT_SCALAR
	call	NEED_REGISTER
	call	MOVE_EXTEND_SIZES
	les	bp, dword ptr ds:[LEFT_OPERAND]
	mov	ch, cl
	call	REGISTER_FIELD_SHIFTED
	call	EMIT_OPERAND_SIZE
	les	bp, dword ptr ds:[RIGHT_OPERAND]
	call	EMIT_0F_OPCODE_SIZED
	jmp	FLUSH_EMITTED

; ENC_SETCC_BODY: the encoding ENC_SETCC chooses (its operands checked, the bytes emitted).
ENC_SETCC_BODY:	call	START_ONE_OPERAND
	mov	byte ptr ds:[DEST_WRITTEN_FLAG], 0FFh
	call	WARN_NEEDS_BRACKETS
	call	SIZE_BYTE
	call	NEED_REG_OR_MEMORY
	mov	ch, cl
	xor	cl, cl
	call	EMIT_0F_OPCODE
	jmp	FLUSH_EMITTED

; ENC_DOUBLE_SHIFT_EMIT: the encoding ENC_DOUBLE_SHIFT chooses (its operands checked, the bytes
; emitted).
ENC_DOUBLE_SHIFT_EMIT:	push	es
	push	bp
	mov	es, ax
	mov	bp, di
	pop	di
	pop	ax
	call	START_THREE_OPERANDS
	mov	byte ptr ds:[DEST_WRITTEN_FLAG], 0FFh
	les	bp, dword ptr ds:[LEFT_OPERAND]
	call	WARN_NEEDS_BRACKETS
	call	NEED_REG_OR_MEMORY
	les	bp, dword ptr ds:[RIGHT_OPERAND]
	call	ERROR_NOT_SCALAR
	call	NEED_REGISTER
	call	SAME_WORD_SIZES
	mov	ch, cl
	les	bp, dword ptr ds:[RIGHT_OPERAND]
	call	REGISTER_FIELD_SHIFTED
	call	EMIT_OPERAND_SIZE
	les	bp, dword ptr ds:[MIDDLE_OPERAND]
	call	ERROR_NOT_SCALAR
	mov	al, byte ptr es:[bp+OPND_FLAGS]
	and	al, OPNDF_REGISTER+OPNDF_MEMORY
	xor	al, OPNDF_REGISTER
	jne	@@1
	call	NEED_REGISTER
	mov	ax, word ptr es:[bp+OPND_BASE]
	cmp	ax, word ptr ds:[REG_CL]
	jne	@@2
	or	ch, 1
	les	bp, dword ptr ds:[LEFT_OPERAND]
	call	EMIT_0F_OPCODE
	jmp	FLUSH_EMITTED
@@1:	call	BYTE_VALUE
	les	bp, dword ptr ds:[LEFT_OPERAND]
	call	EMIT_0F_OPCODE
	les	bp, dword ptr ds:[MIDDLE_OPERAND]
	call	EMIT_IMM8
	jmp	FLUSH_EMITTED
@@2:	mov	ax, E_SHIFT_COUNT_NOT_CL
	call	ERROR_REPORT_AX
	jmp	FLUSH_EMITTED

; ENC_386_NO_OPERANDS_BODY: the operand-size prefix and the opcode CL.
ENC_386_NO_OPERANDS_BODY:	call	CLEAR_EMITTED
	call	EMIT_OPSIZE_32
	mov	al, cl
	call	EMIT_BYTE
	jmp	FLUSH_EMITTED

; ENC_LOAD_FAR_386_BODY: the encoding ENC_LOAD_FAR_386 chooses (its operands checked, the bytes
; emitted).
ENC_LOAD_FAR_386_BODY:	call	START_TWO_OPERANDS
	les	bp, dword ptr ds:[RIGHT_OPERAND]
	call	WARN_NEEDS_BRACKETS
	les	bp, dword ptr ds:[LEFT_OPERAND]
	call	ERROR_NOT_SCALAR
	call	MATCH_FAR_PTR_RIGHT
	les	bp, dword ptr ds:[LEFT_OPERAND]
	call	NEED_REGISTER
	mov	ch, cl
	call	REGISTER_FIELD_SHIFTED
	call	EMIT_OPERAND_SIZE
	les	bp, dword ptr ds:[RIGHT_OPERAND]
	call	ERROR_IMMEDIATE
	call	EMIT_0F_OPCODE
	jmp	FLUSH_EMITTED

; ENC_BSWAP: the encoder of BSWAP.
ENC_BSWAP:	call	START_ONE_OPERAND
	call	WARN_NEEDS_BRACKETS
	call	NEED_WORD_SIZE
	call	NEED_REGISTER
	call	EMIT_OPERAND_SIZE
	call	REGISTER_FIELD
	mov	cl, al
	or	cl, 0C8h
	mov	al, 0Fh
	call	EMIT_BYTE
	mov	al, cl
	call	EMIT_BYTE
	jmp	FLUSH_EMITTED

; ENC_EXCHANGE_ADD_BODY: the encoding ENC_EXCHANGE_ADD chooses (its operands checked, the bytes
; emitted).
ENC_EXCHANGE_ADD_BODY:	call	START_TWO_OPERANDS
	les	bp, dword ptr ds:[LEFT_OPERAND]
	call	WARN_NEEDS_BRACKETS
	les	bp, dword ptr ds:[RIGHT_OPERAND]
	call	WARN_NEEDS_BRACKETS
	call	MATCH_SIZES
	les	bp, dword ptr ds:[LEFT_OPERAND]
	call	NEED_REG_OR_MEMORY
	call	EMIT_OPERAND_SIZE
	les	bp, dword ptr ds:[RIGHT_OPERAND]
	call	NEED_REGISTER
	mov	byte ptr ds:[DEST_WRITTEN_FLAG], 0FFh
	mov	ch, cl
	les	bp, dword ptr ds:[RIGHT_OPERAND]
	call	REGISTER_FIELD_SHIFTED
	les	bp, dword ptr ds:[LEFT_OPERAND]
	call	EMIT_0F_OPCODE_SIZED
	jmp	FLUSH_EMITTED

; ENC_INVLPG: the encoder of INVLPG.
ENC_INVLPG:	call	START_ONE_OPERAND
	call	WARN_NEEDS_BRACKETS
	call	ERROR_IMMEDIATE
	mov	ch, 1
	mov	cl, 38h
	call	EMIT_0F_OPCODE
	jmp	FLUSH_EMITTED

; REGISTER_NUMBER: AX = the register symbol AX's number in its group: 0-7 for AL..BH, EAX..EDI and
; AX..DI; the segment registers ES, CS, SS, DS, FS, GS give 8-13, and CR0, CR2, CR3 8-10, DR0-DR3,
; DR6, DR7 11-16, TR3-TR7 17-21.
REGISTER_NUMBER:	sub	ax, word ptr ds:[FIRST_REGISTER_SYMBOL]
	shr	ax, 1
	cmp	ax, 8
	jb	@@1
	sub	ax, 8
	cmp	ax, 16h
	jb	@@1
	sub	ax, 16h
@@1:	ret

; OPERAND_BASE_SEGMENT: AX = the segment register the memory operand ES:BP's registers imply: SS
; when its base register (OPNDF_REGISTER) or index register (OPNDF_INDEX) is SP or BP (ESP,
; EBP), else DEFAULT_SEGMENT_REG (DS, or ES for a string destination).
OPERAND_BASE_SEGMENT:	test	byte ptr es:[bp+OPND_FLAGS], OPNDF_REGISTER
	je	@@1
	mov	ax, word ptr es:[bp+OPND_BASE]
	call	REGISTER_NUMBER
	and	al, 6
	cmp	al, 4
	je	@@2
	test	byte ptr es:[bp+OPND_FLAGS], OPNDF_INDEX
	je	@@1
	mov	ax, word ptr es:[bp+OPND_INDEX]
	call	REGISTER_NUMBER
	and	al, 6
	cmp	al, 4
	je	@@2
@@1:	mov	ax, word ptr ds:[DEFAULT_SEGMENT_REG]
	ret
@@2:	mov	ax, word ptr ds:[REG_SS]
	ret

; REGISTER_FIELD, REGISTER_FIELD_SHIFTED: AL = the number (REGISTER_NUMBER) of the register
; operand ES:BP (OPNDF_REGISTER, OPND_BASE); a segment or special register (number 8 or more)
; gives "Illegal use of segment register" and 0; for an operand without a register AL is left as it
; was. REGISTER_FIELD_SHIFTED puts the number shifted into a ModR/M byte's reg field (shl 3) in CL
; and AL.
REGISTER_FIELD:	test	byte ptr es:[bp+OPND_FLAGS], OPNDF_REGISTER
	je	@@1
	mov	ax, word ptr es:[bp+OPND_BASE]
	call	REGISTER_NUMBER
	cmp	al, 8
	jae	@@2
@@1:	ret
@@2:	mov	ax, E_ILLEGAL_USE_OF_SEGREG
	call	ERROR_REPORT_AX
	xor	al, al
	ret
REGISTER_FIELD_SHIFTED:	call	REGISTER_FIELD
	shl	al, 1
	shl	al, 1
	shl	al, 1
	mov	cl, al
	ret

; EMIT_SIZED_IMMEDIATE: the opcode CL (with the word bit) and the immediate.
EMIT_SIZED_IMMEDIATE:	cmp	byte ptr es:[bp+OPND_SIZE], TC_BYTE
	je	@@1
	or	cl, 1
@@1:	mov	al, cl
	call	EMIT_BYTE
	jmp	EMIT_IMMEDIATE

; INDIRECT_JUMP_FORM: emit an indirect JMP or CALL through the register or memory operand ES:BP:
; FFh with reg field CL (20h JMP, 10h CALL; CL or 8 for the far form), the form chosen by the
; size: a word is near; without .386 any other size is far; under .386 six bytes are far with a
; 32-bit offset, and other sizes near 32-bit when OPSTF_ADDR32 is set or (OPSTF_ADDR16 clear) the
; current segment is USE32, else far 16-bit; with the operand-size prefix each form needs.
INDIRECT_JUMP_FORM:	mov	al, byte ptr es:[bp+OPND_SIZE]
	cmp	al, TC_WORD
	je	@@2
	test	word ptr ds:[MODE_FLAGS], MODEF_P386
	je	@@1
	cmp	al, TC_PWORD
	je	@@3
	mov	al, byte ptr es:[bp+OPND_STATE]
	test	al, OPSTF_ADDR32
	jne	@@4
	test	al, OPSTF_ADDR16
	jne	@@1
	mov	ax, word ptr ds:[CURRENT_SEGMENT]
	and	ax, ax
	je	@@1
	call	SEGMENT_USE32_FLAG
	jne	@@4
@@1:	or	cl, 8
@@2:	call	EMIT_OPSIZE_16
	mov	ch, 0FFh
	jmp	EMIT_OPCODE_CH
@@3:	or	cl, 8
@@4:	call	EMIT_OPSIZE_32
	mov	ch, 0FFh
	jmp	EMIT_OPCODE_CH

; EMIT_RELATIVE_JUMP: emit a near jump or call: CHECK_NEAR_TARGET, then the opcode CL (E8h, E9h,
; or a Jcc's second byte) and the displacement from the end of the instruction to the target
; ES:BP: 32-bit when IS_32BIT_OPERAND, else 16-bit, each with the operand-size prefix it needs
; (EMIT_OPSIZE_32, EMIT_OPSIZE_16); JUMP_DISP_32 and JUMP_DISP_16 make the field, and
; JUMP_DISP_16 checks the range.
EMIT_RELATIVE_JUMP:	call	CHECK_NEAR_TARGET
	call	MINUS_LOCATION
	call	OPERAND_ADDRESS_SIZE
	inc	al
	xor	ah, ah
	sub	word ptr es:[bp+OPND_VALUE], ax
	sbb	word ptr es:[bp+OPND_VALUE_HIGH], 0
	sbb	byte ptr es:[bp+OPND_VALUE_TOP], 0
	call	IS_32BIT_OPERAND
	jae	@@1
	call	JUMP_DISP_32
	call	EMIT_OPSIZE_32
	mov	al, cl
	call	EMIT_BYTE
	jmp	EMIT_IMM32
@@1:	call	JUMP_DISP_16
	call	EMIT_OPSIZE_16
	mov	al, cl
	call	EMIT_BYTE
	jmp	EMIT_IMM16

; EMIT_FAR_DIRECT: a direct far JMP or CALL (16- or 32-bit offset).
EMIT_FAR_DIRECT:	call	IS_32BIT_OPERAND
	jae	@@1
	call	CHECK_NO_REGISTERS
	call	EMIT_OPSIZE_32
	mov	al, cl
	call	EMIT_BYTE
	jmp	EMIT_FAR_32
@@1:	call	FAR16_OFFSET_VALUE
	call	EMIT_OPSIZE_16
	mov	al, cl
	call	EMIT_BYTE
	jmp	EMIT_FAR_16

; EMIT_SHORT_JUMP: emit a short jump: CHECK_NEAR_TARGET, then the opcode CL (EBh, a Jcc, a loop or
; JCXZ) and the one-byte displacement to the target ES:BP (its value less the location counter
; and 2; JUMP_DISP_8 checks the range).
EMIT_SHORT_JUMP:	call	CHECK_NEAR_TARGET
	call	MINUS_LOCATION
	sub	word ptr es:[bp+OPND_VALUE], 2
	sbb	word ptr es:[bp+OPND_VALUE_HIGH], 0
	sbb	byte ptr es:[bp+OPND_VALUE_TOP], 0
	call	JUMP_DISP_8
	mov	al, cl
	call	EMIT_BYTE
	jmp	EMIT_IMM8

; CHECK_NEAR_TARGET: a near jump or call must stay in the segment CS is assumed to: else "Near
; jump or call to different CS".
CHECK_NEAR_TARGET:	mov	ax, word ptr ds:[CURRENT_SEGMENT]
	test	word ptr ds:[MODE_FLAGS], MODEF_IDEAL
	jne	@@1
	push	es
	push	bp
	mov	ax, word ptr ds:[REG_CS]
	call	far ptr HANDLE_ADDRESS
	push	cx
	call	SYMBOL_CURRENT_VALUE
	pop	cx
	call	far ptr HANDLE_ADDRESS
	cmp	word ptr es:[bp+OPND_SYMBOL], 0
	jne	@@3
	mov	ax, word ptr es:[bp+OPND_SEGMENT]
	test	byte ptr es:[bp+OPND_FLAGS], OPNDF_RELOCATABLE
	pop	bp
	pop	es
	je	@@4
@@1:	and	ax, ax
	je	@@4
	mov	dx, ax
	mov	ax, word ptr es:[bp+OPND_FRAME]
	and	ax, ax
	je	@@4
	push	es
	push	bp
	call	far ptr HANDLE_ADDRESS
	call	OUTERMOST_SEGMENT
	call	SEGMENT_FRAME_SYMBOL
	xchg	ax, dx
	call	far ptr HANDLE_ADDRESS
	call	OUTERMOST_SEGMENT
	call	SEGMENT_FRAME_SYMBOL
	pop	bp
	pop	es
	cmp	ax, dx
	je	@@2
	mov	ax, dx
	call	IS_EXTERNAL_SYMBOL
	je	@@4
@@2:	ret
@@3:	pop	bp
	pop	es
	ret
@@4:	push	cx
	mov	cx, E_NEAR_JUMP_OTHER_CS
	call	ERROR_REPORT
	pop	cx
	ret

; STRING_OPERAND: a string instruction's operand: EMIT_SEGMENT_PREFIX, then the sized opcode.
STRING_OPERAND:	call	EMIT_SEGMENT_PREFIX

; EMIT_SIZED_OPCODE: the opcode CL, with its word bit set unless the operand ES:BP is a byte.
EMIT_SIZED_OPCODE:	cmp	byte ptr es:[bp+OPND_SIZE], TC_BYTE
	je	@@1
	or	cl, 1
@@1:	mov	al, cl
	jmp	EMIT_BYTE

; EMIT_FPU_SIZED, EMIT_FPU_OPCODE: a coprocessor instruction with a memory operand ES:BP: the
; opcode CH (EMIT_FPU_SIZED sets its bit 2, CH or 4, unless the operand is a doubleword), then the
; ModR/M byte and displacement. Without /e an FWAIT comes first, except when a 287 or 387 is
; selected (MODEF_P287, set by .287 and .387 and also by .286 and later); under /e the FWAIT
; comes with the emulator's fixup (slot EMU_FIDRQQ, or with a segment override the fixups from
; FPU_SEG_FIXUPS_1 and FPU_SEG_FIXUPS_2 where nonzero, and the override byte); a
; forward-referenced operand gets a plain FWAIT.
EMIT_FPU_SIZED:	cmp	byte ptr es:[bp+OPND_SIZE], TC_DWORD
	je	EMIT_FPU_OPCODE
	or	ch, 4
EMIT_FPU_OPCODE:	test	word ptr ds:[MODE_FLAGS], MODEF_EMUL
	je	@@4
	cmp	word ptr es:[bp+OPND_SYMBOL], 0
	jne	@@5
	call	CHECK_SEGMENT_OVERRIDE
	je	@@3
	call	REGISTER_NUMBER
	sub	al, 8
	cbw
	shl	ax, 1
	mov	bx, ax
	mov	di, word ptr [bx+FPU_SEG_FIXUPS_1]
	and	di, di
	je	@@1
	push	bx
	call	EMULATOR_FIXUP
	pop	bx
@@1:	push	bx
	mov	al, 9Bh
	call	EMIT_BYTE
	pop	bx
	mov	di, word ptr [bx+FPU_SEG_FIXUPS_2]
	and	di, di
	je	@@2
	push	bx
	call	EMULATOR_FIXUP
	pop	bx
@@2:	mov	al, bl
	shr	al, 1
	mov	bx, SEGMENT_PREFIXES
	xlat
	call	EMIT_OVERRIDE_BYTE
	call	EMIT_ADSIZE
	mov	al, ch
	call	EMIT_BYTE
	jmp	EMIT_MODRM
@@3:	mov	di, EMU_FIDRQQ
	call	EMULATOR_FIXUP
	mov	al, 9Bh
	call	EMIT_BYTE
	call	EMIT_ADSIZE
	mov	al, ch
	call	EMIT_BYTE
	jmp	EMIT_MODRM
@@4:	test	word ptr ds:[MODE_FLAGS], MODEF_P287
	jne	EMIT_OPCODE_CH
@@5:	mov	al, 9Bh
	call	EMIT_BYTE
	jmp	short EMIT_OPCODE_CH

; EMIT_OPCODE_CH_SIZED, EMIT_OPCODE_CH: the opcode CH (word bit set unless a byte operand),
; after the CS override check, then the ModR/M byte and displacement.
EMIT_OPCODE_CH_SIZED:	cmp	byte ptr es:[bp+OPND_SIZE], TC_BYTE
	je	EMIT_OPCODE_CH
	or	ch, 1
EMIT_OPCODE_CH:	call	EMIT_SEGMENT_PREFIX

; EMIT_OPCODE_MODRM: the opcode byte CH, then the ModR/M bytes.
EMIT_OPCODE_MODRM:	mov	al, ch
	call	EMIT_BYTE
	jmp	EMIT_MODRM

; EMIT_FPU_REGISTER_FORM: a coprocessor instruction on a stack register: under /e the emulator's
; fixup (slot EMU_FIDRQQ) and an FWAIT; otherwise an FWAIT unless a 287 or 387 is selected
; (MODEF_P287, set by .287 and .387 and also by .286 and later); then CH, and CL or C0h or the ST(i)
; number of ES:BP (OPND_VALUE).
EMIT_FPU_REGISTER_FORM:	test	word ptr ds:[MODE_FLAGS], MODEF_EMUL
	je	@@1
	mov	di, EMU_FIDRQQ
	call	EMULATOR_FIXUP
	jmp	short @@2
@@1:	test	word ptr ds:[MODE_FLAGS], MODEF_P287
	jne	@@3
@@2:	mov	al, 9Bh
	call	EMIT_BYTE
@@3:	mov	al, ch
	call	EMIT_BYTE
	mov	al, cl
	or	al, 0C0h
	or	al, byte ptr es:[bp+OPND_VALUE]
	jmp	EMIT_BYTE

; EMIT_0F_OPCODE_SIZED, EMIT_0F_OPCODE: a two-byte opcode 0Fh, CH (word bit set unless a byte
; operand), then the ModR/M byte and displacement.
EMIT_0F_OPCODE_SIZED:	cmp	byte ptr es:[bp+OPND_SIZE], TC_BYTE
	je	EMIT_0F_OPCODE
	or	ch, 1
EMIT_0F_OPCODE:	call	EMIT_SEGMENT_PREFIX
	mov	al, 0Fh
	call	EMIT_BYTE
	mov	al, ch
	call	EMIT_BYTE
	jmp	EMIT_MODRM

; START_ONE_OPERAND, START_TWO_OPERANDS, START_THREE_OPERANDS, START_OPERAND_ONLY: an encoder
; begins: the line's code bytes cleared, the operand(s) kept ([LEFT_OPERAND], [RIGHT_OPERAND],
; [MIDDLE_OPERAND]) and the first made final.
START_OPERAND_ONLY:	mov	word ptr ds:[LEFT_OPERAND], bp
	mov	word ptr ds:[LEFT_OPERAND+2], es
	push	es
	push	bp
	call	CLEAR_EMITTED
	pop	bp
	pop	es
	ret
; START_ONE_OPERAND, START_TWO_OPERANDS, START_THREE_OPERANDS, START_OPERAND_ONLY: an encoder
; begins: DEST_WRITTEN_FLAG cleared, the operands kept as far pointers (ONE: ES:BP at
; LEFT_OPERAND; TWO: AX:DI left at LEFT_OPERAND, ES:BP right at RIGHT_OPERAND; THREE: DX:BX left,
; AX:DI middle at MIDDLE_OPERAND, ES:BP right), the line's code bytes cleared and every operand
; made final (RESOLVE_OPERAND), CX kept; ES:BP is left at the last operand. START_OPERAND_ONLY
; (above) only keeps ES:BP and clears the code bytes.
START_ONE_OPERAND:	mov	byte ptr ds:[DEST_WRITTEN_FLAG], 0
	mov	word ptr ds:[LEFT_OPERAND], bp
	mov	word ptr ds:[LEFT_OPERAND+2], es
	call	CLEAR_EMITTED
	les	bp, dword ptr ds:[LEFT_OPERAND]
	push	cx
	call	RESOLVE_OPERAND
	pop	cx
	ret
START_TWO_OPERANDS:	mov	byte ptr ds:[DEST_WRITTEN_FLAG], 0
	mov	word ptr ds:[LEFT_OPERAND], di
	mov	word ptr ds:[LEFT_OPERAND+2], ax
	mov	word ptr ds:[RIGHT_OPERAND], bp
	mov	word ptr ds:[RIGHT_OPERAND+2], es
	call	CLEAR_EMITTED
	les	bp, dword ptr ds:[LEFT_OPERAND]
	push	cx
	call	RESOLVE_OPERAND
	les	bp, dword ptr ds:[RIGHT_OPERAND]
	call	RESOLVE_OPERAND
	pop	cx
	ret
START_THREE_OPERANDS:	mov	byte ptr ds:[DEST_WRITTEN_FLAG], 0
	mov	word ptr ds:[LEFT_OPERAND], bx
	mov	word ptr ds:[LEFT_OPERAND+2], dx
	mov	word ptr ds:[MIDDLE_OPERAND], di
	mov	word ptr ds:[MIDDLE_OPERAND+2], ax
	mov	word ptr ds:[RIGHT_OPERAND], bp
	mov	word ptr ds:[RIGHT_OPERAND+2], es
	call	CLEAR_EMITTED
	les	bp, dword ptr ds:[LEFT_OPERAND]
	push	cx
	call	RESOLVE_OPERAND
	les	bp, dword ptr ds:[MIDDLE_OPERAND]
	call	RESOLVE_OPERAND
	les	bp, dword ptr ds:[RIGHT_OPERAND]
	call	RESOLVE_OPERAND
	pop	cx
	ret

; ERROR_REPORT_AX: ERROR_REPORT of the error AX, keeping CX.
ERROR_REPORT_AX:	push	cx
	mov	cx, ax
	call	ERROR_REPORT
	pop	cx
	ret

; ERROR_REPORT_AX_CLEAR, VALUE_ERROR_AX: ERROR_REPORT_CLEAR and VALUE_ERROR for the error AX.
ERROR_REPORT_AX_CLEAR:	push	cx
	mov	cx, ax
	call	ERROR_REPORT_CLEAR
	pop	cx
	ret
; ERROR_JUMP_OUT_OF_RANGE: "Relative jump out of range by n bytes" (error E_JUMP_OUT_OF_RANGE,
; through VALUE_ERROR_AX, which clears the operand's value), n (DX:DI) being how far the
; displacement in ES:BP goes beyond the limit AX (7Fh short, 7FFFh near) either way; CX kept.
ERROR_JUMP_OUT_OF_RANGE:	test	byte ptr es:[bp+OPND_VALUE_TOP], 80h
	je	@@1
	mov	dx, 0FFFFh
	xor	ax, dx
	mov	di, ax
	sub	di, word ptr es:[bp+OPND_VALUE]
	sbb	dx, word ptr es:[bp+OPND_VALUE_HIGH]
	jmp	short @@2
@@1:	mov	di, word ptr es:[bp+OPND_VALUE]
	sub	di, ax
	mov	dx, word ptr es:[bp+OPND_VALUE_HIGH]
	sbb	dx, 0
@@2:	mov	ax, E_JUMP_OUT_OF_RANGE+ERRF_BYTES
; VALUE_ERROR_AX: VALUE_ERROR for the error AX, keeping CX.
VALUE_ERROR_AX:	push	cx
	mov	cx, ax
	call	VALUE_ERROR
	pop	cx
	ret

; JMP_TARGET_KIND, CALL_TARGET_KIND: whether JMP's or CALL's operand ES:BP (not in memory) is a
; direct target: no carry for a code label of size TC_NEAR or TC_FAR, for JMP also TC_SHORT (each
; with TC_TYPED), and for TC_TYPED alone unless it has a segment override outside Ideal mode
; (JMP_OVERRIDE_TEST); carry otherwise, for the indirect register or memory form.
JMP_TARGET_KIND:	mov	al, byte ptr es:[bp+OPND_SIZE]
	cmp	al, TC_TYPED
	je	JMP_OVERRIDE_TEST
	cmp	al, TC_TYPED+TC_SHORT
	je	JMP_TARGET_KIND_RET
	cmp	al, TC_TYPED+TC_NEAR
	je	JMP_TARGET_KIND_RET
	cmp	al, TC_TYPED+TC_FAR
	je	JMP_TARGET_KIND_RET
	stc
; JMP_TARGET_KIND_RET: the RET (carry clear) shared by JMP_TARGET_KIND and JMP_OVERRIDE_TEST.
JMP_TARGET_KIND_RET	label	near
@@1:	ret
; JMP_OVERRIDE_TEST: carry for a JMP target with a segment override (outside Ideal mode).
JMP_OVERRIDE_TEST	label	near
@@2:	test	word ptr ds:[MODE_FLAGS], MODEF_IDEAL
	jne	JMP_TARGET_KIND_RET
	cmp	word ptr es:[bp+OPND_OVERRIDE], 0
	je	JMP_TARGET_KIND_RET
	stc
	ret
CALL_TARGET_KIND:	mov	al, byte ptr es:[bp+OPND_SIZE]
	cmp	al, TC_TYPED
	je	@@2
	cmp	al, TC_TYPED+TC_NEAR
	je	@@1
	cmp	al, TC_TYPED+TC_FAR
	je	@@1
	stc
@@1:	ret
@@2:	test	word ptr ds:[MODE_FLAGS], MODEF_IDEAL
	jne	@@1
	cmp	word ptr es:[bp+OPND_OVERRIDE], 0
	je	@@1
	stc
	ret

; NEED_POINTER: the operand ES:BP must be a memory reference: else "Expecting pointer type".
NEED_POINTER:	mov	al, byte ptr es:[bp+OPND_SIZE]
	test	al, TC_TYPED
	je	@@1
	ret
@@1:	mov	byte ptr es:[bp+OPND_SIZE], TC_NONE
	call	CHECK_POINTER_KIND
	call	OPERAND_AS_POINTER
	mov	ax, E_NEED_POINTER_TYPE
	jmp	ERROR_REPORT_AX

; ERROR_NOT_SCALAR: "Expecting scalar type" when the operand ES:BP is a memory reference.
ERROR_NOT_SCALAR:	test	byte ptr es:[bp+OPND_SIZE], TC_TYPED
	jne	@@1
	ret
@@1:	push	cx
	call	OPERAND_VALUE_FORM
	pop	cx
	mov	ax, E_NEED_SCALAR_TYPE
	jmp	ERROR_REPORT_AX

; WARN_NEEDS_BRACKETS: an address operand ES:BP written without brackets (OPND_SIZE bit 7) is made
; a memory operand (MAKE_MEMORY_OPERAND) in any mode; in Ideal mode with the warning on
; (WARNF_BRK), "Pointer expression needs brackets" (E_POINTER_NEEDS_BRACKETS).
WARN_NEEDS_BRACKETS:	test	byte ptr es:[bp+OPND_SIZE], TC_TYPED
	jne	@@1
	ret
@@1:	call	MAKE_MEMORY_OPERAND
	test	word ptr ds:[MODE_FLAGS], MODEF_IDEAL
	jne	@@3
@@2:	ret
@@3:	test	word ptr ds:[WARNING_FLAGS], WARNF_BRK
	je	@@2
	mov	ax, E_POINTER_NEEDS_BRACKETS+ERRF_WARNING
	jmp	ERROR_REPORT_AX

; NEED_CODE_TARGET: a jump's operand must be a code pointer (TC_TYPED alone or with TC_SHORT,
; TC_NEAR or TC_FAR), else "Argument to operation or instruction has illegal size".
NEED_CODE_TARGET:	call	NEED_POINTER
	mov	al, byte ptr es:[bp+OPND_SIZE]
	cmp	al, TC_TYPED
	je	@@1
	cmp	al, TC_TYPED+TC_SHORT
	je	@@1
	cmp	al, TC_TYPED+TC_NEAR
	je	@@1
	cmp	al, TC_TYPED+TC_FAR
	jne	@@2
@@1:	ret
@@2:	mov	byte ptr es:[bp+OPND_SIZE], TC_TYPED
	mov	ax, E_ILLEGAL_ARGUMENT_SIZE
	jmp	ERROR_REPORT_AX

; CHECK_OPERAND_SIZE: an expression operand ES:BP must be at most a doubleword (OPND_SIZE below
; 4): a larger size code has its size cleared and "Argument to operation or instruction has
; illegal size" (error E_ILLEGAL_ARGUMENT_SIZE, ERROR_ILLEGAL_SIZE).
CHECK_OPERAND_SIZE:	cmp	byte ptr es:[bp+OPND_SIZE], TC_QWORD
	jae	ERROR_ILLEGAL_SIZE
	ret
; ERROR_ILLEGAL_SIZE: the operand ES:BP's size cleared, then "Argument to operation or
; instruction has illegal size".
ERROR_ILLEGAL_SIZE:	mov	byte ptr es:[bp+OPND_SIZE], TC_NONE
	mov	ax, E_ILLEGAL_ARGUMENT_SIZE
	jmp	ERROR_REPORT_AX

; SIZE_BYTE, SIZE_WORD, SIZE_TBYTE: MATCH_OPERAND_SIZE with a byte, a word, or ten bytes (the size
; codes at +0, as DEFINE_DATA's: 1 byte, 2 word, 3 doubleword, 4 quadword, 5 six bytes, 6 ten
; bytes).
SIZE_BYTE:	mov	al, 1
; MATCH_OPERAND_SIZE: give the operand ES:BP the size AL (OPND_SIZE), always; when it already had
; another nonzero size, "Argument to operation or instruction has illegal size" (error
; E_ILLEGAL_ARGUMENT_SIZE). (The code after it, at (*1), has no label and is never reached.)
MATCH_OPERAND_SIZE:	cmp	byte ptr es:[bp+OPND_SIZE], TC_NONE
	je	@@1
	cmp	byte ptr es:[bp+OPND_SIZE], al
@@1:	mov	byte ptr es:[bp+OPND_SIZE], al
	jne	@@2
	ret
@@2:	mov	ax, E_ILLEGAL_ARGUMENT_SIZE
	jmp	ERROR_REPORT_AX
	call	OPERAND_TYPE_SIZE	; (*1)
	jb	@@3
	mov	al, byte ptr es:[bp+OPND_SIZE]
	cmp	al, TC_DWORD
	jae	ERROR_ILLEGAL_SIZE
	ret
@@3:	mov	byte ptr es:[bp+OPND_SIZE], TC_WORD
	mov	ax, E_NEED_TYPE_OVERRIDE+ERRF_WARNING
	jmp	ERROR_REPORT_AX
SIZE_WORD:	mov	al, 2
	jmp	MATCH_OPERAND_SIZE

; NEED_WORD_SIZE, NEED_REGISTER_SIZE, NEED_REAL_SIZE, NEED_REAL_OR_TBYTE, NEED_INTEGER_SIZE,
; NEED_WORD_OR_DWORD, NEED_JUMP_SIZE, NEED_QWORD_OR_PWORD, NEED_POINTER_SIZE, NEED_WORD_386: the
; operand ES:BP must have a size the instruction takes (codes 1 byte, 2 word, 3 doubleword, 4
; quadword, 5 six bytes, 6 ten bytes): a word, or a doubleword under .386; a byte or word, or a
; doubleword under .386; a doubleword or quadword (a real); those or ten bytes; a word, doubleword
; or quadword (an integer); a word or doubleword; a word, doubleword or quadword, or six bytes
; under .386 (an indirect jump); a quadword or six bytes; a word or doubleword, or six bytes under
; .386 (PUSH, POP, CALL arguments); a word, or a doubleword under .386. A missing size is given or
; reported (error E_NEED_TYPE_OVERRIDE; NEED_WORD_386 lets it pass), a wrong one reported (error
; E_ILLEGAL_ARGUMENT_SIZE).
NEED_WORD_SIZE:	call	OPERAND_TYPE_SIZE
	jb	@@2
	mov	al, byte ptr es:[bp+OPND_SIZE]
	cmp	al, TC_WORD
	jb	@@4
	cmp	al, TC_QWORD
	jae	@@4
	cmp	al, TC_DWORD
	je	@@1
	ret
@@1:	test	word ptr ds:[MODE_FLAGS], MODEF_P386
	je	@@4
	ret
@@2:	test	word ptr ds:[MODE_FLAGS], MODEF_P386
	je	@@3
	mov	ax, E_NEED_TYPE_OVERRIDE+ERRF_WARNING
	jmp	short ERROR_DEFAULT_SIZE
@@3:	mov	byte ptr es:[bp+OPND_SIZE], TC_WORD
	ret
@@4:	mov	ax, E_ILLEGAL_ARGUMENT_SIZE
; ERROR_DEFAULT_SIZE: the operand ES:BP given the segment's word size (SEGMENT_WORD_SIZE), then the
; error AX reported.
ERROR_DEFAULT_SIZE:	push	ax
	call	SEGMENT_WORD_SIZE
	mov	byte ptr es:[bp+OPND_SIZE], al
	pop	ax
	jmp	ERROR_REPORT_AX
NEED_REGISTER_SIZE:	call	OPERAND_TYPE_SIZE
	jb	@@2
	mov	al, byte ptr es:[bp+OPND_SIZE]
	cmp	al, TC_QWORD
	jae	@@3
	cmp	al, TC_DWORD
	je	@@1
	ret
@@1:	test	word ptr ds:[MODE_FLAGS], MODEF_P386
	je	@@3
	ret
@@2:	mov	ax, E_NEED_TYPE_OVERRIDE+ERRF_WARNING
	jmp	ERROR_DEFAULT_SIZE
@@3:	mov	ax, E_ILLEGAL_ARGUMENT_SIZE
	jmp	ERROR_DEFAULT_SIZE
SIZE_TBYTE:	mov	al, 6
	jmp	MATCH_OPERAND_SIZE
NEED_REAL_SIZE:	call	OPERAND_TYPE_SIZE
	jb	@@1
	mov	al, byte ptr es:[bp+OPND_SIZE]
	cmp	al, TC_DWORD
	jb	@@2
	cmp	al, TC_PWORD
	jae	@@2
	cmp	al, TC_PWORD
	je	@@2
	ret
@@1:	mov	ax, E_NEED_TYPE_OVERRIDE+ERRF_WARNING
	jmp	short ERROR_SIZE_REAL
@@2:	mov	ax, E_ILLEGAL_ARGUMENT_SIZE
; ERROR_SIZE_REAL: the operand ES:BP's size set to a quadword (size code 4) and the error AX
; reported (E_NEED_TYPE_OVERRIDE for a missing size, 16h for a wrong one).
ERROR_SIZE_REAL:	mov	byte ptr es:[bp+OPND_SIZE], TC_QWORD
	jmp	ERROR_REPORT_AX
NEED_REAL_OR_TBYTE:	call	OPERAND_TYPE_SIZE
	jb	@@1
	mov	al, byte ptr es:[bp+OPND_SIZE]
	cmp	al, TC_DWORD
	jb	@@2
	cmp	al, TC_SHORT
	jae	@@2
	cmp	al, TC_PWORD
	je	@@2
	ret
@@1:	mov	ax, E_NEED_TYPE_OVERRIDE+ERRF_WARNING
	jmp	ERROR_SIZE_REAL
@@2:	mov	ax, E_ILLEGAL_ARGUMENT_SIZE
	jmp	ERROR_SIZE_REAL
NEED_INTEGER_SIZE:	call	OPERAND_TYPE_SIZE
	jb	@@1
	mov	al, byte ptr es:[bp+OPND_SIZE]
	cmp	al, TC_WORD
	jb	@@2
	cmp	al, TC_PWORD
	jae	@@2
	cmp	al, TC_PWORD
	je	@@2
	ret
@@1:	mov	ax, E_NEED_TYPE_OVERRIDE+ERRF_WARNING
	jmp	ERROR_SIZE_REAL
@@2:	mov	ax, E_ILLEGAL_ARGUMENT_SIZE
	jmp	ERROR_SIZE_REAL
NEED_WORD_OR_DWORD:	call	OPERAND_TYPE_SIZE
	jb	@@1
	mov	al, byte ptr es:[bp+OPND_SIZE]
	cmp	al, TC_WORD
	jb	@@2
	cmp	al, TC_QWORD
	jae	@@2
	ret
@@1:	mov	ax, E_NEED_TYPE_OVERRIDE+ERRF_WARNING
	jmp	short @@3
@@2:	mov	ax, E_ILLEGAL_ARGUMENT_SIZE
@@3:	mov	byte ptr es:[bp+OPND_SIZE], TC_DWORD
	jmp	ERROR_REPORT_AX
NEED_JUMP_SIZE:	call	OPERAND_TYPE_SIZE
	jb	@@2
	mov	al, byte ptr es:[bp+OPND_SIZE]
	cmp	al, TC_WORD
	jb	@@4
	cmp	al, TC_TBYTE
	jae	@@4
	cmp	al, TC_PWORD
	je	@@1
	ret
@@1:	test	word ptr ds:[MODE_FLAGS], MODEF_P386
	je	@@4
	ret
@@2:	test	word ptr ds:[MODE_FLAGS], MODEF_IDEAL
	jne	@@3
	call	SEGMENT_WORD_SIZE
	mov	byte ptr es:[bp+OPND_SIZE], al
	ret
@@3:	mov	ax, E_NEED_TYPE_OVERRIDE+ERRF_WARNING
	jmp	ERROR_DEFAULT_SIZE
@@4:	mov	ax, E_ILLEGAL_ARGUMENT_SIZE
	jmp	ERROR_DEFAULT_SIZE

; NEED_QWORD_OR_PWORD: see the comment at NEED_WORD_SIZE, above.
NEED_QWORD_OR_PWORD:	call	OPERAND_TYPE_SIZE
	jb	@@1
	mov	al, byte ptr es:[bp+OPND_SIZE]
	cmp	al, TC_QWORD
	jb	@@3
	cmp	al, TC_TBYTE
	jae	@@3
	ret
@@1:	test	word ptr ds:[MODE_FLAGS], MODEF_IDEAL
	jne	@@2
	mov	byte ptr es:[bp+OPND_SIZE], TC_PWORD
	ret
@@2:	mov	ax, E_NEED_TYPE_OVERRIDE+ERRF_WARNING
	jmp	short @@4
@@3:	mov	ax, E_ILLEGAL_ARGUMENT_SIZE
@@4:	mov	byte ptr es:[bp+OPND_SIZE], TC_PWORD
	jmp	ERROR_REPORT_AX

; PUSH_OPERAND_SIZE: a pushed constant's size: one CONSTANT_SIZE leaves without a size becomes a
; word, or a doubleword when IS_32BIT_OPERAND (a 32-bit segment or override under .386); a sized
; one must be at most a word, or a doubleword under .386, else error E_ILLEGAL_ARGUMENT_SIZE and the
; segment's word size (ERROR_DEFAULT_SIZE).
PUSH_OPERAND_SIZE:	call	CONSTANT_SIZE
	jb	@@2
	mov	al, byte ptr es:[bp+OPND_SIZE]
	cmp	al, TC_QWORD
	jae	@@4
	cmp	al, TC_DWORD
	je	@@1
	ret
@@1:	test	word ptr ds:[MODE_FLAGS], MODEF_P386
	je	@@4
	ret
@@2:	call	IS_32BIT_OPERAND
	mov	byte ptr es:[bp+OPND_SIZE], TC_WORD
	jae	@@3
	mov	byte ptr es:[bp+OPND_SIZE], TC_DWORD
@@3:	ret
@@4:	mov	ax, E_ILLEGAL_ARGUMENT_SIZE
	jmp	ERROR_DEFAULT_SIZE

; NEED_POINTER_SIZE: the operand ES:BP must be a word or doubleword, or six bytes under .386
; (PUSH, POP, CALL arguments): else error E_ILLEGAL_ARGUMENT_SIZE and the segment's word size; a
; missing size becomes a word, except under .386 (error E_NEED_TYPE_OVERRIDE and the segment's word
; size).
NEED_POINTER_SIZE:	call	OPERAND_TYPE_SIZE
	jb	@@2
	mov	al, byte ptr es:[bp+OPND_SIZE]
	cmp	al, TC_WORD
	jb	@@4
	cmp	al, TC_PWORD
	je	@@1
	cmp	al, TC_QWORD
	jae	@@4
	ret
@@1:	test	word ptr ds:[MODE_FLAGS], MODEF_P386
	je	@@4
	ret
@@2:	test	word ptr ds:[MODE_FLAGS], MODEF_P386
	je	@@3
	mov	ax, E_NEED_TYPE_OVERRIDE+ERRF_WARNING
	jmp	ERROR_DEFAULT_SIZE
@@3:	mov	byte ptr es:[bp+OPND_SIZE], TC_WORD
	ret
@@4:	mov	ax, E_ILLEGAL_ARGUMENT_SIZE
	jmp	ERROR_DEFAULT_SIZE

; NEED_WORD_386: see the comment at NEED_WORD_SIZE, above.
NEED_WORD_386:	call	OPERAND_TYPE_SIZE
	jb	@@1
	mov	al, byte ptr es:[bp+OPND_SIZE]
	cmp	al, TC_WORD
	jb	@@2
	cmp	al, TC_QWORD
	jae	@@2
	test	word ptr ds:[MODE_FLAGS], MODEF_P386
	jne	@@1
	cmp	al, TC_DWORD
	je	@@2
@@1:	ret
@@2:	mov	ax, E_ILLEGAL_ARGUMENT_SIZE
	jmp	ERROR_DEFAULT_SIZE

; MATCH_SIZES_OR_IMMEDIATE, MATCH_WORD_SIZES: MATCH_SIZES for instructions whose right operand may
; be an immediate (it takes the left's size), or that take only words and doublewords.
MATCH_SIZES_OR_IMMEDIATE:	les	bp, dword ptr ds:[LEFT_OPERAND]
	call	OPERAND_TYPE_SIZE
	jb	@@2
	mov	al, byte ptr es:[bp+OPND_SIZE]
	cmp	al, TC_QWORD
	jae	@@4
	les	bp, dword ptr ds:[RIGHT_OPERAND]
@@1:	mov	byte ptr es:[bp+OPND_SIZE], al
	cmp	al, TC_DWORD
	je	@@3
	ret
@@2:	les	bp, dword ptr ds:[RIGHT_OPERAND]
	call	CONSTANT_SIZE
	jb	@@5
	mov	al, byte ptr es:[bp+OPND_SIZE]
	cmp	al, TC_QWORD
	jae	@@4
	les	bp, dword ptr ds:[LEFT_OPERAND]
	jmp	@@1
@@3:	test	word ptr ds:[MODE_FLAGS], MODEF_P386
	je	@@4
	ret
	mov	ax, E_OPERAND_TYPES_DIFFER
	jmp	short ERROR_SIZES_DEFAULT
@@4:	mov	ax, E_ILLEGAL_ARGUMENT_SIZE
	jmp	short ERROR_SIZES_DEFAULT
@@5:	mov	ax, E_NEED_TYPE_OVERRIDE+ERRF_WARNING
	jmp	short ERROR_SIZES_DEFAULT

; MATCH_SIZES: the two operands ([LEFT_OPERAND], [RIGHT_OPERAND]) must have one size, a byte, word
; or doubleword: one without a size takes the other's; different sizes, or none, are errors
; (ERROR_SIZES_DEFAULT then gives both the segment's word size).
MATCH_SIZES:	les	bp, dword ptr ds:[LEFT_OPERAND]
	call	OPERAND_TYPE_SIZE
	jb	@@2
	mov	al, byte ptr es:[bp+OPND_SIZE]
	cmp	al, TC_QWORD
	jae	@@5
	les	bp, dword ptr ds:[RIGHT_OPERAND]
	push	ax
	call	OPERAND_TYPE_SIZE
	pop	ax
	jb	@@1
	cmp	al, byte ptr es:[bp+OPND_SIZE]
	jne	@@4
@@1:	mov	byte ptr es:[bp+OPND_SIZE], al
	cmp	al, 3
	je	@@3
	ret
@@2:	les	bp, dword ptr ds:[RIGHT_OPERAND]
	call	OPERAND_TYPE_SIZE
	jb	@@6
	mov	al, byte ptr es:[bp+OPND_SIZE]
	cmp	al, TC_QWORD
	jae	@@5
	les	bp, dword ptr ds:[LEFT_OPERAND]
	jmp	@@1
@@3:	test	word ptr ds:[MODE_FLAGS], MODEF_P386
	je	@@5
	ret
@@4:	mov	ax, E_OPERAND_TYPES_DIFFER
	jmp	short ERROR_SIZES_DEFAULT
@@5:	mov	ax, E_ILLEGAL_ARGUMENT_SIZE
	jmp	short ERROR_SIZES_DEFAULT
@@6:	mov	ax, E_NEED_TYPE_OVERRIDE+ERRF_WARNING
ERROR_SIZES_DEFAULT:	push	ax
	call	SEGMENT_WORD_SIZE
	les	bp, dword ptr ds:[LEFT_OPERAND]
	mov	byte ptr es:[bp+OPND_SIZE], al
	les	bp, dword ptr ds:[RIGHT_OPERAND]
	mov	byte ptr es:[bp+OPND_SIZE], al
	pop	ax
	jmp	ERROR_REPORT_AX
; MATCH_WORD_SIZES: two-operand IMUL's sizes with an immediate right operand
; (INS_IMUL_2_OPERANDS): the left's size, which must be a word or (under .386) a doubleword, is
; given to the right without comparing; a left with no size takes the size of the right's constant
; (CONSTANT_SIZE); when neither has one, error E_NEED_TYPE_OVERRIDE under .386, else both are made
; words. Other sizes are error E_ILLEGAL_ARGUMENT_SIZE, through ERROR_SIZES_DEFAULT.
MATCH_WORD_SIZES:	les	bp, dword ptr ds:[LEFT_OPERAND]
	call	OPERAND_TYPE_SIZE
	jb	@@2
	mov	al, byte ptr es:[bp+OPND_SIZE]
	cmp	al, TC_WORD
	jb	@@4
	cmp	al, TC_QWORD
	jae	@@4
	les	bp, dword ptr ds:[RIGHT_OPERAND]
@@1:	mov	byte ptr es:[bp+OPND_SIZE], al
	cmp	al, TC_DWORD
	je	@@3
	ret
@@2:	les	bp, dword ptr ds:[RIGHT_OPERAND]
	call	CONSTANT_SIZE
	jb	@@5
	mov	al, byte ptr es:[bp+OPND_SIZE]
	cmp	al, TC_WORD
	jb	@@4
	cmp	al, TC_QWORD
	jae	@@4
	les	bp, dword ptr ds:[LEFT_OPERAND]
	jmp	@@1
@@3:	test	word ptr ds:[MODE_FLAGS], MODEF_P386
	je	@@4
	ret
	mov	ax, E_NEED_TYPE_OVERRIDE
	jmp	ERROR_SIZES_DEFAULT
@@4:	mov	ax, E_ILLEGAL_ARGUMENT_SIZE
	jmp	ERROR_SIZES_DEFAULT
@@5:	test	word ptr ds:[MODE_FLAGS], MODEF_P386
	je	@@6
	mov	ax, E_NEED_TYPE_OVERRIDE+ERRF_WARNING
	jmp	ERROR_SIZES_DEFAULT
@@6:	les	bp, dword ptr ds:[LEFT_OPERAND]
	mov	byte ptr es:[bp+OPND_SIZE], TC_WORD
	les	bp, dword ptr ds:[RIGHT_OPERAND]
	mov	byte ptr es:[bp+OPND_SIZE], TC_WORD
	ret

; MATCH_WIDER_RIGHT, ERROR_WIDER_DEFAULT: BOUND's operand sizes (ENC_BOUND, outside Ideal mode):
; the right operand must be the next size above the left's, a word and a doubleword or (under
; .386) a doubleword and a quadword (size code 4); an operand with no size takes it from the
; other. A left that is not a word or doubleword is error E_ILLEGAL_ARGUMENT_SIZE, a mismatch error
; E_NEED_TYPE_OVERRIDE; when neither has a size, error E_NEED_TYPE_OVERRIDE under .386, else a word
; and a doubleword are given. ERROR_WIDER_DEFAULT gives the left the segment's word size and the
; right the next size, then reports AX.
MATCH_WIDER_RIGHT:	les	bp, dword ptr ds:[LEFT_OPERAND]
	call	OPERAND_TYPE_SIZE
	jb	@@2
	mov	al, byte ptr es:[bp+OPND_SIZE]
	cmp	al, TC_WORD
	jb	@@5
	cmp	al, TC_QWORD
	jae	@@5
	inc	al
	les	bp, dword ptr ds:[RIGHT_OPERAND]
	push	ax
	call	OPERAND_TYPE_SIZE
	pop	ax
	jb	@@1
	cmp	al, byte ptr es:[bp+OPND_SIZE]
	jne	@@4
@@1:	mov	byte ptr es:[bp+OPND_SIZE], al
	cmp	al, 4
	je	@@3
	ret
@@2:	les	bp, dword ptr ds:[RIGHT_OPERAND]
	call	OPERAND_TYPE_SIZE
	jb	@@6
	mov	al, byte ptr es:[bp+OPND_SIZE]
	cmp	al, TC_DWORD
	jb	@@5
	cmp	al, TC_PWORD
	jae	@@5
	dec	al
	les	bp, dword ptr ds:[LEFT_OPERAND]
	mov	byte ptr es:[bp+OPND_SIZE], al
	cmp	al, 3
	je	@@3
	ret
@@3:	test	word ptr ds:[MODE_FLAGS], MODEF_P386
	je	@@5
	ret
@@4:	mov	ax, E_NEED_TYPE_OVERRIDE
	jmp	short ERROR_WIDER_DEFAULT
@@5:	mov	ax, E_ILLEGAL_ARGUMENT_SIZE
	jmp	short ERROR_WIDER_DEFAULT
@@6:	test	word ptr ds:[MODE_FLAGS], MODEF_P386
	je	@@7
	mov	ax, E_NEED_TYPE_OVERRIDE+ERRF_WARNING
	jmp	short ERROR_WIDER_DEFAULT
@@7:	les	bp, dword ptr ds:[LEFT_OPERAND]
	mov	byte ptr es:[bp+OPND_SIZE], TC_WORD
	les	bp, dword ptr ds:[RIGHT_OPERAND]
	mov	byte ptr es:[bp+OPND_SIZE], TC_DWORD
	ret
ERROR_WIDER_DEFAULT	label	near
@@8:	push	ax
	call	SEGMENT_WORD_SIZE
	les	bp, dword ptr ds:[LEFT_OPERAND]
	mov	byte ptr es:[bp+OPND_SIZE], al
	inc	al
	les	bp, dword ptr ds:[RIGHT_OPERAND]
	mov	byte ptr es:[bp+OPND_SIZE], al
	pop	ax
	jmp	ERROR_REPORT_AX

; SAME_WORD_SIZES: the two operands must share one size, a word or (under .386) a doubleword;
; one without a size takes the other's.
SAME_WORD_SIZES:	les	bp, dword ptr ds:[LEFT_OPERAND]
	call	OPERAND_TYPE_SIZE
	jb	@@2
	mov	al, byte ptr es:[bp+OPND_SIZE]
	cmp	al, TC_WORD
	jb	@@5
	cmp	al, TC_QWORD
	jae	@@5
	les	bp, dword ptr ds:[RIGHT_OPERAND]
	push	ax
	call	OPERAND_TYPE_SIZE
	pop	ax
	jb	@@1
	cmp	al, byte ptr es:[bp+OPND_SIZE]
	jne	@@4
@@1:	mov	byte ptr es:[bp+OPND_SIZE], al
	cmp	al, 3
	je	@@3
	ret
@@2:	les	bp, dword ptr ds:[RIGHT_OPERAND]
	call	OPERAND_TYPE_SIZE
	jb	@@6
	mov	al, byte ptr es:[bp+OPND_SIZE]
	cmp	al, TC_WORD
	jb	@@5
	cmp	al, TC_QWORD
	jae	@@5
	les	bp, dword ptr ds:[LEFT_OPERAND]
	jmp	@@1
@@3:	test	word ptr ds:[MODE_FLAGS], MODEF_P386
	je	@@5
	ret
@@4:	mov	ax, E_NEED_TYPE_OVERRIDE
	jmp	ERROR_SIZES_DEFAULT
@@5:	mov	ax, E_ILLEGAL_ARGUMENT_SIZE
	jmp	ERROR_SIZES_DEFAULT
@@6:	test	word ptr ds:[MODE_FLAGS], MODEF_P386
	je	@@7
	mov	ax, E_NEED_TYPE_OVERRIDE+ERRF_WARNING
	jmp	ERROR_SIZES_DEFAULT
@@7:	les	bp, dword ptr ds:[LEFT_OPERAND]
	mov	byte ptr es:[bp+OPND_SIZE], TC_WORD
	les	bp, dword ptr ds:[RIGHT_OPERAND]
	mov	byte ptr es:[bp+OPND_SIZE], TC_WORD
	ret
MATCH_FAR_PTR_RIGHT:	les	bp, dword ptr ds:[LEFT_OPERAND]
	call	OPERAND_TYPE_SIZE
	jb	@@3
	mov	al, byte ptr es:[bp+OPND_SIZE]
	cmp	al, TC_WORD
	jb	@@7
	cmp	al, TC_QWORD
	jae	@@7
	inc	al
	cmp	al, 4
	jne	@@1
	inc	al
@@1:	les	bp, dword ptr ds:[RIGHT_OPERAND]
	push	ax
	call	OPERAND_TYPE_SIZE
	pop	ax
	jb	@@2
	cmp	al, byte ptr es:[bp+OPND_SIZE]
	jne	@@5
@@2:	mov	byte ptr es:[bp+OPND_SIZE], al
	cmp	al, 5
	je	@@8
	ret
@@3:	les	bp, dword ptr ds:[RIGHT_OPERAND]
	call	OPERAND_TYPE_SIZE
	jb	@@6
	mov	al, byte ptr es:[bp+OPND_SIZE]
	cmp	al, TC_DWORD
	jb	@@7
	cmp	al, TC_TBYTE
	jae	@@7
	cmp	al, TC_QWORD
	je	@@7
	jb	@@4
	dec	al
@@4:	dec	al
	les	bp, dword ptr ds:[LEFT_OPERAND]
	mov	byte ptr es:[bp+OPND_SIZE], al
	cmp	al, 3
	je	@@8
	ret
@@5:	mov	ax, E_OPERAND_TYPES_DIFFER
	jmp	short @@10
@@6:	test	word ptr ds:[MODE_FLAGS], MODEF_P386
	je	@@9
	mov	ax, E_NEED_TYPE_OVERRIDE+ERRF_WARNING
	jmp	short @@10
@@7:	mov	ax, E_ILLEGAL_ARGUMENT_SIZE
	jmp	short @@10
@@8:	test	word ptr ds:[MODE_FLAGS], MODEF_P386
	je	@@7
	ret
@@9:	les	bp, dword ptr ds:[LEFT_OPERAND]
	mov	byte ptr es:[bp+OPND_SIZE], TC_WORD
	les	bp, dword ptr ds:[RIGHT_OPERAND]
	mov	byte ptr es:[bp+OPND_SIZE], TC_DWORD
	ret
@@10:	push	ax
	call	SEGMENT_WORD_SIZE
	les	bp, dword ptr ds:[LEFT_OPERAND]
	mov	byte ptr es:[bp+OPND_SIZE], al
	inc	al
	cmp	al, 4
	jne	@@11
	inc	al
@@11:	les	bp, dword ptr ds:[RIGHT_OPERAND]
	mov	byte ptr es:[bp+OPND_SIZE], al
	pop	ax
	jmp	ERROR_REPORT_AX

; SAME_SIZE_IF_KNOWN: when both operands have sizes they must agree (error E_OPERAND_TYPES_DIFFER);
; an operand with no size is given the other's; error E_ILLEGAL_ARGUMENT_SIZE when the left
; operand's size, or the right's when the left has none, is above a doubleword (both sizes cleared
; on either error).
SAME_SIZE_IF_KNOWN:	les	bp, dword ptr ds:[LEFT_OPERAND]
	mov	al, byte ptr es:[bp+OPND_SIZE]
	cmp	al, TC_NONE
	je	@@1
	cmp	al, TC_QWORD
	jae	@@3
	les	bp, dword ptr ds:[RIGHT_OPERAND]
	cmp	byte ptr es:[bp+OPND_SIZE], TC_NONE
	je	@@2
	cmp	al, byte ptr es:[bp+OPND_SIZE]
	jne	@@4
	ret
@@1:	les	bp, dword ptr ds:[RIGHT_OPERAND]
	mov	al, byte ptr es:[bp+OPND_SIZE]
	cmp	al, TC_QWORD
	jae	@@3
	les	bp, dword ptr ds:[LEFT_OPERAND]
@@2:	mov	byte ptr es:[bp+OPND_SIZE], al
	ret
@@3:	mov	ax, E_ILLEGAL_ARGUMENT_SIZE
	jmp	short ERROR_CLEAR_SIZES
@@4:	mov	ax, E_OPERAND_TYPES_DIFFER
; ERROR_CLEAR_SIZES: both operands' sizes cleared, then the error AX reported.
ERROR_CLEAR_SIZES:	les	bp, dword ptr ds:[LEFT_OPERAND]
	mov	byte ptr es:[bp+OPND_SIZE], TC_NONE
	les	bp, dword ptr ds:[RIGHT_OPERAND]
	mov	byte ptr es:[bp+OPND_SIZE], TC_NONE
	jmp	ERROR_REPORT_AX

; MOVE_EXTEND_SIZES, IMUL_SIZES: MOVSX/MOVZX's and three-operand IMUL's operand sizes checked.
MOVE_EXTEND_SIZES:	les	bp, dword ptr ds:[LEFT_OPERAND]
	call	OPERAND_TYPE_SIZE
	jb	@@2
	mov	al, byte ptr es:[bp+OPND_SIZE]
	cmp	al, TC_WORD
	jb	@@4
	cmp	al, TC_QWORD
	jae	@@4
	les	bp, dword ptr ds:[RIGHT_OPERAND]
	push	ax
	call	OPERAND_TYPE_SIZE
	pop	ax
	jb	@@3
	mov	ah, byte ptr es:[bp+OPND_SIZE]
	cmp	ah, TC_BYTE
	je	@@1
	cmp	ah, TC_WORD
	jne	@@4
	cmp	al, 3
	jne	@@5
@@1:	ret
@@2:	les	bp, dword ptr ds:[RIGHT_OPERAND]
	call	OPERAND_TYPE_SIZE
	jb	@@6
	mov	al, byte ptr es:[bp+OPND_SIZE]
	cmp	al, TC_DWORD
	jae	@@4
	cmp	al, TC_BYTE
	je	@@6
	les	bp, dword ptr ds:[LEFT_OPERAND]
	mov	byte ptr es:[bp+OPND_SIZE], TC_DWORD
	ret
@@3:	cmp	al, 3
	je	@@7
	mov	byte ptr es:[bp+OPND_SIZE], TC_BYTE
	ret
@@4:	mov	ax, E_ILLEGAL_ARGUMENT_SIZE
	jmp	ERROR_CLEAR_SIZES
@@5:	mov	ax, E_OPERAND_TYPES_DIFFER
	jmp	ERROR_CLEAR_SIZES
@@6:	call	SEGMENT_WORD_SIZE
	les	bp, dword ptr ds:[LEFT_OPERAND]
	mov	byte ptr es:[bp+OPND_SIZE], al
	les	bp, dword ptr ds:[RIGHT_OPERAND]
@@7:	mov	byte ptr es:[bp+OPND_SIZE], TC_BYTE
	mov	ax, E_NEED_TYPE_OVERRIDE+ERRF_WARNING
	jmp	ERROR_REPORT_AX
IMUL_SIZES:	les	bp, dword ptr ds:[LEFT_OPERAND]
	call	OPERAND_TYPE_SIZE
	jb	@@6
	mov	al, byte ptr es:[bp+OPND_SIZE]
	cmp	al, TC_WORD
	jb	@@3
	cmp	al, TC_QWORD
	jae	@@3
	les	bp, dword ptr ds:[MIDDLE_OPERAND]
	push	ax
	call	OPERAND_TYPE_SIZE
	pop	ax
	jae	@@1
	mov	byte ptr es:[bp+OPND_SIZE], al
@@1:	cmp	al, byte ptr es:[bp+OPND_SIZE]
	jne	@@4
@@2:	les	bp, dword ptr ds:[RIGHT_OPERAND]
	mov	byte ptr es:[bp+OPND_SIZE], al
	cmp	al, 3
	je	@@8
	ret
@@3:	mov	ax, E_ILLEGAL_ARGUMENT_SIZE
	jmp	short @@10
@@4:	mov	ax, E_OPERAND_TYPES_DIFFER
	jmp	short @@10
@@5:	test	word ptr ds:[MODE_FLAGS], MODEF_P386
	je	@@9
	mov	ax, E_NEED_TYPE_OVERRIDE+ERRF_WARNING
	jmp	short @@10
@@6:	les	bp, dword ptr ds:[MIDDLE_OPERAND]
	call	OPERAND_TYPE_SIZE
	jb	@@7
	mov	al, byte ptr es:[bp+OPND_SIZE]
	cmp	al, TC_WORD
	jb	@@3
	cmp	al, TC_QWORD
	jae	@@3
	les	bp, dword ptr ds:[LEFT_OPERAND]
	mov	byte ptr es:[bp+OPND_SIZE], al
	jmp	@@2
@@7:	les	bp, dword ptr ds:[RIGHT_OPERAND]
	call	OPERAND_TYPE_SIZE
	jb	@@5
	mov	al, byte ptr es:[bp+OPND_SIZE]
	cmp	al, TC_WORD
	jb	@@3
	cmp	al, TC_QWORD
	jae	@@3
	les	bp, dword ptr ds:[MIDDLE_OPERAND]
	mov	byte ptr es:[bp+OPND_SIZE], al
	les	bp, dword ptr ds:[LEFT_OPERAND]
	mov	byte ptr es:[bp+OPND_SIZE], al
@@8:	test	word ptr ds:[MODE_FLAGS], MODEF_P386
	je	@@3
	ret
@@9:	call	SEGMENT_WORD_SIZE
	les	bp, dword ptr ds:[LEFT_OPERAND]
	mov	byte ptr es:[bp+OPND_SIZE], al
	les	bp, dword ptr ds:[MIDDLE_OPERAND]
	mov	byte ptr es:[bp+OPND_SIZE], al
	les	bp, dword ptr ds:[RIGHT_OPERAND]
	mov	byte ptr es:[bp+OPND_SIZE], al
	ret
@@10:	push	ax
	call	SEGMENT_WORD_SIZE
	les	bp, dword ptr ds:[LEFT_OPERAND]
	mov	byte ptr es:[bp+OPND_SIZE], al
	les	bp, dword ptr ds:[MIDDLE_OPERAND]
	mov	byte ptr es:[bp+OPND_SIZE], al
	les	bp, dword ptr ds:[RIGHT_OPERAND]
	mov	byte ptr es:[bp+OPND_SIZE], al
	pop	ax
	jmp	ERROR_REPORT_AX

; ERROR_IMMEDIATE: "Illegal immediate" unless the operand ES:BP is a memory operand (OPNDF_MEMORY);
; the operand is then marked as memory (80h set), so the error is given once.
ERROR_IMMEDIATE:	test	byte ptr es:[bp+OPND_FLAGS], OPNDF_MEMORY
	je	@@1
	ret
@@1:	or	byte ptr es:[bp+OPND_FLAGS], OPNDF_MEMORY
	mov	ax, E_ILLEGAL_IMMEDIATE
	jmp	ERROR_REPORT_AX

; NEED_REG_OR_MEMORY: a register or memory operand: a memory operand (OPNDF_MEMORY) passes; a
; register (40h without 80h) is checked by NEED_REGISTER, into which it falls; anything else is
; "Illegal immediate" (ERROR_IMMEDIATE, which marks it memory).
NEED_REG_OR_MEMORY:	mov	al, byte ptr es:[bp+OPND_FLAGS]
	and	al, OPNDF_REGISTER+OPNDF_MEMORY
	xor	al, OPNDF_REGISTER
	jne	ERROR_IMMEDIATE

; NEED_REGISTER: the operand ES:BP must be a plain register (OPND_FLAGS exactly 40h, with no
; constant part): else, in turn, "Illegal memory reference" (OPNDF_MEMORY cleared), "Illegal
; register multiplier" (OPND_SCALE reset to 1), "Need register in expression" (no base register),
; "Too many registers in expression" (OPND_INDEX dropped) and "Illegal use of constant" (for
; OPNDF_NUMBER_IS_TEXT or OPNDF_RELOCATABLE or a nonzero value; the value, number name, relocation,
; segment and frame cleared). Callers use it on an operand that must be a register, most often the
; one for the ModR/M reg field (REGISTER_FIELD_SHIFTED follows).
NEED_REGISTER:	mov	al, byte ptr es:[bp+OPND_FLAGS]
	xor	al, OPNDF_REGISTER
	jne	@@1
	mov	ax, word ptr es:[bp+OPND_VALUE]
	or	ax, word ptr es:[bp+OPND_VALUE_HIGH]
	jne	@@6
	ret
@@1:	test	byte ptr es:[bp+OPND_FLAGS], OPNDF_MEMORY
	je	@@2
	mov	ax, E_ILLEGAL_MEMORY_REFERENCE
	call	ERROR_REPORT_AX
	and	byte ptr es:[bp+OPND_FLAGS], not OPNDF_MEMORY
@@2:	test	byte ptr es:[bp+OPND_FLAGS], OPNDF_SCALE
	je	@@3
	mov	ax, E_ILLEGAL_REGISTER_MULTIPLIER
	call	ERROR_REPORT_AX
	mov	word ptr es:[bp+OPND_SCALE], 1
	and	byte ptr es:[bp+OPND_FLAGS], not OPNDF_SCALE
@@3:	test	byte ptr es:[bp+OPND_FLAGS], OPNDF_REGISTER
	jne	@@4
	mov	ax, E_NEED_REGISTER
	call	ERROR_REPORT_AX
@@4:	test	byte ptr es:[bp+OPND_FLAGS], OPNDF_INDEX
	je	@@5
	mov	ax, E_TOO_MANY_REGISTERS
	call	ERROR_REPORT_AX
	mov	word ptr es:[bp+OPND_INDEX], 0
	and	byte ptr es:[bp+OPND_FLAGS], not OPNDF_INDEX
@@5:	test	byte ptr es:[bp+OPND_FLAGS], OPNDF_NUMBER_IS_TEXT+OPNDF_RELOCATABLE
	jne	@@6
	mov	ax, word ptr es:[bp+OPND_VALUE]
	or	ax, word ptr es:[bp+OPND_VALUE_HIGH]
	je	@@7
@@6:	mov	ax, E_ILLEGAL_USE_OF_CONSTANT
	call	ERROR_REPORT_AX
	and	byte ptr es:[bp+OPND_FLAGS], not (OPNDF_NUMBER_IS_TEXT+OPNDF_NEGATIVE+OPNDF_RELOCATABLE)
	xor	ax, ax
	mov	word ptr es:[bp+OPND_NUMBER_NAME], ax
	mov	word ptr es:[bp+OPND_VALUE], ax
	mov	word ptr es:[bp+OPND_VALUE_HIGH], ax
	mov	byte ptr es:[bp+OPND_VALUE_TOP], al
	mov	byte ptr es:[bp+OPND_RELOC], al
	mov	word ptr es:[bp+OPND_SEGMENT], ax
	mov	word ptr es:[bp+OPND_FRAME], ax
@@7:	ret

; CHECK_NO_REGISTERS, ERROR_REGISTERS_IN_VALUE, NEED_PLAIN_VALUE: an operand that must be a
; value cannot hold registers: "Illegal memory reference", "Illegal use of register".
CHECK_NO_REGISTERS:	test	byte ptr es:[bp+OPND_FLAGS], not (OPNDF_NUMBER_IS_TEXT+OPNDF_NEGATIVE+OPNDF_RELOCATABLE)
	jne	ERROR_REGISTERS_IN_VALUE
	ret
ERROR_REGISTERS_IN_VALUE:	test	byte ptr es:[bp+OPND_FLAGS], OPNDF_MEMORY
	je	@@1
	and	byte ptr es:[bp+OPND_FLAGS], not OPNDF_MEMORY
	mov	ax, E_ILLEGAL_MEMORY_REFERENCE
	call	ERROR_REPORT_AX
@@1:	test	byte ptr es:[bp+OPND_FLAGS], OPNDF_REGISTER
	je	@@2
	mov	ax, E_ILLEGAL_USE_OF_REGISTER
	call	ERROR_REPORT_AX
	and	byte ptr es:[bp+OPND_FLAGS], not (OPNDF_INDEX+OPNDF_SCALE+OPNDF_REGISTER)
	xor	ax, ax
	mov	word ptr es:[bp+OPND_BASE], ax
	mov	word ptr es:[bp+OPND_INDEX], ax
	mov	word ptr es:[bp+OPND_SCALE], 1
@@2:	ret

; FAR16_OFFSET_VALUE: the offset of a 16-bit far address (DATA_ITEM_DD and EMIT_FAR_DIRECT, before
; EMIT_FAR_16): registers are errors (ERROR_REGISTERS_IN_VALUE); the value must fit 16 bits,
; signed or unsigned (OPND_VALUE_HIGH the sign of OPND_VALUE_TOP), else "Constant too large"
; (3Fh), the value cleared. Its relocation is kept.
FAR16_OFFSET_VALUE:	test	byte ptr es:[bp+OPND_FLAGS], not (OPNDF_NUMBER_IS_TEXT+OPNDF_NEGATIVE+OPNDF_RELOCATABLE)
	jne	@@2
@@1:	mov	al, byte ptr es:[bp+OPND_VALUE_TOP]
	cbw
	cmp	ax, word ptr es:[bp+OPND_VALUE_HIGH]
	jne	@@3
	ret
@@2:	call	ERROR_REGISTERS_IN_VALUE
	jmp	@@1
@@3:	mov	ax, E_CONSTANT_TOO_LARGE
	jmp	VALUE_ERROR_AX

; WORD_ADDRESS_VALUE, DWORD_ADDRESS_VALUE: the address value of a DW item, or of a DD item given
; as a 32-bit offset (DATA_ITEM_DD under 32-bit addressing): registers are errors
; (ERROR_REGISTERS_IN_VALUE); an OPND_RELOC kind 3 becomes kind 1 (an offset) and a kind 2 loses
; its fixup; WORD_ADDRESS_VALUE then requires the value to fit 16 bits (OPND_VALUE_HIGH the sign
; of OPND_VALUE_TOP), else "Constant too large", the value cleared.
WORD_ADDRESS_VALUE:	test	byte ptr es:[bp+OPND_FLAGS], not (OPNDF_NUMBER_IS_TEXT+OPNDF_NEGATIVE+OPNDF_RELOCATABLE)
	jne	@@4
@@1:	mov	al, byte ptr es:[bp+OPND_RELOC]
	and	al, 7
	je	@@3
	cmp	al, 2
	je	@@2
	cmp	al, 3
	jne	@@3
	sub	byte ptr es:[bp+OPND_RELOC], 2
	jmp	short @@3
@@2:	and	byte ptr es:[bp+OPND_FLAGS], not OPNDF_RELOCATABLE
	xor	ax, ax
	mov	byte ptr es:[bp+OPND_RELOC], al
	mov	word ptr es:[bp+OPND_SEGMENT], ax
	mov	word ptr es:[bp+OPND_FRAME], ax
@@3:	mov	al, byte ptr es:[bp+OPND_VALUE_TOP]
	cbw
	cmp	ax, word ptr es:[bp+OPND_VALUE_HIGH]
	jne	@@5
	ret
@@4:	call	ERROR_REGISTERS_IN_VALUE
	jmp	@@1
@@5:	mov	ax, E_CONSTANT_TOO_LARGE
	jmp	VALUE_ERROR_AX
DWORD_ADDRESS_VALUE:	test	byte ptr es:[bp+OPND_FLAGS], not (OPNDF_NUMBER_IS_TEXT+OPNDF_NEGATIVE+OPNDF_RELOCATABLE)
	jne	@@4
@@1:	mov	al, byte ptr es:[bp+OPND_RELOC]
	and	al, 7
	je	@@2
	cmp	al, 2
	je	@@3
	cmp	al, 3
	jne	@@2
	sub	byte ptr es:[bp+OPND_RELOC], 2
@@2:	ret
@@3:	and	byte ptr es:[bp+OPND_FLAGS], not OPNDF_RELOCATABLE
	xor	ax, ax
	mov	byte ptr es:[bp+OPND_RELOC], al
	mov	word ptr es:[bp+OPND_SEGMENT], ax
	mov	word ptr es:[bp+OPND_FRAME], ax
	ret
@@4:	call	ERROR_REGISTERS_IN_VALUE
	jmp	@@1

; NEED_ABSOLUTE: a value with no registers that is not relocatable: else "Relative quantity
; illegal".
NEED_ABSOLUTE:	test	byte ptr es:[bp+OPND_FLAGS], not (OPNDF_NUMBER_IS_TEXT+OPNDF_NEGATIVE+OPNDF_RELOCATABLE)
	jne	@@2
@@1:	test	byte ptr es:[bp+OPND_FLAGS], OPNDF_RELOCATABLE
	jne	@@3
	ret
@@2:	call	ERROR_REGISTERS_IN_VALUE
	jmp	@@1
@@3:	mov	ax, E_RELATIVE_ILLEGAL
	call	ERROR_REPORT_AX
	jmp	short CLEAR_RELOCATION

; VALUE_BY_SIZE: the operand ES:BP's constant checked by its size: WORD_VALUE for a word,
; BYTE_VALUE for a byte; any other size (a doubleword) gets no range check, only
; NEED_PLAIN_VALUE, into which it falls.
VALUE_BY_SIZE:	mov	al, byte ptr es:[bp+OPND_SIZE]
	cmp	al, TC_WORD
	je	WORD_VALUE
	cmp	al, TC_BYTE
	je	BYTE_VALUE
; NEED_PLAIN_VALUE: a value operand holds no registers: else "Illegal memory reference" or
; "Illegal use of register" (ERROR_REGISTERS_IN_VALUE) and the register parts dropped; then, falling
; into RELOC_TO_OFFSET, an OPND_RELOC kind 3 becomes kind 1 and a kind 2 loses its fixup.
NEED_PLAIN_VALUE:	test	byte ptr es:[bp+OPND_FLAGS], not (OPNDF_NUMBER_IS_TEXT+OPNDF_NEGATIVE+OPNDF_RELOCATABLE)
	jne	ERROR_REGISTERS_CLEAR
; RELOC_TO_OFFSET: a value's relocation reduced to what a value keeps: the operand ES:BP's
; OPND_RELOC kind 3 (as TERM_LOCATION makes) becomes kind 1 (as OFFSET makes), a kind 2 loses its
; fixup (CLEAR_RELOCATION), other kinds are kept; the register parts are not touched here.
RELOC_TO_OFFSET:	mov	al, byte ptr es:[bp+OPND_RELOC]
	and	al, 7
	je	CLEAR_RELOCATION_RET
	cmp	al, 2
	je	CLEAR_RELOCATION
	cmp	al, 3
	jne	CLEAR_RELOCATION_RET
	sub	byte ptr es:[bp+OPND_RELOC], 2
	jmp	short CLEAR_RELOCATION_RET
; CLEAR_RELOCATION: the operand ES:BP loses its fixup (+4 bit 4, +1, the segment and
; frame at +1Ah, +18h cleared).
CLEAR_RELOCATION:	and	byte ptr es:[bp+OPND_FLAGS], not OPNDF_RELOCATABLE
	xor	ax, ax
	mov	byte ptr es:[bp+OPND_RELOC], al
	mov	word ptr es:[bp+OPND_SEGMENT], ax
	mov	word ptr es:[bp+OPND_FRAME], ax
; CLEAR_RELOCATION_RET: return: the RET that ends CLEAR_RELOCATION, a jump target for
; RELOC_TO_OFFSET.
CLEAR_RELOCATION_RET:	ret
; ERROR_REGISTERS_CLEAR: ERROR_REGISTERS_IN_VALUE ("Illegal memory reference", 1Eh, for a memory
; reference; "Illegal use of register", 19h, for a register, whose parts are dropped), then
; RELOC_TO_OFFSET.
ERROR_REGISTERS_CLEAR:	call	ERROR_REGISTERS_IN_VALUE
	jmp	RELOC_TO_OFFSET
WORD_VALUE:	call	NEED_PLAIN_VALUE
	cmp	word ptr es:[bp+OPND_SYMBOL], 0
	jne	@@1
	mov	al, byte ptr es:[bp+OPND_VALUE_TOP]
	cbw
	cmp	ax, word ptr es:[bp+OPND_VALUE_HIGH]
	jne	ERROR_TOO_LARGE
@@1:	ret
BYTE_VALUE:	call	NEED_PLAIN_VALUE
	mov	al, byte ptr es:[bp+OPND_RELOC]
	and	al, 7
	je	@@2
	cmp	al, 4
	je	@@1
	cmp	al, 1
	jne	@@2
	sub	byte ptr es:[bp+OPND_RELOC], 0FCh
	jmp	short @@2
@@1:	mov	ax, E_GROUP_OR_SEGMENT_ILLEGAL
	call	ERROR_REPORT_AX_CLEAR
@@2:	cmp	word ptr es:[bp+OPND_SYMBOL], 0
	jne	ERROR_TOO_LARGE_RET
	mov	al, byte ptr es:[bp+OPND_VALUE_TOP]
	cbw
	cmp	ax, word ptr es:[bp+OPND_VALUE_HIGH]
	jne	ERROR_TOO_LARGE
	cmp	al, byte ptr es:[bp+OPND_VALUE+1h]
	je	ERROR_TOO_LARGE_RET
; ERROR_TOO_LARGE: "Constant too large" (3Fh), the value cleared (VALUE_ERROR).
ERROR_TOO_LARGE:	mov	ax, E_CONSTANT_TOO_LARGE
	jmp	VALUE_ERROR_AX
; ERROR_TOO_LARGE_RET: the return shared by BYTE_VALUE's paths (the value fits, or is a forward
; reference).
ERROR_TOO_LARGE_RET:	ret

; ESC_OPCODE_VALUE: ESC's first operand: a constant (not relative) that fits the opcode field.
ESC_OPCODE_VALUE:	call	NEED_PLAIN_VALUE
	test	byte ptr es:[bp+OPND_FLAGS], OPNDF_RELOCATABLE
	je	@@1
	mov	ax, E_RELATIVE_ILLEGAL
	call	ERROR_REPORT_AX_CLEAR
@@1:	cmp	word ptr es:[bp+OPND_SYMBOL], 0
	jne	@@3
	mov	al, byte ptr es:[bp+OPND_VALUE_TOP]
	cbw
	cmp	ax, word ptr es:[bp+OPND_VALUE_HIGH]
	jne	@@2
	cmp	al, byte ptr es:[bp+OPND_VALUE+1]
	jne	@@2
	xor	al, byte ptr es:[bp+OPND_VALUE]
	and	al, 0C0h
	je	@@3
@@2:	mov	ax, E_CONSTANT_TOO_LARGE
	jmp	VALUE_ERROR_AX
@@3:	ret

; FPU_REGISTER_NUMBER: an ST(i) operand's number (0-7).
FPU_REGISTER_NUMBER:	call	NEED_PLAIN_VALUE
	test	byte ptr es:[bp+OPND_FLAGS], OPNDF_RELOCATABLE
	je	@@1
	mov	ax, E_RELATIVE_ILLEGAL
	call	ERROR_REPORT_AX_CLEAR
@@1:	cmp	word ptr es:[bp+OPND_SYMBOL], 0
	jne	@@3
	mov	al, byte ptr es:[bp+OPND_VALUE_TOP]
	cbw
	cmp	ax, word ptr es:[bp+OPND_VALUE_HIGH]
	jne	@@2
	cmp	al, byte ptr es:[bp+OPND_VALUE+1]
	jne	@@2
	xor	al, byte ptr es:[bp+OPND_VALUE]
	and	al, 0F8h
	je	@@3
@@2:	mov	ax, E_CONSTANT_TOO_LARGE
	jmp	VALUE_ERROR_AX
@@3:	ret

; JUMP_DISP_8, JUMP_DISP_16, JUMP_DISP_32: a relative jump's displacement to the target: checked to
; fit a byte, made for a 16-bit or a 32-bit field (CS assumed to the target's segment).
JUMP_DISP_8:	call	CHECK_NO_REGISTERS
	mov	al, byte ptr es:[bp+OPND_RELOC]
	and	al, 7
	je	@@1
	mov	byte ptr es:[bp+OPND_RELOC], 0Dh
	call	CHECK_CS_ASSUME
	call	OPERAND_FRAME
	test	byte ptr es:[bp+OPND_RELOC], 8
	jne	@@4
@@1:	cmp	word ptr es:[bp+OPND_SYMBOL], 0
	jne	@@2
	mov	al, byte ptr es:[bp+OPND_VALUE]
	cbw
	cwd
	cmp	ah, byte ptr es:[bp+OPND_VALUE+1h]
	jne	@@3
	cmp	dx, word ptr es:[bp+OPND_VALUE_HIGH]
	jne	@@3
	xor	ah, byte ptr es:[bp+OPND_VALUE_TOP]
	jne	@@3
@@2:	ret
@@3:	mov	ax, 7Fh
	jmp	ERROR_JUMP_OUT_OF_RANGE
@@4:	call	PLUS_LOCATION
	xor	ax, ax
	add	word ptr es:[bp+OPND_VALUE], 2
	adc	word ptr es:[bp+OPND_VALUE_HIGH], ax
	adc	byte ptr es:[bp+OPND_VALUE_TOP], al
	cmp	word ptr es:[bp+OPND_SYMBOL], ax
	jne	@@2
	cmp	byte ptr es:[bp+OPND_VALUE+1h], al
	jne	@@5
	cmp	word ptr es:[bp+OPND_VALUE_HIGH], ax
	jne	@@5
	cmp	byte ptr es:[bp+OPND_VALUE_TOP], al
	jne	@@5
	ret
@@5:	mov	ax, E_JUMP_OUT_OF_RANGE
	jmp	ERROR_REPORT_AX
JUMP_DISP_16:	call	CHECK_NO_REGISTERS
	mov	al, byte ptr es:[bp+OPND_RELOC]
	and	al, 7
	je	@@1
	and	byte ptr es:[bp+OPND_RELOC], 0F8h
	or	byte ptr es:[bp+OPND_RELOC], 9
	call	CHECK_CS_ASSUME
	call	OPERAND_FRAME
	test	byte ptr es:[bp+OPND_RELOC], 8
	jne	@@4
@@1:	cmp	word ptr es:[bp+OPND_SYMBOL], 0
	jne	@@2
	mov	al, byte ptr es:[bp+OPND_VALUE_TOP]
	cbw
	cmp	ax, word ptr es:[bp+OPND_VALUE_HIGH]
	jne	@@3
@@2:	ret
@@3:	mov	ax, 7FFFh
	jmp	ERROR_JUMP_OUT_OF_RANGE
@@4:	call	PLUS_LOCATION
	xor	ax, ax
	add	word ptr es:[bp+OPND_VALUE], 3
	adc	word ptr es:[bp+OPND_VALUE_HIGH], ax
	adc	byte ptr es:[bp+OPND_VALUE_TOP], al
	cmp	word ptr es:[bp+OPND_VALUE_HIGH], ax
	jne	@@5
	cmp	byte ptr es:[bp+OPND_VALUE_TOP], al
	jne	@@5
	ret
@@5:	mov	ax, E_JUMP_OUT_OF_RANGE
	jmp	ERROR_REPORT_AX
; JUMP_DISP_32: a relative jump's 32-bit displacement: a relocatable target is made a self-relative
; fixup (OPND_RELOC kind 1 with bit 3 set; CHECK_CS_ASSUME, OPERAND_FRAME), and when the fixup stays
; (OPND_RELOC bit 3 still set) the location counter plus 5 is added back to the value; otherwise the
; value is left as it is. There is no range check.
JUMP_DISP_32:	call	CHECK_NO_REGISTERS
	mov	al, byte ptr es:[bp+OPND_RELOC]
	and	al, 7
	je	@@1
	and	byte ptr es:[bp+OPND_RELOC], 0F8h
	or	byte ptr es:[bp+OPND_RELOC], 9
	call	CHECK_CS_ASSUME
	call	OPERAND_FRAME
	test	byte ptr es:[bp+OPND_RELOC], 8
	je	@@1
	call	PLUS_LOCATION
	add	word ptr es:[bp+OPND_VALUE], 5
	adc	word ptr es:[bp+OPND_VALUE_HIGH], 0
	adc	byte ptr es:[bp+OPND_VALUE_TOP], 0
@@1:	ret

; CHECK_CS_ASSUME: a code target's frame from CS's ASSUME: the operand ES:BP's OPND_FRAME becomes
; the segment CS is assumed to (no comparison with the target's own segment is made here); when CS's
; value is an undefined symbol it becomes the operand's OPND_SYMBOL (NOTE_UNDEFINED), and when CS is
; assumed to nothing relocatable it is "CS not correctly assumed"; in both cases the operand's
; relocation is dropped.
CHECK_CS_ASSUME:	push	cx
	push	es
	push	bp
	mov	ax, word ptr ds:[REG_CS]
	call	far ptr HANDLE_ADDRESS
	call	SYMBOL_CURRENT_VALUE
	call	far ptr HANDLE_ADDRESS
	mov	bx, word ptr es:[bp+OPND_SYMBOL]
	and	bx, bx
	je	@@1
	pop	bp
	pop	es
	mov	word ptr es:[bp+OPND_SYMBOL], bx
	call	NOTE_UNDEFINED
	pop	cx
	jmp	short @@3
@@1:	test	byte ptr es:[bp+OPND_FLAGS], OPNDF_RELOCATABLE
	je	@@2
	mov	ax, word ptr es:[bp+OPND_SEGMENT]
	pop	bp
	pop	es
	pop	cx
	mov	word ptr es:[bp+OPND_FRAME], ax
	ret
@@2:	pop	bp
	pop	es
	mov	cx, E_CS_WRONGLY_ASSUMED
	call	ERROR_REPORT
	pop	cx
@@3:	and	byte ptr es:[bp+OPND_FLAGS], not OPNDF_RELOCATABLE
	xor	ax, ax
	mov	word ptr es:[bp+OPND_FRAME], ax
	mov	word ptr es:[bp+OPND_SEGMENT], ax
	mov	byte ptr es:[bp+OPND_RELOC], al
	ret

; OPERAND_TYPE_SIZE: an operand with no size takes its pending PTR size and type (OPND_PTR_SIZE
; without 80h, OPND_PTR_TYPE, when OPSTF_PTR_TYPE is set, which is cleared; not with MODEF_IDEAL);
; carry when it still has none.
OPERAND_TYPE_SIZE:	cmp	byte ptr es:[bp+OPND_SIZE], TC_NONE
	jne	@@2
	test	word ptr ds:[MODE_FLAGS], MODEF_IDEAL
	jne	@@1
	test	byte ptr es:[bp+OPND_STATE], OPSTF_PTR_TYPE
	je	@@1
	and	byte ptr es:[bp+OPND_STATE], not OPSTF_PTR_TYPE
	mov	al, byte ptr es:[bp+OPND_PTR_SIZE]
	and	al, 7Fh
	mov	byte ptr es:[bp+OPND_SIZE], al
	mov	ax, word ptr es:[bp+OPND_PTR_TYPE]
	mov	word ptr es:[bp+OPND_TYPE], ax
	jne	@@2
@@1:	stc
@@2:	ret

; CONSTANT_SIZE: an operand's size, carry when it has none: its own or PTR size
; (OPERAND_TYPE_SIZE), else, outside Ideal mode, for a constant with no register and no undefined
; symbol, one from its value: a doubleword when it needs 32 bits; outside .386 a word when it
; needs 16 bits, and a byte only for a relocatable of OPND_RELOC kind 5 or 6. A value that fits a
; byte otherwise, or (under .386) fits 16 bits, gets no size.
CONSTANT_SIZE:	call	OPERAND_TYPE_SIZE
	jae	@@2
	test	word ptr ds:[MODE_FLAGS], MODEF_IDEAL
	jne	@@3
	test	byte ptr es:[bp+OPND_FLAGS], OPNDF_REGISTER
	jne	@@3
	cmp	word ptr es:[bp+OPND_SYMBOL], 0
	jne	@@3
	mov	al, byte ptr es:[bp+OPND_VALUE_TOP]
	cbw
	cmp	ax, word ptr es:[bp+OPND_VALUE_HIGH]
	mov	ah, 3
	jne	@@1
	test	word ptr ds:[MODE_FLAGS], MODEF_P386
	jne	@@3
	cmp	al, byte ptr es:[bp+OPND_VALUE+1h]
	mov	ah, 2
	jne	@@1
	test	byte ptr es:[bp+OPND_FLAGS], OPNDF_RELOCATABLE
	je	@@3
	mov	ah, 1
	mov	al, byte ptr es:[bp+OPND_RELOC]
	and	al, 7
	cmp	al, 5
	je	@@1
	cmp	al, 6
	jne	@@3
@@1:	mov	byte ptr es:[bp+OPND_SIZE], ah
@@2:	clc
	ret
@@3:	stc
	ret

; MINUS_LOCATION, PLUS_LOCATION: subtract the location counter from the operand's value (or add
; it).
MINUS_LOCATION:	call	CURRENT_LOCATION
	sub	word ptr es:[bp+OPND_VALUE], ax
	sbb	word ptr es:[bp+OPND_VALUE_HIGH], dx
	sbb	byte ptr es:[bp+OPND_VALUE_TOP], 0
	ret
PLUS_LOCATION:	call	CURRENT_LOCATION
	add	word ptr es:[bp+OPND_VALUE], ax
	adc	word ptr es:[bp+OPND_VALUE_HIGH], dx
	adc	byte ptr es:[bp+OPND_VALUE_TOP], 0
	ret

; VALUE_EQUALS_AX: carry clear (and zero flag) when the operand ES:BP is the known constant AX: no
; undefined symbol, not relocatable, OPND_VALUE equal to AX; carry otherwise.
VALUE_EQUALS_AX:	cmp	word ptr es:[bp+OPND_SYMBOL], 0
	jne	@@1
	test	byte ptr es:[bp+OPND_FLAGS], OPNDF_RELOCATABLE
	jne	@@1
	cmp	ax, word ptr es:[bp+OPND_VALUE]
	jne	@@1
	ret
@@1:	stc
	ret

; IS_DISP8: carry unless the operand is a known constant that fits a sign-extended byte.
IS_DISP8:	cmp	word ptr es:[bp+OPND_SYMBOL], 0
	jne	RETURN_CARRY
	test	byte ptr es:[bp+OPND_FLAGS], OPNDF_RELOCATABLE
	jne	RETURN_CARRY
	mov	al, byte ptr es:[bp+OPND_VALUE]
	cbw
	cmp	ah, byte ptr es:[bp+OPND_VALUE+1h]
	jne	RETURN_CARRY
	ret

; IS_SIGNED_BYTE: carry clear (and zero flag) when the operand is a known constant that fits a
; sign-extended byte (under .386 its high word checked too); carry otherwise.
IS_SIGNED_BYTE:	cmp	word ptr es:[bp+OPND_SYMBOL], 0
	jne	RETURN_CARRY
	test	byte ptr es:[bp+OPND_FLAGS], OPNDF_RELOCATABLE
	jne	RETURN_CARRY
	mov	al, byte ptr es:[bp+OPND_VALUE]
	cbw
	cmp	ah, byte ptr es:[bp+OPND_VALUE+1h]
	jne	RETURN_CARRY
	test	word ptr ds:[MODE_FLAGS], MODEF_P386
	jne	@@1
	ret
@@1:	cwd
	cmp	dx, word ptr es:[bp+OPND_VALUE_HIGH]
	jne	RETURN_CARRY
	ret
; RETURN_CARRY: carry (and zero flag clear): the operand is not a known signed-byte constant.
RETURN_CARRY:	stc
	ret

; JUMP_WITHIN_SEGMENT, SHORT_JUMP_REACHES: JUMP_WITHIN_SEGMENT: no carry when a jump to a far
; label (a JMP or CALL, or a LOOP or conditional jump that JUMPS expands) can be made near: with
; SMART (MODEF_SMART; ENC_JMP enters past that test when MODEF_NOQUIRKS is clear), a target
; with no undefined symbol whose frame is the segment CS is assumed to (in Ideal mode: whose frame
; and the current segment have one outermost frame symbol); carry otherwise. SHORT_JUMP_REACHES:
; no carry when a two-byte short jump reaches the target: no undefined symbol, a constant or an
; address (OPND_RELOC kind 1 to 3) in the current segment, whose distance from the location
; counter plus 2 fits a signed byte; carry otherwise, for the near form.
JUMP_WITHIN_SEGMENT:	test	word ptr ds:[MODE_FLAGS], MODEF_SMART
	je	@@1
JUMP_WITHIN_SEGMENT_ANY	label	near	; JUMP_WITHIN_SEGMENT without the MODEF_SMART test (a routine BX)
	cmp	word ptr es:[bp+OPND_SYMBOL], 0
	jne	@@1
	mov	ax, word ptr ds:[CURRENT_SEGMENT]
	test	word ptr ds:[MODE_FLAGS], MODEF_IDEAL
	jne	@@2
	test	byte ptr es:[bp+OPND_FLAGS], OPNDF_RELOCATABLE
	je	@@1
	push	es
	push	bp
	push	cx
	mov	ax, word ptr ds:[REG_CS]
	call	far ptr HANDLE_ADDRESS
	call	SYMBOL_CURRENT_VALUE
	call	far ptr HANDLE_ADDRESS
	mov	ax, word ptr es:[bp+OPND_SEGMENT]
	test	byte ptr es:[bp+OPND_FLAGS], OPNDF_RELOCATABLE
	pop	cx
	pop	bp
	pop	es
	je	@@1
	mov	dx, ax
	mov	ax, word ptr es:[bp+OPND_FRAME]
	and	ax, ax
	je	@@1
	cmp	ax, dx
	jne	@@1
	ret
@@1:	stc
	ret
@@2:	and	ax, ax
	je	@@1
	mov	dx, ax
	mov	ax, word ptr es:[bp+OPND_FRAME]
	and	ax, ax
	je	@@1
	push	es
	push	bp
	call	far ptr HANDLE_ADDRESS
	call	OUTERMOST_SEGMENT
	call	SEGMENT_FRAME_SYMBOL
	xchg	ax, dx
	call	far ptr HANDLE_ADDRESS
	call	OUTERMOST_SEGMENT
	call	SEGMENT_FRAME_SYMBOL
	pop	bp
	pop	es
	cmp	ax, dx
	jne	@@1
	ret
SHORT_JUMP_REACHES:	cmp	word ptr es:[bp+OPND_SYMBOL], 0
	jne	@@4
	test	byte ptr es:[bp+OPND_FLAGS], OPNDF_RELOCATABLE
	je	@@2
	mov	al, byte ptr es:[bp+OPND_RELOC]
	and	al, 7
	cmp	al, 3
	je	@@1
	cmp	al, 2
	je	@@1
	cmp	al, 1
	jne	@@4
@@1:	mov	ax, word ptr ds:[CURRENT_SEGMENT]
	cmp	ax, word ptr es:[bp+OPND_SEGMENT]
	jne	@@4
@@2:	mov	ax, word ptr ds:[LOCATION_COUNTER]
	mov	dx, word ptr ds:[LOCATION_COUNTER+2]
	mov	bx, word ptr es:[bp+OPND_VALUE]
	sub	bx, ax
	mov	ax, bx
	mov	bx, word ptr es:[bp+OPND_VALUE_HIGH]
	sbb	bx, dx
	sub	ax, 2
	sbb	bx, 0
	and	bx, bx
	je	@@3
	cmp	bx, -1
	jne	@@4
@@3:	cmp	ah, bl
	jne	@@4
	xor	bl, al
	and	bl, 80h
	je	@@5
@@4:	stc
@@5:	ret

; SOURCE_IS_IMMEDIATE: ES:BP = the right operand; carry unless it is an immediate: no carry for an
; operand with no register or memory bits (OPNDF_REGISTER+OPNDF_MEMORY clear) and OPND_SIZE bit 7
; clear, with the warning "Constant assumed to mean immediate constant" (E_BRACKETS_IGNORED) when
; OPSTF_BRACKETS and WARNF_PQK are set; no carry also for OPND_SIZE exactly 80h with an undefined
; symbol when the left operand is a memory operand (ES:BP is then the left operand).
SOURCE_IS_IMMEDIATE:	les	bp, dword ptr ds:[RIGHT_OPERAND]
	mov	al, byte ptr es:[bp+OPND_FLAGS]
	test	al, OPNDF_REGISTER+OPNDF_MEMORY
	jne	@@1
	test	byte ptr es:[bp+OPND_SIZE], TC_TYPED
	je	@@3
	cmp	byte ptr es:[bp+OPND_SIZE], TC_TYPED
	jne	@@1
	cmp	word ptr es:[bp+OPND_SYMBOL], 0
	je	@@1
	les	bp, dword ptr ds:[LEFT_OPERAND]
	test	byte ptr es:[bp+OPND_FLAGS], OPNDF_MEMORY
	jne	@@2
@@1:	stc
@@2:	ret
@@3:	test	byte ptr es:[bp+OPND_STATE], OPSTF_BRACKETS
	je	@@2
	test	word ptr ds:[WARNING_FLAGS], WARNF_PQK
	je	@@2
	mov	ax, E_BRACKETS_IGNORED+ERRF_WARNING
	call	ERROR_REPORT_AX
	clc
	ret

; IS_32BIT_OPERAND, OPERAND_ADDRESS_SIZE, IS_32BIT_ADDRESSING, EMIT_ADSIZE: under .386 (MODEF_P386):
; IS_32BIT_OPERAND gives carry when the operand ES:BP is 32-bit (OPSTF_ADDR32 forces 32,
; OPSTF_ADDR16 forces 16, else the current segment's USE32); OPERAND_ADDRESS_SIZE gives AL = the
; bytes of the offset plus one when a size prefix is needed: 2 (16-bit in a 16-bit segment), 3
; (16-bit in a USE32 segment), 4 (32-bit in a USE32 segment) or 5 (32-bit in a 16-bit segment), for
; the lengths of jumps (EMIT_RELATIVE_JUMP, LOOP_EMIT, ENC_JCC_BODY); IS_32BIT_ADDRESSING gives
; carry when the operand's addressing is 32-bit; EMIT_ADSIZE emits the address-size prefix it needs.
; Outside .386 all are 16-bit.
IS_32BIT_OPERAND:	test	word ptr ds:[MODE_FLAGS], MODEF_P386
	jne	@@1
	ret
@@1:	mov	al, byte ptr es:[bp+OPND_STATE]
	test	al, OPSTF_ADDR32
	jne	@@2
	test	al, OPSTF_ADDR16
	jne	@@3
	mov	ax, word ptr ds:[CURRENT_SEGMENT]
	and	ax, ax
	je	@@3
	call	SEGMENT_USE32_FLAG
	je	@@3
@@2:	stc
@@3:	ret
OPERAND_ADDRESS_SIZE:	test	word ptr ds:[MODE_FLAGS], MODEF_P386
	je	@@4
	mov	al, byte ptr es:[bp+OPND_STATE]
	test	al, OPSTF_ADDR32
	jne	@@3
	test	al, OPSTF_ADDR16
	jne	@@4
@@1:	mov	ax, word ptr ds:[CURRENT_SEGMENT]
	and	ax, ax
	je	@@2
	call	SEGMENT_USE32_FLAG
	je	@@2
	mov	al, 4
	ret
@@2:	mov	al, 2
	ret
@@3:	call	@@1
	cmp	al, 4
	je	@@5
	mov	al, 5
	ret
@@4:	call	@@1
	cmp	al, 2
	je	@@5
	mov	al, 3
@@5:	ret
IS_32BIT_ADDRESSING:	test	word ptr ds:[MODE_FLAGS], MODEF_P386
	jne	@@1
	ret
@@1:	mov	al, byte ptr es:[bp+OPND_STATE]
	and	al, 0Ch
	je	@@2
	test	al, 4
	je	@@4
	test	al, 8
	je	@@5
	mov	al, byte ptr es:[bp+OPND_FLAGS]
	test	al, OPNDF_REGISTER
	je	@@4
	mov	bx, word ptr es:[bp+OPND_BASE]
	sub	bx, word ptr ds:[FIRST_REGISTER_SYMBOL]
	cmp	bx, 3Ch
	ret
@@2:	test	byte ptr es:[bp+OPND_FLAGS], OPNDF_MEMORY
	je	@@3
	cmp	word ptr es:[bp+OPND_SYMBOL], 0
	jne	@@3
	mov	al, byte ptr es:[bp+OPND_VALUE_TOP]
	cbw
	cmp	word ptr es:[bp+OPND_VALUE_HIGH], ax
	jne	@@4
	ret
@@3:	mov	ax, word ptr ds:[CURRENT_SEGMENT]
	and	ax, ax
	je	@@5
	call	SEGMENT_USE32_FLAG
	je	@@5
@@4:	stc
@@5:	ret

; SEGMENT_WORD_SIZE: AL = the current segment's word size code (2, or 3 in a USE32 segment).
SEGMENT_WORD_SIZE:	mov	ax, word ptr ds:[CURRENT_SEGMENT]
	and	ax, ax
	je	@@1
	call	SEGMENT_USE32_FLAG
	je	@@1
	mov	al, 3
	ret
@@1:	mov	al, 2
	ret
EMIT_ADSIZE:	call	IS_32BIT_ADDRESSING
	jb	EMIT_ADSIZE_32

; EMIT_ADSIZE_16, EMIT_ADSIZE_32: the address-size prefix (67h) when the address size differs
; from the segment's.
EMIT_ADSIZE_16:	mov	ax, word ptr ds:[CURRENT_SEGMENT]
	and	ax, ax
	je	@@1
	call	SEGMENT_USE32_FLAG
	je	@@1
	mov	al, 67h
	jmp	EMIT_SIZE_PREFIX_BYTE
@@1:	ret
EMIT_ADSIZE_32:	mov	ax, word ptr ds:[CURRENT_SEGMENT]
	and	ax, ax
	je	@@1
	call	SEGMENT_USE32_FLAG
	jne	@@2
@@1:	mov	al, 67h
	jmp	EMIT_SIZE_PREFIX_BYTE
@@2:	ret
	even
; EMIT_OPERAND_SIZE: the operand-size prefix by the operand ES:BP's size: EMIT_OPSIZE_32 for a
; doubleword (3), EMIT_OPSIZE_16 for a word (2), else nothing.
EMIT_OPERAND_SIZE:	mov	al, byte ptr es:[bp+OPND_SIZE]
	cmp	al, TC_DWORD
	je	EMIT_OPSIZE_32
	cmp	al, TC_WORD
	je	EMIT_OPSIZE_16
	ret

; EMIT_OPSIZE_16, EMIT_OPSIZE_32: the operand-size prefix (66h) when a word (or doubleword) operand
; differs from the segment's size; EMIT_OPERAND_SIZE picks by the operand ES:BP.
EMIT_OPSIZE_16:	mov	ax, word ptr ds:[CURRENT_SEGMENT]
	and	ax, ax
	je	@@1
	call	SEGMENT_USE32_FLAG
	je	@@1
	mov	al, 66h
	jmp	EMIT_SIZE_PREFIX_BYTE
@@1:	ret
EMIT_OPSIZE_32:	mov	ax, word ptr ds:[CURRENT_SEGMENT]
	and	ax, ax
	je	@@1
	call	SEGMENT_USE32_FLAG
	je	@@1
	ret
@@1:	mov	al, 66h
	jmp	EMIT_SIZE_PREFIX_BYTE

; EMIT_SEGMENT_PREFIX: the prefixes a memory operand ES:BP needs before its opcode: the segment
; override prefix (SEGMENT_PREFIXES, EMIT_OVERRIDE_BYTE) when CHECK_SEGMENT_OVERRIDE gives a
; register, then the address-size prefix (EMIT_ADSIZE); nothing for an operand that is not memory. A
; CS override on an instruction that writes its destination (DEST_WRITTEN_FLAG) also gives the
; warning "CS override in protected mode" (E_CS_OVERRIDE_PROTECTED_MODE) when that warning
; (WARNF_PRO) and MODEF_PRIVILEGED are on.
EMIT_SEGMENT_PREFIX:	call	CHECK_SEGMENT_OVERRIDE
	jne	@@2
	test	byte ptr es:[bp+OPND_FLAGS], OPNDF_MEMORY
	je	@@1
	jmp	EMIT_ADSIZE
@@1:	ret
@@2:	call	REGISTER_NUMBER
	sub	al, 8
	cmp	al, 1
	je	@@4
@@3:	mov	bx, SEGMENT_PREFIXES
	xlat
	call	EMIT_OVERRIDE_BYTE
	jmp	EMIT_ADSIZE
@@4:	test	word ptr ds:[WARNING_FLAGS], WARNF_PRO
	je	@@3
	cmp	byte ptr ds:[DEST_WRITTEN_FLAG], 0
	je	@@3
	test	word ptr ds:[MODE_FLAGS], MODEF_PRIVILEGED
	je	@@3
	push	cx
	mov	cx, E_CS_OVERRIDE_PROTECTED_MODE+ERRF_WARNING
	call	ERROR_REPORT
	pop	cx
	jmp	@@3

; CHECK_SEGMENT_OVERRIDE: AX = the segment register whose override the memory operand ES:BP needs,
; zero flag clear; AX 0 with zero flag when none is needed (OPERAND_SEGMENT's register is the one
; its base register implies, OPERAND_BASE_SEGMENT); for an operand that is not memory it returns at
; once with zero flag, AX unchanged. "Can't address with currently ASSUMEd segment registers" when
; no register reaches it, "Can't override ES segment" when the default register
; (DEFAULT_SEGMENT_REG) is ES; AX 0 with zero flag after either.
CHECK_SEGMENT_OVERRIDE:	test	byte ptr es:[bp+OPND_FLAGS], OPNDF_MEMORY
	jne	@@1
	ret
@@1:	call	OPERAND_SEGMENT
	and	ax, ax
	je	@@3
	push	ax
	call	OPERAND_BASE_SEGMENT
	pop	bx
	xchg	ax, bx
	cmp	ax, bx
	je	@@4
	mov	bx, word ptr ds:[DEFAULT_SEGMENT_REG]
	cmp	bx, word ptr ds:[REG_ES]
	je	@@2
	ret
@@2:	mov	ax, E_CANT_OVERRIDE_ES
	call	ERROR_REPORT_AX
	xor	ax, ax
	ret
@@3:	mov	ax, E_NOT_REACHED_BY_ASSUME
	call	ERROR_REPORT_AX
@@4:	xor	ax, ax
	ret

; OPERAND_SEGMENT: AX = the segment register that reaches the memory operand ES:BP, zero flag when
; none (AX 0): its override; else, when its frame is not a segment or group, the one its base
; register implies (OPERAND_BASE_SEGMENT); else by ASSUME: that implied register if its ASSUME
; reaches the operand, then the first 4, or under .386 6, register symbols of SEGMENT_SYMBOLS; an
; ASSUME to an undefined symbol may make the operand refer to it (OPND_SYMBOL, LINEF_FORWARD_REF).
; On the way the operand's relocation is made an offset: OPND_RELOC kind 3 becomes kind 1 (then
; OPERAND_FRAME), kind 2 loses its fixup.
OPERAND_SEGMENT:	push	cx
	mov	bx, word ptr es:[bp+OPND_OVERRIDE]
	and	bx, bx
	je	@@3
	push	es
	push	bp
	mov	ax, bx
	call	far ptr HANDLE_ADDRESS
	call	SYMBOL_CURRENT_VALUE
	call	far ptr HANDLE_ADDRESS
	cmp	word ptr es:[bp+OPND_SYMBOL], 0
	pop	bp
	pop	es
	jne	@@1
	call	SEGREG_REACHES_OPERAND
@@1:	mov	bx, word ptr es:[bp+OPND_OVERRIDE]
	jmp	@@22
@@2:	call	OPERAND_BASE_SEGMENT
	mov	bx, ax
	jmp	@@22
@@3:	mov	ax, word ptr es:[bp+OPND_FRAME]
	and	ax, ax
	je	@@2
	call	IS_EXTERNAL_SYMBOL
	jne	@@2
	call	OPERAND_BASE_SEGMENT
	push	es
	push	bp
	call	far ptr HANDLE_ADDRESS
	call	SYMBOL_CURRENT_VALUE
	mov	di, ax
	call	far ptr HANDLE_ADDRESS
	mov	bx, word ptr es:[bp+OPND_SYMBOL]
	pop	bp
	pop	es
	and	bx, bx
	je	@@4
	jmp	@@13
@@4:	call	SEGREG_REACHES_OPERAND
	je	@@2
	cmp	word ptr es:[bp+OPND_SYMBOL], 0
	jne	@@12
	xor	di, di
	mov	cx, 6
	test	word ptr ds:[MODE_FLAGS], MODEF_P386
	jne	@@5
	mov	cx, 4
@@5:	mov	bx, SEGMENT_SYMBOLS
@@6:	mov	ax, word ptr [bx]
	call	IS_REGISTER_SYMBOL
	jne	@@9
	push	bx
	push	cx
	push	di
	push	es
	push	bp
	call	far ptr HANDLE_ADDRESS
	call	SYMBOL_CURRENT_VALUE
	push	ax
	call	far ptr ADDRESS_HANDLE
	mov	di, ax
	pop	ax
	call	far ptr HANDLE_ADDRESS
	cmp	word ptr es:[bp+OPND_SYMBOL], 0
	pop	bp
	pop	es
	jne	@@7
	call	SEGREG_REACHES_OPERAND
	pop	di
	jne	@@8
	pop	cx
	pop	bx
	mov	bx, word ptr [bx]
	jmp	@@22
@@7:	pop	ax
@@8:	pop	cx
	pop	bx
@@9:	add	bx, 2
	loop	@@6
	and	di, di
	je	@@16
	test	byte ptr ds:[PASS_FLAGS], PASSF_LISTONLY+PASSF_REPLAY+PASSF_SECOND
	jne	@@16
	mov	word ptr es:[bp+OPND_SYMBOL], di
	or	byte ptr ds:[LINE_STATUS_FLAGS], LINEF_FORWARD_REF
@@10:	xor	bx, bx
	mov	ax, word ptr ds:[DEFAULT_SEGMENT_REG]
	cmp	ax, word ptr ds:[REG_ES]
	jne	@@11
	db	0E9h	; jmp near ptr @@22: a forward jump TASM would make short (EBh, nop), the displacement an expression
	dw	@@22-($+2)
@@11:	mov	bx, di
	jmp	short @@22
@@12:	mov	di, word ptr ds:[REG_CS]
	jmp	@@10
@@13:	test	byte ptr ds:[PASS_FLAGS], PASSF_LISTONLY+PASSF_REPLAY+PASSF_SECOND
	jne	@@16
	mov	ax, bx
	xor	bx, bx
	cmp	ax, word ptr es:[bp+OPND_SEGMENT]
	je	@@21
	push	di
	mov	cx, 6
	test	word ptr ds:[MODE_FLAGS], MODEF_P386
	jne	@@14
	mov	cx, 4
@@14:	mov	bx, SEGMENT_SYMBOLS
@@15:	mov	ax, word ptr [bx]
	call	IS_REGISTER_SYMBOL
	jne	@@19
	push	bx
	push	cx
	push	es
	push	bp
	call	far ptr HANDLE_ADDRESS
	call	SYMBOL_CURRENT_VALUE
	call	far ptr HANDLE_ADDRESS
	mov	bx, word ptr es:[bp+OPND_SYMBOL]
	pop	bp
	pop	es
	and	bx, bx
	jne	@@17
	call	SEGREG_REACHES_OPERAND
	jne	@@18
	pop	cx
	pop	bx
	mov	bx, word ptr [bx]
	pop	di
	jmp	short @@22
@@16:	xor	bx, bx
	jmp	short @@22
@@17:	cmp	bx, word ptr es:[bp+OPND_SEGMENT]
	jne	@@18
	pop	cx
	pop	bx
	mov	bx, word ptr [bx]
	jmp	short @@20
@@18:	pop	cx
	pop	bx
@@19:	add	bx, 2
	loop	@@15
	xor	bx, bx
@@20:	pop	di
@@21:	mov	word ptr es:[bp+OPND_SYMBOL], di
	or	byte ptr ds:[LINE_STATUS_FLAGS], LINEF_FORWARD_REF
@@22:	mov	cx, bx
	mov	al, byte ptr es:[bp+OPND_RELOC]
	and	al, 7
	cmp	al, 3
	je	@@23
	cmp	al, 2
	jne	@@25
@@23:	sub	byte ptr es:[bp+OPND_RELOC], 2
	jne	@@24
	and	byte ptr es:[bp+OPND_FLAGS], not OPNDF_RELOCATABLE
	xor	ax, ax
	mov	word ptr es:[bp+OPND_FRAME], ax
	mov	word ptr es:[bp+OPND_SEGMENT], ax
	mov	ax, cx
	pop	cx
	and	ax, ax
	ret
@@24:	call	OPERAND_FRAME
@@25:	mov	ax, cx
	pop	cx
	and	ax, ax
	ret

; EMIT_IMMEDIATE, EMIT_IMM8, EMIT_IMM16, EMIT_IMM32: the operand's value as an immediate of the
; operand's size (byte, word, doubleword), its fixup noted.
EMIT_IMMEDIATE:	mov	al, byte ptr es:[bp+OPND_SIZE]
	cmp	al, TC_WORD
	je	EMIT_IMM16
	cmp	al, TC_BYTE
	jne	EMIT_IMM32
EMIT_IMM8:	mov	dh, 2
	call	NOTE_FIXUP
	mov	al, byte ptr es:[bp+OPND_VALUE]
	jmp	EMIT_BYTE

; EMIT_ADDRESS_OFFSET: a direct memory operand's offset (MOV's accumulator moffs form, LEA's MOV
; reg,immediate form): 32 bits (EMIT_IMM32) under 32-bit addressing (IS_32BIT_ADDRESSING carry),
; else 16 bits (EMIT_IMM16) when it fits (OPND_VALUE_HIGH the sign of OPND_VALUE_TOP), else
; "Illegal indexing mode" and nothing emitted.
EMIT_ADDRESS_OFFSET:	call	IS_32BIT_ADDRESSING
	jb	EMIT_IMM32
	mov	al, byte ptr es:[bp+OPND_VALUE_TOP]
	cbw
	cmp	ax, word ptr es:[bp+OPND_VALUE_HIGH]
	je	EMIT_IMM16
	mov	ax, E_ILLEGAL_INDEXING_MODE
	jmp	ERROR_REPORT_AX
EMIT_IMM16:	mov	dh, 2
	call	NOTE_FIXUP
	mov	ax, word ptr es:[bp+OPND_VALUE]
	jmp	EMIT_WORD
EMIT_IMM32:	mov	dh, 4
	call	NOTE_FIXUP
	mov	ax, word ptr es:[bp+OPND_VALUE]
	mov	cx, word ptr es:[bp+OPND_VALUE_HIGH]
	jmp	EMIT_DWORD

; EMIT_FAR_16, EMIT_FAR_32: a far address: offset and segment (16- or 32-bit offset).
EMIT_FAR_16:	mov	dh, 2
	call	NOTE_FIXUP
	mov	ax, word ptr es:[bp+OPND_VALUE]
	mov	cx, word ptr es:[bp+OPND_SEGMENT_VALUE]
	jmp	EMIT_DWORD

; EMIT_QWORD_ADDRESS, EMIT_PWORD_ADDRESS, EMIT_TBYTE_ADDRESS: an address (its fixup noted) as an 8-,
; 6- or 10-byte value, the rest filled with its sign.
EMIT_QWORD_ADDRESS:	mov	dh, 4
	call	NOTE_FIXUP
	mov	ax, word ptr es:[bp+OPND_VALUE]
	mov	bx, word ptr es:[bp+OPND_VALUE_HIGH]
	mov	dh, byte ptr es:[bp+OPND_VALUE_TOP]
	mov	cx, 8
	jmp	EMIT_LONG_VALUE
EMIT_PWORD_ADDRESS:	mov	dh, 4
	call	NOTE_FIXUP
	mov	ax, word ptr es:[bp+OPND_VALUE]
	mov	bx, word ptr es:[bp+OPND_VALUE_HIGH]
	mov	dh, byte ptr es:[bp+OPND_VALUE_TOP]
	mov	cx, 6
	jmp	EMIT_LONG_VALUE
EMIT_FAR_32:	mov	dh, 4
	call	NOTE_FIXUP
	mov	ax, word ptr es:[bp+OPND_VALUE]
	mov	cx, word ptr es:[bp+OPND_VALUE_HIGH]
	mov	di, word ptr es:[bp+OPND_SEGMENT_VALUE]
	jmp	EMIT_3WORDS
EMIT_TBYTE_ADDRESS:	mov	dh, 4
	call	NOTE_FIXUP
	mov	ax, word ptr es:[bp+OPND_VALUE]
	mov	bx, word ptr es:[bp+OPND_VALUE_HIGH]
	mov	dh, byte ptr es:[bp+OPND_VALUE_TOP]
	mov	cx, 0Ah
	jmp	EMIT_LONG_VALUE

; EMIT_4_BYTES, EMIT_6_BYTES, EMIT_8_BYTES, EMIT_10_BYTES: EMIT_BYTES for a DD, DF, DQ or DT value.
EMIT_4_BYTES:	mov	cx, 4
	jmp	EMIT_BYTES
EMIT_6_BYTES:	mov	cx, 6
	jmp	EMIT_BYTES
EMIT_8_BYTES:	mov	cx, 8
	jmp	EMIT_BYTES
EMIT_10_BYTES:	mov	cx, 0Ah
	jmp	EMIT_BYTES
	even
; EMIT_MODRM: the ModR/M byte for the operand ES:BP (reg field in CL): a register as C0h+reg,
; else memory with any SIB and displacement ("Illegal use of segment register", "Illegal indexing
; mode").
EMIT_MODRM:	test	byte ptr es:[bp+OPND_FLAGS], OPNDF_MEMORY
	jne	@@4
	test	byte ptr es:[bp+OPND_FLAGS], OPNDF_REGISTER
	je	@@2
	mov	ax, word ptr es:[bp+OPND_BASE]
	call	REGISTER_NUMBER
	cmp	al, 8
	jae	@@1
	or	al, cl
	or	al, 0C0h
	jmp	EMIT_BYTE
@@1:	mov	ax, E_ILLEGAL_USE_OF_SEGREG
	jmp	ERROR_REPORT_AX
@@2:	mov	ax, E_NEED_REGISTER
	jmp	ERROR_REPORT_AX
@@3:	mov	ax, E_ILLEGAL_INDEXING_MODE
	jmp	ERROR_REPORT_AX
@@4:	call	IS_32BIT_ADDRESSING
	jae	@@5
	jmp	@@13
@@5:	mov	al, byte ptr es:[bp+OPND_VALUE_TOP]
	cbw
	cmp	ax, word ptr es:[bp+OPND_VALUE_HIGH]
	jne	@@3
	mov	al, byte ptr es:[bp+OPND_FLAGS]
	test	al, OPNDF_REGISTER
	jne	@@7
	mov	al, 6
	or	al, cl
	call	EMIT_BYTE
	mov	dh, 2
	call	NOTE_FIXUP
	mov	ax, word ptr es:[bp+OPND_VALUE]
	jmp	EMIT_WORD
@@6:	mov	al, cl
	or	al, 80h
	call	EMIT_BYTE
	mov	dh, 2
	call	NOTE_FIXUP
	mov	ax, word ptr es:[bp+OPND_VALUE]
	jmp	EMIT_WORD
@@7:	cmp	word ptr es:[bp+OPND_SYMBOL], 0
	jne	@@6
	test	al, 20h
	jne	@@3
	mov	ax, word ptr es:[bp+OPND_BASE]
	sub	ax, word ptr ds:[FIRST_REGISTER_SYMBOL]
	shr	ax, 1
	sub	ax, 1Eh
	jb	@@3
	cmp	al, 8
	jae	@@3
	mov	bx, ADDR_REG_CODES
	xlat
	test	al, 80h
	jne	@@3
	mov	dh, al
	test	byte ptr es:[bp+OPND_FLAGS], OPNDF_INDEX
	je	@@8
	mov	ax, word ptr es:[bp+OPND_INDEX]
	sub	ax, word ptr ds:[FIRST_REGISTER_SYMBOL]
	shr	ax, 1
	sub	ax, 1Eh
	jb	@@12
	cmp	al, 8
	jae	@@12
	mov	bx, ADDR_REG_CODES
	xlat
	test	al, 80h
	jne	@@12
	shl	al, 1
	shl	al, 1
	or	al, dh
	mov	bx, ADDR_RM_CODES
	xlat
	test	al, 80h
	jne	@@12
	mov	dh, al
@@8:	xor	dh, 4
	or	cl, dh
	call	IS_DISP8
	jb	@@6
	mov	ax, word ptr es:[bp+OPND_BASE]
	cmp	ax, word ptr ds:[REG_BP]
	jne	@@9
	test	byte ptr es:[bp+OPND_FLAGS], OPNDF_INDEX
	je	@@10
@@9:	mov	ax, word ptr es:[bp+OPND_VALUE]
	or	ax, word ptr es:[bp+OPND_VALUE_HIGH]
	je	@@11
@@10:	mov	al, cl
	or	al, 40h
	call	EMIT_BYTE
	mov	al, byte ptr es:[bp+OPND_VALUE]
	jmp	EMIT_BYTE
@@11:	mov	al, cl
	jmp	EMIT_BYTE
@@12:	jmp	@@3
@@13:	mov	al, byte ptr es:[bp+OPND_FLAGS]
	test	al, OPNDF_REGISTER
	jne	@@15
	mov	al, 5
	or	al, cl
	call	EMIT_BYTE
@@14:	mov	dh, 4
	call	NOTE_FIXUP
	mov	ax, word ptr es:[bp+OPND_VALUE]
	mov	cx, word ptr es:[bp+OPND_VALUE_HIGH]
	jmp	EMIT_DWORD
@@15:	test	al, 30h
	jne	@@21
	mov	ax, word ptr es:[bp+OPND_BASE]
	sub	ax, word ptr ds:[FIRST_REGISTER_SYMBOL]
	shr	ax, 1
	sub	ax, 8
	jb	@@12
	cmp	al, 8
	jae	@@12
	or	cl, al
	call	IS_SIGNED_BYTE
	jb	@@16
	mov	ax, word ptr es:[bp+OPND_VALUE]
	or	ax, word ptr es:[bp+OPND_VALUE_HIGH]
	je	@@17
	or	cl, 40h
	jmp	short @@17
@@16:	or	cl, 80h
@@17:	mov	al, cl
	and	al, 0C7h
	cmp	al, 5
	jne	@@18
	or	cl, 40h
@@18:	mov	al, cl
	call	EMIT_BYTE
	and	al, 7
	cmp	al, 4
	jne	@@19
	mov	al, 24h
	call	EMIT_BYTE
@@19:	test	cl, 40h
	jne	@@20
	test	cl, 80h
	jne	@@14
	ret
@@20:	mov	al, byte ptr es:[bp+OPND_VALUE]
	jmp	EMIT_BYTE
@@21:	or	cl, 4
	mov	bx, word ptr es:[bp+OPND_SCALE]
	xor	ch, ch
	cmp	bx, 1
	je	@@22
	mov	ch, 40h
	cmp	bx, 2
	je	@@22
	mov	ch, 80h
	cmp	bx, 4
	je	@@22
	mov	ch, 0C0h
	cmp	bx, 8
	jne	@@23
@@22:	test	al, 10h
	jne	@@24
	mov	ax, word ptr es:[bp+OPND_BASE]
	sub	ax, word ptr ds:[FIRST_REGISTER_SYMBOL]
	shr	ax, 1
	sub	ax, 8
	jb	@@23
	cmp	al, 8
	jae	@@23
	cmp	al, 4
	je	@@23
	shl	al, 1
	shl	al, 1
	shl	al, 1
	or	al, 5
	or	ch, al
	mov	al, cl
	call	EMIT_BYTE
	mov	al, ch
	call	EMIT_BYTE
	jmp	@@14
@@23:	jmp	@@3
@@24:	call	IS_SIGNED_BYTE
	jb	@@25
	mov	ax, word ptr es:[bp+OPND_VALUE]
	or	ax, word ptr es:[bp+OPND_VALUE_HIGH]
	je	@@26
	or	cl, 40h
	jmp	short @@26
@@25:	or	cl, 80h
@@26:	mov	ax, word ptr es:[bp+OPND_INDEX]
	sub	ax, word ptr ds:[FIRST_REGISTER_SYMBOL]
	shr	ax, 1
	sub	ax, 8
	jb	@@23
	cmp	al, 8
	jae	@@23
	mov	dl, al
	mov	ax, word ptr es:[bp+OPND_BASE]
	sub	ax, word ptr ds:[FIRST_REGISTER_SYMBOL]
	shr	ax, 1
	sub	ax, 8
	jb	@@23
	cmp	al, 8
	jae	@@23
	test	byte ptr es:[bp+OPND_FLAGS], OPNDF_SCALE
	jne	@@27
	cmp	al, 4
	jne	@@27
	xchg	al, dl
@@27:	or	ch, dl
	cmp	al, 4
	je	@@23
	shl	al, 1
	shl	al, 1
	shl	al, 1
	or	ch, al
	mov	ax, cx
	and	ax, 7C0h
	cmp	ax, 500h
	jne	@@28
	add	cl, 40h
@@28:	mov	al, cl
	call	EMIT_BYTE
	mov	al, ch
	call	EMIT_BYTE
	jmp	@@19

; SEGREG_REACHES_OPERAND: zero flag when a segment register whose ASSUME value is the operand record
; of handle AX reaches the memory operand ES:BP: the operand's segment word (OPND_SEGMENT_VALUE)
; must equal the value; a value that is not relocatable reaches only an operand that is not an
; address (OPND_RELOC kind not 2 or 3); a relocatable value reaches an address whose frame's
; outermost segment is the assumed segment, or whose outermost segment's frame symbol is, or, in
; MASM mode with MODELF_GIVEN, whose frame is the assumed segment's frame symbol; in the last two
; cases OPND_FRAME is set to the assumed segment. Used by OPERAND_SEGMENT.
SEGREG_REACHES_OPERAND:	push	di
	push	es
	push	bp
	call	far ptr HANDLE_ADDRESS
	mov	di, bp
	push	es
	pop	ds
	pop	bp
	pop	es
	mov	ax, word ptr es:[bp+OPND_SEGMENT_VALUE]
	cwd
	nop
	cmp	ax, word ptr [di+OPND_VALUE]
	jne	@@4
	cmp	dx, word ptr [di+OPND_VALUE_HIGH]
	jne	@@4
	cmp	dl, byte ptr [di+OPND_VALUE_TOP]
	jne	@@4
	test	byte ptr [di+OPND_FLAGS], OPNDF_RELOCATABLE
	je	@@5
	mov	al, byte ptr es:[bp+OPND_RELOC]
	and	al, 7
	cmp	al, 3
	je	@@1
	cmp	al, 2
	jne	@@4
@@1:	mov	ax, word ptr es:[bp+OPND_FRAME]
	push	es
	push	bp
	call	far ptr HANDLE_ADDRESS
	call	OUTERMOST_SEGMENT
	pop	bp
	pop	es
	cmp	ax, word ptr [di+OPND_SEGMENT]
	je	@@4
	push	es
	push	bp
	call	far ptr HANDLE_ADDRESS
	call	SEGMENT_FRAME_SYMBOL
	pop	bp
	pop	es
	cmp	ax, word ptr [di+OPND_SEGMENT]
	je	@@2
	test	word ptr ss:[MODE_FLAGS], MODEF_IDEAL
	jne	@@4
	test	byte ptr ss:[MODEL_AND_LANGUAGE], MODELF_GIVEN
	je	@@3
	mov	ax, word ptr [di+OPND_SEGMENT]
	push	es
	push	bp
	call	far ptr HANDLE_ADDRESS
	call	SEGMENT_FRAME_SYMBOL
	pop	bp
	pop	es
	cmp	ax, word ptr es:[bp+OPND_FRAME]
	jne	@@4
@@2:	mov	ax, word ptr [di+OPND_SEGMENT]
	mov	word ptr es:[bp+OPND_FRAME], ax
	jmp	short @@4
@@3:	xor	al, al
	dec	al
@@4:	push	ss
	pop	ds
	pop	di
	ret
@@5:	mov	al, byte ptr es:[bp+OPND_RELOC]
	and	al, 7
	cmp	al, 3
	je	@@3
	cmp	al, 2
	je	@@3
	xor	al, al
	jmp	@@4

; EMULATOR_FIXUP: the fixup to one of the emulator's names (FIWRQQ ..., the slot at DI) for /e.
EMULATOR_FIXUP:	mov	ax, word ptr [di+2Ah]
	and	ax, ax
	jne	@@1
	push	es
	push	bp
	push	cx
	push	si
	push	di
	mov	ax, word ptr [di]
	call	far ptr HANDLE_ADDRESS
	call	SYMBOL_NAME
	call	far ptr SMALL_ADDRESS_HANDLE
	xor	bp, bp
	call	far ptr NEW_OBJ_EXTERN
	pop	di
	pop	si
	pop	cx
	pop	bp
	pop	es
	mov	word ptr [di+2Ah], ax
@@1:	push	es
	push	bp
	call	NOTE_EMULATOR_FIXUP
	pop	bp
	pop	es
	ret

; NOTE_FIXUP: a relocatable operand's fixup recorded for the bytes about to be emitted (DH of them).
NOTE_FIXUP:	test	byte ptr es:[bp+OPND_FLAGS], OPNDF_RELOCATABLE
	jne	@@2
@@1:	ret
@@2:	test	byte ptr ds:[LINE_STATUS_FLAGS], LINEF_FORWARD_REF
	jne	@@1
	mov	bx, word ptr es:[bp+OPND_FRAME]
	mov	di, word ptr es:[bp+OPND_SEGMENT]
	mov	al, byte ptr es:[bp+OPND_RELOC]
	test	word ptr ds:[OPTION_FLAGS], OPTF_OVERLAY_CODE
	jne	@@4
	and	al, 0EFh
@@3:	push	es
	push	bp
	call	NOTE_FIXUP_KIND
	pop	bp
	pop	es
	ret
@@4:	cmp	al, 11h
	je	@@5
	cmp	al, 13h
	jne	@@3
@@5:	push	es
	push	bp
	push	ax
	mov	ax, word ptr es:[bp+OPND_FAR_LABEL]
	call	far ptr HANDLE_ADDRESS
	pop	ax
	call	MARK_REFERENCED
	pop	bp
	pop	es
	jmp	@@3

; SIZE_FROM_TYPE: the size code for the type AX (SIZE_CODES_BY_TYPE).
SIZE_FROM_TYPE:	test	ah, 80h
	jne	@@1
	cmp	ax, 0Bh
	jae	@@2
	mov	bx, ax
	mov	al, byte ptr [bx+SIZE_CODES_BY_TYPE]
	ret
@@1:	not	ax
	cmp	ax, 3
	jae	@@2
	mov	bx, ax
	mov	al, byte ptr [bx+SIZE_CODES_SPECIAL]
	ret
@@2:	mov	al, 0
	ret
	even

; OPERAND_FRAME, OPERAND_FRAME_GROUP, OPERAND_FRAME_TYPE, OPERAND_FRAME_CHECK, OPERAND_NO_FRAME:
; whether a relocatable operand ES:BP (OPNDF_RELOCATABLE) keeps its fixup; no frame is chosen here.
; An operand with an undefined symbol loses it (OPERAND_NO_FRAME: OPNDF_RELOCATABLE, OPND_RELOC,
; OPND_SEGMENT and OPND_FRAME cleared). A self-relative one (OPND_RELOC bit 3) is looked at further
; only when its segment is the current one and its frame is that segment, its outermost segment or
; that one's frame symbol; any other only when its frame is its own segment. Then
; (OPERAND_FRAME_CHECK), for OPND_RELOC kinds 1, 3, 5 and 6, when the reference is self-relative or
; the frame is not an address symbol (IS_ADDRESS_SYMBOL zero flag), an OPND_RELOC of 3 becomes 2 and
; any other loses its fixup; in all other cases the fixup is kept.
OPERAND_FRAME:	test	byte ptr es:[bp+OPND_FLAGS], OPNDF_RELOCATABLE
	je	SIZE_FROM_TYPE_RET
	cmp	word ptr es:[bp+OPND_SYMBOL], 0
	jne	OPERAND_NO_FRAME
	mov	bx, word ptr es:[bp+OPND_FRAME]
	test	byte ptr es:[bp+OPND_RELOC], 8
	je	OPERAND_FRAME_TYPE
	mov	ax, word ptr ds:[CURRENT_SEGMENT]
	cmp	ax, word ptr es:[bp+OPND_SEGMENT]
	jne	SIZE_FROM_TYPE_RET
	cmp	ax, bx
OPERAND_FRAME_GROUP	label	near
	je	OPERAND_FRAME_CHECK
	push	es
	push	bp
	call	far ptr HANDLE_ADDRESS
	call	OUTERMOST_SEGMENT
	pop	bp
	pop	es
	cmp	ax, bx
	je	OPERAND_FRAME_CHECK
	push	es
	push	bp
	call	far ptr HANDLE_ADDRESS
	call	SEGMENT_FRAME_SYMBOL
	pop	bp
	pop	es
	cmp	ax, bx
	je	OPERAND_FRAME_CHECK
; SIZE_FROM_TYPE_RET: return: a jump island placed after SIZE_FROM_TYPE.
SIZE_FROM_TYPE_RET	label	near
@@1:	ret
OPERAND_FRAME_TYPE	label	near
@@2:	cmp	bx, word ptr es:[bp+OPND_SEGMENT]
	jne	SIZE_FROM_TYPE_RET_2
OPERAND_FRAME_CHECK	label	near
@@3:	mov	al, byte ptr es:[bp+OPND_RELOC]
	and	al, 7
	cmp	al, 1
	je	@@4
	cmp	al, 5
	je	@@4
	cmp	al, 6
	je	@@4
	cmp	al, 3
	jne	SIZE_FROM_TYPE_RET_2
@@4:	mov	ax, bx
	call	IS_ADDRESS_SYMBOL
	je	@@5
	test	byte ptr es:[bp+OPND_RELOC], 8
	je	SIZE_FROM_TYPE_RET_2
@@5:	cmp	byte ptr es:[bp+OPND_RELOC], 3
	jne	OPERAND_NO_FRAME
	sub	byte ptr es:[bp+OPND_RELOC], 1
	ret
OPERAND_NO_FRAME	label	near
@@6:	and	byte ptr es:[bp+OPND_FLAGS], not OPNDF_RELOCATABLE
	xor	ax, ax
	mov	byte ptr es:[bp+OPND_RELOC], al
	mov	word ptr es:[bp+OPND_SEGMENT], ax
	mov	word ptr es:[bp+OPND_FRAME], ax
; SIZE_FROM_TYPE_RET_2: return: a jump island placed after SIZE_FROM_TYPE.
SIZE_FROM_TYPE_RET_2	label	near
@@7:	ret

; ERROR_CLEAR_REGISTERS: the operand ES:BP's register parts dropped
; (OPNDF_INDEX+OPNDF_SCALE+OPNDF_REGISTER, OPND_BASE and OPND_INDEX cleared, OPND_SCALE 1), then
; ERROR_REPORT of CX (CHECK_SEGMENT_QUANTITY gives "Illegal use of register").
ERROR_CLEAR_REGISTERS:	and	byte ptr es:[bp+OPND_FLAGS], not (OPNDF_INDEX+OPNDF_SCALE+OPNDF_REGISTER)
	xor	ax, ax
	mov	word ptr es:[bp+OPND_BASE], ax
	mov	word ptr es:[bp+OPND_INDEX], ax
	mov	word ptr es:[bp+OPND_SCALE], 1
	jmp	ERROR_REPORT

; ERROR_REPORT_CLEAR: clear the operand ES:BP's address part (its memory flag, OPND_RELOC,
; OPND_FRAME, OPND_SEGMENT), then ERROR_REPORT.
ERROR_REPORT_CLEAR:	and	byte ptr es:[bp+OPND_FLAGS], not OPNDF_RELOCATABLE
	xor	ax, ax
	mov	byte ptr es:[bp+OPND_RELOC], al
	mov	word ptr es:[bp+OPND_FRAME], ax
	mov	word ptr es:[bp+OPND_SEGMENT], ax
	jmp	ERROR_REPORT

; CHECK_UNSIGNED_16, CHECK_SIGNED_16: "Value out of range" unless the value fits 16 bits (unsigned,
; or signed).
CHECK_UNSIGNED_16:	xor	ax, ax
	cmp	word ptr es:[bp+OPND_VALUE_HIGH], ax
	jne	ERROR_OUT_OF_RANGE
	cmp	byte ptr es:[bp+OPND_VALUE_TOP], al
	jne	ERROR_OUT_OF_RANGE
	ret
CHECK_SIGNED_16:	mov	al, byte ptr es:[bp+OPND_VALUE+1]
	cbw
	cwd
	cmp	dx, word ptr es:[bp+OPND_VALUE_HIGH]
	jne	ERROR_OUT_OF_RANGE
	xor	ah, byte ptr es:[bp+OPND_VALUE_TOP]
	jne	ERROR_OUT_OF_RANGE
	ret

; CHECK_RANGE_32: a value's 33rd bit must match its sign: else "Value out of range".
CHECK_RANGE_32:	mov	al, byte ptr es:[bp+OPND_VALUE_HIGH+1]
	cbw
	xor	ah, byte ptr es:[bp+OPND_VALUE_TOP]
	jne	ERROR_OUT_OF_RANGE
	ret
; CHECK_OVERFLOW: the value's overflow byte (+24h) made its sign (and +0Ch too, unless
; MODEF_IDEAL or MODEF_P386); warns "Arithmetic overflow" when that warning is on.
CHECK_OVERFLOW:	mov	al, byte ptr es:[bp+OPND_VALUE_TOP]
	cbw
	mov	byte ptr es:[bp+OPND_VALUE_TOP], ah
	test	word ptr ds:[MODE_FLAGS], MODEF_P386+MODEF_IDEAL
	jne	@@1
	mov	al, ah
	cbw
	mov	word ptr es:[bp+OPND_VALUE_HIGH], ax
@@1:	test	word ptr ds:[WARNING_FLAGS], WARNF_OVF
	je	@@2
	mov	cx, E_ARITHMETIC_OVERFLOW+ERRF_WARNING
	jmp	ERROR_REPORT
@@2:	ret
; ERROR_OUT_OF_RANGE: "Value out of range" (14h), the value cleared (VALUE_ERROR).
ERROR_OUT_OF_RANGE:	mov	cx, E_VALUE_OUT_OF_RANGE

; VALUE_ERROR: the operand ES:BP's value cleared, then ERROR_REPORT of CX.
VALUE_ERROR:	xor	ax, ax
	mov	word ptr es:[bp+OPND_VALUE], ax
	mov	word ptr es:[bp+OPND_VALUE_HIGH], ax
	mov	byte ptr es:[bp+OPND_VALUE_TOP], al
	jmp	ERROR_REPORT

; CHECK_VALUE_SIGN: a value's upper part must be its sign: else CHECK_OVERFLOW.
CHECK_VALUE_SIGN:	mov	al, byte ptr es:[bp+OPND_VALUE_TOP]
	and	al, al
	je	@@1
	cmp	al, 0FFh
	jne	CHECK_OVERFLOW
@@1:	test	word ptr ds:[MODE_FLAGS], MODEF_P386+MODEF_IDEAL
	jne	@@2
	cbw
	cmp	ax, word ptr es:[bp+OPND_VALUE_HIGH]
	jne	CHECK_OVERFLOW
@@2:	ret
	even
SEG1	ends

	end
