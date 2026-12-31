; ENCODE.ASM: the bytes of data items and instructions. DATA_ITEM_ routines emit one item of DB to
; DT, RESERVE_ routines leave room for a "?". Each kind of instruction has an ENC_ or FPU_ routine
; that takes its operands, checks their kinds and sizes (NEED_, MATCH_, SIZE_) and emits prefixes,
; opcode, address bytes and fixups (the EMIT_ routines). The routine of each instruction by name is
; in INSTRUCT.ASM.
; A mark like (*1) in a comment stands beside another place in this program's code or data that a
; comment names: "ROUTINE (*1)" is the line marked (*1) in or near ROUTINE.
	.286p
	locals
	jumps
	include	RECORDS.INC
	include	CONST.INC
	include	ERRNUM.INC
	public	ARITHMETIC_IMMEDIATE, ARITHMETIC_IMMEDIATE_SIZES, ARITHMETIC_REGISTER, BYTE_VALUE
	public	CALL_TARGET_KIND, CHECK_CS_ASSUME, CHECK_NEAR_TARGET, CHECK_NO_REGISTERS
	public	CHECK_OPERAND_SIZE, CHECK_OVERFLOW, CHECK_RANGE_32, CHECK_REAL_SIZE
	public	CHECK_REGISTER_SIZE, CHECK_SEGMENT_OVERRIDE, CHECK_SIGNED_16, CHECK_UNSIGNED_16
	public	CHECK_VALUE_SIGN, CLEAR_PTR_TYPE, CLEAR_REGISTERS, CLEAR_RELOCATION
	public	CLEAR_RELOCATION_RET, CLEAR_SEGMENT_PART, CONSTANT_SIZE, COPY_OPERAND_FROM_DS
	public	DATA_ITEM_DB, DATA_ITEM_DD, DATA_ITEM_DF, DATA_ITEM_DQ, DATA_ITEM_DT, DATA_ITEM_DW
	public	DROP_RELOCATION, DWORD_ADDRESS_VALUE, EMIT_0F_OPCODE, EMIT_0F_OPCODE_SIZED
	public	EMIT_10_BYTES, EMIT_4_BYTES, EMIT_6_BYTES, EMIT_8_BYTES, EMIT_ADDRESS_OFFSET
	public	EMIT_ADSIZE, EMIT_ADSIZE_16, EMIT_ADSIZE_32, EMIT_AH_AL, EMIT_AL_AH, EMIT_CH_CL
	public	EMIT_FAR_16, EMIT_FAR_32, EMIT_FAR_DIRECT, EMIT_FPU_OPCODE, EMIT_FPU_REGISTER_FORM
	public	EMIT_FPU_SIZED, EMIT_FWAIT, EMIT_FWAIT_IF, EMIT_IMM16, EMIT_IMM32, EMIT_IMM8
	public	EMIT_IMMEDIATE, EMIT_MODRM, EMIT_OPCODE, EMIT_OPCODES_CL_CH, EMIT_OPCODE_CH
	public	EMIT_OPCODE_CH_SIZED, EMIT_OPCODE_CH_WORD_BIT, EMIT_OPCODE_CL, EMIT_OPCODE_MODRM
	public	EMIT_OPERAND_SIZE, EMIT_OPSIZE, EMIT_OPSIZE_16, EMIT_OPSIZE_32, EMIT_PWORD_ADDRESS
	public	EMIT_QWORD_ADDRESS, EMIT_RELATIVE_JUMP, EMIT_SEGMENT_PREFIX, EMIT_SHORT_JUMP
	public	EMIT_SIZED_IMMEDIATE, EMIT_SIZED_OPCODE, EMIT_TBYTE_ADDRESS, EMULATOR_FIXUP
	public	ENC_386_NO_OPERANDS_BODY, ENC_ARITHMETIC_BODY, ENC_ASCII_ADJUST_BODY
	public	ENC_BIT_SCAN_BODY, ENC_BIT_TEST_BODY, ENC_BOUND, ENC_BSWAP, ENC_CALL
	public	ENC_DESCRIPTOR_TABLE_BODY, ENC_DOUBLE_SHIFT_EMIT, ENC_ENTER, ENC_ENTERD, ENC_ENTERW
	public	ENC_ESC, ENC_EXCHANGE_ADD_BODY, ENC_FASTIMUL, ENC_FLAG_LOGIC_BODY, ENC_FNSTSW
	public	ENC_FPU_POP_BODY, ENC_FSTSW, ENC_GETFIELD, ENC_INC_DEC_BODY, ENC_INS, ENC_INT
	public	ENC_INVLPG, ENC_IN_OUT, ENC_JCC_BODY, ENC_JMP, ENC_LEA, ENC_LOAD_ACCESS_BODY
	public	ENC_LOAD_FAR_386_BODY, ENC_LOAD_FAR_BODY, ENC_LOOP_16_BODY, ENC_LOOP_32_BODY
	public	ENC_LOOP_BODY, ENC_MOV, ENC_MOVE_EXTEND_BODY, ENC_MOVS, ENC_NO_OPERANDS_W_BODY
	public	ENC_ONE_OPERAND_BODY, ENC_POP, ENC_PREFIX_BODY, ENC_PUSH, ENC_SEGMENT_PREFIX_BODY
	public	ENC_SETCC_BODY, ENC_SETFIELD, ENC_SHIFT_ROTATE_BODY, ENC_STRING_LOAD_BODY
	public	ENC_SYSTEM_SEGMENT_EMIT, ENC_TEST, ENC_TESTFLAG, ENC_XCHG, ENC_XLAT_OPERAND
	public	ENTER_OPERANDS, ERROR_CANT_EMULATE, ERROR_CLEAR_REGISTERS, ERROR_CLEAR_SIZES
	public	ERROR_DEFAULT_SIZE, ERROR_ILLEGAL_SIZE, ERROR_IMMEDIATE, ERROR_JUMP_OUT_OF_RANGE
	public	ERROR_NOT_SCALAR, ERROR_OUT_OF_RANGE, ERROR_REGISTERS_CLEAR, ERROR_REGISTERS_IN_VALUE
	public	ERROR_REPORT_AX, ERROR_REPORT_AX_CLEAR, ERROR_REPORT_CLEAR, ERROR_SHIFT_COUNT_NOT_CL
	public	ERROR_SHIFT_COUNT_RANGE, ERROR_SHIFT_REPORT, ERROR_SIZES_DEFAULT, ERROR_SIZE_REAL
	public	ERROR_TOO_LARGE, ERROR_TOO_LARGE_RET, ERROR_WIDER_DEFAULT, ESC_OPCODE_VALUE
	public	FAR16_OFFSET_VALUE, FAR_CALL_TERM_ROUTINE, FAR_COPY_OPERAND_FROM_DS
	public	FAR_ERROR_REPORT_AX_CLEAR, FAR_IS_PLAIN_REGISTER, FAR_TERM_SYMBOL, FASTIMUL_TERM
	public	FPU_INTEGER_LOAD_STORE, FPU_INTEGER_OPERAND, FPU_LOAD_STORE_REAL, FPU_MEMORY_NOWAIT
	public	FPU_MEMORY_OPERAND, FPU_NO_OPERANDS_BODY, FPU_ONE_OPERAND, FPU_REAL_OPERAND
	public	FPU_REGISTER_NUMBER, FPU_TBYTE_OPERAND, FPU_TWO_OPERANDS, FPU_TWO_OPERANDS_BODY
	public	FPU_WORD_NOWAIT, FPU_WORD_OPERAND, IMUL_3_EMIT, IMUL_SIZES, INDIRECT_JUMP_FORM
	public	INS_ARPL_BODY, INS_IMUL_2_OPERANDS, INS_IMUL_3_OPERANDS, IS_32BIT_ADDRESSING
	public	IS_32BIT_OPERAND, IS_DISP8, IS_PLAIN_REGISTER, IS_PLAIN_REGISTER_BRACKETS
	public	IS_SIGNED_BYTE, JCC_NEAR_386, JMP_OVERRIDE_TEST, JMP_TARGET_KIND, JMP_TARGET_KIND_RET
	public	JUMP_DISP_16, JUMP_DISP_32, JUMP_DISP_8, JUMP_WITHIN_SEGMENT, JUMP_WITHIN_SEGMENT_ANY
	public	LOOP_EMIT, MATCH_FAR_PTR_RIGHT, MATCH_OPERAND_SIZE, MATCH_SIZES
	public	MATCH_SIZES_OR_IMMEDIATE, MATCH_WIDER_RIGHT, MATCH_WORD_SIZES, MINUS_LOCATION
	public	MOVE_EXTEND_SIZES, NEED_ABSOLUTE, NEED_CODE_TARGET, NEED_INTEGER_SIZE, NEED_JUMP_SIZE
	public	NEED_PLAIN_VALUE, NEED_POINTER, NEED_POINTER_SIZE, NEED_POINTER_SIZE_BRACKETS
	public	NEED_PUSH_SIZE, NEED_QWORD_OR_PWORD, NEED_REAL_OR_TBYTE, NEED_REAL_SIZE, NEED_REGISTER
	public	NEED_REGISTER_SIZE, NEED_REGISTER_SIZE_SCALAR, NEED_REG_OR_MEMORY, NEED_WORD_386
	public	NEED_WORD_OR_DWORD, NEED_WORD_SIZE, NEED_WORD_SIZE_BRACKETS, NEED_WORD_SIZE_SCALAR
	public	NOTE_FIXUP, NUMBER_TEXT, NUMBER_TEXT_ANY, OFFSET_SIZE_16, OFFSET_SIZE_32
	public	OFFSET_SIZE_RET, OPERAND_ADDRESS_SIZE, OPERAND_BASE_SEGMENT, OPERAND_FRAME
	public	OPERAND_FRAME_CHECK, OPERAND_FRAME_GROUP, OPERAND_FRAME_TYPE, OPERAND_NO_FRAME
	public	OPERAND_SEGMENT, OPERAND_TYPE_SIZE, PLUS_LOCATION, PUSH_OPERAND_SIZE, REGISTER_FIELD
	public	REGISTER_FIELD_SHIFTED, REGISTER_NUMBER, REGISTER_OPERANDS, RELOC_TO_OFFSET, RESERVE_1
	public	RESERVE_10, RESERVE_2, RESERVE_4, RESERVE_6, RESERVE_8, RESERVE_ITEM
	public	RESOLVE_TWO_OPERANDS, RETURN_CARRY, RET_OPERAND, ROTATE_FIELD, SAME_SIZE_IF_KNOWN
	public	SAME_WORD_SIZES, SAME_WORD_SIZES_LEFT, SAME_WORD_SIZES_SCALAR, SEGMENT_OFFSET_SIZE
	public	SEGMENT_WORD_SIZE, SEGREG_REACHES_OPERAND, SHIFT_BY_ONE, SHIFT_BY_REPEAT, SHIFT_EMIT
	public	SHIFT_FIELD_REGISTER, SHORT_JUMP_REACHES, SIZE_BYTE, SIZE_DWORD, SIZE_FROM_TYPE
	public	SIZE_FROM_TYPE_RET, SIZE_FROM_TYPE_RET_2, SIZE_TBYTE, SIZE_WORD, SIZE_WORD_ONLY
	public	SOURCE_IS_IMMEDIATE, START_FIELD_OPERANDS, START_ONE_OPERAND, START_OPERAND_ONLY
	public	START_THREE_OPERANDS, START_TWO_OPERANDS, STRING_OPERAND, TEST_IMMEDIATE
	public	TEST_IMMEDIATE_GENERAL, TEST_REGISTER, VALUE_BY_SIZE, VALUE_EQUALS_AX, VALUE_ERROR
	public	VALUE_ERROR_AX, WARN_NEEDS_BRACKETS, WORD_ADDRESS_VALUE, WORD_VALUE
	extrn	CHECK_POINTER_KIND:near, CLEAR_EMITTED:near, CURRENT_LOCATION:near
	extrn	DEFAULT_SEG_DS:near, DEFAULT_SEG_ES:near, EMIT_3WORDS:near, EMIT_BYTE:near
	extrn	EMIT_BYTES:near, EMIT_DWORD:near, EMIT_LONG_VALUE:near, EMIT_OVERRIDE_BYTE:near
	extrn	EMIT_PREFIX_BYTE:near, EMIT_SIZE_PREFIX_BYTE:near, EMIT_WORD:near, ERROR_REPORT:near
	extrn	FLUSH_EMITTED:near, FLUSH_EMITTED_ANY:near, IS_ADDRESS_SYMBOL:near
	extrn	IS_EXTERNAL_SYMBOL:near, IS_REGISTER_SYMBOL:near, MAKE_MEMORY_OPERAND:near
	extrn	MARK_REFERENCED:near, NEED_SCALAR:near, NEW_OPERAND:near, NEW_OPERAND_AX_DX:near
	extrn	NOTE_EMULATOR_FIXUP:near, NOTE_FIXUP_KIND:near, NOTE_UNDEFINED:near
	extrn	OPERAND_AS_POINTER:near, OPERAND_VALUE_FORM:near, OUTERMOST_SEGMENT:near
	extrn	RESERVE_BYTES:near, RESOLVE_OPERAND:near, SEGMENT_FRAME_SYMBOL:near
	extrn	SEGMENT_USE32_FLAG:near, SYMBOL_CURRENT_VALUE:near, SYMBOL_MASK:near, SYMBOL_NAME:near
	extrn	TERM_SYMBOL:near
SEG1	segment byte public 'CODE'
SEG1	ends
SEG2	segment byte public 'CODE'
	extrn	HANDLE_ADDRESS:far, NEW_OBJ_EXTERN:far, NUMBER_VALUE:far, NUMBER_VALUE_DWORD:far
	extrn	NUMBER_VALUE_PWORD:far, NUMBER_VALUE_QWORD:far, NUMBER_VALUE_TBYTE:far
	extrn	SMALL_ADDRESS_HANDLE:far
SEG2	ends
SEG3	segment byte public 'CODE'
SEG3	ends
	extrn	ADDR_REG_CODES:abs, ADDR_RM_CODES:abs, CURRENT_SEGMENT:abs, CURRENT_STRUCTURE:abs
	extrn	DEFAULT_SEGMENT_REG:abs, DEST_WRITTEN_FLAG:abs, EMU_FIDRQQ:abs, EMU_FIWRQQ:abs
	extrn	FASTIMUL_STARTED:abs, FASTIMUL_TERM_ROUTINE:abs, FIELD_GIVEN_REGISTER:abs
	extrn	FIELD_RECORD_OPERAND:abs, FIELD_REGISTER_BITS:abs, FIELD_REGISTER_OPERAND:abs
	extrn	FIELD_ROTATE_RIGHT:abs, FIELD_SHIFT:abs, FIRST_REGISTER_SYMBOL:abs
	extrn	FPU_SEG_FIXUPS_1:abs, FPU_SEG_FIXUPS_2:abs, LEFT_OPERAND:abs, LINE_STATUS_FLAGS:abs
	extrn	LOCATION_COUNTER:abs, MIDDLE_OPERAND:abs, MODEL_AND_LANGUAGE:abs, MODE_FLAGS:abs
	extrn	MOV_SPECIAL_OPCODES:abs, OPERAND_BITS_BY_SIZE:abs, OPTION_FLAGS:abs, PASS_FLAGS:abs
	extrn	REG_AX:abs, REG_BP:abs, REG_CL:abs, REG_CS:abs, REG_DX:abs, REG_EAX:abs, REG_ES:abs
	extrn	REG_SS:abs, RIGHT_OPERAND:abs, SEGMENT_PREFIXES:abs, SEGMENT_SYMBOLS:abs
	extrn	SIZE_CODES_BY_TYPE:abs, SIZE_CODES_SPECIAL:abs, WARNING_FLAGS:abs
SEG1	segment byte public 'CODE'
	assume	cs:SEG1
; DATA_ITEM_DB, DATA_ITEM_DW, DATA_ITEM_DD, DATA_ITEM_DQ, DATA_ITEM_DF, DATA_ITEM_DT: one item of DB
; (a byte, or a string's bytes), DW, DD, DQ, DF or DT emitted: AX its size in bytes; for an address
; or a PTR-typed value BH its pointer kind (1 near, 2 far, 3 near 32-bit, 4 far 48-bit) with BL and
; DI the type it points to for the debug pointer type; BH 0 for a plain value.
DATA_ITEM_DB:	call	START_OPERAND_ONLY
	call	NEED_SCALAR
	test	byte ptr es:[bp+OPND_FLAGS], OPNDF_NUMBER_IS_TEXT
	je	@@4
	call	NUMBER_TEXT
	call	far ptr NUMBER_VALUE
	push	cx
	jcxz	@@3
@@1:	mov	al, byte ptr [bx]
	inc	bx
	push	bx
	call	EMIT_BYTE
	cmp	word ptr ds:[CURRENT_STRUCTURE], 0
	je	@@2
	push	cx
	call	FLUSH_EMITTED_ANY
	pop	cx
	call	CLEAR_EMITTED
@@2:	pop	bx
	loop	@@1
@@3:	call	FLUSH_EMITTED_ANY
	pop	ax
	ret
@@4:	call	BYTE_VALUE
	call	EMIT_IMM8
	call	FLUSH_EMITTED_ANY
	mov	ax, 1
	ret
DATA_ITEM_DW:	call	START_ONE_OPERAND
	test	byte ptr es:[bp+OPND_SIZE], TC_TYPED
	jne	@@1
	call	NEED_SCALAR
	call	WORD_VALUE
	call	EMIT_IMM16
	push	es
	push	bp
	call	FLUSH_EMITTED_ANY
	pop	bp
	pop	es
	mov	ax, 2
	ret
@@1:	call	WORD_ADDRESS_VALUE
	call	EMIT_IMM16
	push	es
	push	bp
	call	FLUSH_EMITTED_ANY
	pop	bp
	pop	es
	mov	ax, 2
	ret
DATA_ITEM_DD:	call	START_OPERAND_ONLY
	test	byte ptr es:[bp+OPND_STATE], OPSTF_OFFSET
	jne	@@1
	test	byte ptr es:[bp+OPND_SIZE], TC_TYPED
	jne	@@4
@@1:	call	NEED_SCALAR
	test	byte ptr es:[bp+OPND_FLAGS], OPNDF_NUMBER_IS_TEXT
	je	@@3
	call	NUMBER_TEXT
	call	far ptr NUMBER_VALUE_DWORD
	les	bp, dword ptr ds:[LEFT_OPERAND]
	call	EMIT_4_BYTES
	call	FLUSH_EMITTED_ANY
@@2:	mov	ax, 4
	ret
@@3:	call	NEED_PLAIN_VALUE
	call	EMIT_IMM32
	push	es
	push	bp
	call	FLUSH_EMITTED_ANY
	pop	bp
	pop	es
	test	byte ptr es:[bp+OPND_STATE], OPSTF_PTR_TYPE
	je	@@2
	mov	ax, 4
	ret
@@4:	call	RESOLVE_OPERAND
	call	IS_32BIT_ADDRESSING
	jae	@@5
	call	DWORD_ADDRESS_VALUE
	call	EMIT_IMM32
	push	es
	push	bp
	call	FLUSH_EMITTED_ANY
	pop	bp
	pop	es
	mov	ax, 4
	ret
@@5:	call	FAR16_OFFSET_VALUE
	call	EMIT_FAR_16
	push	es
	push	bp
	call	FLUSH_EMITTED_ANY
	pop	bp
	pop	es
	mov	ax, 4
	ret
DATA_ITEM_DQ:	call	START_OPERAND_ONLY
	call	NEED_SCALAR
	test	byte ptr es:[bp+OPND_FLAGS], OPNDF_NUMBER_IS_TEXT
	je	@@1
	call	NUMBER_TEXT
	call	far ptr NUMBER_VALUE_QWORD
	les	bp, dword ptr ds:[LEFT_OPERAND]
	call	EMIT_8_BYTES
	jmp	short @@2
@@1:	call	NEED_PLAIN_VALUE
	call	EMIT_QWORD_ADDRESS
@@2:	call	FLUSH_EMITTED_ANY
	mov	ax, 8
	ret
DATA_ITEM_DF:	call	START_OPERAND_ONLY
	test	byte ptr es:[bp+OPND_STATE], OPSTF_OFFSET
	jne	@@1
	test	byte ptr es:[bp+OPND_SIZE], TC_TYPED
	jne	@@3
@@1:	call	NEED_SCALAR
	test	byte ptr es:[bp+OPND_FLAGS], OPNDF_NUMBER_IS_TEXT
	je	@@2
	call	NUMBER_TEXT
	call	far ptr NUMBER_VALUE_PWORD
	les	bp, dword ptr ds:[LEFT_OPERAND]
	call	EMIT_6_BYTES
	call	FLUSH_EMITTED_ANY
	mov	ax, 6
	ret
@@2:	call	NEED_PLAIN_VALUE
	call	EMIT_PWORD_ADDRESS
	push	es
	push	bp
	call	FLUSH_EMITTED_ANY
	pop	bp
	pop	es
	mov	ax, 6
	ret
@@3:	call	CHECK_NO_REGISTERS
	call	EMIT_FAR_32
	push	es
	push	bp
	call	FLUSH_EMITTED_ANY
	pop	bp
	pop	es
	mov	ax, 6
	ret
DATA_ITEM_DT:	call	START_OPERAND_ONLY
	call	NEED_SCALAR
	test	byte ptr es:[bp+OPND_FLAGS], OPNDF_NUMBER_IS_TEXT
	je	@@1
	call	NUMBER_TEXT
	call	far ptr NUMBER_VALUE_TBYTE
	les	bp, dword ptr ds:[LEFT_OPERAND]
	call	EMIT_10_BYTES
	jmp	short @@2
@@1:	call	NEED_PLAIN_VALUE
	call	EMIT_TBYTE_ADDRESS
@@2:	call	FLUSH_EMITTED_ANY
	mov	ax, 0Ah
	ret
; NUMBER_TEXT: NUMBER_TEXT_ANY for an operand that must be absolute (NEED_ABSOLUTE).
NUMBER_TEXT:	call	NEED_ABSOLUTE
; NUMBER_TEXT_ANY: a number that is still text (OPNDF_NUMBER_IS_TEXT): its digits, the name of the
; symbol in OPND_NUMBER_NAME as SYMBOL_NAME gives it, and AH = OPNDF_NEGATIVE when it has a minus
; sign.
NUMBER_TEXT_ANY:	mov	ah, byte ptr es:[bp+OPND_FLAGS]
	and	ah, OPNDF_NEGATIVE
	push	ax
	mov	ax, word ptr es:[bp+OPND_NUMBER_NAME]
	call	far ptr HANDLE_ADDRESS
	pop	ax
	jmp	SYMBOL_NAME
; RESERVE_1, RESERVE_2, RESERVE_4, RESERVE_6, RESERVE_8, RESERVE_10: a "?" value of DB, DW, DD,
; DF/DP, DQ or DT.
RESERVE_1:	mov	ax, 1
	jmp	short RESERVE_ITEM
RESERVE_2:	mov	ax, 2
	jmp	short RESERVE_ITEM
RESERVE_4:	mov	ax, 4
	jmp	short RESERVE_ITEM
RESERVE_6:	mov	ax, 6
	jmp	short RESERVE_ITEM
RESERVE_8:	mov	ax, 8
	jmp	short RESERVE_ITEM
RESERVE_10:	mov	ax, 0Ah
; RESERVE_ITEM: AX bytes reserved (RESERVE_BYTES); on return CX:AX = the bytes the item took.
RESERVE_ITEM:	xor	cx, cx
	push	ax
	call	RESERVE_BYTES
	pop	ax
	xor	cx, cx
	ret
; EMIT_OPCODE: an instruction of one byte, CL: emitted on a line of its own.
EMIT_OPCODE:	call	CLEAR_EMITTED
	mov	al, cl
	call	EMIT_BYTE
	jmp	FLUSH_EMITTED_ANY
; EMIT_FWAIT: FWAIT (9Bh); in emulation mode (MODEF_EMUL, EMUL or /e) NOP and FWAIT (90h 9Bh) with
; the emulator's fixup (FIWRQQ).
EMIT_FWAIT:	call	CLEAR_EMITTED
	testflag	word ptr ds:[MODE_FLAGS], MODEF_EMUL
	jne	@@1
	mov	al, 9Bh
	call	EMIT_BYTE
	jmp	FLUSH_EMITTED
@@1:	mov	di, EMU_FIWRQQ
	call	EMULATOR_FIXUP
	mov	ax, 909Bh
	call	EMIT_AH_AL
	jmp	FLUSH_EMITTED
; FPU_TBYTE_OPERAND: an FPU instruction with one TBYTE memory operand (not immediate) encoded.
FPU_TBYTE_OPERAND:	call	START_ONE_OPERAND
	call	SIZE_TBYTE
	call	ERROR_IMMEDIATE
	call	EMIT_FPU_OPCODE
	jmp	FLUSH_EMITTED
; FPU_MEMORY_OPERAND: an FPU instruction with one memory operand (not immediate): the operand-size
; prefix (EMIT_OPSIZE), FWAIT first when CL bit 4 asks.
FPU_MEMORY_OPERAND:	call	START_ONE_OPERAND
	call	WARN_NEEDS_BRACKETS
	call	ERROR_IMMEDIATE
	call	EMIT_OPSIZE
	test	cl, 10h
	je	@@1
	call	EMIT_FWAIT_IF
@@1:	call	EMIT_FPU_OPCODE
	jmp	FLUSH_EMITTED
; FPU_MEMORY_NOWAIT: a coprocessor memory block operand (environment, state) with no wait: error
; under /e, the opcode CH.
FPU_MEMORY_NOWAIT:	call	START_ONE_OPERAND
	call	WARN_NEEDS_BRACKETS
	call	ERROR_IMMEDIATE
	call	ERROR_CANT_EMULATE
	call	EMIT_OPCODE_CH
	jmp	FLUSH_EMITTED
; ENC_FNSTSW: the encoder of FNSTSW: a word operand ("Can't emulate" under emulation); FNSTSW AX has
; its own form when MODEF_P287 is set; otherwise a memory word with the opcode CH and no FWAIT. bug:
; the two bytes for AX are written as 6FE0h, so the code is 6F E0 and not DF E0 (FSTSW AX is right).
ENC_FNSTSW:	call	START_ONE_OPERAND
	call	SIZE_WORD
	call	ERROR_CANT_EMULATE
	testflag	word ptr ds:[MODE_FLAGS], MODEF_P287
	je	@@1
	call	IS_PLAIN_REGISTER
	jne	@@1
	mov	ax, word ptr es:[bp+OPND_BASE]
	cmp	ax, word ptr ds:[REG_AX]
	jne	@@1
	call	NEED_REGISTER
	mov	ax, 6FE0h
	call	EMIT_AH_AL
	jmp	FLUSH_EMITTED
@@1:	call	ERROR_IMMEDIATE
	call	EMIT_OPCODE_CH
	jmp	FLUSH_EMITTED
; ENC_FSTSW: the encoder of FSTSW: a word operand; with MODEF_P287 FSTSW AX is 9B DF E0 (with the
; emulator's fixup under emulation) and a memory word gets an explicit FWAIT (none under emulation)
; before EMIT_FPU_OPCODE; without it only the memory form, EMIT_FPU_OPCODE supplying the FWAIT.
ENC_FSTSW:	call	START_ONE_OPERAND
	call	SIZE_WORD
	testflag	word ptr ds:[MODE_FLAGS], MODEF_P287
	je	@@4
	call	IS_PLAIN_REGISTER
	jne	@@2
	mov	ax, word ptr es:[bp+OPND_BASE]
	cmp	ax, word ptr ds:[REG_AX]	; "AX"
	jne	@@3
	call	NEED_REGISTER
	testflag	word ptr ds:[MODE_FLAGS], MODEF_EMUL
	je	@@1
	mov	di, EMU_FIDRQQ
	call	EMULATOR_FIXUP
@@1:	mov	ax, 9BDFh
	call	EMIT_AH_AL
	mov	al, 0E0h
	call	EMIT_BYTE
	jmp	FLUSH_EMITTED
@@2:	testflag	word ptr ds:[MODE_FLAGS], MODEF_EMUL
	jne	@@4
@@3:	mov	al, 9Bh
	call	EMIT_BYTE
@@4:	call	ERROR_IMMEDIATE
	call	EMIT_FPU_OPCODE
	jmp	FLUSH_EMITTED
; FPU_WORD_OPERAND: a coprocessor word operand (control or status word): made a word, FWAIT first
; when CL bit 4 is set.
FPU_WORD_OPERAND:	call	START_ONE_OPERAND
	call	SIZE_WORD
	call	ERROR_IMMEDIATE
	test	cl, 10h
	je	@@1
	call	EMIT_FWAIT_IF
@@1:	call	EMIT_FPU_OPCODE
	jmp	FLUSH_EMITTED
; FPU_WORD_NOWAIT: a coprocessor word operand with no wait: made a word, error under /e, the opcode
; CH with no FWAIT.
FPU_WORD_NOWAIT:	call	START_ONE_OPERAND
	call	SIZE_WORD
	call	ERROR_IMMEDIATE
	call	ERROR_CANT_EMULATE
	call	EMIT_OPCODE_CH
	jmp	FLUSH_EMITTED
; FPU_REAL_OPERAND: an FPU instruction with one real memory operand, a doubleword or quadword
; (NEED_REAL_SIZE): the opcode CH by its size (EMIT_FPU_SIZED), CL the reg field.
FPU_REAL_OPERAND:	call	START_ONE_OPERAND
	call	NEED_REAL_SIZE
	call	ERROR_IMMEDIATE
	call	EMIT_FPU_SIZED
	jmp	FLUSH_EMITTED
; FPU_LOAD_STORE_REAL: FLD's and FSTP's memory operand: ten bytes with the opcode DBh and the reg
; field CL, a doubleword or quadword with D9h by its size and the reg field CH.
FPU_LOAD_STORE_REAL:	call	START_ONE_OPERAND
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
; FPU_INTEGER_LOAD_STORE: FILD's and FISTP's memory operand: a quadword with the reg field CL, a
; word or doubleword with the reg field CH, the opcode DBh by its size.
FPU_INTEGER_LOAD_STORE:	call	START_ONE_OPERAND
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
; FPU_INTEGER_OPERAND: an FPU instruction with one integer memory operand, a word or doubleword: the
; opcode CH by its size, CL the reg field.
FPU_INTEGER_OPERAND:	call	START_ONE_OPERAND
	call	NEED_WORD_OR_DWORD
	call	ERROR_IMMEDIATE
	call	EMIT_FPU_SIZED
	jmp	FLUSH_EMITTED
; FPU_NO_OPERANDS_BODY: a coprocessor instruction without memory operand, the two opcode bytes CH,
; CL (the no-operand instructions, and the forms with ST(1) implied): under /e the emulator's fixup
; (slot EMU_FIDRQQ) and an FWAIT; otherwise an FWAIT, left out when a 287 or 387 is selected
; (MODEF_P287, set by .287 and .387 and also by .286 and later) except for the DBh group (FCLEX,
; FDISI, FENI, FINIT, FSETPM), which always gets one; then CH and CL on a line of their own.
FPU_NO_OPERANDS_BODY:	call	CLEAR_EMITTED
	testflag	word ptr ds:[MODE_FLAGS], MODEF_EMUL
	je	@@1
	mov	di, EMU_FIDRQQ
	call	EMULATOR_FIXUP
	jmp	short @@2
@@1:	cmp	ch, 0DBh
	je	@@2
	testflag	word ptr ds:[MODE_FLAGS], MODEF_P287
	jne	@@3
@@2:	mov	al, 9Bh
	call	EMIT_BYTE
@@3:	mov	ax, cx
	call	EMIT_AH_AL
	jmp	FLUSH_EMITTED
; EMIT_CH_CL: the opcode bytes CH, CL on a line of their own.
EMIT_CH_CL:	call	CLEAR_EMITTED
	mov	ax, cx
	call	EMIT_AH_AL
	jmp	FLUSH_EMITTED
; EMIT_AL_AH: the bytes AL, then AH, emitted.
EMIT_AL_AH:	xchg	al, ah
; EMIT_AH_AL: the bytes AH, then AL, emitted (an opcode written as a word).
EMIT_AH_AL:	push	ax
	mov	al, ah
	call	EMIT_BYTE
	pop	ax
	jmp	EMIT_BYTE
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
ERROR_CANT_EMULATE:	testflag	word ptr ds:[MODE_FLAGS], MODEF_EMUL
	jne	@@1
	ret
@@1:	mov	ax, E_CANT_EMULATE_8087
	jmp	ERROR_REPORT_AX
; EMIT_FWAIT_IF: an FWAIT (9Bh) only when a 287 or 387 is selected (MODEF_P287, set by .287 and .387
; and also by .286 and later) and not under /e: there EMIT_FPU_OPCODE leaves its own FWAIT out (*1),
; so the instructions whose CL bit 4 asks for a wait (FPU_MEMORY_OPERAND, FPU_WORD_OPERAND) get one
; this way.
EMIT_FWAIT_IF:	testflag	word ptr ds:[MODE_FLAGS], MODEF_P287
	je	@@1
	testflag	word ptr ds:[MODE_FLAGS], MODEF_EMUL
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
; LOOP_EMIT: emit the loop or JCXZ instruction CL to the target ES:BP: a short jump, unless JUMPS is
; on (MODEF_JUMPS) and the target is not SHORT (TC_TYPED+TC_SHORT). Then a far target
; (TC_TYPED+TC_FAR) that JUMP_WITHIN_SEGMENT does not place in this segment (always so without
; SMART) gets CL with displacement 2, a short JMP over the next instruction, and a far JMP (EAh),
; whatever its distance; any other target that SHORT_JUMP_REACHES finds out of short range gets the
; same with a near JMP (E9h); the rest keep the short jump.
LOOP_EMIT:	testflag	word ptr ds:[MODE_FLAGS], MODEF_JUMPS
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
	mov	ax, 2EBh
	call	EMIT_AH_AL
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
	mov	ax, 2EBh
	call	EMIT_AH_AL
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
	testflag	word ptr ds:[MODE_FLAGS], MODEF_JUMPS+MODEF_P386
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
	testflag	word ptr ds:[MODE_FLAGS], MODEF_P386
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
JCC_NEAR_386:	xor	cl, 0F0h
	call	EMIT_RELATIVE_JUMP
	jmp	FLUSH_EMITTED
; ENC_JMP: the encoder of JMP: an operand in memory, or one that JMP_TARGET_KIND sends that way, is
; an indirect jump (its size by NEED_JUMP_SIZE, CL = 20h, INDIRECT_JUMP_FORM); a label a short, near
; or far jump by its distance.
ENC_JMP:	call	START_ONE_OPERAND
	test	byte ptr es:[bp+OPND_FLAGS], OPNDF_MEMORY
	jne	@@1
	call	JMP_TARGET_KIND
	jae	@@2
@@1:	call	NEED_JUMP_SIZE
	call	NEED_REG_OR_MEMORY
	mov	cl, 20h
	call	INDIRECT_JUMP_FORM
	jmp	FLUSH_EMITTED
@@2:	mov	al, byte ptr es:[bp+OPND_SIZE]
	cmp	al, TC_TYPED+TC_SHORT
	je	@@5
	cmp	al, TC_TYPED+TC_FAR
	jne	@@4
	testflag	word ptr ds:[MODE_FLAGS], MODEF_NOQUIRKS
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
; ENC_CALL: the encoder of CALL (from INS_JMP): an operand in memory, or one CALL_TARGET_KIND sends
; the indirect way, is checked (WARN_NEEDS_BRACKETS, NEED_JUMP_SIZE: a word, doubleword or quadword,
; or six bytes under .386) and emitted as FFh /2 or /3 (INDIRECT_JUMP_FORM, CL = 10h); a far label
; (TC_TYPED+TC_FAR) gives a far CALL (9Ah), or under SMART with the target in this segment
; (JUMP_WITHIN_SEGMENT) PUSH CS (0Eh) and a near CALL; any other label a near CALL (E8h).
ENC_CALL:	call	START_ONE_OPERAND
	test	byte ptr es:[bp+OPND_FLAGS], OPNDF_MEMORY
	jne	@@1
	call	CALL_TARGET_KIND
	jae	@@2
@@1:	call	NEED_JUMP_SIZE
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
	call	NEED_REGISTER_SIZE_SCALAR
	call	NEED_REGISTER
	test	byte ptr es:[bp+OPND_FLAGS], OPNDF_REGISTER
	je	@@4
	mov	ax, word ptr es:[bp+OPND_BASE]
	call	REGISTER_NUMBER
	and	al, al
	jne	@@2
	les	bp, dword ptr ds:[RIGHT_OPERAND]
	call	ERROR_NOT_SCALAR
	call	IS_PLAIN_REGISTER
	jne	@@1
	call	NEED_REGISTER
	mov	ax, word ptr es:[bp+OPND_BASE]
	cmp	ax, word ptr ds:[REG_DX]	; "DX"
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
	mov	ax, cx
	call	EMIT_AL_AH
	jmp	FLUSH_EMITTED
; ENC_MOVS: the encoder of MOVS with operands, CL the opcode: two memory operands of one size; a
; segment override is allowed only for the source (the destination is always at ES:BP).
ENC_MOVS:	call	START_TWO_OPERANDS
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
	call	NEED_REGISTER_SIZE
	call	ERROR_IMMEDIATE
	call	EMIT_OPERAND_SIZE
	call	STRING_OPERAND
	jmp	FLUSH_EMITTED
; ENC_XLAT_OPERAND: the encoder of XLAT with an operand: a byte in memory, which only gives the
; segment override.
ENC_XLAT_OPERAND:	call	START_ONE_OPERAND
	call	SIZE_BYTE
	call	ERROR_IMMEDIATE
	mov	cl, 0D7h
	call	STRING_OPERAND
	jmp	FLUSH_EMITTED
; ENC_LOAD_FAR_BODY: LDS, LES and the like, CL the opcode: a register and a far pointer in memory
; that is a word larger (MATCH_FAR_PTR_RIGHT).
ENC_LOAD_FAR_BODY:	call	START_TWO_OPERANDS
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
	call	NEED_WORD_SIZE_SCALAR
	call	NEED_REGISTER
	call	REGISTER_FIELD_SHIFTED
	call	EMIT_OPERAND_SIZE
	les	bp, dword ptr ds:[RIGHT_OPERAND]
	call	ERROR_IMMEDIATE
	call	OPERAND_SEGMENT
	testflag	word ptr ds:[MODE_FLAGS], MODEF_SMART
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
	shr	al, 3
	or	al, 0B8h
	call	EMIT_BYTE
	call	EMIT_ADDRESS_OFFSET
	jmp	FLUSH_EMITTED
; RET_OPERAND: a RET, RETN or RETF with a pop count (opcode CL, C2h or CAh): the count must be a
; word constant; a count of 0 gives the one-byte form CL or 1 (C3h, CBh), any other CL and the count
; word.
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
@@1:	call	NEED_REGISTER_SIZE
	call	NEED_REG_OR_MEMORY
	mov	ch, 0F6h
	call	EMIT_OPCODE_CH_SIZED
	jmp	FLUSH_EMITTED
; ENC_SHIFT_ROTATE_BODY: the encoding ENC_SHIFT_ROTATE chooses (reg field CL; DEST_WRITTEN_FLAG
; set): the left operand a byte, word or doubleword register or memory; a count of CL gives D2h; a
; constant 1 gives D0h; another constant C0h and the byte, under .186 and later (MODEF_P186), and
; before that as many shifts by 1 (SHIFT_BY_REPEAT); a register other than CL gives "Rotate count
; must be constant or CL".
ENC_SHIFT_ROTATE_BODY:	call	START_TWO_OPERANDS
	mov	byte ptr ds:[DEST_WRITTEN_FLAG], 0FFh
	les	bp, dword ptr ds:[LEFT_OPERAND]
	call	NEED_REGISTER_SIZE
	call	NEED_REG_OR_MEMORY
	les	bp, dword ptr ds:[RIGHT_OPERAND]
	call	ERROR_NOT_SCALAR
	call	IS_PLAIN_REGISTER
	jne	@@1
	call	NEED_REGISTER
	mov	ax, word ptr es:[bp+OPND_BASE]
	cmp	ax, word ptr ds:[REG_CL]	; "CL"
	jne	ERROR_SHIFT_COUNT_NOT_CL
	mov	ch, 0D2h
	jmp	short SHIFT_EMIT
@@1:	call	BYTE_VALUE
	mov	ax, 1
	call	VALUE_EQUALS_AX
	jae	SHIFT_BY_ONE
	testflag	word ptr ds:[MODE_FLAGS], MODEF_P186
	je	SHIFT_BY_REPEAT
	mov	ch, 0C0h
	les	bp, dword ptr ds:[LEFT_OPERAND]
	call	EMIT_OPCODE_CH_SIZED
	les	bp, dword ptr ds:[RIGHT_OPERAND]
	call	EMIT_IMM8
	jmp	FLUSH_EMITTED
; SHIFT_BY_ONE: the left operand shifted by 1 (opcode D0h or D1h), CL the reg field.
SHIFT_BY_ONE:	mov	ch, 0D0h
; SHIFT_EMIT: the left operand with the shift opcode CH and the reg field CL.
SHIFT_EMIT:	les	bp, dword ptr ds:[LEFT_OPERAND]
	call	EMIT_OPCODE_CH_SIZED
	jmp	FLUSH_EMITTED
; ERROR_SHIFT_COUNT_RANGE: "Rotate count out of range" and the line ended.
ERROR_SHIFT_COUNT_RANGE:	mov	ax, E_SHIFT_COUNT_OUT_OF_RANGE
	jmp	short ERROR_SHIFT_REPORT
; ERROR_SHIFT_COUNT_NOT_CL: "Rotate count must be constant or CL" and the line ended.
ERROR_SHIFT_COUNT_NOT_CL:	mov	ax, E_SHIFT_COUNT_NOT_CL
; ERROR_SHIFT_REPORT: the shift error AX reported and the line ended.
ERROR_SHIFT_REPORT:	call	ERROR_REPORT_AX
	jmp	FLUSH_EMITTED
; SHIFT_BY_REPEAT: before .186 a shift by a constant (RIGHT_OPERAND) from 1 to 15: that many shifts
; by 1, each from a copy of the left operand; a count with a forward reference is taken as 1; 0 or
; more than 15 is an error.
SHIFT_BY_REPEAT:	cmp	word ptr es:[bp+OPND_SYMBOL], 0
	jne	SHIFT_BY_ONE
	call	NEED_ABSOLUTE
	cmp	word ptr es:[bp+OPND_VALUE_HIGH], 0
	jne	ERROR_SHIFT_COUNT_RANGE
	mov	ax, word ptr es:[bp+OPND_VALUE]
	cmp	ax, 0Fh
	ja	ERROR_SHIFT_COUNT_RANGE
	and	ax, ax
	je	ERROR_SHIFT_COUNT_RANGE
@@1:	push	ax
	push	cx
	call	CLEAR_EMITTED
	call	NEW_OPERAND
	mov	di, bp
	lds	si, dword ptr ds:[LEFT_OPERAND]
	call	COPY_OPERAND_FROM_DS
	pop	cx
	push	cx
	push	es
	push	bp
	call	SHIFT_BY_ONE
	pop	bp
	pop	es
	mov	word ptr ds:[LEFT_OPERAND], bp
	mov	word ptr ds:[LEFT_OPERAND+2], es
	pop	cx
	pop	ax
	dec	ax
	jne	@@1
	ret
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
	shr	ch, 3
	or	ch, 0D8h
	and	al, 7
	shl	al, 3
	mov	cl, al
	les	bp, dword ptr ds:[RIGHT_OPERAND]
	call	EMIT_OPCODE_CH
	jmp	FLUSH_EMITTED
; ENC_INC_DEC_BODY: the body of ENC_INC_DEC.
ENC_INC_DEC_BODY:	call	START_ONE_OPERAND
	mov	byte ptr ds:[DEST_WRITTEN_FLAG], 0FFh
	call	NEED_REGISTER_SIZE
	call	NEED_REG_OR_MEMORY
	cmp	byte ptr es:[bp+OPND_SIZE], TC_BYTE
	je	@@1
	call	IS_PLAIN_REGISTER
	jne	@@1
	call	EMIT_OPERAND_SIZE
	call	REGISTER_FIELD
	or	al, 40h
	or	al, cl
	call	EMIT_BYTE
	jmp	FLUSH_EMITTED
@@1:	mov	ch, 0FEh
	call	EMIT_OPCODE_CH_SIZED
	jmp	FLUSH_EMITTED
; ENC_XCHG: the encoder of XCHG: the operands are put so that the left is a register; with AX or EAX
; the one-byte form 90h, else 86h.
ENC_XCHG:	call	START_TWO_OPERANDS
	call	MATCH_SIZES
	les	bp, dword ptr ds:[LEFT_OPERAND]
	call	IS_PLAIN_REGISTER
	jne	@@1
	les	bp, dword ptr ds:[RIGHT_OPERAND]
	call	IS_PLAIN_REGISTER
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
	call	IS_PLAIN_REGISTER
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
	call	EMIT_OPCODE_CH_WORD_BIT
	jmp	FLUSH_EMITTED
; ENC_TESTFLAG: the encoder of TESTFLAG: TEST, but with a constant the operands are first made as
; small as its bits allow (NARROW_FLAG_OPERANDS).
ENC_TESTFLAG:	call	START_TWO_OPERANDS
	call	SOURCE_IS_IMMEDIATE
	jb	TEST_REGISTER
	call	MATCH_SIZES_OR_IMMEDIATE
	les	bp, dword ptr ds:[RIGHT_OPERAND]
	call	VALUE_BY_SIZE
	les	bp, dword ptr ds:[LEFT_OPERAND]
	call	NEED_REG_OR_MEMORY
	xor	dl, dl
	call	far ptr NARROW_FLAG_OPERANDS
	les	bp, dword ptr ds:[LEFT_OPERAND]
	jmp	short TEST_IMMEDIATE
; ENC_TEST: the encoder of TEST: AX the left operand, ES:BP the right.
ENC_TEST:	call	START_TWO_OPERANDS
	call	SOURCE_IS_IMMEDIATE
	jb	TEST_REGISTER
	call	MATCH_SIZES_OR_IMMEDIATE
	les	bp, dword ptr ds:[RIGHT_OPERAND]
	call	VALUE_BY_SIZE
	les	bp, dword ptr ds:[LEFT_OPERAND]
	call	NEED_REG_OR_MEMORY
; TEST_IMMEDIATE: TEST with a constant: the short form A8h for AL, AX and EAX, else
; TEST_IMMEDIATE_GENERAL; ES = the left operand.
TEST_IMMEDIATE:	call	EMIT_OPERAND_SIZE
	call	IS_PLAIN_REGISTER
	jne	TEST_IMMEDIATE_GENERAL
	mov	ax, word ptr es:[bp+OPND_BASE]
	call	REGISTER_NUMBER
	and	al, al
	jne	TEST_IMMEDIATE_GENERAL
	les	bp, dword ptr ds:[RIGHT_OPERAND]
	mov	cl, 0A8h
	call	EMIT_SIZED_IMMEDIATE
	jmp	FLUSH_EMITTED
; TEST_REGISTER: TEST with a register: the operands are put so that the left is a register; opcode
; 84h.
TEST_REGISTER:	call	MATCH_SIZES
	les	bp, dword ptr ds:[LEFT_OPERAND]
	call	IS_PLAIN_REGISTER
	je	@@1
	mov	di, word ptr ds:[LEFT_OPERAND]
	mov	ax, word ptr ds:[LEFT_OPERAND+2]
	xchg	word ptr ds:[RIGHT_OPERAND], di
	xchg	word ptr ds:[RIGHT_OPERAND+2], ax
	mov	word ptr ds:[LEFT_OPERAND], di
	mov	word ptr ds:[LEFT_OPERAND+2], ax
@@1:	les	bp, dword ptr ds:[LEFT_OPERAND]
	call	NEED_REGISTER
	call	REGISTER_FIELD_SHIFTED
	les	bp, dword ptr ds:[RIGHT_OPERAND]
	call	NEED_REG_OR_MEMORY
	mov	ch, 84h
	call	EMIT_OPCODE_CH_SIZED
	jmp	FLUSH_EMITTED
; TEST_IMMEDIATE_GENERAL: TEST with a constant: the opcode F6h, reg field 0, and the constant.
TEST_IMMEDIATE_GENERAL:	xor	cl, cl
	mov	ch, 0F6h
	les	bp, dword ptr ds:[LEFT_OPERAND]
	call	EMIT_OPCODE_CH_WORD_BIT
	les	bp, dword ptr ds:[RIGHT_OPERAND]
	call	EMIT_IMMEDIATE
	jmp	FLUSH_EMITTED
; ENC_MOV: the encoder of MOV.
ENC_MOV:	call	START_TWO_OPERANDS
	call	SOURCE_IS_IMMEDIATE
	jb	@@3
	call	MATCH_SIZES_OR_IMMEDIATE
	les	bp, dword ptr ds:[RIGHT_OPERAND]
	call	VALUE_BY_SIZE
	les	bp, dword ptr ds:[LEFT_OPERAND]
	call	NEED_REG_OR_MEMORY
	call	EMIT_OPERAND_SIZE
	call	IS_PLAIN_REGISTER
	jne	@@2
	call	REGISTER_FIELD
	or	al, 0B0h
	mov	cl, al
	les	bp, dword ptr ds:[RIGHT_OPERAND]
	cmp	byte ptr es:[bp+OPND_SIZE], TC_BYTE
	je	@@1
	or	cl, 8
@@1:	mov	al, cl
	call	EMIT_BYTE
	call	EMIT_IMMEDIATE
	jmp	FLUSH_EMITTED
@@2:	mov	byte ptr ds:[DEST_WRITTEN_FLAG], 0FFh
	xor	cl, cl
	mov	ch, 0C6h
	les	bp, dword ptr ds:[LEFT_OPERAND]
	call	EMIT_OPCODE_CH_WORD_BIT
	les	bp, dword ptr ds:[RIGHT_OPERAND]
	call	EMIT_IMMEDIATE
	jmp	FLUSH_EMITTED
@@3:	xor	cl, cl
	les	bp, dword ptr ds:[LEFT_OPERAND]
	call	IS_PLAIN_REGISTER_BRACKETS
	jne	@@4
	les	bp, dword ptr ds:[RIGHT_OPERAND]
	call	IS_PLAIN_REGISTER_BRACKETS
	jne	@@5
	mov	ax, word ptr es:[bp+OPND_BASE]
	call	REGISTER_NUMBER
	cmp	al, 8
	jb	@@5
@@4:	mov	byte ptr ds:[DEST_WRITTEN_FLAG], 0FFh
	mov	cl, 2
	mov	di, word ptr ds:[LEFT_OPERAND]
	mov	ax, word ptr ds:[LEFT_OPERAND+2]
	xchg	word ptr ds:[RIGHT_OPERAND], di
	xchg	word ptr ds:[RIGHT_OPERAND+2], ax
	mov	word ptr ds:[LEFT_OPERAND], di
	mov	word ptr ds:[LEFT_OPERAND+2], ax
@@5:	xor	cl, 2
	les	bp, dword ptr ds:[LEFT_OPERAND]
	call	NEED_REGISTER
	mov	ax, word ptr es:[bp+OPND_BASE]
	call	REGISTER_NUMBER
	and	al, al
	je	@@7
	sub	al, 8
	jae	@@10
@@6:	call	MATCH_SIZES
	les	bp, dword ptr ds:[RIGHT_OPERAND]
	call	NEED_REG_OR_MEMORY
	les	bp, dword ptr ds:[LEFT_OPERAND]
	mov	ch, cl
	or	ch, 88h
	call	REGISTER_FIELD_SHIFTED
	les	bp, dword ptr ds:[RIGHT_OPERAND]
	call	EMIT_OPCODE_CH_SIZED
	jmp	FLUSH_EMITTED
@@7:	les	bp, dword ptr ds:[RIGHT_OPERAND]
	mov	al, byte ptr es:[bp+OPND_FLAGS]
	and	al, OPNDF_REGISTER+OPNDF_MEMORY
	xor	al, OPNDF_MEMORY
	jne	@@6
	call	MATCH_SIZES
	les	bp, dword ptr ds:[RIGHT_OPERAND]
	call	NEED_REG_OR_MEMORY
	call	EMIT_OPERAND_SIZE
	call	EMIT_SEGMENT_PREFIX
	xor	cl, 2
	or	cl, 0A0h
	cmp	byte ptr es:[bp+OPND_SIZE], TC_BYTE
	je	@@8
	or	cl, 1
@@8:	mov	al, cl
	call	EMIT_BYTE
	call	EMIT_ADDRESS_OFFSET
	jmp	FLUSH_EMITTED
@@9:	cmp	byte ptr ds:[DEST_WRITTEN_FLAG], 0
	jne	@@11
	mov	cx, E_INVALID_OPERANDS
	call	ERROR_REPORT
	jmp	FLUSH_EMITTED
@@10:	cmp	byte ptr es:[bp+OPND_SIZE], TC_DWORD
	je	@@16
	cmp	al, 1
	je	@@9
@@11:	mov	ch, cl
	shl	al, 3
	or	ch, 8Ch
	mov	cl, al
	call	SIZE_WORD_ONLY
	cmp	byte ptr ds:[DEST_WRITTEN_FLAG], 0
	je	@@14
	testflag	word ptr ds:[MODE_FLAGS], MODEF_P386
	je	@@12
	mov	al, byte ptr es:[bp+OPND_STATE]
	test	al, OPSTF_ADDR32
	jne	@@13
	test	al, OPSTF_ADDR16
	jne	@@12
	les	bp, dword ptr ds:[RIGHT_OPERAND]
	mov	al, byte ptr es:[bp+OPND_SIZE]
	les	bp, dword ptr ds:[LEFT_OPERAND]
	cmp	al, TC_WORD
	je	@@12
	cmp	al, TC_DWORD
	je	@@13
	call	IS_32BIT_OPERAND
	jb	@@13
@@12:	call	EMIT_OPSIZE_16
	les	bp, dword ptr ds:[RIGHT_OPERAND]
	testflag	word ptr ds:[MODE_FLAGS], MODEF_NOQUIRKS
	je	@@15
	call	SIZE_WORD_ONLY
	jmp	short @@15
@@13:	call	EMIT_OPSIZE_32
	les	bp, dword ptr ds:[RIGHT_OPERAND]
	call	SIZE_DWORD
	jmp	short @@15
@@14:	les	bp, dword ptr ds:[RIGHT_OPERAND]
	testflag	word ptr ds:[MODE_FLAGS], MODEF_NOQUIRKS
	je	@@15
	call	NEED_WORD_386
@@15:	call	NEED_REG_OR_MEMORY
	call	EMIT_OPCODE_CH
	jmp	FLUSH_EMITTED
@@16:	testflag	word ptr ds:[MODE_FLAGS], MODEF_P386
	je	@@17
	testflag	word ptr ds:[MODE_FLAGS], MODEF_PRIVILEGED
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
; ENC_FASTIMUL: the encoder of FASTIMUL destination, source, constant (DX, AX and ES:BP): IMUL when
; SHIFTS_BEAT_IMUL finds it better (IMUL_3_EMIT), else the product made with shifts and additions
; (FASTIMUL_TERM for each term of the constant); for a constant of 0 the destination XOR itself. The
; source is shifted in place, so it is changed, also in memory. bug: with one register as both
; source and destination the shifts made so give a wrong product (FASTIMUL AX, AX, 3 gives 4 times
; AX).
ENC_FASTIMUL:	call	START_THREE_OPERANDS
	call	IMUL_SIZES
	les	bp, dword ptr ds:[LEFT_OPERAND]
	mov	word ptr ds:[FIELD_RECORD_OPERAND], bp
	mov	word ptr ds:[FIELD_RECORD_OPERAND+2], es
	call	NEED_REGISTER
	les	bp, dword ptr ds:[MIDDLE_OPERAND]
	mov	word ptr ds:[FIELD_REGISTER_OPERAND], bp
	mov	word ptr ds:[FIELD_REGISTER_OPERAND+2], es
	call	NEED_REG_OR_MEMORY
	les	bp, dword ptr ds:[RIGHT_OPERAND]
	call	VALUE_BY_SIZE
	call	far ptr SHIFTS_BEAT_IMUL
	jb	@@1
	jmp	IMUL_3_EMIT
@@1:	mov	byte ptr ds:[FASTIMUL_STARTED], 0
	mov	bx, offset FASTIMUL_TERM
	call	far ptr FAR_FOR_EACH_MULTIPLIER_TERM
	cmp	byte ptr ds:[FASTIMUL_STARTED], 0
	jne	@@2
	les	bp, dword ptr ds:[FIELD_RECORD_OPERAND]
	mov	cx, word ptr es:[bp+OPND_BASE]
	mov	dx, cx
	call	REGISTER_OPERANDS
	mov	cl, 30h
	jmp	ENC_ARITHMETIC_BODY
@@2:	ret
; FASTIMUL_TERM: one term of FASTIMUL's constant (FOR_EACH_MULTIPLIER_TERM): the source shifted left
; by CL more, then it is moved to the destination (and NEG for a term to subtract, CH = 0FFh) or,
; after the first term (FASTIMUL_STARTED), added to it or subtracted.
FASTIMUL_TERM:	push	cx
	mov	ch, cl
	mov	cl, 20h
	call	SHIFT_FIELD_REGISTER
	call	NEW_OPERAND
	mov	di, bp
	lds	si, dword ptr ds:[FIELD_RECORD_OPERAND]
	call	COPY_OPERAND_FROM_DS
	push	es
	push	bp
	call	NEW_OPERAND
	mov	di, bp
	lds	si, dword ptr ds:[FIELD_REGISTER_OPERAND]
	call	COPY_OPERAND_FROM_DS
	pop	di
	pop	ax
	pop	cx
	cmp	byte ptr ds:[FASTIMUL_STARTED], 0
	jne	@@2
	not	byte ptr ds:[FASTIMUL_STARTED]
	push	cx
	call	ENC_MOV
	pop	cx
	and	ch, ch
	je	@@1
	call	NEW_OPERAND
	mov	di, bp
	lds	si, dword ptr ds:[FIELD_RECORD_OPERAND]
	call	COPY_OPERAND_FROM_DS
	mov	cl, 18h
	jmp	ENC_ONE_OPERAND_BODY
@@1:	ret
@@2:	xor	cl, cl
	and	ch, ch
	je	@@3
	mov	cl, 28h
@@3:	jmp	ENC_ARITHMETIC_BODY
; ENC_SETFIELD: the encoder of SETFIELD: AX the record operand, ES:BP the register with the value,
; DX the field's symbol (0 for none). The upper bits of a value narrower than the record's part are
; cleared (XOR of the high half, or MOVZX), the value is moved to the field's place (ROTATE_FIELD)
; and put in with OR; the field must be 0 before.
ENC_SETFIELD:	mov	word ptr ds:[LEFT_OPERAND], di
	mov	word ptr ds:[LEFT_OPERAND+2], ax
	mov	word ptr ds:[RIGHT_OPERAND], bp
	mov	word ptr ds:[RIGHT_OPERAND+2], es
	call	START_FIELD_OPERANDS
	jb	@@3
	les	bp, dword ptr ds:[FIELD_GIVEN_REGISTER]
	mov	al, byte ptr es:[bp+OPND_SIZE]
	les	bp, dword ptr ds:[FIELD_REGISTER_OPERAND]
	cmp	al, byte ptr es:[bp+OPND_SIZE]
	jae	@@2
	call	far ptr REGISTER_HALVES
	jb	@@1
	mov	cx, dx
	call	REGISTER_OPERANDS
	mov	cl, 30h
	call	ENC_ARITHMETIC_BODY
	jmp	short @@2
@@1:	mov	cx, word ptr es:[bp+OPND_BASE]
	les	bp, dword ptr ds:[FIELD_GIVEN_REGISTER]
	mov	dx, word ptr es:[bp+OPND_BASE]
	call	REGISTER_OPERANDS
	mov	cl, 0B6h
	call	ENC_MOVE_EXTEND_BODY
@@2:	mov	byte ptr ds:[FIELD_ROTATE_RIGHT], 0
	call	ROTATE_FIELD
	mov	di, word ptr ds:[FIELD_RECORD_OPERAND]
	mov	ax, word ptr ds:[FIELD_RECORD_OPERAND+2]
	les	bp, dword ptr ds:[FIELD_REGISTER_OPERAND]
	mov	cl, 8
	jmp	ENC_ARITHMETIC_BODY
@@3:	ret
; ENC_GETFIELD: the encoder of GETFIELD: AX the register for the value, ES:BP the record operand, DX
; the field's symbol: the record's part moved to the register, rotated down to bit 0 and the other
; bits cleared with AND, unless the mask covers the register.
ENC_GETFIELD:	mov	word ptr ds:[LEFT_OPERAND], bp
	mov	word ptr ds:[LEFT_OPERAND+2], es
	mov	word ptr ds:[RIGHT_OPERAND], di
	mov	word ptr ds:[RIGHT_OPERAND+2], ax
	call	START_FIELD_OPERANDS
	jb	@@2
	push	dx
	push	ax
	mov	di, word ptr ds:[FIELD_REGISTER_OPERAND]
	mov	ax, word ptr ds:[FIELD_REGISTER_OPERAND+2]
	les	bp, dword ptr ds:[FIELD_RECORD_OPERAND]
	call	ENC_MOV
	mov	byte ptr ds:[FIELD_ROTATE_RIGHT], 0FFh
	call	ROTATE_FIELD
	pop	ax
	pop	dx
	les	bp, dword ptr ds:[FIELD_GIVEN_REGISTER]
	mov	bl, byte ptr es:[bp+OPND_SIZE]
	cmp	al, 0FFh
	jne	@@1
	cmp	bl, TC_BYTE
	je	@@2
	cmp	ah, 0FFh
	jne	@@1
	cmp	bl, TC_WORD
	je	@@2
	cmp	dx, 0FFFFh
	je	@@2
@@1:	call	NEW_OPERAND_AX_DX
	mov	di, word ptr ds:[FIELD_GIVEN_REGISTER]
	mov	ax, word ptr ds:[FIELD_GIVEN_REGISTER+2]
	mov	cl, 20h
	jmp	ENC_ARITHMETIC_BODY
@@2:	ret
; START_FIELD_OPERANDS: the beginning of SETFIELD and GETFIELD: the operands made final and checked
; (LEFT_OPERAND a register or in memory, RIGHT_OPERAND a register), the mask of the field or record
; DX (SYMBOL_MASK), then FIELD_OPERANDS_AND_SHIFT with its results; carry set after an error.
START_FIELD_OPERANDS:	push	dx
	call	RESOLVE_TWO_OPERANDS
	les	bp, dword ptr ds:[LEFT_OPERAND]
	call	NEED_REGISTER_SIZE
	call	NEED_REG_OR_MEMORY
	les	bp, dword ptr ds:[RIGHT_OPERAND]
	call	NEED_REGISTER_SIZE
	call	NEED_REGISTER
	pop	ax
	mov	dx, ax
	and	ax, ax
	je	@@1
	call	far ptr HANDLE_ADDRESS
	call	SYMBOL_MASK
@@1:	call	far ptr FIELD_OPERANDS_AND_SHIFT
	ret
; ROTATE_FIELD: the value register (FIELD_REGISTER_OPERAND) rotated by FIELD_SHIFT, left for
; FIELD_ROTATE_RIGHT 0 and right for 0FFh, the shorter way round. Before .386 a word register's
; halves are exchanged (XCHG) when that leaves fewer single rotations.
ROTATE_FIELD:	cmp	byte ptr ds:[FIELD_SHIFT], 0
	jne	@@1
	ret
@@1:	les	bp, dword ptr ds:[FIELD_REGISTER_OPERAND]
	mov	bl, byte ptr es:[bp+OPND_SIZE]
	xor	bh, bh
	mov	cl, byte ptr [bx+OPERAND_BITS_BY_SIZE]
	mov	byte ptr ds:[FIELD_REGISTER_BITS], cl
	mov	al, byte ptr ds:[FIELD_SHIFT]
	sub	cl, al
	cmp	al, cl
	jbe	@@2
	mov	byte ptr ds:[FIELD_SHIFT], cl
	not	byte ptr ds:[FIELD_ROTATE_RIGHT]
@@2:	testflag	word ptr ds:[MODE_FLAGS], MODEF_P386
	jne	@@4
	les	bp, dword ptr ds:[FIELD_REGISTER_OPERAND]
	call	far ptr REGISTER_HALVES
	jb	@@4
	mov	al, byte ptr ds:[FIELD_SHIFT]
	mov	ah, byte ptr ds:[FIELD_ROTATE_RIGHT]
	mov	bl, byte ptr ds:[FIELD_REGISTER_BITS]
	shr	bl, 1
	sub	al, bl
	jns	@@3
	not	ah
	neg	al
@@3:	mov	bl, al
	inc	bl
	cmp	bl, byte ptr ds:[FIELD_SHIFT]
	jae	@@4
	mov	byte ptr ds:[FIELD_SHIFT], al
	mov	byte ptr ds:[FIELD_ROTATE_RIGHT], ah
	call	REGISTER_OPERANDS
	call	ENC_XCHG
@@4:	mov	ch, byte ptr ds:[FIELD_SHIFT]
	mov	cl, byte ptr ds:[FIELD_ROTATE_RIGHT]
	and	cl, 8
; SHIFT_FIELD_REGISTER: the value register (FIELD_REGISTER_OPERAND) shifted or rotated by the
; constant CH with the reg field CL; nothing for 0. FASTIMUL uses it for its source.
SHIFT_FIELD_REGISTER:	and	ch, ch
	je	@@1
	push	cx
	call	NEW_OPERAND
	mov	di, bp
	lds	si, dword ptr ds:[FIELD_REGISTER_OPERAND]
	call	COPY_OPERAND_FROM_DS
	push	es
	push	bp
	call	NEW_OPERAND
	pop	di
	pop	ax
	pop	cx
	mov	byte ptr es:[bp+OPND_VALUE], ch
	jmp	ENC_SHIFT_ROTATE_BODY
@@1:	ret
; REGISTER_OPERANDS: AX and ES = new operands for the register symbols CX and DX.
REGISTER_OPERANDS:	push	dx
	mov	ax, cx
	mov	dx, ax
	call	TERM_SYMBOL
	pop	dx
	push	es
	push	bp
	mov	ax, dx
	call	TERM_SYMBOL
	pop	di
	pop	ax
	ret
; COPY_OPERAND_FROM_DS: the operand at DS:0 copied to ES:0 (14h words); DS = SS again; CX, SI and DI
; are used.
COPY_OPERAND_FROM_DS:	mov	cx, 14h
	rep movsw
	push	ss
	pop	ds
	ret
; ENC_FLAG_LOGIC_BODY: the encoder of SETFLAG, MASKFLAG and FLIPFLAG, that is OR, AND and XOR (CL
; the reg field), which with a constant are made as small as its bits allow (NARROW_FLAG_OPERANDS,
; CH = 0FFh for MASKFLAG).
ENC_FLAG_LOGIC_BODY:	call	START_TWO_OPERANDS
	call	SOURCE_IS_IMMEDIATE
	jb	ARITHMETIC_REGISTER
	call	MATCH_SIZES_OR_IMMEDIATE
	les	bp, dword ptr ds:[RIGHT_OPERAND]
	call	VALUE_BY_SIZE
	mov	dl, ch
	call	far ptr NARROW_FLAG_OPERANDS
	les	bp, dword ptr ds:[RIGHT_OPERAND]
	jmp	short ARITHMETIC_IMMEDIATE
; ENC_ARITHMETIC_BODY: the encoding ENC_ARITHMETIC chooses (its operands checked, the bytes
; emitted): AX the left operand, ES:BP the right, CL the operation in the reg field's place (0 ADD
; to 38h CMP).
ENC_ARITHMETIC_BODY:	call	START_TWO_OPERANDS
	call	SOURCE_IS_IMMEDIATE
	jae	ARITHMETIC_IMMEDIATE_SIZES
; ARITHMETIC_REGISTER: a register or memory as the right operand: the opcode CL with the direction
; and word bits.
ARITHMETIC_REGISTER:	call	MATCH_SIZES
	les	bp, dword ptr ds:[LEFT_OPERAND]
	call	IS_PLAIN_REGISTER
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
	call	EMIT_OPCODE_CH_SIZED
	jmp	FLUSH_EMITTED
; ARITHMETIC_IMMEDIATE_SIZES: a constant as the right operand: it takes the left's size, then
; ARITHMETIC_IMMEDIATE.
ARITHMETIC_IMMEDIATE_SIZES:	call	MATCH_SIZES_OR_IMMEDIATE
	les	bp, dword ptr ds:[RIGHT_OPERAND]
	call	VALUE_BY_SIZE
; ARITHMETIC_IMMEDIATE: the operation CL with the constant RIGHT_OPERAND: the short form for AL, AX
; and EAX, or 80h, 81h or 83h.
ARITHMETIC_IMMEDIATE:	call	EMIT_OPERAND_SIZE
	les	bp, dword ptr ds:[LEFT_OPERAND]
	call	NEED_REG_OR_MEMORY
	call	IS_PLAIN_REGISTER
	jne	@@2
	mov	ax, word ptr es:[bp+OPND_BASE]
	call	REGISTER_NUMBER
	and	al, al
	jne	@@2
	mov	ax, word ptr es:[bp+OPND_BASE]
	cmp	ax, word ptr ds:[REG_EAX]	; "EAX"
	jne	@@1
	les	bp, dword ptr ds:[RIGHT_OPERAND]
	call	IS_SIGNED_BYTE
	jae	@@2
@@1:	les	bp, dword ptr ds:[RIGHT_OPERAND]
	or	cl, 4
	call	EMIT_SIZED_IMMEDIATE
	jmp	FLUSH_EMITTED
@@2:	mov	al, cl
	xor	al, 38h
	mov	byte ptr ds:[DEST_WRITTEN_FLAG], al
	les	bp, dword ptr ds:[RIGHT_OPERAND]
	mov	ch, 80h
	cmp	byte ptr es:[bp+OPND_SIZE], TC_BYTE
	je	@@5
	or	ch, 1
	testflag	word ptr ds:[MODE_FLAGS], MODEF_SMART
	jne	@@3
	cmp	cl, 20h
	je	@@4
	cmp	cl, 8
	je	@@4
	cmp	cl, 30h
	je	@@4
@@3:	call	IS_SIGNED_BYTE
	jb	@@4
	or	ch, 2
	jmp	short @@5
@@4:	les	bp, dword ptr ds:[LEFT_OPERAND]
	call	EMIT_OPCODE_CH
	les	bp, dword ptr ds:[RIGHT_OPERAND]
	call	EMIT_IMMEDIATE
	jmp	FLUSH_EMITTED
@@5:	les	bp, dword ptr ds:[LEFT_OPERAND]
	call	EMIT_OPCODE_CH
	les	bp, dword ptr ds:[RIGHT_OPERAND]
	call	EMIT_IMM8
	jmp	FLUSH_EMITTED
; ENC_PUSH: the encoder of PUSH.
ENC_PUSH:	call	START_ONE_OPERAND
	call	WARN_NEEDS_BRACKETS
	test	byte ptr es:[bp+OPND_SIZE], TC_TYPED
	jne	@@1
	test	byte ptr es:[bp+OPND_FLAGS], OPNDF_REGISTER+OPNDF_MEMORY
	je	@@5
@@1:	call	IS_PLAIN_REGISTER
	jne	@@4
	call	NEED_WORD_SIZE
	call	NEED_REGISTER
	mov	ax, word ptr es:[bp+OPND_BASE]
	call	REGISTER_NUMBER
	sub	al, 8
	mov	cl, al
	jae	@@2
	call	EMIT_OPERAND_SIZE
	mov	al, cl
	add	al, 8
	or	al, 50h
	call	EMIT_BYTE
	jmp	FLUSH_EMITTED
@@2:	call	SIZE_WORD_ONLY
	call	EMIT_OPSIZE
	mov	al, cl
	shl	al, 3
	cmp	al, 20h
	jae	@@3
	or	al, 6
	call	EMIT_BYTE
	jmp	FLUSH_EMITTED
@@3:	mov	ah, 0Fh
	or	al, 80h
	call	EMIT_AH_AL
	jmp	FLUSH_EMITTED
@@4:	jmp	short @@9
@@5:	les	bp, dword ptr ds:[LEFT_OPERAND]
	test	byte ptr es:[bp+OPND_STATE], OPSTF_BRACKETS
	je	@@6
	test	word ptr ds:[WARNING_FLAGS], WARNF_PQK
	je	@@6
	mov	ax, E_BRACKETS_IGNORED+ERRF_WARNING
	call	ERROR_REPORT_AX
@@6:	call	NEED_PUSH_SIZE
	testflag	word ptr ds:[MODE_FLAGS], MODEF_P186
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
@@8:	call	WORD_VALUE
	mov	ax, 5055h
	call	EMIT_AH_AL
	mov	ax, 8BECh
	call	EMIT_AH_AL
	mov	ax, 0C746h
	call	EMIT_AH_AL
	mov	al, 2
	call	EMIT_BYTE
	call	EMIT_IMM16
	mov	al, 5Dh
	call	EMIT_BYTE
	jmp	FLUSH_EMITTED
@@9:	call	NEED_POINTER_SIZE
	mov	al, byte ptr es:[bp+OPND_SIZE]
	testflag	word ptr ds:[MODE_FLAGS], MODEF_P386
	jne	@@10
	cmp	al, TC_DWORD
	jne	@@12
	mov	ax, TC_WORD*100h+2
	mov	dl, ah
	jmp	short @@13
@@10:	cmp	al, TC_QWORD
	je	@@11
	cmp	al, TC_PWORD
	jne	@@12
	mov	ax, TC_WORD*100h+4
	mov	dl, TC_DWORD
	jmp	short @@13
@@11:	mov	ax, TC_DWORD*100h+4
	mov	dl, ah
	jmp	short @@13
@@12:	call	EMIT_OPERAND_SIZE
	mov	cx, 0FF30h
	call	EMIT_OPCODE_CH
	jmp	FLUSH_EMITTED
@@13:	mov	byte ptr es:[bp+OPND_SIZE], dl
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
	mov	byte ptr es:[bp+OPND_SIZE], ah
	xor	ah, ah
	add	word ptr es:[bp+OPND_VALUE], ax
	adc	word ptr es:[bp+OPND_VALUE_HIGH], 0
	adc	byte ptr es:[bp+OPND_VALUE_TOP], ah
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
	call	NEED_POINTER_SIZE_BRACKETS
	call	IS_PLAIN_REGISTER
	jne	@@5
	call	NEED_REGISTER
	mov	ax, word ptr es:[bp+OPND_BASE]
	call	REGISTER_NUMBER
	sub	al, 8
	mov	cl, al
	jae	@@1
	call	EMIT_OPERAND_SIZE
	mov	al, cl
	add	al, 8
	or	al, 58h
	call	EMIT_BYTE
	jmp	FLUSH_EMITTED
@@1:	call	SIZE_WORD_ONLY
	call	EMIT_OPSIZE
	mov	al, cl
	cmp	al, 1
	je	@@2
	shl	al, 3
	cmp	al, 20h
	jae	@@3
	or	al, 7
	call	EMIT_BYTE
	jmp	FLUSH_EMITTED
@@2:	mov	cx, E_INVALID_OPERANDS
	call	ERROR_REPORT
	jmp	FLUSH_EMITTED
@@3:	testflag	word ptr ds:[MODE_FLAGS], MODEF_P386
	je	@@4
	mov	ah, 0Fh
	or	al, 81h
	call	EMIT_AH_AL
	jmp	FLUSH_EMITTED
@@4:	mov	cx, E_WRONG_PROCESSOR
	call	ERROR_REPORT
	jmp	FLUSH_EMITTED
@@5:	mov	byte ptr ds:[DEST_WRITTEN_FLAG], 0FFh
	call	NEED_REG_OR_MEMORY
	mov	al, byte ptr es:[bp+OPND_SIZE]
	testflag	word ptr ds:[MODE_FLAGS], MODEF_P386
	jne	@@6
	cmp	al, TC_DWORD
	jne	@@8
	mov	ax, TC_WORD*100h+2
	mov	dl, ah
	jmp	short @@9
@@6:	cmp	al, TC_QWORD
	je	@@7
	cmp	al, TC_PWORD
	jne	@@8
	mov	ax, TC_WORD*100h+4
	mov	dl, TC_DWORD
	jmp	short @@9
@@7:	mov	ax, TC_DWORD*100h+4
	mov	dl, ah
	jmp	short @@9
@@8:	call	EMIT_OPERAND_SIZE
	mov	cx, 8F00h
	call	EMIT_OPCODE_CH
	jmp	FLUSH_EMITTED
@@9:	mov	byte ptr es:[bp+OPND_SIZE], dl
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
	mov	byte ptr es:[bp+OPND_SIZE], ah
	xor	ah, ah
	add	word ptr es:[bp+OPND_VALUE], ax
	adc	word ptr es:[bp+OPND_VALUE_HIGH], 0
	adc	byte ptr es:[bp+OPND_VALUE_TOP], ah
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
; ENTER_OPERANDS: ENTER's two constants.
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
; INS_IMUL_3_OPERANDS: IMUL with three operands: DX the register, AX the register or memory, ES:BP
; the constant.
INS_IMUL_3_OPERANDS:	call	START_THREE_OPERANDS
	call	IMUL_SIZES
	les	bp, dword ptr ds:[LEFT_OPERAND]
	call	NEED_REGISTER
	les	bp, dword ptr ds:[MIDDLE_OPERAND]
	call	NEED_REG_OR_MEMORY
	les	bp, dword ptr ds:[RIGHT_OPERAND]
	call	VALUE_BY_SIZE
; IMUL_3_EMIT: IMUL register, register or memory, constant, with the operands already checked: 6Bh
; with a byte when the constant fits a signed one, else 69h.
IMUL_3_EMIT:	mov	byte ptr ds:[DEST_WRITTEN_FLAG], 0FFh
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
; INS_IMUL_2_OPERANDS: IMUL with two operands: a register, and a constant or a register or memory.
INS_IMUL_2_OPERANDS:	call	START_TWO_OPERANDS
	mov	byte ptr ds:[DEST_WRITTEN_FLAG], 0FFh
	call	SOURCE_IS_IMMEDIATE
	les	bp, dword ptr ds:[RIGHT_OPERAND]
	jb	@@2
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
@@2:	testflag	word ptr ds:[MODE_FLAGS], MODEF_P386
	je	@@3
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
; ENC_INS: the encoder of INS and OUTS (opcode CL, 6Ch or 6Eh), with AX = the string operand and ES
; = the port, which must be DX (else "Register must be DX", 65h) (INS_OUTS swaps its operands to get
; this): the string operand sized (a byte, word, or doubleword under .386), then its override and
; the sized opcode (STRING_OPERAND).
ENC_INS:	call	START_TWO_OPERANDS
	les	bp, dword ptr ds:[RIGHT_OPERAND]
	call	ERROR_NOT_SCALAR
	les	bp, dword ptr ds:[LEFT_OPERAND]
	call	NEED_REGISTER_SIZE
	call	ERROR_IMMEDIATE
	call	EMIT_OPERAND_SIZE
	les	bp, dword ptr ds:[RIGHT_OPERAND]
	call	NEED_REGISTER
	test	byte ptr es:[bp+OPND_FLAGS], OPNDF_REGISTER
	je	@@1
	mov	ax, word ptr es:[bp+OPND_BASE]
	cmp	ax, word ptr ds:[REG_DX]	; "DX"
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
	call	NEED_QWORD_OR_PWORD
	call	ERROR_IMMEDIATE
	call	EMIT_OPSIZE
	call	EMIT_0F_OPCODE
	jmp	FLUSH_EMITTED
; ENC_SYSTEM_SEGMENT_EMIT: the encoding ENC_SYSTEM_SEGMENT_BODY chooses (its operands checked, the
; bytes emitted).
ENC_SYSTEM_SEGMENT_EMIT:	call	START_ONE_OPERAND
	call	SIZE_WORD
	call	NEED_REG_OR_MEMORY
	call	EMIT_0F_OPCODE
	jmp	FLUSH_EMITTED
; ENC_BOUND: the encoder of BOUND, CL the opcode: a register, and memory of twice its size
; (MATCH_WIDER_RIGHT) or, in Ideal mode, of the same size.
ENC_BOUND:	call	START_TWO_OPERANDS
	testflag	word ptr ds:[MODE_FLAGS], MODEF_IDEAL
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
	call	SIZE_WORD
	les	bp, dword ptr ds:[RIGHT_OPERAND]
	call	SIZE_WORD
	call	NEED_REG_OR_MEMORY
	les	bp, dword ptr ds:[LEFT_OPERAND]
	call	NEED_REGISTER
	mov	ch, cl
	call	REGISTER_FIELD_SHIFTED
	les	bp, dword ptr ds:[RIGHT_OPERAND]
	call	EMIT_OPCODE_CH
	jmp	FLUSH_EMITTED
; ENC_LOAD_ACCESS_BODY: the encoding ENC_LOAD_ACCESS chooses, CL the second opcode byte: a register
; and a register or memory of one size, word or doubleword.
ENC_LOAD_ACCESS_BODY:	call	START_TWO_OPERANDS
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
@@1:	call	SOURCE_IS_IMMEDIATE
	jb	@@2
	les	bp, dword ptr ds:[RIGHT_OPERAND]
	call	ERROR_NOT_SCALAR
	call	BYTE_VALUE
	mov	ch, 0BAh
	les	bp, dword ptr ds:[LEFT_OPERAND]
	call	NEED_WORD_SIZE_BRACKETS
	call	NEED_REG_OR_MEMORY
	call	EMIT_OPERAND_SIZE
	call	EMIT_0F_OPCODE
	les	bp, dword ptr ds:[RIGHT_OPERAND]
	call	EMIT_IMM8
	jmp	FLUSH_EMITTED
@@2:	call	SAME_WORD_SIZES_SCALAR
	les	bp, dword ptr ds:[RIGHT_OPERAND]
	call	NEED_REGISTER
	mov	ch, cl
	or	ch, 83h
	call	REGISTER_FIELD_SHIFTED
	call	EMIT_OPERAND_SIZE
	les	bp, dword ptr ds:[LEFT_OPERAND]
	call	NEED_REG_OR_MEMORY
	call	EMIT_0F_OPCODE
	jmp	FLUSH_EMITTED
; ENC_BIT_SCAN_BODY: the encoding ENC_BIT_SCAN chooses, CL the second opcode byte (its operands
; checked, the bytes emitted).
ENC_BIT_SCAN_BODY:	call	START_TWO_OPERANDS
	mov	di, word ptr ds:[LEFT_OPERAND]
	mov	ax, word ptr ds:[LEFT_OPERAND+2]
	xchg	word ptr ds:[RIGHT_OPERAND], di
	xchg	word ptr ds:[RIGHT_OPERAND+2], ax
	mov	word ptr ds:[LEFT_OPERAND], di
	mov	word ptr ds:[LEFT_OPERAND+2], ax
	call	SAME_WORD_SIZES_SCALAR
	les	bp, dword ptr ds:[LEFT_OPERAND]
	call	NEED_REG_OR_MEMORY
	les	bp, dword ptr ds:[RIGHT_OPERAND]
	call	NEED_REGISTER
	mov	ch, cl
	call	REGISTER_FIELD_SHIFTED
	call	EMIT_OPERAND_SIZE
	les	bp, dword ptr ds:[LEFT_OPERAND]
	call	EMIT_0F_OPCODE
	jmp	FLUSH_EMITTED
; ENC_MOVE_EXTEND_BODY: the encoding ENC_MOVE_EXTEND chooses (its operands checked, the bytes
; emitted).
ENC_MOVE_EXTEND_BODY:	call	START_TWO_OPERANDS
	call	MOVE_EXTEND_SIZES
	les	bp, dword ptr ds:[RIGHT_OPERAND]
	call	NEED_REG_OR_MEMORY
	les	bp, dword ptr ds:[LEFT_OPERAND]
	call	NEED_REGISTER
	mov	ch, cl
	call	REGISTER_FIELD_SHIFTED
	call	EMIT_OPERAND_SIZE
	les	bp, dword ptr ds:[RIGHT_OPERAND]
	call	EMIT_0F_OPCODE_SIZED
	jmp	FLUSH_EMITTED
; ENC_SETCC_BODY: the encoding ENC_SETCC chooses (its operands checked, the bytes emitted).
ENC_SETCC_BODY:	call	START_ONE_OPERAND
	mov	byte ptr ds:[DEST_WRITTEN_FLAG], 0FFh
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
	call	SAME_WORD_SIZES_SCALAR
	les	bp, dword ptr ds:[LEFT_OPERAND]
	call	NEED_REG_OR_MEMORY
	les	bp, dword ptr ds:[RIGHT_OPERAND]
	call	NEED_REGISTER
	mov	ch, cl
	call	REGISTER_FIELD_SHIFTED
	call	EMIT_OPERAND_SIZE
	les	bp, dword ptr ds:[MIDDLE_OPERAND]
	call	ERROR_NOT_SCALAR
	call	IS_PLAIN_REGISTER
	jne	@@1
	call	NEED_REGISTER
	mov	ax, word ptr es:[bp+OPND_BASE]
	cmp	ax, word ptr ds:[REG_CL]	; "CL"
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
	call	NEED_WORD_SIZE_BRACKETS
	call	NEED_REGISTER
	call	EMIT_OPERAND_SIZE
	call	REGISTER_FIELD
	or	al, 0C8h
	mov	ah, 0Fh
	call	EMIT_AH_AL
	jmp	FLUSH_EMITTED
; ENC_EXCHANGE_ADD_BODY: the encoding ENC_EXCHANGE_ADD chooses, CL the second opcode byte: a
; register or memory, and a register of the same size.
ENC_EXCHANGE_ADD_BODY:	call	START_TWO_OPERANDS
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
; AX..DI; the segment registers ES:BP, CS, SS, DS, FS, GS give 8-13, and CR0, CR2, CR3 8-10,
; DR0-DR3, DR6, DR7 11-16, TR3-TR7 17-21.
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
; when its base register (OPNDF_REGISTER) or index register (OPNDF_INDEX) is SP or BP (ESP, EBP),
; else DEFAULT_SEGMENT_REG (DS, or ES:BP for a string destination).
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
@@2:	mov	ax, word ptr ds:[REG_SS]	; "SS"
	ret
; REGISTER_FIELD, REGISTER_FIELD_SHIFTED: AL = the number (REGISTER_NUMBER) of the register operand
; ES:BP (OPNDF_REGISTER, OPND_BASE); a segment or special register (number 8 or more) gives "Illegal
; use of segment register" and 0; for an operand without a register AL is left as it was.
; REGISTER_FIELD_SHIFTED puts the number shifted into a ModR/M byte's reg field (shl 3) in CL and
; AL.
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
	shl	al, 3
	mov	cl, al
	ret
; EMIT_SIZED_IMMEDIATE: the opcode CL (with the word bit) and the immediate.
EMIT_SIZED_IMMEDIATE:	cmp	byte ptr es:[bp+OPND_SIZE], TC_BYTE
	je	@@1
	or	cl, 1
@@1:	mov	al, cl
	call	EMIT_BYTE
	jmp	EMIT_IMMEDIATE
; INDIRECT_JUMP_FORM: emit an indirect JMP or CALL through the register or memory operand ES:BP: FFh
; with reg field CL (20h JMP, 10h CALL; CL or 8 for the far form), the form chosen by the size: a
; word is near; without .386 any other size is far; under .386 six bytes are far with a 32-bit
; offset, and other sizes near 32-bit when OPSTF_ADDR32 is set or (OPSTF_ADDR16 clear) the current
; segment is USE32, else far 16-bit; with the operand-size prefix each form needs.
INDIRECT_JUMP_FORM:	mov	al, byte ptr es:[bp+OPND_SIZE]
	cmp	al, TC_WORD
	je	@@2
	testflag	word ptr ds:[MODE_FLAGS], MODEF_P386
	je	@@1
	cmp	al, TC_PWORD
	je	@@3
	call	IS_32BIT_OPERAND
	jb	@@4
@@1:	or	cl, 8
@@2:	call	EMIT_OPSIZE_16
	mov	ch, 0FFh
	jmp	EMIT_OPCODE_CH
@@3:	or	cl, 8
@@4:	call	EMIT_OPSIZE_32
	mov	ch, 0FFh
	jmp	EMIT_OPCODE_CH
; EMIT_RELATIVE_JUMP: emit a near jump or call: CHECK_NEAR_TARGET, then the opcode CL (E8h, E9h, or
; a Jcc's second byte) and the displacement from the end of the instruction to the target ES:BP:
; 32-bit when IS_32BIT_OPERAND, else 16-bit, each with the operand-size prefix it needs
; (EMIT_OPSIZE_32, EMIT_OPSIZE_16); JUMP_DISP_32 and JUMP_DISP_16 make the field, and JUMP_DISP_16
; checks the range.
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
; JCXZ) and the one-byte displacement to the target ES:BP (its value less the location counter and
; 2; JUMP_DISP_8 checks the range).
EMIT_SHORT_JUMP:	call	CHECK_NEAR_TARGET
	call	MINUS_LOCATION
	sub	word ptr es:[bp+OPND_VALUE], 2
	sbb	word ptr es:[bp+OPND_VALUE_HIGH], 0
	sbb	byte ptr es:[bp+OPND_VALUE_TOP], 0
	call	JUMP_DISP_8
	mov	al, cl
	call	EMIT_BYTE
	jmp	EMIT_IMM8
; CHECK_NEAR_TARGET: a near jump or call must stay in the segment CS is assumed to: else "Near jump
; or call to different CS".
CHECK_NEAR_TARGET:	mov	ax, word ptr ds:[CURRENT_SEGMENT]
	testflag	word ptr ds:[MODE_FLAGS], MODEF_IDEAL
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
	xchg	dx, ax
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
; EMIT_FPU_SIZED, EMIT_FPU_OPCODE: a coprocessor instruction with a memory operand ES:BP: the opcode
; CH (EMIT_FPU_SIZED sets its bit 2, CH or 4, unless the operand is a doubleword), then the ModR/M
; byte and displacement. Without /e an FWAIT comes first, except when a 287 or 387 is selected
; (MODEF_P287, set by .287 and .387 and also by .286 and later); under /e the FWAIT comes with the
; emulator's fixup (slot EMU_FIDRQQ, or with a segment override the fixups from FPU_SEG_FIXUPS_1 and
; FPU_SEG_FIXUPS_2 where nonzero, and the override byte); a forward-referenced operand gets a plain
; FWAIT.
EMIT_FPU_SIZED:	cmp	byte ptr es:[bp+OPND_SIZE], TC_DWORD
	je	EMIT_FPU_OPCODE
	or	ch, 4
EMIT_FPU_OPCODE:	testflag	word ptr ds:[MODE_FLAGS], MODEF_EMUL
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
@@4:	testflag	word ptr ds:[MODE_FLAGS], MODEF_P287	; (*1)
	jne	EMIT_OPCODE_CH
@@5:	mov	al, 9Bh
	call	EMIT_BYTE
	jmp	short EMIT_OPCODE_CH
; EMIT_OPCODE_CH_SIZED: the operand-size prefix by the operand ES:BP's size, then
; EMIT_OPCODE_CH_WORD_BIT.
EMIT_OPCODE_CH_SIZED:	call	EMIT_OPERAND_SIZE
; EMIT_OPCODE_CH_WORD_BIT: EMIT_OPCODE_CH with the word bit set unless ES:BP is a byte operand.
EMIT_OPCODE_CH_WORD_BIT:	cmp	byte ptr es:[bp+OPND_SIZE], TC_BYTE
	je	EMIT_OPCODE_CH
	or	ch, 1
; EMIT_OPCODE_CH: the prefixes the operand ES:BP needs (EMIT_SEGMENT_PREFIX), the opcode CH, then
; the ModR/M byte with the reg field CL and the displacement.
EMIT_OPCODE_CH:	call	EMIT_SEGMENT_PREFIX
; EMIT_OPCODE_MODRM: the opcode byte CH, then the ModR/M bytes.
EMIT_OPCODE_MODRM:	mov	al, ch
	call	EMIT_BYTE
	jmp	EMIT_MODRM
; EMIT_FPU_REGISTER_FORM: a coprocessor instruction on a stack register: under /e the emulator's
; fixup (slot EMU_FIDRQQ) and an FWAIT; otherwise an FWAIT unless a 287 or 387 is selected
; (MODEF_P287, set by .287 and .387 and also by .286 and later); then CH, and CL or C0h or the ST(i)
; number of ES:BP (OPND_VALUE).
EMIT_FPU_REGISTER_FORM:	testflag	word ptr ds:[MODE_FLAGS], MODEF_EMUL
	je	@@1
	mov	di, EMU_FIDRQQ
	call	EMULATOR_FIXUP
	jmp	short @@2
@@1:	testflag	word ptr ds:[MODE_FLAGS], MODEF_P287
	jne	@@3
@@2:	mov	al, 9Bh
	call	EMIT_BYTE
@@3:	mov	ax, cx
	or	al, 0C0h
	or	al, byte ptr es:[bp+OPND_VALUE]
	jmp	EMIT_AH_AL
; EMIT_0F_OPCODE_SIZED, EMIT_0F_OPCODE: a two-byte opcode 0Fh, CH (word bit set unless a byte
; operand), then the ModR/M byte and displacement.
EMIT_0F_OPCODE_SIZED:	cmp	byte ptr es:[bp+OPND_SIZE], TC_BYTE
	je	EMIT_0F_OPCODE
	or	ch, 1
EMIT_0F_OPCODE:	call	EMIT_SEGMENT_PREFIX
	mov	ah, 0Fh
	mov	al, ch
	call	EMIT_AH_AL
	jmp	EMIT_MODRM
; START_OPERAND_ONLY: an encoder begins with the operand ES:BP kept (LEFT_OPERAND) and the line's
; code bytes cleared, not resolved.
START_OPERAND_ONLY:	mov	word ptr ds:[LEFT_OPERAND], bp
	mov	word ptr ds:[LEFT_OPERAND+2], es
	jmp	CLEAR_EMITTED
; START_ONE_OPERAND, START_TWO_OPERANDS, START_THREE_OPERANDS, START_OPERAND_ONLY: an encoder
; begins: DEST_WRITTEN_FLAG cleared, the operands kept (ONE: ES:BP at LEFT_OPERAND; TWO: AX left at
; LEFT_OPERAND, ES:BP right at RIGHT_OPERAND; THREE: DX left, AX middle at MIDDLE_OPERAND, ES:BP
; right), the line's code bytes cleared and every operand made final (RESOLVE_OPERAND), CX kept;
; ES:BP is left at the last operand. START_OPERAND_ONLY (above) only keeps ES:BP and clears the code
; bytes.
START_ONE_OPERAND:	mov	byte ptr ds:[DEST_WRITTEN_FLAG], 0
	mov	word ptr ds:[LEFT_OPERAND], bp
	mov	word ptr ds:[LEFT_OPERAND+2], es
	call	CLEAR_EMITTED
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
; RESOLVE_TWO_OPERANDS: LEFT_OPERAND and RIGHT_OPERAND made final (RESOLVE_OPERAND); CX is kept, ES
; = the right one.
RESOLVE_TWO_OPERANDS:	les	bp, dword ptr ds:[LEFT_OPERAND]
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
	push	cx
	les	bp, dword ptr ds:[LEFT_OPERAND]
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
JMP_TARGET_KIND_RET:	ret
; JMP_OVERRIDE_TEST: carry for a JMP target with a segment override (outside Ideal mode).
JMP_OVERRIDE_TEST:	testflag	word ptr ds:[MODE_FLAGS], MODEF_IDEAL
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
@@2:	testflag	word ptr ds:[MODE_FLAGS], MODEF_IDEAL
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
; WARN_NEEDS_BRACKETS: an address operand ES:BP written without brackets (TC_TYPED) is made a memory
; operand (MAKE_MEMORY_OPERAND) in any mode; in Ideal mode with the warning on (WARNF_BRK), "Pointer
; expression needs brackets" (E_POINTER_NEEDS_BRACKETS).
WARN_NEEDS_BRACKETS:	test	byte ptr es:[bp+OPND_SIZE], TC_TYPED
	jne	@@1
	ret
@@1:	call	MAKE_MEMORY_OPERAND
	testflag	word ptr ds:[MODE_FLAGS], MODEF_IDEAL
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
; CHECK_OPERAND_SIZE: an expression operand ES:BP must be at most a doubleword (OPND_SIZE below 4):
; a larger size code has its size cleared and "Argument to operation or instruction has illegal
; size" (error E_ILLEGAL_ARGUMENT_SIZE, ERROR_ILLEGAL_SIZE).
CHECK_OPERAND_SIZE:	cmp	byte ptr es:[bp+OPND_SIZE], TC_QWORD
	jae	ERROR_ILLEGAL_SIZE
	ret
; ERROR_ILLEGAL_SIZE: "Argument to operation or instruction has illegal size" (error
; E_ILLEGAL_ARGUMENT_SIZE); the operand size cleared.
ERROR_ILLEGAL_SIZE	label	near
	mov	byte ptr es:[bp+OPND_SIZE], TC_NONE
	mov	ax, E_ILLEGAL_ARGUMENT_SIZE
	jmp	ERROR_REPORT_AX
; SIZE_BYTE: MATCH_OPERAND_SIZE with a byte, after WARN_NEEDS_BRACKETS.
SIZE_BYTE:	call	WARN_NEEDS_BRACKETS
	mov	al, TC_BYTE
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
; SIZE_WORD: MATCH_OPERAND_SIZE with a word, after WARN_NEEDS_BRACKETS.
SIZE_WORD:	call	WARN_NEEDS_BRACKETS
; SIZE_WORD_ONLY: MATCH_OPERAND_SIZE with a word.
SIZE_WORD_ONLY:	mov	al, TC_WORD
	jmp	MATCH_OPERAND_SIZE
; SIZE_DWORD: MATCH_OPERAND_SIZE with a doubleword.
SIZE_DWORD:	mov	al, TC_DWORD
	jmp	MATCH_OPERAND_SIZE
; NEED_WORD_SIZE_SCALAR: NEED_WORD_SIZE for an operand that must not be an address
; (ERROR_NOT_SCALAR).
NEED_WORD_SIZE_SCALAR:	call	ERROR_NOT_SCALAR
	jmp	short NEED_WORD_SIZE
; NEED_WORD_SIZE_BRACKETS: NEED_WORD_SIZE after WARN_NEEDS_BRACKETS.
NEED_WORD_SIZE_BRACKETS:	call	WARN_NEEDS_BRACKETS
; NEED_WORD_SIZE: the operand ES:BP must be a word, or a doubleword under .386: else error
; E_ILLEGAL_ARGUMENT_SIZE. No size: a word, or under .386 the warning E_NEED_TYPE_OVERRIDE and the
; segment's word size.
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
@@1:	testflag	word ptr ds:[MODE_FLAGS], MODEF_P386
	je	@@4
	ret
@@2:	testflag	word ptr ds:[MODE_FLAGS], MODEF_P386
	je	@@3
	mov	ax, E_NEED_TYPE_OVERRIDE+ERRF_WARNING
	jmp	short ERROR_DEFAULT_SIZE
@@3:	mov	byte ptr es:[bp+OPND_SIZE], TC_WORD
	ret
@@4:	mov	ax, E_ILLEGAL_ARGUMENT_SIZE
; ERROR_DEFAULT_SIZE: the operand given its default size, then ERROR_REPORT_AX.
ERROR_DEFAULT_SIZE:	push	ax
	call	SEGMENT_WORD_SIZE
	mov	byte ptr es:[bp+OPND_SIZE], al
	pop	ax
	jmp	ERROR_REPORT_AX
; NEED_REGISTER_SIZE_SCALAR: CHECK_REGISTER_SIZE for an operand that must not be an address
; (ERROR_NOT_SCALAR).
NEED_REGISTER_SIZE_SCALAR:	call	ERROR_NOT_SCALAR
	jmp	short CHECK_REGISTER_SIZE
; NEED_REGISTER_SIZE: CHECK_REGISTER_SIZE after WARN_NEEDS_BRACKETS.
NEED_REGISTER_SIZE:	call	WARN_NEEDS_BRACKETS
; CHECK_REGISTER_SIZE: the operand ES:BP must be a byte, a word, or a doubleword under .386: else
; error E_ILLEGAL_ARGUMENT_SIZE; no size gives the warning E_NEED_TYPE_OVERRIDE; both then set the
; segment's word size.
CHECK_REGISTER_SIZE:	call	OPERAND_TYPE_SIZE
	jb	@@2
	mov	al, byte ptr es:[bp+OPND_SIZE]
	cmp	al, TC_QWORD
	jae	@@3
	cmp	al, TC_DWORD
	je	@@1
	ret
@@1:	testflag	word ptr ds:[MODE_FLAGS], MODEF_P386
	je	@@3
	ret
@@2:	mov	ax, E_NEED_TYPE_OVERRIDE+ERRF_WARNING
	jmp	ERROR_DEFAULT_SIZE
@@3:	mov	ax, E_ILLEGAL_ARGUMENT_SIZE
	jmp	ERROR_DEFAULT_SIZE
; SIZE_TBYTE: MATCH_OPERAND_SIZE with ten bytes, after WARN_NEEDS_BRACKETS.
SIZE_TBYTE:	call	WARN_NEEDS_BRACKETS
	mov	al, TC_TBYTE
	jmp	MATCH_OPERAND_SIZE
; NEED_REAL_SIZE: CHECK_REAL_SIZE after WARN_NEEDS_BRACKETS.
NEED_REAL_SIZE:	call	WARN_NEEDS_BRACKETS
; CHECK_REAL_SIZE: the operand ES:BP must be a doubleword or quadword: else error
; E_ILLEGAL_ARGUMENT_SIZE or the warning E_NEED_TYPE_OVERRIDE, and the size a quadword.
CHECK_REAL_SIZE:	call	OPERAND_TYPE_SIZE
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
; ERROR_SIZE_REAL: the operand's size set to a quadword (size code 4) and the error AX reported
; (E_NEED_TYPE_OVERRIDE for a missing size, E_ILLEGAL_ARGUMENT_SIZE for a wrong one).
ERROR_SIZE_REAL:	mov	byte ptr es:[bp+OPND_SIZE], TC_QWORD
	jmp	ERROR_REPORT_AX
; NEED_REAL_OR_TBYTE: the operand ES:BP must be a doubleword, quadword or ten bytes (FLD, FSTP):
; else error E_ILLEGAL_ARGUMENT_SIZE or E_NEED_TYPE_OVERRIDE.
NEED_REAL_OR_TBYTE:	call	WARN_NEEDS_BRACKETS
	call	OPERAND_TYPE_SIZE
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
; NEED_INTEGER_SIZE: the operand ES:BP must be a word, doubleword or quadword (FILD, FISTP): else
; error E_ILLEGAL_ARGUMENT_SIZE or the warning E_NEED_TYPE_OVERRIDE.
NEED_INTEGER_SIZE:	call	WARN_NEEDS_BRACKETS
	call	OPERAND_TYPE_SIZE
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
; NEED_WORD_OR_DWORD: the operand ES:BP must be a word or doubleword: else error
; E_ILLEGAL_ARGUMENT_SIZE or E_NEED_TYPE_OVERRIDE and the size set to 3.
NEED_WORD_OR_DWORD:	call	WARN_NEEDS_BRACKETS
	call	OPERAND_TYPE_SIZE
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
; NEED_JUMP_SIZE: an indirect jump's operand size: word to quadword, six bytes only under .386; a
; missing size gets the segment's word size (in Ideal mode with the warning E_NEED_TYPE_OVERRIDE).
NEED_JUMP_SIZE:	call	WARN_NEEDS_BRACKETS
	call	OPERAND_TYPE_SIZE
	jb	@@2
	mov	al, byte ptr es:[bp+OPND_SIZE]
	cmp	al, TC_WORD
	jb	@@4
	cmp	al, TC_TBYTE
	jae	@@4
	cmp	al, TC_PWORD
	je	@@1
	ret
@@1:	testflag	word ptr ds:[MODE_FLAGS], MODEF_P386
	je	@@4
	ret
@@2:	testflag	word ptr ds:[MODE_FLAGS], MODEF_IDEAL
	jne	@@3
	call	SEGMENT_WORD_SIZE
	mov	byte ptr es:[bp+OPND_SIZE], al
	ret
@@3:	mov	ax, E_NEED_TYPE_OVERRIDE+ERRF_WARNING
	jmp	ERROR_DEFAULT_SIZE
@@4:	mov	ax, E_ILLEGAL_ARGUMENT_SIZE
	jmp	ERROR_DEFAULT_SIZE
; NEED_QWORD_OR_PWORD: the operand ES:BP must be a quadword or six bytes: none becomes six bytes (in
; Ideal mode error E_NEED_TYPE_OVERRIDE).
NEED_QWORD_OR_PWORD:	call	WARN_NEEDS_BRACKETS
	call	OPERAND_TYPE_SIZE
	jb	@@1
	mov	al, byte ptr es:[bp+OPND_SIZE]
	cmp	al, TC_QWORD
	jb	@@3
	cmp	al, TC_TBYTE
	jae	@@3
	ret
@@1:	testflag	word ptr ds:[MODE_FLAGS], MODEF_IDEAL
	jne	@@2
	mov	byte ptr es:[bp+OPND_SIZE], TC_PWORD
	ret
@@2:	mov	ax, E_NEED_TYPE_OVERRIDE+ERRF_WARNING
	jmp	short @@4
@@3:	mov	ax, E_ILLEGAL_ARGUMENT_SIZE
@@4:	mov	byte ptr es:[bp+OPND_SIZE], TC_PWORD
	jmp	ERROR_REPORT_AX
; NEED_PUSH_SIZE: PUSH_OPERAND_SIZE for an operand that must not be an address (ERROR_NOT_SCALAR).
NEED_PUSH_SIZE:	call	ERROR_NOT_SCALAR
; PUSH_OPERAND_SIZE: a pushed constant's size: one CONSTANT_SIZE leaves without a size becomes a
; word, or a doubleword when IS_32BIT_OPERAND (a 32-bit segment or override under .386); a sized one
; must be at most a word, or a doubleword under .386, else error E_ILLEGAL_ARGUMENT_SIZE and the
; segment's word size (ERROR_DEFAULT_SIZE).
PUSH_OPERAND_SIZE:	call	CONSTANT_SIZE
	jb	@@2
	mov	al, byte ptr es:[bp+OPND_SIZE]
	cmp	al, TC_QWORD
	jae	@@4
	cmp	al, TC_DWORD
	je	@@1
	ret
@@1:	testflag	word ptr ds:[MODE_FLAGS], MODEF_P386
	je	@@4
	ret
@@2:	call	IS_32BIT_OPERAND
	mov	byte ptr es:[bp+OPND_SIZE], TC_WORD
	jae	@@3
	mov	byte ptr es:[bp+OPND_SIZE], TC_DWORD
@@3:	ret
@@4:	mov	ax, E_ILLEGAL_ARGUMENT_SIZE
	jmp	ERROR_DEFAULT_SIZE
; NEED_POINTER_SIZE_BRACKETS: NEED_POINTER_SIZE after WARN_NEEDS_BRACKETS.
NEED_POINTER_SIZE_BRACKETS:	call	WARN_NEEDS_BRACKETS
; NEED_POINTER_SIZE: the operand ES:BP must be a word or doubleword, or under .386 also a quadword
; or six bytes (PUSH, POP and CALL arguments): else error E_ILLEGAL_ARGUMENT_SIZE and the segment's
; word size; a missing size becomes a word, except under .386 (the warning E_NEED_TYPE_OVERRIDE and
; the segment's word size).
NEED_POINTER_SIZE:	call	OPERAND_TYPE_SIZE
	jb	@@2
	mov	al, byte ptr es:[bp+OPND_SIZE]
	cmp	al, TC_WORD
	jb	@@4
	cmp	al, TC_QWORD
	jae	@@1
	ret
@@1:	cmp	al, TC_TBYTE
	jae	@@4
	testflag	word ptr ds:[MODE_FLAGS], MODEF_P386
	je	@@4
	ret
@@2:	testflag	word ptr ds:[MODE_FLAGS], MODEF_P386
	je	@@3
	mov	ax, E_NEED_TYPE_OVERRIDE+ERRF_WARNING
	jmp	ERROR_DEFAULT_SIZE
@@3:	mov	byte ptr es:[bp+OPND_SIZE], TC_WORD
	ret
@@4:	mov	ax, E_ILLEGAL_ARGUMENT_SIZE
	jmp	ERROR_DEFAULT_SIZE
; NEED_WORD_386: the operand ES:BP must be a word, or a doubleword under .386: else error
; E_ILLEGAL_ARGUMENT_SIZE; a missing size is let pass.
NEED_WORD_386:	call	OPERAND_TYPE_SIZE
	jb	@@1
	mov	al, byte ptr es:[bp+OPND_SIZE]
	cmp	al, TC_WORD
	jb	@@2
	cmp	al, TC_QWORD
	jae	@@2
	testflag	word ptr ds:[MODE_FLAGS], MODEF_P386
	jne	@@1
	cmp	al, TC_DWORD
	je	@@2
@@1:	ret
@@2:	mov	ax, E_ILLEGAL_ARGUMENT_SIZE
	jmp	ERROR_DEFAULT_SIZE
; MATCH_SIZES_OR_IMMEDIATE, MATCH_WORD_SIZES: MATCH_SIZES for instructions whose right operand may
; be an immediate (it takes the left's size), or that take only words and doublewords.
MATCH_SIZES_OR_IMMEDIATE:	les	bp, dword ptr ds:[RIGHT_OPERAND]
	call	ERROR_NOT_SCALAR
	les	bp, dword ptr ds:[LEFT_OPERAND]
	call	WARN_NEEDS_BRACKETS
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
@@3:	testflag	word ptr ds:[MODE_FLAGS], MODEF_P386
	je	@@4
	ret
	mov	ax, E_OPERAND_TYPES_DIFFER
	jmp	short ERROR_SIZES_DEFAULT
@@4:	mov	ax, E_ILLEGAL_ARGUMENT_SIZE
	jmp	short ERROR_SIZES_DEFAULT
@@5:	mov	ax, E_NEED_TYPE_OVERRIDE+ERRF_WARNING
	jmp	short ERROR_SIZES_DEFAULT
; MATCH_SIZES: the two operands (LEFT_OPERAND, RIGHT_OPERAND) must have one size, a byte, word or
; doubleword: one without a size takes the other's; different sizes, or none, are errors
; (ERROR_SIZES_DEFAULT then gives both the segment's word size).
MATCH_SIZES:	les	bp, dword ptr ds:[RIGHT_OPERAND]
	call	WARN_NEEDS_BRACKETS
	les	bp, dword ptr ds:[LEFT_OPERAND]
	call	WARN_NEEDS_BRACKETS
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
	cmp	al, TC_DWORD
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
@@3:	testflag	word ptr ds:[MODE_FLAGS], MODEF_P386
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
MATCH_WORD_SIZES:	les	bp, dword ptr ds:[RIGHT_OPERAND]
	call	ERROR_NOT_SCALAR
	les	bp, dword ptr ds:[LEFT_OPERAND]
	call	WARN_NEEDS_BRACKETS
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
@@3:	testflag	word ptr ds:[MODE_FLAGS], MODEF_P386
	je	@@4
	ret
	mov	ax, E_NEED_TYPE_OVERRIDE
	jmp	ERROR_SIZES_DEFAULT
@@4:	mov	ax, E_ILLEGAL_ARGUMENT_SIZE
	jmp	ERROR_SIZES_DEFAULT
@@5:	testflag	word ptr ds:[MODE_FLAGS], MODEF_P386
	je	@@6
	mov	ax, E_NEED_TYPE_OVERRIDE+ERRF_WARNING
	jmp	ERROR_SIZES_DEFAULT
@@6:	les	bp, dword ptr ds:[LEFT_OPERAND]
	mov	byte ptr es:[bp+OPND_SIZE], TC_WORD
	les	bp, dword ptr ds:[RIGHT_OPERAND]
	mov	byte ptr es:[bp+OPND_SIZE], TC_WORD
	ret
; MATCH_WIDER_RIGHT, ERROR_WIDER_DEFAULT: BOUND's operand sizes (ENC_BOUND, outside Ideal mode): the
; right operand must be the next size above the left's, a word and a doubleword or (under .386) a
; doubleword and a quadword (size code 4); an operand with no size takes it from the other. A left
; that is not a word or doubleword is error E_ILLEGAL_ARGUMENT_SIZE, a mismatch error
; E_NEED_TYPE_OVERRIDE; when neither has a size, error E_NEED_TYPE_OVERRIDE under .386, else a word
; and a doubleword are given. ERROR_WIDER_DEFAULT gives the left the segment's word size and the
; right the next size, then reports AX.
MATCH_WIDER_RIGHT:	les	bp, dword ptr ds:[RIGHT_OPERAND]
	call	WARN_NEEDS_BRACKETS
	les	bp, dword ptr ds:[LEFT_OPERAND]
	call	WARN_NEEDS_BRACKETS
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
	cmp	al, TC_QWORD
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
	cmp	al, TC_DWORD
	je	@@3
	ret
@@3:	testflag	word ptr ds:[MODE_FLAGS], MODEF_P386
	je	@@5
	ret
@@4:	mov	ax, E_NEED_TYPE_OVERRIDE
	jmp	short ERROR_WIDER_DEFAULT
@@5:	mov	ax, E_ILLEGAL_ARGUMENT_SIZE
	jmp	short ERROR_WIDER_DEFAULT
@@6:	testflag	word ptr ds:[MODE_FLAGS], MODEF_P386
	je	@@7
	mov	ax, E_NEED_TYPE_OVERRIDE+ERRF_WARNING
	jmp	short ERROR_WIDER_DEFAULT
@@7:	les	bp, dword ptr ds:[LEFT_OPERAND]
	mov	byte ptr es:[bp+OPND_SIZE], TC_WORD
	les	bp, dword ptr ds:[RIGHT_OPERAND]
	mov	byte ptr es:[bp+OPND_SIZE], TC_DWORD
	ret
ERROR_WIDER_DEFAULT:	push	ax
	call	SEGMENT_WORD_SIZE
	les	bp, dword ptr ds:[LEFT_OPERAND]
	mov	byte ptr es:[bp+OPND_SIZE], al
	inc	al
	les	bp, dword ptr ds:[RIGHT_OPERAND]
	mov	byte ptr es:[bp+OPND_SIZE], al
	pop	ax
	jmp	ERROR_REPORT_AX
; SAME_WORD_SIZES_SCALAR: SAME_WORD_SIZES for a right operand that must not be an address
; (ERROR_NOT_SCALAR).
SAME_WORD_SIZES_SCALAR:	les	bp, dword ptr ds:[RIGHT_OPERAND]
	call	ERROR_NOT_SCALAR
	jmp	short SAME_WORD_SIZES_LEFT
; SAME_WORD_SIZES: the two operands must share one size, a word or (under .386) a doubleword; one
; without a size takes the other's.
SAME_WORD_SIZES:	les	bp, dword ptr ds:[RIGHT_OPERAND]
	call	WARN_NEEDS_BRACKETS
; SAME_WORD_SIZES_LEFT: the rest of SAME_WORD_SIZES, from the left operand on.
SAME_WORD_SIZES_LEFT:	les	bp, dword ptr ds:[LEFT_OPERAND]
	call	WARN_NEEDS_BRACKETS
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
	cmp	al, TC_DWORD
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
@@3:	testflag	word ptr ds:[MODE_FLAGS], MODEF_P386
	je	@@5
	ret
@@4:	mov	ax, E_OPERAND_TYPES_DIFFER
	jmp	ERROR_SIZES_DEFAULT
@@5:	mov	ax, E_ILLEGAL_ARGUMENT_SIZE
	jmp	ERROR_SIZES_DEFAULT
@@6:	testflag	word ptr ds:[MODE_FLAGS], MODEF_P386
	je	@@7
	mov	ax, E_NEED_TYPE_OVERRIDE+ERRF_WARNING
	jmp	ERROR_SIZES_DEFAULT
@@7:	les	bp, dword ptr ds:[LEFT_OPERAND]
	mov	byte ptr es:[bp+OPND_SIZE], TC_WORD
	les	bp, dword ptr ds:[RIGHT_OPERAND]
	mov	byte ptr es:[bp+OPND_SIZE], TC_WORD
	ret
; MATCH_FAR_PTR_RIGHT: the right operand made the next size above the left's (word to doubleword,
; doubleword to six bytes) or the left from the right's; mismatch error E_OPERAND_TYPES_DIFFER.
MATCH_FAR_PTR_RIGHT:	les	bp, dword ptr ds:[RIGHT_OPERAND]
	call	WARN_NEEDS_BRACKETS
	les	bp, dword ptr ds:[LEFT_OPERAND]
	call	ERROR_NOT_SCALAR
	call	OPERAND_TYPE_SIZE
	jb	@@3
	mov	al, byte ptr es:[bp+OPND_SIZE]
	cmp	al, TC_WORD
	jb	@@7
	cmp	al, TC_QWORD
	jae	@@7
	inc	al
	cmp	al, TC_QWORD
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
	cmp	al, TC_PWORD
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
	cmp	al, TC_DWORD
	je	@@8
	ret
@@5:	mov	ax, E_OPERAND_TYPES_DIFFER
	jmp	short @@10
@@6:	testflag	word ptr ds:[MODE_FLAGS], MODEF_P386
	je	@@9
	mov	ax, E_NEED_TYPE_OVERRIDE+ERRF_WARNING
	jmp	short @@10
@@7:	mov	ax, E_ILLEGAL_ARGUMENT_SIZE
	jmp	short @@10
@@8:	testflag	word ptr ds:[MODE_FLAGS], MODEF_P386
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
	cmp	al, TC_QWORD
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
; ERROR_CLEAR_SIZES: both operands' sizes cleared, then ERROR_REPORT_AX.
ERROR_CLEAR_SIZES:	les	bp, dword ptr ds:[LEFT_OPERAND]
	mov	byte ptr es:[bp+OPND_SIZE], TC_NONE
	les	bp, dword ptr ds:[RIGHT_OPERAND]
	mov	byte ptr es:[bp+OPND_SIZE], TC_NONE
	jmp	ERROR_REPORT_AX
; MOVE_EXTEND_SIZES, IMUL_SIZES: MOVSX/MOVZX's and three-operand IMUL's operand sizes checked.
MOVE_EXTEND_SIZES:	les	bp, dword ptr ds:[RIGHT_OPERAND]
	call	WARN_NEEDS_BRACKETS
	les	bp, dword ptr ds:[LEFT_OPERAND]
	call	ERROR_NOT_SCALAR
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
	cmp	al, TC_DWORD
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
@@3:	cmp	al, TC_DWORD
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
IMUL_SIZES:	les	bp, dword ptr ds:[MIDDLE_OPERAND]
	call	WARN_NEEDS_BRACKETS
	les	bp, dword ptr ds:[RIGHT_OPERAND]
	call	ERROR_NOT_SCALAR
	les	bp, dword ptr ds:[LEFT_OPERAND]
	call	WARN_NEEDS_BRACKETS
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
	cmp	al, TC_DWORD
	je	@@8
	ret
@@3:	mov	ax, E_ILLEGAL_ARGUMENT_SIZE
	jmp	short @@10
@@4:	mov	ax, E_OPERAND_TYPES_DIFFER
	jmp	short @@10
@@5:	testflag	word ptr ds:[MODE_FLAGS], MODEF_P386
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
@@8:	testflag	word ptr ds:[MODE_FLAGS], MODEF_P386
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
; NEED_REG_OR_MEMORY: the operand ES:BP must be a plain register (then NEED_REGISTER) or in memory
; (else ERROR_IMMEDIATE).
NEED_REG_OR_MEMORY:	call	IS_PLAIN_REGISTER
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
	and	byte ptr es:[bp+OPND_FLAGS], 0FCh
	xor	ax, ax
	mov	word ptr es:[bp+OPND_NUMBER_NAME], ax
	mov	word ptr es:[bp+OPND_VALUE], ax
	mov	word ptr es:[bp+OPND_VALUE_HIGH], ax
	mov	byte ptr es:[bp+OPND_VALUE_TOP], al
	call	DROP_RELOCATION
@@7:	ret
; CHECK_NO_REGISTERS, ERROR_REGISTERS_IN_VALUE, NEED_PLAIN_VALUE: an operand that must be a value
; cannot hold registers: "Illegal memory reference", "Illegal use of register".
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
; EMIT_FAR_16): registers are errors (ERROR_REGISTERS_IN_VALUE); the value must fit 16 bits, signed
; or unsigned (OPND_VALUE_HIGH the sign of OPND_VALUE_TOP), else "Constant too large" (3Fh), the
; value cleared. Its relocation is kept.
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
; WORD_ADDRESS_VALUE, DWORD_ADDRESS_VALUE: the address value of a DW item, or of a DD item given as
; a 32-bit offset (DATA_ITEM_DD under 32-bit addressing): registers are errors
; (ERROR_REGISTERS_IN_VALUE); an OPND_RELOC kind 3 becomes kind 1 (an offset) and a kind 2 loses its
; fixup; WORD_ADDRESS_VALUE then requires the value to fit 16 bits (OPND_VALUE_HIGH the sign of
; OPND_VALUE_TOP), else "Constant too large", the value cleared.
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
@@2:	call	DROP_RELOCATION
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
@@3:	jmp	DROP_RELOCATION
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
; VALUE_BY_SIZE: the operand ES:BP's constant checked by its size: WORD_VALUE for a word, BYTE_VALUE
; for a byte; any other size (a doubleword) gets no range check, only NEED_PLAIN_VALUE, into which
; it falls.
VALUE_BY_SIZE:	mov	al, byte ptr es:[bp+OPND_SIZE]
	cmp	al, TC_WORD
	je	WORD_VALUE
	cmp	al, TC_BYTE
	je	BYTE_VALUE
NEED_PLAIN_VALUE:	test	byte ptr es:[bp+OPND_FLAGS], not (OPNDF_NUMBER_IS_TEXT+OPNDF_NEGATIVE+OPNDF_RELOCATABLE)
	jne	ERROR_REGISTERS_CLEAR
; RELOC_TO_OFFSET, ERROR_REGISTERS_CLEAR: a value's relocation reduced to what a value keeps: an
; OPND_RELOC kind 3 (as TERM_LOCATION makes) becomes kind 1 (as OFFSET makes), a kind 2 loses its
; fixup (CLEAR_RELOCATION), other kinds are kept; the register parts are not touched here.
; ERROR_REGISTERS_CLEAR first reports and drops the register parts (ERROR_REGISTERS_IN_VALUE).
RELOC_TO_OFFSET:	mov	al, byte ptr es:[bp+OPND_RELOC]
	and	al, 7
	je	CLEAR_RELOCATION_RET
	cmp	al, 2
	je	CLEAR_RELOCATION
	cmp	al, 3
	jne	CLEAR_RELOCATION_RET
	sub	byte ptr es:[bp+OPND_RELOC], 2
; CLEAR_RELOCATION_RET: the return of RELOC_TO_OFFSET.
CLEAR_RELOCATION_RET:	ret
; CLEAR_RELOCATION: go on at DROP_RELOCATION.
CLEAR_RELOCATION:	jmp	DROP_RELOCATION
ERROR_REGISTERS_CLEAR:	call	ERROR_REGISTERS_IN_VALUE
	jmp	RELOC_TO_OFFSET
; WORD_VALUE: the operand's constant must fit a word (no registers; else "Constant too large", the
; value cleared).
WORD_VALUE:	call	NEED_PLAIN_VALUE
	cmp	word ptr es:[bp+OPND_SYMBOL], 0
	jne	@@1
	mov	al, byte ptr es:[bp+OPND_VALUE_TOP]
	cbw
	cmp	ax, word ptr es:[bp+OPND_VALUE_HIGH]
	jne	ERROR_TOO_LARGE
@@1:	ret
; BYTE_VALUE, WORD_VALUE, VALUE_BY_SIZE: the operand's constant checked to fit a byte or a word (by
; the operand's size for VALUE_BY_SIZE), ready to emit.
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
	cmp	al, byte ptr es:[bp+OPND_VALUE+1]
	je	ERROR_TOO_LARGE_RET
; ERROR_TOO_LARGE: "Constant too large" (the operand's value cleared).
ERROR_TOO_LARGE:	mov	ax, E_CONSTANT_TOO_LARGE
	jmp	VALUE_ERROR_AX
; ERROR_TOO_LARGE_RET: return: a jump island placed after ERROR_TOO_LARGE.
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
	cmp	ah, byte ptr es:[bp+OPND_VALUE+1]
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
	cmp	byte ptr es:[bp+OPND_VALUE+1], al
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
@@3:	jmp	DROP_RELOCATION
; OPERAND_TYPE_SIZE: an operand with no size takes its pending PTR size and type (OPND_PTR_SIZE
; without TC_TYPED, OPND_PTR_TYPE, when OPSTF_PTR_TYPE is set, which is cleared; not with
; MODEF_IDEAL); carry when it still has none.
OPERAND_TYPE_SIZE:	cmp	byte ptr es:[bp+OPND_SIZE], TC_NONE
	jne	@@2
	testflag	word ptr ds:[MODE_FLAGS], MODEF_IDEAL
	jne	@@1
	test	byte ptr es:[bp+OPND_STATE], OPSTF_PTR_TYPE
	je	@@1
	and	byte ptr es:[bp+OPND_STATE], not OPSTF_PTR_TYPE
	mov	al, byte ptr es:[bp+OPND_PTR_SIZE]
	and	al, 0Fh
	mov	byte ptr es:[bp+OPND_SIZE], al
	mov	ax, word ptr es:[bp+OPND_PTR_TYPE]
	mov	word ptr es:[bp+OPND_TYPE], ax
	jne	@@2
@@1:	stc
@@2:	ret
; CONSTANT_SIZE: an operand's size, carry when it has none: its own or PTR size (OPERAND_TYPE_SIZE),
; else, outside Ideal mode, for a constant with no register and no undefined symbol, one from its
; value: a doubleword when it needs 32 bits; outside .386 a word when it needs 16 bits, and a byte
; only for a relocatable of OPND_RELOC kind 5 or 6. A value that fits a byte otherwise, or (under
; .386) fits 16 bits, gets no size.
CONSTANT_SIZE:	call	OPERAND_TYPE_SIZE
	jae	@@2
	testflag	word ptr ds:[MODE_FLAGS], MODEF_IDEAL
	jne	@@3
	test	byte ptr es:[bp+OPND_FLAGS], OPNDF_REGISTER
	jne	@@3
	cmp	word ptr es:[bp+OPND_SYMBOL], 0
	jne	@@3
	mov	al, byte ptr es:[bp+OPND_VALUE_TOP]
	cbw
	cmp	ax, word ptr es:[bp+OPND_VALUE_HIGH]
	mov	ah, TC_DWORD
	jne	@@1
	testflag	word ptr ds:[MODE_FLAGS], MODEF_P386
	jne	@@3
	cmp	al, byte ptr es:[bp+OPND_VALUE+1]
	mov	ah, TC_WORD
	jne	@@1
	test	byte ptr es:[bp+OPND_FLAGS], OPNDF_RELOCATABLE
	je	@@3
	mov	ah, TC_BYTE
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
; MINUS_LOCATION, PLUS_LOCATION: subtract the location counter from the operand's value (or add it).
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
	cmp	ah, byte ptr es:[bp+OPND_VALUE+1]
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
	cmp	ah, byte ptr es:[bp+OPND_VALUE+1]
	jne	RETURN_CARRY
	testflag	word ptr ds:[MODE_FLAGS], MODEF_P386
	jne	@@1
	ret
@@1:	cwd
	cmp	dx, word ptr es:[bp+OPND_VALUE_HIGH]
	jne	RETURN_CARRY
	ret
; RETURN_CARRY: return with carry set.
RETURN_CARRY:	stc
	ret
; JUMP_WITHIN_SEGMENT, SHORT_JUMP_REACHES: JUMP_WITHIN_SEGMENT: no carry when a jump to a far label
; (a JMP or CALL, or a LOOP or conditional jump that JUMPS expands) can be made near: with SMART
; (MODEF_SMART; ENC_JMP enters past that test when MODEF_NOQUIRKS is clear), a target with no
; undefined symbol whose frame is the segment CS is assumed to (in Ideal mode: whose frame and the
; current segment have one outermost frame symbol); carry otherwise. SHORT_JUMP_REACHES: no carry
; when a two-byte short jump reaches the target: no undefined symbol, a constant or an address
; (OPND_RELOC kind 1 to 3) in the current segment, whose distance from the location counter plus 2
; fits a signed byte; carry otherwise, for the near form.
JUMP_WITHIN_SEGMENT:	testflag	word ptr ds:[MODE_FLAGS], MODEF_SMART
	je	@@1
; JUMP_WITHIN_SEGMENT_ANY: JUMP_WITHIN_SEGMENT past its SMART test (ENC_JMP's entry when
; MODEF_NOQUIRKS is clear).
JUMP_WITHIN_SEGMENT_ANY	label	near
	cmp	word ptr es:[bp+OPND_SYMBOL], 0
	jne	@@1
	mov	ax, word ptr ds:[CURRENT_SEGMENT]
	testflag	word ptr ds:[MODE_FLAGS], MODEF_IDEAL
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
	xchg	dx, ax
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
; SOURCE_IS_IMMEDIATE: ES = the right operand; carry unless it is an immediate: no carry for an
; operand with no register or memory bits (OPNDF_REGISTER+OPNDF_MEMORY clear) and TC_TYPED clear,
; with the warning "Constant assumed to mean immediate constant" (E_BRACKETS_IGNORED) when
; OPSTF_BRACKETS and WARNF_PQK are set; no carry also for OPND_SIZE exactly TC_TYPED with an
; undefined symbol when the left operand is a memory operand (ES:BP is then the left operand).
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
	cmp	word ptr es:[bp+OPND_SYMBOL], 0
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
; OPERAND_ADDRESS_SIZE: AL = the bytes that an offset to the operand ES:BP takes in the code, 2 or
; 4, and one more for a size prefix when that is not the segment's own size: OPSTF_ADDR32 and
; OPSTF_ADDR16 choose under .386, else the segment does.
OPERAND_ADDRESS_SIZE:	testflag	word ptr ds:[MODE_FLAGS], MODEF_P386
	je	OFFSET_SIZE_16
	mov	al, byte ptr es:[bp+OPND_STATE]
	test	al, OPSTF_ADDR32
	jne	OFFSET_SIZE_32
	test	al, OPSTF_ADDR16
	jne	OFFSET_SIZE_16
; SEGMENT_OFFSET_SIZE: AL = 4 when the current segment is a USE32 one, else 2 (also with no segment
; open).
SEGMENT_OFFSET_SIZE:	mov	ax, word ptr ds:[CURRENT_SEGMENT]
	and	ax, ax
	je	@@1
	call	SEGMENT_USE32_FLAG
	je	@@1
	mov	al, 4
	ret
@@1:	mov	al, 2
	ret
; OFFSET_SIZE_32: AL = 4 for a 32-bit offset, 5 in a 16-bit segment.
OFFSET_SIZE_32:	call	SEGMENT_OFFSET_SIZE
	cmp	al, 4
	je	OFFSET_SIZE_RET
	mov	al, 5
	ret
; OFFSET_SIZE_16: AL = 2 for a 16-bit offset, 3 in a USE32 segment.
OFFSET_SIZE_16:	call	SEGMENT_OFFSET_SIZE
	cmp	al, 2
	je	OFFSET_SIZE_RET
	mov	al, 3
; OFFSET_SIZE_RET: the return of OFFSET_SIZE_32 and OFFSET_SIZE_16.
OFFSET_SIZE_RET:	ret
; IS_PLAIN_REGISTER_BRACKETS: IS_PLAIN_REGISTER after WARN_NEEDS_BRACKETS.
IS_PLAIN_REGISTER_BRACKETS:	call	WARN_NEEDS_BRACKETS
; IS_PLAIN_REGISTER: zero flag set when the operand ES:BP is a register itself (OPNDF_REGISTER
; without OPNDF_MEMORY); AL is used.
IS_PLAIN_REGISTER:	mov	al, byte ptr es:[bp+OPND_FLAGS]
	and	al, OPNDF_REGISTER+OPNDF_MEMORY
	xor	al, OPNDF_REGISTER
	ret
; IS_32BIT_OPERAND: carry set when, under .386, the operand ES:BP is to be 32 bits wide: by
; OPSTF_ADDR32 or OPSTF_ADDR16, else by the current segment (USE32).
IS_32BIT_OPERAND:	testflag	word ptr ds:[MODE_FLAGS], MODEF_P386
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
@@1:	ret
@@2:	stc
	ret
; IS_32BIT_ADDRESSING: carry set when the operand ES:BP is addressed with 32 bits, under .386 only:
; by its OPND_STATE (OPSTF_MEM_ADDR32 or OPSTF_MEM_ADDR16, or with both by whether its base register
; is a 32-bit one); without them a memory operand whose value does not fit 16 bits is, and any other
; by the current segment (USE32).
IS_32BIT_ADDRESSING:	testflag	word ptr ds:[MODE_FLAGS], MODEF_P386
	jne	@@1
	ret
@@1:	mov	al, byte ptr es:[bp+OPND_STATE]
	and	al, OPSTF_MEM_ADDR16+OPSTF_MEM_ADDR32
	je	@@2
	test	al, OPSTF_MEM_ADDR16
	je	@@4
	test	al, OPSTF_MEM_ADDR32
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
	mov	al, TC_DWORD
	ret
@@1:	mov	al, TC_WORD
	ret
; EMIT_ADSIZE: the address-size prefix (67h) when needed: EMIT_ADSIZE_32 or EMIT_ADSIZE_16 by
; IS_32BIT_ADDRESSING.
EMIT_ADSIZE:	call	IS_32BIT_ADDRESSING
	jb	EMIT_ADSIZE_32
; EMIT_ADSIZE_16, EMIT_ADSIZE_32: the address-size prefix (67h) when the address size differs from
; the segment's.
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
; EMIT_OPERAND_SIZE: the operand-size prefix (66h) by the operand ES:BP's size: EMIT_OPSIZE_32 or
; EMIT_OPSIZE_16.
EMIT_OPERAND_SIZE:	mov	al, byte ptr es:[bp+OPND_SIZE]
	cmp	al, TC_DWORD
	je	EMIT_OPSIZE_32
	cmp	al, TC_WORD
	je	EMIT_OPSIZE_16
	ret
; EMIT_OPSIZE: the operand-size prefix (66h) for an operand without a size of its own
; (IS_32BIT_OPERAND).
EMIT_OPSIZE:	call	IS_32BIT_OPERAND
	jb	EMIT_OPSIZE_32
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
	testflag	word ptr ds:[MODE_FLAGS], MODEF_PRIVILEGED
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
; no register reaches it, "Can't override ES:BP segment" when the default register
; (DEFAULT_SEGMENT_REG) is ES:BP; AX 0 with zero flag after either.
CHECK_SEGMENT_OVERRIDE:	test	byte ptr es:[bp+OPND_FLAGS], OPNDF_MEMORY
	jne	@@1
	ret
@@1:	call	OPERAND_SEGMENT
	and	ax, ax
	je	@@3
	push	ax
	call	OPERAND_BASE_SEGMENT
	pop	bx
	xchg	bx, ax
	cmp	ax, bx
	je	@@4
	mov	bx, word ptr ds:[DEFAULT_SEGMENT_REG]
	cmp	bx, word ptr ds:[REG_ES]	; "ES"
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
	testflag	word ptr ds:[MODE_FLAGS], MODEF_P386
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
	push	ax
	call	SYMBOL_CURRENT_VALUE
	pop	di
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
	cmp	ax, word ptr ds:[REG_ES]	; "ES"
	je	@@22
	mov	bx, di
	jmp	short @@22
@@12:	mov	di, word ptr ds:[REG_CS]	; "CS"
	jmp	@@10
@@13:	test	byte ptr ds:[PASS_FLAGS], PASSF_LISTONLY+PASSF_REPLAY+PASSF_SECOND
	jne	@@16
	mov	ax, bx
	xor	bx, bx
	cmp	ax, word ptr es:[bp+OPND_SEGMENT]
	je	@@21
	push	di
	mov	cx, 6
	testflag	word ptr ds:[MODE_FLAGS], MODEF_P386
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
	call	DROP_RELOCATION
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
; else 16 bits (EMIT_IMM16) when it fits (OPND_VALUE_HIGH the sign of OPND_VALUE_TOP), else "Illegal
; indexing mode" and nothing emitted.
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
; EMIT_QWORD_ADDRESS: the address or value of the operand ES:BP (its fixup noted) as 8 bytes, the
; rest filled with its sign (EMIT_LONG_VALUE).
EMIT_QWORD_ADDRESS:	mov	dh, 4
	call	NOTE_FIXUP
	mov	ax, word ptr es:[bp+OPND_VALUE]
	mov	bx, word ptr es:[bp+OPND_VALUE_HIGH]
	mov	dh, byte ptr es:[bp+OPND_VALUE_TOP]
	mov	cx, 8
	jmp	EMIT_LONG_VALUE
; EMIT_PWORD_ADDRESS: the same as 6 bytes.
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
; EMIT_TBYTE_ADDRESS: the same as 10 bytes.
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
; EMIT_MODRM: the ModR/M byte for the operand ES:BP (the reg field, already shifted, in CL), then
; any SIB byte and displacement; a register operand gives mod 11 ("Illegal use of segment register"
; for a segment register), an address mode the processor cannot encode is "Illegal indexing mode".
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
	shl	al, 2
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
	cmp	ax, word ptr ds:[REG_BP]	; "BP"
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
	shl	al, 3
	or	al, 5
	or	ch, al
	mov	ax, cx
	call	EMIT_AL_AH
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
	shl	al, 3
	or	ch, al
	mov	ax, cx
	and	ax, 7C0h
	cmp	ax, 500h
	jne	@@28
	add	cl, 40h
@@28:	mov	ax, cx
	call	EMIT_AL_AH
	jmp	@@19
; SEGREG_REACHES_OPERAND: zero flag when a segment register whose ASSUME value is the operand record
; AX reaches the memory operand ES:BP: the operand's segment word (OPND_SEGMENT_VALUE) must equal
; the value; a value that is not relocatable reaches only an operand that is not an address
; (OPND_RELOC kind not 2 or 3); a relocatable value reaches an address whose frame's outermost
; segment is the assumed segment, or whose outermost segment's frame symbol is, or, in MASM mode
; with MODELF_GIVEN, whose frame is the assumed segment's frame symbol; in the last two cases
; OPND_FRAME is set to the assumed segment. Used by OPERAND_SEGMENT.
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
	testflag	word ptr ss:[MODE_FLAGS], MODEF_IDEAL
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
	nop
; NOTE_FIXUP: a relocatable operand's fixup recorded for the bytes about to be emitted (DH of them).
NOTE_FIXUP:	test	byte ptr es:[bp+OPND_FLAGS], OPNDF_RELOCATABLE
	jne	@@2
@@1:	ret
@@2:	test	byte ptr ds:[LINE_STATUS_FLAGS], LINEF_FORWARD_REF
	jne	@@1
	mov	bx, word ptr es:[bp+OPND_FRAME]
	mov	di, word ptr es:[bp+OPND_SEGMENT]
	mov	al, byte ptr es:[bp+OPND_RELOC]
	testflag	word ptr ds:[OPTION_FLAGS], OPTF_OVERLAY_CODE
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
; FAR_COPY_OPERAND_FROM_DS: COPY_OPERAND_FROM_DS as a far routine. This and the next four are far
; entries for OPERTEXT.
FAR_COPY_OPERAND_FROM_DS:	call	COPY_OPERAND_FROM_DS
	retf
; FAR_IS_PLAIN_REGISTER: IS_PLAIN_REGISTER as a far routine.
FAR_IS_PLAIN_REGISTER:	call	IS_PLAIN_REGISTER
	retf
; FAR_TERM_SYMBOL: TERM_SYMBOL as a far routine.
FAR_TERM_SYMBOL:	call	TERM_SYMBOL
	retf
; FAR_ERROR_REPORT_AX_CLEAR: ERROR_REPORT_AX_CLEAR as a far routine.
FAR_ERROR_REPORT_AX_CLEAR:	call	ERROR_REPORT_AX_CLEAR
	retf
; FAR_CALL_TERM_ROUTINE: the routine FASTIMUL_TERM_ROUTINE called, as a far routine.
FAR_CALL_TERM_ROUTINE:	call	word ptr ds:[FASTIMUL_TERM_ROUTINE]
	retf
; SIZE_FROM_TYPE: the size code for the type AX (SIZE_CODES_BY_TYPE).
SIZE_FROM_TYPE:	test	ah, 80h
	jne	@@1
	cmp	ax, 0Bh
	jae	@@2
	mov	bx, ax
	mov	al, byte ptr [bx+SIZE_CODES_BY_TYPE]	; (*1)
	ret
@@1:	not	ax
	cmp	ax, 3
	jae	@@2
	mov	bx, ax
	mov	al, byte ptr [bx+SIZE_CODES_SPECIAL]
	ret
@@2:	mov	al, 0
	ret
	nop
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
OPERAND_FRAME_GROUP:	je	OPERAND_FRAME_CHECK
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
SIZE_FROM_TYPE_RET:	ret
OPERAND_FRAME_TYPE:	cmp	bx, word ptr es:[bp+OPND_SEGMENT]
	jne	SIZE_FROM_TYPE_RET_2
OPERAND_FRAME_CHECK:	mov	al, byte ptr es:[bp+OPND_RELOC]
	and	al, 7
	cmp	al, 1
	je	@@1
	cmp	al, 5
	je	@@1
	cmp	al, 6
	je	@@1
	cmp	al, 3
	jne	SIZE_FROM_TYPE_RET_2
@@1:	mov	ax, bx
	call	IS_ADDRESS_SYMBOL
	je	@@2
	test	byte ptr es:[bp+OPND_RELOC], 8
	je	SIZE_FROM_TYPE_RET_2
@@2:	cmp	byte ptr es:[bp+OPND_RELOC], 3
	jne	OPERAND_NO_FRAME
	sub	byte ptr es:[bp+OPND_RELOC], 1
; SIZE_FROM_TYPE_RET_2: the return of OPERAND_FRAME_TYPE and OPERAND_FRAME_CHECK.
SIZE_FROM_TYPE_RET_2:	ret
OPERAND_NO_FRAME:	jmp	short DROP_RELOCATION
; ERROR_CLEAR_REGISTERS: the operand ES:BP's register parts dropped (CLEAR_REGISTERS), then
; ERROR_REPORT of CX (CHECK_SEGMENT_QUANTITY gives "Illegal use of register").
ERROR_CLEAR_REGISTERS:	call	CLEAR_REGISTERS
	jmp	ERROR_REPORT
; ERROR_REPORT_CLEAR: the operand ES:BP's relocation dropped (DROP_RELOCATION), then ERROR_REPORT of
; CX.
ERROR_REPORT_CLEAR:	call	DROP_RELOCATION
	jmp	ERROR_REPORT
; CLEAR_REGISTERS: the operand ES:BP's register parts cleared: OPNDF_INDEX, OPNDF_SCALE,
; OPNDF_REGISTER, OPND_BASE and OPND_INDEX; OPND_SCALE 1; AX = 0.
CLEAR_REGISTERS:	and	byte ptr es:[bp+OPND_FLAGS], not (OPNDF_INDEX+OPNDF_SCALE+OPNDF_REGISTER)
	xor	ax, ax
	mov	word ptr es:[bp+OPND_BASE], ax
	mov	word ptr es:[bp+OPND_INDEX], ax
	mov	word ptr es:[bp+OPND_SCALE], 1
	ret
; CLEAR_SEGMENT_PART: OPSTF_SEGMENT_PART and the assumes that go with it (OPND_ASSUME_REG,
; OPND_ASSUME_FRAME, OPND_ASSUME_SEGMENT) cleared in the operand ES:BP; AX = 0.
CLEAR_SEGMENT_PART:	and	byte ptr es:[bp+OPND_STATE], not OPSTF_SEGMENT_PART
	xor	ax, ax
	mov	word ptr es:[bp+OPND_ASSUME_SEGMENT], ax
	mov	word ptr es:[bp+OPND_ASSUME_FRAME], ax
	mov	word ptr es:[bp+OPND_ASSUME_REG], ax
	ret
; DROP_RELOCATION: the operand ES:BP made an absolute value: OPNDF_RELOCATABLE, OPND_RELOC,
; OPND_FRAME and OPND_SEGMENT cleared; AX = 0.
DROP_RELOCATION:	and	byte ptr es:[bp+OPND_FLAGS], not OPNDF_RELOCATABLE
	xor	ax, ax
	mov	word ptr es:[bp+OPND_FRAME], ax
	mov	word ptr es:[bp+OPND_SEGMENT], ax
	mov	byte ptr es:[bp+OPND_RELOC], al
	ret
; CLEAR_PTR_TYPE: the type given to the operand ES:BP with PTR dropped: OPSTF_PTR_TYPE,
; OPND_PTR_SIZE and OPND_PTR_TYPE cleared; AX = 0.
CLEAR_PTR_TYPE:	and	byte ptr es:[bp+OPND_STATE], not OPSTF_PTR_TYPE
	xor	ax, ax
	mov	byte ptr es:[bp+OPND_PTR_SIZE], al
	mov	word ptr es:[bp+OPND_PTR_TYPE], ax
	ret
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
; CHECK_OVERFLOW: a value that overflowed is cut back: OPND_VALUE_TOP becomes its own sign (00h or
; FFh) and, outside .386 and Ideal mode (MODEF_P386+MODEF_IDEAL), OPND_VALUE_HIGH is set to that
; sign too; then "Arithmetic overflow" (E_ARITHMETIC_OVERFLOW) when that warning is on (WARNF_OVF).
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
; ERROR_OUT_OF_RANGE: "Value out of range" (the operand's value cleared).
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
	nop
SEG1	ends
; declared after their use, for the order of the relocations (README.md, "How Borland built it")
SEG2	segment byte public 'CODE'
	extrn	SHIFTS_BEAT_IMUL:far, FAR_FOR_EACH_MULTIPLIER_TERM:far, REGISTER_HALVES:far
	extrn	FIELD_OPERANDS_AND_SHIFT:far, NARROW_FLAG_OPERANDS:far
SEG2	ends
	end
