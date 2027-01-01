/* in BCC: 52 at 1625 */
/* in the IDE: 132 at 1725 */
/* opts in the IDE: -K -b- */
/* CODENODE.C: makes the operations of the code of a function */
#include "CODE.H"

/* room for one operation in the five segments; its place there */
#define ADD_OPERATION(op) \
    op = TABLE_EXTEND(&OP_FLAG_WORDS, 2); \
    TABLE_EXTEND(&LEFT_OPERANDS, 2); \
    TABLE_EXTEND(&OP_REGISTERS, 2); \
    TABLE_EXTEND(&RIGHT_OPERANDS, 2); \
    TABLE_EXTEND(&OPCODES, 2)

/* appends an operation; its number. Its operands learn that they are used. */
unsigned far pascal NEW_OPERATION(int opcode, byte flags, unsigned left, unsigned right)
{
    register unsigned op;
    struct Operation near *known;

    ADD_OPERATION(op);
    OPCODE(op) = opcode;
    OP_FLAGS(op) = flags;
    known = &OPERATIONS[opcode];
    if (known->flags & OPF_STORES_LEFT)
        OP_FLAGS(left * 2) |= COPF_WRITTEN;
    if (flags & COPF_ASSIGN)
        OP_FLAGS(left * 2) |= COPF_FOLDED;
    if (!(known->flags & OPF_NO_USE))
        if (OPCODE(op) != OP_LINE) {
            if (left)
                OP_FLAGS(left * 2) |= COPF_USED;
            if (right)
                OP_FLAGS(right * 2) |= COPF_USED;
        }
    OP_REGISTER(op) = 0;
    LEFT(op) = left;
    RIGHT(op) = right;
    return NEXT_OPERATION++;
}

/* a variable of one word that is read as two, or with an offset, cannot be in a register */
#define KEEP_IN_MEMORY(variable, opcode, offset) \
    if ((VARIABLE(variable, kind) == TK_FAR_PTR || VARIABLE(variable, kind) == TK_HUGE_PTR || \
         VARIABLE(variable, kind) == TK_LONG || VARIABLE(variable, kind) == TK_ULONG) && \
        ((opcode) != OP_VAR_W && (opcode) != OP_VAR_W_HIGH || (offset) & 1)) \
        VARIABLE(variable, flags) |= VARF_IN_MEMORY

/* an operation with a variable, and an offset in it */
unsigned far pascal NEW_VARIABLE_OPERATION(int opcode, SYMBOL symbol, unsigned offset, byte flags)
{
    register unsigned op;
    register unsigned variable;

    ADD_OPERATION(op);
    OPCODE(op) = opcode;
    OP_FLAGS(op) = 0;
    OP_REGISTER(op) = 0;
    variable = FIND_OR_ADD_VARIABLE(symbol, 0, flags);
    LEFT(op) = variable;
    RIGHT(op) = offset;
    KEEP_IN_MEMORY(variable, opcode, offset);
    return NEXT_OPERATION++;
}

/* the same with a variable whose place is known */
unsigned far pascal NEW_KNOWN_VARIABLE_OPERATION(int opcode, unsigned variable, unsigned offset)
{
    unsigned op;

    ADD_OPERATION(op);
    OPCODE(op) = opcode;
    OP_FLAGS(op) = 0;
    OP_REGISTER(op) = 0;
    LEFT(op) = variable;
    RIGHT(op) = offset;
    KEEP_IN_MEMORY(variable, opcode, offset);
    return NEXT_OPERATION++;
}

/* an operation with a constant. The shift goes the wrong way and is one of an int, so the high word is lost
   (only read in the code). */
unsigned far pascal NEW_CONSTANT_OPERATION(int opcode, long value)
{
    register unsigned op;

    ADD_OPERATION(op);
    OPCODE(op) = opcode;
    OP_FLAGS(op) = 0;
    OP_REGISTER(op) = 0;
    LEFT(op) = value;
    RIGHT(op) = (unsigned) value << 16;
    return NEXT_OPERATION++;
}

/* what the code of a chain of blocks does with the variables: reads them, writes them, or needs them in memory */
void far pascal MARK_VARIABLE_ACCESS(unsigned block)
{
    register unsigned op;
    register unsigned count;

    while (block) {
        if (BLOCK(block, kind) == BLOCK_CODE || BLOCK(block, kind) == BLOCK_SWITCH) {
            op = BLOCK(block, first) * 2;
            count = BLOCK(block, count);
            while (count) {
                unsigned long flags = OPERATIONS[OPCODE(op)].flags;

                if ((OPERATIONS[OPCODE(op)].flags & (OPF_VARIABLE | OPF_CALL)) == OPF_VARIABLE &&
                    KIND_FLAGS[VARIABLE(LEFT(op), kind)] & KF_REAL &&
                    OPCODE(op) >= OP_VAR_B && OPCODE(op) <= OP_VAR_W_HIGH)
                    VARIABLE(LEFT(op), flags) |= VARF_IN_MEMORY;
                if (flags & OPF_VARIABLE)
                    if (flags & OPF_NO_OPERANDS)
                        VARIABLE(LEFT(op), flags) |= 0x30 | VARF_IN_MEMORY;
                    else if (OP_FLAGS(op) & COPF_WRITTEN)
                        VARIABLE(LEFT(op), flags) |= VARF_ASSIGNED;
                count--;
                op += 2;
            }
        }
        block = BLOCK(block, next);
    }
}
