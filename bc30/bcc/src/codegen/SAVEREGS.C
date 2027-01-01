/* in BCC: 55 at 1241 */
/* SAVEREGS.C: the 8087. The first half makes operations: real arithmetic, comparisons, assignments, arguments, x++ and constants.
   The second half follows the stack of the 8087 while registers are chosen: it has eight places, and before a call the values on
   it go to variables of ten bytes, which are loaded again when their value is needed (HIST_FPU_SPILL, HIST_FPU_RELOAD). At the
   end some functions that write instructions. The name is that of version 2.0; no register is saved here. */
#include "CODE.H"
#include "RTL.H"
#include "OPTIONS.H"
#include "CPPEXPR.H"
#include "COMPILER.H"

void far pascal RTL_LDOUBLE_TO_FLOAT(void far *from, void far *to);     /* 2:346D */
void far pascal RTL_LDOUBLE_TO_DOUBLE(void far *from, void far *to);    /* 2:3538 */

static int EVAL_STACK_TOP = -1;         /* the last value on the stack of the 8087; -1 when it is empty */
static int EVAL_STACK_MAX = -1;         /* the highest one of the function (that is its number of values less one) */
static int EVAL_STACK_SPILLED = -1;     /* up to this one they are in variables */
static int FREE_SPILL_TEMP_TOP = -1;
static unsigned SCRATCH_TEMP_VARIABLE = 0;
/* the jump when the operands of a comparison have changed places */
static signed char JUMP_KIND_REMAP_TABLE[] = {
    0, -1, -1, -1, JUMP_JA, JUMP_JB, -1, -1, JUMP_JAE, JUMP_JBE, JUMP_JE, JUMP_JNE,
    -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1
};

static struct StackEntry { unsigned value, variable; } EVAL_STACK[8];
#define MAX_FREE_TEMPS  100
static unsigned FREE_SPILL_TEMPS[MAX_FREE_TEMPS];

unsigned far pascal ACQUIRE_SPILL_TEMP(void);
void far pascal RELEASE_SPILL_TEMP(unsigned variable);

/* from the operation with a long double to the one for the operand 'op': -2 for a float, -1 for a double */
static int near pascal OPERAND_KIND_OPCODE_DELTA(unsigned op)
{
    int size = OPERATIONS[OPCODE(op * 2)].result_size;

    if (size < 4)
        return 0;
    return size - 6;
}

/* the same operation with the operands changed round: FSUB and FSUBR, FDIV and FDIVR */
int far pascal SWAP_OPERAND_OPCODE(int op)
{
    if (op >= OP_FSUB_FLT && op <= OP_FSUB_LDBL || op >= OP_FDIV_FLT && op <= OP_FDIV_LDBL)
        return op + 3;
    if (op >= OP_FSUBR_FLT && op <= OP_FSUBR_LDBL || op >= OP_FDIVR_FLT && op <= OP_FDIVR_LDBL)
        return op - 3;
    return op;
}

/* an arithmetic operation with reals. What was computed last is on top of the stack, and so it must be the right operand. */
unsigned far pascal GEN_FPU_BINARY_OP(EXPR node, unsigned left, unsigned right)
{
    int op;
    unsigned swap;

    node->kind = TK_LDOUBLE;
    op = CODE_OP_FOR_NODE(node);
    if (right < left) {
        op = SWAP_OPERAND_OPCODE(op);
        swap = left;
        left = right;
        right = swap;
    }
    return NEW_OPERATION(op + OPERAND_KIND_OPCODE_DELTA(right), 0, left, right);
}

/* compares two reals and brings the result into the flags, as a comparison of unsigned numbers leaves it */
void far pascal GEN_FPU_COMPARE(unsigned left, unsigned right)
{
    NEW_OPERATION(OPERAND_KIND_OPCODE_DELTA(right) + OP_FCOMP_LDBL, 0, left, right);
    if (FLOAT_MODE == FLOAT_80287) {
        NEW_OPERATION(OP_FSTSW, COPF_ASSIGN, NEW_OPERATION(OP_REG_W, 0, REG_AX, 0), 0);
        NEW_OPERATION(OP_TO_AX, 0, NEW_OPERATION(OP_REG_W, 0, REG_AX, 0), 0);
    } else {
        NEW_OPERATION(OP_FSTSW, COPF_ASSIGN, FLOAT_TEMP_NODE(TK_SHORT, 0), 0);
        NEW_CONSTANT_OPERATION(OP_FWAIT, 0L);
        NEW_OPERATION(OP_TO_AX, 0, FLOAT_TEMP_NODE(TK_SHORT, 0), 0);
    }
    NEW_CONSTANT_OPERATION(OP_SAHF, 0L);
}

unsigned far pascal GEN_FPU_STORE(unsigned target, unsigned source)
{
    unsigned result;

    result = NEW_OPERATION(OPERAND_KIND_OPCODE_DELTA(target) + OP_FSTP_LDBL, COPF_ASSIGN, target, source);
    NEW_CONSTANT_OPERATION(OP_FWAIT, 0L);
    return result;
}

/* a real argument: makes room on the stack and stores it there. RESOLVE_STACK_BALANCE says later where that is. */
unsigned far pascal PUSH_FLOAT_ARGUMENT(EXPR node)
{
    int op;
    struct Value value;
    unsigned size;
    register unsigned result;

    op = node->kind + (OP_FSTP_FLT - TK_FLOAT);
    value = GENERATE_EXPRESSION(node, 1);
    size = TYPE_SIZE(node->type);
    NEW_CONSTANT_OPERATION(OP_DROP_ARGS, (long) -size);
    result = NEW_CONSTANT_OPERATION(OP_FLOAT_ARGUMENT, 0L);
    STACK_BALANCE_NEEDED = 1;
    result = NEW_OPERATION(op, COPF_ASSIGN, result, value.low);
    NEW_CONSTANT_OPERATION(OP_FWAIT, 0L);
    return result;
}

/* x++ and x-- with a real x. The old value stays on the stack as the result. */
#pragma argsused
unsigned far pascal GEN_FLOAT_POSTINC_DEC(EXPR node, int want_value)
{
    unsigned target, one;
    int op;
    register unsigned result;
    register unsigned copy;

    node->kind = TK_LDOUBLE;
    op = CODE_OP_FOR_NODE(node);
    node = EXPAND_COMPOUND_ASSIGN(node);
    result = GENERATE_EXPRESSION(node->right.expr->left.expr, 1).low;
    result = NEW_OPERATION(OPERAND_KIND_OPCODE_DELTA(result) + OP_FLD_LDBL, 0, 0, result);
    copy = NEW_CONSTANT_OPERATION(OP_FLD_ST, 0L);
    one = NEW_CONSTANT_OPERATION(OP_FLD1, 0L);
    copy = NEW_OPERATION(op, 0, copy, one);
    target = GENERATE_EXPRESSION(node->left.expr, 1).low;
    NEW_OPERATION(OPERAND_KIND_OPCODE_DELTA(target) + OP_FSTP_LDBL, COPF_ASSIGN, target, copy);
    return result;
}

/* whether two long doubles differ */
static int near pascal COMPARE_TEN_BYTES(byte far *first, byte far *second)
{
    int count = 10;

    while (--count >= 0) {
        if (*first != *second)
            return 1;
        first++;
        second++;
    }
    return 0;
}

/* a real constant: FLDZ, FLD1 or a variable among the strings. It becomes a float when nothing is lost. */
unsigned far pascal EMIT_FLOAT_CONSTANT(EXPR node)
{
    byte packed[10], value[10], zero[10], one[10];
    int size, kind;
    register unsigned offset;
    register int i;

    RTL_LONG_TO_LDOUBLE(0L, zero);
    if (!COMPARE_TEN_BYTES(REAL_VALUE(node), zero))
        return NEW_CONSTANT_OPERATION(OP_FLDZ, 0L);
    RTL_LONG_TO_LDOUBLE(1L, one);
    if (!COMPARE_TEN_BYTES(REAL_VALUE(node), one))
        return NEW_CONSTANT_OPERATION(OP_FLD1, 0L);
    kind = node->kind;
    RTL_MEMMOVE(packed, REAL_VALUE(node), 10);
    RTL_LDOUBLE_ROUND_TO_FLOAT(packed);
    if (!COMPARE_TEN_BYTES(packed, REAL_VALUE(node))) {
        int exponent = *(int far *) &node->w14[0];

        exponent -= 0x3FFF;
        if (exponent >= -128 && exponent <= 127)
            kind = TK_FLOAT;
    }
    RTL_MEMMOVE(value, REAL_VALUE(node), 10);
    switch (kind) {
    case TK_FLOAT:
        RTL_LDOUBLE_TO_FLOAT(value, packed);
        size = 4;
        break;
    case TK_DOUBLE:
        RTL_LDOUBLE_TO_DOUBLE(value, packed);
        size = 8;
        break;
    case TK_LDOUBLE:
        RTL_MEMMOVE(packed, REAL_VALUE(node), 10);
        size = 10;
        break;
    }
    offset = STRING_POOL_LENGTH();
    if (OPTION_ALIGN && (offset & 1)) {
        KEEP_STRING_BYTE(0);
        offset++;
    }
    for (i = 0; i < size; i++)
        KEEP_STRING_BYTE(packed[i]);
    offset = MERGE_DUPLICATE_STRING(offset);
    return NEW_VARIABLE_OPERATION(LEAF_OPCODE_KIND_OFFSET[kind] + OP_VAR_B, GET_STRING_SYMBOL(), offset, 0);
}

/* goes through the code as the registers stand now and notes for each real argument how far the stack has grown there */
void far pascal RESOLVE_STACK_BALANCE(void)
{
    unsigned block;
    register unsigned op;
    register unsigned action;
    int balance;

    if (STACK_BALANCE_NEEDED == 0)
        return;
    balance = 0;
    for (block = CODE_FUNCTION.first_block; block; ) {
        unsigned number, count;

        number = BLOCK(block, first);
        op = number * 2;
        action = BLOCK_EXTRA(block, w2);
        for (count = BLOCK(block, count); count > 0; count--) {
            while (action < REGISTER_ACTIONS.used && REGISTER_ACTION(action, operation) == number) {
                switch (REGISTER_ACTION(action, action)) {
                case HIST_PUSH:
                    balance -= 2;
                    break;
                case HIST_POP:
                    balance += 2;
                    break;
                }
                action += sizeof(struct RegisterAction);
            }
            switch (OPCODE(op)) {
            case OP_PUSHF:
                if (*(byte far *) &OP_REGISTER(op) != REG_NONE)
                    break;
                /* fall through */
            case OP_PUSH_B:
            case OP_PUSH_W:
                balance -= 2;
                break;
            case OP_POP:
                balance += 2;
                break;
            case OP_DROP_ARGS:
            case OP_ARGS_DROPPED:
                balance += (int) LEFT(op) + ((int) RIGHT(op) << 16);
                break;
            case OP_FLOAT_ARGUMENT:
                LEFT(op) = balance;
                RIGHT(op) = balance << 16;      /* probably >> was meant; nobody reads it (only read in the code) */
                break;
            }
            op += 2;
            number++;
        }
        while (action < REGISTER_ACTIONS.used && REGISTER_ACTION(action, operation) == -number) {
            switch (REGISTER_ACTION(action, action)) {
            case HIST_PUSH:
                balance -= 2;
                break;
            case HIST_POP:
                balance += 2;
                break;
            }
            action += sizeof(struct RegisterAction);
        }
        block = BLOCK(block, next);
    }
}

/* for a new function */
void far pascal RESET_TEMP_POOL(void)
{
    FPU_SLOT_MASK = 0;
    SCRATCH_TEMP_VARIABLE = 0;
    EVAL_STACK_TOP = FREE_SPILL_TEMP_TOP = EVAL_STACK_MAX = -1;
}

/* a variable of ten bytes for a value from the stack of the 8087 */
unsigned far pascal ACQUIRE_SPILL_TEMP(void)
{
    register unsigned variable;

    if (FREE_SPILL_TEMP_TOP < 0) {
        variable = FIND_OR_ADD_VARIABLE(0, TK_LDOUBLE, 0);
        VARIABLE(variable, flags) |= VARF_IN_MEMORY;
        VARIABLE(variable, use_count) = 1;
        return variable;
    } else
        return FREE_SPILL_TEMPS[FREE_SPILL_TEMP_TOP--];
}

void far pascal RELEASE_SPILL_TEMP(unsigned variable)
{
    if (FREE_SPILL_TEMP_TOP < MAX_FREE_TEMPS - 1) {
        FREE_SPILL_TEMP_TOP++;
        FREE_SPILL_TEMPS[FREE_SPILL_TEMP_TOP] = variable;
    }
}

/* the variable with which values go between the 8086 and the 8087, read as this kind. There is one in a function; it has the
   size of the largest kind that was asked for. */
unsigned far pascal FLOAT_TEMP_NODE(int kind, unsigned offset)
{
    unsigned op;

    if (!SCRATCH_TEMP_VARIABLE) {
        SCRATCH_TEMP_VARIABLE = FIND_OR_ADD_VARIABLE(0, TK_SHORT, 0);
        VARIABLE(SCRATCH_TEMP_VARIABLE, flags) |= VARF_IN_MEMORY;
        VARIABLE(SCRATCH_TEMP_VARIABLE, use_count) = 1;
    }
    if (VARIABLE(SCRATCH_TEMP_VARIABLE, kind) < kind)
        VARIABLE(SCRATCH_TEMP_VARIABLE, kind) = kind;
    op = NEW_KNOWN_VARIABLE_OPERATION(LEAF_OPCODE_KIND_OFFSET[kind] + OP_VAR_B, SCRATCH_TEMP_VARIABLE, offset);
    OP_FLAGS(op * 2) |= COPF_SCRATCH;
    return op;
}

/* before this operation all values on the stack of the 8087 go to variables */
void far pascal SPILL_EVAL_STACK_TO_TEMPS(unsigned operation)
{
    register unsigned action;
    int level;

    for (level = EVAL_STACK_TOP; level > EVAL_STACK_SPILLED; level--) {
        action = TABLE_EXTEND(&REGISTER_ACTIONS, sizeof(struct RegisterAction));
        REGISTER_ACTION(action, action) = HIST_FPU_SPILL;
        REGISTER_ACTION(action, operation) = operation;
        REGISTER_ACTION(action, w1) = 0;
        REGISTER_ACTION(action, register_) = 0;
        REGISTER_ACTION(action, value) = EVAL_STACK[level].value;
        REGISTER_ACTION(action, partner) = ACQUIRE_SPILL_TEMP();
        EVAL_STACK[level].variable = REGISTER_ACTION(action, partner);
    }
    EVAL_STACK_SPILLED = EVAL_STACK_TOP;
}

/* this operation if its value is on the stack of the 8087, otherwise 0. For a ?: the one of its second arm. */
unsigned far pascal FPU_STACK_OPERAND_OR_ZERO(unsigned number)
{
    register unsigned op;

    if (!number)
        return 0;
    op = number * 2;
    if (OP_FLAGS(op) & COPF_DEAD)
        return 0;
    while (OPCODE(op) == OP_SEQUENCE) {
        op = RIGHT(op) * 2;
        number = LEFT(op);
        op = number * 2;
    }
    if (OP_FLAGS(op) & COPF_FOLDED)
        return 0;
    if (OPERATIONS[OPCODE(op)].flags & OPF_FPU)
        return number;
    return 0;
}

/* before this operation the last value that went to a variable is loaded again. When others lie above it now, the next
   instruction finds its operands the other way round. */
static void far pascal RELOAD_SPILLED_EVAL_ENTRY(unsigned value, unsigned operation)
{
    register unsigned action;

    action = TABLE_EXTEND(&REGISTER_ACTIONS, sizeof(struct RegisterAction));
    REGISTER_ACTION(action, action) = HIST_FPU_RELOAD;
    REGISTER_ACTION(action, operation) = operation;
    REGISTER_ACTION(action, w1) = 0;
    REGISTER_ACTION(action, register_) = EVAL_STACK_SPILLED < EVAL_STACK_TOP;
    REGISTER_ACTION(action, value) = value;
    REGISTER_ACTION(action, partner) = EVAL_STACK[EVAL_STACK_SPILLED].variable;
    RELEASE_SPILL_TEMP(REGISTER_ACTION(action, partner));
    EVAL_STACK_SPILLED--;
}

/* the operation takes its operands off the stack of the 8087 */
void far pascal POP_EVAL_STACK_OPERANDS(register unsigned op, unsigned operation)
{
    unsigned left, right;
    int level;

    level = EVAL_STACK_TOP;
    right = RIGHT(op);
    if (OPCODE(op) == OP_SEQUENCE && right)
        right = LEFT(right * 2);
    right = FPU_STACK_OPERAND_OR_ZERO(right);
    if (right) {
        if (EVAL_STACK_SPILLED == level && !(OP_FLAGS(op) & COPF_DONE))
            RELOAD_SPILLED_EVAL_ENTRY(right, operation);
        level--;
    }
    left = FPU_STACK_OPERAND_OR_ZERO(LEFT(op));
    if (left && OPCODE(op) != OP_SEQUENCE) {
        if (EVAL_STACK_SPILLED == level && !(OP_FLAGS(op) & COPF_DONE))
            RELOAD_SPILLED_EVAL_ENTRY(left, operation);
        level--;
    }
    EVAL_STACK_TOP = level;
}

void far pascal PUSH_EVAL_STACK(unsigned op)
{
    EVAL_STACK_TOP++;
    EVAL_STACK[EVAL_STACK_TOP].value = op;
    if (EVAL_STACK_TOP > EVAL_STACK_MAX)
        EVAL_STACK_MAX = EVAL_STACK_TOP;
}

/* notes for an operation how many values lie on the stack */
void far pascal SET_FPU_DEPTH(unsigned op)
{
    ((byte far *) &OP_REGISTER(op))[1] = EVAL_STACK_TOP + 1;
}

/* bit 0 for the place 3 of the 8087, and so on, for the places that the function leaves free */
int far pascal FREE_FPU_REGISTERS(void)
{
    unsigned used = 0;
    int i;

    if (FUNCTION_STATE_FLAGS & FSF_FPU_OFF)
        return 0;
    for (i = 0; i < EVAL_STACK_MAX; i++)
        used |= 1 << 7 - i;
    return used = (0xFF & ~used) >> 3;          /* differs: Borland's has the result in BX before AX, this one in DX */
}

/* an instruction that changes a variable in place. The 8087 has none that does it in memory. */
void far pascal EMIT_FPU_OP_ON_OPERAND(unsigned insn, register unsigned operand)
{
    unsigned variable;
    unsigned op;

    op = operand * 2;
    if (OPCODE(op) >= OP_MEM_B && OPCODE(op) <= OP_MEM_1C) {
        struct Operation near *operation = &OPERATIONS[OPCODE(op)];

        EMIT_INSN_NODE(operation->result_size + (OP_FLD_FLT - 4), operand);
        EMIT_INSN_NO_OPERANDS(SWAP_OPERAND_OPCODE(insn));
        EMIT_INSN_NODE(OPERAND_KIND_OPCODE_DELTA(operand) + OP_FSTP_LDBL, operand);
        return;
    }
    variable = LEFT(op);
    if (VARIABLE(variable, flags) & VARF_IN_REGISTER) {
        EMIT_INSN_NODE_REG(insn, operand, 0);
        return;
    }
    if (OPCODE(op) == OP_VAR_LDBL) {
        EMIT_INSN_NODE(OP_FLD_LDBL, operand);
        EMIT_INSN_NO_OPERANDS(SWAP_OPERAND_OPCODE(insn));
        EMIT_INSN_NODE(OP_FSTP_LDBL, operand);
    } else {
        EMIT_INSN_NODE(SWAP_OPERAND_OPCODE(insn), operand);
        EMIT_INSN_NODE(OPERAND_KIND_OPCODE_DELTA(operand) + OP_FSTP_LDBL, operand);
    }
}

/* the jump for a comparison whose operands stand the other way round */
int far pascal REMAP_JUMP_KIND(unsigned kind)
{
    kind = JUMP_KIND_REMAP_TABLE[kind];
    return kind;
}

/* at the start of a function: takes places of the 8087 for its variables */
void far pascal EMIT_FPU_SLOT_FILLS(void)
{
    unsigned bits = FPU_SLOT_MASK;

    while (bits) {
        if (bits & 1)
            EMIT_INSN_NO_OPERANDS(OP_FLDZ);
        bits >>= 1;
    }
}

/* and gives them back at its end. A real result lies above them and must come to the first of these places. */
void far pascal EMIT_FPU_SLOT_DROPS(int returns_real)
{
    int count;
    unsigned bits;

    count = 0;
    bits = FPU_SLOT_MASK;
    while (bits) {
        count = count + (bits & 1);
        bits >>= 1;
    }
    if (returns_real && count > 0) {
        EMIT_INSN_REG(OP_FSTP_LDBL, count);
        count--;
    }
    while (count) {
        EMIT_INSN_NO_OPERANDS(OP_FPOP);
        count--;
    }
}
