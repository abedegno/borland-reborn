/* OPCODE.H: numbers of the code generator: operations and instructions, registers, jumps, blocks. The names are those of 2.0;
   3.0 has five operations more, so most numbers have moved. */
#ifndef OPCODE_H
#define OPCODE_H

/* Operations (OPCODE), also the instructions that EMIT_... functions take: the place in OPERATIONS. _B, _W, _D, _FLT, _DBL and
   _LDBL say how large the operands are. */
enum Opcode {           /* one byte in the IDE, as enum LoopState in OPTIMIZE.H */
    OP_NOP = 0x00,
    OP_LINE = 0x01,  /* a source line begins here */
    OP_SELECT = 0x02,  /* the value of one arm of a ?: */
    OP_SEQUENCE = 0x03,  /* two ops whose value is that of the left one */
    OP_NEED_REGS = 0x05,  /* a mask of registers that must be free here */
    OP_SPILL_REGS = 0x06,  /* the same; the 8087 stack is emptied too */
    OP_REG_B = 0x07,  /* the value of a byte register */
    OP_REG_W = 0x08,  /* the value of a word register */
    OP_CONST_B = 0x09,
    OP_CONST_W = 0x0A,
    OP_CONST_D = 0x0B,
    OP_VAR_SEGMENT = 0x0C,  /* the segment of a variable */
    OP_VAR_ADDRESS = 0x0D,  /* the offset of a variable */
    OP_VARARGS = 0x0E,  /* the address behind the last named parameter */
    OP_VAR_B = 0x0F,  /* the value of a variable */
    OP_VAR_W = 0x10,
    OP_VAR_W_HIGH = 0x11,  /* the second word of a variable of four bytes */
    OP_VAR_FLT = 0x12,
    OP_VAR_DBL = 0x13,
    OP_VAR_LDBL = 0x14,
    OP_MEM_B = 0x15,  /* what a pointer points to: left the offset, right the segment */
    OP_MEM_W = 0x16,
    OP_MEM_W_2 = 0x17,
    OP_MEM_FLT = 0x18,
    OP_MEM_DBL = 0x19,
    OP_MEM_LDBL = 0x1A,
    OP_MEM_LOW = 0x1B,  /* a value of four bytes behind a pointer is two operations, the high word first. This is its first word */
    OP_MEM_HIGH = 0x1C,  /* the word 2 bytes behind the pointer. The two together can become one LES */
    OP_MEM_HIGH_DS = 0x1D,  /* the same two with the high word in DS: LDS */
    OP_MEM_LOW_DS = 0x1E,
    OP_ADD_B_CARRY = 0x1F,  /* ADD whose carry is needed: it never becomes INC */
    OP_ADD_W_CARRY = 0x20,
    OP_ADD_B = 0x21,
    OP_ADD_W = 0x22,
    OP_FADD_FLT = 0x23,
    OP_FADD_DBL = 0x24,
    OP_FADD_LDBL = 0x25,
    OP_ADC_B = 0x26,
    OP_ADC_W = 0x27,
    OP_SUB_B_CARRY = 0x28,  /* SUB whose borrow is needed: it never becomes DEC */
    OP_SUB_W_CARRY = 0x29,
    OP_SUB_B = 0x2A,
    OP_SUB_W = 0x2B,
    OP_FSUB_FLT = 0x2C,
    OP_FSUB_DBL = 0x2D,
    OP_FSUB_LDBL = 0x2E,
    OP_FSUBR_FLT = 0x2F,
    OP_FSUBR_DBL = 0x30,
    OP_FSUBR_LDBL = 0x31,
    OP_SBB_B = 0x32,
    OP_SBB_W = 0x33,
    OP_IMUL_B = 0x34,
    OP_IMUL_W = 0x35,
    OP_FMUL_FLT = 0x36,
    OP_FMUL_DBL = 0x37,
    OP_FMUL_LDBL = 0x38,
    OP_IMUL_W_CONST = 0x39,  /* IMUL of a register and a constant */
    OP_IDIV_B = 0x3A,
    OP_IDIV_W = 0x3B,
    OP_FDIV_FLT = 0x3C,
    OP_FDIV_DBL = 0x3D,
    OP_FDIV_LDBL = 0x3E,
    OP_FDIVR_FLT = 0x3F,
    OP_FDIVR_DBL = 0x40,
    OP_FDIVR_LDBL = 0x41,
    OP_DIV_B = 0x42,
    OP_DIV_W = 0x43,
    OP_MOD_B = 0x44,  /* the remainder of DIV */
    OP_MOD_W = 0x45,
    OP_IMOD_B = 0x46,  /* the remainder of IDIV */
    OP_IMOD_W = 0x47,
    OP_SHL_B = 0x48,
    OP_SHL_W = 0x49,
    OP_SHR_B = 0x4A,
    OP_SHR_W = 0x4B,
    OP_SAR_B = 0x4C,
    OP_SAR_W = 0x4D,
    OP_AND_B = 0x4E,
    OP_AND_W = 0x4F,
    OP_OR_B = 0x50,
    OP_OR_W = 0x51,
    OP_XOR_B = 0x52,
    OP_XOR_W = 0x53,
    OP_NEG_B = 0x54,
    OP_NEG_W = 0x55,
    OP_FCHS = 0x56,
    OP_NOT_B = 0x57,
    OP_NOT_W = 0x58,
    OP_RCR_W = 0x59,
    OP_RCL_W = 0x5A,
    OP_FWAIT = 0x5B,
    OP_INC_B = 0x5C,
    OP_INC_W = 0x5D,
    OP_DEC_B = 0x5E,
    OP_DEC_W = 0x5F,
    OP_FILD_W = 0x60,  /* FILD of a word */
    OP_FILD_D = 0x61,  /* FILD of a dword */
    OP_FILD_Q = 0x62,  /* FILD of eight bytes */
    OP_FISTP_W = 0x63,
    OP_FISTP_D = 0x64,
    OP_FISTP_Q = 0x65,
    OP_FIST_W = 0x66,
    OP_FIST_D = 0x67,
    OP_FIST_Q = 0x68,
    OP_FLD_FLT = 0x69,
    OP_FLD_DBL = 0x6A,
    OP_FLD_LDBL = 0x6B,
    OP_FST_FLT = 0x6C,
    OP_FST_DBL = 0x6D,
    OP_FSTP_FLT = 0x6E,
    OP_FSTP_DBL = 0x6F,
    OP_FSTP_LDBL = 0x70,
    OP_OUT_B = 0x72,
    OP_OUT_W = 0x73,
    OP_IN_B = 0x74,
    OP_IN_W = 0x75,
    OP_INT = 0x76,
    OP_PUSHF = 0x77,
    OP_POPF = 0x78,
    OP_CALL_NEAR_PTR = 0x79,  /* CALL through a near pointer */
    OP_CALL_FAR_PTR = 0x7A,  /* CALL through a far pointer */
    OP_CALL_NEAR = 0x7B,
    OP_CALL_FAR = 0x7C,
    OP_DW = 0x7D,  /* a word in the code, of __emit__ */
    OP_DB = 0x7E,  /* a byte in the code */
    OP_DW_SEGMENT = 0x7F,  /* the segment of a symbol as a word in the code */
    OP_DW_OFFSET = 0x80,  /* the offset of a symbol as a word in the code */
    OP_LEAVE = 0x82,
    OP_POP = 0x83,
    OP_CMP_B = 0x84,
    OP_CMP_W = 0x85,
    OP_FCOMP_FLT = 0x86,
    OP_FCOMP_DBL = 0x87,
    OP_FCOMP_LDBL = 0x88,
    OP_TEST_B = 0x89,
    OP_TEST_W = 0x8A,
    OP_FTST_FLT = 0x8B,
    OP_FTST_DBL = 0x8C,
    OP_FTST_LDBL = 0x8D,
    OP_FLDZ = 0x8E,
    OP_FLD1 = 0x8F,
    OP_FLD_ST = 0x90,  /* FLD ST(n) */
    OP_FFREE = 0x91,
    OP_FDECSTP = 0x92,
    OP_FSTSW = 0x93,
    OP_FPOP = 0x94,  /* FSTP ST(0): drops the top value */
    OP_FXCH = 0x95,
    OP_ENTER = 0x96,
    OP_PUSH_B = 0x97,
    OP_PUSH_W = 0x98,
    OP_LEA = 0x99,
    OP_LDS_ARG = 0x9A,  /* LDS for a helper (probably) */
    OP_LDS = 0x9B,
/* the compiler in the IDE has no LDS, and all numbers after it are 2 lower there */
#ifdef IDE
#define OP_PAST_LDS(number) ((number) - 2)
#else
#define OP_PAST_LDS(number) (number)
#endif
    OP_LES = OP_PAST_LDS(0x9C),
    OP_COPY_B = OP_PAST_LDS(0x9D),  /* a copy of the left operand in a register of its own */
    OP_COPY_W = OP_PAST_LDS(0x9E),
    OP_COPY_W_SAME = OP_PAST_LDS(0x9F),  /* the same; it may stay in the register of the operand */
    OP_XCHG = OP_PAST_LDS(0xA0),
    OP_MOV_B = OP_PAST_LDS(0xA1),  /* MOV left,right */
    OP_MOV_W = OP_PAST_LDS(0xA2),
    OP_MOV_D = OP_PAST_LDS(0xA3),
    OP_MOV_FLT = OP_PAST_LDS(0xA4),
    OP_MOV_DBL = OP_PAST_LDS(0xA5),
    OP_MOV_LDBL = OP_PAST_LDS(0xA6),
    OP_RETF = OP_PAST_LDS(0xA7),
    OP_RET = OP_PAST_LDS(0xA8),
    OP_IRET = OP_PAST_LDS(0xA9),
    OP_DW_ADDRESS = OP_PAST_LDS(0xAA),  /* a near address in the code */
    OP_DD_ADDRESS = OP_PAST_LDS(0xAB),  /* a far address in the code */
    OP_CLI = OP_PAST_LDS(0xAC),
    OP_STI = OP_PAST_LDS(0xAD),
    OP_LAHF = OP_PAST_LDS(0xAE),
    OP_SAHF = OP_PAST_LDS(0xAF),
    OP_ZERO_EXTEND = OP_PAST_LDS(0xB0),  /* a byte made a word with a high byte of 0 */
    OP_CBW = OP_PAST_LDS(0xB1),
    OP_CWD = OP_PAST_LDS(0xB2),
    OP_DROP_ARGS = OP_PAST_LDS(0xB3),  /* takes n bytes off the stack after a call */
    OP_ARGS_DROPPED = OP_PAST_LDS(0xB4),  /* the called function took n bytes off the stack */
    OP_SWITCH_JUMP = OP_PAST_LDS(0xB5),  /* JMP CS:[BX+n] */
    OP_SWITCH_TABLE = OP_PAST_LDS(0xB6),  /* MOV BX,offset of a switch table */
    OP_ON_STACK = OP_PAST_LDS(0xB8),  /* a value on the stack: 2.0's OP_STACK_SLOT */
    OP_AT_SP = OP_PAST_LDS(0xB9),  /* gives a variable its place where SP is: a temporary argument */
    OP_FPU_TOP = OP_PAST_LDS(0xBA),  /* the value that a call left on the 8087 stack */
    OP_TO_FPU_TOP = OP_PAST_LDS(0xBB),  /* a value that a helper wants on the 8087 stack */
    OP_TO_AX_DX = OP_PAST_LDS(0xBC),  /* left in AX, right in DX; and so on */
    OP_TO_BX_CX = OP_PAST_LDS(0xBD),
    OP_TO_AX = OP_PAST_LDS(0xBE),
    OP_TO_DX = OP_PAST_LDS(0xBF),
    OP_TO_CX = OP_PAST_LDS(0xC0),
    OP_TO_AL = OP_PAST_LDS(0xC1),
    OP_TO_DL = OP_PAST_LDS(0xC2),
    OP_TO_BL = OP_PAST_LDS(0xC3),
    OP_TO_CL = OP_PAST_LDS(0xC4),
    OP_TO_BX_ES = OP_PAST_LDS(0xC5),
    OP_TO_SI_ES = OP_PAST_LDS(0xC6),
    OP_TO_DI_ES = OP_PAST_LDS(0xC7),
    OP_TO_DI = OP_PAST_LDS(0xC8),
    OP_FROM_AX = OP_PAST_LDS(0xC9),  /* the value that is in AX now; and so on */
    OP_FROM_DX = OP_PAST_LDS(0xCA),
    OP_FROM_CX = OP_PAST_LDS(0xCB),
    OP_FROM_BX = OP_PAST_LDS(0xCC),
    OP_FROM_DI = OP_PAST_LDS(0xCD),
    OP_FROM_ES = OP_PAST_LDS(0xCE),
    OP_REP = OP_PAST_LDS(0xCF),
    OP_REPZ = OP_PAST_LDS(0xD0),
    OP_REPNZ = OP_PAST_LDS(0xD1),
    OP_SCASB = OP_PAST_LDS(0xD2),
    OP_MOVSB = OP_PAST_LDS(0xD3),
    OP_MOVSW = OP_PAST_LDS(0xD4),
    OP_CMPSB = OP_PAST_LDS(0xD5),
    OP_STOSB = OP_PAST_LDS(0xD6),
    OP_STOSW = OP_PAST_LDS(0xD7),
    OP_STD = OP_PAST_LDS(0xD8),
    OP_CLD = OP_PAST_LDS(0xD9),
    OP_ROL_W = OP_PAST_LDS(0xDA),
    OP_ROR_W = OP_PAST_LDS(0xDB),
    OP_FABS = OP_PAST_LDS(0xDC)
};
/* the op for operands of a size (OPS_): of a family of integer ops from its byte op, of FLD */
#define OP_OF_SIZE(byte_op,size) ((size)+((byte_op)-1))
#define OP_FLD_OF_SIZE(size)     ((size)+(OP_FLD_FLT-4))

/* flags of an op in OPERATIONS */
#define OPF_VARIABLE      0x0001L  /* the operand is a variable */
#define OPF_FPU           0x0002L  /* an 8087 op */
#define OPF_STORES_LEFT   0x0004L  /* writes its left operand */
#define OPF_NO_OPERANDS   0x0008L  /* the operand words are not ops */
#define OPF_COMMUTATIVE   0x0010L
#define OPF_NO_USE        0x0020L  /* does not count as a use of its operands */
#define OPF_NO_RESULT     0x0040L  /* leaves no value: a push, a compare */
#define OPF_RESULT_IN_LEFT 0x0100L /* leaves the result in the register of its left operand */
#define OPF_CALL          0x0400L
#define OPF_HELPER        0x1000L  /* done by a call of a run-time helper */
#define OPF_NO_CODE       0x2000L  /* makes no instruction */
#define OPF_IMMEDIATE     0x4000L  /* takes a constant as an operand */
#define OPF_SHORT_IMMEDIATE 0x8000L /* a constant from -128 to 127 takes one byte */
#define OPF_LEFT_OP       0x10000L /* its left operand is an operation */
#define OPF_RIGHT_OP      0x20000L
#define OPF_NO_VALUE      0x40000L /* its value cannot be put into a variable (probably) */

/* sizes in OPERATIONS */
#define OPS_NONE          0
#define OPS_BYTE          1
#define OPS_WORD          2
#define OPS_LONG          3
#define OPS_FLT           4
#define OPS_DBL           5
#define OPS_LDBL          6

/* classes of registers: where an operand or a result can be. CLASS_REGISTERS has the masks. The first ones are single byte registers */
#define RC_NONE           0
#define RC_AL             0x01
#define RC_AH             0x02
#define RC_DL             0x03
#define RC_DH             0x04
#define RC_BL             0x05
#define RC_BH             0x06
#define RC_CL             0x07
#define RC_CH             0x08
#define RC_AX             0x09
#define RC_WORD           0x0A
#define RC_DX             0x0B
#define RC_BYTE           0x0C
#define RC_BX             0x0D
#define RC_BX_SI_DI       0x0E  /* an address */
#define RC_CX             0x0F
#define RC_ANY            0x10  /* segment registers too */
#define RC_SI             0x11
#define RC_DI             0x12
#define RC_BP             0x13
#define RC_SP             0x14
#define RC_ES             0x15
#define RC_DS             0x16
#define RC_CS             0x17
#define RC_SS             0x18
#define RC_WORD_NOT_AX    0x19
#define RC_WORD_NOT_AX_DX 0x1A
#define RC_BYTE_NOT_AX    0x1B
#define RC_BYTE_NOT_AX_DX 0x1C
#define RC_WORD_NOT_CX    0x1D  /* what is shifted by CL */
#define RC_BYTE_NOT_CX    0x1E
#define RC_WORD_WITH_BYTES 0x1F /* AX, DX, BX, CX */
#define RC_SI_DI          0x20  /* beside BP in an address */
#define RC_SEGMENT        0x21  /* ES, DS, SS */

/* OP_FLAGS of a code op */
#define COPF_FOLDED       0x01  /* part of the instruction of the op that uses it */
#define COPF_ASSIGN       0x02  /* works on its left operand in place */
#define COPF_WRITTEN      0x04  /* the op that uses it writes to it */
#define COPF_USED         0x08  /* its value is used */
#define COPF_PAIR_FIRST   0x10  /* the next op needs its carry or the DX that it sets */
#define COPF_PAIR_SECOND  0x20  /* it needs the carry or the DX of the op before it */
#define COPF_DEAD         0x40  /* makes no code */
#define COPF_DONE         0x80  /* its instruction is written already */
#define COPF_SCRATCH      0x0100 /* FLOAT_TEMP_NODE: a variable of the code generator itself */
#define COPF_IN_TARGET    0x0200 /* LIVEVARS.C: in the target of a store whose value is a comma expression */
#define COPF_COPIED       0x0800 /* it was copied, and then changed in place */
#define COPF_KEPT         0x1000 /* an ADD or SUB of 0 is not left out (probably because its carry is used) */

/* registers of the 8086; AL is REG_AX, AH the number behind it */
enum Register {
    REG_AX    = 0,
    REG_DX    = 2,
    REG_BX    = 4,
    REG_CX    = 6,
    REG_SI    = 8,
    REG_DI    = 9,
    REG_BP    = 10,
    REG_SP    = 11,
    REG_ES    = 12,
    REG_DS    = 13,
    REG_CS    = 14,
    REG_SS    = 15,
    REG_NONE  = 0xFF
};

/* sets of registers, a bit for each number */
#define REGS_ANY          0x1355  /* AX, DX, BX, CX, SI, DI, ES */
#define REGS_CALL         0x1055  /* AX, DX, BX, CX, ES: a call may change them */
#define REGS_GENERAL      0x0055  /* AX, DX, BX, CX */
#define REGS_SI           0x0100
#define REGS_DI           0x0200
#define REGS_SI_DI        0x0300
#define REGS_CX_ES        0x1040
#define REGS_BX_CX_ES     0x1050
#define REGS_CX           0x0040
#define REGS_DX_AX        0x0005
#define REGS_HIGH_BYTES   0x00AA
#define REGS_DS           0x2000

/* jumps at the end of a flow block (Block.jump) */
#define JUMP_NONE         0x00
#define JUMP_JMP          0x01
#define JUMP_JL           0x02
#define JUMP_JG           0x03
#define JUMP_JB           0x04
#define JUMP_JA           0x05
#define JUMP_JLE          0x06
#define JUMP_JGE          0x07
#define JUMP_JBE          0x08
#define JUMP_JAE          0x09
#define JUMP_JE           0x0A
#define JUMP_JNE          0x0B
#define JUMP_JC           0x0C
#define JUMP_JNC          0x0D
#define JUMP_JO           0x0E
#define JUMP_JNO          0x0F
#define JUMP_JS           0x10
#define JUMP_JNS          0x11
#define JUMP_JP           0x12
#define JUMP_JNP          0x13
#define JUMP_LOOPZ        0x14
#define JUMP_LOOPNZ       0x15
#define JUMP_JCXZ         0x16
#define JUMP_LOOP         0x17
#define JUMP_ADDRESS      0x18  /* no jump: the address of the target as a word */
#define JUMP_SHORT        0x0100
#define JUMP_NEAR         0x0200
#define JUMP_FAR          0x0400
#define JUMP_KIND_MASK    0xF8FF  /* without the three bits for the distance */

/* kinds of an instruction operand (FIRST_OPERAND, SECOND_OPERAND) */
enum OperandKind {          /* an int; a byte in the IDE, as enum LoopState */
    OPK_NONE,
    OPK_REGISTER,
    OPK_OFFSET,             /* the offset of a symbol */
    OPK_SEGMENT,            /* the segment of a symbol */
    OPK_IMMEDIATE,
    OPK_MEMORY
};

/* kinds of a flow block (Block.kind) */
#define BLOCK_CODE        0
#define BLOCK_SCOPE_ENTRY 1
#define BLOCK_SCOPE_EXIT  2
#define BLOCK_LABEL       3
#define BLOCK_SWITCH      4
#define BLOCK_ASM         5     /* a statement of the inline assembler */
/* and of the records in SWITCH_TABLES */
#define SWITCH_VALUE_TABLE 0x1000   /* the values of the cases, then their labels */
#define SWITCH_JUMP_TABLE  0x2000   /* a label for each value from the first case to the last */

/* actions of the register history (RHIST_ACTION) */
#define HIST_PUSH         1
#define HIST_POP          2
#define HIST_MOVE         3
#define HIST_FPU_SPILL    4     /* the top of the 8087 stack goes to a temporary variable */
#define HIST_FPU_RELOAD   5
#define HIST_EXCHANGE     6

/* VAR_FLAGS of a variable */
#define VARF_IN_REGISTER  0x02
#define VARF_IN_MEMORY    0x04  /* it must stay in memory: its address is taken */
#define VARF_WANTED       0x08  /* declared register */
#define VARF_ADDRESS_TAKEN 0x10 /* a store through a pointer can change it */
#define VARF_ASSIGNED     0x20  /* given a value; a parameter always */
#define VARF_STACK_ARGUMENT 0x40 /* a temporary argument that is pushed and has no other place */
#define VARF_VOLATILE     0x80  /* probably */

/* BlockInfo.flags of a flow block */
#define BLOCKF_JUMP_TABLE 0x0002   /* the switch goes through a table of jumps */
#define BLOCKF_LONG_SWITCH 0x0004  /* the selector of the switch is a long */
#define BLOCKF_VALUES_PENDING 0x0008 /* registers keep values past its end, for the next block */
#define BLOCKF_REGS_UNKNOWN 0x0010 /* nothing is known of the registers at its beginning */
#define BLOCKF_JUMP_FIXED 0x0100
#define BLOCKF_UNSIGNED_SWITCH 0x0200
#define BLOCKF_APART      0x0400   /* never joined to the block before it */

/* SYMBOL_INDEX_HOOK of an intrinsic function (SC_INTRINSIC) */
#define INTRINSIC_INT      0
#define INTRINSIC_ABS      1
#define INTRINSIC_OUTPORTB 2
#define INTRINSIC_INPORTB  3
#define INTRINSIC_OUTPORTW 4
#define INTRINSIC_INPORTW  5
#define INTRINSIC_EMIT     6
#define INTRINSIC_MEMCHR   0x07
#define INTRINSIC_MEMCMP   0x08
#define INTRINSIC_MEMCPY   0x09
#define INTRINSIC_MEMSET   0x0A
#define INTRINSIC_STPCPY   0x0B
#define INTRINSIC_STRCAT   0x0C
#define INTRINSIC_STRCHR   0x0D
#define INTRINSIC_STRCMP   0x0E
#define INTRINSIC_STRCPY   0x0F
#define INTRINSIC_STRLEN   0x10
#define INTRINSIC_STRNCAT  0x11
#define INTRINSIC_STRNCMP  0x12
#define INTRINSIC_STRNCPY  0x13
#define INTRINSIC_STRNSET  0x14
#define INTRINSIC_STRRCHR  0x15
#define INTRINSIC_STRSET   0x16
#define INTRINSIC_ROTL     0x17
#define INTRINSIC_ROTR     0x18
#define INTRINSIC_FABS     0x19
#define INTRINSIC_ALLOCA   0x1A

#endif
