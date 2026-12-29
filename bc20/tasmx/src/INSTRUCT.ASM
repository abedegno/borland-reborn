; INSTRUCT.ASM: one routine for each instruction, INS_ and its name. Most only load the opcode and
; go to the ENC_ routine of their kind, which checks that the processor has the instruction and
; calls the body in ENCODE.ASM. DATA.ASM's STATEMENT_HANDLER_TABLE points at them.
	.286p
	locals
	include	RECORDS.INC
	include	CONST.INC
	include	ERRNUM.INC
; what this module gives the others
	public	INS_CWDE, INS_CMPSD, INS_CDQ, INS_INSD, INS_IRETD, INS_LODSD, INS_MOVSD, INS_OUTSD
	public	INS_POPAD, INS_POPFD, INS_PUSHAD, INS_PUSHFD, INS_SCASD, INS_LEAVED, INS_STOSD, INS_LSS
	public	INS_LFS, INS_LGS, INS_BT, INS_BTC, INS_BTR, INS_BTS, INS_BSF, INS_BSR, INS_MOVSX, INS_MOVZX
	public	INS_SHLD, INS_SHRD, INS_SETA, INS_SETAE, INS_SETB, INS_SETBE, INS_SETE, INS_SETG, INS_SETGE
	public	INS_SETL, INS_SETLE, INS_SETNE, INS_SETNO, INS_SETNP, INS_SETNS, INS_SETO, INS_SETP
	public	INS_SETS, INS_JECXZ, INS_LOOPD, INS_LOOPDE, INS_LOOPDNE, INS_BSWAP, INS_XADD, INS_CMPXCHG
	public	INS_ARPL, INS_CLTS, INS_LAR, INS_LSL, INS_LGDT, INS_LIDT, INS_SGDT, INS_SIDT, INS_LLDT
	public	INS_LMSW, INS_LTR, INS_SLDT, INS_SMSW, INS_STR, INS_VERR, INS_VERW, INS_INVD, INS_WBINVD
	public	INS_INVLPG, INS_BOUND, INS_ENTER, INS_ENTERW, INS_ENTERD, INS_INS, INS_OUTS, INS_INSB
	public	INS_OUTSB, INS_LEAVE, INS_PUSHA, INS_POPA, INS_INSW, INS_OUTSW, INS_FBLD, INS_FBSTP
	public	INS_FWAIT, INS_FLD, INS_FSTP, INS_FILD, INS_FISTP, INS_FLDENV, INS_FRSTOR, INS_FSAVE
	public	INS_FSTENV, INS_FNSAVE, INS_FNSTENV, INS_FSTSW, INS_FLDCW, INS_FSTCW, INS_FNSTSW, INS_FNSTCW
	public	INS_F2XM1, INS_FABS, INS_FCHS, INS_FCLEX, INS_FDECSTP, INS_FDISI, INS_FENI, INS_FINCSTP
	public	INS_FINIT, INS_FLD1, INS_FLDL2E, INS_FLDL2T, INS_FLDLG2, INS_FLDLN2, INS_FLDPI, INS_FLDZ
	public	INS_FNOP, INS_FPATAN, INS_FPREM, INS_FPTAN, INS_FRNDINT, INS_FSCALE, INS_FSQRT, INS_FTST
	public	INS_FXAM, INS_FXTRACT, INS_FYL2X, INS_FYL2XP1, INS_FPREM1, INS_FCOS, INS_FSIN, INS_FSINCOS
	public	INS_FUCOMPP, INS_FSETPM, INS_FNCLEX, INS_FNDISI, INS_FNENI, INS_FNINIT, INS_FADDP, INS_FDIVP
	public	INS_FDIVRP, INS_FMULP, INS_FSUBP, INS_FSUBRP, INS_FCOMPP, INS_FUCOM, INS_FUCOMP, INS_FFREE
	public	INS_FXCH, INS_FIADD, INS_FICOM, INS_FICOMP, INS_FIDIV, INS_FIDIVR, INS_FIMUL, INS_FIST
	public	INS_FISUB, INS_FISUBR, INS_FADD, INS_FMUL, INS_FDIV, INS_FDIVR, INS_FSUB, INS_FSUBR, INS_FST
	public	INS_FCOM, INS_FCOMP, INS_XCHG, INS_TEST, INS_ADD, INS_OR, INS_ADC, INS_SBB, INS_AND, INS_SUB
	public	INS_XOR, INS_CMP, INS_INT, INS_ESC, INS_INC, INS_DEC, INS_PUSH, INS_POP, INS_AAD, INS_AAM
	public	INS_IN, INS_OUT, INS_LEA, INS_LDS, INS_LES, INS_IMUL, INS_DIV, INS_MUL, INS_IDIV, INS_NEG
	public	INS_NOT, INS_ROL, INS_ROR, INS_SAL, INS_SAR, INS_SHR, INS_RCL, INS_RCR, INS_STOS, INS_SCAS
	public	INS_LODS, INS_XLAT, INS_MOVS, INS_CMPS, INS_AAA, INS_AAS, INS_CLC, INS_CLD, INS_CLI, INS_CMC
	public	INS_CMPSB, INS_DAA, INS_DAS, INS_HLT, INS_INTO, INS_LAHF, INS_LODSB, INS_MOVSB, INS_SAHF
	public	INS_SCASB, INS_STC, INS_STD, INS_STI, INS_STOSB, INS_WAIT, INS_XLATB, INS_NOP, INS_CBW
	public	INS_CMPSW, INS_CWD, INS_LODSW, INS_MOVSW, INS_POPF, INS_PUSHF, INS_IRET, INS_SCASW
	public	INS_LEAVEW, INS_STOSW, INS_LOCK, INS_REP, INS_REPNE, INS_SEGCS, INS_SEGDS, INS_SEGSS
	public	INS_SEGES, INS_SEGFS, INS_SEGGS, INS_RET, INS_RETCODE, INS_RETN, INS_RETF, INS_JMP, INS_JA
	public	INS_JBE, INS_JB, INS_JAE, INS_JE, INS_JNE, INS_JG, INS_JLE, INS_JL, INS_JGE, INS_JO, INS_JNO
	public	INS_JS, INS_JNS, INS_JNP, INS_JP, INS_LOOP, INS_LOOPE, INS_LOOPNE, INS_JCXZ, INS_LOOPW
	public	INS_LOOPWE, INS_LOOPWNE, INS_MOV
; routines of the other modules
	extrn	DEFAULT_SEG_DS:near, DEFAULT_SEG_ES:near, EMIT_CH_CL:near, EMIT_EPILOG:near, EMIT_FWAIT:near
	extrn	EMIT_OPCODES_CL_CH:near, EMIT_OPCODE_CL:near, EMIT_PENDING_PROLOG:near
	extrn	ENC_386_NO_OPERANDS_BODY:near, ENC_ARITHMETIC_BODY:near, ENC_ASCII_ADJUST_BODY:near
	extrn	ENC_BIT_SCAN_BODY:near, ENC_BIT_TEST_BODY:near, ENC_BOUND:near, ENC_BSWAP:near
	extrn	ENC_DESCRIPTOR_TABLE_BODY:near, ENC_DOUBLE_SHIFT_EMIT:near, ENC_ENTER:near, ENC_ENTERD:near
	extrn	ENC_ENTERW:near, ENC_ESC:near, ENC_EXCHANGE_ADD_BODY:near, ENC_FNSTSW:near
	extrn	ENC_FPU_POP_BODY:near, ENC_FSTSW:near, ENC_INC_DEC_BODY:near, ENC_INS:near, ENC_INT:near
	extrn	ENC_INVLPG:near, ENC_IN_OUT:near, ENC_JCC_BODY:near, ENC_JMP:near, ENC_LEA:near
	extrn	ENC_LOAD_ACCESS_BODY:near, ENC_LOAD_FAR_386_BODY:near, ENC_LOAD_FAR_BODY:near
	extrn	ENC_LOOP_16_BODY:near, ENC_LOOP_32_BODY:near, ENC_LOOP_BODY:near, ENC_MOV:near
	extrn	ENC_MOVE_EXTEND_BODY:near, ENC_MOVS:near, ENC_NO_OPERANDS_W_BODY:near
	extrn	ENC_ONE_OPERAND_BODY:near, ENC_POP:near, ENC_PREFIX_BODY:near, ENC_PUSH:near
	extrn	ENC_SEGMENT_PREFIX_BODY:near, ENC_SETCC_BODY:near, ENC_SHIFT_ROTATE_BODY:near
	extrn	ENC_STRING_LOAD_BODY:near, ENC_SYSTEM_SEGMENT_EMIT:near, ENC_TEST:near, ENC_XCHG:near
	extrn	ENC_XLAT_OPERAND:near, END_OF_STATEMENT:near, ERROR_PROCESSOR:near, ERROR_REPORT:near
	extrn	FPU_INTEGER_LOAD_STORE:near, FPU_INTEGER_OPERAND:near, FPU_LOAD_STORE_REAL:near
	extrn	FPU_MEMORY_NOWAIT:near, FPU_MEMORY_OPERAND:near, FPU_NO_OPERANDS_BODY:near
	extrn	FPU_ONE_OPERAND:near, FPU_REAL_OPERAND:near, FPU_TBYTE_OPERAND:near, FPU_TWO_OPERANDS:near
	extrn	FPU_WORD_NOWAIT:near, FPU_WORD_OPERAND:near, INS_ARPL_BODY:near, INS_IMUL_2_OPERANDS:near
	extrn	INS_IMUL_3_OPERANDS:near, NEED_OPERAND:near, NEW_OPERAND:near, NEXT_TOKEN:near
	extrn	PARSE_OPERAND:near, PARSE_SECOND_OPERAND:near, PARSE_ST:near, PARSE_THREE_OPERANDS:near
	extrn	PARSE_TWO_OPERANDS:near, RET_OPERAND:near, SKIP_REST_OF_LINE:near
; the variables and tables of DATA.ASM this module uses
	extrn	ENCODER_CODE:abs, KW_COMMA:abs, MODEL_AND_LANGUAGE:abs, MODE_FLAGS:abs, PREFIX_EMITTED:abs
	extrn	PROC_LANGUAGE_FLAGS:abs, RADIX_AND_STACK_FLAGS:abs, STATEMENT_DISPATCHER:abs
SEG1	segment byte public 'CODE'
	assume	cs:SEG1
; INS_CWDE: the CWDE instruction.
INS_CWDE:	mov	al, 98h
	jmp	short ENC_386_NO_OPERANDS

; INS_CMPSD: the CMPSD instruction.
INS_CMPSD:	mov	al, 0A7h
	jmp	short ENC_386_NO_OPERANDS

; INS_CDQ: the CDQ instruction.
INS_CDQ:	mov	al, 99h
	jmp	short ENC_386_NO_OPERANDS

; INS_INSD: the INSD instruction.
INS_INSD:	mov	al, 6Dh
	jmp	short ENC_386_NO_OPERANDS

; INS_IRETD: the IRETD instruction.
INS_IRETD:	mov	al, 0CFh
	jmp	short ENC_386_NO_OPERANDS

; INS_LODSD: the LODSD instruction.
INS_LODSD:	mov	al, 0ADh
	jmp	short ENC_386_NO_OPERANDS

; INS_MOVSD: the MOVSD instruction.
INS_MOVSD:	mov	al, 0A5h
	jmp	short ENC_386_NO_OPERANDS

; INS_OUTSD: the OUTSD instruction.
INS_OUTSD:	mov	al, 6Fh
	jmp	short ENC_386_NO_OPERANDS

; INS_POPAD: the POPAD instruction.
INS_POPAD:	mov	al, 61h
	jmp	short ENC_386_NO_OPERANDS

; INS_POPFD: the POPFD instruction.
INS_POPFD:	mov	al, 9Dh
	jmp	short ENC_386_NO_OPERANDS

; INS_PUSHAD: the PUSHAD instruction.
INS_PUSHAD:	mov	al, 60h
	jmp	short ENC_386_NO_OPERANDS

; INS_PUSHFD: the PUSHFD instruction.
INS_PUSHFD:	mov	al, 9Ch
	jmp	short ENC_386_NO_OPERANDS

; INS_SCASD: the SCASD instruction.
INS_SCASD:	mov	al, 0AFh
	jmp	short ENC_386_NO_OPERANDS

; INS_LEAVED: the LEAVED instruction.
INS_LEAVED:	mov	al, 0C9h
	jmp	short ENC_386_NO_OPERANDS

; INS_STOSD: the STOSD instruction.
INS_STOSD:	mov	al, 0ABh

; ENC_386_NO_OPERANDS: the encoder of the 386 instructions without operands: CDQ, CMPSD, CWDE,
; INSD, IRETD, LEAVED, LODSD, MOVSD, OUTSD, POPAD, POPFD, PUSHAD, PUSHFD, SCASD and STOSD (AL the
; opcode, kept in ENCODER_CODE): after EMIT_PENDING_PROLOG, ENC_386_NO_OPERANDS_BODY, or
; ERROR_PROCESSOR when .386 is not on (MODEF_P8087).
ENC_386_NO_OPERANDS:	mov	byte ptr ds:[ENCODER_CODE], al
	call	EMIT_PENDING_PROLOG
	jne	ENC_386_NO_OPERANDS_SKIP
	test	word ptr ds:[MODE_FLAGS], MODEF_P386
	je	ENC_386_NO_OPERANDS_TO_ERROR_PROCESSOR
	mov	cl, byte ptr ds:[ENCODER_CODE]
	call	ENC_386_NO_OPERANDS_BODY
	jmp	END_OF_STATEMENT

; ENC_386_NO_OPERANDS_SKIP: skip the rest of the line: a jump island placed after
; ENC_386_NO_OPERANDS.
ENC_386_NO_OPERANDS_SKIP:	jmp	SKIP_REST_OF_LINE

; ENC_386_NO_OPERANDS_TO_ERROR_PROCESSOR: go on at ERROR_PROCESSOR: a jump island placed after
; ENC_386_NO_OPERANDS.
ENC_386_NO_OPERANDS_TO_ERROR_PROCESSOR:	jmp	ERROR_PROCESSOR

; INS_LSS: the LSS instruction.
INS_LSS:	mov	al, 0B2h
	jmp	short ENC_LOAD_FAR_386

; INS_LFS: the LFS instruction.
INS_LFS:	mov	al, 0B4h
	jmp	short ENC_LOAD_FAR_386

; INS_LGS: the LGS instruction.
INS_LGS:	mov	al, 0B5h

; ENC_LOAD_FAR_386: the encoder of the loads of a far pointer into FS, GS or SS: LFS, LGS and
; LSS.
ENC_LOAD_FAR_386:	mov	byte ptr ds:[ENCODER_CODE], al
	call	EMIT_PENDING_PROLOG
	jne	ENC_386_NO_OPERANDS_SKIP
	test	word ptr ds:[MODE_FLAGS], MODEF_P386
	je	ENC_386_NO_OPERANDS_TO_ERROR_PROCESSOR
	call	PARSE_TWO_OPERANDS
	mov	cl, byte ptr ds:[ENCODER_CODE]
	call	ENC_LOAD_FAR_386_BODY
	jmp	END_OF_STATEMENT

; INS_BT: the BT instruction.
INS_BT:	mov	al, 20h
	jmp	short ENC_BIT_TEST

; INS_BTC: the BTC instruction.
INS_BTC:	mov	al, 38h
	jmp	short ENC_BIT_TEST

; INS_BTR: the BTR instruction.
INS_BTR:	mov	al, 30h
	jmp	short ENC_BIT_TEST

; INS_BTS: the BTS instruction.
INS_BTS:	mov	al, 28h

; ENC_BIT_TEST: the encoder of the bit tests: BT, BTC, BTR and BTS.
ENC_BIT_TEST:	mov	byte ptr ds:[ENCODER_CODE], al
	call	EMIT_PENDING_PROLOG
	jne	ENC_386_NO_OPERANDS_SKIP
	test	word ptr ds:[MODE_FLAGS], MODEF_P386
	je	ENC_386_NO_OPERANDS_TO_ERROR_PROCESSOR
	call	PARSE_TWO_OPERANDS
	mov	cl, byte ptr ds:[ENCODER_CODE]
	call	ENC_BIT_TEST_BODY
	jmp	END_OF_STATEMENT

; INS_BSF: the BSF instruction.
INS_BSF:	mov	al, 0BCh
	jmp	short ENC_BIT_SCAN

; INS_BSR: the BSR instruction.
INS_BSR:	mov	al, 0BDh

; ENC_BIT_SCAN: the encoder of the bit scans: BSF and BSR.
ENC_BIT_SCAN:	mov	byte ptr ds:[ENCODER_CODE], al
	call	EMIT_PENDING_PROLOG
	jne	ENC_386_NO_OPERANDS_SKIP
	test	word ptr ds:[MODE_FLAGS], MODEF_P386
	je	ENC_386_NO_OPERANDS_TO_ERROR_PROCESSOR
	call	PARSE_TWO_OPERANDS
	mov	cl, byte ptr ds:[ENCODER_CODE]
	call	ENC_BIT_SCAN_BODY
	jmp	END_OF_STATEMENT

; INS_MOVSX: the MOVSX instruction.
INS_MOVSX:	mov	al, 0BEh
	jmp	short ENC_MOVE_EXTEND

; INS_MOVZX: the MOVZX instruction.
INS_MOVZX:	mov	al, 0B6h

; ENC_MOVE_EXTEND: the encoder of the moves with sign or zero extension: MOVSX and MOVZX.
ENC_MOVE_EXTEND:	mov	byte ptr ds:[ENCODER_CODE], al
	call	EMIT_PENDING_PROLOG
	jne	ENC_DOUBLE_SHIFT_SKIP
	test	word ptr ds:[MODE_FLAGS], MODEF_P386
	je	ENC_DOUBLE_SHIFT_TO_ERROR_PROCESSOR
	call	PARSE_TWO_OPERANDS
	mov	cl, byte ptr ds:[ENCODER_CODE]
	call	ENC_MOVE_EXTEND_BODY
	jmp	END_OF_STATEMENT

; INS_SHLD: the SHLD instruction.
INS_SHLD:	mov	al, 0A4h
	jmp	short ENC_DOUBLE_SHIFT

; INS_SHRD: the SHRD instruction.
INS_SHRD:	mov	al, 0ACh

; ENC_DOUBLE_SHIFT: the encoder of the double-precision shifts: SHLD and SHRD.
ENC_DOUBLE_SHIFT:	mov	byte ptr ds:[ENCODER_CODE], al
	call	EMIT_PENDING_PROLOG
	jne	ENC_DOUBLE_SHIFT_SKIP
	test	word ptr ds:[MODE_FLAGS], MODEF_P386
	je	ENC_DOUBLE_SHIFT_TO_ERROR_PROCESSOR
	call	PARSE_THREE_OPERANDS
	mov	cl, byte ptr ds:[ENCODER_CODE]
	call	ENC_DOUBLE_SHIFT_EMIT
	jmp	END_OF_STATEMENT

; ENC_DOUBLE_SHIFT_SKIP: skip the rest of the line: a jump island placed after ENC_DOUBLE_SHIFT.
ENC_DOUBLE_SHIFT_SKIP:	jmp	SKIP_REST_OF_LINE

; ENC_DOUBLE_SHIFT_TO_ERROR_PROCESSOR: go on at ERROR_PROCESSOR: a jump island placed after
; ENC_DOUBLE_SHIFT.
ENC_DOUBLE_SHIFT_TO_ERROR_PROCESSOR:	jmp	ERROR_PROCESSOR

; INS_SETA: the SETA and SETNBE instructions.
INS_SETA:	mov	al, 97h
	jmp	short ENC_SETCC

; INS_SETAE: the SETAE, SETNB and SETNC instructions.
INS_SETAE:	mov	al, 93h
	jmp	short ENC_SETCC

; INS_SETB: the SETB, SETC and SETNAE instructions.
INS_SETB:	mov	al, 92h
	jmp	short ENC_SETCC

; INS_SETBE: the SETBE and SETNA instructions.
INS_SETBE:	mov	al, 96h
	jmp	short ENC_SETCC

; INS_SETE: the SETE and SETZ instructions.
INS_SETE:	mov	al, 94h
	jmp	short ENC_SETCC

; INS_SETG: the SETG and SETNLE instructions.
INS_SETG:	mov	al, 9Fh
	jmp	short ENC_SETCC

; INS_SETGE: the SETGE and SETNL instructions.
INS_SETGE:	mov	al, 9Dh
	jmp	short ENC_SETCC

; INS_SETL: the SETL and SETNGE instructions.
INS_SETL:	mov	al, 9Ch
	jmp	short ENC_SETCC

; INS_SETLE: the SETLE and SETNG instructions.
INS_SETLE:	mov	al, 9Eh
	jmp	short ENC_SETCC

; INS_SETNE: the SETNE and SETNZ instructions.
INS_SETNE:	mov	al, 95h
	jmp	short ENC_SETCC

; INS_SETNO: the SETNO instruction.
INS_SETNO:	mov	al, 91h
	jmp	short ENC_SETCC

; INS_SETNP: the SETNP and SETPO instructions.
INS_SETNP:	mov	al, 9Bh
	jmp	short ENC_SETCC

; INS_SETNS: the SETNS instruction.
INS_SETNS:	mov	al, 99h
	jmp	short ENC_SETCC

; INS_SETO: the SETO instruction.
INS_SETO:	mov	al, 90h
	jmp	short ENC_SETCC

; INS_SETP: the SETP and SETPE instructions.
INS_SETP:	mov	al, 9Ah
	jmp	short ENC_SETCC

; INS_SETS: the SETS instruction.
INS_SETS:	mov	al, 98h
; ENC_SETCC: a SETcc, its second opcode byte in AL: one operand encoded by ENC_SETCC_BODY, 386
; only ([MODE_FLAGS] bit 3), else "Illegal instruction for currently selected processor(s)".
ENC_SETCC:	mov	byte ptr ds:[ENCODER_CODE], al
	call	EMIT_PENDING_PROLOG
	jne	ENC_DOUBLE_SHIFT_SKIP
	test	word ptr ds:[MODE_FLAGS], MODEF_P386
	je	ENC_DOUBLE_SHIFT_TO_ERROR_PROCESSOR
	call	NEED_OPERAND
	mov	cl, byte ptr ds:[ENCODER_CODE]
	call	ENC_SETCC_BODY
	jmp	END_OF_STATEMENT

; INS_JECXZ: the JECXZ instruction.
INS_JECXZ:	mov	al, 0E3h
	jmp	short ENC_LOOP_32

; INS_LOOPD: the LOOPD instruction.
INS_LOOPD:	mov	al, 0E2h
	jmp	short ENC_LOOP_32

; INS_LOOPDE: the LOOPDE and LOOPDZ instructions.
INS_LOOPDE:	mov	al, 0E1h
	jmp	short ENC_LOOP_32

; INS_LOOPDNE: the LOOPDNE and LOOPDNZ instructions.
INS_LOOPDNE:	mov	al, 0E0h
; ENC_LOOP_32: a 386 LOOPD-family or JECXZ instruction, its opcode in AL: one operand encoded by
; ENC_LOOP_32_BODY (386 only, [MODE_FLAGS] bit 3).
ENC_LOOP_32:	mov	byte ptr ds:[ENCODER_CODE], al
	call	EMIT_PENDING_PROLOG
	jne	ENC_DOUBLE_SHIFT_SKIP
	test	word ptr ds:[MODE_FLAGS], MODEF_P386
	je	ENC_DOUBLE_SHIFT_TO_ERROR_PROCESSOR
	call	NEED_OPERAND
	mov	cl, byte ptr ds:[ENCODER_CODE]
	call	ENC_LOOP_32_BODY
	jmp	END_OF_STATEMENT

; INS_BSWAP: the BSWAP instruction.
INS_BSWAP:	call	EMIT_PENDING_PROLOG
	jne	INS_CLTS_SKIP
	test	word ptr ds:[MODE_FLAGS], MODEF_P486
	je	INS_CLTS_TO_ERROR_PROCESSOR
	call	NEED_OPERAND
	call	ENC_BSWAP
	jmp	END_OF_STATEMENT

; INS_XADD: the XADD instruction.
INS_XADD:	mov	al, 0C0h
	jmp	short ENC_EXCHANGE_ADD

; INS_CMPXCHG: the CMPXCHG instruction.
INS_CMPXCHG:	mov	al, 0A6h
; ENC_EXCHANGE_ADD: a 486 XADD or CMPXCHG, its second opcode byte (even form) in AL: register and
; r/m operands encoded by ENC_EXCHANGE_ADD_BODY (486 only, [MODE_FLAGS] bit 4).
ENC_EXCHANGE_ADD:	mov	byte ptr ds:[ENCODER_CODE], al
	call	EMIT_PENDING_PROLOG
	jne	INS_CLTS_SKIP
	test	word ptr ds:[MODE_FLAGS], MODEF_P486
	je	INS_CLTS_TO_ERROR_PROCESSOR
	call	PARSE_TWO_OPERANDS
	mov	cl, byte ptr ds:[ENCODER_CODE]
	call	ENC_EXCHANGE_ADD_BODY
	jmp	END_OF_STATEMENT

; INS_ARPL: the ARPL instruction.
INS_ARPL:	call	EMIT_PENDING_PROLOG
	jne	INS_CLTS_SKIP
	test	word ptr ds:[MODE_FLAGS], MODEF_PRIVILEGED
	je	INS_CLTS_TO_ERROR_PROCESSOR
	call	PARSE_TWO_OPERANDS
	push	es
	push	bp
	mov	es, ax
	mov	bp, di
	pop	di
	pop	ax
	mov	cl, 63h
	call	INS_ARPL_BODY
	jmp	END_OF_STATEMENT

; INS_CLTS: the CLTS instruction.
INS_CLTS:	call	EMIT_PENDING_PROLOG
	jne	INS_CLTS_SKIP
	test	word ptr ds:[MODE_FLAGS], MODEF_PRIVILEGED
	je	INS_CLTS_TO_ERROR_PROCESSOR
	mov	cx, 60Fh
	call	EMIT_OPCODES_CL_CH
	jmp	END_OF_STATEMENT
; INS_CLTS_SKIP: SKIP_REST_OF_LINE when EMIT_PENDING_PROLOG stops assembly: a jump island for the
; system instructions.
INS_CLTS_SKIP:	jmp	SKIP_REST_OF_LINE
; INS_CLTS_TO_ERROR_PROCESSOR: "Illegal instruction for currently selected processor(s)"
; (ERROR_PROCESSOR): a jump island for the system instructions.
INS_CLTS_TO_ERROR_PROCESSOR:	jmp	ERROR_PROCESSOR

; INS_LAR: the LAR instruction.
INS_LAR:	mov	al, 2
	jmp	short ENC_LOAD_ACCESS

; INS_LSL: the LSL instruction.
INS_LSL:	mov	al, 3
; ENC_LOAD_ACCESS: LAR or LSL with its opcode's low byte in AL: register and r/m operands encoded by
; ENC_LOAD_ACCESS_BODY (privileged instructions enabled only, [MODE_FLAGS] bit 7).
ENC_LOAD_ACCESS:	mov	byte ptr ds:[ENCODER_CODE], al
	call	EMIT_PENDING_PROLOG
	jne	INS_CLTS_SKIP
	test	word ptr ds:[MODE_FLAGS], MODEF_PRIVILEGED
	je	INS_CLTS_TO_ERROR_PROCESSOR
	call	PARSE_TWO_OPERANDS
	mov	cl, byte ptr ds:[ENCODER_CODE]
	call	ENC_LOAD_ACCESS_BODY
	jmp	END_OF_STATEMENT

; INS_LGDT: the LGDT instruction.
INS_LGDT:	mov	al, 10h
	jmp	short ENC_DESCRIPTOR_TABLE

; INS_LIDT: the LIDT instruction.
INS_LIDT:	mov	al, 18h
	jmp	short ENC_DESCRIPTOR_TABLE

; INS_SGDT: the SGDT instruction.
INS_SGDT:	mov	al, 0
	jmp	short ENC_DESCRIPTOR_TABLE

; INS_SIDT: the SIDT instruction.
INS_SIDT:	mov	al, 8

; ENC_DESCRIPTOR_TABLE: the encoder of the descriptor-table register loads and stores: LGDT,
; LIDT, SGDT and SIDT.
ENC_DESCRIPTOR_TABLE:	mov	ah, 1
	mov	word ptr ds:[ENCODER_CODE], ax
	call	EMIT_PENDING_PROLOG
	jne	INS_CLTS_SKIP
	test	word ptr ds:[MODE_FLAGS], MODEF_PRIVILEGED
	je	INS_CLTS_TO_ERROR_PROCESSOR
	call	NEED_OPERAND
	mov	cx, word ptr ds:[ENCODER_CODE]
	call	ENC_DESCRIPTOR_TABLE_BODY
	jmp	END_OF_STATEMENT

; INS_LLDT: the LLDT instruction.
INS_LLDT:	mov	al, 10h
	jmp	short ENC_SYSTEM_SEGMENT

; INS_LMSW: the LMSW instruction.
INS_LMSW:	mov	al, 30h
	jmp	short ENC_MACHINE_STATUS

; INS_LTR: the LTR instruction.
INS_LTR:	mov	al, 18h
	jmp	short ENC_SYSTEM_SEGMENT

; INS_SLDT: the SLDT instruction.
INS_SLDT:	mov	al, 0
	jmp	short ENC_SYSTEM_SEGMENT

; INS_SMSW: the SMSW instruction.
INS_SMSW:	mov	al, 20h
	jmp	short ENC_MACHINE_STATUS

; INS_STR: the STR instruction.
INS_STR:	mov	al, 8
	jmp	short ENC_SYSTEM_SEGMENT

; INS_VERR: the VERR instruction.
INS_VERR:	mov	al, 20h
	jmp	short ENC_SYSTEM_SEGMENT

; INS_VERW: the VERW instruction.
INS_VERW:	mov	al, 28h
; ENC_SYSTEM_SEGMENT: a 0F 00 system-segment instruction (LLDT, LTR, SLDT, STR, VERR, VERW), its reg
; field in AL: AH = 0, then ENC_SYSTEM_SEGMENT_BODY.
ENC_SYSTEM_SEGMENT:	xor	ah, ah
	jmp	short ENC_SYSTEM_SEGMENT_BODY
; ENC_MACHINE_STATUS: a 0F 01 machine-status-word instruction (LMSW, SMSW), its reg field in AL: AH
; = 1, then ENC_SYSTEM_SEGMENT_BODY.
ENC_MACHINE_STATUS:	mov	ah, 1
; ENC_SYSTEM_SEGMENT_BODY: the common tail of ENC_SYSTEM_SEGMENT and ENC_MACHINE_STATUS: AX (AL =
; the reg field, AH = 0 for opcode 0F 00 or 1 for 0F 01) saved in ENCODER_CODE; needs privileged
; instructions (MODEF_PRIVILEGED, else ERROR_PROCESSOR) and an operand, then ENC_SYSTEM_SEGMENT_EMIT
; with CX = ENCODER_CODE.
ENC_SYSTEM_SEGMENT_BODY:	mov	word ptr ds:[ENCODER_CODE], ax
	call	EMIT_PENDING_PROLOG
	jne	INS_INVLPG_SKIP
	test	word ptr ds:[MODE_FLAGS], MODEF_PRIVILEGED
	je	INS_INVLPG_TO_ERROR_PROCESSOR
	call	NEED_OPERAND
	mov	cx, word ptr ds:[ENCODER_CODE]
	call	ENC_SYSTEM_SEGMENT_EMIT
	jmp	END_OF_STATEMENT

; INS_INVD: the INVD instruction.
INS_INVD:	mov	al, 8
	jmp	short ENC_CACHE

; INS_WBINVD: the WBINVD instruction.
INS_WBINVD:	mov	al, 9

; ENC_CACHE: the encoder of the 486 cache instructions: INVD and WBINVD.
ENC_CACHE:	mov	ah, al
	mov	al, 0Fh
	mov	word ptr ds:[ENCODER_CODE], ax
	call	EMIT_PENDING_PROLOG
	jne	INS_INVLPG_SKIP
	test	word ptr ds:[MODE_FLAGS], MODEF_P486
	je	INS_INVLPG_TO_ERROR_PROCESSOR
	test	word ptr ds:[MODE_FLAGS], MODEF_PRIVILEGED
	je	INS_INVLPG_TO_ERROR_PROCESSOR
	mov	cx, word ptr ds:[ENCODER_CODE]
	call	EMIT_OPCODES_CL_CH
	jmp	END_OF_STATEMENT

; INS_INVLPG: the INVLPG instruction.
INS_INVLPG:	call	EMIT_PENDING_PROLOG
	jne	INS_INVLPG_SKIP
	test	word ptr ds:[MODE_FLAGS], MODEF_P486
	je	INS_INVLPG_TO_ERROR_PROCESSOR
	test	word ptr ds:[MODE_FLAGS], MODEF_PRIVILEGED
	je	INS_INVLPG_TO_ERROR_PROCESSOR
	call	NEED_OPERAND
	call	ENC_INVLPG
	jmp	END_OF_STATEMENT
; INS_INVLPG_SKIP: SKIP_REST_OF_LINE when EMIT_PENDING_PROLOG stops assembly: a jump island for the
; system and 486 instructions.
INS_INVLPG_SKIP:	jmp	SKIP_REST_OF_LINE
; INS_INVLPG_TO_ERROR_PROCESSOR: "Illegal instruction for currently selected processor(s)"
; (ERROR_PROCESSOR): a jump island for the system and 486 instructions.
INS_INVLPG_TO_ERROR_PROCESSOR:	jmp	ERROR_PROCESSOR

; INS_BOUND: the BOUND instruction.
INS_BOUND:	call	EMIT_PENDING_PROLOG
	jne	INS_INVLPG_SKIP
	test	word ptr ds:[MODE_FLAGS], MODEF_P186
	je	INS_INVLPG_TO_ERROR_PROCESSOR
	call	PARSE_TWO_OPERANDS
	mov	cl, 62h
	call	ENC_BOUND
	jmp	END_OF_STATEMENT

; INS_ENTER: the ENTER instruction.
INS_ENTER:	call	EMIT_PENDING_PROLOG
	jne	INS_INVLPG_SKIP
	test	word ptr ds:[MODE_FLAGS], MODEF_P186
	je	INS_INVLPG_TO_ERROR_PROCESSOR
	call	PARSE_TWO_OPERANDS
	call	ENC_ENTER
	jmp	END_OF_STATEMENT

; INS_ENTERW: the ENTERW instruction. bug (seen by running): no processor test, which INS_ENTER has:
; "enterw 4,0" assembles under P8086 without an error. INS_LEAVEW has none either.
INS_ENTERW:	call	EMIT_PENDING_PROLOG
	jne	INS_INVLPG_SKIP
	call	PARSE_TWO_OPERANDS
	call	ENC_ENTERW
	jmp	END_OF_STATEMENT

; INS_ENTERD: the ENTERD instruction.
INS_ENTERD:	call	EMIT_PENDING_PROLOG
	jne	INS_INVLPG_SKIP
	test	word ptr ds:[MODE_FLAGS], MODEF_P386
	je	INS_INVLPG_TO_ERROR_PROCESSOR
	call	PARSE_TWO_OPERANDS
	call	ENC_ENTERD
	jmp	END_OF_STATEMENT

; INS_INS: the INS instruction.
INS_INS:	call	EMIT_PENDING_PROLOG
	jne	INS_INVLPG_SKIP
	test	word ptr ds:[MODE_FLAGS], MODEF_P186
	je	INS_INVLPG_TO_ERROR_PROCESSOR
	call	DEFAULT_SEG_ES
	call	PARSE_TWO_OPERANDS
	mov	cl, 6Ch
	call	ENC_INS
	call	DEFAULT_SEG_DS
	jmp	END_OF_STATEMENT

; INS_OUTS: the OUTS instruction.
INS_OUTS:	call	EMIT_PENDING_PROLOG
	jne	INS_INVLPG_SKIP
	test	word ptr ds:[MODE_FLAGS], MODEF_P186
	je	INS_INVLPG_TO_ERROR_PROCESSOR
	call	PARSE_TWO_OPERANDS
	push	es
	push	bp
	mov	es, ax
	mov	bp, di
	pop	di
	pop	ax
	mov	cl, 6Eh
	call	ENC_INS
	jmp	END_OF_STATEMENT

; INS_INSB: the INSB instruction.
INS_INSB:	mov	al, 6Ch
	jmp	short ENC_186_NO_OPERANDS

; INS_OUTSB: the OUTSB instruction.
INS_OUTSB:	mov	al, 6Eh
	jmp	short ENC_186_NO_OPERANDS

; INS_LEAVE: the LEAVE instruction.
INS_LEAVE:	mov	al, 0C9h
; ENC_186_NO_OPERANDS: a one-byte 186 instruction, its opcode in AL (INSB, OUTSB, LEAVE): emitted,
; 186 and up only ([MODE_FLAGS] bit 1).
ENC_186_NO_OPERANDS:	mov	byte ptr ds:[ENCODER_CODE], al
	call	EMIT_PENDING_PROLOG
	jne	ENC_FPU_BCD_SKIP
	test	word ptr ds:[MODE_FLAGS], MODEF_P186
	je	ENC_FPU_BCD_TO_ERROR_PROCESSOR
	mov	cl, byte ptr ds:[ENCODER_CODE]
	call	EMIT_OPCODE_CL
	jmp	END_OF_STATEMENT

; INS_PUSHA: the PUSHA instruction.
INS_PUSHA:	mov	al, 60h
	jmp	short ENC_186_NO_OPERANDS_W

; INS_POPA: the POPA instruction.
INS_POPA:	mov	al, 61h
	jmp	short ENC_186_NO_OPERANDS_W

; INS_INSW: the INSW instruction.
INS_INSW:	mov	al, 6Dh
	jmp	short ENC_186_NO_OPERANDS_W

; INS_OUTSW: the OUTSW instruction.
INS_OUTSW:	mov	al, 6Fh

; ENC_186_NO_OPERANDS_W: the encoder of the 186 instructions without operands (word forms):
; INSW, OUTSW, POPA and PUSHA.
ENC_186_NO_OPERANDS_W:	mov	byte ptr ds:[ENCODER_CODE], al
	call	EMIT_PENDING_PROLOG
	jne	ENC_FPU_BCD_SKIP
	test	word ptr ds:[MODE_FLAGS], MODEF_P186
	je	ENC_FPU_BCD_TO_ERROR_PROCESSOR
	mov	cl, byte ptr ds:[ENCODER_CODE]
	call	ENC_NO_OPERANDS_W_BODY
	jmp	END_OF_STATEMENT

; INS_FBLD: the FBLD instruction.
INS_FBLD:	mov	al, 20h
	jmp	short ENC_FPU_BCD

; INS_FBSTP: the FBSTP instruction.
INS_FBSTP:	mov	al, 30h

; ENC_FPU_BCD: the encoder of the packed-BCD loads and stores: FBLD and FBSTP.
ENC_FPU_BCD:	mov	byte ptr ds:[ENCODER_CODE], al
	call	EMIT_PENDING_PROLOG
	jne	ENC_FPU_BCD_SKIP
	test	word ptr ds:[MODE_FLAGS], MODEF_P8087
	je	ENC_FPU_BCD_TO_ERROR_PROCESSOR
	call	NEED_OPERAND
	mov	cl, byte ptr ds:[ENCODER_CODE]
	mov	ch, 0DFh
	call	FPU_TBYTE_OPERAND
	jmp	END_OF_STATEMENT

; ENC_FPU_BCD_SKIP: skip the rest of the line: a jump island placed after ENC_FPU_BCD.
ENC_FPU_BCD_SKIP:	jmp	SKIP_REST_OF_LINE

; ENC_FPU_BCD_TO_ERROR_PROCESSOR: go on at ERROR_PROCESSOR: a jump island placed after ENC_FPU_BCD.
ENC_FPU_BCD_TO_ERROR_PROCESSOR:	jmp	ERROR_PROCESSOR

; INS_FWAIT: the FWAIT instruction.
INS_FWAIT:	call	EMIT_PENDING_PROLOG
	jne	ENC_FPU_BCD_SKIP
	test	word ptr ds:[MODE_FLAGS], MODEF_P8087
	je	ENC_FPU_BCD_TO_ERROR_PROCESSOR
	call	EMIT_FWAIT
	jmp	END_OF_STATEMENT

; INS_FLD: the FLD instruction.
INS_FLD:	mov	ax, 28h
	jmp	short ENC_FPU_LOAD_STORE

; INS_FSTP: the FSTP instruction.
INS_FSTP:	mov	ax, 1838h

; ENC_FPU_LOAD_STORE: the encoder of the real loads and stores: FLD and FSTP.
ENC_FPU_LOAD_STORE:	mov	word ptr ds:[ENCODER_CODE], ax
	call	EMIT_PENDING_PROLOG
	jne	ENC_FPU_BCD_SKIP
	test	word ptr ds:[MODE_FLAGS], MODEF_P8087
	je	ENC_FPU_BCD_TO_ERROR_PROCESSOR
	call	PARSE_ST
	je	@@1
	call	PARSE_OPERAND
	jne	@@3
	mov	cx, word ptr ds:[ENCODER_CODE]
	call	FPU_LOAD_STORE_REAL
	jmp	END_OF_STATEMENT
@@1:	mov	ch, 0D9h
	mov	cl, byte ptr ds:[ENCODER_CODE+1]
	and	cl, cl
	je	@@2
	or	ch, 4
@@2:	call	FPU_ONE_OPERAND
	jmp	END_OF_STATEMENT
@@3:	mov	cl, byte ptr ds:[ENCODER_CODE+1]
	mov	ch, 0D9h
	and	cl, cl
	je	@@4
	or	ch, 4
@@4:	or	cl, 0C1h
	call	FPU_NO_OPERANDS_BODY
	jmp	END_OF_STATEMENT

; INS_FILD: the FILD instruction.
INS_FILD:	mov	ax, 28h
	jmp	short ENC_FPU_INT_LOAD_STORE

; INS_FISTP: the FISTP instruction.
INS_FISTP:	mov	ax, 1838h

; ENC_FPU_INT_LOAD_STORE: the encoder of the integer loads and stores: FILD and FISTP.
ENC_FPU_INT_LOAD_STORE:	mov	word ptr ds:[ENCODER_CODE], ax
	call	EMIT_PENDING_PROLOG
	jne	ENC_FPU_INT_LOAD_STORE_SKIP
	test	word ptr ds:[MODE_FLAGS], MODEF_P8087
	je	ENC_FPU_INT_LOAD_STORE_TO_ERROR_PROCESSOR
	call	NEED_OPERAND
	mov	cx, word ptr ds:[ENCODER_CODE]
	call	FPU_INTEGER_LOAD_STORE
	jmp	END_OF_STATEMENT

; ENC_FPU_INT_LOAD_STORE_SKIP: skip the rest of the line: a jump island placed after
; ENC_FPU_INT_LOAD_STORE.
ENC_FPU_INT_LOAD_STORE_SKIP:	jmp	SKIP_REST_OF_LINE

; ENC_FPU_INT_LOAD_STORE_TO_ERROR_PROCESSOR: go on at ERROR_PROCESSOR: a jump island placed after
; ENC_FPU_INT_LOAD_STORE.
ENC_FPU_INT_LOAD_STORE_TO_ERROR_PROCESSOR:	jmp	ERROR_PROCESSOR

; INS_FLDENV: the FLDENV instruction.
INS_FLDENV:	mov	ax, 0D920h
	jmp	short ENC_FPU_ENVIRONMENT

; INS_FRSTOR: the FRSTOR instruction.
INS_FRSTOR:	mov	ax, 0DD20h
	jmp	short ENC_FPU_ENVIRONMENT

; INS_FSAVE: the FSAVE instruction.
INS_FSAVE:	mov	ax, 0DD30h
	jmp	short ENC_FPU_ENVIRONMENT

; INS_FSTENV: the FSTENV instruction.
INS_FSTENV:	mov	ax, 0D930h

; ENC_FPU_ENVIRONMENT: the encoder of the environment and state saves and restores: FLDENV,
; FRSTOR, FSAVE and FSTENV.
ENC_FPU_ENVIRONMENT:	mov	word ptr ds:[ENCODER_CODE], ax
	call	EMIT_PENDING_PROLOG
	jne	ENC_FPU_INT_LOAD_STORE_SKIP
	test	word ptr ds:[MODE_FLAGS], MODEF_P8087
	je	ENC_FPU_INT_LOAD_STORE_TO_ERROR_PROCESSOR
	call	NEED_OPERAND
	mov	cx, word ptr ds:[ENCODER_CODE]
	call	FPU_MEMORY_OPERAND
	jmp	END_OF_STATEMENT

; INS_FNSAVE: the FNSAVE instruction.
INS_FNSAVE:	mov	ax, 0DD30h
	jmp	short ENC_FPU_ENVIRONMENT_NW

; INS_FNSTENV: the FNSTENV instruction.
INS_FNSTENV:	mov	ax, 0D930h

; ENC_FPU_ENVIRONMENT_NW: the encoder of the no-wait environment and state saves: FNSAVE and
; FNSTENV.
ENC_FPU_ENVIRONMENT_NW:	mov	word ptr ds:[ENCODER_CODE], ax
	call	EMIT_PENDING_PROLOG
	jne	ENC_FPU_INT_LOAD_STORE_SKIP
	test	word ptr ds:[MODE_FLAGS], MODEF_P8087
	je	ENC_FPU_INT_LOAD_STORE_TO_ERROR_PROCESSOR
	call	NEED_OPERAND
	mov	cx, word ptr ds:[ENCODER_CODE]
	call	FPU_MEMORY_NOWAIT
	jmp	END_OF_STATEMENT

; INS_FSTSW: the FSTSW instruction.
INS_FSTSW:	call	EMIT_PENDING_PROLOG
	jne	ENC_FPU_INT_LOAD_STORE_SKIP
	test	word ptr ds:[MODE_FLAGS], MODEF_P8087
	je	ENC_FPU_INT_LOAD_STORE_TO_ERROR_PROCESSOR
	call	NEED_OPERAND
	mov	cx, 0DD38h
	call	ENC_FSTSW
	jmp	END_OF_STATEMENT

; INS_FLDCW: the FLDCW instruction.
INS_FLDCW:	mov	ax, 0D928h
	jmp	short ENC_FPU_CONTROL_WORD

; INS_FSTCW: the FSTCW instruction.
INS_FSTCW:	mov	ax, 0D938h

; ENC_FPU_CONTROL_WORD: the encoder of the control word loads and stores: FLDCW and FSTCW.
ENC_FPU_CONTROL_WORD:	mov	word ptr ds:[ENCODER_CODE], ax
	call	EMIT_PENDING_PROLOG
	jne	INS_FNSTCW_SKIP
	test	word ptr ds:[MODE_FLAGS], MODEF_P8087
	je	INS_FNSTCW_TO_ERROR_PROCESSOR
	call	NEED_OPERAND
	mov	cx, word ptr ds:[ENCODER_CODE]
	call	FPU_WORD_OPERAND
	jmp	END_OF_STATEMENT

; INS_FNSTSW: the FNSTSW instruction.
INS_FNSTSW:	call	EMIT_PENDING_PROLOG
	jne	INS_FNSTCW_SKIP
	test	word ptr ds:[MODE_FLAGS], MODEF_P8087
	je	INS_FNSTCW_TO_ERROR_PROCESSOR
	call	NEED_OPERAND
	mov	cx, 0DD38h
	call	ENC_FNSTSW
	jmp	END_OF_STATEMENT

; INS_FNSTCW: the FNSTCW instruction.
INS_FNSTCW:	mov	ax, 0D938h
	mov	word ptr ds:[ENCODER_CODE], ax
	call	EMIT_PENDING_PROLOG
	jne	INS_FNSTCW_SKIP
	test	word ptr ds:[MODE_FLAGS], MODEF_P8087
	je	INS_FNSTCW_TO_ERROR_PROCESSOR
	call	NEED_OPERAND
	mov	cx, word ptr ds:[ENCODER_CODE]
	call	FPU_WORD_NOWAIT
	jmp	END_OF_STATEMENT

; INS_FNSTCW_SKIP: skip the rest of the line: a jump island placed after INS_FNSTCW.
INS_FNSTCW_SKIP:	jmp	SKIP_REST_OF_LINE

; INS_FNSTCW_TO_ERROR_PROCESSOR: go on at ERROR_PROCESSOR: a jump island placed after INS_FNSTCW.
INS_FNSTCW_TO_ERROR_PROCESSOR:	jmp	ERROR_PROCESSOR

; INS_F2XM1: the F2XM1 instruction.
INS_F2XM1:	mov	ax, 0D9F0h
	jmp	ENC_FPU_NO_OPERANDS

; INS_FABS: the FABS instruction.
INS_FABS:	mov	ax, 0D9E1h
	jmp	ENC_FPU_NO_OPERANDS

; INS_FCHS: the FCHS instruction.
INS_FCHS:	mov	ax, 0D9E0h
	jmp	short ENC_FPU_NO_OPERANDS

; INS_FCLEX: the FCLEX instruction.
INS_FCLEX:	mov	ax, 0DBE2h
	jmp	short ENC_FPU_NO_OPERANDS

; INS_FDECSTP: the FDECSTP instruction.
INS_FDECSTP:	mov	ax, 0D9F6h
	jmp	short ENC_FPU_NO_OPERANDS

; INS_FDISI: the FDISI instruction.
INS_FDISI:	mov	ax, 0DBE1h
	jmp	short ENC_FPU_NO_OPERANDS

; INS_FENI: the FENI instruction.
INS_FENI:	mov	ax, 0DBE0h
	jmp	short ENC_FPU_NO_OPERANDS

; INS_FINCSTP: the FINCSTP instruction.
INS_FINCSTP:	mov	ax, 0D9F7h
	jmp	short ENC_FPU_NO_OPERANDS

; INS_FINIT: the FINIT instruction.
INS_FINIT:	mov	ax, 0DBE3h
	jmp	short ENC_FPU_NO_OPERANDS

; INS_FLD1: the FLD1 instruction.
INS_FLD1:	mov	ax, 0D9E8h
	jmp	short ENC_FPU_NO_OPERANDS

; INS_FLDL2E: the FLDL2E instruction.
INS_FLDL2E:	mov	ax, 0D9EAh
	jmp	short ENC_FPU_NO_OPERANDS

; INS_FLDL2T: the FLDL2T instruction.
INS_FLDL2T:	mov	ax, 0D9E9h
	jmp	short ENC_FPU_NO_OPERANDS

; INS_FLDLG2: the FLDLG2 instruction.
INS_FLDLG2:	mov	ax, 0D9ECh
	jmp	short ENC_FPU_NO_OPERANDS

; INS_FLDLN2: the FLDLN2 instruction.
INS_FLDLN2:	mov	ax, 0D9EDh
	jmp	short ENC_FPU_NO_OPERANDS

; INS_FLDPI: the FLDPI instruction.
INS_FLDPI:	mov	ax, 0D9EBh
	jmp	short ENC_FPU_NO_OPERANDS

; INS_FLDZ: the FLDZ instruction.
INS_FLDZ:	mov	ax, 0D9EEh
	jmp	short ENC_FPU_NO_OPERANDS

; INS_FNOP: the FNOP instruction.
INS_FNOP:	mov	ax, 0D9D0h
	jmp	short ENC_FPU_NO_OPERANDS

; INS_FPATAN: the FPATAN instruction.
INS_FPATAN:	mov	ax, 0D9F3h
	jmp	short ENC_FPU_NO_OPERANDS

; INS_FPREM: the FPREM instruction.
INS_FPREM:	mov	ax, 0D9F8h
	jmp	short ENC_FPU_NO_OPERANDS

; INS_FPTAN: the FPTAN instruction.
INS_FPTAN:	mov	ax, 0D9F2h
	jmp	short ENC_FPU_NO_OPERANDS

; INS_FRNDINT: the FRNDINT instruction.
INS_FRNDINT:	mov	ax, 0D9FCh
	jmp	short ENC_FPU_NO_OPERANDS

; INS_FSCALE: the FSCALE instruction.
INS_FSCALE:	mov	ax, 0D9FDh
	jmp	short ENC_FPU_NO_OPERANDS

; INS_FSQRT: the FSQRT instruction.
INS_FSQRT:	mov	ax, 0D9FAh
	jmp	short ENC_FPU_NO_OPERANDS

; INS_FTST: the FTST instruction.
INS_FTST:	mov	ax, 0D9E4h
	jmp	short ENC_FPU_NO_OPERANDS

; INS_FXAM: the FXAM instruction.
INS_FXAM:	mov	ax, 0D9E5h
	jmp	short ENC_FPU_NO_OPERANDS

; INS_FXTRACT: the FXTRACT instruction.
INS_FXTRACT:	mov	ax, 0D9F4h
	jmp	short ENC_FPU_NO_OPERANDS

; INS_FYL2X: the FYL2X instruction.
INS_FYL2X:	mov	ax, 0D9F1h
	jmp	short ENC_FPU_NO_OPERANDS

; INS_FYL2XP1: the FYL2XP1 instruction.
INS_FYL2XP1:	mov	ax, 0D9F9h

; ENC_FPU_NO_OPERANDS: the encoder of the coprocessor instructions without operands: F2XM1,
; FABS, FCHS, FCLEX, FDECSTP, FDISI, FENI, FINCSTP, FINIT, FLD1, FLDL2E, FLDL2T, FLDLG2,
; FLDLN2, FLDPI, FLDZ, FNOP, FPATAN, FPREM, FPTAN, FRNDINT, FSCALE, FSQRT, FTST, FXAM,
; FXTRACT, FYL2X and FYL2XP1.
ENC_FPU_NO_OPERANDS:	mov	word ptr ds:[ENCODER_CODE], ax
	call	EMIT_PENDING_PROLOG
	jne	INS_FSETPM_SKIP
	test	word ptr ds:[MODE_FLAGS], MODEF_P8087

; ENC_FPU_NO_OPERANDS_TAIL: the common end of the coprocessor instructions without operands
; (ENC_FPU_NO_OPERANDS, ENC_387_NO_OPERANDS, INS_FSETPM), entered with the zero flag of the
; caller's MODE_FLAGS test of its coprocessor bit (MODEF_P8087, MODEF_P387 or MODEF_P287): zero goes
; to ERROR_PROCESSOR; else FPU_NO_OPERANDS_BODY emits the opcode bytes in ENCODER_CODE (CX).
ENC_FPU_NO_OPERANDS_TAIL:	je	INS_FSETPM_TO_ERROR_PROCESSOR
	mov	cx, word ptr ds:[ENCODER_CODE]
	call	FPU_NO_OPERANDS_BODY
	jmp	END_OF_STATEMENT

; INS_FPREM1: the FPREM1 instruction.
INS_FPREM1:	mov	ax, 0D9F5h
	jmp	short ENC_387_NO_OPERANDS

; INS_FCOS: the FCOS instruction.
INS_FCOS:	mov	ax, 0D9FFh
	jmp	short ENC_387_NO_OPERANDS

; INS_FSIN: the FSIN instruction.
INS_FSIN:	mov	ax, 0D9FEh
	jmp	short ENC_387_NO_OPERANDS

; INS_FSINCOS: the FSINCOS instruction.
INS_FSINCOS:	mov	ax, 0D9FBh
	jmp	short ENC_387_NO_OPERANDS

; INS_FUCOMPP: the FUCOMPP instruction.
INS_FUCOMPP:	mov	ax, 0DAE9h

; ENC_387_NO_OPERANDS: the encoder of the 387 instructions without operands: FCOS, FPREM1,
; FSIN, FSINCOS and FUCOMPP.
ENC_387_NO_OPERANDS:	mov	word ptr ds:[ENCODER_CODE], ax
	call	EMIT_PENDING_PROLOG
	jne	INS_FSETPM_SKIP
	test	word ptr ds:[MODE_FLAGS], MODEF_P387
	jmp	ENC_FPU_NO_OPERANDS_TAIL

; INS_FSETPM: the FSETPM instruction.
INS_FSETPM:	mov	word ptr ds:[ENCODER_CODE], 0DBE4h
	call	EMIT_PENDING_PROLOG
	jne	INS_FSETPM_SKIP
	test	word ptr ds:[MODE_FLAGS], MODEF_P287
	jmp	ENC_FPU_NO_OPERANDS_TAIL

; INS_FSETPM_SKIP: skip the rest of the line: a jump island placed after INS_FSETPM.
INS_FSETPM_SKIP:	jmp	SKIP_REST_OF_LINE

; INS_FSETPM_TO_ERROR_PROCESSOR: go on at ERROR_PROCESSOR: a jump island placed after INS_FSETPM.
INS_FSETPM_TO_ERROR_PROCESSOR:	jmp	ERROR_PROCESSOR

; INS_FNCLEX: the FNCLEX instruction.
INS_FNCLEX:	mov	ax, 0DBE2h
	jmp	short ENC_FPU_NO_WAIT

; INS_FNDISI: the FNDISI instruction.
INS_FNDISI:	mov	ax, 0DBE1h
	jmp	short ENC_FPU_NO_WAIT

; INS_FNENI: the FNENI instruction.
INS_FNENI:	mov	ax, 0DBE0h
	jmp	short ENC_FPU_NO_WAIT

; INS_FNINIT: the FNINIT instruction.
INS_FNINIT:	mov	ax, 0DBE3h

; ENC_FPU_NO_WAIT: the encoder of the no-wait coprocessor instructions: FNCLEX, FNDISI, FNENI
; and FNINIT.
ENC_FPU_NO_WAIT:	mov	word ptr ds:[ENCODER_CODE], ax
	call	EMIT_PENDING_PROLOG
	jne	INS_FSETPM_SKIP
	test	word ptr ds:[MODE_FLAGS], MODEF_P8087
	je	INS_FSETPM_TO_ERROR_PROCESSOR
	mov	cx, word ptr ds:[ENCODER_CODE]
	call	EMIT_CH_CL
	jmp	END_OF_STATEMENT

; INS_FADDP: the FADDP instruction.
INS_FADDP:	mov	al, 0
	jmp	short ENC_FPU_POP

; INS_FDIVP: the FDIVP instruction.
INS_FDIVP:	mov	al, 38h
	jmp	short ENC_FPU_POP

; INS_FDIVRP: the FDIVRP instruction.
INS_FDIVRP:	mov	al, 30h
	jmp	short ENC_FPU_POP

; INS_FMULP: the FMULP instruction.
INS_FMULP:	mov	al, 8
	jmp	short ENC_FPU_POP

; INS_FSUBP: the FSUBP instruction.
INS_FSUBP:	mov	al, 28h
	jmp	short ENC_FPU_POP

; INS_FSUBRP: the FSUBRP instruction.
INS_FSUBRP:	mov	al, 20h
	jmp	short ENC_FPU_POP

; INS_FCOMPP: the FCOMPP instruction.
INS_FCOMPP:	mov	al, 18h

; ENC_FPU_POP: the encoder of the coprocessor arithmetic with pop: FADDP, FCOMPP, FDIVP,
; FDIVRP, FMULP, FSUBP and FSUBRP.
ENC_FPU_POP:	mov	byte ptr ds:[ENCODER_CODE], al
	call	EMIT_PENDING_PROLOG
	jne	INS_FSETPM_SKIP
	test	word ptr ds:[MODE_FLAGS], MODEF_P8087
	je	INS_FSETPM_TO_ERROR_PROCESSOR
	call	PARSE_ST
	jne	@@3
	call	NEXT_TOKEN
	jne	@@2
	cmp	ax, word ptr ds:[KW_COMMA]
	jne	@@2
	add	si, 2
	push	es
	push	bp
	call	PARSE_ST
	pop	di
	pop	ax
@@1:	mov	cl, byte ptr ds:[ENCODER_CODE]
	mov	ch, 0DEh
	call	ENC_FPU_POP_BODY
	jmp	END_OF_STATEMENT
@@2:	push	es
	push	bp
	call	NEW_OPERAND
	pop	di
	pop	ax
	jmp	@@1
@@3:	mov	ch, 0DEh
	mov	cl, byte ptr ds:[ENCODER_CODE]
	or	cl, 0C1h
	call	FPU_NO_OPERANDS_BODY
	jmp	END_OF_STATEMENT

; INS_FUCOM: the FUCOM instruction.
INS_FUCOM:	mov	ax, 0DD20h
	jmp	short ENC_FPU_UNORDERED

; INS_FUCOMP: the FUCOMP instruction.
INS_FUCOMP:	mov	ax, 0DD28h

; ENC_FPU_UNORDERED: the encoder of the unordered compares: FUCOM and FUCOMP.
ENC_FPU_UNORDERED:	mov	word ptr ds:[ENCODER_CODE], ax
	call	EMIT_PENDING_PROLOG
	jne	ENC_FPU_UNORDERED_BODY_SKIP
	test	word ptr ds:[MODE_FLAGS], MODEF_P387
	jmp	short ENC_FPU_UNORDERED_BODY

; INS_FFREE: the FFREE instruction.
INS_FFREE:	mov	ax, 0DD00h
	jmp	short ENC_FPU_STACK_REGISTER

; INS_FXCH: the FXCH instruction.
INS_FXCH:	mov	ax, 0D908h

; ENC_FPU_STACK_REGISTER: the encoder of the coprocessor instructions on a stack register:
; FFREE and FXCH.
ENC_FPU_STACK_REGISTER:	mov	word ptr ds:[ENCODER_CODE], ax
	call	EMIT_PENDING_PROLOG
	jne	ENC_FPU_UNORDERED_BODY_SKIP
	test	word ptr ds:[MODE_FLAGS], MODEF_P8087

; ENC_FPU_UNORDERED_BODY: the common tail of ENC_FPU_UNORDERED (FUCOM, FUCOMP) and
; ENC_FPU_STACK_REGISTER (FFREE, FXCH), entered with the zero flag of the caller's MODE_FLAGS test
; (zero: ERROR_PROCESSOR): an ST(i) operand goes to FPU_ONE_OPERAND with CX = ENCODER_CODE; with
; no stack operand, ST(1) is meant: ENCODER_CODE with CL or 0C1h to FPU_NO_OPERANDS_BODY.
ENC_FPU_UNORDERED_BODY:	je	ENC_FPU_UNORDERED_BODY_TO_ERROR_PROCESSOR
	call	PARSE_ST
	je	@@1
	mov	cx, word ptr ds:[ENCODER_CODE]
	or	cl, 0C1h
	call	FPU_NO_OPERANDS_BODY
	jmp	END_OF_STATEMENT
@@1:	mov	cx, word ptr ds:[ENCODER_CODE]
	call	FPU_ONE_OPERAND
	jmp	END_OF_STATEMENT
; ENC_FPU_UNORDERED_BODY_SKIP: SKIP_REST_OF_LINE when EMIT_PENDING_PROLOG stops assembly: a jump
; island for the coprocessor instructions.
ENC_FPU_UNORDERED_BODY_SKIP:	jmp	SKIP_REST_OF_LINE
; ENC_FPU_UNORDERED_BODY_TO_ERROR_PROCESSOR: "Illegal instruction for currently selected
; processor(s)" (ERROR_PROCESSOR): a jump island for the coprocessor instructions.
ENC_FPU_UNORDERED_BODY_TO_ERROR_PROCESSOR:	jmp	ERROR_PROCESSOR

; INS_FIADD: the FIADD instruction.
INS_FIADD:	mov	ax, 0DA00h
	jmp	short ENC_FPU_INTEGER

; INS_FICOM: the FICOM instruction.
INS_FICOM:	mov	ax, 0DA10h
	jmp	short ENC_FPU_INTEGER

; INS_FICOMP: the FICOMP instruction.
INS_FICOMP:	mov	ax, 0DA18h
	jmp	short ENC_FPU_INTEGER

; INS_FIDIV: the FIDIV instruction.
INS_FIDIV:	mov	ax, 0DA30h
	jmp	short ENC_FPU_INTEGER

; INS_FIDIVR: the FIDIVR instruction.
INS_FIDIVR:	mov	ax, 0DA38h
	jmp	short ENC_FPU_INTEGER

; INS_FIMUL: the FIMUL instruction.
INS_FIMUL:	mov	ax, 0DA08h
	jmp	short ENC_FPU_INTEGER

; INS_FIST: the FIST instruction.
INS_FIST:	mov	ax, 0DB10h
	jmp	short ENC_FPU_INTEGER

; INS_FISUB: the FISUB instruction.
INS_FISUB:	mov	ax, 0DA20h
	jmp	short ENC_FPU_INTEGER

; INS_FISUBR: the FISUBR instruction.
INS_FISUBR:	mov	ax, 0DA28h

; ENC_FPU_INTEGER: the encoder of the coprocessor integer arithmetic: FIADD, FICOM, FICOMP,
; FIDIV, FIDIVR, FIMUL, FIST, FISUB and FISUBR.
ENC_FPU_INTEGER:	mov	word ptr ds:[ENCODER_CODE], ax
	call	EMIT_PENDING_PROLOG
	jne	ENC_FPU_UNORDERED_BODY_SKIP
	test	word ptr ds:[MODE_FLAGS], MODEF_P8087
	je	ENC_FPU_UNORDERED_BODY_TO_ERROR_PROCESSOR

; FPU_INTEGER_STATEMENT: the rest of ENC_FPU_INTEGER past its coprocessor check (nothing else
; refers to this label): needs an operand, then FPU_INTEGER_OPERAND with CX = ENCODER_CODE (CH =
; the escape byte DAh/DBh, CL = the reg field), then END_OF_STATEMENT.
FPU_INTEGER_STATEMENT:	call	NEED_OPERAND
	mov	cx, word ptr ds:[ENCODER_CODE]
	call	FPU_INTEGER_OPERAND
	jmp	END_OF_STATEMENT

; INS_FADD: the FADD instruction.
INS_FADD:	mov	ax, 0
	jmp	short ENC_FPU_ARITHMETIC

; INS_FMUL: the FMUL instruction.
INS_FMUL:	mov	ax, 808h
	jmp	short ENC_FPU_ARITHMETIC

; INS_FDIV: the FDIV instruction.
INS_FDIV:	mov	ax, 3038h
	jmp	short ENC_FPU_ARITHMETIC

; INS_FDIVR: the FDIVR instruction.
INS_FDIVR:	mov	ax, 3830h
	jmp	short ENC_FPU_ARITHMETIC

; INS_FSUB: the FSUB instruction.
INS_FSUB:	mov	ax, 2028h
	jmp	short ENC_FPU_ARITHMETIC

; INS_FSUBR: the FSUBR instruction.
INS_FSUBR:	mov	ax, 2820h
	jmp	short ENC_FPU_ARITHMETIC

; ENC_FPU_ARITHMETIC: the encoder of the coprocessor arithmetic FADD, FDIV, FDIVR, FMUL, FSUB and
; FSUBR, AX from the keyword (AH = the reg field of the memory form and of the D8h register form,
; AL = that of the DCh register form and of the DEh pop form): a memory operand goes to
; FPU_REAL_OPERAND (CH = D8h, CL = AH); no operand means the pop form on ST(1) (DEh, AL or 0C1h,
; FPU_NO_OPERANDS_BODY); two stack registers go to FPU_TWO_OPERANDS with CX = ENCODER_CODE, DH =
; AH, CH = D8h (D8h with AH when the first is ST, DCh with AL when the second is ST), with "Too
; few operands to" if the comma is missing and "Need stack argument" if the second operand is not
; a stack register.
ENC_FPU_ARITHMETIC:	mov	word ptr ds:[ENCODER_CODE], ax
	call	EMIT_PENDING_PROLOG
	jne	ENC_FPU_UNORDERED_BODY_SKIP
	test	word ptr ds:[MODE_FLAGS], MODEF_P8087
	je	ENC_FPU_UNORDERED_BODY_TO_ERROR_PROCESSOR
	call	PARSE_ST
	je	@@1
	call	PARSE_OPERAND
	jne	@@4
	mov	ch, 0D8h
	mov	cl, byte ptr ds:[ENCODER_CODE+1]
	call	FPU_REAL_OPERAND
	jmp	END_OF_STATEMENT
@@1:	call	NEXT_TOKEN
	jne	@@3
	cmp	ax, word ptr ds:[KW_COMMA]
	jne	@@3
	add	si, 2
	push	es
	push	bp
	call	PARSE_ST
	pop	di
	pop	ax
	je	@@2
	mov	cx, E_NEED_STACK_ARGUMENT
	push	ax
	push	di
	call	ERROR_REPORT
	call	NEW_OPERAND
	pop	di
	pop	ax
@@2:	mov	cx, word ptr ds:[ENCODER_CODE]
	mov	dh, ch
	mov	ch, 0D8h
	call	FPU_TWO_OPERANDS
	jmp	END_OF_STATEMENT
@@3:	mov	cx, E_TOO_FEW_OPERANDS
	call	ERROR_REPORT
	push	es
	push	bp
	call	NEW_OPERAND
	pop	di
	pop	ax
	jmp	@@2
@@4:	mov	ch, 0DEh
	mov	cl, byte ptr ds:[ENCODER_CODE]
	or	cl, 0C1h
	call	FPU_NO_OPERANDS_BODY
	jmp	END_OF_STATEMENT

; INS_FST: the FST instruction.
INS_FST:	mov	ax, 0D910h
	jmp	short ENC_FPU_COMPARE_STORE

; INS_FCOM: the FCOM instruction.
INS_FCOM:	mov	ax, 0D810h
	jmp	short ENC_FPU_COMPARE_STORE

; INS_FCOMP: the FCOMP instruction.
INS_FCOMP:	mov	ax, 0D818h

; ENC_FPU_COMPARE_STORE: the encoder of the coprocessor compare and store: FCOM, FCOMP and FST (AX
; the opcode word, kept in ENCODER_CODE). Without a coprocessor (MODEF_P8087 clear) "Illegal
; instruction for currently selected processor(s)". A stack register operand goes to
; FPU_ONE_OPERAND, a memory operand to FPU_REAL_OPERAND, no operand means ST(1) (CL or 0C1h,
; FPU_NO_OPERANDS_BODY); in the register forms FST's D9h becomes DDh.
ENC_FPU_COMPARE_STORE:	mov	word ptr ds:[ENCODER_CODE], ax
	call	EMIT_PENDING_PROLOG
	jne	ENC_FPU_COMPARE_STORE_SKIP
	test	word ptr ds:[MODE_FLAGS], MODEF_P8087
	je	ENC_FPU_COMPARE_STORE_TO_ERROR_PROCESSOR
	call	PARSE_ST
	je	@@1
	call	PARSE_OPERAND
	jne	@@3
	mov	cx, word ptr ds:[ENCODER_CODE]
	call	FPU_REAL_OPERAND
	jmp	END_OF_STATEMENT
@@1:	mov	cx, word ptr ds:[ENCODER_CODE]
	test	ch, 1
	je	@@2
	or	ch, 4
@@2:	call	FPU_ONE_OPERAND
	jmp	END_OF_STATEMENT
@@3:	mov	cx, word ptr ds:[ENCODER_CODE]
	test	ch, 1
	je	@@4
	or	ch, 4
@@4:	or	cl, 0C1h
	call	FPU_NO_OPERANDS_BODY
	jmp	END_OF_STATEMENT

; ENC_FPU_COMPARE_STORE_SKIP: skip the rest of the line: a jump island placed after
; ENC_FPU_COMPARE_STORE.
ENC_FPU_COMPARE_STORE_SKIP:	jmp	SKIP_REST_OF_LINE

; ENC_FPU_COMPARE_STORE_TO_ERROR_PROCESSOR: go on at ERROR_PROCESSOR: a jump island placed after
; ENC_FPU_COMPARE_STORE.
ENC_FPU_COMPARE_STORE_TO_ERROR_PROCESSOR:	jmp	ERROR_PROCESSOR

; INS_XCHG: the XCHG instruction.
INS_XCHG:	call	EMIT_PENDING_PROLOG
	jne	ENC_FPU_COMPARE_STORE_SKIP
	call	PARSE_TWO_OPERANDS
	call	ENC_XCHG
	jmp	END_OF_STATEMENT

; INS_TEST: the TEST instruction.
INS_TEST:	call	EMIT_PENDING_PROLOG
	jne	ENC_FPU_COMPARE_STORE_SKIP
	call	PARSE_TWO_OPERANDS
	call	ENC_TEST
	jmp	END_OF_STATEMENT

; INS_ADD: the ADD instruction.
INS_ADD:	xor	al, al
	jmp	short ENC_ARITHMETIC

; INS_OR: the OR instruction.
INS_OR:	mov	al, 8
	jmp	short ENC_ARITHMETIC

; INS_ADC: the ADC instruction.
INS_ADC:	mov	al, 10h
	jmp	short ENC_ARITHMETIC

; INS_SBB: the SBB instruction.
INS_SBB:	mov	al, 18h
	jmp	short ENC_ARITHMETIC

; INS_AND: the AND instruction.
INS_AND:	mov	al, 20h
	jmp	short ENC_ARITHMETIC

; INS_SUB: the SUB instruction.
INS_SUB:	mov	al, 28h
	jmp	short ENC_ARITHMETIC

; INS_XOR: the XOR instruction.
INS_XOR:	mov	al, 30h
	jmp	short ENC_ARITHMETIC

; INS_CMP: the CMP instruction.
INS_CMP:	mov	al, 38h
; ENC_ARITHMETIC: a two-operand arithmetic instruction, its opcode base in AL (ADD .. CMP): register
; and r/m operands encoded by ENC_ARITHMETIC_BODY.
ENC_ARITHMETIC:	mov	byte ptr ds:[ENCODER_CODE], al
	call	EMIT_PENDING_PROLOG
	jne	ENC_FPU_COMPARE_STORE_SKIP
	call	PARSE_TWO_OPERANDS
	mov	cl, byte ptr ds:[ENCODER_CODE]
	call	ENC_ARITHMETIC_BODY
	jmp	END_OF_STATEMENT

; INS_INT: the INT instruction.
INS_INT:	call	EMIT_PENDING_PROLOG
	jne	ENC_FPU_COMPARE_STORE_SKIP
	call	NEED_OPERAND
	call	ENC_INT
	jmp	END_OF_STATEMENT

; INS_ESC: the ESC instruction.
INS_ESC:	call	EMIT_PENDING_PROLOG
	jne	INS_POP_SKIP
	call	PARSE_TWO_OPERANDS
	call	ENC_ESC
	jmp	END_OF_STATEMENT

; INS_INC: the INC instruction.
INS_INC:	xor	al, al
	jmp	short ENC_INC_DEC

; INS_DEC: the DEC instruction.
INS_DEC:	mov	al, 8
; ENC_INC_DEC: INC or DEC, the reg field in AL: one operand encoded by ENC_INC_DEC_BODY.
ENC_INC_DEC:	mov	byte ptr ds:[ENCODER_CODE], al
	call	EMIT_PENDING_PROLOG
	jne	INS_POP_SKIP
	call	NEED_OPERAND
	mov	cl, byte ptr ds:[ENCODER_CODE]
	call	ENC_INC_DEC_BODY
	jmp	END_OF_STATEMENT

; INS_PUSH: the PUSH instruction.
INS_PUSH:	call	EMIT_PENDING_PROLOG
	jne	INS_POP_SKIP
	call	NEED_OPERAND
@@1:	call	ENC_PUSH
	call	PARSE_OPERAND
	je	@@1
	jmp	END_OF_STATEMENT

; INS_POP: the POP instruction.
INS_POP:	call	EMIT_PENDING_PROLOG
	jne	INS_POP_SKIP
	call	NEED_OPERAND
@@1:	call	ENC_POP
	call	PARSE_OPERAND
	je	@@1
	jmp	END_OF_STATEMENT
; INS_POP_SKIP: SKIP_REST_OF_LINE when EMIT_PENDING_PROLOG stops assembly: a jump island for the
; instructions near it.
INS_POP_SKIP:	jmp	SKIP_REST_OF_LINE

; INS_AAD: the AAD instruction.
INS_AAD:	mov	al, 0D5h
	jmp	short ENC_ASCII_ADJUST

; INS_AAM: the AAM instruction.
INS_AAM:	mov	al, 0D4h

; ENC_ASCII_ADJUST: the encoder of the ASCII adjusts with a base: AAD and AAM.
ENC_ASCII_ADJUST:	mov	byte ptr ds:[ENCODER_CODE], al
	call	EMIT_PENDING_PROLOG
	jne	INS_POP_SKIP
	call	PARSE_OPERAND
	mov	cl, byte ptr ds:[ENCODER_CODE]
	jne	@@1
	call	ENC_ASCII_ADJUST_BODY
	jmp	END_OF_STATEMENT
@@1:	mov	ch, 0Ah
	call	EMIT_OPCODES_CL_CH
	jmp	END_OF_STATEMENT

; INS_IN: the IN instruction.
INS_IN:	call	EMIT_PENDING_PROLOG
	jne	INS_POP_SKIP
	call	PARSE_TWO_OPERANDS
	mov	cl, 0E4h
	call	ENC_IN_OUT
	jmp	END_OF_STATEMENT

; INS_OUT: the OUT instruction.
INS_OUT:	call	EMIT_PENDING_PROLOG
	jne	INS_POP_SKIP
	call	PARSE_TWO_OPERANDS
	push	es
	push	bp
	mov	es, ax
	mov	bp, di
	pop	di
	pop	ax
	mov	cl, 0E6h
	call	ENC_IN_OUT
	jmp	END_OF_STATEMENT

; INS_LEA: the LEA instruction.
INS_LEA:	call	EMIT_PENDING_PROLOG
	jne	INS_IMUL_SKIP
	call	PARSE_TWO_OPERANDS
	call	ENC_LEA
	jmp	END_OF_STATEMENT

; INS_LDS: the LDS instruction.
INS_LDS:	mov	al, 0C5h
	jmp	short ENC_LOAD_FAR

; INS_LES: the LES instruction.
INS_LES:	mov	al, 0C4h
; ENC_LOAD_FAR: LDS or LES, its opcode in AL: register and memory operands encoded by
; ENC_LOAD_FAR_BODY.
ENC_LOAD_FAR:	mov	byte ptr ds:[ENCODER_CODE], al
	call	EMIT_PENDING_PROLOG
	jne	INS_IMUL_SKIP
	call	PARSE_TWO_OPERANDS
	mov	cl, byte ptr ds:[ENCODER_CODE]
	call	ENC_LOAD_FAR_BODY
	jmp	END_OF_STATEMENT

; INS_IMUL: the IMUL instruction.
INS_IMUL:	call	EMIT_PENDING_PROLOG
	jne	INS_IMUL_SKIP
	call	NEED_OPERAND
	test	word ptr ds:[MODE_FLAGS], MODEF_P186
	je	@@2
	call	NEXT_TOKEN
	jne	@@2
	cmp	ax, word ptr ds:[KW_COMMA]
	jne	@@2
	add	si, 2
	push	es
	push	bp
	call	NEED_OPERAND
	call	NEXT_TOKEN
	pop	bx
	pop	dx
	jne	@@1
	cmp	ax, word ptr ds:[KW_COMMA]
	jne	@@1
	add	si, 2
	push	dx
	push	bx
	push	es
	push	bp
	call	NEED_OPERAND
	pop	di
	pop	ax
	pop	bx
	pop	dx
	call	INS_IMUL_3_OPERANDS
	jmp	END_OF_STATEMENT
@@1:	mov	ax, dx
	mov	di, bx
	call	INS_IMUL_2_OPERANDS
	jmp	END_OF_STATEMENT
@@2:	mov	cl, 28h
	call	ENC_ONE_OPERAND_BODY
	jmp	END_OF_STATEMENT
; INS_IMUL_SKIP: SKIP_REST_OF_LINE when EMIT_PENDING_PROLOG stops assembly: a jump island for the
; instructions near it.
INS_IMUL_SKIP:	jmp	SKIP_REST_OF_LINE

; INS_DIV: the DIV instruction.
INS_DIV:	mov	al, 30h
	jmp	short ENC_ONE_OPERAND

; INS_MUL: the MUL instruction.
INS_MUL:	mov	al, 20h
	jmp	short ENC_ONE_OPERAND

; INS_IDIV: the IDIV instruction.
INS_IDIV:	mov	al, 38h
	jmp	short ENC_ONE_OPERAND

; INS_NEG: the NEG instruction.
INS_NEG:	mov	al, 18h
	jmp	short ENC_ONE_OPERAND

; INS_NOT: the NOT instruction.
INS_NOT:	mov	al, 10h

; ENC_ONE_OPERAND: the encoder of the one-operand arithmetic: DIV, IDIV, MUL, NEG and NOT.
ENC_ONE_OPERAND:	mov	byte ptr ds:[ENCODER_CODE], al
	call	EMIT_PENDING_PROLOG
	jne	INS_IMUL_SKIP
	call	NEED_OPERAND
	mov	cl, byte ptr ds:[ENCODER_CODE]
	call	ENC_ONE_OPERAND_BODY
	jmp	END_OF_STATEMENT

; INS_ROL: the ROL instruction.
INS_ROL:	mov	al, 0
	jmp	short ENC_SHIFT_ROTATE

; INS_ROR: the ROR instruction.
INS_ROR:	mov	al, 8
	jmp	short ENC_SHIFT_ROTATE

; INS_SAL: the SAL and SHL instructions.
INS_SAL:	mov	al, 20h
	jmp	short ENC_SHIFT_ROTATE

; INS_SAR: the SAR instruction.
INS_SAR:	mov	al, 38h
	jmp	short ENC_SHIFT_ROTATE

; INS_SHR: the SHR instruction.
INS_SHR:	mov	al, 28h
	jmp	short ENC_SHIFT_ROTATE

; INS_RCL: the RCL instruction.
INS_RCL:	mov	al, 10h
	jmp	short ENC_SHIFT_ROTATE

; INS_RCR: the RCR instruction.
INS_RCR:	mov	al, 18h

; ENC_SHIFT_ROTATE: the encoder of the shifts and rotates: RCL, RCR, ROL, ROR, SAL, SAR and
; SHR.
ENC_SHIFT_ROTATE:	mov	byte ptr ds:[ENCODER_CODE], al
	call	EMIT_PENDING_PROLOG
	jne	INS_IMUL_SKIP
	call	PARSE_TWO_OPERANDS
	mov	cl, byte ptr ds:[ENCODER_CODE]
	call	ENC_SHIFT_ROTATE_BODY
	jmp	END_OF_STATEMENT

; INS_STOS: the STOS instruction.
INS_STOS:	mov	cl, 0AAh
	jmp	short ENC_STRING_STORE_SCAN

; INS_SCAS: the SCAS instruction.
INS_SCAS:	mov	cl, 0AEh

; ENC_STRING_STORE_SCAN: the encoder of the string stores and scans with an operand: SCAS and
; STOS.
ENC_STRING_STORE_SCAN:	call	DEFAULT_SEG_ES
	call	ENC_STRING_LOAD
	jmp	DEFAULT_SEG_DS

; INS_LODS: the LODS instruction.
INS_LODS:	mov	cl, 0ACh

; ENC_STRING_LOAD: the encoder of the string instructions with an operand: LODS, and SCAS and STOS
; through ENC_STRING_STORE_SCAN (which makes ES the default segment around it).
ENC_STRING_LOAD:	mov	byte ptr ds:[ENCODER_CODE], cl
	call	EMIT_PENDING_PROLOG
	jne	INS_IMUL_SKIP
	call	NEED_OPERAND
	mov	cl, byte ptr ds:[ENCODER_CODE]
	call	ENC_STRING_LOAD_BODY
	jmp	END_OF_STATEMENT

; INS_XLAT: the XLAT instruction.
INS_XLAT:	call	EMIT_PENDING_PROLOG
	jne	INS_CMPS_SKIP
	call	PARSE_OPERAND
	je	@@1
	mov	cl, 0D7h
	call	EMIT_OPCODE_CL
	jmp	END_OF_STATEMENT
@@1:	call	ENC_XLAT_OPERAND
	jmp	END_OF_STATEMENT

; INS_MOVS: the MOVS instruction.
INS_MOVS:	call	EMIT_PENDING_PROLOG
	jne	INS_CMPS_SKIP
	call	DEFAULT_SEG_ES
	call	PARSE_OPERAND
	call	DEFAULT_SEG_DS
	call	PARSE_SECOND_OPERAND
	mov	cl, 0A4h
	call	ENC_MOVS
	jmp	END_OF_STATEMENT

; INS_CMPS: the CMPS instruction.
INS_CMPS:	call	EMIT_PENDING_PROLOG
	jne	INS_CMPS_SKIP
	call	PARSE_OPERAND
	call	DEFAULT_SEG_ES
	call	PARSE_SECOND_OPERAND
	push	ax
	push	di
	call	DEFAULT_SEG_DS
	mov	ax, es
	mov	di, bp
	pop	bp
	pop	es
	mov	cl, 0A6h
	call	ENC_MOVS
	jmp	END_OF_STATEMENT
; INS_CMPS_SKIP: SKIP_REST_OF_LINE when EMIT_PENDING_PROLOG stops assembly: a jump island for the
; string instructions.
INS_CMPS_SKIP:	jmp	SKIP_REST_OF_LINE

; INS_AAA: the AAA instruction.
INS_AAA:	mov	al, 37h
	jmp	short ENC_NO_OPERANDS

; INS_AAS: the AAS instruction.
INS_AAS:	mov	al, 3Fh
	jmp	short ENC_NO_OPERANDS

; INS_CLC: the CLC instruction.
INS_CLC:	mov	al, 0F8h
	jmp	short ENC_NO_OPERANDS

; INS_CLD: the CLD instruction.
INS_CLD:	mov	al, 0FCh
	jmp	short ENC_NO_OPERANDS

; INS_CLI: the CLI instruction.
INS_CLI:	mov	al, 0FAh
	jmp	short ENC_NO_OPERANDS

; INS_CMC: the CMC instruction.
INS_CMC:	mov	al, 0F5h
	jmp	short ENC_NO_OPERANDS

; INS_CMPSB: the CMPSB instruction.
INS_CMPSB:	mov	al, 0A6h
	jmp	short ENC_NO_OPERANDS

; INS_DAA: the DAA instruction.
INS_DAA:	mov	al, 27h
	jmp	short ENC_NO_OPERANDS

; INS_DAS: the DAS instruction.
INS_DAS:	mov	al, 2Fh
	jmp	short ENC_NO_OPERANDS

; INS_HLT: the HLT instruction.
INS_HLT:	mov	al, 0F4h
	jmp	short ENC_NO_OPERANDS

; INS_INTO: the INTO instruction.
INS_INTO:	mov	al, 0CEh
	jmp	short ENC_NO_OPERANDS

; INS_LAHF: the LAHF instruction.
INS_LAHF:	mov	al, 9Fh
	jmp	short ENC_NO_OPERANDS

; INS_LODSB: the LODSB instruction.
INS_LODSB:	mov	al, 0ACh
	jmp	short ENC_NO_OPERANDS

; INS_MOVSB: the MOVSB instruction.
INS_MOVSB:	mov	al, 0A4h
	jmp	short ENC_NO_OPERANDS

; INS_SAHF: the SAHF instruction.
INS_SAHF:	mov	al, 9Eh
	jmp	short ENC_NO_OPERANDS

; INS_SCASB: the SCASB instruction.
INS_SCASB:	mov	al, 0AEh
	jmp	short ENC_NO_OPERANDS

; INS_STC: the STC instruction.
INS_STC:	mov	al, 0F9h
	jmp	short ENC_NO_OPERANDS

; INS_STD: the STD instruction.
INS_STD:	mov	al, 0FDh
	jmp	short ENC_NO_OPERANDS

; INS_STI: the STI instruction.
INS_STI:	mov	al, 0FBh
	jmp	short ENC_NO_OPERANDS

; INS_STOSB: the STOSB instruction.
INS_STOSB:	mov	al, 0AAh
	jmp	short ENC_NO_OPERANDS

; INS_WAIT: the WAIT instruction.
INS_WAIT:	mov	al, 9Bh
	jmp	short ENC_NO_OPERANDS

; INS_XLATB: the XLATB instruction.
INS_XLATB:	test	word ptr ds:[MODE_FLAGS], MODEF_IDEAL
	je	@@1
	mov	al, 0D7h
	jmp	short ENC_NO_OPERANDS
@@1:	jmp	INS_XLAT

; INS_NOP: the NOP instruction.
INS_NOP:	mov	al, 90h

; ENC_NO_OPERANDS: the encoder of the instructions without operands: AAA, AAS, CLC, CLD, CLI,
; CMC, CMPSB, DAA, DAS, HLT, INTO, LAHF, LODSB, MOVSB, NOP, SAHF, SCASB, STC, STD, STI, STOSB,
; WAIT and XLATB.
ENC_NO_OPERANDS:	mov	byte ptr ds:[ENCODER_CODE], al
	call	EMIT_PENDING_PROLOG
	jne	INS_CMPS_SKIP
	mov	cl, byte ptr ds:[ENCODER_CODE]
	call	EMIT_OPCODE_CL
	jmp	END_OF_STATEMENT

; INS_CBW: the CBW instruction.
INS_CBW:	mov	al, 98h
	jmp	short ENC_NO_OPERANDS_W

; INS_CMPSW: the CMPSW instruction.
INS_CMPSW:	mov	al, 0A7h
	jmp	short ENC_NO_OPERANDS_W

; INS_CWD: the CWD instruction.
INS_CWD:	mov	al, 99h
	jmp	short ENC_NO_OPERANDS_W

; INS_LODSW: the LODSW instruction.
INS_LODSW:	mov	al, 0ADh
	jmp	short ENC_NO_OPERANDS_W

; INS_MOVSW: the MOVSW instruction.
INS_MOVSW:	mov	al, 0A5h
	jmp	short ENC_NO_OPERANDS_W

; INS_POPF: the POPF instruction.
INS_POPF:	mov	al, 9Dh
	jmp	short ENC_NO_OPERANDS_W

; INS_PUSHF: the PUSHF instruction.
INS_PUSHF:	mov	al, 9Ch
	jmp	short ENC_NO_OPERANDS_W

; INS_IRET: the IRET instruction.
INS_IRET:	mov	al, 0CFh
	jmp	short ENC_NO_OPERANDS_W

; INS_SCASW: the SCASW instruction.
INS_SCASW:	mov	al, 0AFh
	jmp	short ENC_NO_OPERANDS_W

; INS_LEAVEW: the LEAVEW instruction.
INS_LEAVEW:	mov	al, 0C9h
	jmp	short ENC_NO_OPERANDS_W

; INS_STOSW: the STOSW instruction.
INS_STOSW:	mov	al, 0ABh

; ENC_NO_OPERANDS_W: the encoder of the 16-bit instructions without operands: CBW, CMPSW, CWD,
; IRET, LEAVEW, LODSW, MOVSW, POPF, PUSHF, SCASW and STOSW.
ENC_NO_OPERANDS_W:	mov	byte ptr ds:[ENCODER_CODE], al
	call	EMIT_PENDING_PROLOG
	jne	@@1
	mov	cl, byte ptr ds:[ENCODER_CODE]
	call	ENC_NO_OPERANDS_W_BODY
	jmp	END_OF_STATEMENT
@@1:	jmp	SKIP_REST_OF_LINE

; INS_LOCK: the LOCK instruction.
INS_LOCK:	mov	al, 0F0h
	jmp	short ENC_PREFIX

; INS_REP: the REP, REPE and REPZ instructions.
INS_REP:	mov	al, 0F3h
	jmp	short ENC_PREFIX

; INS_REPNE: the REPNE and REPNZ instructions.
INS_REPNE:	mov	al, 0F2h

; ENC_PREFIX: the encoder of the prefixes: LOCK, REP and REPNE (AL the prefix byte); after the
; byte PREFIX_EMITTED is set and the rest of the line is dispatched as a statement of its own
; (STATEMENT_DISPATCHER).
ENC_PREFIX:	mov	byte ptr ds:[ENCODER_CODE], al
	call	EMIT_PENDING_PROLOG
	jne	@@1
	mov	cl, byte ptr ds:[ENCODER_CODE]
	call	ENC_PREFIX_BODY
	mov	byte ptr ds:[PREFIX_EMITTED], 0FFh
@@1:	jmp	word ptr ds:[STATEMENT_DISPATCHER]

; INS_SEGCS: the SEGCS instruction.
INS_SEGCS:	mov	al, 2Eh
	jmp	short ENC_SEGMENT_PREFIX

; INS_SEGDS: the SEGDS instruction.
INS_SEGDS:	mov	al, 3Eh
	jmp	short ENC_SEGMENT_PREFIX

; INS_SEGSS: the SEGSS instruction.
INS_SEGSS:	mov	al, 36h
	jmp	short ENC_SEGMENT_PREFIX

; INS_SEGES: the SEGES instruction.
INS_SEGES:	mov	al, 26h
	jmp	short ENC_SEGMENT_PREFIX

; INS_SEGFS: the SEGFS instruction.
INS_SEGFS:	mov	al, 64h
	jmp	short ENC_SEGMENT_PREFIX

; INS_SEGGS: the SEGGS instruction.
INS_SEGGS:	mov	al, 65h

; ENC_SEGMENT_PREFIX: the encoder of the segment-override prefixes: SEGCS, SEGDS, SEGES, SEGFS,
; SEGGS and SEGSS; the rest of the line is then dispatched as a statement of its own.
ENC_SEGMENT_PREFIX:	mov	byte ptr ds:[ENCODER_CODE], al
	call	EMIT_PENDING_PROLOG
	jne	@@1
	mov	cl, byte ptr ds:[ENCODER_CODE]
	call	ENC_SEGMENT_PREFIX_BODY
	mov	byte ptr ds:[PREFIX_EMITTED], 0FFh
@@1:	jmp	word ptr ds:[STATEMENT_DISPATCHER]

; INS_RET: the RET instruction: near or far by the current procedure (RSF_FAR_PROC).
; With an operand RET_OPERAND emits the pop-count form (C2h/CAh); without one, inside a procedure
; (RSF_IN_PROC) with a language (PROCF_LANGUAGE_GIVEN) the procedure's exit code
; (EMIT_EPILOG), otherwise C3h/CBh.
INS_RET:	call	EMIT_PENDING_PROLOG
	jne	INS_RET_SKIP
	call	PARSE_OPERAND
	jne	@@3
	test	byte ptr ds:[RADIX_AND_STACK_FLAGS], RSF_FAR_PROC
	jne	@@1
	mov	cl, 0C2h
	jmp	short @@2
@@1:	mov	cl, 0CAh
@@2:	call	RET_OPERAND
	jmp	END_OF_STATEMENT
@@3:	test	byte ptr ds:[RADIX_AND_STACK_FLAGS], RSF_IN_PROC
	je	@@4
	test	byte ptr ds:[PROC_LANGUAGE_FLAGS], PROCF_LANGUAGE_GIVEN
	je	@@4
	call	EMIT_EPILOG
	jmp	END_OF_STATEMENT
@@4:	test	byte ptr ds:[RADIX_AND_STACK_FLAGS], RSF_FAR_PROC
	jne	@@5
	mov	cl, 0C3h
	jmp	short @@6
@@5:	mov	cl, 0CBh
@@6:	call	EMIT_OPCODE_CL
	jmp	END_OF_STATEMENT

; INS_RET_SKIP: skip the rest of the line: a jump island placed after INS_RET.
INS_RET_SKIP:	jmp	SKIP_REST_OF_LINE

; INS_RETCODE: the RETCODE instruction: RETF when the model has far code (MODELF_FAR_CODE:
; MEDIUM, LARGE, HUGE, TCHUGE and TPASCAL), else RETN.
INS_RETCODE:	test	byte ptr ds:[MODEL_AND_LANGUAGE], MODELF_FAR_CODE
	jne	INS_RETF

; INS_RETN: the RETN instruction.
INS_RETN:	mov	al, 0C2h
	jmp	short ENC_EXPLICIT_RET

; INS_RETF: the RETF instruction.
INS_RETF:	mov	al, 0CAh

; ENC_EXPLICIT_RET: the encoder of the returns with a stated distance: RETN (AL 0C2h), RETF (AL
; 0CAh), and RETCODE through one of them. With an operand RET_OPERAND emits the pop-count form
; (C2h/CAh); without one the plain return (C3h/CBh). Unlike INS_RET it never emits the procedure's
; exit code.
ENC_EXPLICIT_RET:	mov	byte ptr ds:[ENCODER_CODE], al
	call	EMIT_PENDING_PROLOG
	jne	INS_RET_SKIP
	call	PARSE_OPERAND
	jne	@@1
	mov	cl, byte ptr ds:[ENCODER_CODE]
	call	RET_OPERAND
	jmp	END_OF_STATEMENT
@@1:	mov	cl, byte ptr ds:[ENCODER_CODE]
	or	cl, 1
	call	EMIT_OPCODE_CL
	jmp	END_OF_STATEMENT

; INS_JMP: the JMP instruction.
INS_JMP:	call	EMIT_PENDING_PROLOG
	jne	INS_RET_SKIP
	call	NEED_OPERAND
	call	ENC_JMP
	jmp	END_OF_STATEMENT

; INS_JA: the JA and JNBE instructions.
INS_JA:	mov	al, 77h
	jmp	short ENC_JCC

; INS_JBE: the JBE and JNA instructions.
INS_JBE:	mov	al, 76h
	jmp	short ENC_JCC

; INS_JB: the JB, JNAE and JC instructions.
INS_JB:	mov	al, 72h
	jmp	short ENC_JCC

; INS_JAE: the JAE, JNB and JNC instructions.
INS_JAE:	mov	al, 73h
	jmp	short ENC_JCC

; INS_JE: the JE and JZ instructions.
INS_JE:	mov	al, 74h
	jmp	short ENC_JCC

; INS_JNE: the JNE and JNZ instructions.
INS_JNE:	mov	al, 75h
	jmp	short ENC_JCC

; INS_JG: the JG and JNLE instructions.
INS_JG:	mov	al, 7Fh
	jmp	short ENC_JCC

; INS_JLE: the JLE and JNG instructions.
INS_JLE:	mov	al, 7Eh
	jmp	short ENC_JCC

; INS_JL: the JL and JNGE instructions.
INS_JL:	mov	al, 7Ch
	jmp	short ENC_JCC

; INS_JGE: the JGE and JNL instructions.
INS_JGE:	mov	al, 7Dh
	jmp	short ENC_JCC

; INS_JO: the JO instruction.
INS_JO:	mov	al, 70h
	jmp	short ENC_JCC

; INS_JNO: the JNO instruction.
INS_JNO:	mov	al, 71h
	jmp	short ENC_JCC

; INS_JS: the JS instruction.
INS_JS:	mov	al, 78h
	jmp	short ENC_JCC

; INS_JNS: the JNS instruction.
INS_JNS:	mov	al, 79h
	jmp	short ENC_JCC

; INS_JNP: the JNP and JPO instructions.
INS_JNP:	mov	al, 7Bh
	jmp	short ENC_JCC

; INS_JP: the JP and JPE instructions.
INS_JP:	mov	al, 7Ah
; ENC_JCC: a conditional jump, its opcode in AL: one operand encoded by ENC_JCC_BODY.
ENC_JCC:	mov	byte ptr ds:[ENCODER_CODE], al
	call	EMIT_PENDING_PROLOG
	jne	ENC_LOOP_SKIP
	call	NEED_OPERAND
	mov	cl, byte ptr ds:[ENCODER_CODE]
	call	ENC_JCC_BODY
	jmp	END_OF_STATEMENT

; INS_LOOP: the LOOP instruction.
INS_LOOP:	mov	al, 0E2h
	jmp	short ENC_LOOP

; INS_LOOPE: the LOOPE and LOOPZ instructions.
INS_LOOPE:	mov	al, 0E1h
	jmp	short ENC_LOOP

; INS_LOOPNE: the LOOPNE and LOOPNZ instructions.
INS_LOOPNE:	mov	al, 0E0h

; ENC_LOOP: the encoder of the loops: LOOP, LOOPE and LOOPNE.
ENC_LOOP:	mov	byte ptr ds:[ENCODER_CODE], al
	call	EMIT_PENDING_PROLOG
	jne	ENC_LOOP_SKIP
	call	NEED_OPERAND
	mov	cl, byte ptr ds:[ENCODER_CODE]
	call	ENC_LOOP_BODY
	jmp	END_OF_STATEMENT
; ENC_LOOP_SKIP: SKIP_REST_OF_LINE when EMIT_PENDING_PROLOG stops assembly: a jump island for the
; jumps, loops and MOV.
ENC_LOOP_SKIP:	jmp	SKIP_REST_OF_LINE

; INS_JCXZ: the JCXZ instruction.
INS_JCXZ:	mov	al, 0E3h
	jmp	short ENC_LOOP_16

; INS_LOOPW: the LOOPW instruction.
INS_LOOPW:	mov	al, 0E2h
	jmp	short ENC_LOOP_16

; INS_LOOPWE: the LOOPWE and LOOPWZ instructions.
INS_LOOPWE:	mov	al, 0E1h
	jmp	short ENC_LOOP_16

; INS_LOOPWNE: the LOOPWNE and LOOPWNZ instructions.
INS_LOOPWNE:	mov	al, 0E0h
; ENC_LOOP_16: a 16-bit-address LOOPW-family or JCXZ instruction, its opcode in AL: one operand
; encoded by ENC_LOOP_16_BODY.
ENC_LOOP_16:	mov	byte ptr ds:[ENCODER_CODE], al
	call	EMIT_PENDING_PROLOG
	jne	ENC_LOOP_SKIP
	call	NEED_OPERAND
	mov	cl, byte ptr ds:[ENCODER_CODE]
	call	ENC_LOOP_16_BODY
	jmp	END_OF_STATEMENT

; INS_MOV: the MOV instruction.
INS_MOV:	call	EMIT_PENDING_PROLOG
	jne	ENC_LOOP_SKIP
	call	PARSE_TWO_OPERANDS
	call	ENC_MOV
	jmp	END_OF_STATEMENT
SEG1	ends

	end
