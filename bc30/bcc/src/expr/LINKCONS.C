/* in BCC: 48 at 14DE */
/* LINKCONS.C: one question about expressions. (It stands between an assembler module and SEGNAMES.C, neither of which it has
   anything to do with, so that it is taken for a file of its own.) */
#include "TREES.H"
#include "CPP.H"

/* whether the value becomes data: a number, or the address of a name, which the linker knows */
int far pascal IS_LINK_TIME_CONSTANT(EXPR value)
{
    while (value->op == EOP_CAST)
        value = value->left.expr;
    switch (value->op) {
    case EOP_ADDR:
        if (value->left.expr->op != EOP_SYMBOL)
            return 0;
    case EOP_CONST:
    case EOP_REAL_CONST:
        return 1;
    default:
        return 0;
    }
}
