	.286p
	locals
C0DA40	group	Y0DA40
C0DA70	group	Y0DA70
C0DAE0	group	Y0DAE0
C0DB10	group	Y0DB10
C0DB80	group	Y0DB80
C0DBB0	group	Y0DBB0
C0DBF0	group	Y0DBF0
C0DC80	group	Y0DC80
C0DCC0	group	Y0DCC0
C0DD00	group	Y0DD00
C0DD70	group	Y0DD70
C0DDA0	group	Y0DDA0

Y0DA40	segment byte public 'CODE'
	assume	cs:C0DA40
	db	3Eh, 2, 0	;@0DA41
RESTORE_RESERVED_REGISTERS:	int	3Fh	;@0DA44
	dw	253h	;@0DA46
	db	0
BLOCK_FREE_REGISTERS:	int	3Fh	;@0DA49
	dw	28Ah	;@0DA4B
	db	0
IS_LONG_MEM_PAIR:	int	3Fh	;@0DA4E
	dw	3BEh	;@0DA50
	db	0
REGISTER_HINT_CODE:	int	3Fh	;@0DA53
	dw	2B7h	;@0DA55
	db	0
MAP_SEGMENTS_MARK_OPERANDS:	int	3Fh	;@0DA58
	dw	418h	;@0DA5A
	db	0
FREE_REGISTER_MASK:	int	3Fh	;@0DA5D
	dw	267h	;@0DA5F
	db	0
OP3_REGISTER_HINT:	int	3Fh	;@0DA62
	dw	2D3h	;@0DA64
	db	0
IS_OP_97_98_OR_LONG_PAIR:	int	3Fh	;@0DA67
	dw	330h	;@0DA69
	db	0
ALL_REGISTERS_MASK:	int	3Fh	;@0DA6C
	db	0A7h, 2	;@0DA6E
Y0DA40	ends

Y0DA70	segment byte public 'CODE'
	assume	cs:C0DA70
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0CDh, 3Fh, 0, 0	;@0DA70
	db	50h, 31h, 5, 0, 34h, 5, 0Ah, 0, 3, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0
ASSIGN_REGISTER_VARIABLES:	int	3Fh	;@0DAA0
	dw	0	;@0DAA2
	db	0
RELEASE_VARIABLE_TABLE:	int	3Fh	;@0DAA5
	dw	4FAh	;@0DAA7
	db	0
FIND_OR_ADD_VARIABLE:	int	3Fh	;@0DAAA
	dw	3D5h	;@0DAAC
	db	0
	db	0, 0CDh, 3Fh, 0, 0, 90h, 36h, 5, 0, 29h, 16h, 34h, 0, 4, 0, 0	;@0DAAF
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0CDh, 3Fh, 90h
	db	0Dh, 0
GET_ASSIGNED_REGISTER:	int	3Fh	;@0DAD5
	dw	928h	;@0DAD7
	db	0
HIGH_BIT_INDEX:	int	3Fh	;@0DADA
	dw	1596h	;@0DADC
	db	0
	int	3Fh	;@0DADF
Y0DA70	ends

Y0DAE0	segment byte public 'CODE'
	assume	cs:C0DAE0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0CDh, 3Fh, 0, 0, 0F0h	;@0DAE1
	db	4Ch, 5, 0, 0Ah, 0Ah, 6Ch, 0, 14h, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0
Y0DAE0	ends

Y0DB10	segment byte public 'CODE'
	assume	cs:C0DB10
EMIT_SAVED_REG_PUSHES:	int	3Fh	;@0DB10
	dw	990h	;@0DB12
	db	0
RELEASE_POOLED_NODE:	int	3Fh	;@0DB15
	dw	670h	;@0DB17
	db	0
POP_EVAL_STACK_OPERANDS:	int	3Fh	;@0DB1A
	dw	844h	;@0DB1C
	db	0
RESOLVE_STACK_BALANCE:	int	3Fh	;@0DB1F
	dw	4E7h	;@0DB21
	db	0
SPILL_EVAL_STACK_TO_TEMPS:	int	3Fh	;@0DB24
	dw	6F4h	;@0DB26
	db	0
EMIT_SAVED_REG_POPS:	int	3Fh	;@0DB29
	dw	9B2h	;@0DB2B
	db	0
REMAP_JUMP_KIND:	int	3Fh	;@0DB2E
	dw	97Dh	;@0DB30
	db	0
PUSH_EVAL_STACK:	int	3Fh	;@0DB33
	dw	8D5h	;@0DB35
	db	0
GEN_FLOAT_POSTINC_DEC:	int	3Fh	;@0DB38
	dw	25Ch	;@0DB3A
	db	0
PUSH_FLOAT_ARGUMENT:	int	3Fh	;@0DB3D
	dw	1D2h	;@0DB3F
	db	0
FPU_STORE_NODE_6C:	int	3Fh	;@0DB42
	dw	199h	;@0DB44
	db	0
EMIT_FPU_OP_ON_OPERAND:	int	3Fh	;@0DB47
	dw	8FBh	;@0DB49
	db	0
SWAP_OPERAND_OPCODE:	int	3Fh	;@0DB4C
	dw	38h	;@0DB4E
	db	0
RESET_TEMP_POOL:	int	3Fh	;@0DB51
	dw	61Ch	;@0DB53
	db	0
EMIT_FLOAT_CONSTANT:	int	3Fh	;@0DB56
	dw	34Ah	;@0DB58
	db	0
GEN_FPU_BINARY_OP:	int	3Fh	;@0DB5B
	dw	7Ch	;@0DB5D
	db	0
FPU_STACK_OPERAND_OR_ZERO:	int	3Fh	;@0DB60
	dw	763h	;@0DB62
	db	0
ACQUIRE_POOLED_NODE:	int	3Fh	;@0DB65
	dw	633h	;@0DB67
	db	0
GEN_FPU_COMPARE:	int	3Fh	;@0DB6A
	dw	0D4h	;@0DB6C
	db	0
FLOAT_TEMP_NODE:	int	3Fh	;@0DB6F
	dw	68Fh	;@0DB71
	db	0
	db	0Ch dup (0)	;@0DB74
Y0DB10	ends

Y0DB80	segment byte public 'CODE'
	assume	cs:C0DB80
	db	0CDh, 3Fh, 0, 0, 70h, 57h, 5, 0, 0B5h, 11h, 10h, 1, 6, 0, 0, 0	;@0DB80
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
EMIT_PROLOGUE:	int	3Fh	;@0DBA0
	dw	5E7h	;@0DBA2
	db	0
EMIT_EPILOGUE:	int	3Fh	;@0DBA5
	dw	0A16h	;@0DBA7
	db	0
ASSIGN_PARAM_OFFSETS:	int	3Fh	;@0DBAA
	dw	0F0Fh	;@0DBAC
	db	0
ASSIGN_LOCAL_OFFSETS:	int	3Fh	;@0DBAF
Y0DB80	ends

Y0DBB0	segment byte public 'CODE'
	assume	cs:C0DBB0
	db	63h, 0Dh, 0	;@0DBB1
CLEAR_VARIABLE_TABLE:	int	3Fh	;@0DBB4
	dw	0D4Dh	;@0DBB6
	db	0
COMPUTE_PARAMS_SIZE:	int	3Fh	;@0DBB9
	dw	0EA2h	;@0DBBB
	db	0
	db	0, 0, 0CDh, 3Fh, 0, 0, 40h, 6Ah, 5, 0, 79h, 1, 6, 0, 4, 0, 0, 0	;@0DBBE
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
FIND_NODE_BY_SERIAL:	int	3Fh	;@0DBE0
	dw	14Bh	;@0DBE2
	db	0
CLONE_NODE_KEEP_SERIAL:	int	3Fh	;@0DBE5
	dw	57h	;@0DBE7
	db	0
CLONE_NODE_NEW_SERIAL:	int	3Fh	;@0DBEA
	dw	0C5h	;@0DBEC
	db	0
	int	3Fh	;@0DBEF
Y0DBB0	ends

Y0DBF0	segment byte public 'CODE'
	assume	cs:C0DBF0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0CDh, 3Fh, 0, 0, 0D0h	;@0DBF1
	db	6Bh, 5, 0, 0F3h, 9, 10h, 0, 0Dh, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0
EMIT_INSN_STACK_REG:	int	3Fh	;@0DC20
	dw	19h	;@0DC22
	db	0
EMIT_INSN_NO_OPERANDS:	int	3Fh	;@0DC25
	dw	0	;@0DC27
	db	0
EMIT_INSN_NODE:	int	3Fh	;@0DC2A
	dw	0C2h	;@0DC2C
	db	0
EMIT_INSN_REG:	int	3Fh	;@0DC2F
	dw	0A3h	;@0DC31
	db	0
EMIT_INSN_LOCAL:	int	3Fh	;@0DC34
	dw	1FAh	;@0DC36
	db	0
EMIT_INSN_REG_STACK:	int	3Fh	;@0DC39
	dw	5Eh	;@0DC3B
	db	0
EMIT_INSN_NODE_IMM:	int	3Fh	;@0DC3E
	dw	1D7h	;@0DC40
	db	0
EMIT_INSN_NODE_NODE:	int	3Fh	;@0DC43
	dw	1B6h	;@0DC45
	db	0
EMIT_INSN_NODE_REG:	int	3Fh	;@0DC48
	dw	193h	;@0DC4A
	db	0
EMIT_INSN_REG_IMM:	int	3Fh	;@0DC4D
	dw	16Eh	;@0DC4F
	db	0
EMIT_INSN_REG_NODE:	int	3Fh	;@0DC52
	dw	132h	;@0DC54
	db	0
EMIT_INSN_REG_REG:	int	3Fh	;@0DC57
	dw	0DFh	;@0DC59
	db	0
INVERT_JUMP_KIND:	int	3Fh	;@0DC5C
	dw	9E3h	;@0DC5E
	db	0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0CDh, 3Fh, 0, 0, 0E0h	;@0DC61
	db	75h, 5, 0, 9, 12h, 0AAh, 0, 1, 0, 0, 0
Y0DBF0	ends

Y0DC80	segment byte public 'CODE'
	assume	cs:C0DC80
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0CDh, 3Fh, 0, 0	;@0DC80
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0CDh, 3Fh, 0, 0, 0A0h, 88h
	db	5, 0, 1, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0, 0, 0, 0
Y0DC80	ends

Y0DCC0	segment byte public 'CODE'
	assume	cs:C0DCC0
	db	0CDh, 3Fh, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0CDh, 3Fh	;@0DCC0
	db	0, 0, 0B0h, 88h, 5, 0, 1, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0CDh, 3Fh, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 0
Y0DCC0	ends

Y0DD00	segment byte public 'CODE'
	assume	cs:C0DD00
	db	0CDh, 3Fh, 0, 0, 0C0h, 88h, 5, 0, 6Dh, 1Eh, 58h, 1, 7, 0, 0, 0	;@0DD00
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
TRY_PCH_LOAD:	int	3Fh	;@0DD20
	dw	1DBAh	;@0DD22
	db	0
SAVE_WARNING_SWITCH:	int	3Fh	;@0DD25
	dw	18EDh	;@0DD27
	db	0
ADD_PCH_DEPENDENCY:	int	3Fh	;@0DD2A
	dw	0	;@0DD2C
	db	0
CONTEXT_DIAGNOSTIC:	int	3Fh	;@0DD2F
	dw	192Bh	;@0DD31
	db	0
SAVE_OPTION_STRING:	int	3Fh	;@0DD34
	dw	1935h	;@0DD36
	db	0
REPLAY_PREAMBLE:	int	3Fh	;@0DD39
	dw	1A23h	;@0DD3B
	db	0
INIT_PCH_STATE:	int	3Fh	;@0DD3E
	dw	1CFAh	;@0DD40
	db	0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0CDh, 3Fh, 0, 0, 90h, 0A8h	;@0DD43
	db	5, 0, 0BEh, 0Bh, 0BCh, 0, 0Ah, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 0, 0, 0
Y0DD00	ends

Y0DD70	segment byte public 'CODE'
	assume	cs:C0DD70
REWRITE_FOR_REFERENCE_BIND:	int	3Fh	;@0DD70
	dw	0A90h	;@0DD72
	db	0
CONVERT_DERIVED_TO_BASE:	int	3Fh	;@0DD75
	dw	35Dh	;@0DD77
	db	0
GET_BASE_OFFSET:	int	3Fh	;@0DD7A
	dw	81Eh	;@0DD7C
	db	0
CONVERT_BASE_TO_DERIVED:	int	3Fh	;@0DD7F
	dw	4A1h	;@0DD81
	db	0
CONSTRUCT_TEMP_OBJECT:	int	3Fh	;@0DD84
	dw	8C0h	;@0DD86
	db	0
MAKE_REFERENCE:	int	3Fh	;@0DD89
	dw	68h	;@0DD8B
	db	0
ADJUST_MEMBER_FUNC_PTR_BASE:	int	3Fh	;@0DD8E
	dw	59Bh	;@0DD90
	db	0
ADJUST_NODE_BASE_OFFSET:	int	3Fh	;@0DD93
	dw	730h	;@0DD95
	db	0
DEREF_REFERENCE_EXPR:	int	3Fh	;@0DD98
	dw	0F4h	;@0DD9A
	db	0
IS_OBJECT_RVALUE:	int	3Fh	;@0DD9D
	db	8Fh	;@0DD9F
Y0DD70	ends

Y0DDA0	segment byte public 'CODE'
	assume	cs:C0DDA0
	db	9, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0CDh, 3Fh, 0, 0	;@0DDA0
	db	10h, 0B5h, 5, 0, 50h, 0Ch, 0E0h, 0, 2, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
Y0DDA0	ends
	end
