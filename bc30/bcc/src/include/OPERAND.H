/* OPERAND.H: the operands of a machine instruction, between EMITINSN.C and what writes the instruction (ASMCODE.C, ASMTEXT.C) */
#ifndef OPERAND_H
#define OPERAND_H
#include "CODE.H"

struct Operand {
    int kind;                           /* OPK_... */
    signed char segment, index, base;   /* 2h: registers, NO_REGISTER for none; 'base' is also the register of OPK_REGISTER */
    int value;                          /* 5h: a displacement or a constant */
    SYMBOL symbol;                      /* 7h */
};
#define NO_REGISTER     -1
extern struct Operand FIRST_OPERAND, SECOND_OPERAND;    /* 86F3, 86FE */
extern struct Operand THIRD_ASM_OPERAND;        /* 8709: the register that IMUL by a constant leaves its value in */
extern struct Operand DEFERRED_OPERAND;          /* 86E8: with ES_LOAD_DEFERRED */
extern char ES_LOAD_DEFERRED;               /* 839D: a MOV ES,memory has not been written yet; it may become LES */
extern char FWAIT_PENDING;              /* 839C: nor has an FWAIT */

/* writes an instruction as code or as text */
extern void (far pascal *EMIT_INSTRUCTION)(int insn);           /* 843E */

extern unsigned CURRENT_OPERATION;      /* 81D5: the number of the one whose code is made */
extern int SP_OFFSET;                 /* 83A4: bytes that are pushed at this place */
extern int LOCALS_SIZE;                 /* 8120 */
extern int PARAMS_SIZE;                 /* 8122 */
extern int PARAMS_OFFSET;               /* 839A: of the first parameter, from BP */
extern int PUSHED_REGISTERS_SIZE;        /* 83A2: bytes of the registers that were pushed behind the variables */

/* for the debugger: where in the code of the function a register holds a variable */
struct Lifetime {
    unsigned variable;
    unsigned start, end;                /* FFFFh while the instruction there is not written yet */
};
extern struct Table REGISTER_DATA;          /* 80B2 */
#endif
