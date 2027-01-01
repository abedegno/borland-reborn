/* in BCC: 53 at 1DA3 */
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

/* Classes of registers, as in OPERATIONS. Class 10 is that of an address; here it becomes the one that fits the operation
   'op' (0 for none), which is the address. */
#define CLASS_ADDRESS   10
#define CLASS_SI_DI     13
#define CLASS_INDEX     14
#define CLASS_IN_FRAME  32

unsigned far pascal REFINE_ADDRESS_CLASS(unsigned regclass, unsigned op)
{
    register unsigned place;            /* of the parts of op */
    byte reg;

    if (regclass != CLASS_ADDRESS)
        return regclass;
    if (op == 0)
        return CLASS_INDEX;
    place = op << 1;
    if (OPCODE(place) == OP_VAR_W) {
        if (VARIABLE(LEFT(place), flags) & VARF_IN_REGISTER) {
            reg = VARIABLE(LEFT(place), register_);
            if (reg == REG_SI || reg == REG_DI)
                return CLASS_SI_DI;
            return CLASS_INDEX;
        }
    }
    if (OPCODE(place) == OP_REG_W) {
        reg = LEFT(place);
        if (reg == REG_SI || reg == REG_DI)
            return CLASS_SI_DI;
    }
    if (OPCODE(place) == OP_VAR_ADDRESS) {
        if (VARIABLE(LEFT(place), storage) == SC_AUTO || VARIABLE(LEFT(place), storage) == SC_PARAM)
            return CLASS_IN_FRAME;
    }
    return CLASS_INDEX;
}
