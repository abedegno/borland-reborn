/* segment: 19 at 1EA8 */
/* PROMOTE.C: the kinds that become another one in an expression */
#include "TREES.H"
#include "CPP.H"

/* by kind; 0 is no change */
int PROMOTED_KINDS[TK_TEMPLATE_PARAM + 1] = {
    0,
    TK_INT, TK_INT, TK_INT, TK_UINT,                                /* char, unsigned char, short, unsigned short */
    0, 0, 0, 0, 0, 0, 0,
    TK_INT                                                          /* void */
};
