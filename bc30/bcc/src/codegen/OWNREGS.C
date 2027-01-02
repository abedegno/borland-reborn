/* in the IDE: 76 at 3E6E */
/* in BCC: 8 at 513A */
/* OWNREGS.C: how many registers an operator needs for itself, see OWN_REGISTERS in FLOWBLK.C */
#include "CODE.H"

/* by the class of the operator and the kind of its value, from TK_CHAR on */
signed char REGISTER_NEEDS[][TK_ENUM] = {
    { 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 },   /* no code of its own */
    { 1, 1, 1, 1, 1, 1, 2, 2, 1, 1, 1, 1, 1, 1, 2, 2, 2, 1, 1, 1 },   /* registers are enough */
    { 1, 1, 2, 2, 2, 2, 5, 5, 1, 1, 1, 1, 2, 2, 5, 5, 2, 1, 1, 2 },   /* *, /, % and shifts */
    { 5, 5, 5, 5, 5, 5, 5, 5, 5, 5, 5, 5, 5, 5, 5, 5, 5, 5, 5, 5 },   /* calls and casts */
};

/* the class of an operator, EOP_... */
signed char OPERATOR_CLASSES[] = {
    0, 0, 0, 0,   /* ERROR, SYMBOL, CONST, REAL_CONST */
    0, 0, 0, 0,   /* MEMBER_PTR_CONST, REGISTER, PARAM, AUTO */
    0, 1, 1, 2,   /* ELLIPSIS, ADD, SUB, MUL */
    2, 2, 2, 2,   /* DIV, MOD, SHL, SHR */
    1, 1, 1, 1,   /* AND, OR, XOR, ASSIGN */
    1, 1, 2, 2,   /* ADD_ASSIGN, SUB_ASSIGN, MUL_ASSIGN, DIV_ASSIGN */
    2, 2, 2, 1,   /* MOD_ASSIGN, SHL_ASSIGN, SHR_ASSIGN, AND_ASSIGN */
    1, 1, 1, 1,   /* OR_ASSIGN, XOR_ASSIGN, EQ, NE */
    1, 1, 1, 1,   /* GT, LT, GE, LE */
    1, 1, 0, 1,   /* POSTINC, POSTDEC, QUESTION, COLON */
    1, 1, 1, 0,   /* ANDAND, OROR, POST_UPDATE, COMMA */
    0, 1, 1, 0,   /* LIST, PTR_DIFF, FAR_ADDR, DOT_STAR */
    0, 1, 1, 1,   /* ARROW_STAR, PLUS, NEG, COMPL */
    1, 1, 1, 0,   /* NOT, DEREF, ADDR, BASED_DEREF */
    0, 1, 1, 3,   /* ARROW, INDEX, 3A, CAST */
    3, 3, 1,      /* CALL, MEMBER_PTR_CALL, VIRTUAL_CALL */
};
