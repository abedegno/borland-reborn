/* in the IDE: 76 at 791E */
/* segment: 19 at 1EA8 */
/* in BCC: 8 at 3470 */
/* PROMOTE.C: the kinds that become another one in an expression */
#include "TREES.H"
#include "CPP.H"

/* by kind; 0 is no change */
int PROMOTED_KINDS[TK_MEMBER_PTR + 1] = {
    0,
    TK_INT, TK_INT, TK_INT, TK_UINT,                                /* char, unsigned char, short, unsigned short */
    0, 0, 0, 0, 0, 0, 0,
    TK_INT                                                          /* void */
};

int ASM_STATEMENT_SEEN = 0;             /* the compiler sets it; nothing reads it */
