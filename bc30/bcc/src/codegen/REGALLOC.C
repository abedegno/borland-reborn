/* in BCC: 51 at 0000 */
/* in the IDE: 131 at 0000 */
/* opts in the IDE: -K -b- */
/* REGALLOC.C: gives every operation with a value a register. It goes through the blocks in their order and looks at one operation
   after the other. A value is live from its operation to its last use. Nothing is changed in the operations when a value has to
   move: the moves go into REGISTER_HISTORY, and they become instructions when the code is written (EMITFUNC.C).
   With -Oe this runs twice. The first time it finds out which register variables need their registers at the same time; then the
   variables get their registers, and several can share one. The second time it knows where each variable is in use, and its
   register is free for other values in the rest of the function. */
#include "CODE.H"
#include "OPTIONS.H"
#include "SYMCLASS.H"
#include "MSG.H"

#define NO_REGISTER     -1              /* as REG_NONE, with a sign */
#define FIRST_VARIABLE  ((struct Variable near *) 2)
#define VARIABLES_END   ((struct Variable near *) VARIABLES.used)
#define VARIABLE_AT(place) ((struct Variable near *) (place))
#define BLOCK_AT(place) ((struct Block near *) (place))
#define OPERATION_FLAGS(op)     OPERATIONS[OPCODE(op)].flags
#define NO_OPERATIONS_BELOW     (OPF_VARIABLE | OPF_NO_OPERANDS | OPF_NO_USE)
/* the class of a value: the bits above it are for this file alone */
#define CLASS_MASK      0x3FU
#define VARIABLE_BEGINS 0x40            /* of an assignment: here its variable gets its register */
#define LAST_ACCESS     0x80            /* of a variable: its value is not needed any more after this */

/* a variable in a set; 'number' is its Variable.index */
#define SET_BYTE(table, set, number) (*(byte far *) MK_FP((table).segment, (set) + ((number) >> 3)))
#define IS_IN_SET(set, number)  (SET_BYTE(LIVENESS, set, number) & 1 << ((number) & 7))
#define CANDIDATE(entry)        (*(struct Variable near * far *) MK_FP(REGISTER_DATA.segment, entry))
/* an operand that the next operation needs in a register */
struct Request {
    unsigned value;
    signed char reg;                    /* where it is; REG_NONE when it is on the stack */
    byte previous;
    char reg_class;                     /* the class that the operation needs */
    char own_class;                     /* and the one that the value has */
    unsigned registers, own_registers;  /* of the two classes */
    int uses;
};
#define REQUESTS_END    (REQUESTS + REQUEST_COUNT)

char FINDING_CONFLICTS;                 /* the first time with -Oe */
char SHARING_REGISTERS;                 /* the second time */
unsigned LIVE_SET;                      /* the variables whose values are needed now */
struct Access near *NEXT_ACCESS;        /* in the list of accesses of the block */
unsigned CONFLICTS;                     /* a set for each candidate: those that it cannot share a register with */
struct Variable near * near *CANDIDATES; /* the variables by their index */
unsigned CURRENT_OPERATION;              /* the one in work; negative for moves at the end of a block */
unsigned FREE_REGISTERS;
unsigned SCOPE_REGISTERS;               /* those that no variable of the scope has */
unsigned TAKEN_REGISTERS;               /* since the last change of LIVE_SET */
unsigned REQUESTED_REGISTERS;           /* those that the operands are in */
struct Block near *SCOPE_BLOCK;
char LEFT_REGISTER;                     /* where the left operand is */
struct Request REQUESTS[4];
int REQUEST_COUNT;
char SETTLED_COUNT;                     /* requests whose value is in a right register */
char SPILLED_COUNT;                     /* requests whose value is on the stack */

static void near pascal COLLECT_REGISTER_HINTS(struct Block near *block);
static void near pascal NARROW_REGISTER_HINT(OPERATION op, unsigned register_class);
static void near pascal ALLOCATE_BLOCK_REGISTERS(struct Block near *block);
static void near pascal ENSURE_REGISTERS_FREE(unsigned registers);
/* whether the operands of an operation are needed once more, by the other one of a pair that reads a value of four bytes */
enum RequestMode { REQUEST_LAST, REQUEST_AGAIN };

static void near pascal RESOLVE_REQUESTS(unsigned number, enum RequestMode mode);
static void near pascal ADD_OPERATION_REQUESTS(unsigned number, enum RequestMode mode);
static void near pascal ADD_OPERAND_REQUEST(unsigned number, enum RequestMode mode, unsigned register_class);
byte near pascal PICK_FREE_REGISTER(unsigned preferred, unsigned allowed);
static void near pascal SPILL_REGISTER(void);
static void near pascal RECORD_MOVE(byte action, byte is_word, signed char reg, unsigned value, unsigned partner);
static void near pascal ADD_REQUEST(unsigned number, unsigned register_class);
static byte near pascal ACQUIRE_VALUE(unsigned number, unsigned hint);
static byte near pascal FREE_REGISTER_FROM(unsigned registers);
static byte near pascal FIND_VALUE_REGISTER(unsigned number);
static void near pascal RESOLVE_NEXT_BLOCK(struct Block near *block);
static void near pascal CLAIM_REGISTERS(unsigned registers);
static void near pascal ADD_LIVE_VALUE(unsigned number, byte reg);
static void near pascal EXCLUDE_TAKEN_REGISTERS(void);
static void near pascal PREFER_REGISTER(struct Variable near *variable, OPERATION op);
static void near pascal END_OPERATION(void);
static void near pascal NOTE_WRITE(OPERATION op);
static void near pascal NOTE_LAST_ACCESS(OPERATION op);
static void near pascal BEGIN_LIFETIME(struct Variable near *variable, OPERATION op);
static void near pascal END_LIFETIME(struct Variable near *variable);
static void near pascal COUNT_USES_AGAIN(unsigned number);

/* 'pass': 1 to find conflicts, 2 when the variables have their registers */
void far pascal ALLOCATE_REGISTERS(int pass)
{
    struct Variable near *variable;
    register struct Block near *block;

    if (pass == 1 && GLOBAL_REGISTERS && REGISTER_VARIABLES) {
        CANDIDATES = (struct Variable near * near *) TABLE_EXTEND(&REGISTER_DATA, CANDIDATE_COUNT * 2);
        for (variable = FIRST_VARIABLE; variable < VARIABLES_END; variable++)
            if (VARIABLE(variable, number) < CANDIDATE_COUNT)
                CANDIDATE(CANDIDATES + VARIABLE(variable, number)) = variable;
        CONFLICTS = TABLE_EXTEND(&REGISTER_DATA, CANDIDATE_COUNT * SET_SIZE);
        RTL_MEMSET(MK_FP(REGISTER_DATA.segment, CONFLICTS), 0, CANDIDATE_COUNT * SET_SIZE);
        FINDING_CONFLICTS = 1;
    } else
        FINDING_CONFLICTS = 0;
    if (pass == 2 && GLOBAL_REGISTERS && REGISTER_VARIABLES) {
        for (variable = FIRST_VARIABLE; variable < VARIABLES_END; variable++) {
            if (VARIABLE(variable, storage) == SC_PARAM && VARIABLE(variable, flags) & VARF_IN_REGISTER)
                if (VARIABLE(variable, first_op) == 0)
                    VARIABLE(variable, first_op) = 1;
                else
                    VARIABLE(variable, first_op) = 0;
            VARIABLE(variable, last_op) = 1;
        }
        SHARING_REGISTERS = 1;
    } else
        SHARING_REGISTERS = 0;
    REGISTER_HISTORY.used = 0;
    REGISTER_HISTORY.free = 0;
    LIVE_VALUES.used = 0;
    LIVE_VALUES.free = 0;
    for (block = BLOCK_AT(CODE_FUNCTION.last_block); block; block = BLOCK_AT(BLOCK(block, previous)))
        switch (BLOCK(block, kind)) {
        case BLOCK_CODE: case BLOCK_SWITCH:
            COLLECT_REGISTER_HINTS(block);
        }
    LIVE_VALUE_SPILL_END = 0;
    LIVE_VALUE_END = 0;
    SCOPE_REGISTERS = FREE_REGISTERS = ALLOCATABLE_REGISTERS_MASK();
    for (block = BLOCK_AT(CODE_FUNCTION.first_block); block; block = BLOCK_AT(BLOCK(block, next))) {
        BLOCK_EXTRA(block, history) = REGISTER_HISTORY.used;
        switch (BLOCK(block, kind)) {
        case BLOCK_SCOPE_ENTRY:
            if (!SHARING_REGISTERS) {
                SCOPE_BLOCK = block;
                SCOPE_REGISTERS = FREE_REGISTERS = BLOCK_FREE_REGISTERS((unsigned) SCOPE_BLOCK);
            }
            break;
        case BLOCK_SCOPE_EXIT:
            if (!SHARING_REGISTERS) {
                SCOPE_BLOCK = BLOCK_AT(BLOCK(SCOPE_BLOCK, target));
                SCOPE_REGISTERS = FREE_REGISTERS = BLOCK_FREE_REGISTERS((unsigned) SCOPE_BLOCK);
            }
            break;
        case BLOCK_CODE: case BLOCK_SWITCH:
            ALLOCATE_BLOCK_REGISTERS(block);
        }
    }
    if (SHARING_REGISTERS)
        for (variable = FIRST_VARIABLE; variable < VARIABLES_END; variable++)
            if (VARIABLE(variable, flags) & VARF_IN_REGISTER && VARIABLE(variable, last_op) == 1 &&
                VARIABLE(variable, first_op) != 1)
                VARIABLE(variable, last_op) = 0;
}

/* whether an operation or one below it uses a variable that is in the register of 'registers', which is a single one */
int far pascal USES_REGISTER_VARIABLE(unsigned registers, unsigned number)
{
    register OPERATION op = OPERATION_AT(number);
    struct Operation near *operation = &OPERATIONS[OPCODE(op)];

    if (number == 0)
        return 0;
    if (operation->flags & OPF_VARIABLE) {
        if (VARIABLE(LEFT(op), flags) & VARF_IN_REGISTER)
            return 1 << VARIABLE(LEFT(op), register_) == registers;
        else
            return 0;
    } else if (operation->flags & (OPF_NO_OPERANDS | OPF_NO_USE))
        return 0;
    else
        return USES_REGISTER_VARIABLE(registers, LEFT(op)) || USES_REGISTER_VARIABLE(registers, RIGHT(op));
}

/* a variable in a register that has no high byte of its own */
#define IS_VARIABLE_WITHOUT_BYTES(op) \
    (OPERATION_FLAGS(op) & OPF_VARIABLE && VARIABLE(LEFT(op), flags) & VARF_IN_REGISTER && \
     !(LOW_BYTE_REGISTERS & 1 << VARIABLE(LEFT(op), register_)))

/* tells the operations of a block, from the last one, which class of registers their users would like */
static void near pascal COLLECT_REGISTER_HINTS(struct Block near *block)
{
    register OPERATION op;
    unsigned count, wanted, registers, operand_registers;
    struct Operation near *operation;
    char reg;

    count = BLOCK(block, count);
    for (op = OPERATION_AT(BLOCK(block, first) + count - 1); count; count--, op--) {
        register OPERATION operand;

        /* match: with this second assignment -Ov makes no variable of its own for op + 1, where the class is.
           The one of 'operand' gives the two the registers that they have in the IDE */
        op = op;
        operand = operand;
        if (OP_FLAGS(op) & COPF_DEAD)
            continue;
        operation = &OPERATIONS[OPCODE(op)];
        if (operation->flags & NO_OPERATIONS_BELOW)
            continue;
        if (OPCODE(op) == OP_SEQUENCE) {
            /* 'count' is not a size: the class is that of a word unless this is the first operation of the block */
            wanted = REGISTER_CLASS_FOR_SIZE(count, OP_REG_CLASS(op));
            operand = OPERATION_AT(RIGHT(op));
            NARROW_REGISTER_HINT(operand, wanted);
            operand = OPERATION_AT(LEFT(op));
            NARROW_REGISTER_HINT(operand, wanted);
            continue;
        }
        if (OPCODE(op) == OP_SELECT) {
            operand = OPERATION_AT(LEFT(op));
            NARROW_REGISTER_HINT(operand, OP_REG_CLASS(op));
            continue;
        }
        if (OP_FLAGS(op) & COPF_FOLDED) {
            if (LEFT(op)) {
                operand = OPERATION_AT(LEFT(op));
                if ((OP_FLAGS(operand) & COPF_FOLDED) == 0)
                    NARROW_REGISTER_HINT(operand, REFINE_ADDRESS_CLASS(operation->left_class, RIGHT(op)));
            }
            if (RIGHT(op)) {
                operand = OPERATION_AT(RIGHT(op));
                if ((OP_FLAGS(operand) & COPF_FOLDED) == 0)
                    NARROW_REGISTER_HINT(operand, REFINE_ADDRESS_CLASS(operation->right_class, LEFT(op)));
            }
            continue;
        }
        if (RIGHT(op)) {
            operand = OPERATION_AT(RIGHT(op));
            if ((OP_FLAGS(operand) & COPF_FOLDED) == 0)
                NARROW_REGISTER_HINT(operand, operation->right_class);
        }
        if (LEFT(op)) {
            operand = OPERATION_AT(LEFT(op));
            if (REMOVE_DEAD_STORES && OP_FLAGS(operand) & COPF_WRITTEN && operation->flags & OPF_STORES_LEFT &&
                !(operation->flags & OPF_FPU) && (OP_FLAGS(op) & COPF_DONE) == 0) {
                /* a store into a register: the value could be made right there */
                if (OPERATION_FLAGS(operand) & OPF_VARIABLE && VARIABLE(LEFT(operand), flags) & VARF_IN_REGISTER)
                    reg = VARIABLE(LEFT(operand), register_);
                else if (OPERATION_FLAGS(operand) & OPF_NO_USE)
                    reg = LEFT(operand);
                else
                    continue;
                operand = OPERATION_AT(RIGHT(op));
                if (OPCODE(operand) == OP_MEM_HIGH && OP_FLAGS(operand) & COPF_FOLDED &&
                    USES_REGISTER_VARIABLE(1 << reg, RIGHT(op)))
                    OP_FLAGS(operand) &= ~COPF_FOLDED;
                if (!((unsigned) (1 << reg) & ALLOCATABLE_REGISTERS_MASK()))
                    continue;
                if (1 << reg & HIGH_BYTE_REGISTERS && IS_VARIABLE_WITHOUT_BYTES(operand))
                    continue;
                if ((OP_FLAGS(operand) & COPF_FOLDED) == 0) {
                    OP_REG_CLASS(operand) = 0;
                    NARROW_REGISTER_HINT(operand, REGISTER_HINT_CODE(reg, operation->result_size));
                    continue;
                }
                continue;
            }
            if (OP_FLAGS(operand) & COPF_FOLDED)
                continue;
            NARROW_REGISTER_HINT(operand, operation->left_class);
            if (!(operation->flags & OPF_RESULT_IN_LEFT))
                continue;
            operand_registers = CLASS_REGISTERS[OP_REG_CLASS(operand)];
            registers = CLASS_REGISTERS[OP_REG_CLASS(op)];
            if (registers & HIGH_BYTE_REGISTERS && IS_VARIABLE_WITHOUT_BYTES(operand))
                continue;
            if (USES_REGISTERS(registers, RIGHT(op)))
                continue;
            if (registers && (operand_registers & registers) == registers &&
                (LEFT(op) > RIGHT(op) || !USES_REGISTER_VARIABLE(registers, RIGHT(op))))
                NARROW_REGISTER_HINT(operand, OP_REG_CLASS(op));
        }
    }
}

/* the operation gets the class when it has none, or when the class is a part of the one it has */
static void near pascal NARROW_REGISTER_HINT(OPERATION op, unsigned register_class)
{
    unsigned registers, wanted;

    if (OP_REG_CLASS(op)) {
        registers = CLASS_REGISTERS[OP_REG_CLASS(op)];
        wanted = CLASS_REGISTERS[register_class];
        if ((wanted & registers) != wanted)
            return;
        if (CLASS_IS_WORD[OP_REG_CLASS(op)] != CLASS_IS_WORD[register_class])
            return;
    }
    OP_REG_CLASS(op) = register_class;
}

/* the mask of OP_NEED_REGS and OP_SPILL_REGS */
#define REGISTER_OPERAND(op) (LEFT(op) + (RIGHT(op) << 16))

/* gives the values of a block their registers */
static void near pascal ALLOCATE_BLOCK_REGISTERS(struct Block near *block)
{
    register OPERATION op, operand;
    unsigned count, registers, allowed, mask;
    int i;
    unsigned free_registers, live, conflicts;
    struct Variable near * near *target;

    if (FINDING_CONFLICTS) {
        LIVE_SET = live = FIND_LIVE_SET_OF_BLOCK((unsigned) block, (unsigned far *) &NEXT_ACCESS);
        for (i = 0, conflicts = CONFLICTS; i < CANDIDATE_COUNT; i++, conflicts += SET_SIZE)
            if (IS_IN_SET(live, i))
                ADD_TO_SET(MK_FP(REGISTER_DATA.segment, conflicts), MK_FP(LIVENESS.segment, live));
    } else if (SHARING_REGISTERS) {
        struct Variable near *variable;

        LIVE_SET = live = FIND_LIVE_SET_OF_BLOCK((unsigned) block, (unsigned far *) &NEXT_ACCESS);
        free_registers = SCOPE_REGISTERS;
        SCOPE_REGISTERS = ALLOCATABLE_REGISTERS_MASK();
        mask = 0;
        free_registers = SCOPE_REGISTERS & ~free_registers;
        for (i = 0; i < CANDIDATE_COUNT; i++) {
            variable = CANDIDATE(CANDIDATES + i);
            if (IS_IN_SET(live, i)) {
                if (VARIABLE(variable, flags) & VARF_IN_REGISTER)
                    mask |= 1 << VARIABLE(variable, register_);
            } else if (VARIABLE(variable, flags) & VARF_IN_REGISTER && VARIABLE(variable, first_op) &&
                       VARIABLE(variable, last_op) == 1)
                VARIABLE(variable, last_op) = BLOCK(block, first) + 1;
        }
        FREE_REGISTERS |= free_registers;
        FREE_REGISTERS &= ~mask;
        SCOPE_REGISTERS &= ~mask;
    }
    count = BLOCK(block, count);
    CURRENT_OPERATION = BLOCK(block, first);
    op = OPERATION_AT(CURRENT_OPERATION);
    TAKEN_REGISTERS = 0;
    for (; count; END_OPERATION(), count--, op++, CURRENT_OPERATION++) {
        struct Operation near *operation;

        op = op;                        /* match: as in COLLECT_REGISTER_HINTS */
        operation = &OPERATIONS[OPCODE(op)];
        /* these read their operands twice */
        if (IS_COPY_OR_LONG_MEM_PAIR((unsigned) op)) {
            COUNT_USES_AGAIN(LEFT(op));
            COUNT_USES_AGAIN(RIGHT(op));
        }
        if (operation->flags & OPF_VARIABLE) {
            if (operation->flags & OPF_FPU) {
                SET_FPU_DEPTH(op);
                NOTE_WRITE(op);
            }
            if (FINDING_CONFLICTS)
                NOTE_LAST_ACCESS(op);
            else if (SHARING_REGISTERS) {
                if (OP_FLAGS(op) & COPF_FOLDED) {
                    NOTE_LAST_ACCESS(op);
                    continue;
                }
                NOTE_WRITE(op);
            }
        }
        if (OP_FLAGS(op) & (COPF_FOLDED | COPF_DEAD))
            continue;
        LEFT_REGISTER = REG_NONE;
        if (!(operation->flags & NO_OPERATIONS_BELOW) && (OPCODE(op) != OP_SELECT || RIGHT(op) == 0)) {
            if (count <= 1 || !IS_LONG_MEM_PAIR((unsigned) op))
                RESOLVE_REQUESTS(CURRENT_OPERATION, REQUEST_LAST);
            else
                RESOLVE_REQUESTS(CURRENT_OPERATION, REQUEST_AGAIN);
        }
        if (operation->flags & OPF_FPU) {
            OP_REG(op) = REG_NONE;
            if (!(operation->flags & OPF_VARIABLE))
                POP_EVAL_STACK_OPERANDS(op, CURRENT_OPERATION);
            if ((OP_FLAGS(op) & (COPF_FOLDED | COPF_USED)) == COPF_USED)
                PUSH_EVAL_STACK(CURRENT_OPERATION);
            if ((operation->flags & OPF_VARIABLE) == 0) {
                SET_FPU_DEPTH(op);
                continue;
            }
            continue;
        }
        if (operation->destroys)
            ENSURE_REGISTERS_FREE(REGISTER_SETS[operation->destroys]);
        else if (OPCODE(op) == OP_NEED_REGS)
            ENSURE_REGISTERS_FREE(REGISTER_OPERAND(op));
        else if ((operation->flags & (OPF_VARIABLE | OPF_CALL)) == (OPF_VARIABLE | OPF_CALL)) {
            ENSURE_REGISTERS_FREE(RIGHT(op));
            CODEGEN_FLAGS |= CGF_CALLS;
        }
        if ((OP_FLAGS(op) & COPF_USED) == 0) {
            if (OPCODE(op) == OP_SPILL_REGS) {
                unsigned mask;

                mask = REGISTER_OPERAND(op);
                while (LIVE_VALUE_SPILL_END < LIVE_VALUE_END && (FREE_REGISTERS & mask) != mask)
                    SPILL_REGISTER();
                SPILL_EVAL_STACK_TO_TEMPS(CURRENT_OPERATION);
            } else if (OPCODE(op) == OP_SEQUENCE)
                POP_EVAL_STACK_OPERANDS(op, CURRENT_OPERATION);
            else {
                if (operation->flags & OPF_RESULT_IN_LEFT) {
                    mask = 1 << LEFT_REGISTER;
                    CLAIM_REGISTERS(mask);
                    FREE_REGISTERS |= mask & SCOPE_REGISTERS;
                }
                target = TARGET_AT(CURRENT_OPERATION);
                if ((unsigned) target < TARGET_VARIABLES.used && TARGET_VARIABLE(target)) {
                    allowed = CLASS_REGISTERS[operation->result_class];
                    if (operation->flags & OPF_RESULT_IN_LEFT) {
                        if (LEFT_REGISTER == (char) REG_NONE)
                            continue;
                        OP_REG(op) = LEFT_REGISTER;
                    } else
                        OP_REG(op) = PICK_FREE_REGISTER(allowed, allowed);
                }
            }
            continue;
        }
        if (OPCODE(op) == OP_SELECT) {
            byte previous;

            /* the second arm of a ?: has the first one's OP_SELECT at its right, and its value must be in the same register */
            if (RIGHT(op) && !(OPERATION_FLAGS(LEFT(op) * 2) & OPF_FPU)) {
                previous = OP_REG(RIGHT(op) * 2);
                operand = OPERATION_AT(LEFT(op));
                OP_REG_CLASS(operand) = OP_REG_CLASS(op) =
                    REGISTER_HINT_CODE(previous, OPERATIONS[OPCODE(operand)].result_size);
                registers = 1 << previous;
            } else
                previous = REG_NONE;
            RESOLVE_REQUESTS(CURRENT_OPERATION, REQUEST_LAST);
            if (RIGHT(op) == 0)
                POP_EVAL_STACK_OPERANDS(op, CURRENT_OPERATION);
            OP_REG(op) = FIND_VALUE_REGISTER(LEFT(op));
            if (RIGHT(op) && OP_REG(op) != previous) {
                OP_REG(op) = PICK_FREE_REGISTER(registers, registers);
                RECORD_MOVE(HIST_MOVE, CLASS_IS_WORD[operation->result_class], OP_REG(op), LEFT(op), 0);
            }
            continue;
        }
        if (OPCODE(op) == OP_SEQUENCE) {
            operand = op;
            do {
                operand = OPERATION_AT(LEFT(operand));
                operand = OPERATION_AT(LEFT(operand));
            } while (OPCODE(operand) == OP_SEQUENCE);
            if (OPERATION_FLAGS(operand) & OPF_FPU)
                continue;
            OP_REG(op) = OP_REG(LEFT(op) * 2);
        } else if (OPCODE(op) == OP_MEM_HIGH && (OP_REG_CLASS(op) & CLASS_MASK) == RC_ES && RIGHT(op) &&
                   !(1 << REG_ES & FREE_REGISTERS)) {
            allowed = CLASS_REGISTERS[operation->result_class];
            OP_REG(op) = PICK_FREE_REGISTER(allowed, allowed);
        } else {
            if (operation->result_class) {
                allowed = CLASS_REGISTERS[operation->result_class];
                if (OP_REG_CLASS(op) & CLASS_MASK)
                    registers = CLASS_REGISTERS[OP_REG_CLASS(op) & CLASS_MASK];
                else
                    registers = allowed;
                if ((registers & HIGH_BYTE_REGISTERS) == registers && registers & allowed) {
                    OP_REG(op) = (OP_REG_CLASS(op) & CLASS_MASK) - 1;     /* the classes 1 to 8 are single registers */
                    continue;
                }
                if (operation->flags & OPF_RESULT_IN_LEFT) {
                    if (allowed & 1 << LEFT_REGISTER)
                        OP_REG(op) = LEFT_REGISTER;
                    else
                        OP_REG(op) = PICK_FREE_REGISTER(registers, allowed);
                } else
                    OP_REG(op) = PICK_FREE_REGISTER(registers, allowed);
            } else
                continue;
        }
        ADD_LIVE_VALUE(CURRENT_OPERATION, OP_REG(op));
    }
    if (FINDING_CONFLICTS && TAKEN_REGISTERS) {
        EXCLUDE_TAKEN_REGISTERS();
        TAKEN_REGISTERS = REQUESTED_REGISTERS;
    }
    if (BLOCK(block, flags) & BLOCKF_VALUES_PENDING)
        RESOLVE_NEXT_BLOCK(block);
}

/* makes these registers free; the operation destroys them, but they stay free for its result */
static void near pascal ENSURE_REGISTERS_FREE(register unsigned registers)
{
    unsigned free_registers;

    while (LIVE_VALUE_SPILL_END < LIVE_VALUE_END && (FREE_REGISTERS & registers) != registers)
        SPILL_REGISTER();
    free_registers = FREE_REGISTERS;
    CLAIM_REGISTERS(registers);
    FREE_REGISTERS = free_registers;
}

/* the register of an operation's value, for the files that write the code */
byte far pascal GET_ASSIGNED_REGISTER(unsigned number)
{
    register OPERATION op;

    if (number == 0)
        return REG_NONE;
    op = OPERATION_AT(number);
    if (OP_FLAGS(op) & COPF_FOLDED)
        return REG_NONE;
    return OP_REG(op);
}

/* gets the operands of an operation into the registers that it needs. 'mode' is REQUEST_AGAIN when it is the first one of a pair
   that reads a value of four bytes. */
static void near pascal RESOLVE_REQUESTS(unsigned number, enum RequestMode mode)
{
    struct Request far *request;
    int i, changed;
    OPERATION index = OPERATION_AT(number);
    struct Request far *other;
    register int j;
    register OPERATION op;

    REQUEST_COUNT = 0;
    SETTLED_COUNT = 0;
    REQUESTED_REGISTERS = 0;
    SPILLED_COUNT = 0;
    ADD_OPERATION_REQUESTS(number, mode);
    if (REQUEST_COUNT == 0)
        return;
    if (SETTLED_COUNT == REQUEST_COUNT)
        goto settled;
    if (REQUEST_COUNT == 1) {
        REQUESTS[0].reg = ACQUIRE_VALUE(REQUESTS[0].value, REQUESTS[0].own_class);
        goto settled;
    }
    if (SPILLED_COUNT >= REQUEST_COUNT) {
        for (i = 0, request = REQUESTS; i < REQUEST_COUNT; request++, i++)
            request->reg = ACQUIRE_VALUE(request->value, request->own_class);
        goto settled;
    }
    for (;;) {
        /* those whose registers are free of other operands */
        changed = 0;
        for (i = 0, request = REQUESTS; i < REQUEST_COUNT; request++, i++) {
            if (request->reg == (char) REG_NONE)
                continue;
            if (!(1 << request->reg & request->registers) && !(request->registers & REQUESTED_REGISTERS)) {
                request->reg = ACQUIRE_VALUE(request->value, request->own_class);
                request->registers = 1 << request->reg;
                SETTLED_COUNT++;
                changed = 1;
            }
        }
        if (SETTLED_COUNT == REQUEST_COUNT - SPILLED_COUNT)
            break;
        if (changed)
            continue;
        /* then two operands change places */
        for (i = 0, request = REQUESTS; i < REQUEST_COUNT; request++, i++) {
            if (1 << request->reg & request->registers)
                continue;
            for (other = REQUESTS, j = 0; !(1 << request->reg & other->registers) && j < REQUEST_COUNT; other++, j++)
                ;
            if (j < REQUEST_COUNT) {
                RECORD_MOVE(HIST_EXCHANGE, 0, other->reg, request->value, other->value);
                i = other->reg;
                other->reg = request->reg;
                request->reg = i;
                SETTLED_COUNT++;
                if (1 << other->reg & other->registers && !(1 << request->reg & other->registers))
                    SETTLED_COUNT++;
            } else
                REPORT_FATAL(MSG_REGISTER_ALLOCATION);
            break;
        }
        if (SETTLED_COUNT == REQUEST_COUNT - SPILLED_COUNT)
            break;
    }
    for (i = 0, request = REQUESTS; i < REQUEST_COUNT; request++, i++)
        if (request->reg == (char) REG_NONE)
            request->reg = ACQUIRE_VALUE(request->value, request->own_class);
settled:
    for (i = 0, request = REQUESTS; i < REQUEST_COUNT; request++, i++) {
        op = OPERATION_AT(request->value);
        if (OP_REG_CLASS(op) & LAST_ACCESS && mode == REQUEST_LAST && IS_IN_SET(LIVE_SET, VARIABLE(LEFT(op), number))) {
            END_LIFETIME(VARIABLE_AT(LEFT(op)));
            OP_REG_CLASS(op) &= CLASS_MASK;
        }
    }
    for (request = REQUESTS; REQUEST_COUNT; request++, REQUEST_COUNT--) {
        if (request->uses > 1)
            ADD_LIVE_VALUE(request->value, request->reg);
        else if (request->uses && SCOPE_REGISTERS & 1 << request->reg)
            FREE_REGISTERS |= 1 << request->reg;
        op = OPERATION_AT(request->value);
        if (OP_REG_CLASS(op) & LAST_ACCESS && mode == REQUEST_LAST) {
            BEGIN_LIFETIME(VARIABLE_AT(LEFT(op)), op);
            OP_REG_CLASS(op) &= CLASS_MASK;
        }
        if (LEFT(index) == request->value)
            LEFT_REGISTER = request->reg;
    }
    REQUESTED_REGISTERS = 0;
}

static void near pascal ADD_OPERATION_REQUESTS(unsigned number, enum RequestMode mode)
{
    register OPERATION op = OPERATION_AT(number);
    struct Operation near *operation = &OPERATIONS[OPCODE(op)];
    unsigned left_class, right_class;

    if (operation->flags & OPF_NO_USE)
        return;
    if (operation->flags & (OPF_VARIABLE | OPF_NO_OPERANDS)) {
        if (operation->flags & OPF_FPU)
            return;
        if (OP_REG_CLASS(op) & LAST_ACCESS && mode == REQUEST_LAST)
            ADD_REQUEST(number, 0);
        else if ((OP_FLAGS(op) & COPF_FOLDED) == 0)
            ADD_REQUEST(number, 0);
    } else {
        if (OP_FLAGS(op) & COPF_FOLDED) {
            left_class = REFINE_ADDRESS_CLASS(operation->left_class, RIGHT(op));
            right_class = REFINE_ADDRESS_CLASS(operation->right_class, LEFT(op));
        } else {
            left_class = operation->left_class;
            right_class = operation->right_class;
        }
        ADD_OPERAND_REQUEST(LEFT(op), mode, left_class);
        if (OPCODE(op) != OP_SELECT)
            ADD_OPERAND_REQUEST(RIGHT(op), mode, right_class);
    }
}

/* a request for an operand, or for what is inside it when it is part of the instruction. 8087 values need no register here. */
static void near pascal ADD_OPERAND_REQUEST(unsigned number, enum RequestMode mode, unsigned register_class)
{
    OPERATION op;

    if (number) {
        op = OPERATION_AT(number);
        if (OP_FLAGS(op) & COPF_FOLDED)
            ADD_OPERATION_REQUESTS(number, mode);
        else if (!(OPERATION_FLAGS(op) & OPF_FPU))
            ADD_REQUEST(number, register_class);
    }
}

/* the first free one of the allowed registers, if possible one of the preferred ones, and not one that a parameter of a _fastcall
   function comes in */
byte near pascal PICK_FREE_REGISTER(unsigned preferred, register unsigned allowed)
{
    unsigned registers, mask;
    byte reg;

    if (preferred & allowed) {
        mask = allowed & preferred;
        if ((mask & REQUESTED_REGISTERS) != mask && SCOPE_REGISTERS & mask)
            allowed = mask;
    }
    for (;;) {
        reg = 0;
        registers = FREE_REGISTERS & allowed;
        if (registers & ~PARAMETER_REGISTERS)
            registers &= ~PARAMETER_REGISTERS;
        if (registers) {
            mask = 1;
            while (mask) {
                if ((mask & registers) == mask)
                    return reg;
                mask <<= 1;
                reg++;
            }
        }
        SPILL_REGISTER();
    }
}

/* frees the register of the value that was made first: it goes onto the stack. Before a PUSH it moves to another register, as the
   stack must not change there. */
static void near pascal SPILL_REGISTER(void)
{
    register struct LiveValue near *live;
    register OPERATION op;
    unsigned register_class;
    byte reg;

    for (live = LIVE_VALUE_SPILL_END; live < LIVE_VALUE_END && LIVE_VALUE(live, op) == 0; live++)
        ;
    if (live >= LIVE_VALUE_END)
        REPORT_FATAL(MSG_REGISTER_ALLOCATION);
    op = OPERATION_AT(CURRENT_OPERATION);
    if (OPCODE(op) == OP_PUSH_W || OPCODE(op) == OP_PUSH_B) {
        if (FREE_REGISTERS & SCOPE_REGISTERS) {
            reg = PICK_FREE_REGISTER(FREE_REGISTERS, FREE_REGISTERS);
            op = OPERATION_AT(LIVE_VALUE(live, op));
            register_class = OP_REG_CLASS(op) & CLASS_MASK;
            FREE_REGISTERS |= 1 << FIND_VALUE_REGISTER(LIVE_VALUE(live, op)) & SCOPE_REGISTERS;
            RECORD_MOVE(HIST_MOVE, CLASS_IS_WORD[register_class], reg, LIVE_VALUE(live, op), 0);
            FREE_REGISTERS &= ~(1 << reg);
        } else
            REPORT_FATAL(MSG_REGISTER_ALLOCATION);
    } else {
        FREE_REGISTERS |= 1 << FIND_VALUE_REGISTER(LIVE_VALUE(live, op)) & SCOPE_REGISTERS;
        RECORD_MOVE(HIST_PUSH, 0, NO_REGISTER, LIVE_VALUE(live, op), 0);
        LIVE_VALUE_SPILL_END = live + 1;
    }
}

static void near pascal RECORD_MOVE(byte action, byte is_word, signed char reg, unsigned value, unsigned partner)
{
    register struct RegisterHistory near *move = (struct RegisterHistory near *) TABLE_EXTEND(&REGISTER_HISTORY, sizeof(struct RegisterHistory));

    HISTORY(move, action) = action;
    HISTORY(move, operation) = CURRENT_OPERATION;
    HISTORY(move, is_word) = is_word;
    HISTORY(move, register_) = reg;
    HISTORY(move, value) = value;
    HISTORY(move, partner) = partner;
}

/* takes a value from LIVE_VALUES; the later ones move up */
#define REMOVE_LIVE_VALUE(live) \
    LIVE_VALUE_END--; \
    RTL_MEMMOVE(MK_FP(LIVE_VALUES.segment, live), MK_FP(LIVE_VALUES.segment, (live) + 1), \
                (unsigned) LIVE_VALUE_END - (unsigned) (live)); \
    LIVE_VALUES.free = 0; \
    LIVE_VALUES.used = (unsigned) LIVE_VALUE_END

/* asks for a value in a register of a class. It is not in LIVE_VALUES until the request is done. */
static void near pascal ADD_REQUEST(unsigned number, unsigned register_class)
{
    unsigned own_class, uses;
    register struct Request near *request;
    register struct LiveValue near *live;

    uses = 0;
    for (live = 0;; live++) {
        if (live >= LIVE_VALUE_END) {
            for (request = REQUESTS_END - 1; request >= REQUESTS; request--)
                if (request->value == number) {
                    request->uses--;
                    return;
                }
            break;
        }
        if (LIVE_VALUE(live, op) == number) {
            for (request = REQUESTS_END - 1; request >= REQUESTS; request--)
                if (request->value == number) {
                    request->uses--;
                    return;
                }
            uses = LIVE_VALUE(live, uses);
            break;
        }
    }
    request = REQUESTS_END;
    REQUEST_COUNT++;
    request->value = number;
    request->registers = CLASS_REGISTERS[register_class];
    request->reg_class = register_class;
    request->own_class = own_class = OP_REG_CLASS(number * 2) & CLASS_MASK;
    request->own_registers = CLASS_REGISTERS[own_class];
    request->uses = uses;
    if (live < LIVE_VALUE_SPILL_END) {
        request->reg = request->previous = REG_NONE;
        SPILLED_COUNT++;
    } else {
        request->reg = FIND_VALUE_REGISTER(number);
        REQUESTED_REGISTERS |= 1 << request->reg;
        request->previous = REG_NONE;
        if (live < LIVE_VALUE_END) {
            if (request->registers & 1 << request->reg)
                SETTLED_COUNT++;
            REMOVE_LIVE_VALUE(live);
        } else
            SETTLED_COUNT++;
    }
}

/* the register that a value will be read from. One that is on the stack comes back, with all that are above it; one in a wrong
   register moves. */
static byte near pascal ACQUIRE_VALUE(unsigned number, unsigned hint)
{
    register struct LiveValue near *live;
    OPERATION op;
    unsigned register_class;
    byte reg, new_reg;
    unsigned registers;

    live = LIVE_VALUE_END;
    while (live) {
        live--;
        if (LIVE_VALUE(live, op) != number)
            continue;
        if (live < LIVE_VALUE_SPILL_END) {
            do {
                register unsigned registers;

                LIVE_VALUE_SPILL_END--;
                registers = CLASS_REGISTERS[OP_REG_CLASS(LIVE_VALUE(LIVE_VALUE_SPILL_END, op) * 2) & CLASS_MASK];
                if (FREE_REGISTERS & registers)
                    reg = PICK_FREE_REGISTER(registers, registers);
                else
                    reg = FREE_REGISTER_FROM(registers);
                RECORD_MOVE(HIST_POP, 0, reg, LIVE_VALUE(LIVE_VALUE_SPILL_END, op), 0);
                CLAIM_REGISTERS(1 << reg);
            } while (live < LIVE_VALUE_SPILL_END);
        } else
            reg = FIND_VALUE_REGISTER(number);
        REMOVE_LIVE_VALUE(live);
        return reg;
    }
    {
        op = OPERATION_AT(number);
        reg = FIND_VALUE_REGISTER(number);
        if (reg == REG_NONE)
            return reg;
        register_class = OP_REG_CLASS(op) & CLASS_MASK;
        registers = CLASS_REGISTERS[register_class];
        if (!(registers & 1 << reg) && (registers & FREE_REGISTERS || !(CLASS_REGISTERS[hint] & 1 << reg))) {
            new_reg = PICK_FREE_REGISTER(registers, CLASS_REGISTERS[hint]);
            RECORD_MOVE(HIST_MOVE, CLASS_IS_WORD[register_class], new_reg, number, 0);
            FREE_REGISTERS |= 1 << reg & SCOPE_REGISTERS;
            REQUESTED_REGISTERS &= ~(1 << reg);
            REQUESTED_REGISTERS |= 1 << new_reg;
            CLAIM_REGISTERS(1 << new_reg);
            reg = new_reg;
        }
    }
    return reg;
}

/* frees one of these registers: its value moves to another register, first to one of its own class, then to any. The values that
   are requested now come last. */
static byte near pascal FREE_REGISTER_FROM(unsigned registers)
{
    byte reg, new_reg;
    register struct LiveValue near *live;
    OPERATION op;
    unsigned register_class, number, own_registers;
    register struct Request near *request;

    for (live = LIVE_VALUE_SPILL_END + 1; live < LIVE_VALUE_END; live++) {
        number = LIVE_VALUE(live, op);
        op = OPERATION_AT(number);
        reg = FIND_VALUE_REGISTER(number);
        register_class = OP_REG_CLASS(op) & CLASS_MASK;
        own_registers = CLASS_REGISTERS[register_class];
        if (registers & 1 << reg && own_registers & FREE_REGISTERS) {
            new_reg = PICK_FREE_REGISTER(own_registers, own_registers);
            RECORD_MOVE(HIST_MOVE, CLASS_IS_WORD[register_class], new_reg, number, 0);
            CLAIM_REGISTERS(1 << new_reg);
            FREE_REGISTERS |= 1 << reg & SCOPE_REGISTERS;
            return reg;
        }
    }
    for (live = LIVE_VALUE_SPILL_END + 1; live < LIVE_VALUE_END; live++) {
        number = LIVE_VALUE(live, op);
        op = OPERATION_AT(number);
        reg = FIND_VALUE_REGISTER(number);
        if (registers & 1 << reg) {
            new_reg = PICK_FREE_REGISTER(FREE_REGISTERS, FREE_REGISTERS);
            RECORD_MOVE(HIST_MOVE, 1, new_reg, number, 0);
            CLAIM_REGISTERS(1 << new_reg);
            FREE_REGISTERS |= 1 << reg & SCOPE_REGISTERS;
            return reg;
        }
    }
    for (request = REQUESTS_END - 1; request >= REQUESTS; request--)
        if (registers & 1 << request->reg && request->registers & FREE_REGISTERS) {
            reg = request->reg;
            new_reg = PICK_FREE_REGISTER(request->registers, request->registers);
            RECORD_MOVE(HIST_MOVE, CLASS_IS_WORD[request->reg_class], new_reg, request->value, 0);
            CLAIM_REGISTERS(1 << new_reg);
            request->reg = new_reg;
            FREE_REGISTERS |= 1 << reg & SCOPE_REGISTERS;
            return reg;
        }
    for (request = REQUESTS_END - 1; request >= REQUESTS; request--)
        if (registers & 1 << request->reg) {
            reg = request->reg;
            new_reg = PICK_FREE_REGISTER(FREE_REGISTERS, FREE_REGISTERS);
            RECORD_MOVE(HIST_MOVE, CLASS_IS_WORD[request->reg_class], new_reg, request->value, 0);
            CLAIM_REGISTERS(1 << new_reg);
            request->reg = new_reg;
            FREE_REGISTERS |= 1 << reg & SCOPE_REGISTERS;
            return reg;
        }
    /* match: 2.0 has a fatal error here; in 3.0 the function just ends, without a value (only read in the code) */
}

/* the register that a value is in now, after the moves until here */
static byte near pascal FIND_VALUE_REGISTER(unsigned number)
{
    register struct RegisterHistory near *move = (struct RegisterHistory near *) REGISTER_HISTORY.used;

    while (move) {
        move--;
        if (HISTORY(move, operation) < number)
            break;
        if (HISTORY(move, value) == number) {
            if (HISTORY(move, action) == HIST_EXCHANGE) {
                number = HISTORY(move, partner);
                continue;
            }
            return HISTORY(move, register_);
        } else if (HISTORY(move, action) == HIST_EXCHANGE && HISTORY(move, partner) == number)
            number = HISTORY(move, value);
    }
    return OP_REG(number * 2);
}

/* values go on to the next block: its first operation gets its operands already at the end of this one */
static void near pascal RESOLVE_NEXT_BLOCK(register struct Block near *block)
{
    if (LIVE_VALUE_END == 0)
        return;
    block = BLOCK_AT(BLOCK(block, next));
    if (BLOCK(block, count) == 0)
        block = BLOCK_AT(BLOCK(block, next));
    CURRENT_OPERATION = -CURRENT_OPERATION;
    RESOLVE_REQUESTS(BLOCK(block, first), REQUEST_LAST);
}

static void near pascal CLAIM_REGISTERS(unsigned registers)
{
    register struct Block near *block;

    /* match: the program tests SHARING_REGISTERS here and does nothing with it */
    if (!SHARING_REGISTERS) {
    }
    TAKEN_REGISTERS |= registers;
    CLAIMED_REGISTERS |= registers;
    FREE_REGISTERS &= ~registers;
    if (!SHARING_REGISTERS)
        for (block = SCOPE_BLOCK; block; block = BLOCK_AT(BLOCK(block, target)))
            BLOCK(block, first) |= registers;
}

static void near pascal ADD_LIVE_VALUE(unsigned number, byte reg)
{
    register struct LiveValue near *live;

    CLAIM_REGISTERS(1 << reg);
    live = (struct LiveValue near *) TABLE_EXTEND(&LIVE_VALUES, sizeof(struct LiveValue));
    LIVE_VALUE(live, op) = number;
    LIVE_VALUE(live, uses) = 1;
    LIVE_VALUE_END = live + 1;
}

/* the number of the highest bit: the register of a mask for one register */
byte far pascal HIGH_BIT_INDEX(unsigned value)
{
    byte result;

    result = REG_NONE;
    while (value) {
        result++;
        value >>= 1;
    }
    return result;
}

void far pascal ADD_TO_SET(byte far *set, byte far *other)
{
    int i;

    for (i = 0; i < SET_SIZE; i++, set++, other++)
        *set |= *other;
}

/* the variables that are needed now cannot have the registers that were taken */
static void near pascal EXCLUDE_TAKEN_REGISTERS(void)
{
    int i;

    for (i = 0; i < CANDIDATE_COUNT; i++)
        if (IS_IN_SET(LIVE_SET, i))
            VARIABLE(CANDIDATE(CANDIDATES + i), excluded) |= TAKEN_REGISTERS;
}

/* an assignment gives a variable its value, which is in a register: the variable may have that one. Only read in the code: the
   registers should have been looked at before the call; now the test changes nothing. */
static void near pascal PREFER_REGISTER(register struct Variable near *variable, register OPERATION op)
{
    unsigned mask, excluded;

    BEGIN_LIFETIME(variable, op);
    excluded = VARIABLE(variable, excluded);
    mask = 1 << OP_REG(op);
    if (!(mask & excluded))
        VARIABLE(variable, excluded) &= ~mask;
}

/* after an operation: what changes in the set of variables */
static void near pascal END_OPERATION(void)
{
    register struct Variable near *variable;
    register OPERATION op;
    struct Variable near * near *target;

    if (FINDING_CONFLICTS == 0 && SHARING_REGISTERS == 0)
        return;
    target = TARGET_AT(CURRENT_OPERATION);
    op = OPERATION_AT(CURRENT_OPERATION);
    if ((unsigned) target >= TARGET_VARIABLES.used || TARGET_VARIABLE(target) == 0) {
        if (OP_REG_CLASS(op) & VARIABLE_BEGINS) {
            OP_REG_CLASS(op) &= ~VARIABLE_BEGINS;
            PREFER_REGISTER(VARIABLE_AT(LEFT(op)), op);
        }
        variable = 0;
    } else
        variable = TARGET_VARIABLE(target);
    while (ACCESS(NEXT_ACCESS, number) == CURRENT_OPERATION) {
        if (VARIABLE_AT(ACCESS(NEXT_ACCESS, variable)) == variable) {
            PREFER_REGISTER(variable, op);
            VARIABLE(variable, preferred_register) = OP_REG(op);
        }
        NEXT_ACCESS--;
    }
}

static void near pascal NOTE_WRITE(register OPERATION op)
{
    register struct Variable near *variable;

    if (!GLOBAL_REGISTERS)
        return;
    for (; ACCESS(NEXT_ACCESS, number) == CURRENT_OPERATION; NEXT_ACCESS--) {
        if (ACCESS(NEXT_ACCESS, variable) != LEFT(op))
            continue;
        variable = VARIABLE_AT(ACCESS(NEXT_ACCESS, variable));
        if (!IS_IN_SET(LIVE_SET, VARIABLE(variable, number)))
            BEGIN_LIFETIME(variable, op);
        else
            END_LIFETIME(variable);
    }
}

static void near pascal NOTE_LAST_ACCESS(register OPERATION op)
{
    if ((OP_FLAGS(op) & COPF_USED) == 0)
        return;
    while (ACCESS(NEXT_ACCESS, number) == CURRENT_OPERATION) {
        if (ACCESS(NEXT_ACCESS, variable) == LEFT(op))
            OP_REG_CLASS(op) |= LAST_ACCESS;
        NEXT_ACCESS--;
    }
    if (OP_FLAGS(op) & COPF_FOLDED)
        return;
    if (OPERATION_FLAGS(op) & OPF_NO_OPERANDS)
        return;
    if (IS_IN_SET(LIVE_SET, VARIABLE(LEFT(op), number))) {
        END_LIFETIME(VARIABLE_AT(LEFT(op)));
        OP_REG_CLASS(op) |= VARIABLE_BEGINS;
    }
}

/* from here on the variable has a value that is needed */
static void near pascal BEGIN_LIFETIME(register struct Variable near *variable, OPERATION op)
{

    if (FINDING_CONFLICTS) {
        int i;
        unsigned conflicts;

        if (TAKEN_REGISTERS) {
            EXCLUDE_TAKEN_REGISTERS();
            TAKEN_REGISTERS = 0;
        }
        ADD_TO_SET(MK_FP(REGISTER_DATA.segment, CONFLICTS + VARIABLE(variable, number) * SET_SIZE),
                   MK_FP(LIVENESS.segment, LIVE_SET));
        for (conflicts = CONFLICTS, i = 0; i < CANDIDATE_COUNT; conflicts += SET_SIZE, i++)
            if (IS_IN_SET(LIVE_SET, i))
                SET_BYTE(REGISTER_DATA, conflicts, VARIABLE(variable, number)) |= 1 << (VARIABLE(variable, number) & 7);
        SET_BYTE(LIVENESS, LIVE_SET, VARIABLE(variable, number)) |= 1 << (VARIABLE(variable, number) & 7);
        VARIABLE(variable, excluded) |= SCOPE_REGISTERS & ~FREE_REGISTERS | REQUESTED_REGISTERS;
    } else if (SHARING_REGISTERS) {
        SET_BYTE(LIVENESS, LIVE_SET, VARIABLE(variable, number)) |= 1 << (VARIABLE(variable, number) & 7);
        if (VARIABLE(variable, flags) & VARF_IN_REGISTER) {
            unsigned mask;

            mask = 1 << VARIABLE(variable, register_);
            if (!(VARIABLE(variable, flags) & 8) && VARIABLE(variable, first_op) == 0)
                VARIABLE(variable, first_op) = (unsigned) op >> 1;
            SCOPE_REGISTERS &= ~mask;
            FREE_REGISTERS &= ~mask;
        }
    }
}

/* its value is not needed any more */
static void near pascal END_LIFETIME(register struct Variable near *variable)
{
    if (FINDING_CONFLICTS) {
        if (TAKEN_REGISTERS) {
            EXCLUDE_TAKEN_REGISTERS();
            TAKEN_REGISTERS = REQUESTED_REGISTERS;
        }
    } else if (SHARING_REGISTERS) {
        if (VARIABLE(variable, flags) & VARF_IN_REGISTER) {
            unsigned mask = 1 << VARIABLE(variable, register_);

            SCOPE_REGISTERS |= mask;
            FREE_REGISTERS |= mask;
        }
        VARIABLE(variable, last_op) = CURRENT_OPERATION + 1;
    }
    SET_BYTE(LIVENESS, LIVE_SET, VARIABLE(variable, number)) &= ~(1 << (VARIABLE(variable, number) & 7));
}

/* one use more for a value, or for the values below an operation that has no register itself */
static void near pascal COUNT_USES_AGAIN(unsigned number)
{
    register OPERATION op;
    register struct LiveValue near *live;

    if (number == 0)
        return;
    op = OPERATION_AT(number);
    if (OP_REG(op) != REG_NONE) {
        for (live = 0; live < LIVE_VALUE_END; live++)
            if (LIVE_VALUE(live, op) == number) {
                LIVE_VALUE(live, uses)++;
                return;
            }
    } else if (!(OPERATION_FLAGS(op) & NO_OPERATIONS_BELOW)) {
        COUNT_USES_AGAIN(LEFT(op));
        COUNT_USES_AGAIN(RIGHT(op));
    }
}
