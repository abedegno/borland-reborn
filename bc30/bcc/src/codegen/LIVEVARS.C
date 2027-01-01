/* in BCC: 69 at 0000 */
/* in the IDE: 129 at 004A */
/* opts in the IDE: -K -b- */
/* LIVEVARS.C: -Oe and -Ob. Finds where in a function the value of a variable is still needed (where the variable is live). After this
       a = f(); b = a + 1; g(b);
   has no more use for the value of a behind the second statement, so b can have the same register: REGALLOC.C takes the sets
   that are made here for that. With -Ob a store whose value nobody needs goes:
       n = 1; n = 2; g(n);      becomes      n = 2; g(n);
   FIND_LIVE_VARIABLES first looks at each block by itself: which variables it reads before it writes them, and which it writes.
   Then the sets go from each block to those before it until nothing changes: what is needed at the end of a block is what the
   blocks behind it need at their start, and what is needed at its start is that, without what the block writes, and with what it
   reads. At last FIND_LIVE_SET_OF_BLOCK goes through every block from its end, drops stores and makes the list of accesses.
   A variable of a switch, a loop or a goto needs nothing special, as the jumps are at the ends of the blocks. Variables whose
   address was taken, and those that are not local, count as read by every call and every read through a pointer.
   One kind of read is forgotten: OP_MEM_LOW and OP_MEM_HIGH, the two words of a long or a far pointer behind a pointer. So with -O2
   the store in
       long f(long x) { long q; long *p = &q; q = x; return *p; }
   is dropped, and f returns what was on the stack (seen in the code of BCC 3.0, -ml -O2).
   It relies on BLOCKS (the jumps lead to blocks that are code), COPF_WRITTEN at the targets of stores, and TARGET_VARIABLES. */
#include "CODE.H"
#include "OPTIONS.H"
#include "KIND.H"
#include "SYMCLASS.H"

int SELECT_MAY_GO;
int LIVE_BLOCK_COUNT;
int LIVE_VARIABLE_COUNT;                /* also the number of the variables that got none of their own: they are always needed */
int LIVE_SET_BYTES;                     /* the size of a set of variables */
/* While the sets go from block to block, BlockData.fragment is the place of four sets one after the other: what is needed at the end
   of the block, what is needed at its start, what it reads first, and what it writes. Later it is the number of a set from LIVE_SETS on,
   of what is needed at the end, and there is no more than that. */
unsigned AT_READ;                       /* the third set, from the first one on */
unsigned AT_WRITTEN;                    /* the fourth */
unsigned BLOCK_SETS_SIZE;               /* of all four */
unsigned BLOCK_SETS;
unsigned LIVE_SETS;
unsigned WORK_SET;                      /* to work with */
unsigned OUTSIDE_SET;                   /* variables that calls and pointers can reach */
unsigned GLOBAL_SET;                    /* those that are needed when the function has returned */

/* how many bytes the operations from OP_VAR_B on read or write */
static byte VARIABLE_OPERATION_SIZES[] = { 1, 2, 2, 4, 8, 10 };

#define FIRST_VARIABLE      ((struct Variable near *) 2)
#define SET_ADDRESS(set)    MK_FP(LIVENESS.segment, set)
/* the byte of a set at this place. A set is given by the place of its first byte in LIVENESS. */
#define SET_BYTE(set)       (*(byte far *) MK_FP(LIVENESS.segment, set))
#define IS_VARIABLE(op)     ((OPERATIONS[OPCODE(op)].flags & (OPF_VARIABLE | OPF_CALL)) == OPF_VARIABLE)
#define IS_COPY(op)         (OPCODE(op) >= OP_COPY_B && OPCODE(op) <= OP_COPY_W_SAME)
#define IS_CALL(op)         (OPCODE(op) >= OP_CALL_NEAR_PTR && OPCODE(op) <= OP_CALL_FAR)
#define IS_MEMORY(op)       (OPCODE(op) >= OP_MEM_B && OPCODE(op) <= OP_MEM_LDBL)
/* a variable, or a copy of one in a register */
#define NAMES_VARIABLE(op)  (IS_VARIABLE(op) || IS_COPY(op) && IS_VARIABLE(OPERATION_AT(LEFT(op))))
/* and which it is */
#define GET_VARIABLE(variable, op) \
    if (IS_COPY(op) && IS_VARIABLE(OPERATION_AT(LEFT(op)))) \
        variable = (struct Variable near *) LEFT(OPERATION_AT(LEFT(op))); \
    else \
        variable = (struct Variable near *) LEFT(op)
/* where a variable is in a set */
#define GET_BIT(variable, place, bit) \
    place = VARIABLE(variable, number); \
    bit = 1 << (place & 7); \
    place >>= 3
#define ALL_VARIABLES(variable) \
    variable = FIRST_VARIABLE; (unsigned) variable < VARIABLES.used; variable++
/* whether the operation writes all of the variable, so that its old value is not needed */
#define IS_WHOLE(opcode, variable) \
    (VARIABLE_OPERATION_SIZES[(opcode) - OP_VAR_B] == KIND_SIZES[VARIABLE(variable, kind)].size)
/* puts a variable into the list of accesses, when its value begins to be needed or is not needed any more. 'count' is the place of the
   operation in its block, counted from 1. */
#define ADD_ACCESS(access, block, count, accessed) \
    access = (struct Access near *) TABLE_EXTEND(&LIVENESS, sizeof(struct Access)); \
    ACCESS(access, number) = BLOCK(block, first) + (count) - 1; \
    ACCESS(access, variable) = (unsigned) (accessed)

static void far pascal ADD_SET(byte near *to, byte near *from, unsigned count)
{
    while (count) {
        SET_BYTE(to) |= SET_BYTE(from);
        from++;
        to++;
        count--;
    }
}

static void far pascal SUBTRACT_SET(byte near *to, byte near *from, unsigned count)
{
    while (count) {
        SET_BYTE(to) &= ~SET_BYTE(from);
        from++;
        to++;
        count--;
    }
}

static int far pascal SETS_DIFFER(byte near *first, byte near *second, unsigned count)
{
    while (count) {
        if (SET_BYTE(first++) != SET_BYTE(second++))
            return 1;
        count--;
    }
    return 0;
}

/* marks the operations of the target of a store whose value is a comma expression, as in a[i] = (f(), x): they stand before those
   of the comma expression, but what they read is read behind them */
static void near pascal MARK_TARGET(register OPERATION op)
{
    unsigned long flags = OPERATIONS[OPCODE(op)].flags;
    unsigned right = RIGHT(op);
    unsigned left = LEFT(op);

    if (left && flags & OPF_LEFT_OP)
        MARK_TARGET(OPERATION_AT(left));
    if (right && flags & OPF_RIGHT_OP)
        MARK_TARGET(OPERATION_AT(right));
    OP_FLAGS(op) |= COPF_IN_TARGET;
}

/* finds what a block reads before it writes it, and what it writes. It goes through the block from its end, so that a read that
   comes before a write is seen after it. */
static void far pascal FIND_BLOCK_ACCESSES(BLOCK_PLACE block)
{
    unsigned count = BLOCK(block, count);
    register OPERATION op = OPERATION_AT(BLOCK(block, first) + count - 1);
    byte near *read = (byte near *) (BLOCK_EXTRA(block, fragment) + AT_READ);
    byte near *written = (byte near *) (BLOCK_EXTRA(block, fragment) + AT_WRITTEN);
    int ends_in_test = BLOCK(block, jump) != JUMP_NONE && BLOCK(block, jump) != JUMP_JMP;
    struct Variable near * near *target = TARGET_AT(BLOCK(block, first)) + count - 1;
    unsigned place;
    byte bit;
    OPERATION left, right;

    for (; count; count--, op--, target--) {
        if (OP_FLAGS(op) & COPF_DEAD)
            continue;
        if (NAMES_VARIABLE(op)) {
            register struct Variable near *variable;
            GET_VARIABLE(variable, op);
            if (!variable)
                continue;
            GET_BIT(variable, place, bit);
            if (OP_FLAGS(op) & COPF_WRITTEN) {
                if (!IS_WHOLE(OPCODE(op), variable))
                    continue;
                SET_BYTE(read + place) &= ~bit;
                SET_BYTE(written + place) |= bit;
            } else
                SET_BYTE(read + place) |= bit;
        } else if (IS_MEMORY(op) || IS_CALL(op))
            ADD_SET(read, (byte near *) OUTSIDE_SET, LIVE_SET_BYTES);
        else if ((OP_FLAGS(op) & (COPF_ASSIGN | COPF_USED)) == COPF_ASSIGN &&
                 !(ends_in_test && BLOCK(block, count) == count)) {
            left = OPERATION_AT(LEFT(op));
            right = OPERATION_AT(RIGHT(op));
            if (OPCODE(right) == OP_SEQUENCE)
                MARK_TARGET(left);
            if (op - 1 == left && count > 1 && !(OP_FLAGS(left) & COPF_WRITTEN) && IS_VARIABLE(left)) {
                count--;
                op--;
                target--;
            }
        }
        if ((unsigned) target < TARGET_VARIABLES.used) {
            register struct Variable near *variable;

            if ((variable = TARGET_VARIABLE(target)) != 0) {
                GET_BIT(variable, place, bit);
                SET_BYTE(read + place) &= ~bit;
                SET_BYTE(written + place) |= bit;
            }
        }
    }
    place = (unsigned) LIVE_VARIABLE_COUNT >> 3;
    bit = 1 << (LIVE_VARIABLE_COUNT & 7);
    SET_BYTE(read + place) |= bit;
    SET_BYTE(written + place) &= ~bit;
}

/* gives the variables their bits; when there are more than 'limit', the last ones share one. The result is one more than the last
   number, or the one that they share. */
static int far pascal NUMBER_VARIABLES(unsigned limit)
{
    register struct Variable near *variable;
    register unsigned number;

    for (variable = FIRST_VARIABLE, number = 0; (unsigned) variable < VARIABLES.used; variable++) {
        VARIABLE(variable, number) = number;
        if (limit - 1 > number)
            number++;
    }
    return number;
}

/* takes away an operation whose value is not used, and then its operands. What does more than compute a value stays: a call, and
   an assignment (it only loses COPF_USED). 1 when its value is not used any more; the operation that uses it can go, too. */
int far pascal DROP_UNUSED_OPERATION(unsigned operation)
{
    if (!operation)
        return 0;
    else {
        register OPERATION op;
        struct Variable near * near *target;
        unsigned long flags;
        int drop_operands, drop_it;

        op = OPERATION_AT(operation);
        if (OP_FLAGS(op) & COPF_DEAD)
            return 1;
        target = TARGET_AT(operation);
        if (OPCODE(op) == OP_SELECT) {
            if (SELECT_MAY_GO) {
                DROP_UNUSED_OPERATION(LEFT(op));
                OP_FLAGS(op) |= COPF_DEAD;
                SELECT_MAY_GO = 1;
                return 1;
            }
            return 0;
        }
        if (OPCODE(op) == OP_SEQUENCE) {
            SELECT_MAY_GO = 1;
            DROP_UNUSED_OPERATION(LEFT(op));
            DROP_UNUSED_OPERATION(RIGHT(op));
            SELECT_MAY_GO = 0;
        }
        if (IS_COPY(op)) {
            if (OP_FLAGS(OPERATION_AT(LEFT(op))) & COPF_COPIED) {
                register OPERATION operand;

                operand = OPERATION_AT(LEFT(op));
                if (operand && OP_FLAGS(operand) & COPF_COPIED)
                    OP_FLAGS(operand) &= ~COPF_COPIED;
                operand = OPERATION_AT(RIGHT(op));
                if (operand && OP_FLAGS(operand) & COPF_COPIED)
                    OP_FLAGS(operand) &= ~COPF_COPIED;
                OP_FLAGS(op) |= COPF_DEAD;
                return 1;
            }
        }
        if ((unsigned) target <= TARGET_VARIABLES.used && TARGET_VARIABLE(target))
            return 0;
        if (IS_CALL(op) || OP_FLAGS(op) & COPF_ASSIGN && !(OPERATIONS[OPCODE(op)].flags & OPF_FPU)) {
            OP_FLAGS(op) &= ~COPF_USED;
            return 1;
        } else {
            register int dropped;

            flags = OPERATIONS[OPCODE(op)].flags;
            dropped = 1;
            if (OPCODE(op) == OP_MEM_HIGH && OP_FLAGS(op) & COPF_USED && OPCODE(op + 1) == OP_MEM_LOW &&
                !(OP_FLAGS(op + 1) & COPF_DEAD)) {
                drop_operands = 0;
                drop_it = 1;
            } else if (OPCODE(op) == OP_MEM_LOW && OP_FLAGS(op) & COPF_USED && OPCODE(op - 1) == OP_MEM_HIGH) {
                drop_operands = 0;
                drop_it = 1;
            } else
                drop_operands = drop_it = 1;
            if (flags & OPF_LEFT_OP && LEFT(op) && drop_operands)
                dropped = DROP_UNUSED_OPERATION(LEFT(op));
            if (dropped && flags & OPF_RIGHT_OP && RIGHT(op) && drop_operands)
                dropped = DROP_UNUSED_OPERATION(RIGHT(op));
            if (dropped && OP_FLAGS(op) & COPF_PAIR_SECOND &&
                (OPCODE(op) == OP_IDIV_W || OPCODE(op) == OP_IDIV_B || OPCODE(op) == OP_IMOD_W || OPCODE(op) == OP_IMOD_B) &&
                !(OP_FLAGS(OPERATION_AT(operation - 1)) & COPF_USED))
                OP_FLAGS(op - 1) |= COPF_DEAD;
            if (dropped && drop_it) {
                OPTIMIZATIONS_DONE |= 0x100;
                OP_FLAGS(op) |= COPF_DEAD;
            }
            return dropped;
        }
    }
}

/* does the work of FIND_LIVE_SET_OF_BLOCK for the operations of the target of a store with a comma expression; see MARK_TARGET. Those that
   have the mark are left out, though (not known why). */
static void near pascal NOTE_TARGET(register OPERATION op, BLOCK_PLACE block, struct Variable near * near *target,
                                register struct Access near *access, byte near *set, unsigned count, int ends_in_test)
{
    unsigned number;
    byte bit;
    struct Variable near *variable;
    unsigned long flags = OPERATIONS[OPCODE(op)].flags;

    if (flags & OPF_LEFT_OP && LEFT(op))
        NOTE_TARGET(OPERATION_AT(LEFT(op)), block, target, access, set, count, ends_in_test);
    if (flags & OPF_RIGHT_OP && RIGHT(op))
        NOTE_TARGET(OPERATION_AT(RIGHT(op)), block, target, access, set, count, ends_in_test);
    if (OP_FLAGS(op) & COPF_DEAD)
        return;
    if (OP_FLAGS(op) & COPF_ASSIGN) {
        OPERATION left = OPERATION_AT(LEFT(op));
        OPERATION right = OPERATION_AT(RIGHT(op));

        if (OPCODE(right) == OP_SEQUENCE)
            NOTE_TARGET(left, block, target, access, set, count, ends_in_test);
        return;
    }
    if (NAMES_VARIABLE(op)) {
        GET_VARIABLE(variable, op);
        GET_BIT(variable, number, bit);
        if (OP_FLAGS(op) & COPF_WRITTEN) {
            if (SET_BYTE(set + number) & bit && VARIABLE(variable, number) != LIVE_VARIABLE_COUNT &&
                IS_WHOLE(OPCODE(op), variable)) {
                SET_BYTE(set + number) &= ~bit;
                ADD_ACCESS(access, block, count, variable);
                return;
            }
            return;
        }
        if (!(OP_FLAGS(op) & COPF_IN_TARGET) && (SET_BYTE(set + number) & bit) == 0) {
            SET_BYTE(set + number) |= bit;
            ADD_ACCESS(access, block, count, LEFT(op));
        }
        return;
    }
    if ((unsigned) target < TARGET_VARIABLES.used && (variable = TARGET_VARIABLE(target)) != 0) {
        GET_BIT(variable, number, bit);
        if (SET_BYTE(set + number) & bit) {
            if (VARIABLE(variable, number) == LIVE_VARIABLE_COUNT)
                return;
            SET_BYTE(set + number) &= ~bit;
            ADD_ACCESS(access, block, count, variable);
        } else {
            TARGET_VARIABLE(target) = 0;
            return;
        }
        return;
    }
    if ((IS_MEMORY(op) || IS_CALL(op)) && !(OP_FLAGS(op) & COPF_WRITTEN)) {
        struct Variable near *other;

        for (ALL_VARIABLES(other)) {
            GET_BIT(other, number, bit);
            if ((SET_BYTE(OUTSIDE_SET + number) & bit) == 0)
                continue;
            if ((SET_BYTE(set + number) & bit) == 0) {
                SET_BYTE(set + number) |= bit;
                ADD_ACCESS(access, block, count, other);
            }
        }
    }
}

/* goes through a block from its end with the set of the variables that are needed. It makes the list of the places where the set changes;
   'accesses' is the last entry, which is the first place in the code, and the first entry has the number 0. With -Ob it drops the
   stores of values that nobody needs. The result is the place of the set, which is then that of the start of the block. */
unsigned far pascal FIND_LIVE_SET_OF_BLOCK(unsigned block_number, unsigned far *accesses)
{
#define block ((BLOCK_PLACE) block_number)
    unsigned count = BLOCK(block, count);
    unsigned last = BLOCK(block, first) + count - 1;
    register OPERATION op = OPERATION_AT(last);
    int ends_in_test = BLOCK(block, jump) != JUMP_NONE && BLOCK(block, jump) != JUMP_JMP;
    struct Variable near * near *target = TARGET_AT(last);
    byte near *set = (byte near *) WORK_SET;
    register struct Access near *access;
    unsigned number;
    byte bit;
    struct Variable near *variable;

    LIVENESS.free = 0;
    LIVENESS.used = (LIVE_BLOCK_COUNT + 3) * LIVE_SET_BYTES;
    RTL_MEMMOVE(SET_ADDRESS(set), SET_ADDRESS(LIVE_SETS + BLOCK_EXTRA(block, fragment) * LIVE_SET_BYTES), LIVE_SET_BYTES);
    access = (struct Access near *) TABLE_EXTEND(&LIVENESS, sizeof(struct Access));
    ACCESS(access, number) = 0;
    for (; count; count--, op--, target--) {
        if (OP_FLAGS(op) & COPF_DEAD)
            continue;
        if (OP_FLAGS(op) & COPF_ASSIGN) {
            OPERATION left = OPERATION_AT(LEFT(op));
            OPERATION right;

            if (REMOVE_DEAD_STORES && (OP_FLAGS(left) & COPF_WRITTEN || !(OP_FLAGS(op) & COPF_USED)) &&
                !(ends_in_test && BLOCK(block, count) == count) && IS_VARIABLE(left)) {
                variable = (struct Variable near *) LEFT(left);
                if (VARIABLE(variable, storage) == SC_BLOCK_STATIC || VARIABLE(variable, storage) == SC_STATIC ||
                    VARIABLE(variable, flags) & (VARF_STACK_ARGUMENT | VARF_VOLATILE))
                    continue;
                GET_BIT(variable, number, bit);
                if ((SET_BYTE(set + number) & bit) == 0) {
                    OP_FLAGS(op) |= COPF_DONE;
                    if (REMOVE_DEAD_STORES && (CODE_FUNCTION.convention != 4 || VARIABLE(variable, storage) != SC_PARAM)) {
                        SELECT_MAY_GO = 0;
                        DROP_UNUSED_OPERATION(LEFT(op));
                        if (!(OP_FLAGS(op) & COPF_USED) && ((unsigned) target > TARGET_VARIABLES.used || !TARGET_VARIABLE(target)))
                            DROP_UNUSED_OPERATION(RIGHT(op));
                    }
                }
                if (!(OP_FLAGS(left) & COPF_WRITTEN) && count > 1 && op - 1 == left) {
                    count--;
                    op--;
                    target--;
                }
                continue;
            }
            right = OPERATION_AT(RIGHT(op));
            if (OPCODE(right) == OP_SEQUENCE)
                NOTE_TARGET(left, block, target, access, set, count, ends_in_test);
            continue;
        }
        if (NAMES_VARIABLE(op)) {
            GET_VARIABLE(variable, op);
            GET_BIT(variable, number, bit);
            if (OP_FLAGS(op) & COPF_WRITTEN) {
                if (SET_BYTE(set + number) & bit && VARIABLE(variable, number) != LIVE_VARIABLE_COUNT &&
                    IS_WHOLE(OPCODE(op), variable)) {
                    SET_BYTE(set + number) &= ~bit;
                    ADD_ACCESS(access, block, count, variable);
                    continue;
                }
                continue;
            }
            if ((SET_BYTE(set + number) & bit) == 0) {
                SET_BYTE(set + number) |= bit;
                if (!(OP_FLAGS(op) & COPF_IN_TARGET)) {
                    ADD_ACCESS(access, block, count, variable);
                }
            }
            continue;
        }
        if ((unsigned) target < TARGET_VARIABLES.used && (variable = TARGET_VARIABLE(target)) != 0) {
            GET_BIT(variable, number, bit);
            if (SET_BYTE(set + number) & bit) {
                if (VARIABLE(variable, number) == LIVE_VARIABLE_COUNT)
                    continue;
                SET_BYTE(set + number) &= ~bit;
                ADD_ACCESS(access, block, count, variable);
            } else {
                TARGET_VARIABLE(target) = 0;
                continue;
            }
            continue;
        }
        if ((IS_MEMORY(op) || IS_CALL(op)) && !(OP_FLAGS(op) & COPF_WRITTEN)) {
            struct Variable near *other;

            for (ALL_VARIABLES(other)) {
                GET_BIT(other, number, bit);
                if ((SET_BYTE(OUTSIDE_SET + number) & bit) == 0)
                    continue;
                if ((SET_BYTE(set + number) & bit) == 0) {
                    SET_BYTE(set + number) |= bit;
                    ADD_ACCESS(access, block, count, other);
                }
            }
        }
    }
    *accesses = (unsigned) access;
    return (unsigned) set;
#undef block
}

/* the sets of a block */
#define BLOCK_SET(block)    ((byte near *) BLOCK_EXTRA(block, fragment))
#define ALL_BLOCKS(block)   block = (BLOCK_PLACE) CODE_FUNCTION.first_block; block; block = (BLOCK_PLACE) BLOCK(block, next)
#define ALL_BLOCKS_BACKWARD(block) block = (BLOCK_PLACE) CODE_FUNCTION.last_block; block; block = (BLOCK_PLACE) BLOCK(block, previous)
#define LAST_BLOCK          ((BLOCK_PLACE) CODE_FUNCTION.last_block)
#define COPY_SET(to, from)  RTL_MEMMOVE(SET_ADDRESS(to), SET_ADDRESS(from), LIVE_SET_BYTES)
#define CLEAR_SET(set)      RTL_MEMSET(SET_ADDRESS(set), 0, LIVE_SET_BYTES)

void far pascal FIND_LIVE_VARIABLES(void)
{
    register BLOCK_PLACE block;
    int changed;
    register struct Variable near *variable;
    int i = 0;                          /* the passes, which nobody asks for, and then the number of a block */
    byte near *to, near *from;
    unsigned place;
    unsigned long size;

    if (!GLOBAL_REGISTERS)
        return;
    LIVE_BLOCK_COUNT = 0;
    for (ALL_BLOCKS(block)) {
        BLOCK_EXTRA(block, fragment) = LIVE_BLOCK_COUNT++;
    }
    /* as many variables as there is room for in 60000 bytes */
    LIVE_VARIABLE_COUNT = 480000L / (LIVE_BLOCK_COUNT * 4 + 4);
    CANDIDATE_COUNT = LIVE_VARIABLE_COUNT = NUMBER_VARIABLES(LIVE_VARIABLE_COUNT);
    SET_SIZE = LIVE_SET_BYTES = (unsigned) (LIVE_VARIABLE_COUNT + 8) >> 3;
    size = (unsigned long) (LIVE_SET_BYTES * 7) * LIVE_BLOCK_COUNT;
    if (size > 0xFFFF) {
        FORGET_LIVE_VARIABLES();
        GLOBAL_REGISTERS = REMOVE_DEAD_STORES = 0;
        return;
    }
    AT_READ = LIVE_SET_BYTES * 2;
    AT_WRITTEN = AT_READ + LIVE_SET_BYTES;
    BLOCK_SETS_SIZE = AT_READ * 2;
    LIVENESS.free = 0;
    LIVENESS.used = 0;
    WORK_SET = TABLE_EXTEND(&LIVENESS, LIVE_SET_BYTES);
    GLOBAL_SET = TABLE_EXTEND(&LIVENESS, LIVE_SET_BYTES);
    OUTSIDE_SET = TABLE_EXTEND(&LIVENESS, LIVE_SET_BYTES);
    BLOCK_SETS = TABLE_EXTEND(&LIVENESS, BLOCK_SETS_SIZE * LIVE_BLOCK_COUNT);
    CLEAR_SET(GLOBAL_SET);
    CLEAR_SET(OUTSIDE_SET);
    for (ALL_VARIABLES(variable)) {
        byte bit;

        GET_BIT(variable, place, bit);
        if (VARIABLE(variable, storage) != SC_AUTO && VARIABLE(variable, storage) != SC_PARAM) {
            SET_BYTE(GLOBAL_SET + place) |= bit;
            SET_BYTE(OUTSIDE_SET + place) |= bit;
        } else if (VARIABLE(variable, flags) & VARF_IN_MEMORY)
            SET_BYTE(OUTSIDE_SET + place) |= bit;
    }
    for (ALL_BLOCKS(block))
        BLOCK_EXTRA(block, fragment) = BLOCK_SETS + BLOCK_EXTRA(block, fragment) * BLOCK_SETS_SIZE;
    for (ALL_BLOCKS_BACKWARD(block)) {
        CLEAR_SET(BLOCK_EXTRA(block, fragment) + AT_READ);
        CLEAR_SET(BLOCK_EXTRA(block, fragment) + AT_WRITTEN);
        CLEAR_SET(BLOCK_EXTRA(block, fragment));
        if (BLOCK(block, kind) == BLOCK_CODE || BLOCK(block, kind) == BLOCK_SWITCH)
            FIND_BLOCK_ACCESSES(block);
        else if (BLOCK(block, kind) == BLOCK_ASM)
            RTL_MEMSET(SET_ADDRESS(BLOCK_EXTRA(block, fragment) + AT_READ), 0xFF, LIVE_SET_BYTES);
        COPY_SET(BLOCK_EXTRA(block, fragment) + LIVE_SET_BYTES, BLOCK_EXTRA(block, fragment) + AT_READ);
    }
    COPY_SET(BLOCK_EXTRA(LAST_BLOCK, fragment), GLOBAL_SET);
    COPY_SET(BLOCK_EXTRA(LAST_BLOCK, fragment) + LIVE_SET_BYTES, GLOBAL_SET);
    SUBTRACT_SET(BLOCK_SET(LAST_BLOCK) + LIVE_SET_BYTES, BLOCK_SET(LAST_BLOCK) + AT_WRITTEN, LIVE_SET_BYTES);
    ADD_SET(BLOCK_SET(LAST_BLOCK) + LIVE_SET_BYTES, BLOCK_SET(LAST_BLOCK) + AT_READ, LIVE_SET_BYTES);
    do {
        changed = 0;
        i++;
        for (ALL_BLOCKS_BACKWARD(block)) {
            if (BLOCK(block, kind) == BLOCK_SWITCH) {
                struct SwitchCase far *label;

                COPY_SET(WORK_SET, BLOCK_EXTRA(BLOCK(block, target), fragment) + LIVE_SET_BYTES);
                for (label = BLOCK_EXTRA(block, data); label; label = label->next)
                    ADD_SET((byte near *) WORK_SET, BLOCK_SET(label->target) + LIVE_SET_BYTES, LIVE_SET_BYTES);
            } else if (BLOCK(block, jump) == JUMP_JMP)
                COPY_SET(WORK_SET, BLOCK_EXTRA(BLOCK(block, target), fragment) + LIVE_SET_BYTES);
            else {
                CLEAR_SET(WORK_SET);
                if (BLOCK(block, jump))
                    COPY_SET(WORK_SET, BLOCK_EXTRA(BLOCK(block, target), fragment) + LIVE_SET_BYTES);
                if (BLOCK(block, next))
                    ADD_SET((byte near *) WORK_SET, BLOCK_SET(BLOCK(block, next)) + LIVE_SET_BYTES, LIVE_SET_BYTES);
                else
                    ADD_SET((byte near *) WORK_SET, (byte near *) GLOBAL_SET, LIVE_SET_BYTES);
            }
            if (SETS_DIFFER((byte near *) WORK_SET, BLOCK_SET(block), LIVE_SET_BYTES)) {
                COPY_SET(BLOCK_EXTRA(block, fragment), WORK_SET);
                SUBTRACT_SET((byte near *) WORK_SET, BLOCK_SET(block) + AT_WRITTEN, LIVE_SET_BYTES);
                ADD_SET((byte near *) WORK_SET, BLOCK_SET(block) + AT_READ, LIVE_SET_BYTES);
                COPY_SET(BLOCK_EXTRA(block, fragment) + LIVE_SET_BYTES, WORK_SET);
                changed = 1;
            }
        }
    } while (changed);
    from = to = (byte near *) (LIVE_SETS = BLOCK_SETS);
    for (block = (BLOCK_PLACE) CODE_FUNCTION.first_block, i = 0; block; block = (BLOCK_PLACE) BLOCK(block, next), i++) {
        COPY_SET(to, from);
        BLOCK_EXTRA(block, fragment) = i;
        to += LIVE_SET_BYTES;
        from += BLOCK_SETS_SIZE;
    }
    LIVENESS.free = 0;
    LIVENESS.used = LIVE_SET_BYTES * (LIVE_BLOCK_COUNT + 3);
    for (ALL_BLOCKS(block)) {
        unsigned accesses;

        FIND_LIVE_SET_OF_BLOCK((unsigned) block, &accesses);
    }
}

/* makes BlockData.fragment ready for the pieces of finished code */
void far pascal FORGET_LIVE_VARIABLES(void)
{
    register BLOCK_PLACE block;

    for (ALL_BLOCKS(block))
        BLOCK_EXTRA(block, fragment) = 0xFFFF;
}
