/* in BCC: 52 at 0A0E */
/* in the IDE: 132 at 09FB */
/* opts in the IDE: -K -b- */
/* CROSSJMP.C: cross jumping. When several blocks go on at the same place and end with the same instructions, these are kept once:
   in a block of their own, which one of the others runs into and the rest jump to. This makes the program smaller but not faster.
   It comes after the registers are given out, so the values of both blocks must also be in the same registers. */
#include "CODE.H"
#include "OPCODE.H"
#include "OPTIONS.H"

int CROSS_JUMP_CHANGED;

/* Is there a constant right before an operation that reads memory: the displacement of its address? Shifting the unsigned right half
   by 16 below loses the high word (only read in the code). */
#define IS_CONSTANT(op)     (OPCODE(op) == OP_CONST_W && OP_FLAGS(op) & COPF_DEAD)

#define LONG_OPERAND(op)    (LEFT(op) + ((unsigned long) RIGHT(op) << 16))

/* Do two operations have the same value? LEFT and RIGHT are their numbers, 0 for none. */
static int far pascal OPERAND_TREES_EQUAL(unsigned left, unsigned right)
{
    struct Operation near *operation;
    register unsigned op1, op2;

    if (!left)
        return right == 0;
    if (!right)
        return 0;
    op1 = left * 2;
    op2 = right * 2;
    if (!(OP_FLAGS(op1) & COPF_FOLDED) && !(OP_FLAGS(op2) & COPF_FOLDED))
        return (byte) OP_REGISTER(op1) == (byte) OP_REGISTER(op2);
        if (OPCODE(op1) != OPCODE(op2) || OP_FLAGS(op1) != OP_FLAGS(op2) ||
            (byte) OP_REGISTER(op1) != (byte) OP_REGISTER(op2))
        return 0;
    operation = &OPERATIONS[OPCODE(op1)];
    if (operation->flags & OPF_VARIABLE) {
        unsigned variable1, variable2;

        variable1 = LEFT(op1);
        variable2 = LEFT(op2);
        if (VARIABLE(variable1, flags) & VARF_IN_REGISTER && VARIABLE(variable2, flags) & VARF_IN_REGISTER)
            return VARIABLE(variable1, register_) == VARIABLE(variable2, register_);
        return variable1 == variable2 && RIGHT(op1) == RIGHT(op2);
    } else if (operation->flags & OPF_NO_OPERANDS) {
        return LONG_OPERAND(op1) == LONG_OPERAND(op2);
    } else if (operation->flags & OPF_NO_USE) {
        return LEFT(op1) == LEFT(op2);
    } else {
        unsigned previous1, previous2, constant1, constant2;

        if (OPCODE(op1) >= OP_MEM_B && OPCODE(op1) <= OP_MEM_HIGH) {
            previous1 = op1 + -2;
            previous2 = op2 + -2;
            if (OPCODE(op1) == OP_MEM_LOW)
                previous1 -= 2;
            if (OPCODE(op2) == OP_MEM_LOW)
                previous2 -= 2;
            if (IS_CONSTANT(previous1))
                constant1 = LEFT(previous1) + (RIGHT(previous1) << 16);
            else
                constant1 = 0;
            if (IS_CONSTANT(previous2))
                constant2 = LEFT(previous2) + (RIGHT(previous2) << 16);
            else
                constant2 = 0;
            if (constant1 != constant2)
                return 0;
        }
        return OPERAND_TREES_EQUAL(LEFT(op1), LEFT(op2)) && OPERAND_TREES_EQUAL(RIGHT(op1), RIGHT(op2));
    }
}

/* how many records of REGISTER_HISTORY belong to a block */
static int far pascal COUNT_HISTORY(unsigned block)
{
    struct RegisterHistory near *record;
    unsigned count, first, last;

    first = BLOCK(block, first);
    last = first + BLOCK(block, count) - 1;
    record = (struct RegisterHistory near *) BLOCK_EXTRA(block, history);
    count = 0;
    while ((unsigned) record < REGISTER_HISTORY.used && HISTORY(record, operation) >= first && HISTORY(record, operation) <= last) {
        record++;
        count++;
    }
    return count;
}

/* BLOCK(block, first). match: in two of its places the function below reads the field in another way than in the others, as the order of
   the code shows: an expression with it is not the same to the optimizer. This is one way that does it. */
#define FIRST_OF(block)     (&BLOCK(block, count))[-1]

/* Compares two blocks from their ends. The part that is the same becomes a new block behind RIGHT, and LEFT jumps to it. Returns the
   new block, or RIGHT when there is no such part. Not equal yet, but as long as Borland's: BCC.EXE has the numbers of the two last
   operations in the other order in front of the loop over the records, and adds the one of RIGHT where the records of LEFT end
   in the usual order (written so here, the compiler would take the number from before the loop). */
static unsigned far pascal SPLIT_COMMON_TAIL(unsigned left, unsigned right)
{
    unsigned count1, count2;
    OPERATION op1, op2, op;
    unsigned records1, records2;
    struct RegisterHistory near *record1, near *record2;
    unsigned found, equal, block;
    struct Operation near *operation;

    count1 = BLOCK(left, count);
    count2 = BLOCK(right, count);
    op1 = OPERATION_AT(BLOCK(left, first) + count1 - 1);
    op2 = OPERATION_AT(BLOCK(right, first) + count2 - 1);
    records1 = COUNT_HISTORY(left);
    records2 = COUNT_HISTORY(right);
    record1 = (struct RegisterHistory near *) BLOCK_EXTRA(left, history) + records1 - 1;
    record2 = (struct RegisterHistory near *) BLOCK_EXTRA(right, history) + records2 - 1;
    found = 0;
    while (count1 && count2) {
        if (OP_FLAGS(op1) & COPF_DEAD) {
            op1--;
            count1--;
            continue;
        }
        if (OP_FLAGS(op2) & COPF_DEAD) {
            op2--;
            count2--;
            continue;
        }
    if (OPCODE(op1) != OPCODE(op2) || OP_FLAGS(op1) != OP_FLAGS(op2) || (byte) OP_REGISTER(op1) != (byte) OP_REGISTER(op2))
            break;
        if (OPCODE(op1) == OP_AT_SP)
            return 0;
        operation = &OPERATIONS[OPCODE(op1)];
        if (operation->flags & OPF_VARIABLE) {
            unsigned variable1, variable2;

            variable1 = LEFT(op1);
            variable2 = LEFT(op2);
            if (VARIABLE(variable1, flags) & VARF_IN_REGISTER && VARIABLE(variable2, flags) & VARF_IN_REGISTER) {
                if (VARIABLE(variable1, register_) != VARIABLE(variable2, register_))
                    break;
            } else if (variable1 != variable2 || RIGHT(op1) != RIGHT(op2))
                break;
        } else if (operation->flags & OPF_NO_OPERANDS) {
            if (LONG_OPERAND(op1) != LONG_OPERAND(op2))
                break;
        } else if (operation->flags & OPF_NO_USE) {
            if (LEFT(op1) != LEFT(op2))
                break;
        } else {
            OPERATION previous1, previous2;
            unsigned constant1, constant2;

            if (OPCODE(op1) >= OP_MEM_B && OPCODE(op1) <= OP_MEM_HIGH) {
                previous1 = op1 - 1;
                previous2 = op2 - 1;
                if (OPCODE(op1) == OP_MEM_LOW)
                    previous1--;
                if (OPCODE(op2) == OP_MEM_LOW)
                    previous2--;
                if (IS_CONSTANT(previous1))
                    constant1 = LEFT(previous1) + (RIGHT(previous1) << 16);
                else
                    constant1 = 0;
                if (IS_CONSTANT(previous2))
                    constant2 = LEFT(previous2) + (RIGHT(previous2) << 16);
                else
                    constant2 = 0;
                if (constant1 != constant2)
                    break;
            }
            if (!OPERAND_TREES_EQUAL(LEFT(op1), LEFT(op2)) || !OPERAND_TREES_EQUAL(RIGHT(op1), RIGHT(op2)))
                break;
        }
        /* what moved between registers before the two operations must be the same as well */
        equal = 1;
        for (;;) {
            if (!records1 || HISTORY(record1, operation) != FIRST_OF(left) + count1 - 1) {
                equal = !records2 || HISTORY(record2, operation) != FIRST_OF(right) + count2 - 1;
                break;
            }
            if (!records2 || HISTORY(record2, operation) != BLOCK(right, first) + count2 - 1) {
                equal = 0;
                break;
            }
            if (HISTORY(record1, action) != HISTORY(record2, action) || HISTORY(record1, is_word) != HISTORY(record2, is_word) ||
                HISTORY(record1, register_) != HISTORY(record2, register_) ||
                (byte) OP_REGISTER(HISTORY(record1, value) * 2) != (byte) OP_REGISTER(HISTORY(record2, value) * 2)) {
                equal = 0;
                break;
            }
            record1--;
            record2--;
            records1--;
            records2--;
        }
        if (!equal)
            break;
        count1--;
        op1--;
        count2--;
        op2--;
        found = 1;
    }
    if (found) {
        /* not when something before it is in the stack */
        for (op = op1, equal = count1; equal; equal--, op--)
            if (OPCODE(op) == OP_AT_SP)
                return 0;
        for (op = op2, equal = count2; equal; equal--, op--)
            if (OPCODE(op) == OP_AT_SP)
                return 0;
        block = NEW_BLOCK();
        BLOCK(block, kind) = BLOCK_CODE;
        BLOCK(block, jump) = BLOCK(right, jump);
        BLOCK(block, target) = BLOCK(right, target);
        BLOCK(right, jump) = JUMP_NONE;
        BLOCK(right, target) = 0;
        BLOCK(block, count) = BLOCK(right, count) - count2;
        BLOCK(block, first) = BLOCK(right, first) + count2;
        BLOCK(right, count) = count2;
        BLOCK(left, count) = count1;
        BLOCK(block, next) = BLOCK(right, next);
        record2 = (struct RegisterHistory near *) BLOCK_EXTRA(right, history);
        while ((unsigned) record2 < REGISTER_HISTORY.used && HISTORY(record2, operation) &&
               HISTORY(record2, operation) < BLOCK(block, first))
            record2++;
        BLOCK_EXTRA(block, history) = (unsigned) record2;
        BLOCK(right, next) = block;
        BLOCK(BLOCK(block, next), previous) = block;
        BLOCK(block, previous) = right;
        BLOCK(left, target) = block;
        BLOCK(block, flags) = BLOCKF_REGS_UNKNOWN;
        if (!count1 || !count2)
            CROSS_JUMP_CHANGED = 1;
        return block;
    }
    return right;
}

/* does it for the whole function, until there is nothing more to find */
void far pascal CROSS_JUMP_PASS(void)
{
    unsigned block, place, kept, other, previous, runs_on;

    if (OPTIMIZE_SPEED)
        return;
    do {
        CROSS_JUMP_CHANGED = 0;
        for (block = CODE_FUNCTION.first_block; block; block = BLOCK(block, next))
            BLOCK_EXTRA(block, arrivals) = 0;
        /* where does each block really go on? It goes into the list of that place: the one that runs into it first */
        for (block = CODE_FUNCTION.first_block; block; block = BLOCK(block, next)) {
            if (BLOCK(block, kind) == BLOCK_CODE && BLOCK(block, count)) {
                if (BLOCK(block, jump) == JUMP_JMP) {
                    place = BLOCK(block, target);
                    runs_on = 0;
                } else if (BLOCK(block, jump) == JUMP_NONE) {
                    place = BLOCK(block, next);
                    runs_on = 1;
                    if (!place)
                        continue;
                } else
                    continue;
                while (BLOCK(place, next)) {
                    if (BLOCK(place, kind) == BLOCK_SCOPE_ENTRY || BLOCK(place, kind) == BLOCK_SCOPE_EXIT)
                        place = BLOCK(place, next);
                    else if (BLOCK(place, kind) == BLOCK_CODE && !BLOCK(place, count)) {
                        if (BLOCK(place, jump) == JUMP_NONE)
                            place = BLOCK(place, next);
                        else if (BLOCK(place, jump) == JUMP_JMP) {
                            place = BLOCK(place, target);
                            runs_on = 0;
                            break;
                        } else
                            break;
                    } else
                        break;
                }
                if (!runs_on) {
                    BLOCK(block, jump) = JUMP_JMP;
                    BLOCK(block, target) = place;
                }
                if (runs_on || !BLOCK_EXTRA(place, arrivals)) {
                    BLOCK_EXTRA(block, next_arrival) = BLOCK_EXTRA(place, arrivals);
                    BLOCK_EXTRA(place, arrivals) = block;
                } else {
                    BLOCK_EXTRA(block, next_arrival) = BLOCK_EXTRA(BLOCK_EXTRA(place, arrivals), next_arrival);
                    BLOCK_EXTRA(BLOCK_EXTRA(place, arrivals), next_arrival) = block;
                }
            }
        }
        for (block = CODE_FUNCTION.first_block; block; block = BLOCK(block, next))
            for (place = BLOCK_EXTRA(block, arrivals); place; place = BLOCK_EXTRA(place, next_arrival)) {
                kept = place;
                previous = place;
                other = BLOCK_EXTRA(place, next_arrival);
                while (other) {
                    kept = SPLIT_COMMON_TAIL(other, kept);
                    if (kept != place) {
                        other = BLOCK_EXTRA(other, next_arrival);
                        BLOCK_EXTRA(previous, next_arrival) = other;
                    } else {
                        previous = other;
                        other = BLOCK_EXTRA(other, next_arrival);
                    }
                }
            }
    } while (CROSS_JUMP_CHANGED);
}
