/* in BCC: 68 at 0000 */
/* in the IDE: 128 at 0000 */
/* opts in the IDE: -K -b- */
/* LOOPVARS.C: two optimizations of loops.

   REPLACE_INDUCTION_VARIABLES (-Ov): a value like i * 3 in a loop that adds 1 to i each time around grows by 3 each time. It gets
   a variable of its own, and the multiplication goes away:
        for (i = 0; i < 10; i++)                p = &a[0];
            sum += a[i * 3];            ->      do sum += *p, p += 3, i++; while (p != &a[30]);
   The work on a loop: FIND_CHANGED_VARIABLES finds the variables that "count" (one operation adds always the same to them),
   FIND_LOOP_VALUES the operations that compute variable * factor + something that does not change, CHOOSE_VALUES those that are
   worth a variable, and MAKE_REPLACEMENTS makes the variables. SET_REPLACEMENTS computes their first values in the block before
   the loop, READ_REPLACEMENTS puts them where the values were computed, and STEP_REPLACEMENTS adds to them where the old variable
   changes. REPLACE_LOOP_TEST lets the test for the end compare the new variable, so that the old one may have no use left and is
   taken away later; then a test before the loop is needed, for a loop that never runs. Inner loops come first.

   TEST_LOOPS_AT_THEIR_END: a loop whose head is only a test like i < n gets a copy of that test before it. The head is then behind
   the body, and there is one jump less each time around.

   FIND_LOOPS has made the lists of blocks and the flow graph; BlockInfo.edges has the ways that lead to a block. New blocks are
   put into both here. */
#define LOOPVARS_C
#include "OPTIMIZE.H"
#include "OPTIONS.H"
#include "SYMCLASS.H"

struct LoopVariable near *LOOP_VARIABLES;       /* the records of the variables in LOOP_DATA */
static struct LoopValue near * near *OPERATION_VALUES;  /* behind them: for each operation the place of its value */
static struct LoopValue near *LOOP_VALUES;      /* and the values */
static int LOOP_VALUE_COUNT;
unsigned LOOP_VARIABLE_COUNT;
static int LOOP_EXIT_COUNT;                     /* blocks with a way out; nobody reads it */
static BLOCK_PLACE LOOP_HEAD;                   /* of the loop in work */
static BLOCK_PLACE ENTRY_BLOCK;                 /* the block before the loop */
static BLOCK_PLACE START_BLOCK;                 /* behind it: where the new variables get their first values */

#define FLAGS_OF(op)    (OPERATIONS[OPCODE(op)].flags)
#define IS_VARIABLE(op) ((FLAGS_OF(op) & (OPF_VARIABLE | OPF_CALL)) == OPF_VARIABLE)
#define IS_CONSTANT(op) (OPCODE(op) == OP_CONST_W || OPCODE(op) == OP_CONST_B)
#define LONG_VALUE(op)  (LEFT(op) + ((unsigned long) RIGHT(op) << 16))
#define INT_VALUE(op)   (LEFT(op) + (RIGHT(op) << 16))  /* the high word is lost in the shift (only read in the code) */
/* the size of what an operation computes: 0 for a byte, 1 for a word; to be added to the OP_..._B of a family */
#define WIDTH_OF(op)    (OPERATIONS[OPCODE(op)].result_size - 1)
#define VALUE_OF(number)        (*(struct LoopValue near * far *) MK_FP(LOOP_DATA.segment, OPERATION_VALUES + (number)))
#define LOOP_VARIABLE_OF(variable)      (LOOP_VARIABLES + VARIABLE(variable, number))
/* goes over the blocks of a loop */
#define FOR_LOOP_BLOCKS(entry, head) \
    for (entry = (struct LoopBlock near *) BLOCK_INFO(head, loop_blocks); entry; entry = (struct LoopBlock near *) LOOP_BLOCK(entry, next))

/* whether two operations compute the same */
static int near pascal IS_SAME_OPERAND(unsigned first, unsigned second)
{
    OPERATION op, other;

    if (VALUE_OF(first))
        return VALUE_OF(first) == VALUE_OF(second);
    op = OPERATION_AT(first);
    other = OPERATION_AT(second);
    if (OPCODE(op) != OPCODE(other))
        return 0;
    if (FLAGS_OF(op) & OPF_CALL)
        return 0;
    if (FLAGS_OF(op) & OPF_VARIABLE)
        return LEFT(op) == LEFT(other) && RIGHT(op) == RIGHT(other);
    if (FLAGS_OF(op) & OPF_NO_OPERANDS)
        return LONG_VALUE(op) == LONG_VALUE(other);
    return 0;
}

/* the record of the value that an operation computes: one that is there already, or a new one */
static struct LoopValue near * near pascal NOTE_LOOP_VALUE(unsigned variable, long factor, unsigned operation)
{
    int count;
    OPERATION op;
    struct LoopValue near *value;
    OPERATION other;

    op = OPERATION_AT(operation);
    for (count = LOOP_VALUE_COUNT, value = LOOP_VALUES; count; count--, value++) {
        other = OPERATION_AT(LOOP_VALUE(value, operation));
        if (OPCODE(op) == OPCODE(other) && OP_FLAGS(op) == OP_FLAGS(other) && IS_SAME_OPERAND(LEFT(op), LEFT(other)) &&
            IS_SAME_OPERAND(RIGHT(op), RIGHT(other))) {
            LOOP_VALUE(value, uses)++;
            return value;
        }
    }
    value = (struct LoopValue near *) TABLE_EXTEND(&LOOP_DATA, sizeof(struct LoopValue));
    LOOP_VALUE(value, operation) = operation;
    LOOP_VALUE(value, variable) = variable;
    LOOP_VALUE(value, factor) = factor;
    LOOP_VALUE(value, uses) = 1;
    LOOP_VALUE_COUNT++;
    return value;
}

/* whether a variable for the value saves something */
static int near pascal IS_WORTH_REPLACING(struct LoopValue near *value)
{
    OPERATION op;
    OPERATION operand;
    struct LoopValue near *other;

    if (LOOP_VALUE(value, uses) <= 0 || LOOP_VALUE(value, factor) == 0)
        return 0;
    op = OPERATION_AT(LOOP_VALUE(value, operation));
    if (OPCODE(op) != OP_ADD_W || LOOP_VALUE(value, uses) > 2)
        return 1;
    operand = OPERATION_AT(RIGHT(op));
    if (FLAGS_OF(operand) & OPF_NO_OPERANDS)
        other = VALUE_OF(LEFT(op));
    else {
        other = VALUE_OF(RIGHT(op));
        operand = OPERATION_AT(LEFT(op));
        if (!(FLAGS_OF(operand) & OPF_NO_OPERANDS))
            return 1;
    }
    if (other)
        return LOOP_VALUE(other, uses) <= LOOP_VALUE(value, uses);
    return 0;
}

/* chooses the values of a block that get a variable. The values that such a value is made of have one use less then. */
static void near pascal CHOOSE_VALUES(BLOCK_PLACE block)
{
    unsigned count, number;
    OPERATION op;
    register struct LoopValue near *value;

    number = BLOCK(block, first);
    op = OPERATION_AT(number);
    for (count = BLOCK(block, count); count > 0; op++, number++, count--) {
        register struct LoopValue near *operand;

        value = VALUE_OF(number);
        if (!value)
            continue;
        if (!IS_WORTH_REPLACING(value)) {
            LOOP_VALUE(value, is_wanted) = 0;
            continue;
        }
        LOOP_VALUE(value, is_wanted) = 1;
        operand = VALUE_OF(LEFT(op));
        if (operand)
            LOOP_VALUE(operand, uses)--;
        operand = VALUE_OF(RIGHT(op));
        if (operand)
            LOOP_VALUE(operand, uses)--;
    }
}

/* finds the operations of a block that compute variable * factor + something unchanged */
static void near pascal FIND_LOOP_VALUES(BLOCK_PLACE block)
{
    OPERATION op, left, right;
    unsigned count, number;
    struct Operation near *known;
    struct LoopVariable near *entry, near *from;
    struct LoopValue near *value;
    long factor;
    unsigned variable;

    number = BLOCK(block, first);
    op = OPERATION_AT(number);
    for (count = BLOCK(block, count); count > 0; op++, number++, count--) {
        VALUE_OF(number) = 0;
        if (OP_FLAGS(op) & COPF_DEAD)
            continue;
        known = &OPERATIONS[OPCODE(op)];
        if (!(known->flags & (OPF_LEFT_OP | OPF_RIGHT_OP)))
            continue;
        if (known->flags & OPF_NO_VALUE)
            continue;
        if (OP_FLAGS(op) & COPF_ASSIGN) {
            left = OPERATION_AT(LEFT(op));
            right = OPERATION_AT(RIGHT(op));
            if (!(FLAGS_OF(left) & OPF_VARIABLE))
                continue;
            entry = LOOP_VARIABLE_OF(LEFT(left));
            if (LOOP_VARIABLE(entry, state) == LOOPV_UNKNOWN)
                continue;
            if (OPCODE(op) == OP_MOV_W &&
                (OPCODE(right) == OP_ADD_W || OPCODE(right) == OP_ADD_B || OPCODE(right) == OP_SUB_W || OPCODE(right) == OP_SUB_B ||
                 OPCODE(right) == OP_IMUL_W || OPCODE(right) == OP_IMUL_B || OPCODE(right) == OP_SHL_W || OPCODE(right) == OP_SHL_B)) {
                OPERATION second = OPERATION_AT(RIGHT(right));
                OPERATION first = OPERATION_AT(LEFT(right));
                OPERATION source;

                if (IS_VARIABLE(second) && IS_CONSTANT(first))
                    source = second;
                else if (IS_VARIABLE(first) && IS_CONSTANT(second))
                    source = first;
                else
                    continue;
                from = LOOP_VARIABLE_OF(LEFT(source));
                switch (LOOP_VARIABLE(from, state)) {
                case LOOPV_CHANGED:
                case LOOPV_UNKNOWN:
                    continue;
                case LOOPV_COUNTS:
                    if (entry != from) {
                        LOOP_VARIABLE(entry, state) = LOOPV_COMPUTED;
                        LOOP_VARIABLE(entry, source) = (struct LoopVariable far *) MK_FP(LOOP_DATA.segment, from);
                        LOOP_VARIABLE(entry, computation) = RIGHT(op);
                        break;
                    }
                    break;
                case LOOPV_COMPUTED:
                    LOOP_VARIABLE(entry, state) = LOOPV_COMPUTED;
                    LOOP_VARIABLE(entry, source) = LOOP_VARIABLE(from, source)->source;
                    LOOP_VARIABLE(entry, computation) = RIGHT(op);
                    break;
                }
            }
            continue;
        }
        left = OPERATION_AT(LEFT(op));
        right = OPERATION_AT(RIGHT(op));
        switch (OPCODE(op)) {
        case OP_ADD_B:
        case OP_ADD_W:
        case OP_SUB_B:
        case OP_SUB_W:
            variable = 0;
            factor = 0;
            if (!(FLAGS_OF(right) & OPF_NO_OPERANDS)) {
                if (IS_VARIABLE(right)) {
                    entry = LOOP_VARIABLE_OF(LEFT(right));
                    if (LOOP_VARIABLE(entry, state) == LOOPV_UNCHANGED)
                        ;               /* it adds nothing to the factor */
                    else if (LOOP_VARIABLE(entry, state) == LOOPV_COUNTS) {
                        unsigned change = RIGHT(OPERATION_AT(LOOP_VARIABLE(entry, operation)));

                        if (change == number)
                            continue;
                        variable = LEFT(right);
                        factor = 1;
                    } else
                        continue;
                } else if (VALUE_OF(RIGHT(op))) {
                    value = VALUE_OF(RIGHT(op));
                    variable = LOOP_VALUE(value, variable);
                    factor = LOOP_VALUE(value, factor);
                } else
                    continue;
                if (OPCODE(op) == OP_SUB_W || OPCODE(op) == OP_SUB_B)
                    factor = -factor;
            }
            if (!(FLAGS_OF(left) & OPF_NO_OPERANDS)) {
                if (IS_VARIABLE(left)) {
                    entry = LOOP_VARIABLE_OF(LEFT(left));
                    if (LOOP_VARIABLE(entry, state) == LOOPV_UNCHANGED)
                        ;               /* it adds nothing to the factor */
                    else if (LOOP_VARIABLE(entry, state) == LOOPV_COUNTS) {
                        unsigned change = RIGHT(OPERATION_AT(LOOP_VARIABLE(entry, operation)));

                        if (change == number)
                            continue;
                        if (variable && LEFT(left) != variable)
                            continue;
                        variable = LEFT(left);
                        factor++;
                    } else
                        continue;
                } else if (VALUE_OF(LEFT(op))) {
                    value = VALUE_OF(LEFT(op));
                    if (variable && LOOP_VALUE(value, variable) && LOOP_VALUE(value, variable) != variable)
                        continue;
                    if (!variable)
                        variable = LOOP_VALUE(value, variable);
                    factor += LOOP_VALUE(value, factor);
                } else
                    continue;
            }
            VALUE_OF(number) = NOTE_LOOP_VALUE(variable, factor, number);
            break;
        case OP_IMUL_B:
        case OP_IMUL_W:
        case OP_SHL_B:
        case OP_SHL_W:
            value = 0;
            if (IS_CONSTANT(right)) {
                factor = LONG_VALUE(right);
                if (OPCODE(op) == OP_SHL_W || OPCODE(op) == OP_SHL_B)
                    factor = 1 << factor;
                if (IS_VARIABLE(left)) {
                    entry = LOOP_VARIABLE_OF(LEFT(left));
                    if (LOOP_VARIABLE(entry, state) == LOOPV_UNCHANGED) {
                        variable = 0;
                        factor = 0;
                    } else if (LOOP_VARIABLE(entry, state) == LOOPV_COUNTS)
                        variable = LEFT(left);
                    else if (LOOP_VARIABLE(entry, state) == LOOPV_COMPUTED) {
                        value = VALUE_OF(LOOP_VARIABLE(entry, computation));
                        variable = LOOP_VALUE(value, variable);
                        factor *= LOOP_VALUE(value, factor);
                    } else {
                        VALUE_OF(number) = 0;
                        continue;
                    }
                } else if (VALUE_OF(LEFT(op))) {
                    value = VALUE_OF(LEFT(op));
                    variable = LOOP_VALUE(value, variable);
                    factor *= LOOP_VALUE(value, factor);
                } else
                    continue;
                value = NOTE_LOOP_VALUE(variable, factor, number);
            }
            VALUE_OF(number) = value;
            break;
        }
    }
}

/* whether it is a variable that the loop does not change */
int far pascal IS_UNCHANGED_IN_LOOP(OPERATION op)
{
    if (!op)
        return 0;
    if (IS_VARIABLE(op)) {
        if (LOOP_VARIABLE(LOOP_VARIABLE_OF(LEFT(op)), state) == LOOPV_UNCHANGED)
            return 1;
        else
            return 0;
    } else
        return 0;
}

/* the same, or a constant */
static int near pascal IS_CONSTANT_IN_LOOP(OPERATION op)
{
    if (!op)
        return 0;
    if (IS_CONSTANT(op))
        return 1;
    return IS_UNCHANGED_IN_LOOP(op);
}

enum BlockEffect {
    BLOCK_CALLS = 1,                    /* it calls functions */
    BLOCK_STORES = 2                    /* it writes through pointers */
};

/* learns how a block changes variables */
static enum BlockEffect near pascal FIND_CHANGED_VARIABLES(BLOCK_PLACE block)
{
    OPERATION op;
    struct LoopVariable near *entry;
    unsigned count;
    enum BlockEffect effects = 0;
    unsigned number;
    OPERATION left, right, second, first, other, step;

    number = BLOCK(block, first);
    op = OPERATION_AT(number);
    for (count = BLOCK(block, count); count > 0; op++, number++, count--) {
        struct Operation near *known;

        if (OP_FLAGS(op) & COPF_DEAD)
            continue;
        known = &OPERATIONS[OPCODE(op)];
        if (known->flags & OPF_VARIABLE && OP_FLAGS(op) & COPF_WRITTEN) {
            if (LOOP_VARIABLE(LOOP_VARIABLE_OF(LEFT(op)), state) != LOOPV_COUNTS &&
                LOOP_VARIABLE(LOOP_VARIABLE_OF(LEFT(op)), state) != LOOPV_UNKNOWN)
                LOOP_VARIABLE(LOOP_VARIABLE_OF(LEFT(op)), state) = LOOPV_CHANGED;
        }
    }
    number = BLOCK(block, first);
    op = OPERATION_AT(number);
    for (count = BLOCK(block, count); count > 0; op++, number++, count--) {
        if (OP_FLAGS(op) & COPF_DEAD)
            continue;
        if (OP_FLAGS(op) & COPF_ASSIGN) {
            left = OPERATION_AT(LEFT(op));
            right = OPERATION_AT(RIGHT(op));
            if (!(FLAGS_OF(left) & OPF_VARIABLE))
                continue;
            entry = LOOP_VARIABLE_OF(LEFT(left));
            if (LOOP_VARIABLE(entry, state) == LOOPV_COUNTS) {
                LOOP_VARIABLE(entry, state) = LOOPV_UNKNOWN;
                continue;
            }
            if (LOOP_VARIABLE(entry, state) == LOOPV_UNKNOWN)
                continue;
            if (OPCODE(op) >= OP_MOV_B && OPCODE(op) <= OP_MOV_W) {
                if (OPCODE(right) == OP_ADD_B || OPCODE(right) == OP_ADD_W || OPCODE(right) == OP_SUB_W || OPCODE(right) == OP_SUB_B) {
                    second = OPERATION_AT(RIGHT(right));
                    first = OPERATION_AT(LEFT(right));
                    if (IS_VARIABLE(second) && IS_CONSTANT_IN_LOOP(first)) {
                        if (OPCODE(right) == OP_SUB_W || OPCODE(right) == OP_SUB_B) {
                            LOOP_VARIABLE(entry, state) = LOOPV_UNKNOWN;
                            continue;
                        }
                        other = second;
                        step = first;
                    } else if (IS_VARIABLE(first) && IS_CONSTANT_IN_LOOP(second)) {
                        other = first;
                        step = second;
                    } else {
                        LOOP_VARIABLE(entry, state) = LOOPV_UNKNOWN;
                        continue;
                    }
                    if (VARIABLE(LEFT(other), number) != VARIABLE(LEFT(left), number))
                        continue;
                    LOOP_VARIABLE(entry, state) = LOOPV_COUNTS;
                    LOOP_VARIABLE(entry, block) = (unsigned) block;
                    LOOP_VARIABLE(entry, operation) = number;
                    if (IS_UNCHANGED_IN_LOOP(step)) {
                        LOOP_VARIABLE(entry, step_is_variable) = 1;
                        LOOP_VARIABLE(entry, step_operation) = (unsigned) step;
                        LOOP_VARIABLE(entry, step) = 0;
                    } else
                        LOOP_VARIABLE(entry, step) = LONG_VALUE(step);
                    if (OPCODE(right) == OP_SUB_W || OPCODE(right) == OP_SUB_B)
                        LOOP_VARIABLE(entry, step) = -LOOP_VARIABLE(entry, step);
                } else
                    LOOP_VARIABLE(entry, state) = LOOPV_UNKNOWN;
            } else if (IS_CONSTANT_IN_LOOP(right) && LOOP_VARIABLE(entry, state) == LOOPV_UNCHANGED &&
                       (OPCODE(op) == OP_ADD_B || OPCODE(op) == OP_ADD_W || OPCODE(op) == OP_SUB_W || OPCODE(op) == OP_SUB_B)) {
                LOOP_VARIABLE(entry, state) = LOOPV_COUNTS;
                LOOP_VARIABLE(entry, block) = (unsigned) block;
                LOOP_VARIABLE(entry, operation) = number;
                if (IS_UNCHANGED_IN_LOOP(right)) {
                    LOOP_VARIABLE(entry, step_is_variable) = 1;
                    LOOP_VARIABLE(entry, step_operation) = (unsigned) right;
                    LOOP_VARIABLE(entry, step) = 0;
                } else
                    LOOP_VARIABLE(entry, step) = LONG_VALUE(right);
                if (OPCODE(op) == OP_SUB_W || OPCODE(op) == OP_SUB_B)
                    LOOP_VARIABLE(entry, step) = -LOOP_VARIABLE(entry, step);
            } else
                LOOP_VARIABLE(entry, state) = LOOPV_UNKNOWN;
        } else if (OPCODE(op) >= OP_CALL_NEAR_PTR && OPCODE(op) <= OP_CALL_FAR)
            effects |= BLOCK_CALLS;
        else if (OPCODE(op) >= OP_MEM_B && OPCODE(op) <= OP_MEM_HIGH && OP_FLAGS(op) & COPF_WRITTEN)
            effects |= BLOCK_STORES;
    }
    return effects;
}

/* the block before the loop: the only way into it, and with no other way on; 0 when there is no such block */
static BLOCK_PLACE near pascal FIND_ENTRY_BLOCK(void)
{
    struct FlowEdge near *edge;
    BLOCK_PLACE entry = 0;

    for (edge = (struct FlowEdge near *) BLOCK_INFO(LOOP_HEAD, edges); edge; edge = (struct FlowEdge near *) EDGE(edge, next))
        if (!(EDGE(edge, flags) & EDGE_BACK)) {
            if (entry)
                return 0;
            entry = (BLOCK_PLACE) EDGE(edge, block);
        }
    if (!entry)
        return 0;
    if (BLOCK(entry, kind) == BLOCK_CODE) {
        if (BLOCK(entry, jump) == JUMP_JMP)
            return entry;
        if (BLOCK(entry, jump) == JUMP_NONE)
            return entry;
    }
    return 0;
}

/* a new operation, or its result when both operands are constants or nothing happens */
static unsigned near pascal COMBINE_OPERANDS(int opcode, byte flags, unsigned left_number, unsigned right_number)
{
    OPERATION left = OPERATION_AT(left_number);
    OPERATION right = OPERATION_AT(right_number);

    long number;

    if (IS_CONSTANT(left)) {
        number = LONG_VALUE(left);
        if (IS_CONSTANT(right)) {
            long other = LONG_VALUE(right);

            switch (opcode) {
            case OP_ADD_B:
            case OP_ADD_W:
                number += other;
                break;
            case OP_SUB_B:
            case OP_SUB_W:
                number -= other;
                break;
            case OP_IMUL_B:
            case OP_IMUL_W:
                number *= other;
                break;
            case OP_SHL_B:
            case OP_SHL_W:
                number <<= other;
                break;
            default:
                return NEW_OPERATION(opcode, flags, left_number, right_number);
            }
            OP_FLAGS(left) |= COPF_DEAD;
            OP_FLAGS(right) |= COPF_DEAD;
            return NEW_CONSTANT_OPERATION(OP_CONST_W, number);
        }
        if (opcode == OP_ADD_B || opcode == OP_ADD_W) {
            if (number == 0) {
                OP_FLAGS(left) |= COPF_DEAD;
                return right_number;
            }
            if (OPCODE(right) == OP_VAR_ADDRESS) {
                int offset = INT_VALUE(left);

                RIGHT(right) += offset;
                OP_FLAGS(left) |= COPF_DEAD;
                return right_number;
            }
        }
        return NEW_OPERATION(opcode, flags, left_number, right_number);
    }
    if ((opcode == OP_ADD_B || opcode == OP_ADD_W) && IS_CONSTANT(right)) {
        if (LONG_VALUE(right) == 0) {
            OP_FLAGS(right) |= COPF_DEAD;
            return left_number;
        }
        if (OPCODE(left) == OP_VAR_ADDRESS) {
            int offset = INT_VALUE(right);

            RIGHT(left) += offset;
            OP_FLAGS(right) |= COPF_DEAD;
            return left_number;
        }
    }
    return NEW_OPERATION(opcode, flags, left_number, right_number);
}

/* an operation with the value that a variable has before the loop */
static unsigned near pascal READ_START_OF_VARIABLE(int opcode, unsigned variable, unsigned offset)
{
    struct LoopVariable near *entry = LOOP_VARIABLE_OF(variable);
    struct LoopValue near *value;

    if (LOOP_VARIABLE(entry, has_start))
        return NEW_CONSTANT_OPERATION(OP_CONST_W, LOOP_VARIABLE(entry, start));
    if (LOOP_VARIABLE(entry, state) == LOOPV_COMPUTED) {
        value = VALUE_OF(LOOP_VARIABLE(entry, computation));
        if (LOOP_VALUE(value, is_wanted))
            return NEW_KNOWN_VARIABLE_OPERATION(opcode, LOOP_VALUE(value, replacement), 0);
        else
            return NEW_KNOWN_VARIABLE_OPERATION(opcode, variable, offset);
    } else
        return NEW_KNOWN_VARIABLE_OPERATION(opcode, variable, offset);
}

/* copies an operation with its operands to compute what its value is when the loop begins */
static unsigned near pascal COPY_WITH_START_VALUES(unsigned operation)
{
    OPERATION op = OPERATION_AT(operation);
    unsigned left, right, copy;

    if (FLAGS_OF(op) & (OPF_LEFT_OP | OPF_RIGHT_OP)) {
        left = COPY_WITH_START_VALUES(LEFT(op));
        right = COPY_WITH_START_VALUES(RIGHT(op));
        copy = COMBINE_OPERANDS(OPCODE(op), OP_FLAGS(op) & ~COPF_DEAD, left, right);
    } else if (FLAGS_OF(op) & OPF_VARIABLE)
        copy = READ_START_OF_VARIABLE(OPCODE(op), LEFT(op), RIGHT(op));
    else
        copy = NEW_CONSTANT_OPERATION(OPCODE(op), LONG_VALUE(op));
    return copy;
}

/* an operation whose value needs what the operation before it does: an IDIV */
#define NEEDS_OPERATION_BEFORE(op) \
    (OP_FLAGS(op) & COPF_PAIR_SECOND && \
     (OPCODE(op) == OP_IDIV_W || OPCODE(op) == OP_IDIV_B || OPCODE(op) == OP_IMOD_W || OPCODE(op) == OP_IMOD_B))

/* copies an operation with its operands; gives the number of the copy */
unsigned far pascal COPY_OPERATION(unsigned operation)
{
    register OPERATION op;
    register OPERATION copy;
    unsigned number;
    unsigned long flags;
    unsigned left, right, partner;

    if (!operation)
        return 0;
    op = OPERATION_AT(operation);
    flags = FLAGS_OF(op);
    left = LEFT(op);
    right = RIGHT(op);
    if (OPCODE(op) == OP_MEM_LOW)
        return 0;
    if (OPCODE(op) >= OP_MEM_B && OPCODE(op) <= OP_MEM_HIGH) {
        OPERATION segment = op - 1;

        if (flags & OPF_RIGHT_OP)
            right = COPY_OPERATION(right);
        if (flags & OPF_LEFT_OP)
            if (OPCODE(OPERATION_AT(RIGHT(op))) == OP_MEM_HIGH)
                left = right + 1;
            else
                left = COPY_OPERATION(left);
        if (OPCODE(segment) == OP_CONST_W && OP_FLAGS(segment) & COPF_DEAD) {
            number = NEW_CONSTANT_OPERATION(OP_CONST_W, LONG_VALUE(segment));
            segment = OPERATION_AT(number);
            OP_FLAGS(segment) |= COPF_DEAD;
        }
    } else {
        if (flags & OPF_LEFT_OP)
            left = COPY_OPERATION(left);
        if (flags & OPF_RIGHT_OP)
            right = COPY_OPERATION(right);
        if (NEEDS_OPERATION_BEFORE(op)) {
            if (!(OP_FLAGS(OPERATION_AT(operation - 1)) & COPF_USED)) {
                OPERATION from = OPERATION_AT(operation - 1);
                OPERATION to;

                partner = NEW_CONSTANT_OPERATION(OP_NOP, 0);
                to = OPERATION_AT(partner);
                OPCODE(to) = OPCODE(from);
                OP_FLAGS(to) = OP_FLAGS(from);
                if (LEFT(from))
                    LEFT(to) = left;
                else
                    LEFT(to) = 0;
                if (RIGHT(from))
                    RIGHT(to) = right;
                else
                    RIGHT(to) = 0;
            }
        }
    }
    number = NEW_CONSTANT_OPERATION(OP_NOP, 0);
    copy = OPERATION_AT(number);
    OPCODE(copy) = OPCODE(op);
    OP_FLAGS(copy) = OP_FLAGS(op);
    LEFT(copy) = left;
    RIGHT(copy) = right;
    if (OPCODE(op) == OP_MEM_HIGH) {
        unsigned low = NEW_CONSTANT_OPERATION(OP_NOP, 0);

        copy = OPERATION_AT(low);
        OPCODE(copy) = OPCODE(op + 1);
        OP_FLAGS(copy) = OP_FLAGS(op + 1);
        LEFT(copy) = left;
        RIGHT(copy) = right;
    }
    return number;
}

/* looks in the block before the loop for variables that get a constant there */
static void near pascal FIND_START_VALUES(void)
{
    OPERATION op, target, source;
    unsigned variable, number, count;
    struct LoopVariable near *entry;

    number = BLOCK(ENTRY_BLOCK, first);
    count = BLOCK(ENTRY_BLOCK, count);
    for (op = OPERATION_AT(number); count; count--, number++, op++) {
        if (!(OP_FLAGS(op) & COPF_ASSIGN))
            continue;
        target = OPERATION_AT(LEFT(op));
        if (!(FLAGS_OF(target) & OPF_VARIABLE))
            continue;
        variable = LEFT(target);
        entry = LOOP_VARIABLE_OF(variable);
        source = OPERATION_AT(RIGHT(op));
        if ((VARIABLE(variable, flags) & VARF_IN_MEMORY) == 0 && OPCODE(op) >= OP_MOV_B && OPCODE(op) <= OP_MOV_W && IS_CONSTANT(source)) {
            LOOP_VARIABLE(entry, has_start) = 1;
            LOOP_VARIABLE(entry, start) = LONG_VALUE(source);
        } else
            LOOP_VARIABLE(entry, has_start) = 0;
    }
}

/* one block more in a loop */
static void near pascal ADD_BLOCK_TO_LOOP(BLOCK_PLACE head, BLOCK_PLACE block)
{
    struct LoopBlock near *entry = (struct LoopBlock near *) TABLE_EXTEND(&LOOP_BLOCKS, sizeof(struct LoopBlock));

    LOOP_BLOCK(entry, block) = (unsigned) block;
    LOOP_BLOCK(entry, next) = BLOCK_INFO(head, loop_blocks);
    BLOCK_INFO(head, loop_blocks) = (unsigned) entry;
    BLOCK_INFO(head, loop_size)++;
}

/* the same for the loops around the loop in work */
static void near pascal ADD_BLOCK_TO_OUTER_LOOPS(BLOCK_PLACE block)
{
    BLOCK_PLACE head;
    struct LoopBlock near *entry;

    for (head = (BLOCK_PLACE) CODE_FUNCTION.first_block; head; head = (BLOCK_PLACE) BLOCK(head, next))
        if (BLOCK(head, flags) & BLOCKF_LOOP_HEAD && head != LOOP_HEAD)
            FOR_LOOP_BLOCKS(entry, head)
                if (LOOP_BLOCK(entry, block) == (unsigned) LOOP_HEAD) {
                    ADD_BLOCK_TO_LOOP(head, block);
                    break;
                }
}

/* makes the variables for the values */
static void near pascal MAKE_REPLACEMENTS(void)
{
    int count;
    struct LoopValue near *value;

    for (count = LOOP_VALUE_COUNT, value = LOOP_VALUES; count; count--, value++)
        if (LOOP_VALUE(value, uses) > 0 && LOOP_VALUE(value, is_wanted)) {
            LOOP_VALUE(value, replacement) =
                FIND_OR_ADD_VARIABLE(0, VARIABLE_KINDS_BY_SIZE[OPERATIONS[OPCODE(OPERATION_AT(LOOP_VALUE(value, operation)))].result_size - 1], 0);
            VARIABLE(LOOP_VALUE(value, replacement), number) = LOOP_VARIABLE_COUNT;
            LOOP_VARIABLE_COUNT++;
            OPTIMIZATIONS_DONE |= 4L;
        } else
            LOOP_VALUE(value, replacement) = 0;
}

/* puts a new block behind another one, in the loops and the flow graph, too. It gets the jump at the end of 'after' when with_jump
   is set or the jump is always made. */
void far pascal INSERT_BLOCK_AFTER(BLOCK_PLACE after, BLOCK_PLACE block, int with_jump)
{
    struct FlowEdge near *edge;

    if (BLOCK(after, jump) != JUMP_JMP && !with_jump) {
        BLOCK(block, target) = 0;
        BLOCK(block, jump) = JUMP_NONE;
    } else {
        BLOCK(block, target) = BLOCK(after, target);
        BLOCK(block, jump) = BLOCK(after, jump);
    }
    BLOCK_INFO(block, weight) = BLOCK_INFO(after, weight);
    BLOCK(block, next) = BLOCK(after, next);
    BLOCK(block, previous) = (unsigned) after;
    BLOCK(BLOCK(after, next), previous) = (unsigned) block;
    BLOCK(after, next) = (unsigned) block;
    if (BLOCK(after, jump) == JUMP_JMP || with_jump) {
        BLOCK(after, jump) = JUMP_NONE;
        BLOCK(after, target) = 0;
    }
    if (BLOCK(after, flags) & BLOCKF_IN_LOOP)
        ADD_BLOCK_TO_LOOP(LOOP_HEAD, block);
    ADD_BLOCK_TO_OUTER_LOOPS(block);
    for (edge = (struct FlowEdge near *) BLOCK_INFO(BLOCK(block, next), edges); edge; edge = (struct FlowEdge near *) EDGE(edge, next))
        if (EDGE(edge, block) == (unsigned) after) {
            EDGE(edge, block) = (unsigned) block;
            break;
        }
    edge = (struct FlowEdge near *) TABLE_EXTEND(&FLOW_EDGES, sizeof(struct FlowEdge));
    EDGE(edge, block) = (unsigned) block;       /* 'after' is meant (probably; only read in the code) */
    EDGE(edge, flags) = EDGE_NEXT;
    EDGE(edge, count) = 1;
    EDGE(edge, next) = 0;
    if (BLOCK(after, flags) & BLOCKF_IN_LOOP)
        EDGE(edge, flags) |= EDGE_BACK;
    BLOCK_INFO(block, edges) = (unsigned) edge;
}

/* computes the first values of the new variables before the loop */
static void near pascal SET_REPLACEMENTS(void)
{
    BLOCK_PLACE block;
    unsigned first = NEXT_OPERATION;
    int count;
    struct LoopValue near *value;
    unsigned copy, width, target;

    for (count = LOOP_VALUE_COUNT, value = LOOP_VALUES; count; count--, value++)
        if (LOOP_VALUE(value, replacement)) {
            copy = COPY_WITH_START_VALUES(LOOP_VALUE(value, operation));
            width = WIDTH_OF(OPERATION_AT(LOOP_VALUE(value, operation)));
            target = NEW_KNOWN_VARIABLE_OPERATION(width + OP_VAR_B, LOOP_VALUE(value, replacement), 0);
            NEW_OPERATION(width + OP_MOV_B, COPF_ASSIGN, target, copy);
        }
    if (NEXT_OPERATION == first) {
        START_BLOCK = ENTRY_BLOCK;
        return;
    }
    if (BLOCK(ENTRY_BLOCK, count)) {
        block = (BLOCK_PLACE) NEW_BLOCK();
        INSERT_BLOCK_AFTER(ENTRY_BLOCK, block, 0);
    } else
        block = ENTRY_BLOCK;
    BLOCK(block, first) = first;
    BLOCK(block, count) = NEXT_OPERATION - first;
    BLOCK_INFO(LOOP_HEAD, loop_entry) = (unsigned) block;
    START_BLOCK = block;
}

/* an operation and its operands are not needed any more */
void far pascal DROP_OPERATION(unsigned operation)
{
    OPERATION op;
    unsigned long flags;

    if (operation) {
        op = OPERATION_AT(operation);
        OP_FLAGS(op) |= COPF_DEAD;
        flags = FLAGS_OF(op);
        if (flags & (OPF_LEFT_OP | OPF_RIGHT_OP)) {
            if (flags & OPF_LEFT_OP)
                DROP_OPERATION(LEFT(op));
            if (flags & OPF_RIGHT_OP)
                DROP_OPERATION(RIGHT(op));
            if (NEEDS_OPERATION_BEFORE(op)) {
                if (!(OP_FLAGS(OPERATION_AT(operation - 1)) & COPF_USED))
                    DROP_OPERATION(operation - 1);
            }
        }
    }
}

/* the operations of the loop that compute the values read the new variables from now on */
static void near pascal READ_REPLACEMENTS(void)
{
    struct LoopBlock near *entry;
    unsigned number, count;
    OPERATION op;
    struct LoopValue near *value;

    FOR_LOOP_BLOCKS(entry, LOOP_HEAD) {
        count = BLOCK(LOOP_BLOCK(entry, block), count);
        number = BLOCK(LOOP_BLOCK(entry, block), first);
        for (op = OPERATION_AT(number); count; count--, number++, op++) {
            value = VALUE_OF(number);
            if (value && LOOP_VALUE(value, replacement)) {
                DROP_OPERATION(LEFT(op));
                DROP_OPERATION(RIGHT(op));
                OPCODE(op) = OP_OF_SIZE(OP_VAR_B, OPERATIONS[OPCODE(OPERATION_AT(LOOP_VALUE(value, operation)))].result_size);
                LEFT(op) = LOOP_VALUE(value, replacement);
                RIGHT(op) = 0;
            }
        }
    }
}

/* the end of a block, from the operation 'first' on, is now a block of its own: variables that are changed there move with it */
static void near pascal MOVE_CHANGES(BLOCK_PLACE block, unsigned first, BLOCK_PLACE new_block)
{
    struct LoopValue near *value = LOOP_VALUES;
    struct LoopVariable near *entry;
    int count;

    for (count = LOOP_VALUE_COUNT; count; value++, count--) {
        if (!LOOP_VALUE(value, variable) || !LOOP_VALUE(value, replacement))
            continue;
        entry = LOOP_VARIABLE_OF(LOOP_VALUE(value, variable));
        if (LOOP_VARIABLE(entry, block) == (unsigned) block && LOOP_VARIABLE(entry, operation) >= first)
            LOOP_VARIABLE(entry, block) = (unsigned) new_block;
    }
}

/* changes the new variables where the variables of the loop change */
static void near pascal STEP_REPLACEMENTS(void)
{
    BLOCK_PLACE changed, behind, block;
    struct LoopValue near *value;
    unsigned target, number;
    int count;
    long step;
    enum Opcode opcode;
    int width;
    struct LoopVariable near *entry;
    OPERATION op;
    enum Opcode change;

    for (value = LOOP_VALUES, count = LOOP_VALUE_COUNT; count; value++, count--) {
        if (!LOOP_VALUE(value, variable) || !LOOP_VALUE(value, replacement))
            continue;
        entry = LOOP_VARIABLE_OF(LOOP_VALUE(value, variable));
        step = LOOP_VARIABLE(entry, step) * LOOP_VALUE(value, factor);
        width = WIDTH_OF(OPERATION_AT(LOOP_VALUE(value, operation)));
        changed = (BLOCK_PLACE) LOOP_VARIABLE(entry, block);
        behind = (BLOCK_PLACE) NEW_BLOCK();
        INSERT_BLOCK_AFTER(changed, behind, 1);
        BLOCK(behind, first) = RIGHT(OPERATION_AT(LOOP_VARIABLE(entry, operation)));
        BLOCK(behind, count) = BLOCK(changed, count) - BLOCK(behind, first) + BLOCK(changed, first);
        BLOCK(changed, count) = BLOCK(behind, first) - BLOCK(changed, first);
        MOVE_CHANGES(changed, BLOCK(behind, first), behind);
        op = OPERATION_AT(LOOP_VARIABLE(entry, operation));
        change = OPCODE(op);
    again:                                  /* match: with for (;;) the compiler replaces values of the outer loop, too */
        if (change == OP_ADD_B || change == OP_ADD_W || change == OP_SUB_W || change == OP_SUB_B)
            opcode = change == OP_ADD_B || change == OP_ADD_W ? OP_ADD_B : OP_SUB_B;
        else if (change >= OP_MOV_B && change <= OP_MOV_W) {
            change = OPCODE(OPERATION_AT(RIGHT(op)));
            goto again;
        } else
            opcode = OP_ADD_B;
        opcode += width;
        /* The step of a variable that is counted down is negative already, and the operation is SUB as well. With a negative factor
           the product is positive, and SUB goes the wrong way: for (i = 9; i > 0; i--) s += a[10 - i]; reads a[1], a[0], a[-1] ...
           (tried with BCC 3.0) */
        if (step < 0) {
            opcode = width + OP_SUB_B;
            step = -step;
        }
        if (LOOP_VARIABLE(entry, step_is_variable)) {
            if (LOOP_VALUE(value, factor) != 1) {
                OPERATION variable;
                unsigned to, product, multiplied, factor;
                unsigned first = NEXT_OPERATION;

                factor = NEW_CONSTANT_OPERATION(width + OP_CONST_B, LOOP_VALUE(value, factor));
                multiplied = NEW_KNOWN_VARIABLE_OPERATION(OPCODE(LOOP_VARIABLE(entry, step_operation)), LEFT(LOOP_VARIABLE(entry, step_operation)),
                                                          RIGHT(LOOP_VARIABLE(entry, step_operation)));
                product = NEW_OPERATION(width + OP_IMUL_B, 0, multiplied, factor);
                LOOP_VALUE(value, variable) = FIND_OR_ADD_VARIABLE(0, VARIABLE_KINDS_BY_SIZE[width], 0);
                LOOP_VARIABLE_COUNT++;
                to = NEW_KNOWN_VARIABLE_OPERATION(width + OP_VAR_B, LOOP_VALUE(value, variable), 0);
                variable = OPERATION_AT(to);
                NEW_OPERATION(width + OP_MOV_B, COPF_ASSIGN, to, product);
                LOOP_VALUE(value, factor) = 1;
                if (BLOCK(ENTRY_BLOCK, count)) {
                    block = (BLOCK_PLACE) NEW_BLOCK();
                    INSERT_BLOCK_AFTER(START_BLOCK, block, 0);
                    START_BLOCK = block;
                } else
                    block = ENTRY_BLOCK;
                BLOCK(block, first) = first;
                BLOCK(block, count) = NEXT_OPERATION - BLOCK(block, first);
                block = (BLOCK_PLACE) NEW_BLOCK();
                number = NEW_KNOWN_VARIABLE_OPERATION(OPCODE(variable), LEFT(variable), RIGHT(variable));
            } else {
                block = (BLOCK_PLACE) NEW_BLOCK();
                number = NEW_KNOWN_VARIABLE_OPERATION(OPCODE(LOOP_VARIABLE(entry, step_operation)), LEFT(LOOP_VARIABLE(entry, step_operation)),
                                                      RIGHT(LOOP_VARIABLE(entry, step_operation)));
            }
        } else {
            block = (BLOCK_PLACE) NEW_BLOCK();
            number = NEW_CONSTANT_OPERATION(width + OP_CONST_B, step);
        }
        target = NEW_KNOWN_VARIABLE_OPERATION(width + OP_VAR_B, LOOP_VALUE(value, replacement), 0);
        NEW_OPERATION(opcode, COPF_ASSIGN, target, number);
        BLOCK(block, count) = NEXT_OPERATION - BLOCK(block, first);
        INSERT_BLOCK_AFTER(changed, block, 0);
    }
}

/* takes an operation apart that computes the address of a variable, a number and something with 'variable'; 0 when there is more in it */
static int near pascal SPLIT_ADDRESS(unsigned operation, unsigned variable, unsigned far *base, int far *offset)
{
    OPERATION op = OPERATION_AT(operation);
    OPERATION operand;

    if (IS_VARIABLE(op)) {
        if (LEFT(op) == variable)
            return 1;
        if (VARIABLE(LEFT(op), storage) == SC_AUTO || VARIABLE(LEFT(op), storage) == SC_PARAM)
            return 0;
        if (OPCODE(op) == OP_VAR_ADDRESS) {
            if (*base)
                return 0;
            *base = LEFT(op);
            *offset += RIGHT(op);
            return 1;
        }
        return 0;
    }
    if (FLAGS_OF(op) & OPF_NO_OPERANDS) {
        if (OPCODE(op) == OP_VAR_ADDRESS) {
            if (*base)
                return 0;
            if (VARIABLE(LEFT(op), storage) == SC_AUTO || VARIABLE(LEFT(op), storage) == SC_PARAM)
                return 0;
            *base = LEFT(op);
            *offset += RIGHT(op);
        } else {
            int number = INT_VALUE(op);

            *offset = *offset + number;
        }
        return 1;
    }
    if (OPCODE(op) == OP_IMUL_W || OPCODE(op) == OP_IMUL_B || OPCODE(op) == OP_SHL_W || OPCODE(op) == OP_SHL_B) {
        operand = OPERATION_AT(LEFT(op));
        if (LEFT(operand) != variable)
            return 0;
        return 1;
    }
    if (!SPLIT_ADDRESS(RIGHT(op), variable, base, offset))
        return 0;
    if (OPCODE(op) == OP_SUB_W || OPCODE(op) == OP_SUB_B) {
        if (base)                       /* always true: *base is meant (only read in the code) */
            return 0;
        *offset = -*offset;
    }
    return SPLIT_ADDRESS(LEFT(op), variable, base, offset);
}

/* a value of 'variable' that has a new variable and is *base + *offset + variable * factor */
static struct LoopValue near * near pascal FIND_VALUE_OF_VARIABLE(unsigned variable, unsigned far *base, int far *offset)
{
    struct LoopValue near *value;
    int count;

    for (value = LOOP_VALUES, count = LOOP_VALUE_COUNT; count > 0; value++, count--)
        if (LOOP_VALUE(value, variable) == variable && LOOP_VALUE(value, replacement)) {
            *base = 0;
            *offset = 0;
            if (SPLIT_ADDRESS(LOOP_VALUE(value, operation), variable, base, offset))
                return value;
        }
    return 0;
}

/* whether the head of the loop has only these three operations */
static int near pascal HEAD_IS_ONLY_TEST(OPERATION first, OPERATION second, OPERATION third)
{
    OPERATION op;
    unsigned count;

    for (op = OPERATION_AT(BLOCK(LOOP_HEAD, first)), count = BLOCK(LOOP_HEAD, count); count; op++, count--)
        if (!(OP_FLAGS(op) & COPF_DEAD) && op != first && op != second && op != third)
            return 0;
    return 1;
}

/* Before the loop: goes to 'target' when the comparison 'jump' of the variable with 'limit' holds, else to 'other', which comes
   after the loop or is its next block. When the start of the variable is known the answer is known, too. */
static void near pascal TEST_BEFORE_LOOP(unsigned variable, long limit, int jump, BLOCK_PLACE target, BLOCK_PLACE other)
{
    BLOCK_PLACE block, next;
    long start;
    struct LoopVariable near *entry;
    int width;

    entry = LOOP_VARIABLE_OF(variable);
    if (LOOP_VARIABLE(entry, has_start)) {
        start = LOOP_VARIABLE(entry, start);
        switch (jump) {
        case JUMP_JGE:
            start = start >= limit;
            break;
        case JUMP_JLE:
            start = start <= limit;
            break;
        case JUMP_JG:
            start = start > limit;
            break;
        case JUMP_JL:
            start = start < limit;
            break;
        case JUMP_JAE:
            start = (unsigned long) start >= (unsigned long) limit;
            break;
        case JUMP_JBE:
            start = (unsigned long) start <= (unsigned long) limit;
            break;
        case JUMP_JA:
            start = (unsigned long) start > (unsigned long) limit;
            break;
        case JUMP_JB:
            start = (unsigned long) start < (unsigned long) limit;
            break;
        }
        if (start) {
            BLOCK(ENTRY_BLOCK, jump) = JUMP_JMP;
            BLOCK(ENTRY_BLOCK, target) = (unsigned) target;
            BLOCK(BLOCK(ENTRY_BLOCK, target), flags) |= BLOCKF_REGS_UNKNOWN;
            return;
        }
        if (BLOCK(ENTRY_BLOCK, next) == (unsigned) other)
            BLOCK(ENTRY_BLOCK, jump) = JUMP_NONE;
        else {
            BLOCK(ENTRY_BLOCK, jump) = JUMP_JMP;
            BLOCK(ENTRY_BLOCK, target) = (unsigned) other;
            BLOCK(BLOCK(ENTRY_BLOCK, target), flags) |= BLOCKF_REGS_UNKNOWN;
            return;
        }
        return;
    }
    block = (BLOCK_PLACE) NEW_BLOCK();
    width = VARIABLE(variable, kind) == TK_CHAR || VARIABLE(variable, kind) == TK_UCHAR ? 0 : 1;
    NEW_OPERATION(width + OP_CMP_B, 0, NEW_KNOWN_VARIABLE_OPERATION(width + OP_VAR_B, variable, 0),
                  NEW_CONSTANT_OPERATION(width + OP_CONST_B, limit));
    BLOCK(block, count) = NEXT_OPERATION - BLOCK(block, first);
    INSERT_BLOCK_AFTER(ENTRY_BLOCK, block, 0);
    if (BLOCK(block, jump) == JUMP_JMP) {
        next = (BLOCK_PLACE) NEW_BLOCK();
        INSERT_BLOCK_AFTER(block, next, 0);
        ENTRY_BLOCK = next;
    } else
        ENTRY_BLOCK = block;
    BLOCK(block, target) = (unsigned) target;
    BLOCK(BLOCK(block, target), flags) |= BLOCKF_REGS_UNKNOWN;
    BLOCK(block, jump) = jump;
}

#define HAS_CODE(block) \
    (BLOCK(block, kind) == BLOCK_CODE || BLOCK(block, kind) == BLOCK_SWITCH || BLOCK(block, kind) == BLOCK_ASM)
/* the block behind this one that has code */
#define NEXT_WITH_CODE(block) \
    (HAS_CODE(BLOCK(block, next)) ? BLOCK(block, next) : CODE_BLOCK_AFTER((BLOCK_PLACE) BLOCK(block, next)))

/* the test at the head of the loop compares a new variable with its last value, so the old one may be useless */
static void near pascal REPLACE_LOOP_TEST(void)
{
    OPERATION op, left, right;
    unsigned variable, base;
    int offset, number;
    struct LoopValue near *found;
    struct LoopVariable near *entry;
    int jump;
    unsigned target, other, width;

    if (BLOCK(LOOP_HEAD, kind) != BLOCK_CODE)
        return;
    op = OPERATION_AT(BLOCK(LOOP_HEAD, first) + BLOCK(LOOP_HEAD, count) - 1);
    if (OPCODE(op) != OP_CMP_W)
        return;
    left = OPERATION_AT(LEFT(op));
    right = OPERATION_AT(RIGHT(op));
    if (!IS_VARIABLE(left))
        return;
    variable = LEFT(left);
    entry = LOOP_VARIABLE_OF(variable);
    if (LOOP_VARIABLE(entry, state) != LOOPV_COUNTS)
        return;
    if (IS_VARIABLE(right)) {
        unsigned limit = LEFT(right);
        struct LoopVariable near *limit_entry = LOOP_VARIABLE_OF(limit);

        /* so i < n is never replaced: a limit that the loop does not change was meant (probably). BCC 3.0 does keep
           the old test for i < n. */
        if (limit_entry != entry)
            return;
    } else if (OPCODE(right) != OP_CONST_W)
        return;
    found = FIND_VALUE_OF_VARIABLE(variable, &base, &offset);
    if (!found)
        return;
    width = WIDTH_OF(OPERATION_AT(LOOP_VALUE(found, operation)));
    {
        int last;

        if (width == 0) {
            last = (char) INT_VALUE(right);
            offset = (char) offset;
        } else
            last = INT_VALUE(right);
        offset += last * (int) LOOP_VALUE(found, factor);
    }
    jump = BLOCK(LOOP_HEAD, jump);
    if (jump != JUMP_JE && jump != JUMP_JNE) {
        if (jump >= JUMP_JC)
            return;
        if (!HEAD_IS_ONLY_TEST(op, left, right))
            return;
        if (!(BLOCK(LOOP_HEAD, flags) & BLOCKF_LEAVES_LOOP))
            return;
        if (LOOP_VARIABLE(entry, step) != 1 && LOOP_VARIABLE(entry, step) != -1)
            return;
        if (BLOCK(BLOCK(LOOP_HEAD, next), flags) & BLOCKF_IN_LOOP) {
            BLOCK(LOOP_HEAD, jump) = JUMP_JE;
            target = BLOCK(LOOP_HEAD, target);
            other = NEXT_WITH_CODE(LOOP_HEAD);
        } else {
            jump = INVERTED_JUMP(jump);
            BLOCK(LOOP_HEAD, jump) = JUMP_JNE;
            target = NEXT_WITH_CODE(LOOP_HEAD);
            other = BLOCK(LOOP_HEAD, target);
        }
        TEST_BEFORE_LOOP(LEFT(left), LONG_VALUE(right), jump, (BLOCK_PLACE) target, (BLOCK_PLACE) other);
        number = LOOP_VARIABLE(entry, step) * LOOP_VALUE(found, factor);
        switch (jump) {
        case JUMP_JL:
        case JUMP_JB:
            if (number < 0)
                offset += number;
            else
                offset -= number;
            break;
        case JUMP_JG:
        case JUMP_JA:
            if (number < 0)
                offset -= number;
            else
                offset += number;
            break;
        }
    }
    LEFT(left) = LOOP_VALUE(found, replacement);
    OPCODE(left) = width + OP_VAR_B;
    if (base) {
        OPCODE(right) = OP_VAR_ADDRESS;
        LEFT(right) = base;
        RIGHT(right) = offset;
    } else {
        LEFT(right) = offset;
        RIGHT(right) = offset << 16;
        OPCODE(right) = width + OP_CONST_B;
    }
    OPCODE(op) = width + OP_CMP_B;
}

/* whether a way from the block leads out of the loop */
static void near pascal MARK_LOOP_EXIT(BLOCK_PLACE block)
{
    struct SwitchCase far *member;

    if (BLOCK(block, kind) == BLOCK_SWITCH) {
        for (member = BLOCK_EXTRA(block, data); member; member = member->next)
            if (!(BLOCK(member->target, flags) & BLOCKF_IN_LOOP))
                BLOCK(block, flags) |= BLOCKF_LEAVES_LOOP;
        if (!(BLOCK(BLOCK(block, target), flags) & BLOCKF_IN_LOOP))
            BLOCK(block, flags) |= BLOCKF_LEAVES_LOOP;
    } else if (BLOCK(block, kind) == BLOCK_ASM)
        LOOP_EXIT_COUNT++;
    else if (BLOCK(block, kind) == BLOCK_CODE) {
        if (BLOCK(block, jump) && !(BLOCK(BLOCK(block, target), flags) & BLOCKF_IN_LOOP))
            BLOCK(block, flags) |= BLOCKF_LEAVES_LOOP;
        else if (BLOCK(block, jump) != JUMP_JMP && BLOCK(block, next) && !(BLOCK(BLOCK(block, next), flags) & BLOCKF_IN_LOOP))
            BLOCK(block, flags) |= BLOCKF_LEAVES_LOOP;
    }
    if (BLOCK(block, flags) & BLOCKF_LEAVES_LOOP)
        LOOP_EXIT_COUNT++;
}

/* the work on one loop */
static void near pascal IMPROVE_LOOP(BLOCK_PLACE head)
{
    struct LoopBlock near *entry;
    struct Variable near *variable;
    BLOCK_PLACE block;
    struct LoopVariable near *record;
    int count;
    enum BlockEffect effects = 0;
    int is_innermost = 1;

    LOOP_VARIABLES = (struct LoopVariable near *) TABLE_EXTEND(&LOOP_DATA, LOOP_VARIABLE_COUNT * sizeof(struct LoopVariable));
    OPERATION_VALUES = (struct LoopValue near * near *) TABLE_EXTEND(&LOOP_DATA, NEXT_OPERATION * sizeof(unsigned));
    LOOP_VALUES = (struct LoopValue near *) TABLE_EXTEND(&LOOP_DATA, 0);
    LOOP_VALUE_COUNT = 0;
    LOOP_EXIT_COUNT = 0;
    LOOP_HEAD = head;
    for (count = LOOP_VARIABLE_COUNT, record = LOOP_VARIABLES; count > 0; count--, record++) {
        LOOP_VARIABLE(record, state) = LOOPV_UNCHANGED;
        LOOP_VARIABLE(record, has_start) = 0;
        LOOP_VARIABLE(record, step_is_variable) = 0;
    }
    FOR_LOOP_BLOCKS(entry, head) {
        BLOCK(LOOP_BLOCK(entry, block), flags) |= BLOCKF_IN_LOOP;
        if (LOOP_BLOCK(entry, block) != (unsigned) head && BLOCK(LOOP_BLOCK(entry, block), flags) & BLOCKF_LOOP_HEAD)
            is_innermost = 0;
        effects |= FIND_CHANGED_VARIABLES((BLOCK_PLACE) LOOP_BLOCK(entry, block));
    }
    for (variable = (struct Variable near *) 2; (unsigned) variable < VARIABLES.used; variable++)
        if (effects & BLOCK_CALLS && VARIABLE(variable, flags) & VARF_IN_MEMORY ||
            effects & BLOCK_STORES && VARIABLE(variable, flags) & VARF_ADDRESS_TAKEN ||
            effects & BLOCK_STORES && VARIABLE(variable, storage) <= SC_STATIC ||
            VARIABLE(variable, flags) & VARF_VOLATILE)
            LOOP_VARIABLE(LOOP_VARIABLE_OF(variable), state) = LOOPV_CHANGED;
    FOR_LOOP_BLOCKS(entry, head) {
        block = (BLOCK_PLACE) LOOP_BLOCK(entry, block);
        MARK_LOOP_EXIT(block);
        FIND_LOOP_VALUES(block);
    }
    FOR_LOOP_BLOCKS(entry, head)
        CHOOSE_VALUES((BLOCK_PLACE) LOOP_BLOCK(entry, block));
    ENTRY_BLOCK = FIND_ENTRY_BLOCK();
    if (ENTRY_BLOCK) {
        FIND_START_VALUES();
        MAKE_REPLACEMENTS();
        if (is_innermost)
            REPLACE_LOOP_TEST();
        SET_REPLACEMENTS();
        READ_REPLACEMENTS();
        STEP_REPLACEMENTS();
    }
    FOR_LOOP_BLOCKS(entry, head)
        BLOCK(LOOP_BLOCK(entry, block), flags) &= ~(BLOCKF_IN_LOOP | BLOCKF_LEAVES_LOOP);
    LOOP_DATA.free = 0;
    LOOP_DATA.used = 0;
}

/* the loops inside a loop, the innermost first */
static void near pascal IMPROVE_INNER_LOOPS(BLOCK_PLACE head)
{
    struct LoopBlock near *entry;

    BLOCK(head, flags) |= BLOCKF_LOOP_DONE;
    FOR_LOOP_BLOCKS(entry, head) {
        BLOCK_PLACE block = (BLOCK_PLACE) LOOP_BLOCK(entry, block);

        if (BLOCK(block, flags) & BLOCKF_LOOP_DONE)
            continue;
        if (!(BLOCK(block, flags) & BLOCKF_LOOP_HEAD))
            continue;
        IMPROVE_INNER_LOOPS(block);
        IMPROVE_LOOP(block);
    }
}

void far pascal REPLACE_INDUCTION_VARIABLES(void)
{
    BLOCK_PLACE block;

    if (!INDUCTION_VARIABLES)
        return;
    for (block = (BLOCK_PLACE) CODE_FUNCTION.first_block; block; block = (BLOCK_PLACE) BLOCK(block, next))
        BLOCK(block, flags) &= ~(BLOCKF_IN_LOOP | BLOCKF_LEAVES_LOOP | BLOCKF_LOOP_DONE);
    for (block = (BLOCK_PLACE) CODE_FUNCTION.first_block; block; block = (BLOCK_PLACE) BLOCK(block, next)) {
        if (!(BLOCK(block, flags) & BLOCKF_LOOP_HEAD))
            continue;
        if (BLOCK(block, flags) & BLOCKF_LOOP_DONE)
            continue;
        IMPROVE_INNER_LOOPS(block);
        IMPROVE_LOOP(block);
    }
}

/* whether the head of a loop is only a test like i < n that leaves the loop */
static int near pascal CAN_TEST_AT_END(BLOCK_PLACE head)
{
    OPERATION op;
    struct LoopBlock near *entry;
    int target, is_inside;

    if (BLOCK(head, count) != 3 && BLOCK(head, count) != 4)
        return 0;
    op = OPERATION_AT(BLOCK(head, first));
    if (OPCODE(op) == OP_LINE)
        op++;
    if (IS_VARIABLE(op))
        op++;
    else
        return 0;
    if (IS_VARIABLE(op))
        op++;
    else
        return 0;
    if (OPCODE(op) < OP_CMP_B || OPCODE(op) > OP_CMP_W)
        return 0;
    if (BLOCK(head, jump) == JUMP_JLE || BLOCK(head, jump) == JUMP_JBE)
        ;                               /* match: the code has this test, and nothing depends on it */
    if (BLOCK(head, jump) != JUMP_JL && BLOCK(head, jump) != JUMP_JB)
        return 0;
    is_inside = 0;
    target = BLOCK(head, target);
    FOR_LOOP_BLOCKS(entry, head)
        if (LOOP_BLOCK(entry, block) == target) {
            is_inside = 1;
            break;
        }
    return is_inside;
}

/* puts a copy of the test at the head of a loop behind the block before the loop, where it was a jump to the head */
static void far pascal COPY_TEST_BEFORE_LOOP(BLOCK_PLACE entry, BLOCK_PLACE head)
{
    BLOCK_PLACE block;
    unsigned number, left, right;
    OPERATION op;

    if (BLOCK(entry, jump) == JUMP_JMP) {
        block = (BLOCK_PLACE) NEW_BLOCK();
        number = BLOCK(head, first) + BLOCK(head, count) - 1;
        op = OPERATION_AT(number);
        left = COPY_OPERATION(LEFT(op));
        right = COPY_OPERATION(RIGHT(op));
        NEW_OPERATION(OPCODE(op), 0, left, right);
        BLOCK(block, count) = NEXT_OPERATION - BLOCK(block, first);
        INSERT_BLOCK_AFTER(entry, block, 1);
        BLOCK(block, jump) = INVERTED_JUMP(BLOCK(head, jump));
        BLOCK(block, target) = NEXT_WITH_CODE(head);
    }
}

void far pascal TEST_LOOPS_AT_THEIR_END(void)
{
    BLOCK_PLACE block;
    int is_changed = 0;

    for (block = (BLOCK_PLACE) CODE_FUNCTION.first_block; block; block = (BLOCK_PLACE) BLOCK(block, next))
        if (BLOCK(block, flags) & BLOCKF_LOOP_HEAD && CAN_TEST_AT_END(block)) {
            COPY_TEST_BEFORE_LOOP((BLOCK_PLACE) BLOCK_INFO(block, loop_entry), block);
            is_changed = 1;
        }
    if (is_changed) {
        for (block = (BLOCK_PLACE) CODE_FUNCTION.first_block; block; block = (BLOCK_PLACE) BLOCK(block, next))
            BLOCK(block, flags) &= ~BLOCKF_REGS_UNKNOWN;
        RESOLVE_JUMP_TARGETS();
    }
}
