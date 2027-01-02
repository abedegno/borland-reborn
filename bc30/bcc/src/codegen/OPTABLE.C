/* in the IDE: 76 at 2BBA */
/* in BCC: 8 at 3E5C */
/* opts: -d */
/* OPTABLE.C: the tables of the code generator: what each operation is and how its instruction looks, and which operation belongs to
   an operator of an expression */
#include "CODE.H"

#define NO_REGISTERS    RC_NONE, RC_NONE, RC_NONE
#define NO_CODES        0, 0, 0
#define OPF_BOTH_OPS    (OPF_LEFT_OP | OPF_RIGHT_OP)

/* places in REGISTER_SETS */
#define DESTROYS_DX     1
#define DESTROYS_AX     2
#define DESTROYS_BX     5

/* mnemonic, length in bytes (-1, -2: see INSTRUCTION_SIZE in ASMTEXT.C), flags, size of the result and of the operands, the registers
   for the left operand, the right one and the result, what is destroyed, and the three code values for ASMCODE.C: in most of them the
   last one is the byte for AL or AX with a constant */
struct Operation OPERATIONS[] = {
    /* 00 NOP             */ { "nop", 1, OPF_NO_CODE, OPS_NONE, OPS_NONE, NO_REGISTERS, 0, NO_CODES },
    /* 01 LINE            */ { 0, 0, 0, OPS_NONE, OPS_NONE, NO_REGISTERS, 0, NO_CODES },
    /* 02 SELECT          */ { 0, 0, OPF_RESULT_IN_LEFT | OPF_NO_VALUE, OPS_NONE, OPS_NONE, RC_ANY, RC_NONE, RC_ANY, 0, NO_CODES },
    /* 03 SEQUENCE        */ { 0, 0, OPF_RESULT_IN_LEFT | OPF_NO_VALUE, OPS_NONE, OPS_NONE, RC_ANY, RC_NONE, RC_ANY, 0, NO_CODES },
    /* 04 (not known)     */ { 0, 0, OPF_NO_OPERANDS | OPF_BOTH_OPS, OPS_WORD, OPS_NONE, RC_NONE, RC_NONE, RC_ANY, 0, NO_CODES },
    /* 05 NEED_REGS       */ { 0, 0, OPF_NO_OPERANDS | OPF_NO_VALUE, OPS_NONE, OPS_NONE, NO_REGISTERS, 0, NO_CODES },
    /* 06 SPILL_REGS      */ { 0, 0, OPF_NO_OPERANDS | OPF_NO_VALUE, OPS_NONE, OPS_NONE, NO_REGISTERS, 0, NO_CODES },
    /* 07 REG_B           */ { 0, 0, OPF_NO_USE | OPF_NO_VALUE, OPS_BYTE, OPS_NONE, RC_NONE, RC_NONE, RC_BYTE, 0, NO_CODES },
    /* 08 REG_W           */ { 0, 0, OPF_NO_USE | OPF_NO_VALUE, OPS_WORD, OPS_NONE, RC_NONE, RC_NONE, RC_ANY, 0, NO_CODES },
    /* 09 CONST_B         */ { 0, 0, OPF_NO_OPERANDS, OPS_BYTE, OPS_NONE, RC_NONE, RC_NONE, RC_BYTE, 0, NO_CODES },
    /* 0A CONST_W         */ { 0, 0, OPF_NO_OPERANDS, OPS_WORD, OPS_NONE, RC_NONE, RC_NONE, RC_WORD, 0, NO_CODES },
    /* 0B CONST_D         */ { 0, 0, OPF_NO_OPERANDS, OPS_LONG, OPS_NONE, RC_NONE, RC_NONE, RC_WORD, 0, NO_CODES },
    /* 0C VAR_SEGMENT     */ { 0, 0, OPF_VARIABLE | OPF_NO_OPERANDS, OPS_WORD, OPS_NONE, RC_NONE, RC_NONE, RC_WORD, 0, NO_CODES },
    /* 0D VAR_ADDRESS     */ { 0, 0, OPF_VARIABLE | OPF_NO_OPERANDS, OPS_WORD, OPS_NONE, RC_NONE, RC_NONE, RC_WORD, 0, NO_CODES },
    /* 0E VARARGS         */ { 0, 0, OPF_NO_OPERANDS, OPS_WORD, OPS_NONE, RC_NONE, RC_NONE, RC_ANY, 0, NO_CODES },
    /* 0F VAR_B           */ { 0, 0, OPF_VARIABLE, OPS_BYTE, OPS_NONE, RC_NONE, RC_NONE, RC_BYTE, 0, NO_CODES },
    /* 10 VAR_W           */ { 0, 0, OPF_VARIABLE, OPS_WORD, OPS_NONE, RC_NONE, RC_NONE, RC_ANY, 0, NO_CODES },
    /* 11 VAR_W_HIGH      */ { 0, 0, OPF_VARIABLE, OPS_WORD, OPS_NONE, RC_NONE, RC_NONE, RC_ANY, 0, NO_CODES },
    /* 12 VAR_FLT         */ { 0, 0, OPF_VARIABLE | OPF_FPU, OPS_FLT, OPS_NONE, NO_REGISTERS, 0, NO_CODES },
    /* 13 VAR_DBL         */ { 0, 0, OPF_VARIABLE | OPF_FPU, OPS_DBL, OPS_NONE, NO_REGISTERS, 0, NO_CODES },
    /* 14 VAR_LDBL        */ { 0, 0, OPF_VARIABLE | OPF_FPU, OPS_LDBL, OPS_NONE, NO_REGISTERS, 0, NO_CODES },
    /* 15 MEM_B           */ { 0, 0, OPF_BOTH_OPS, OPS_BYTE, OPS_WORD, RC_BX_SI_DI, RC_ES, RC_BYTE, 0, NO_CODES },
    /* 16 MEM_W           */ { 0, 0, OPF_BOTH_OPS, OPS_WORD, OPS_WORD, RC_BX_SI_DI, RC_ES, RC_ANY, 0, NO_CODES },
    /* 17 MEM_W_2         */ { 0, 0, OPF_BOTH_OPS, OPS_WORD, OPS_WORD, RC_BX_SI_DI, RC_ES, RC_ANY, 0, NO_CODES },
    /* 18 MEM_FLT         */ { 0, 0, OPF_FPU | OPF_BOTH_OPS | OPF_NO_VALUE, OPS_FLT, OPS_WORD, RC_BX_SI_DI, RC_ES, RC_NONE, 0, NO_CODES },
    /* 19 MEM_DBL         */ { 0, 0, OPF_FPU | OPF_BOTH_OPS | OPF_NO_VALUE, OPS_DBL, OPS_WORD, RC_BX_SI_DI, RC_ES, RC_NONE, 0, NO_CODES },
    /* 1A MEM_LDBL        */ { 0, 0, OPF_FPU | OPF_BOTH_OPS | OPF_NO_VALUE, OPS_LDBL, OPS_WORD, RC_BX_SI_DI, RC_ES, RC_NONE, 0, NO_CODES },
    /* 1B MEM_LOW         */ { 0, 0, OPF_BOTH_OPS, OPS_WORD, OPS_WORD, RC_BX_SI_DI, RC_ES, RC_ANY, 0, NO_CODES },
    /* 1C MEM_HIGH        */ { 0, 0, OPF_BOTH_OPS, OPS_WORD, OPS_WORD, RC_BX_SI_DI, RC_ES, RC_ANY, 0, NO_CODES },
    /* 1D MEM_HIGH_DS     */ { 0, 0, OPF_BOTH_OPS | OPF_NO_VALUE, OPS_WORD, OPS_WORD, RC_BX_SI_DI, RC_SEGMENT, RC_ANY, 0, NO_CODES },
    /* 1E MEM_LOW_DS      */ { 0, 0, OPF_BOTH_OPS | OPF_NO_VALUE, OPS_WORD, OPS_WORD, RC_BX_SI_DI, RC_SEGMENT, RC_ANY, 0, NO_CODES },
    /* 1F ADD_B_CARRY     */ { "add", -2, OPF_RESULT_IN_LEFT | OPF_IMMEDIATE | OPF_BOTH_OPS, OPS_BYTE, OPS_BYTE, RC_BYTE, RC_BYTE, RC_BYTE, 0, 0x0000, 0x0000, 0x0004 },
    /* 20 ADD_W_CARRY     */ { "add", -2, OPF_RESULT_IN_LEFT | OPF_IMMEDIATE | OPF_SHORT_IMMEDIATE | OPF_BOTH_OPS, OPS_WORD, OPS_WORD, RC_WORD, RC_WORD, RC_WORD, 0, 0x0000, 0x0001, 0x0005 },
    /* 21 ADD_B           */ { "add", -2, OPF_COMMUTATIVE | OPF_RESULT_IN_LEFT | OPF_IMMEDIATE | OPF_BOTH_OPS, OPS_BYTE, OPS_BYTE, RC_BYTE, RC_BYTE, RC_BYTE, 0, 0x0000, 0x0000, 0x0004 },
    /* 22 ADD_W           */ { "add", -2, OPF_COMMUTATIVE | OPF_RESULT_IN_LEFT | OPF_IMMEDIATE | OPF_SHORT_IMMEDIATE | OPF_BOTH_OPS, OPS_WORD, OPS_WORD, RC_WORD, RC_WORD, RC_WORD, 0, 0x0000, 0x0001, 0x0005 },
    /* 23 FADD_FLT        */ { "fadd", 3, OPF_FPU | OPF_COMMUTATIVE | OPF_BOTH_OPS, OPS_FLT, OPS_FLT, NO_REGISTERS, 0, 0xC1DE, 0xC0D8, 0x00D8 },
    /* 24 FADD_DBL        */ { "fadd", 3, OPF_FPU | OPF_COMMUTATIVE | OPF_BOTH_OPS, OPS_DBL, OPS_DBL, NO_REGISTERS, 0, 0xC1DE, 0xC0D8, 0x00DC },
    /* 25 FADD_LDBL       */ { "fadd", 3, OPF_FPU | OPF_COMMUTATIVE | OPF_BOTH_OPS, OPS_LDBL, OPS_LDBL, NO_REGISTERS, 0, 0xC1DE, 0xC0D8, 0x00DC },
    /* 26 ADC_B           */ { "adc", -2, OPF_COMMUTATIVE | OPF_RESULT_IN_LEFT | OPF_IMMEDIATE | OPF_BOTH_OPS, OPS_BYTE, OPS_BYTE, RC_BYTE, RC_BYTE, RC_BYTE, 0, 0x0000, 0x0010, 0x0014 },
    /* 27 ADC_W           */ { "adc", -2, OPF_COMMUTATIVE | OPF_RESULT_IN_LEFT | OPF_IMMEDIATE | OPF_SHORT_IMMEDIATE | OPF_BOTH_OPS, OPS_WORD, OPS_WORD, RC_WORD, RC_WORD, RC_WORD, 0, 0x0000, 0x0011, 0x0015 },
    /* 28 SUB_B_CARRY     */ { "sub", -2, OPF_RESULT_IN_LEFT | OPF_IMMEDIATE | OPF_BOTH_OPS, OPS_BYTE, OPS_BYTE, RC_BYTE, RC_BYTE, RC_BYTE, 0, 0x0000, 0x0028, 0x002C },
    /* 29 SUB_W_CARRY     */ { "sub", -2, OPF_RESULT_IN_LEFT | OPF_IMMEDIATE | OPF_SHORT_IMMEDIATE | OPF_BOTH_OPS, OPS_WORD, OPS_WORD, RC_WORD, RC_WORD, RC_WORD, 0, 0x0000, 0x0029, 0x002D },
    /* 2A SUB_B           */ { "sub", -2, OPF_RESULT_IN_LEFT | OPF_IMMEDIATE | OPF_BOTH_OPS, OPS_BYTE, OPS_BYTE, RC_BYTE, RC_BYTE, RC_BYTE, 0, 0x0000, 0x0028, 0x002C },
    /* 2B SUB_W           */ { "sub", -2, OPF_RESULT_IN_LEFT | OPF_IMMEDIATE | OPF_SHORT_IMMEDIATE | OPF_BOTH_OPS, OPS_WORD, OPS_WORD, RC_WORD, RC_WORD, RC_WORD, 0, 0x0000, 0x0029, 0x002D },
    /* 2C FSUB_FLT        */ { "fsub", 3, OPF_FPU | OPF_BOTH_OPS, OPS_FLT, OPS_FLT, NO_REGISTERS, 0, 0xE9DE, 0xE0D8, 0x20D8 },
    /* 2D FSUB_DBL        */ { "fsub", 3, OPF_FPU | OPF_BOTH_OPS, OPS_DBL, OPS_DBL, NO_REGISTERS, 0, 0xE9DE, 0xE0D8, 0x20DC },
    /* 2E FSUB_LDBL       */ { "fsub", 3, OPF_FPU | OPF_BOTH_OPS, OPS_LDBL, OPS_LDBL, NO_REGISTERS, 0, 0xE9DE, 0xE0D8, 0x20DC },
    /* 2F FSUBR_FLT       */ { "fsubr", 3, OPF_FPU | OPF_BOTH_OPS, OPS_FLT, OPS_FLT, NO_REGISTERS, 0, 0xE1DE, 0xE8D8, 0x28D8 },
    /* 30 FSUBR_DBL       */ { "fsubr", 3, OPF_FPU | OPF_BOTH_OPS, OPS_DBL, OPS_DBL, NO_REGISTERS, 0, 0xE1DE, 0xE8D8, 0x28DC },
    /* 31 FSUBR_LDBL      */ { "fsubr", 3, OPF_FPU | OPF_BOTH_OPS, OPS_LDBL, OPS_LDBL, NO_REGISTERS, 0, 0xE1DE, 0xE8D8, 0x28DC },
    /* 32 SBB_B           */ { "sbb", -2, OPF_RESULT_IN_LEFT | OPF_IMMEDIATE | OPF_BOTH_OPS, OPS_BYTE, OPS_BYTE, RC_BYTE, RC_BYTE, RC_BYTE, 0, 0x0000, 0x0018, 0x001C },
    /* 33 SBB_W           */ { "sbb", -2, OPF_RESULT_IN_LEFT | OPF_IMMEDIATE | OPF_SHORT_IMMEDIATE | OPF_BOTH_OPS, OPS_WORD, OPS_WORD, RC_WORD, RC_WORD, RC_WORD, 0, 0x0000, 0x0019, 0x001D },
    /* 34 IMUL_B          */ { "imul", 2, OPF_COMMUTATIVE | OPF_BOTH_OPS, OPS_BYTE, OPS_BYTE, RC_AL, RC_BYTE_NOT_AX, RC_AL, 0, 0x00F6, 0x0028, 0x0000 },
    /* 35 IMUL_W          */ { "imul", 2, OPF_COMMUTATIVE | OPF_BOTH_OPS, OPS_WORD, OPS_WORD, RC_AX, RC_WORD_NOT_AX, RC_AX, DESTROYS_DX, 0x0000, 0x0028, 0x0000 },
    /* 36 FMUL_FLT        */ { "fmul", 3, OPF_FPU | OPF_COMMUTATIVE | OPF_BOTH_OPS, OPS_FLT, OPS_FLT, NO_REGISTERS, 0, 0xC9DE, 0xC8D8, 0x08D8 },
    /* 37 FMUL_DBL        */ { "fmul", 3, OPF_FPU | OPF_COMMUTATIVE | OPF_BOTH_OPS, OPS_DBL, OPS_DBL, NO_REGISTERS, 0, 0xC9DE, 0xC8D8, 0x08DC },
    /* 38 FMUL_LDBL       */ { "fmul", 3, OPF_FPU | OPF_COMMUTATIVE | OPF_BOTH_OPS, OPS_LDBL, OPS_LDBL, NO_REGISTERS, 0, 0xC9DE, 0xC8D8, 0x08DC },
    /* 39 IMUL_W_CONST    */ { "imul", 2, OPF_COMMUTATIVE | OPF_RESULT_IN_LEFT | OPF_IMMEDIATE | OPF_SHORT_IMMEDIATE | OPF_BOTH_OPS, OPS_WORD, OPS_WORD, RC_WORD, RC_WORD, RC_WORD, 0, 0x0000, 0x0028, 0x0000 },
    /* 3A IDIV_B          */ { "idiv", 2, OPF_BOTH_OPS, OPS_BYTE, OPS_BYTE, RC_AX, RC_BYTE_NOT_AX_DX, RC_AL, 0, 0x00F6, 0x0038, 0x0000 },
    /* 3B IDIV_W          */ { "idiv", 2, OPF_BOTH_OPS, OPS_WORD, OPS_WORD, RC_AX, RC_WORD_NOT_AX_DX, RC_AX, DESTROYS_DX, 0x00F7, 0x0038, 0x0000 },
    /* 3C FDIV_FLT        */ { "fdiv", 3, OPF_FPU | OPF_BOTH_OPS, OPS_FLT, OPS_FLT, NO_REGISTERS, 0, 0xF9DE, 0xF0D8, 0x30D8 },
    /* 3D FDIV_DBL        */ { "fdiv", 3, OPF_FPU | OPF_BOTH_OPS, OPS_DBL, OPS_DBL, NO_REGISTERS, 0, 0xF9DE, 0xF0D8, 0x30DC },
    /* 3E FDIV_LDBL       */ { "fdiv", 3, OPF_FPU | OPF_BOTH_OPS, OPS_LDBL, OPS_LDBL, NO_REGISTERS, 0, 0xF9DE, 0xF0D8, 0x30DC },
    /* 3F FDIVR_FLT       */ { "fdivr", 3, OPF_FPU | OPF_BOTH_OPS, OPS_FLT, OPS_FLT, NO_REGISTERS, 0, 0xF1DE, 0xF8D8, 0x38D8 },
    /* 40 FDIVR_DBL       */ { "fdivr", 3, OPF_FPU | OPF_BOTH_OPS, OPS_DBL, OPS_DBL, NO_REGISTERS, 0, 0xF1DE, 0xF8D8, 0x38DC },
    /* 41 FDIVR_LDBL      */ { "fdivr", 3, OPF_FPU | OPF_BOTH_OPS, OPS_LDBL, OPS_LDBL, NO_REGISTERS, 0, 0xF1DE, 0xF8D8, 0x38DC },
    /* 42 DIV_B           */ { "div", 2, OPF_BOTH_OPS, OPS_BYTE, OPS_BYTE, RC_AX, RC_BYTE_NOT_AX_DX, RC_AX, DESTROYS_DX, 0x00F6, 0x0030, 0x0000 },
    /* 43 DIV_W           */ { "div", 2, OPF_BOTH_OPS, OPS_WORD, OPS_WORD, RC_AX, RC_WORD_NOT_AX_DX, RC_AX, DESTROYS_DX, 0x00F7, 0x0030, 0x0000 },
    /* 44 MOD_B           */ { "div", 2, OPF_BOTH_OPS, OPS_BYTE, OPS_BYTE, RC_AX, RC_BYTE_NOT_AX_DX, RC_AL, DESTROYS_DX, 0x00F6, 0x0030, 0x0000 },
    /* 45 MOD_W           */ { "div", 2, OPF_BOTH_OPS, OPS_WORD, OPS_WORD, RC_AX, RC_WORD_NOT_AX_DX, RC_DX, DESTROYS_AX, 0x00F7, 0x0030, 0x0000 },
    /* 46 IMOD_B          */ { "idiv", 2, OPF_BOTH_OPS, OPS_BYTE, OPS_BYTE, RC_AX, RC_BYTE_NOT_AX_DX, RC_AX, 0, 0x00F6, 0x0038, 0x0000 },
    /* 47 IMOD_W          */ { "idiv", 2, OPF_BOTH_OPS, OPS_WORD, OPS_WORD, RC_AX, RC_WORD_NOT_AX_DX, RC_DX, DESTROYS_AX, 0x00F7, 0x0038, 0x0000 },
    /* 48 SHL_B           */ { "shl", -2, OPF_RESULT_IN_LEFT | OPF_BOTH_OPS, OPS_BYTE, OPS_BYTE, RC_BYTE_NOT_CX, RC_CL, RC_BYTE, 0, 0x0000, 0x0000, 0x0020 },
    /* 49 SHL_W           */ { "shl", -2, OPF_RESULT_IN_LEFT | OPF_BOTH_OPS, OPS_WORD, OPS_WORD, RC_WORD_NOT_CX, RC_CL, RC_WORD, 0, 0x0000, 0x0001, 0x0020 },
    /* 4A SHR_B           */ { "shr", -2, OPF_RESULT_IN_LEFT | OPF_BOTH_OPS, OPS_BYTE, OPS_BYTE, RC_BYTE_NOT_CX, RC_CL, RC_BYTE, 0, 0x0000, 0x0000, 0x0028 },
    /* 4B SHR_W           */ { "shr", -2, OPF_RESULT_IN_LEFT | OPF_BOTH_OPS, OPS_WORD, OPS_WORD, RC_WORD_NOT_CX, RC_CL, RC_WORD, 0, 0x0000, 0x0001, 0x0028 },
    /* 4C SAR_B           */ { "sar", -2, OPF_RESULT_IN_LEFT | OPF_BOTH_OPS, OPS_BYTE, OPS_BYTE, RC_BYTE_NOT_CX, RC_CL, RC_BYTE, 0, 0x0000, 0x0000, 0x0038 },
    /* 4D SAR_W           */ { "sar", -2, OPF_RESULT_IN_LEFT | OPF_BOTH_OPS, OPS_WORD, OPS_WORD, RC_WORD_NOT_CX, RC_CL, RC_WORD, 0, 0x0000, 0x0001, 0x0038 },
    /* 4E AND_B           */ { "and", -2, OPF_COMMUTATIVE | OPF_RESULT_IN_LEFT | OPF_IMMEDIATE | OPF_BOTH_OPS, OPS_BYTE, OPS_BYTE, RC_BYTE, RC_BYTE, RC_BYTE, 0, 0x0000, 0x0020, 0x0024 },
    /* 4F AND_W           */ { "and", -2, OPF_COMMUTATIVE | OPF_RESULT_IN_LEFT | OPF_IMMEDIATE | OPF_SHORT_IMMEDIATE | OPF_BOTH_OPS, OPS_WORD, OPS_WORD, RC_WORD, RC_WORD, RC_WORD, 0, 0x0000, 0x0021, 0x0025 },
    /* 50 OR_B            */ { "or", -2, OPF_COMMUTATIVE | OPF_RESULT_IN_LEFT | OPF_IMMEDIATE | OPF_BOTH_OPS, OPS_BYTE, OPS_BYTE, RC_BYTE, RC_BYTE, RC_BYTE, 0, 0x0000, 0x0008, 0x000C },
    /* 51 OR_W            */ { "or", -2, OPF_COMMUTATIVE | OPF_RESULT_IN_LEFT | OPF_IMMEDIATE | OPF_SHORT_IMMEDIATE | OPF_BOTH_OPS, OPS_WORD, OPS_WORD, RC_WORD, RC_WORD, RC_WORD, 0, 0x0000, 0x0009, 0x000D },
    /* 52 XOR_B           */ { "xor", -2, OPF_COMMUTATIVE | OPF_RESULT_IN_LEFT | OPF_IMMEDIATE | OPF_BOTH_OPS, OPS_BYTE, OPS_BYTE, RC_BYTE, RC_BYTE, RC_BYTE, 0, 0x0000, 0x0030, 0x0034 },
    /* 53 XOR_W           */ { "xor", -2, OPF_COMMUTATIVE | OPF_RESULT_IN_LEFT | OPF_IMMEDIATE | OPF_SHORT_IMMEDIATE | OPF_BOTH_OPS, OPS_WORD, OPS_WORD, RC_WORD, RC_WORD, RC_WORD, 0, 0x0000, 0x0031, 0x0035 },
    /* 54 NEG_B           */ { "neg", 2, OPF_RESULT_IN_LEFT | OPF_BOTH_OPS, OPS_BYTE, OPS_BYTE, RC_BYTE, RC_NONE, RC_BYTE, 0, 0x00F6, 0x0018, 0x0000 },
    /* 55 NEG_W           */ { "neg", 2, OPF_RESULT_IN_LEFT | OPF_BOTH_OPS, OPS_WORD, OPS_WORD, RC_WORD, RC_NONE, RC_WORD, 0, 0x00F7, 0x0018, 0x0000 },
    /* 56 FCHS            */ { "fchs", 3, OPF_FPU | OPF_BOTH_OPS, OPS_LDBL, OPS_LDBL, NO_REGISTERS, 0, 0xE0D9, 0x0000, 0x0000 },
    /* 57 NOT_B           */ { "not", -2, OPF_RESULT_IN_LEFT | OPF_BOTH_OPS, OPS_BYTE, OPS_BYTE, RC_BYTE, RC_NONE, RC_BYTE, 0, 0x00F6, 0x0010, 0x0000 },
    /* 58 NOT_W           */ { "not", -2, OPF_RESULT_IN_LEFT | OPF_BOTH_OPS, OPS_WORD, OPS_WORD, RC_WORD, RC_NONE, RC_WORD, 0, 0x00F7, 0x0010, 0x0000 },
    /* 59 RCR_W           */ { "rcr", -2, OPF_RESULT_IN_LEFT | OPF_BOTH_OPS, OPS_WORD, OPS_WORD, RC_WORD_NOT_CX, RC_CL, RC_WORD, 0, 0x0000, 0x0001, 0x0018 },
    /* 5A RCL_W           */ { "rcl", -2, OPF_RESULT_IN_LEFT | OPF_BOTH_OPS, OPS_WORD, OPS_WORD, RC_WORD_NOT_CX, RC_CL, RC_WORD, 0, 0x0000, 0x0001, 0x0010 },
    /* 5B FWAIT           */ { "fwait", 2, 0, OPS_NONE, OPS_NONE, NO_REGISTERS, 0, NO_CODES },
    /* 5C INC_B           */ { "inc", -1, OPF_RESULT_IN_LEFT | OPF_BOTH_OPS, OPS_BYTE, OPS_BYTE, RC_BYTE, RC_NONE, RC_BYTE, 0, NO_CODES },
    /* 5D INC_W           */ { "inc", -1, OPF_RESULT_IN_LEFT | OPF_BOTH_OPS, OPS_WORD, OPS_WORD, RC_WORD, RC_NONE, RC_WORD, 0, NO_CODES },
    /* 5E DEC_B           */ { "dec", -1, OPF_RESULT_IN_LEFT | OPF_BOTH_OPS, OPS_BYTE, OPS_BYTE, RC_BYTE, RC_NONE, RC_BYTE, 0, NO_CODES },
    /* 5F DEC_W           */ { "dec", -1, OPF_RESULT_IN_LEFT | OPF_BOTH_OPS, OPS_WORD, OPS_WORD, RC_WORD, RC_NONE, RC_WORD, 0, NO_CODES },
    /* 60 FILD_W          */ { "fild", 3, OPF_FPU | OPF_BOTH_OPS, OPS_FLT, OPS_WORD, NO_REGISTERS, 0, 0x0000, 0x0000, 0x00DF },
    /* 61 FILD_D          */ { "fild", 3, OPF_FPU | OPF_BOTH_OPS, OPS_DBL, OPS_WORD, NO_REGISTERS, 0, 0x0000, 0x0000, 0x00DB },
    /* 62 FILD_Q          */ { "fild", 3, OPF_FPU | OPF_BOTH_OPS, OPS_LDBL, OPS_DBL, NO_REGISTERS, 0, 0x0000, 0x0000, 0x28DF },
    /* 63 FISTP_W         */ { "fistp", 3, OPF_FPU | OPF_STORES_LEFT | OPF_BOTH_OPS, OPS_WORD, OPS_FLT, NO_REGISTERS, 0, 0x0000, 0x0000, 0x18DF },
    /* 64 FISTP_D         */ { "fistp", 3, OPF_FPU | OPF_STORES_LEFT | OPF_BOTH_OPS, OPS_LONG, OPS_DBL, NO_REGISTERS, 0, 0x0000, 0x0000, 0x18DB },
    /* 65 FISTP_Q         */ { "fistp", 3, OPF_FPU | OPF_STORES_LEFT | OPF_BOTH_OPS, OPS_DBL, OPS_LDBL, NO_REGISTERS, 0, 0x0000, 0x0000, 0x38DF },
    /* 66 FIST_W          */ { "fist", 3, OPF_FPU | OPF_STORES_LEFT | OPF_BOTH_OPS, OPS_WORD, OPS_WORD, NO_REGISTERS, 0, 0x0000, 0x0000, 0x10DF },
    /* 67 FIST_D          */ { "fist", 3, OPF_FPU | OPF_STORES_LEFT | OPF_BOTH_OPS, OPS_LONG, OPS_LONG, NO_REGISTERS, 0, 0x0000, 0x0000, 0x18DB },
    /* 68 FIST_Q          */ { "fist", 3, OPF_FPU | OPF_STORES_LEFT | OPF_BOTH_OPS, OPS_DBL, OPS_DBL, NO_REGISTERS, 0, NO_CODES },
    /* 69 FLD_FLT         */ { "fld", 3, OPF_FPU, OPS_FLT, OPS_FLT, NO_REGISTERS, 0, 0x0000, 0xC0D9, 0x00D9 },
    /* 6A FLD_DBL         */ { "fld", 3, OPF_FPU, OPS_DBL, OPS_DBL, NO_REGISTERS, 0, 0x0000, 0xC0D9, 0x00DD },
    /* 6B FLD_LDBL        */ { "fld", 3, OPF_FPU, OPS_LDBL, OPS_LDBL, NO_REGISTERS, 0, 0x0000, 0xC0D9, 0x28DB },
    /* 6C FST_FLT         */ { "fst", 3, OPF_FPU | OPF_STORES_LEFT | OPF_BOTH_OPS, OPS_FLT, OPS_FLT, NO_REGISTERS, 0, 0x0000, 0xD0DD, 0x10D9 },
    /* 6D FST_DBL         */ { "fst", 3, OPF_FPU | OPF_STORES_LEFT | OPF_BOTH_OPS, OPS_DBL, OPS_DBL, NO_REGISTERS, 0, 0x0000, 0xD0DD, 0x10DD },
    /* 6E FSTP_FLT        */ { "fstp", 3, OPF_FPU | OPF_STORES_LEFT | OPF_BOTH_OPS, OPS_FLT, OPS_FLT, NO_REGISTERS, 0, 0x0000, 0xD8DD, 0x18D9 },
    /* 6F FSTP_DBL        */ { "fstp", 3, OPF_FPU | OPF_STORES_LEFT | OPF_BOTH_OPS, OPS_DBL, OPS_DBL, NO_REGISTERS, 0, 0x0000, 0xD8DD, 0x18DD },
    /* 70 FSTP_LDBL       */ { "fstp", 3, OPF_FPU | OPF_STORES_LEFT | OPF_BOTH_OPS, OPS_LDBL, OPS_LDBL, NO_REGISTERS, 0, 0x0000, 0xD8DD, 0x38DB },
    /* 71 (not known)     */ { 0, 0, OPF_BOTH_OPS, OPS_NONE, OPS_NONE, RC_AX, RC_NONE, RC_AX, DESTROYS_DX, NO_CODES },
    /* 72 OUT_B           */ { "out", 2, OPF_IMMEDIATE, OPS_WORD, OPS_WORD, RC_DX, RC_AL, RC_NONE, 0, NO_CODES },
    /* 73 OUT_W           */ { "out", 2, OPF_IMMEDIATE, OPS_WORD, OPS_WORD, RC_DX, RC_AX, RC_NONE, 0, NO_CODES },
    /* 74 IN_B            */ { "in", 2, OPF_IMMEDIATE, OPS_WORD, OPS_WORD, RC_AL, RC_DX, RC_AL, 0, NO_CODES },
    /* 75 IN_W            */ { "in", 2, OPF_IMMEDIATE, OPS_WORD, OPS_WORD, RC_AX, RC_DX, RC_AX, 0, NO_CODES },
    /* 76 INT             */ { "int", 2, OPF_NO_OPERANDS, OPS_NONE, OPS_NONE, NO_REGISTERS, 0, NO_CODES },
    /* 77 PUSHF           */ { "pushf", 1, 0, OPS_NONE, OPS_NONE, RC_NONE, RC_NONE, RC_WORD, 0, 0x009C, 0x0000, 0x0000 },
    /* 78 POPF            */ { "popf", 1, 0, OPS_NONE, OPS_NONE, RC_NONE, RC_NONE, RC_WORD, 0, 0x009D, 0x0000, 0x0000 },
    /* 79 CALL_NEAR_PTR   */ { "call", 2, OPF_CALL | OPF_NO_VALUE, OPS_WORD, OPS_WORD, RC_WORD, RC_NONE, RC_AX, 0, 0x00FF, 0x0010, 0x0000 },
    /* 7A CALL_FAR_PTR    */ { "call", 2, OPF_CALL | OPF_NO_VALUE, OPS_WORD, OPS_WORD, RC_ANY, RC_ANY, RC_AX, 0, 0x00FF, 0x0018, 0x0000 },
    /* 7B CALL_NEAR       */ { "call", 1, OPF_VARIABLE | OPF_NO_OPERANDS | OPF_CALL | OPF_NO_VALUE, OPS_WORD, OPS_NONE, RC_NONE, RC_NONE, RC_AX, 0, NO_CODES },
    /* 7C CALL_FAR        */ { "call", 3, OPF_VARIABLE | OPF_NO_OPERANDS | OPF_CALL | OPF_NO_VALUE, OPS_WORD, OPS_NONE, RC_NONE, RC_NONE, RC_AX, 0, NO_CODES },
    /* 7D DW              */ { "dw", 2, OPF_NO_OPERANDS, OPS_NONE, OPS_NONE, NO_REGISTERS, 0, NO_CODES },
    /* 7E DB              */ { "db", 1, OPF_NO_OPERANDS, OPS_NONE, OPS_NONE, NO_REGISTERS, 0, NO_CODES },
    /* 7F DW_SEGMENT      */ { "dw", 2, OPF_VARIABLE | OPF_NO_OPERANDS, OPS_NONE, OPS_NONE, NO_REGISTERS, 0, NO_CODES },
    /* 80 DW_OFFSET       */ { "dw", 2, OPF_VARIABLE | OPF_NO_OPERANDS, OPS_NONE, OPS_NONE, NO_REGISTERS, 0, NO_CODES },
    /* 81 (not known)     */ { 0, 0, OPF_BOTH_OPS, OPS_NONE, OPS_NONE, NO_REGISTERS, 0, NO_CODES },
    /* 82 LEAVE           */ { "leave", 1, 0, OPS_NONE, OPS_NONE, NO_REGISTERS, 0, 0x00C9, 0x0000, 0x0000 },
    /* 83 POP             */ { "pop", -1, 0, OPS_WORD, OPS_WORD, RC_NONE, RC_NONE, RC_ANY, 0, NO_CODES },
    /* 84 CMP_B           */ { "cmp", -2, OPF_NO_RESULT | OPF_IMMEDIATE | OPF_NO_VALUE, OPS_BYTE, OPS_BYTE, RC_BYTE, RC_BYTE, RC_NONE, 0, 0x0000, 0x0038, 0x003C },
    /* 85 CMP_W           */ { "cmp", -2, OPF_NO_RESULT | OPF_IMMEDIATE | OPF_SHORT_IMMEDIATE | OPF_NO_VALUE, OPS_WORD, OPS_WORD, RC_WORD, RC_WORD, RC_NONE, 0, 0x0000, 0x0039, 0x003D },
    /* 86 FCOMP_FLT       */ { "fcomp", 3, OPF_FPU | OPF_NO_VALUE, OPS_FLT, OPS_FLT, NO_REGISTERS, 0, 0xD9DE, 0xD8D8, 0x18D8 },
    /* 87 FCOMP_DBL       */ { "fcomp", 3, OPF_FPU | OPF_NO_VALUE, OPS_DBL, OPS_DBL, NO_REGISTERS, 0, 0xD9DE, 0xD8D8, 0x18DC },
    /* 88 FCOMP_LDBL      */ { "fcomp", 3, OPF_FPU | OPF_NO_VALUE, OPS_LDBL, OPS_LDBL, NO_REGISTERS, 0, 0xD9DE, 0xD8D8, 0x18DC },
    /* 89 TEST_B          */ { "test", -2, OPF_NO_RESULT | OPF_IMMEDIATE | OPF_NO_VALUE, OPS_BYTE, OPS_BYTE, RC_BYTE, RC_BYTE, RC_NONE, 0, 0x0000, 0x0084, 0x00A8 },
    /* 8A TEST_W          */ { "test", -2, OPF_NO_RESULT | OPF_IMMEDIATE | OPF_NO_VALUE, OPS_WORD, OPS_WORD, RC_WORD, RC_WORD, RC_NONE, 0, 0x0000, 0x0085, 0x00A9 },
    /* 8B FTST_FLT        */ { "ftst", 3, OPF_FPU | OPF_NO_VALUE, OPS_FLT, OPS_FLT, NO_REGISTERS, 0, 0xE4D9, 0x0000, 0x0000 },
    /* 8C FTST_DBL        */ { "ftst", 3, OPF_FPU | OPF_NO_VALUE, OPS_DBL, OPS_DBL, NO_REGISTERS, 0, 0xE4D9, 0x0000, 0x0000 },
    /* 8D FTST_LDBL       */ { "ftst", 3, OPF_FPU | OPF_NO_VALUE, OPS_LDBL, OPS_LDBL, NO_REGISTERS, 0, 0xE4D9, 0x0000, 0x0000 },
    /* 8E FLDZ            */ { "fldz", 3, OPF_FPU | OPF_NO_VALUE, OPS_FLT, OPS_NONE, NO_REGISTERS, 0, 0xEED9, 0x0000, 0x0000 },
    /* 8F FLD1            */ { "fld1", 3, OPF_FPU | OPF_NO_VALUE, OPS_FLT, OPS_NONE, NO_REGISTERS, 0, 0xE8D9, 0x0000, 0x0000 },
    /* 90 FLD_ST          */ { "fld", 3, OPF_FPU | OPF_NO_VALUE, OPS_LDBL, OPS_LDBL, NO_REGISTERS, 0, 0x0000, 0xC0D9, 0x0000 },
    /* 91 FFREE           */ { "ffree", 3, OPF_FPU, OPS_LDBL, OPS_LDBL, NO_REGISTERS, 0, 0xC0DD, 0x0000, 0x0000 },
    /* 92 FDECSTP         */ { "fdecsp", 3, OPF_FPU, OPS_LDBL, OPS_LDBL, NO_REGISTERS, 0, 0xF6D9, 0x0000, 0x0000 },
    /* 93 FSTSW           */ { "fstsw", 3, OPF_FPU | OPF_BOTH_OPS, OPS_WORD, OPS_WORD, NO_REGISTERS, 0, 0x0000, 0xE0DF, 0x38DD },
    /* 94 FPOP            */ { "fstp    st(0)", 2, OPF_FPU | OPF_BOTH_OPS, OPS_NONE, OPS_NONE, NO_REGISTERS, 0, 0xD8DD, 0x0000, 0x0000 },
    /* 95 FXCH            */ { "fxch    st(1)", 2, OPF_FPU | OPF_BOTH_OPS, OPS_NONE, OPS_NONE, NO_REGISTERS, 0, 0xC9D9, 0x0000, 0x0000 },
    /* 96 ENTER           */ { "enter", 4, 0, OPS_NONE, OPS_NONE, NO_REGISTERS, 0, 0x00C8, 0x0000, 0x0000 },
    /* 97 PUSH_B          */ { "push", -1, OPF_NO_RESULT | OPF_IMMEDIATE, OPS_NONE, OPS_BYTE, RC_BYTE, RC_NONE, RC_NONE, 0, NO_CODES },
    /* 98 PUSH_W          */ { "push", -1, OPF_NO_RESULT | OPF_IMMEDIATE, OPS_NONE, OPS_WORD, RC_WORD, RC_NONE, RC_NONE, 0, NO_CODES },
    /* 99 LEA             */ { "lea", 2, OPF_BOTH_OPS, OPS_WORD, OPS_WORD, RC_NONE, RC_NONE, RC_WORD, 0, 0x008D, 0x0000, 0x0000 },
#ifndef IDE
    /* 9A LDS_ARG         */ { "lds", 2, OPF_NO_VALUE, OPS_NONE, OPS_WORD, RC_NONE, RC_DS, RC_NONE, 0, 0x00C5, 0x0000, 0x0000 },
    /* 9B LDS             */ { "lds", 2, 0, OPS_WORD, OPS_LONG, NO_REGISTERS, 0, 0x00C5, 0x0000, 0x0000 },
#endif
    /* 9C LES             */ { "les", 2, 0, OPS_WORD, OPS_LONG, NO_REGISTERS, 0, 0x00C4, 0x0000, 0x0000 },
    /* 9D COPY_B          */ { "mov", -2, OPF_IMMEDIATE | OPF_BOTH_OPS, OPS_BYTE, OPS_BYTE, RC_BYTE, RC_BYTE, RC_BYTE, 0, NO_CODES },
    /* 9E COPY_W          */ { "mov", -2, OPF_IMMEDIATE | OPF_BOTH_OPS, OPS_WORD, OPS_WORD, RC_WORD, RC_WORD, RC_ANY, 0, NO_CODES },
    /* 9F COPY_W_SAME     */ { "mov", -2, OPF_RESULT_IN_LEFT | OPF_IMMEDIATE | OPF_BOTH_OPS, OPS_WORD, OPS_WORD, RC_ANY, RC_ANY, RC_ANY, 0, NO_CODES },
    /* A0 XCHG            */ { "xchg", -2, OPF_BOTH_OPS, OPS_WORD, OPS_WORD, RC_WORD, RC_WORD, RC_WORD, 0, 0x0000, 0x0085, 0x0000 },
    /* A1 MOV_B           */ { "mov", -2, OPF_STORES_LEFT | OPF_IMMEDIATE | OPF_BOTH_OPS, OPS_BYTE, OPS_BYTE, RC_BYTE, RC_BYTE, RC_BYTE, 0, NO_CODES },
    /* A2 MOV_W           */ { "mov", -2, OPF_STORES_LEFT | OPF_IMMEDIATE | OPF_BOTH_OPS, OPS_WORD, OPS_WORD, RC_ANY, RC_ANY, RC_ANY, 0, NO_CODES },
    /* A3 MOV_D           */ { "mov", -2, OPF_STORES_LEFT | OPF_IMMEDIATE | OPF_BOTH_OPS, OPS_LONG, OPS_LONG, NO_REGISTERS, 0, NO_CODES },
    /* A4 MOV_FLT         */ { "mov", -2, OPF_STORES_LEFT | OPF_BOTH_OPS, OPS_FLT, OPS_FLT, NO_REGISTERS, 0, NO_CODES },
    /* A5 MOV_DBL         */ { "mov", -2, OPF_STORES_LEFT | OPF_BOTH_OPS, OPS_DBL, OPS_DBL, NO_REGISTERS, 0, NO_CODES },
    /* A6 MOV_LDBL        */ { "mov", -2, OPF_STORES_LEFT | OPF_BOTH_OPS, OPS_LDBL, OPS_LDBL, NO_REGISTERS, 0, NO_CODES },
    /* A7 RETF            */ { "ret", -2, 0, OPS_NONE, OPS_NONE, NO_REGISTERS, 0, 0x0000, 0x00CA, 0x00CB },
    /* A8 RET             */ { "ret", 1, 0, OPS_NONE, OPS_NONE, NO_REGISTERS, 0, 0x0000, 0x00C2, 0x00C3 },
    /* A9 IRET            */ { "iret", 1, 0, OPS_NONE, OPS_NONE, NO_REGISTERS, 0, 0x00CF, 0x0000, 0x0000 },
    /* AA DW_ADDRESS      */ { "dw", 2, 0, OPS_NONE, OPS_NONE, NO_REGISTERS, 0, NO_CODES },
    /* AB DD_ADDRESS      */ { "dd", 4, 0, OPS_NONE, OPS_NONE, NO_REGISTERS, 0, NO_CODES },
    /* AC CLI             */ { "cli", 1, 0, OPS_NONE, OPS_NONE, NO_REGISTERS, 0, 0x00FA, 0x0000, 0x0000 },
    /* AD STI             */ { "sti", 1, 0, OPS_NONE, OPS_NONE, NO_REGISTERS, 0, 0x00FB, 0x0000, 0x0000 },
    /* AE LAHF            */ { "lahf", 1, 0, OPS_NONE, OPS_NONE, RC_NONE, RC_NONE, RC_AX, 0, 0x009F, 0x0000, 0x0000 },
    /* AF SAHF            */ { "sahf", 1, 0, OPS_NONE, OPS_NONE, RC_AH, RC_NONE, RC_AX, 0, 0x009E, 0x0000, 0x0000 },
    /* B0 ZERO_EXTEND     */ { "mov", 1, OPF_RESULT_IN_LEFT | OPF_BOTH_OPS, OPS_WORD, OPS_BYTE, RC_BYTE, RC_NONE, RC_WORD_WITH_BYTES, 0, 0x0098, 0x0000, 0x0000 },
    /* B1 CBW             */ { "cbw", 1, OPF_RESULT_IN_LEFT | OPF_BOTH_OPS, OPS_WORD, OPS_BYTE, RC_AL, RC_NONE, RC_AX, 0, 0x0098, 0x0000, 0x0000 },
    /* B2 CWD             */ { "cwd", 1, OPF_RESULT_IN_LEFT | OPF_BOTH_OPS | OPF_NO_VALUE, OPS_LONG, OPS_WORD, RC_AX, RC_NONE, RC_AX, DESTROYS_DX, 0x0099, 0x0000, 0x0000 },
    /* B3 DROP_ARGS       */ { 0, 0, OPF_NO_OPERANDS | OPF_NO_VALUE, OPS_NONE, OPS_NONE, NO_REGISTERS, 0, NO_CODES },
    /* B4 ARGS_DROPPED    */ { 0, 0, OPF_NO_OPERANDS | OPF_NO_VALUE, OPS_NONE, OPS_NONE, NO_REGISTERS, 0, NO_CODES },
    /* B5 SWITCH_JUMP     */ { 0, 0, OPF_NO_OPERANDS, OPS_NONE, OPS_NONE, NO_REGISTERS, 0, NO_CODES },
    /* B6 SWITCH_TABLE    */ { 0, 0, OPF_NO_OPERANDS, OPS_NONE, OPS_NONE, NO_REGISTERS, DESTROYS_BX, NO_CODES },
    /* B7 (not known)     */ { 0, 0, OPF_NO_OPERANDS | OPF_NO_CODE | OPF_NO_VALUE, OPS_NONE, OPS_NONE, NO_REGISTERS, 0, NO_CODES },
    /* B8 ON_STACK        */ { 0, 0, OPF_NO_OPERANDS, OPS_NONE, OPS_NONE, NO_REGISTERS, 0, NO_CODES },
    /* B9 AT_SP           */ { 0, 0, OPF_VARIABLE, OPS_WORD, OPS_NONE, RC_NONE, RC_NONE, RC_ANY, 0, NO_CODES },
    /* BA FPU_TOP         */ { 0, 0, OPF_FPU | OPF_NO_VALUE, OPS_LDBL, OPS_LDBL, NO_REGISTERS, 0, NO_CODES },
    /* BB TO_FPU_TOP      */ { 0, 0, OPF_FPU | OPF_NO_VALUE, OPS_LDBL, OPS_LDBL, NO_REGISTERS, 0, NO_CODES },
    /* BC TO_AX_DX        */ { 0, 0, OPF_NO_CODE | OPF_BOTH_OPS | OPF_NO_VALUE, OPS_NONE, OPS_WORD, RC_AX, RC_DX, RC_NONE, 0, NO_CODES },
    /* BD TO_BX_CX        */ { 0, 0, OPF_NO_CODE | OPF_NO_VALUE, OPS_NONE, OPS_WORD, RC_BX, RC_CX, RC_NONE, 0, NO_CODES },
    /* BE TO_AX           */ { 0, 0, OPF_NO_CODE | OPF_NO_VALUE, OPS_NONE, OPS_WORD, RC_AX, RC_NONE, RC_NONE, 0, NO_CODES },
    /* BF TO_DX           */ { 0, 0, OPF_NO_CODE | OPF_NO_VALUE, OPS_NONE, OPS_WORD, RC_DX, RC_NONE, RC_NONE, 0, NO_CODES },
    /* C0 TO_CX           */ { 0, 0, OPF_NO_CODE | OPF_NO_VALUE, OPS_NONE, OPS_WORD, RC_CX, RC_NONE, RC_NONE, 0, NO_CODES },
    /* C1 TO_AL           */ { 0, 0, OPF_NO_CODE | OPF_NO_VALUE, OPS_NONE, OPS_BYTE, RC_AL, RC_NONE, RC_NONE, 0, NO_CODES },
    /* C2 TO_DL           */ { 0, 0, OPF_NO_CODE | OPF_NO_VALUE, OPS_NONE, OPS_BYTE, RC_DL, RC_NONE, RC_NONE, 0, NO_CODES },
    /* C3 TO_BL           */ { 0, 0, OPF_NO_CODE | OPF_NO_VALUE, OPS_NONE, OPS_BYTE, RC_BL, RC_NONE, RC_NONE, 0, NO_CODES },
    /* C4 TO_CL           */ { 0, 0, OPF_NO_CODE | OPF_NO_VALUE, OPS_NONE, OPS_BYTE, RC_CL, RC_NONE, RC_NONE, 0, NO_CODES },
    /* C5 TO_BX_ES        */ { 0, 0, OPF_NO_CODE | OPF_NO_VALUE, OPS_NONE, OPS_WORD, RC_BX, RC_ES, RC_NONE, 0, NO_CODES },
    /* C6 TO_SI_ES        */ { 0, 0, OPF_NO_CODE | OPF_NO_VALUE, OPS_NONE, OPS_WORD, RC_SI, RC_ES, RC_NONE, 0, NO_CODES },
    /* C7 TO_DI_ES        */ { 0, 0, OPF_NO_CODE | OPF_NO_VALUE, OPS_NONE, OPS_WORD, RC_DI, RC_ES, RC_NONE, 0, NO_CODES },
    /* C8 TO_DI           */ { 0, 0, OPF_NO_CODE | OPF_NO_VALUE, OPS_NONE, OPS_WORD, RC_DI, RC_NONE, RC_NONE, 0, NO_CODES },
    /* C9 FROM_AX         */ { 0, 0, OPF_NO_CODE | OPF_NO_VALUE, OPS_WORD, OPS_NONE, RC_NONE, RC_NONE, RC_AX, 0, NO_CODES },
    /* CA FROM_DX         */ { 0, 0, OPF_NO_CODE | OPF_NO_VALUE, OPS_WORD, OPS_NONE, RC_NONE, RC_NONE, RC_DX, 0, NO_CODES },
    /* CB FROM_CX         */ { 0, 0, OPF_NO_CODE | OPF_NO_VALUE, OPS_WORD, OPS_NONE, RC_NONE, RC_NONE, RC_CX, 0, NO_CODES },
    /* CC FROM_BX         */ { 0, 0, OPF_NO_CODE | OPF_NO_VALUE, OPS_WORD, OPS_NONE, RC_NONE, RC_NONE, RC_BX, 0, NO_CODES },
    /* CD FROM_DI         */ { 0, 0, OPF_NO_CODE | OPF_NO_VALUE, OPS_WORD, OPS_NONE, RC_NONE, RC_NONE, RC_DI, 0, NO_CODES },
    /* CE FROM_ES         */ { 0, 0, OPF_NO_CODE | OPF_NO_VALUE, OPS_WORD, OPS_NONE, RC_NONE, RC_NONE, RC_ES, 0, NO_CODES },
    /* CF REP             */ { "rep", 1, 0, OPS_NONE, OPS_NONE, NO_REGISTERS, 0, 0x00F3, 0x0000, 0x0000 },
    /* D0 REPZ            */ { "repz", 1, 0, OPS_NONE, OPS_NONE, NO_REGISTERS, 0, 0x00F3, 0x0000, 0x0000 },
    /* D1 REPNZ           */ { "repnz", 1, 0, OPS_NONE, OPS_NONE, NO_REGISTERS, 0, 0x00F2, 0x0000, 0x0000 },
    /* D2 SCASB           */ { "scasb", 1, 0, OPS_NONE, OPS_NONE, NO_REGISTERS, 0, 0x00AE, 0x0000, 0x0000 },
    /* D3 MOVSB           */ { "movsb", 1, 0, OPS_NONE, OPS_NONE, NO_REGISTERS, 0, 0x00A4, 0x0000, 0x0000 },
    /* D4 MOVSW           */ { "movsw", 1, 0, OPS_NONE, OPS_NONE, NO_REGISTERS, 0, 0x00A5, 0x0000, 0x0000 },
    /* D5 CMPSB           */ { "cmpsb", 1, 0, OPS_NONE, OPS_NONE, NO_REGISTERS, 0, 0x00A6, 0x0000, 0x0000 },
    /* D6 STOSB           */ { "stosb", 1, 0, OPS_NONE, OPS_NONE, NO_REGISTERS, 0, 0x00AA, 0x0000, 0x0000 },
    /* D7 STOSW           */ { "stosw", 1, 0, OPS_NONE, OPS_NONE, NO_REGISTERS, 0, 0x00AB, 0x0000, 0x0000 },
    /* D8 STD             */ { "std", 0, 0, OPS_NONE, OPS_NONE, NO_REGISTERS, 0, 0x00FD, 0x0000, 0x0000 },
    /* D9 CLD             */ { "cld", 0, 0, OPS_NONE, OPS_NONE, NO_REGISTERS, 0, 0x00FC, 0x0000, 0x0000 },
    /* DA ROL_W           */ { "rol", -2, OPF_RESULT_IN_LEFT | OPF_BOTH_OPS, OPS_WORD, OPS_WORD, RC_WORD_NOT_CX, RC_CL, RC_WORD, 0, 0x0000, 0x0001, 0x0000 },
    /* DB ROR_W           */ { "ror", -2, OPF_RESULT_IN_LEFT | OPF_BOTH_OPS, OPS_WORD, OPS_WORD, RC_WORD_NOT_CX, RC_CL, RC_WORD, 0, 0x0000, 0x0001, 0x0008 },
    /* DC FABS            */ { "fabs", 3, OPF_FPU | OPF_BOTH_OPS, OPS_LDBL, OPS_LDBL, NO_REGISTERS, 0, 0xE1D9, 0x0000, 0x0000 },
};

/* the registers of each class, RC_..., as masks */
unsigned CLASS_REGISTERS[] = {
    0x0000, /* RC_NONE */
    0x0001, /* RC_AL */
    0x0002, /* RC_AH */
    0x0004, /* RC_DL */
    0x0008, /* RC_DH */
    0x0010, /* RC_BL */
    0x0020, /* RC_BH */
    0x0040, /* RC_CL */
    0x0080, /* RC_CH */
    0x0001, /* RC_AX */
    0x0755, /* RC_WORD */
    0x0004, /* RC_DX */
    0x00FF, /* RC_BYTE */
    0x0010, /* RC_BX */
    0x0310, /* RC_BX_SI_DI */
    0x0040, /* RC_CX */
    0xFF55, /* RC_ANY */
    0x0100, /* RC_SI */
    0x0200, /* RC_DI */
    0x0400, /* RC_BP */
    0x0800, /* RC_SP */
    0x1000, /* RC_ES */
    0x2000, /* RC_DS */
    0x4000, /* RC_CS */
    0x8000, /* RC_SS */
    0x0754, /* RC_WORD_NOT_AX */
    0x0750, /* RC_WORD_NOT_AX_DX */
    0x00FC, /* RC_BYTE_NOT_AX */
    0x00F0, /* RC_BYTE_NOT_AX_DX */
    0x0715, /* RC_WORD_NOT_CX */
    0x003F, /* RC_BYTE_NOT_CX */
    0x0055, /* RC_WORD_WITH_BYTES */
    0x0300, /* RC_SI_DI */
    0xB000, /* RC_SEGMENT */
};

/* whether a class has words */
byte CLASS_IS_WORD[] = {
    0, 0, 0, 0, 0, 0, 0, 0, 0,   /* from RC_NONE on */
    1, 1, 1, 0, 1, 1, 1, 1, 1,   /* from RC_AX on */
    1, 1, 1, 1, 1, 1, 1, 1, 1,   /* from RC_DI on */
    0, 0, 1, 0, 1, 1, 1,   /* from RC_BYTE_NOT_AX on */
};

/* what an operation destroys, as masks; see DESTROYS_... */
unsigned REGISTER_SETS[] = {
    0x0000,     /* nothing */
    0x0004,     /* DX */
    0x0001,     /* AX */
    0x1055,     /* AX DX BX CX ES */
    0x0001,     /* AX */
    0x0010,     /* BX */
};

/* the first operation of the family of an operator, EOP_... */
byte OPCODE_BASE_BY_OPERATOR[] = {
    0,               /* ERROR */
    OP_VAR_B,        /* SYMBOL */
    OP_CONST_B,      /* CONST */
    0,               /* REAL_CONST */
    0,               /* MEMBER_PTR_CONST */
    0,               /* REGISTER */
    OP_VAR_B,        /* PARAM */
    OP_VAR_B,        /* AUTO */
    OP_VAR_B,        /* ELLIPSIS */
    OP_ADD_B,        /* ADD */
    OP_SUB_B,        /* SUB */
    OP_IMUL_B,       /* MUL */
    OP_IDIV_B,       /* DIV */
    OP_IMOD_B,       /* MOD */
    OP_SHL_B,        /* SHL */
    OP_SHR_B,        /* SHR */
    OP_AND_B,        /* AND */
    OP_OR_B,         /* OR */
    OP_XOR_B,        /* XOR */
    OP_MOV_B,        /* ASSIGN */
    OP_ADD_B,        /* ADD_ASSIGN */
    OP_SUB_B,        /* SUB_ASSIGN */
    OP_IMUL_B,       /* MUL_ASSIGN */
    OP_IDIV_B,       /* DIV_ASSIGN */
    OP_IMOD_B,       /* MOD_ASSIGN */
    OP_SHL_B,        /* SHL_ASSIGN */
    OP_SHR_B,        /* SHR_ASSIGN */
    OP_AND_B,        /* AND_ASSIGN */
    OP_OR_B,         /* OR_ASSIGN */
    OP_XOR_B,        /* XOR_ASSIGN */
    0,               /* EQ */
    0,               /* NE */
    0,               /* GT */
    0,               /* LT */
    0,               /* GE */
    0,               /* LE */
    OP_ADD_B,        /* POSTINC */
    OP_SUB_B,        /* POSTDEC */
    0,               /* QUESTION */
    0,               /* COLON */
    0,               /* ANDAND */
    0,               /* OROR */
    0,               /* POST_UPDATE */
    0,               /* COMMA */
    0,               /* LIST */
    OP_SUB_B,        /* PTR_DIFF */
    OP_ADD_B,        /* FAR_ADDR */
    0,               /* DOT_STAR */
    0,               /* ARROW_STAR */
    0,               /* PLUS */
    OP_NEG_B,        /* NEG */
    OP_NOT_B,        /* COMPL */
    0,               /* NOT */
    OP_MEM_B,        /* DEREF */
    0,               /* ADDR */
    0,               /* BASED_DEREF */
    0,               /* ARROW */
    0,               /* INDEX */
    0,               /* 3A */
    0,               /* CAST */
    0,               /* CALL */
    0,               /* MEMBER_PTR_CALL */
    0,               /* VIRTUAL_CALL */
    0,               /* BITFIELD */
};

/* what has to be added for the kind of the operand, TK_...: for operands in memory and constants */
byte LEAF_OPCODE_KIND_OFFSET[] = {
    0, 0, 0, 1, 1, 1,   /* UNDEFINED, CHAR, UCHAR, SHORT, USHORT, INT */
    1, 2, 2, 3, 4, 5,   /* UINT, LONG, ULONG, FLOAT, DOUBLE, LDOUBLE */
    1, 1, 1, 2, 2, 0,   /* VOID, NEAR_PTR, SEG_PTR, FAR_PTR, HUGE_PTR, ARRAY */
    1, 1, 1, 1,   /* FUNCTION, STRUCT, ENUM, MEMBER_PTR */
};

/* and for the other operators */
byte OPER_OPCODE_KIND_OFFSET[] = {
    0, 0, 0, 1, 1, 1,   /* UNDEFINED, CHAR, UCHAR, SHORT, USHORT, INT */
    1, 1, 1, 2, 3, 4,   /* UINT, LONG, ULONG, FLOAT, DOUBLE, LDOUBLE */
    1, 1, 1, 1, 1, 0,   /* VOID, NEAR_PTR, SEG_PTR, FAR_PTR, HUGE_PTR, ARRAY */
    1, 1, 1, 1,   /* FUNCTION, STRUCT, ENUM, MEMBER_PTR */
};
