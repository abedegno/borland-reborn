/* in BCC: 53 at 0000 */
/* PEEPHOLE.C: -Z. Goes over the operations of a function when they have their registers, and drops those that load a register
   with the value that it holds already. */
#include "CODE.H"
#include "OPERAND.H"
#include "OPTIONS.H"

/* What the registers hold. A register can hold the values of several operations at once: after a store the value stored is also
   that of the variable. The values of a register come first in its row, then zeros. */
#define REGISTERS       16
#define VALUES          4
struct Slot {
    unsigned value;                     /* the number of the operation that made it, 0 for none */
    unsigned stamp;                     /* STORE_STAMP at that time */
};
static struct Slot SLOTS[REGISTERS][VALUES];
/* Stores are counted. A value in memory that was read before the last store to its place is not known any more. The stamp of a
   variable is in its field w1E. */
static unsigned STORE_STAMP;
static unsigned POINTER_STORE_STAMP;    /* of the last store through a pointer */

/* what REGALLOC.C wrote down where a value changes its register */
struct RegisterHistory {
    byte action;                        /* HIST_... */
    byte w1;
    byte register_;
    unsigned place;                     /* 3h: the operation before which it happens */
    unsigned value;                     /* 5h: the operation whose value it is */
    unsigned partner;                   /* 7h: HIST_EXCHANGE: the other one */
};
extern struct Table REGISTER_HISTORY;   /* 80EA */
#define HISTORY(record, field) FIELD(REGISTER_HISTORY, RegisterHistory, record, field)

/* the registers of each class in OPERATIONS and the sets of registers that an operation destroys, as masks; they are in the file
   of OPERATIONS */
extern unsigned REG_CLASS_MASK_TABLE[], REGISTER_MASK_TABLE[];

char far pascal GET_ASSIGNED_REGISTER(unsigned op);             /* 51:0DDC */
void far pascal DROP_OPERATION(unsigned op);                    /* 68:191F: COPF_DEAD for it and its operands */

/* Here and below 'op' is the number of an operation, and 'place' the offset of its parts in their segments. */
typedef unsigned near *Place;
#define PLACE(op)               ((Place) ((op) << 1))
#define NUMBER(place)           ((unsigned) (place) >> 1)
/* In TABLE_80CA an operation that computes a value right into a register variable has that variable. */
#define HAS_VARIABLE(place)     ((unsigned) (place) < TABLE_80CA.used && RESULT_VARIABLE(place))
#define RESULT_VARIABLE(place)  (*(unsigned far *) MK_FP(TABLE_80CA.segment, place))
#define FLAGS_OF(place)         (OPERATIONS[OPCODE(place)].flags)
#define OPF_LEFT_OP     0x10000L        /* its left operand is an operation */
#define OPF_RIGHT_OP    0x20000L
#define CONSTANT_OF(place)      ((unsigned long) LEFT(place) + ((unsigned long) RIGHT(place) << 16))
#define IS_CONSTANT(place)      (OPCODE(place) == OP_CONST_W || OPCODE(place) == OP_CONST_B)
#define READS_MEMORY(place)     (OPCODE(place) >= OP_MEM_B && OPCODE(place) <= OP_MEM_1C)
#define IS_COPY(place)          (OPCODE(place) >= OP_COPY_B && OPCODE(place) <= OP_COPY_W_SAME)
#define IS_PUSH(place)          (OPCODE(place) == OP_PUSH_W || OPCODE(place) == OP_PUSH_B)

static void near pascal CLEAR_REGISTER_SLOTS(void)
{
    register int reg, i;

    for (reg = 0; reg <= REG_SS; reg++)
        for (i = 0; i < VALUES; i++)
            SLOTS[reg][i].value = 0;
    POINTER_STORE_STAMP = 0;
}

static void near pascal CLEAR_SLOTS_BY_MASK(unsigned mask)
{
    register int reg, i;

    for (reg = 0; mask; reg++, mask >>= 1)
        if (mask & 1)
            for (i = 0; i < VALUES; i++)
                SLOTS[reg][i].value = 0;
}

/* whether the operation 'wanted' makes the value that 'held' left in a register when STORE_STAMP was 'stamp' */
static int near pascal REGISTER_HOLDS_VALUE(unsigned held, unsigned wanted, unsigned stamp)
{
    register Place held_place;
    Place wanted_place;
    register Place place;
    int same;

    if (held == 0 && wanted == 0)
        return 1;
    if (held == 0)
        return 0;
    if (wanted == 0)
        return 0;
    held_place = PLACE(held);
    wanted_place = PLACE(wanted);
    place = PLACE(held);
    if (HAS_VARIABLE(place)) {
        if ((FLAGS_OF(wanted_place) & (OPF_VARIABLE | OPF_CALL)) == OPF_VARIABLE)
            return RESULT_VARIABLE(place) == LEFT(wanted_place);
        return 0;
    }
    if (OPCODE(held_place) != OPCODE(wanted_place))
        return 0;
    if (OPCODE(held_place) == OP_MEM_W_HIGH) {
        held_place--;
        wanted_place--;
    }
    place = PLACE(wanted);
    if (HAS_VARIABLE(place))
        return 0;
    if (FLAGS_OF(held_place) & OPF_CALL)
        return 0;
    if (FLAGS_OF(held_place) & OPF_VARIABLE) {
        unsigned variable;

        if (LEFT(held_place) != LEFT(wanted_place) || RIGHT(held_place) != RIGHT(wanted_place))
            return 0;
        if (FLAGS_OF(held_place) & OPF_NO_OPERANDS)
            return 1;
        variable = LEFT(held_place);
        if (VARIABLE(variable, w1E) > stamp)
            return 0;
        if (VARIABLE(variable, flags) & VARF_IN_MEMORY && POINTER_STORE_STAMP > stamp)
            return 0;
        if (VARIABLE(variable, flags) & 0x80)   /* volatile, probably */
            return 0;
        return 1;
    }
    if (FLAGS_OF(held_place) & OPF_NO_OPERANDS || FLAGS_OF(held_place) & OPF_NO_USE)
        return CONSTANT_OF(held_place) == CONSTANT_OF(wanted_place);
    {
        unsigned long held_flags = FLAGS_OF(held_place), wanted_flags = FLAGS_OF(wanted_place);

        if (held_flags == wanted_flags && held_flags & (OPF_LEFT_OP | OPF_RIGHT_OP)) {
            if (OPCODE(held_place) == OP_MEM_1C || OPCODE(held_place) == OP_MEM_W) {
                register Place held_before = held_place - 1;
                Place wanted_before = wanted_place - 1;

                if (IS_CONSTANT(held_before)) {
                    if (!IS_CONSTANT(wanted_before))
                        return 0;
                    if (CONSTANT_OF(held_before) != CONSTANT_OF(wanted_before))
                        return 0;
                } else if (IS_CONSTANT(wanted_before))
                    return 0;
            }
            same = REGISTER_HOLDS_VALUE(LEFT(held_place), LEFT(wanted_place), stamp);
            if (same)
                same = REGISTER_HOLDS_VALUE(RIGHT(held_place), RIGHT(wanted_place), stamp);
            if (same)
                return same;
            if (OPCODE(held_place) == OP_ADD_W || OPCODE(held_place) == OP_ADD_B) {
                same = REGISTER_HOLDS_VALUE(LEFT(held_place), RIGHT(wanted_place), stamp);
                if (same)
                    same = REGISTER_HOLDS_VALUE(RIGHT(held_place), LEFT(wanted_place), stamp);
            }
            return same;
        }
    }
    return 1;
}

/* the register of a value where it is made: what the last record before it says, and else the one of the operation */
static char near pascal FIND_ASSIGNED_REGISTER(unsigned op)
{
    register struct RegisterHistory near *record = (struct RegisterHistory near *) REGISTER_HISTORY.used;

    while (record) {
        record--;
        if (HISTORY(record, place) > op)
            continue;
        if (HISTORY(record, value) == op) {
            if (HISTORY(record, action) == HIST_EXCHANGE) {
                op = HISTORY(record, partner);
                continue;
            }
            return HISTORY(record, register_);
        } else if (HISTORY(record, action) == HIST_EXCHANGE && HISTORY(record, partner) == op)
            op = HISTORY(record, value);
    }
    return OP_REG(op << 1);
}

/* 'operand' is part of an instruction that takes registers of 'regclass' there. When one holds its value, it becomes one. */
static void far pascal MARK_REDUNDANT_OPERAND(unsigned operand, unsigned regclass)
{
    unsigned mask;
    char reg;
    struct Slot near *row;
    register struct Slot near *slot;
    register int i;

    mask = REG_CLASS_MASK_TABLE[regclass];
    reg = REG_AX;
    for (row = SLOTS[reg]; mask; row += VALUES, reg++, mask >>= 1) {
        slot = row;
        for (i = 0; i < VALUES; i++, slot++)
            if (mask & 1 && slot->value && REGISTER_HOLDS_VALUE(slot->value, operand, slot->stamp)) {
                register Place place = PLACE(operand);

                OP_REG(place) = FIND_ASSIGNED_REGISTER(operand);
                OP_FLAGS(place) &= COPF_FOLDED;
                OP_FLAGS(place) |= COPF_DEAD;
                return;
            }
    }
}

/* looks for a register of the class that holds the value of 'op' and returns 1 when 'op' could become an OP_REG_B or OP_REG_W of
   it. What made its operands is dropped, but not when it is one half of a pair that loads a far pointer: the other half needs
   them. The register is asked for with the first value of the row, whichever value fitted (only read in the code). */
#define REPLACE_BY_REGISTER(op, place) \
    reg = REG_AX; \
    for (row = SLOTS[reg]; mask; row += VALUES, reg++, mask >>= 1) { \
        slot = row; \
        for (i = 0; i < VALUES; i++, slot++) \
            if (mask & 1 && slot->value && slot->value != op && REGISTER_HOLDS_VALUE(slot->value, op, slot->stamp)) { \
                unsigned long op_flags = FLAGS_OF(place); \
                char holder = FIND_ASSIGNED_REGISTER(SLOTS[reg][0].value); \
                register int alone; \
                \
                if (OPCODE(place) == OP_MEM_1C && OP_FLAGS(place) & COPF_USED && OPCODE(place + 1) == OP_MEM_W_HIGH) \
                    alone = 0; \
                else if (OPCODE(place) == OP_MEM_W_HIGH && OP_FLAGS(place) & COPF_USED && OPCODE(place - 1) == OP_MEM_1C) \
                    alone = 0; \
                else \
                    alone = 1; \
                if (holder == NO_REGISTER) \
                    holder = reg; \
                if (OPCODE(place) == OP_SEQUENCE) \
                    return 0; \
                OP_FLAGS(place) = COPF_FOLDED | COPF_USED; \
                OPCODE(place) = OPERATIONS[OPCODE(place)].result_size + (OP_REG_B - 1); \
                if (op_flags & OPF_LEFT_OP && alone) \
                    DROP_OPERATION(LEFT(place)); \
                LEFT(place) = holder; \
                OP_REG(place) = holder; \
                if (op_flags & OPF_RIGHT_OP && alone) \
                    DROP_OPERATION(RIGHT(place)); \
                RIGHT(place) = 0; \
                return 1; \
            } \
    }

static int far pascal USE_HELD_VALUE(unsigned op, unsigned regclass)
{
    unsigned mask;
    register Place place;
    char reg;
    struct Slot near *row;
    register struct Slot near *slot;
    int i;

    mask = REG_CLASS_MASK_TABLE[regclass];
    place = PLACE(op);
    REPLACE_BY_REGISTER(op, place)
    if (OPCODE(place) == OP_MEM_W_HIGH) {
        unsigned address = LEFT(place);
        register struct Operation near *entry;

        place = PLACE(address);
        entry = &OPERATIONS[OPCODE(place)];
        mask = REG_CLASS_MASK_TABLE[entry->left_class];
        REPLACE_BY_REGISTER(address, place)
    }
    return 0;
}

/* the first slot of a register without a value. When all four have one, it is the first slot of the next register, behind SLOTS for
   the last one (only read in the code). */
static struct Slot far *far pascal FREE_SLOT(struct Slot far *slot)
{
    int i;

    for (i = 0; slot->value && i < VALUES; slot++, i++)
        ;
    return slot;
}

/* A far pointer is read from memory at 'pointer' (two operations, the segment first) after 'known' did the same. When the
   next operations read the same variable through it again, for two MOVs that store the pointer, it is put into ES:BX. */
static void far pascal PUT_POINTER_IN_ES_BX(Place pointer, Place known, unsigned block)
{
    register Place place, next;
    unsigned op, last;

    op = NUMBER(pointer) + 2;
    last = BLOCK(block, first) + BLOCK(block, count) - 1;
    if (op + 8 > last)
        return;
    place = PLACE(op);
    if ((FLAGS_OF(place) & (OPF_VARIABLE | OPF_CALL)) != OPF_VARIABLE || LEFT(place) != LEFT(known))
        return;
    if (OPCODE(place) != OP_VAR_W_HIGH)
        return;
    next = place + 1;
    if (OPCODE(next) != OP_VAR_W || LEFT(next) != LEFT(place))
        return;
    next++;
    if (OPCODE(next) != OP_MEM_1C || OP_REG(next) != REG_ES)
        return;
    next++;
    if (OPCODE(next) != OP_MEM_W_HIGH || OP_REG(next) != REG_BX)
        return;
    next++;
    if (OPCODE(next) != OP_MEM_1C || !(OP_FLAGS(next) & COPF_FOLDED))
        return;
    next++;
    if (OPCODE(next) != OP_MEM_W_HIGH || !(OP_FLAGS(next) & COPF_FOLDED))
        return;
    next++;
    if (OPCODE(next) != OP_MOV_W || OP_FLAGS(next) & COPF_USED || PLACE(RIGHT(next)) != pointer)
        return;
    next++;
    if (OPCODE(next) != OP_MOV_W || OP_FLAGS(next) & COPF_USED || PLACE(RIGHT(next)) != pointer + 1)
        return;
    OP_REG(pointer) = REG_ES;
    OP_REG(pointer + 1) = REG_BX;
}

/* whether the value of 'wanted' is part of what 'op' computes */
static int near pascal VALUE_IS_PART_OF(unsigned op, unsigned wanted)
{
    register Place place;
    unsigned long op_flags;

    if (op == 0)
        return 0;
    place = PLACE(op);
    op_flags = FLAGS_OF(place);
    if (REGISTER_HOLDS_VALUE(op, wanted, 0))
        return 1;
    if (op_flags & (OPF_LEFT_OP | OPF_RIGHT_OP))
        return VALUE_IS_PART_OF(LEFT(place), wanted) || VALUE_IS_PART_OF(RIGHT(place), wanted);
    return 0;
}

/* the value of 'op' is in a register now */
#define SET_SLOT(slot, op) \
    (slot)->value = op; \
    (slot)->stamp = STORE_STAMP
/* and the register holds nothing else any more */
#define CLEAR_OTHERS(slot) \
    for (i = 1, other = (slot) + 1; i < VALUES; other++, i++) \
        other->value = 0
/* drops the operation when the register of 'row' holds 'op' already; if not, it holds it now */
#define HOLD_VALUE(row, op) \
    other = slot = row; \
    holds = 0; \
    for (i = 0; i < VALUES; i++, other++) { \
        if (!other->value) \
            break; \
        holds = REGISTER_HOLDS_VALUE(other->value, op, other->stamp); \
        if (holds) { \
            OP_FLAGS(place) |= COPF_DEAD; \
            break; \
        } \
    } \
    if (!holds) { \
        register int i; \
        \
        SET_SLOT(slot, op); \
        CLEAR_OTHERS(slot); \
    }
#define CLEAR_REGISTER(reg) \
    for (i = 0; i < VALUES; i++) \
        SLOTS[reg][i].value = 0
/* to the next operation */
#define NEXT \
    op++, count--, result_place++, place++
/* leaves out 'number' operations and the one after them */
#define DROP_OPERATIONS(number) \
    for (i = 0; i < number; i++) { \
        OP_FLAGS(place) |= COPF_DEAD; \
        NEXT; \
    } \
    OP_FLAGS(place) |= COPF_DEAD

/* The address of an element of an array behind a far pointer, without the OP_VAR_W it begins with. The size of an element is a
   power of 2. */
static unsigned ELEMENT_ADDRESS[] = {
    /* variable << constant; then the segment of the pointer, and its offset + that */
    OP_CONST_B, OP_SHL_W, OP_VAR_W_HIGH, OP_VAR_W, OP_ADD_W
};
static unsigned TEMPORARY_ELEMENT_ADDRESS[] = {
    /* a temporary variable; the segment of the pointer, its offset + the temporary one; + variable << constant */
    OP_VAR_W_HIGH, OP_VAR_W, OP_ADD_W, OP_VAR_W, OP_CONST_B, OP_SHL_W, OP_ADD_W
};

/* Goes over the operations in the order of the code. */
void far pascal ELIMINATE_REDUNDANT_LOADS(void)
{
    unsigned block, history, op;
    unsigned right;
    unsigned count;
    struct Slot near *slot;
    struct Operation near *entry;
    Place result_place;                 /* as place, for TABLE_80CA */
    register Place place;
    register unsigned variable;

    if (!SUPPRESS_RELOADS)
        return;
    CLEAR_REGISTER_SLOTS();
    STORE_STAMP = 0;
    for (variable = 2; variable < VARIABLES.used; variable += sizeof(struct Variable))
        VARIABLE(variable, w1E) = 0;
    for (block = CODE_FUNCTION.first_block; block; block = BLOCK(block, next)) {
        unsigned last;

        if (BLOCK(block, flags) & BLOCKF_REGS_UNKNOWN)
            CLEAR_REGISTER_SLOTS();
        if (BLOCK(block, kind) == BLOCK_ASM)
            CLEAR_REGISTER_SLOTS();
        if (BLOCK(block, kind) != BLOCK_CODE && BLOCK(block, kind) != BLOCK_SWITCH)
            continue;
        op = BLOCK(block, first);
        count = BLOCK(block, count);
        place = PLACE(op);
        result_place = PLACE(op);
        history = BLOCK_INFO(block, w2);        /* its first record of REGISTER_HISTORY */
        last = op + count - 1;
        for (; count; NEXT) {
            while (history < REGISTER_HISTORY.used && HISTORY(history, place) == op) {
                switch (HISTORY(history, action)) {
                case HIST_EXCHANGE: {
                    register Place value = PLACE(HISTORY(history, value));
                    register int i;

                    CLEAR_REGISTER((signed char) OP_REG(value));
                }
                case HIST_POP:
                case HIST_MOVE: {
                    register int i;

                    CLEAR_REGISTER((signed char) HISTORY(history, register_));
                }
                }
                history += sizeof(struct RegisterHistory);
            }
            if (OP_FLAGS(place) & COPF_DEAD)
                continue;
            if (OP_FLAGS(place) & COPF_FOLDED && !READS_MEMORY(place))
                continue;
            entry = &OPERATIONS[OPCODE(place)];
            if (OP_REG(place) != REG_NONE) {
                /* an operation that leaves its value in a register */
                int holds, i;
                unsigned value = op;
                register struct Slot near *other;

                if (OPCODE(place) == OP_VAR_W && BLOCK(block, first) + BLOCK(block, count) > op + 5) {
                    int matches = 1;
                    register int k;

                    for (k = 0; k < 5; k++)
                        if (OPCODE(place + 1 + k) != ELEMENT_ADDRESS[k]) {
                            matches = 0;
                            break;
                        }
                    if (matches) {
                        unsigned sum = op + 5;
                        char reg, high_reg;

                        if ((reg = FIND_ASSIGNED_REGISTER(sum)) != NO_REGISTER) {
                            high_reg = FIND_ASSIGNED_REGISTER(sum - 2);
                            if (high_reg != NO_REGISTER) {
                                other = SLOTS[reg];
                                holds = 0;
                                for (i = 0; i < VALUES; i++, other++) {
                                    if (!other->value)
                                        break;
                                    holds = REGISTER_HOLDS_VALUE(other->value, sum, other->stamp);
                                    if (!holds)
                                        break;
                                    other = SLOTS[high_reg];
                                    holds = REGISTER_HOLDS_VALUE(other->value, sum - 2, other->stamp);
                                    if (holds) {
                                        register int i;

                                        DROP_OPERATIONS(5);
                                        break;
                                    }
                                }
                                if (holds)
                                    continue;
                            }
                        }
                    } else {
                        int matches = 1;

                        if (!VARIABLE(LEFT(place), symbol)) {
                            for (k = 0; k < 7; k++)
                                if (OPCODE(place + 1 + k) != TEMPORARY_ELEMENT_ADDRESS[k]) {
                                    matches = 0;
                                    break;
                                }
                            if (matches) {
                                unsigned sum = op + 7;
                                register char reg;

                                if ((reg = FIND_ASSIGNED_REGISTER(sum)) != NO_REGISTER) {
                                    other = SLOTS[reg];
                                    holds = 0;
                                    for (i = 0; i < VALUES; i++, other++) {
                                        if (!other->value)
                                            break;
                                        holds = REGISTER_HOLDS_VALUE(other->value, sum, other->stamp);
                                        if (holds) {
                                            register int i;

                                            DROP_OPERATIONS(7);
                                            break;
                                        }
                                    }
                                    if (holds)
                                        continue;
                                }
                            }
                        }
                    }
                } else if (OPCODE(place) == OP_VAR_W_HIGH && OP_REG(place) == REG_ES &&
                    VARIABLE(LEFT(place), kind) == TK_FAR_PTR && OPCODE(place + 1) == OP_VAR_W) {
                    /* a far pointer variable goes to ES and another register, and something is read through it */
                    register Place next = place + 2;
                    struct Slot near *segment_slot, near *offset_slot;
                    Place held_segment, held_offset;
                    int has_constant = 0;
                    unsigned user;

                    if (OPCODE(next) == OP_CONST_W)
                        if (OP_FLAGS(next) & COPF_DEAD) {
                            has_constant = 1;
                            next++;
                        } else if (OPCODE(next + 1) == OP_ADD_W && OPCODE(next + 2) == OP_MEM_W)
                            next += 2;
                    if (OPCODE(next) == OP_MEM_1C && OPCODE(next + 1) == OP_MEM_W_HIGH || OPCODE(next) == OP_MEM_W) {
                        register unsigned loaded;
                        register char reg;

                        if (OPCODE(next) == OP_MEM_W)
                            user = (loaded = NUMBER(next)) + 1;
                        else
                            user = (loaded = NUMBER(next)) + 2;
                        if (user <= last && IS_PUSH(user << 1)) {
                            Place user_place = PLACE(user);
                            register struct Operation near *push = &OPERATIONS[OPCODE(user_place)];

                            if (OP_FLAGS(next) & COPF_FOLDED && USE_HELD_VALUE(loaded, push->left_class)) {
                                register unsigned new_op = NUMBER(user_place);
                                register unsigned steps = new_op - op;

                                op = new_op;
                                count -= steps;
                                result_place += steps;
                                place += steps;
                                if (user < last && IS_PUSH(user_place + 1) && OPCODE(next) != OP_MEM_W) {
                                    push = &OPERATIONS[OPCODE(user_place + 1)];
                                    USE_HELD_VALUE(NUMBER(next) + 1, push->left_class);
                                    NEXT;
                                }
                                continue;
                            }
                        }
                        segment_slot = SLOTS[FIND_ASSIGNED_REGISTER(op)];
                        if ((reg = FIND_ASSIGNED_REGISTER(op + 1)) == NO_REGISTER)
                            goto ordinary;
                        offset_slot = SLOTS[reg];
                        held_segment = PLACE(segment_slot->value);
                        held_offset = PLACE(offset_slot->value);
                        if (OPCODE(held_segment) == OP_MEM_1C && OPCODE(held_offset) == OP_MEM_W_HIGH &&
                            (OP_FLAGS(held_segment) & COPF_FOLDED) == (OP_FLAGS(next) & COPF_FOLDED)) {
                            if (OP_REG(next) == REG_AX && OPCODE(next) == OP_MEM_1C)
                                PUT_POINTER_IN_ES_BX(next, place, block);
                            if (OP_REG(held_segment) == OP_REG(next) && OP_REG(held_offset) == OP_REG(next + 1)) {
                                unsigned address = LEFT(held_segment), address_segment = RIGHT(held_segment);
                                register int holds;
                                register int had_constant = OPCODE(held_segment - 1) == OP_CONST_W &&
                                    OP_FLAGS(held_segment - 1) & COPF_DEAD;

                                if (has_constant ^ had_constant)
                                    continue;
                                if (has_constant == had_constant)
                                    holds = CONSTANT_OF(next - 1) == CONSTANT_OF(held_segment - 1);
                                else
                                    holds = 1;
                                if (holds)
                                    holds = REGISTER_HOLDS_VALUE(address_segment, op, segment_slot->stamp);
                                if (holds)
                                    holds = REGISTER_HOLDS_VALUE(address, op + 1, offset_slot->stamp);
                                if (holds) {
                                    OP_FLAGS(place) |= COPF_DEAD;
                                    NEXT;
                                    OP_FLAGS(place) |= COPF_DEAD;
                                } else {
                                    register int i;

                                    SET_SLOT(segment_slot, op);
                                    CLEAR_OTHERS(segment_slot);
                                }
                                continue;
                            }
                        }
                    } else if (OPCODE(next) == OP_ADD_W) {
                        register char reg;

                        segment_slot = SLOTS[FIND_ASSIGNED_REGISTER(op)];
                        if ((reg = FIND_ASSIGNED_REGISTER(op + 2)) == NO_REGISTER)
                            goto ordinary;
                        offset_slot = SLOTS[reg];
                        held_segment = PLACE(segment_slot->value);
                        held_offset = PLACE(offset_slot->value);
                        if (OPCODE(held_segment) == OP_VAR_W_HIGH && OPCODE(held_offset) == OP_ADD_W &&
                            (OP_FLAGS(held_segment) & COPF_FOLDED) == (OP_FLAGS(next) & COPF_FOLDED)) {
                            register int holds = REGISTER_HOLDS_VALUE(segment_slot->value, op, segment_slot->stamp);

                            if (holds)
                                holds = REGISTER_HOLDS_VALUE(offset_slot->value, op + 1, offset_slot->stamp);
                            if (holds) {
                                OP_FLAGS(place) |= COPF_DEAD;
                                NEXT;
                                OP_FLAGS(place) |= COPF_DEAD;
                                continue;
                            }
                        }
                    }
                }
            ordinary:
                if (IS_COPY(place))
                    value = LEFT(place);
                HOLD_VALUE(SLOTS[FIND_ASSIGNED_REGISTER(op)], value);
            } else if (entry->flags & OPF_RESULT_IN_LEFT) {
                register char reg = GET_ASSIGNED_REGISTER(LEFT(place));

                if (reg != NO_REGISTER) {
                    int i;
                    register int holds;
                    register struct Slot near *other;

                    HOLD_VALUE(SLOTS[reg], op);
                }
            } else if (OP_FLAGS(place) & COPF_USED && !(OP_FLAGS(place) & (COPF_FOLDED | COPF_WRITTEN)) && READS_MEMORY(place)) {
                register Place next = place + 1;

                if (OPCODE(place) == OP_MEM_1C && OPCODE(place + 1) == OP_MEM_W_HIGH)
                    next++;
                if (!IS_PUSH(next)) {
                    unsigned address;
                    register int found = 1;

                    address = LEFT(place);
                    next = PLACE(address);
                    while (found && OP_REG(next) == REG_NONE) {
                        unsigned long op_flags = FLAGS_OF(next);

                        if (op_flags & (OPF_LEFT_OP | OPF_RIGHT_OP)) {
                            address = LEFT(next);
                            if (address)
                                next = PLACE(address);
                            else
                                found = 0;
                        } else
                            found = 0;
                    }
                    if (found) {
                        register int i;
                        register struct Slot near *other;

                        slot = SLOTS[FIND_ASSIGNED_REGISTER(address)];
                        SET_SLOT(slot, op);
                        CLEAR_OTHERS(slot);
                        if (OPCODE(place) != OP_MEM_W_HIGH && RIGHT(place)) {
                            unsigned segment = RIGHT(place);

                            next = PLACE(segment);
                            found = 1;
                            while (found && OP_REG(next) == REG_NONE) {
                                unsigned long op_flags = FLAGS_OF(next);

                                if (op_flags & (OPF_LEFT_OP | OPF_RIGHT_OP)) {
                                    segment = RIGHT(next);
                                    if (segment)
                                        next = PLACE(segment);
                                    else
                                        found = 0;
                                } else
                                    found = 0;
                            }
                            if (found) {
                                slot = SLOTS[FIND_ASSIGNED_REGISTER(segment)];
                                SET_SLOT(slot, op);
                                CLEAR_OTHERS(slot);
                            }
                        }
                    }
                }
            }
            if (OP_FLAGS(place) & COPF_ASSIGN) {
                /* a store */
                register Place left;

                STORE_STAMP++;
                left = PLACE(LEFT(place));
                if (FLAGS_OF(left) & OPF_VARIABLE) {
                    register unsigned variable = LEFT(left);

                    VARIABLE(variable, w1E) = STORE_STAMP;
                    if (VARIABLE(variable, flags) & VARF_IN_REGISTER) {
                        register int i;

                        CLEAR_REGISTER((signed char) VARIABLE(variable, register_));
                    }
                    right = RIGHT(place);
                    left = PLACE(right);
                    if (entry->flags & OPF_STORES_LEFT && right && OP_REG(left) != REG_NONE) {
                        slot = SLOTS[FIND_ASSIGNED_REGISTER(right)];
                        slot = (struct Slot near *) FREE_SLOT(slot);
                        SET_SLOT(slot, LEFT(place));
                    }
                } else if (FLAGS_OF(left) & OPF_NO_USE) {
                    register int i;

                    CLEAR_REGISTER(LEFT(left));
                } else if (READS_MEMORY(left)) {
                    /* Forgets the value that the place had. What is cleared is the row that 'slot' was left at, and not 'row'
                       (only read in the code). */
                    unsigned mask;
                    char reg;
                    struct Slot near *row, near *other;
                    register int i;

                    mask = REG_CLASS_MASK_TABLE[entry->left_class];
                    reg = REG_AX;
                    for (row = SLOTS[reg]; mask; row += VALUES, reg++, mask >>= 1) {
                        other = row;
                        for (i = 0; i < VALUES; i++, other++)
                            if (mask & 1 && other->value && REGISTER_HOLDS_VALUE(other->value, LEFT(place), other->stamp)) {
                                for (i = 0; i < VALUES; i++)
                                    slot[i].value = 0;
                                goto stored;
                            }
                    }
                } else {
                    register struct Slot near *other;
                    register int i;

                    right = RIGHT(place);
                    left = PLACE(right);
                    if (entry->flags & OPF_STORES_LEFT && right) {
                        if (OP_REG(left) != REG_NONE) {
                            slot = SLOTS[FIND_ASSIGNED_REGISTER(right)];
                            if (VALUE_IS_PART_OF(right, LEFT(place))) {
                                CLEAR_OTHERS(slot);
                            } else
                                slot = (struct Slot near *) FREE_SLOT(slot);
                            SET_SLOT(slot, LEFT(place));
                        } else if (FLAGS_OF(left) & OPF_VARIABLE) {
                            variable = LEFT(left);
                            if (VARIABLE(variable, flags) & VARF_IN_REGISTER) {
                                slot = SLOTS[(signed char) VARIABLE(variable, register_)];
                                if (VALUE_IS_PART_OF(right, LEFT(place))) {
                                    CLEAR_OTHERS(slot);
                                } else
                                    slot = (struct Slot near *) FREE_SLOT(slot);
                                SET_SLOT(slot, LEFT(place));
                            }
                        }
                    } else
                        POINTER_STORE_STAMP = STORE_STAMP;
                }
            stored:
                right = RIGHT(place);
                left = PLACE(right);
                if (right && OP_FLAGS(left) & COPF_FOLDED)
                    MARK_REDUNDANT_OPERAND(right, entry->right_class);
            } else if (IS_PUSH(place)) {
                register unsigned left = LEFT(place);
                register Place left_place = PLACE(left);

                if (OP_FLAGS(left_place) & COPF_FOLDED)
                    USE_HELD_VALUE(left, entry->left_class);
            } else if (!(entry->flags & (OPF_CALL | OPF_NO_USE | OPF_NO_OPERANDS | OPF_VARIABLE)) && !IS_COPY(place)) {
                register unsigned left = LEFT(place);
                register Place operand = PLACE(left);

                if (left && OP_FLAGS(operand) & COPF_FOLDED)
                    MARK_REDUNDANT_OPERAND(left, entry->left_class);
                right = RIGHT(place);
                operand = PLACE(right);
                if (right && OP_FLAGS(operand) & COPF_FOLDED)
                    MARK_REDUNDANT_OPERAND(right, entry->right_class);
            }
            if ((unsigned) result_place < TABLE_80CA.used && (variable = RESULT_VARIABLE(result_place)) != 0) {
                STORE_STAMP++;
                VARIABLE(variable, w1E) = STORE_STAMP;
                if (VARIABLE(variable, flags) & VARF_IN_REGISTER) {
                    register int i;

                    CLEAR_REGISTER((signed char) VARIABLE(variable, register_));
                }
            }
            if (entry->flags & OPF_CALL)
                CLEAR_REGISTER_SLOTS();
            else if (entry->wC)
                CLEAR_SLOTS_BY_MASK(REGISTER_MASK_TABLE[entry->wC]);
            else if (OPCODE(place) >= OP_REP && OPCODE(place) <= OP_REPNZ)
                CLEAR_SLOTS_BY_MASK(0x340);     /* CX, SI, DI */
        }
    }
}
