/* target: ovr176_C223UNIT */
/* Role: code generation: maps an expression node to its code operation number through
   tables by operator and value kind; makes the register class of an address operand
   more precise. Entry points:
   CODE_OP_FOR_NODE. Map of all sources: docs/SOURCE-MAP.md. */
/* opts: -mm -G -O -Z -p -Y */
/* Overview: two table lookups of the code generator. CODE_OP_FOR_NODE picks the code op
   for an expression node: code ops come in families, one per expression operator, with
   one member per value type, so the op is OPCODE_BASE_BY_OPERATOR[operator] plus an offset
   by the node's value kind (EXPR_KIND) from LEAF_OPCODE_KIND_OFFSET (leaves: operators up
   to EOP_ELLIPSIS, and EOP_DEREF) or OPER_OPCODE_KIND_OFFSET (operators). Note that
   OPCODE_BASE_BY_OPERATOR is indexed by operator, not by kind. REFINE_ADDRESS_CLASS is
   called by the register allocator (REGALLOC.C, through REFINE_KIND_10_OPERAND_STUB) to
   make register class 10 of an operand more precise. The _DI/_CX/_DL register code
   and the '_DL=_DL' line are shapes kept for byte matching. */
#include "VERSION.H"
#include <dos.h>
#include "DATA.H"
#include "EXPROP.H"
#include "OPCODE.H"
#include "SYMCLASS.H"
#include "POOL.H"


extern unsigned int EXPR_POOL_SEG;

/* CODE_OP_FOR_NODE: returns the code op number for expression node 'value' (operator
   EXPR_OP, value kind EXPR_KIND). Used by the expression generators (CGEXPR.C, CGOPER.C,
   SAVEREGS.C and others) before building the op with NEW_CODE_NODE. */
unsigned int far pascal CODE_OP_FOR_NODE(unsigned int value)
{
#ifdef TC101
    register unsigned int expr_op,kind;
    expr_op=((unsigned int far *)MK_FP(EXPR_POOL_SEG,value))[EXPR_OP/2];
    kind=((unsigned int far *)MK_FP(EXPR_POOL_SEG,value))[EXPR_KIND/2];
#else
    register unsigned int expr_op,node;
    unsigned int kind;
    node=value;
    expr_op=((unsigned int far *)MK_FP(EXPR_POOL_SEG,node))[EXPR_OP/2];
    kind=((unsigned int far *)MK_FP(EXPR_POOL_SEG,node))[EXPR_KIND/2];
#endif
    if((int)expr_op<=EOP_ELLIPSIS || expr_op==EOP_DEREF)
        return OPCODE_BASE_BY_OPERATOR[expr_op]+LEAF_OPCODE_KIND_OFFSET[kind];
    else
        return OPCODE_BASE_BY_OPERATOR[expr_op]+OPER_OPCODE_KIND_OFFSET[kind];
}


extern unsigned int VARIABLE_TABLE_SEG;
/* REFINE_ADDRESS_CLASS: 'kind' is an operand's register class from the op table and
   'value' the operand op number. Classes other than 10 come back unchanged. For class 10
   (probably 'an address register') the result depends on what the operand is: 13 when it
   is already in SI or DI (a register variable read by OP_VAR_W, or OP_REG_W; probably the
   index-register class), 32 when it is the address (OP_VAR_ADDRESS) of an auto or a
   parameter, otherwise 14; 14 also for a register variable in another register and for
   no operand. */
#ifdef TC101
STATIC_20 unsigned int far pascal REFINE_ADDRESS_CLASS(unsigned int kind,unsigned int value)
#else
STATIC_20 unsigned int far pascal REFINE_ADDRESS_CLASS(register unsigned int kind,unsigned int value)
#endif
{
    register unsigned int op;
    if(kind!=10) return kind;
    if(value==0) return 14;
    op=value<<2;
    if(COP_B(op,COP_OPCODE)==OP_VAR_W) {
        if(VAR_B(OPND_W(op,OPND_VARIABLE),VAR_FLAGS)&VARF_IN_REGISTER) {
            _AL=VAR_B(OPND_W(op,OPND_VARIABLE),VAR_REGISTER);_DL=_AL;
            if(_DL==REG_SI || _DL==REG_DI) return 13;
            /* match: keeps the separate way to the fallback; makes no instruction */
            _DL=_DL;
            return 14;
        }
    }
    if(COP_B(op,COP_OPCODE)==OP_REG_W) {
        _AL=OPND_B(op,OPND_REGISTER);_DL=_AL;
        if(_DL==REG_SI || _DL==REG_DI) return 13;
    }
    if(COP_B(op,COP_OPCODE)==OP_VAR_ADDRESS) {
        if(VAR_B(OPND_W(op,OPND_VARIABLE),VAR_SYMBOL_KIND)==SC_AUTO ||
           VAR_B(OPND_W(op,OPND_VARIABLE),VAR_SYMBOL_KIND)==SC_PARAM)
            return 32;
    }
fallback:
    return 14;
}

#ifdef TC101
/* Only 1.01 has these two, and nothing calls them. */

/* HIGHEST_BIT: the highest bit set in 'mask' as a mask, 0 for no bit. */
unsigned int far pascal HIGHEST_BIT(unsigned int mask)
{
    register unsigned int copy = mask;
    register unsigned int bit;

    if (copy == 0) return copy;
    for (bit = 0x8000; ; bit >>= 1)
        if (bit & copy) return bit;
}

/* LOWEST_BIT: the lowest bit set in 'mask' as a mask, 0 for no bit. */
unsigned int far pascal LOWEST_BIT(unsigned int mask)
{
    register unsigned int copy = mask;
    register unsigned int bit;

    if (copy == 0) return copy;
    for (bit = 1; ; bit <<= 1)
        if (bit & copy) return bit;
}
#endif
