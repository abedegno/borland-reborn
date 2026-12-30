/* target: ovr147_C216UNIT */
/* Role: code-node allocators. Entry points: NEW_CODE_NODE, NEW_VARIABLE_NODE,
   NEW_PLAIN_CODE_NODE, NEW_CONSTANT_NODE, MARK_VARIABLE_ACCESS. Map of all sources:
   docs/SOURCE-MAP.md. */
/* opts: -mm -G -O -Z -p -Y */
/* Overview: allocators for code ops, the back end's intermediate code. Each op takes one
   4-byte record in CODE_OP_POOL_SEG (opcode, COP_FLAGS, COP_REGISTER, COP_REG_CLASS) and
   one 4-byte record at the same offset in CODE_OPERAND_POOL_SEG (two operand words), and
   is named by its number: record offset = number*4. Numbers come from CODE_OP_NEXT_INDEX,
   which INIT_FUNCTION_STATE resets to 1 for each function, so the ops of a function are
   numbered in the order they are generated and a flow block (FLOWBLK.C) owns the run
   CNODE_FIRST_OP .. CNODE_FIRST_OP+CNODE_OP_COUNT-1. POOL_ALLOC is passed the two pool
   states (CODE_OP_POOL_SEG, CODE_OPERAND_POOL_SEG) as far addresses made from DS.
   The four allocators differ only in how they fill the operand words: NEW_CODE_NODE takes
   two op numbers and also sets usage flags on those operands from the op's
   CODE_OP_INFO_TABLE entry; NEW_VARIABLE_NODE stores a variable-table entry; the other two
   store raw words. Writing the word at COP_REGISTER clears both COP_REGISTER and
   COP_REG_CLASS. MARK_VARIABLE_ACCESS runs over finished block chains and records in each
   variable's VAR_FLAGS how its leaf ops use it.
   Table flags used (the long at CODE_OP_INFO_TABLE+op*19): OPF_VARIABLE, OPF_STORES_LEFT,
   OPF_NO_USE, and OPF_NO_OPERANDS, which on a variable leaf probably means that the op
   takes the variable's address. */
#include <dos.h>
#include "DATA.H"
#include "OPCODE.H"
#include "POOL.H"


extern unsigned int far pascal POOL_ALLOC(char far *, unsigned int);

/* NEW_CODE_NODE: appends op 'opcode' with COP_FLAGS 'flags' and operands 'left' and
   'right' (op numbers, 0 for none); returns the new op number. Side effects on the operand
   ops: COPF_WRITTEN on 'left' when the op writes its left operand (OPF_STORES_LEFT),
   COPF_FOLDED on 'left' when 'flags' has COPF_ASSIGN, and COPF_USED on both operands
   unless the op has OPF_NO_USE or is OP_LINE. */
unsigned int far pascal NEW_CODE_NODE(unsigned int opcode, unsigned char flags,
                                      register unsigned int left, unsigned int right)
{
    register unsigned int op;
    unsigned char near *description;

        op = POOL_ALLOC((char far *)MK_FP(_DS, (unsigned)&CODE_OP_POOL_SEG), 4);
    POOL_ALLOC((char far *)MK_FP(_DS, (unsigned)&CODE_OPERAND_POOL_SEG), 4);
    *((unsigned char far *)MK_FP(CODE_OP_POOL_SEG, op)) = opcode;
    *((unsigned char far *)MK_FP(CODE_OP_POOL_SEG, op + COP_FLAGS)) = flags;
    description = CODE_OP_INFO_TABLE - OP_INFO_FLAGS + opcode * OP_INFO_SIZE;
    if (*((unsigned long near *)(description + OP_INFO_FLAGS)) & OPF_STORES_LEFT)
        *((unsigned char far *)MK_FP(CODE_OP_POOL_SEG, left * 4 + COP_FLAGS)) |= COPF_WRITTEN;
    if (flags & COPF_ASSIGN) {
        *((unsigned char far *)MK_FP(CODE_OP_POOL_SEG, left * 4 + COP_FLAGS)) |= COPF_FOLDED;
    }
    if ((*((unsigned long near *)(description + OP_INFO_FLAGS)) & OPF_NO_USE) == 0) {
        if (*((unsigned char far *)MK_FP(CODE_OP_POOL_SEG, op)) != OP_LINE) {
            if (left)
                *((unsigned char far *)MK_FP(CODE_OP_POOL_SEG, left * 4 + COP_FLAGS)) |= COPF_USED;
            if (right) {
                *((unsigned char far *)MK_FP(CODE_OP_POOL_SEG, right * 4 + COP_FLAGS)) |= COPF_USED;
            }
        }
    }
    *((unsigned int far *)MK_FP(CODE_OP_POOL_SEG, op + COP_REGISTER)) = 0;
    *((unsigned int far *)MK_FP(CODE_OPERAND_POOL_SEG, op)) = left;
    *((unsigned int far *)MK_FP(CODE_OPERAND_POOL_SEG, op + OPND_RIGHT)) = right;
    _AX = CODE_OP_NEXT_INDEX;
    CODE_OP_NEXT_INDEX++;
    return _AX;
}


extern unsigned int far pascal POOL_ALLOC(char far *state, unsigned int size);
extern unsigned int far pascal FIND_OR_ADD_VARIABLE(unsigned int symbol,
    unsigned char kind, unsigned char flags);

/* NEW_VARIABLE_NODE: appends leaf op 'opcode' whose left operand is the variable-table entry
   FIND_OR_ADD_VARIABLE returns for symbol 'symbol' (with 'flags' as its flags) and whose
   right operand is 'offset', an offset from the variable's address (EMIT_FLOAT_CONSTANT
   passes the place of a constant in the literal pool); returns the op number. */
unsigned int far pascal NEW_VARIABLE_NODE(unsigned char opcode,
                                     unsigned int symbol, unsigned int offset,
                                     unsigned int flags)
{
    register unsigned int op;
    unsigned int result;

    op = POOL_ALLOC((char far *)MK_FP(_DS, (unsigned)&CODE_OP_POOL_SEG), 4);
    POOL_ALLOC((char far *)MK_FP(_DS, (unsigned)&CODE_OPERAND_POOL_SEG), 4);
    *((unsigned char far *)MK_FP(CODE_OP_POOL_SEG, op)) = opcode;
    *((unsigned char far *)MK_FP(CODE_OP_POOL_SEG, op + COP_FLAGS)) = 0;
    *((unsigned int far *)MK_FP(CODE_OP_POOL_SEG, op + COP_REGISTER)) = 0;
    result = FIND_OR_ADD_VARIABLE(symbol, 0, flags);
    *((unsigned int far *)MK_FP(CODE_OPERAND_POOL_SEG, op)) = result;
    *((unsigned int far *)MK_FP(CODE_OPERAND_POOL_SEG, op + OPND_RIGHT)) = offset;
    _AX = CODE_OP_NEXT_INDEX;
    CODE_OP_NEXT_INDEX++;
    return _AX;
}


/* NEW_PLAIN_CODE_NODE: appends op 'opcode' with the raw operand words 'left' and
   'right' and no flag side effects; returns the op number. */
unsigned int far pascal NEW_PLAIN_CODE_NODE(unsigned char opcode,
                                     unsigned int left, unsigned int right)
{
    register unsigned int op;
    op = POOL_ALLOC((char far *)MK_FP(_DS, (unsigned)&CODE_OP_POOL_SEG), 4);
    POOL_ALLOC((char far *)MK_FP(_DS, (unsigned)&CODE_OPERAND_POOL_SEG), 4);
    *((unsigned char far *)MK_FP(CODE_OP_POOL_SEG, op)) = opcode;
    *((unsigned char far *)MK_FP(CODE_OP_POOL_SEG, op + COP_FLAGS)) = 0;
    *((unsigned int far *)MK_FP(CODE_OP_POOL_SEG, op + COP_REGISTER)) = 0;
    *((unsigned int far *)MK_FP(CODE_OPERAND_POOL_SEG, op)) = left;
    *((unsigned int far *)MK_FP(CODE_OPERAND_POOL_SEG, op + OPND_RIGHT)) = right;
    _AX = CODE_OP_NEXT_INDEX;
    CODE_OP_NEXT_INDEX++;
    return _AX;
}


/* NEW_CONSTANT_NODE: appends op 'opcode' carrying a long constant. Callers pass a long (see
   the prototypes in SAVEREGS.C, NEW_CONSTANT_NODE(unsigned int,long)); in this pascal
   definition the long arrives as two words, 'high' and 'low',
   and they are stored so the long reads back little-endian at OPND_CONST_VALUE. Returns the
   op number. */
unsigned int far pascal NEW_CONSTANT_NODE(unsigned char opcode,
                                     unsigned int high, unsigned int low)
{
    register unsigned int op;
    op = POOL_ALLOC((char far *)MK_FP(_DS, (unsigned)&CODE_OP_POOL_SEG), 4);
    POOL_ALLOC((char far *)MK_FP(_DS, (unsigned)&CODE_OPERAND_POOL_SEG), 4);
    *((unsigned char far *)MK_FP(CODE_OP_POOL_SEG, op)) = opcode;
    *((unsigned char far *)MK_FP(CODE_OP_POOL_SEG, op + COP_FLAGS)) = 0;
    *((unsigned int far *)MK_FP(CODE_OP_POOL_SEG, op + COP_REGISTER)) = 0;
    _ES = CODE_OPERAND_POOL_SEG;
    _AX = high;
    _DX = low;
    *((unsigned int far *)MK_FP(_ES, op + OPND_RIGHT)) = _AX;
    *((unsigned int far *)MK_FP(_ES, op)) = _DX;
    _AX = CODE_OP_NEXT_INDEX;
    CODE_OP_NEXT_INDEX++;
    return _AX;
}


extern unsigned int FLOW_BLOCK_POOL_SEG;
extern unsigned int VARIABLE_TABLE_SEG;


/* MARK_VARIABLE_ACCESS: walks the block chain starting at 'list' (through CNODE_NEXT) and,
   for each variable leaf op in a code block or switch block, sets bits in the variable's
   VAR_FLAGS: 0x30 and VARF_IN_MEMORY when the op probably takes its address
   (OPF_NO_OPERANDS), else 0x20 when the op is written to (COPF_WRITTEN), else 0x40 for a
   read. Called by SPLICE_BLOCK_CHAIN and APPEND_BLOCK_CHAIN (FLOWBLK.C) as
   chains join the function's block list. */
void far pascal MARK_VARIABLE_ACCESS(register unsigned int list)
{
    unsigned long attributes;
    register unsigned int cursor, count;

    while (list) {
        if (CNODE_W(list, CNODE_KIND) == BLOCK_CODE || CNODE_W(list, CNODE_KIND) == BLOCK_SWITCH) {
            cursor = CNODE_W(list, CNODE_FIRST_OP) * 4;
            for (count = CNODE_W(list, CNODE_OP_COUNT); count; count--, cursor += 4) {
                attributes = *((unsigned long near *)(CODE_OP_INFO_TABLE +
                    COP_B(cursor, COP_OPCODE) * OP_INFO_SIZE));
                if ((attributes & OPF_VARIABLE) == 0) continue;
                if (attributes & OPF_NO_OPERANDS)
                    VAR_B(OPND_W(cursor, OPND_LEFT), VAR_FLAGS) |= 0x30|VARF_IN_MEMORY;
                else if (COP_B(cursor, COP_FLAGS) & COPF_WRITTEN)
                    VAR_B(OPND_W(cursor, OPND_LEFT), VAR_FLAGS) |= 0x20;
                else
                    VAR_B(OPND_W(cursor, OPND_LEFT), VAR_FLAGS) |= 0x40;
            }
        }
        list = CNODE_W(list, CNODE_NEXT);
    }
}
