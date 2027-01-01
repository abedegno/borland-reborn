/* in BCC: 53 at 1DA3 */
/* in the IDE: 134 at 028E */
/* opts in the IDE: -K -b- */
/* CODEOP.C: the operation for a node of an expression, and the registers that an address can be in */
#include "CODE.H"
#include "SYMCLASS.H"

/* The operations stand in families, one for an operator, with a member for each size. These are in the file of OPERATIONS. */
extern byte OPCODE_BASE_BY_OPERATOR[];      /* 4F35, by EOP_... */
extern byte LEAF_OPCODE_KIND_OFFSET[];      /* 4F75, by TK_...: for a value in memory or a constant */
extern byte OPER_OPCODE_KIND_OFFSET[];  /* 4F8B, for the others */

unsigned far pascal CODE_OP_FOR_NODE(EXPR node)
{
    register int op = node->op;
    register int kind = node->kind;

    if (op <= EOP_ELLIPSIS || op == EOP_DEREF)
        return OPCODE_BASE_BY_OPERATOR[op] + LEAF_OPCODE_KIND_OFFSET[kind];
    else
        return OPCODE_BASE_BY_OPERATOR[op] + OPER_OPCODE_KIND_OFFSET[kind];
}

/* RC_WORD is the class of an address; here it becomes the one that fits beside the operation 'op' (0 for none), which is the other
   part of the address. SI and DI go together only with BX, and BP only with SI or DI. */

unsigned far pascal REFINE_ADDRESS_CLASS(unsigned regclass, unsigned op)
{
    register unsigned place;            /* of the parts of op */
    byte reg;

    if (regclass != RC_WORD)
        return regclass;
    if (op == 0)
        return RC_BX_SI_DI;
    place = op << 1;
    if (OPCODE(place) == OP_VAR_W) {
        if (VARIABLE(LEFT(place), flags) & VARF_IN_REGISTER) {
            reg = VARIABLE(LEFT(place), register_);
            if (reg == REG_SI || reg == REG_DI)
                return RC_BX;
            return RC_BX_SI_DI;
        }
    }
    if (OPCODE(place) == OP_REG_W) {
        reg = LEFT(place);
        if (reg == REG_SI || reg == REG_DI)
            return RC_BX;
    }
    if (OPCODE(place) == OP_VAR_ADDRESS) {
        if (VARIABLE(LEFT(place), storage) == SC_AUTO || VARIABLE(LEFT(place), storage) == SC_PARAM)
            return RC_SI_DI;
    }
    return RC_BX_SI_DI;
}
