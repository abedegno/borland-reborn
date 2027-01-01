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
extern struct Operand THIRD_ASM_OPERAND;        /* 8709: the register that IMUL by a constant leaves its value in */
extern struct Operand SECOND_OPERAND, FIRST_OPERAND;    /* 86FE, 86F3 */
extern struct Operand DEFERRED_OPERAND;         /* 86E8: with ES_LOAD_DEFERRED */

/* writes an instruction as code or as text */
extern void (far pascal *EMIT_INSTRUCTION)(int insn);           /* 843E */

extern unsigned CURRENT_OPERATION;      /* 81D5: the number of the one whose code is made */
#define LOCALS_SIZE     (int) CODE_FUNCTION.locals_size
#define PARAMS_SIZE     (int) CODE_FUNCTION.params_size

#endif
