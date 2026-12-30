/* Role: numbers of the code generator: code ops and instructions, 8086 registers, jump
   kinds, kinds of instruction operands and the kinds of fixups. */
#ifndef OPCODE_H
#define OPCODE_H
#include "VERSION.H"

/* Code ops (COP_OPCODE), also the numbers of the instructions that the EMIT_INSN_
   functions take. They index OPCODE_DESCRIPTOR_TABLE and CODE_OP_INFO_TABLE, which are the
   same 19-byte entries 3 bytes apart. The size of the operands is the end of the name: _B
   byte, _W word, _D dword, _FLT float, _DBL double, _LDBL long double. */
#ifdef TC101
#define OPN(n)            ((n)-1)       /* 1.01 has one op less in front of these */
#define OP_INFO_SIZE      (19+WORD_PAD) /* an entry of the tables */
#define OP_INFO_FLAGS     (3+WORD_PAD)  /* where its flags are */
#define OP_INFO(n)        ((n)+WORD_PAD)    /* byte n of an entry in 2.0, behind the flags' place */
#else
#define OPN(n)            (n)
#define OP_INFO_SIZE      19
#define OP_INFO_FLAGS     3
#define OP_INFO(n)        (n)
#endif
#define OP_NOP            0x00
#define OP_LINE           0x01  /* a source line begins here */
#define OP_SELECT         0x02  /* the value of one arm of a ?: */
#define OP_SEQUENCE       0x03  /* two ops whose value is that of the left one */
#define OP_NEED_REGS      0x05  /* a mask of registers that must be free here */
#define OP_SPILL_REGS     0x06  /* the same; the 8087 stack is emptied too */
#define OP_REG_B          0x07  /* the value of a byte register */
#define OP_REG_W          0x08  /* the value of a word register */
#define OP_CONST_B        0x09
#define OP_CONST_W        0x0A
#define OP_CONST_D        0x0B
#define OP_VAR_SEGMENT    0x0C  /* the segment of a variable */
#define OP_VAR_ADDRESS    0x0D  /* the offset of a variable */
#define OP_VARARGS        0x0E  /* the address behind the last named parameter */
#define OP_VAR_B          0x0F  /* the value of a variable */
#define OP_VAR_W          0x10
#define OP_VAR_W_HIGH     0x11  /* the second word of a variable of four bytes */
#define OP_VAR_FLT        0x12
#define OP_VAR_DBL        0x13
#define OP_VAR_LDBL       0x14
#define OP_MEM_B          0x15  /* what a pointer points to: left the offset, right the segment */
#define OP_MEM_W          0x16
#define OP_MEM_W_2        0x17
#define OP_MEM_FLT        0x18
#define OP_MEM_DBL        0x19
#define OP_MEM_LDBL       0x1A
#define OP_MEM_W_HIGH     0x1B  /* the word 2 bytes behind the pointer */
#define OP_ADD_B_CARRY    0x1C  /* ADD whose carry is needed: it never becomes INC */
#define OP_ADD_W_CARRY    0x1D
#define OP_ADD_B          0x1E
#define OP_ADD_W          0x1F
#define OP_FADD_FLT       0x20
#define OP_FADD_DBL       0x21
#define OP_FADD_LDBL      0x22
#define OP_ADC_B          0x23
#define OP_ADC_W          0x24
#define OP_SUB_B_CARRY    0x25  /* SUB whose borrow is needed: it never becomes DEC */
#define OP_SUB_W_CARRY    0x26
#define OP_SUB_B          0x27
#define OP_SUB_W          0x28
#define OP_FSUB_FLT       0x29
#define OP_FSUB_DBL       0x2A
#define OP_FSUB_LDBL      0x2B
#define OP_FSUBR_FLT      0x2C
#define OP_FSUBR_DBL      0x2D
#define OP_FSUBR_LDBL     0x2E
#define OP_SBB_B          0x2F
#define OP_SBB_W          0x30
#define OP_IMUL_B         0x31
#define OP_IMUL_W         0x32
#define OP_FMUL_FLT       0x33
#define OP_FMUL_DBL       0x34
#define OP_FMUL_LDBL      0x35
#define OP_IDIV_B         0x36
#define OP_IDIV_W         0x37
#define OP_FDIV_FLT       0x38
#define OP_FDIV_DBL       0x39
#define OP_FDIV_LDBL      0x3A
#define OP_FDIVR_FLT      0x3B
#define OP_FDIVR_DBL      0x3C
#define OP_FDIVR_LDBL     0x3D
#define OP_DIV_B          0x3E
#define OP_DIV_W          0x3F
#define OP_MOD_B          0x40  /* the remainder of DIV */
#define OP_MOD_W          0x41
#define OP_IMOD_B         0x42  /* the remainder of IDIV */
#define OP_IMOD_W         0x43
#define OP_SHL_B          0x44
#define OP_SHL_W          0x45
#define OP_SHR_B          0x46
#define OP_SHR_W          0x47
#define OP_SAR_B          0x48
#define OP_SAR_W          0x49
#define OP_AND_B          0x4A
#define OP_AND_W          0x4B
#define OP_OR_B           0x4C
#define OP_OR_W           0x4D
#define OP_XOR_B          0x4E
#define OP_XOR_W          0x4F
#define OP_NEG_B          0x50
#define OP_NEG_W          0x51
#define OP_FCHS           0x52
#define OP_NOT_B          0x53
#define OP_NOT_W          0x54
#define OP_RCR_W          0x55
#define OP_RCL_W          0x56
#define OP_FWAIT          0x57
#define OP_INC_B          0x58
#define OP_INC_W          0x59
#define OP_DEC_B          0x5A
#define OP_DEC_W          0x5B
#define OP_FILD_W         0x5C  /* FILD of a word */
#define OP_FILD_D         0x5D  /* FILD of a dword */
#define OP_FILD_Q         0x5E  /* FILD of eight bytes */
#define OP_FISTP_W        0x5F
#define OP_FISTP_D        0x60
#define OP_FISTP_Q        0x61
#define OP_FIST_W         0x62
#define OP_FIST_D         0x63
#define OP_FIST_Q         0x64
#define OP_FLD_FLT        0x65
#define OP_FLD_DBL        0x66
#define OP_FLD_LDBL       0x67
#define OP_FST_FLT        0x68
#define OP_FST_DBL        0x69
#define OP_FSTP_FLT       0x6A
#define OP_FSTP_DBL       0x6B
#define OP_FSTP_LDBL      0x6C
#define OP_OUT_B          0x6E
#define OP_OUT_W          0x6F
#define OP_IN_B           0x70
#define OP_IN_W           0x71
#define OP_INT            0x72
#define OP_PUSHF          0x73
#define OP_POPF           0x74
#define OP_CALL_NEAR_PTR  OPN(0x75)  /* CALL through a near pointer */
#define OP_CALL_FAR_PTR   OPN(0x76)  /* CALL through a far pointer */
#define OP_CALL_NEAR      OPN(0x77)
#define OP_CALL_FAR       OPN(0x78)
#define OP_DW             OPN(0x79)  /* a word in the code, of __emit__ */
#define OP_DB             OPN(0x7A)  /* a byte in the code */
#define OP_DW_SEGMENT     OPN(0x7B)  /* the segment of a symbol as a word in the code */
#define OP_DW_OFFSET      OPN(0x7C)  /* the offset of a symbol as a word in the code */
#define OP_LEAVE          OPN(0x7E)
#define OP_POP            OPN(0x7F)
#define OP_CMP_B          OPN(0x80)
#define OP_CMP_W          OPN(0x81)
#define OP_FCOMP_FLT      OPN(0x82)
#define OP_FCOMP_DBL      OPN(0x83)
#define OP_FCOMP_LDBL     OPN(0x84)
#define OP_TEST_B         OPN(0x85)
#define OP_TEST_W         OPN(0x86)
#define OP_FTST_FLT       OPN(0x87)
#define OP_FTST_DBL       OPN(0x88)
#define OP_FTST_LDBL      OPN(0x89)
#define OP_FLDZ           OPN(0x8A)
#define OP_FLD1           OPN(0x8B)
#define OP_FLD_ST         OPN(0x8C)  /* FLD ST(n) */
#define OP_FFREE          OPN(0x8D)
#define OP_FDECSTP        OPN(0x8E)
#define OP_FSTSW          OPN(0x8F)
#define OP_FPOP           OPN(0x90)  /* FSTP ST(0): drops the top value */
#define OP_FXCH           OPN(0x91)
#define OP_ENTER          OPN(0x92)
#define OP_PUSH_B         OPN(0x93)
#define OP_PUSH_W         OPN(0x94)
#define OP_LEA            OPN(0x95)
#define OP_LES            OPN(0x96)
#define OP_COPY_B         OPN(0x97)  /* a copy of the left operand in a register of its own */
#define OP_COPY_W         OPN(0x98)
#define OP_COPY_W_SAME    OPN(0x99)  /* the same; it may stay in the register of the operand */
#define OP_XCHG           OPN(0x9A)
#define OP_MOV_B          OPN(0x9B)  /* MOV left,right */
#define OP_MOV_W          OPN(0x9C)
#define OP_MOV_D          OPN(0x9D)
#define OP_MOV_FLT        OPN(0x9E)
#define OP_MOV_DBL        OPN(0x9F)
#define OP_MOV_LDBL       OPN(0xA0)
#define OP_RETF           OPN(0xA1)
#define OP_RET            OPN(0xA2)
#define OP_IRET           OPN(0xA3)
#define OP_DW_ADDRESS     OPN(0xA4)  /* a near address in the code */
#define OP_DD_ADDRESS     OPN(0xA5)  /* a far address in the code */
#define OP_CLI            OPN(0xA6)
#define OP_STI            OPN(0xA7)
#define OP_LAHF           OPN(0xA8)
#define OP_SAHF           OPN(0xA9)
#define OP_ZERO_EXTEND    OPN(0xAA)  /* a byte made a word with a high byte of 0 */
#define OP_CBW            OPN(0xAB)
#define OP_CWD            OPN(0xAC)
#define OP_DROP_ARGS      OPN(0xAD)  /* takes n bytes off the stack after a call */
#define OP_ARGS_DROPPED   OPN(0xAE)  /* the called function took n bytes off the stack */
#define OP_SWITCH_JUMP    OPN(0xAF)  /* JMP CS:[BX+n] */
#define OP_SWITCH_TABLE   OPN(0xB0)  /* MOV BX,offset of a switch table */
#define OP_STACK_SLOT     OPN(0xB2)  /* a value on the stack */
#define OP_FPU_TOP        OPN(0xB3)  /* the value that a call left on the 8087 stack */
#define OP_TO_FPU_TOP     OPN(0xB4)  /* a value that a helper wants on the 8087 stack */
#define OP_TO_AX_DX       OPN(0xB5)  /* left in AX, right in DX; and so on */
#define OP_TO_BX_CX       OPN(0xB6)
#define OP_TO_AX          OPN(0xB7)
#define OP_TO_DX          OPN(0xB8)
#define OP_TO_CX          OPN(0xB9)
#define OP_TO_AL          OPN(0xBA)
#define OP_TO_DL          OPN(0xBB)
#define OP_TO_BL          OPN(0xBC)
#define OP_TO_CL          OPN(0xBD)
#define OP_TO_BX_ES       OPN(0xBE)
#define OP_TO_SI_ES       OPN(0xBF)
#define OP_TO_DI_ES       OPN(0xC0)
#define OP_TO_DI          OPN(0xC1)
#define OP_FROM_AX        OPN(0xC2)  /* the value that is in AX now; and so on */
#define OP_FROM_DX        OPN(0xC3)
#define OP_FROM_CX        OPN(0xC4)
#define OP_FROM_BX        OPN(0xC5)
#define OP_FROM_DI        OPN(0xC6)
#define OP_FROM_ES        OPN(0xC7)
#define OP_REP            OPN(0xC8)
#define OP_REPZ           OPN(0xC9)
#define OP_REPNZ          OPN(0xCA)
#define OP_SCASB          OPN(0xCB)
#define OP_MOVSB          OPN(0xCC)
#define OP_MOVSW          OPN(0xCD)
#define OP_CMPSB          OPN(0xCE)
#define OP_STOSB          OPN(0xCF)
#define OP_STOSW          OPN(0xD0)
#define OP_STD            OPN(0xD1)
#define OP_CLD            OPN(0xD2)
#define OP_ROL_W          OPN(0xD3)
#define OP_ROR_W          OPN(0xD4)
#define OP_FABS           OPN(0xD5)
/* the op for operands of a size (OPS_): of a family of integer ops from its byte op, of FLD */
#define OP_OF_SIZE(byte_op,size) ((size)+((byte_op)-1))
#define OP_FLD_OF_SIZE(size)     ((size)+(OP_FLD_FLT-4))

/* flags of an op in CODE_OP_INFO_TABLE */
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

/* COP_FLAGS of a code op */
#define COPF_FOLDED       0x01  /* part of the instruction of the op that uses it */
#define COPF_ASSIGN       0x02  /* works on its left operand in place */
#define COPF_WRITTEN      0x04  /* the op that uses it writes to it */
#define COPF_USED         0x08  /* its value is used */
#define COPF_PAIR_FIRST   0x10  /* the next op needs its carry or the DX that it sets */
#define COPF_PAIR_SECOND  0x20  /* it needs the carry or the DX of the op before it */
#define COPF_DEAD         0x40  /* makes no code */
#define COPF_DONE         0x80  /* its instruction is written already */

/* registers of the 8086; AL is REG_AX, AH the number behind it */
#define REG_AX            0
#define REG_DX            2
#define REG_BX            4
#define REG_CX            6
#define REG_SI            8
#define REG_DI            9
#define REG_BP            10
#define REG_SP            11
#define REG_ES            12
#define REG_DS            13
#define REG_CS            14
#define REG_SS            15
#define REG_NONE          0xFF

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

/* jumps at the end of a flow block (CNODE_JUMP_KIND) */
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

/* kinds of an instruction operand (FIRST_ASM_OPERAND, SECOND_ASM_OPERAND) */
#define OPK_NONE          0
#define OPK_REGISTER      1
#define OPK_OFFSET        2     /* the offset of a symbol */
#define OPK_SEGMENT       3     /* the segment of a symbol */
#define OPK_IMMEDIATE     4
#define OPK_MEMORY        5

/* kinds of a flow block (CNODE_KIND) */
#define BLOCK_CODE        0
#define BLOCK_SCOPE_ENTRY 1
#define BLOCK_SCOPE_EXIT  2
#define BLOCK_LABEL       3
#define BLOCK_SWITCH      4
#define BLOCK_ASM         5     /* a statement of the inline assembler */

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
#define VARF_ASSIGNED     0x20  /* given a value; a parameter always */
#define VARF_READ         0x40

/* CNODE_FLAGS of a flow block */
#define BLOCKF_JUMP_TABLE 0x0002   /* the switch goes through a table of jumps */
#define BLOCKF_LONG_SWITCH 0x0004  /* the selector of the switch is a long */
#define BLOCKF_VALUES_PENDING 0x0008 /* registers keep values past its end, for the next block */
#define BLOCKF_REGS_UNKNOWN 0x0010 /* nothing is known of the registers at its beginning */
#define BLOCKF_JUMP_FIXED 0x0100
#define BLOCKF_UNSIGNED_SWITCH 0x0200

/* SYMBOL_INDEX_HOOK of an intrinsic function (SC_INTRINSIC) */
#define INTRINSIC_INT      0
#define INTRINSIC_ABS      1
#define INTRINSIC_OUTPORTB 2
#define INTRINSIC_INPORTB  3
#define INTRINSIC_OUTPORTW 4
#define INTRINSIC_INPORTW  5
#define INTRINSIC_EMIT     6

#endif
