/* in BCC: 67 at 0000 */
/* in the IDE: 127 at 0000 */
/* opts in the IDE: -K -b- */
/* FLOWLOOP.C: which blocks of a function follow which, and its loops; and -Ol: a loop that fills an array becomes one string
   instruction.
   FIND_LOOPS makes three things, one after the other:
   - the flow graph: BlockInfo.edges of a block has the blocks that lead to it;
   - the dominators: for every block the set of those that each way from the start of the function to it goes through. They begin
     as all blocks, and then each edge takes away what does not dominate the block where it comes from, until nothing changes;
   - the loops: an edge to a block that dominates its source goes back to the head of a loop. All blocks from which
     the source can be reached without the head are in the loop. Every loop gets a block before its head (loop_entry), where the other
     passes can put code that is to run once, and the list of its blocks (loop_blocks), the head first.
   The loops must still have the form that the parser gave them, with the test behind the body and a jump to it in front:
       for (i = 0; i < 100; i++)            mov cx,50
           a[i] = 0;             becomes    les di,a
                                            xor ax,ax
                                            rep stosw
                                            mov i,100
   COMPACT_LOOP looks for this form: a test of a counter with < or <= against a limit that the loop does not change; a start value
   that is a constant or a variable; a body that is one store into an array of char or int; and i++. When the two limits are not
   both constants the number is computed, and a test in front jumps over the whole when it is not positive.
   It relies on RESOLVE_JUMP_TARGETS (JUMPOPT.C): the jumps lead to blocks that are code.

   What the code does wrong; seen in the code that BCC 3.0 makes with -ml -O2 (not run):
   - the address is not looked at: when p is a char *, *(int *) (p + i) = x for each i < 10 is taken for a fill with 10 words one after the
     other, though the words should overlap. In (a + i)[i] = 1 the address still has the counter in it, and it is read before
     the counter has a value;
   - for (i = n; i <= 9; i++) a[i] = 0 clears one element too many: the 1 for <= is added to the limit and to CX;
   - after for (i = 0; i <= n; i++) ... with a variable n the counter is n, not n + 1;
   - a negative char constant is put together with its sign: with -2 every second byte becomes 0FFh. */
#include "OPTIMIZE.H"
#include "OPTIONS.H"
#include "KIND.H"
#include "SYMCLASS.H"

unsigned FLOW_BLOCK_COUNT;              /* only of blocks that are code */
unsigned BLOCK_SET_BYTES;               /* the size of a set of blocks */
unsigned LOOP_SET_PLACE;                /* the set of the loop that ADD_TO_LOOP works on, in LOOP_SET */
int ADDED_BLOCKS;                       /* how many it has added */
/* the loop that COMPACT_LOOP works on. Values are numbers of operations. */
enum ElementSize { FILL_BYTES = 1, FILL_WORDS } ELEMENT_SIZE;   /* of the array */
unsigned FILL_VALUE;                    /* what is stored */
long ITERATIONS;                        /* when LOOP_START and LOOP_LIMIT are constants */
long START_VALUE;                       /* of a constant */
long LIMIT_VALUE;                       /* only DROP_FIRST_TEST reads it, and nobody sets it */
unsigned LOOP_LIMIT;
unsigned LOOP_START;
int IS_INCLUSIVE;                       /* the test is <=, not < */
int LIMIT_IS_KNOWN;                     /* they are constants */
int START_IS_KNOWN;
int LIMIT_IS_LEFT;                      /* the test is written the other way round: 10 > i */
unsigned FILL_ADDRESS;                  /* of the array, without the counter */
unsigned FILL_SEGMENT;                  /* 0 for DS */
int VALUE_IS_CONSTANT;
unsigned LOOP_COUNTER;                  /* the place of the variable */

static byte BITS[] = { 0x01, 0x02, 0x04, 0x08, 0x10, 0x20, 0x40, 0x80 };
/* the sets of blocks: where a number is in them */
#define BYTE_OF(number)     ((number) >> 3)
#define BIT_OF(number)      BITS[(number) & 7]
#define MAX_BLOCK_BYTES     724             /* FIND_LOOPS does nothing when all sets together are larger than 64 KB */

/* whether it is code, and not the start or the end of a scope or a label */
#define IS_CODE(block) \
    (BLOCK(block, kind) == BLOCK_CODE || BLOCK(block, kind) == BLOCK_SWITCH || BLOCK(block, kind) == BLOCK_ASM)
#define SKIP_TO_CODE(block) \
    while (block && !IS_CODE(block)) \
        block = (BLOCK_PLACE) BLOCK(block, next)
#define NEXT_CODE(block) \
    (IS_CODE(BLOCK(block, next)) ? BLOCK(block, next) : CODE_BLOCK_AFTER((BLOCK_PLACE) BLOCK(block, next)))
#define BLOCK_NUMBER(block) BLOCK_EXTRA(block, references)
#define ALL_BLOCKS(block)   block = (BLOCK_PLACE) CODE_FUNCTION.first_block; block; block = (BLOCK_PLACE) BLOCK(block, next)
/* the place of the set of a block in DOMINATORS */
#define ROW(number)         ((number) == 0 ? 0 : BLOCK_SET_BYTES * (number))
#define DOMINATOR_SET(row)  ((byte far *) MK_FP(DOMINATORS.segment, row))
#define LOOP_BYTE(place)    (*(byte far *) MK_FP(LOOP_SET.segment, place))
#define IS_IN_LOOP(set, number) (LOOP_BYTE((set) + BYTE_OF(number)) & BIT_OF(number))

#define IS_VARIABLE(op)     ((OPERATIONS[OPCODE(op)].flags & (OPF_VARIABLE | OPF_CALL)) == OPF_VARIABLE)
#define HAS_VARIABLE(op)    (OPERATIONS[OPCODE(op)].flags & OPF_VARIABLE)
#define IS_CONSTANT(op)     (OPCODE(op) == OP_CONST_W || OPCODE(op) == OP_CONST_B)
#define CONSTANT_OF(op)     ((unsigned long) LEFT(op) + ((unsigned long) RIGHT(op) << 16))
#define INT_VALUE(op)       (LEFT(op) + (RIGHT(op) << 16))
#define IS_MEMORY(op)       (OPCODE(op) >= OP_MEM_B && OPCODE(op) <= OP_MEM_HIGH)
#define IS_CALL(op)         (OPCODE(op) >= OP_CALL_NEAR_PTR && OPCODE(op) <= OP_CALL_FAR)
#define IS_MOVE(op)         (OPCODE(op) >= OP_MOV_B && OPCODE(op) <= OP_MOV_W)
#define IS_COUNTER(op)      (IS_VARIABLE(op) && LEFT(op) == LOOP_COUNTER)
#define OPF_OPERATIONS      0x30000L        /* one of its operands is an operation */

/* adds to a constant. The shift is one of an int, so the high word becomes 0. */
#define ADD_TO_OPERATION(op, difference) { \
        long old = CONSTANT_OF(op); \
        \
        LEFT(op) = old + (difference); \
        RIGHT(op) = (int) (old + (difference)) << 16; \
    }
#define ADD_TO_CONSTANT(number, difference) { \
        register OPERATION op = OPERATION_AT(number); \
        \
        ADD_TO_OPERATION(op, difference); \
    }
/* an operation that is there already becomes another one, without operands */
#define SET_OPERATION(op, opcode) \
    OPCODE(op) = opcode; \
    OP_FLAGS(op) = 0; \
    LEFT(op) = 0; \
    RIGHT(op) = 0
/* puts a new block with the last operations behind another one */
#define INSERT_BEHIND(block, after) \
    BLOCK(block, next) = BLOCK(after, next); \
    BLOCK(BLOCK(block, next), previous) = (unsigned) block; \
    BLOCK(after, next) = (unsigned) block; \
    BLOCK(block, previous) = (unsigned) after; \
    BLOCK(block, count) = NEXT_OPERATION - BLOCK(block, first)
/* the block is not in a loop any more */
#define LOWER_WEIGHT(block) \
    if (BLOCK_INFO(block, weight) > 1) \
        BLOCK_INFO(block, weight) /= 3

/* what a loop does to variables without their names */
enum LoopEffect { EFFECT_CALL = 1, EFFECT_STORE };

int far pascal IS_INVARIANT(unsigned operation);

/* makes REP STOSW of a loop. The block before the loop, where the counter gets its start value, ends with these operations: the
   value, the counter, and the store; they become the value for CX when the number of elements is known. Otherwise two new
   blocks stand behind it: a test and the computation of CX. The body becomes the values for ES:DI and AX, the block with i++ becomes
   the string instruction, and the test at the end sets the counter to the limit. */
static void far pascal MAKE_STRING_FILL(BLOCK_PLACE head)
{
    register OPERATION op;
    register BLOCK_PLACE block;
    unsigned number;
    unsigned is_word = VARIABLE(LOOP_COUNTER, kind) < TK_SHORT ? 0 : 1;
    OPERATION operand;
    register BLOCK_PLACE other;
    unsigned first;

    block = (BLOCK_PLACE) BLOCK_INFO(head, loop_entry);
    number = BLOCK(block, first) + BLOCK(block, count) - 1;
    {
        operand = op = OPERATION_AT(number);
        if (LIMIT_IS_KNOWN && START_IS_KNOWN) {
            OPCODE(operand) = OP_TO_CX;
            OP_FLAGS(operand) = 0;
            RIGHT(op) = 0;
        }
        op--;
        number--;
        if (LIMIT_IS_KNOWN && START_IS_KNOWN)
            OP_FLAGS(op) |= COPF_DEAD;
        op--;
        number--;
        if (LIMIT_IS_KNOWN && START_IS_KNOWN) {
            if (ELEMENT_SIZE == FILL_WORDS) {
                LEFT(op) = ITERATIONS;
                RIGHT(op) = (int) ITERATIONS << 16;
            } else {
                LEFT(op) = ITERATIONS / 2;
                RIGHT(op) = (int) (ITERATIONS / 2) << 16;
            }
            LEFT(operand) = number;
            other = block;
            BLOCK(block, jump) = JUMP_NONE;
            BLOCK(block, target) = 0;
        } else {
            unsigned left, right;
            int size;

            BLOCK(block, jump) = JUMP_NONE;
            BLOCK(block, target) = 0;
            other = (BLOCK_PLACE) NEW_BLOCK();
            BLOCK_INFO(other, weight) = BLOCK_INFO(block, weight);
            right = COPY_OPERATION(LOOP_LIMIT);
            left = NEW_KNOWN_VARIABLE_OPERATION(is_word + OP_VAR_B, LOOP_COUNTER, 0);
            NEW_OPERATION(is_word + OP_CMP_B, 0, left, right);
            INSERT_BEHIND(other, block);
            if (LIMIT_IS_LEFT) {
                switch (BLOCK(head, jump)) {
                case JUMP_JLE: BLOCK(other, jump) = JUMP_JGE; break;
                case JUMP_JBE: BLOCK(other, jump) = JUMP_JAE; break;
                case JUMP_JL: BLOCK(other, jump) = JUMP_JG; break;
                case JUMP_JB: BLOCK(other, jump) = JUMP_JA; break;
                case JUMP_JGE: BLOCK(other, jump) = JUMP_JLE; break;
                case JUMP_JAE: BLOCK(other, jump) = JUMP_JBE; break;
                case JUMP_JG: BLOCK(other, jump) = JUMP_JL; break;
                case JUMP_JA: BLOCK(other, jump) = JUMP_JB; break;
                }
                BLOCK(other, jump) = INVERTED_JUMP(BLOCK(other, jump));
            } else
                BLOCK(other, jump) = INVERTED_JUMP(BLOCK(head, jump));
            BLOCK(other, target) = NEXT_CODE(head);
            BLOCK(BLOCK(other, target), flags) |= BLOCKF_REGS_UNKNOWN;
            block = other;
            other = (BLOCK_PLACE) NEW_BLOCK();
            BLOCK_INFO(other, weight) = BLOCK_INFO(block, weight);
            left = COPY_OPERATION(LOOP_LIMIT);
            if (LIMIT_IS_KNOWN && IS_INCLUSIVE)
                ADD_TO_CONSTANT(left, 1);
            right = COPY_OPERATION(LOOP_START);
            if (START_IS_KNOWN && IS_INCLUSIVE)
                ADD_TO_CONSTANT(right, -1);
            size = OPERATIONS[OPCODE(OPERATION_AT(left))].result_size - 1;
            right = NEW_OPERATION(size + OP_SUB_B, 0, left, right);
            NEW_OPERATION(OP_TO_CX, 0, right, 0);
            if (!START_IS_KNOWN && IS_INCLUSIVE)
                NEW_OPERATION(OP_INC_W, COPF_ASSIGN, NEW_OPERATION(OP_REG_W, 0, REG_CX, 0), 0);
            INSERT_BEHIND(other, block);
            BLOCK(other, jump) = JUMP_NONE;
            BLOCK(other, target) = 0;
        }
    }
    BLOCK_INFO(head, edges) = 0;
    BLOCK(head, flags) &= ~BLOCKF_LOOP_HEAD;
    LOWER_WEIGHT(head);
    block = (BLOCK_PLACE) BLOCK(other, next);
    first = NEXT_OPERATION;
    if (START_IS_KNOWN && !START_VALUE || !(HAS_VARIABLE(OPERATION_AT(FILL_ADDRESS)) && ELEMENT_SIZE == FILL_BYTES))
        number = COPY_OPERATION(FILL_ADDRESS);
    if (!START_IS_KNOWN || START_VALUE) {
        if (ELEMENT_SIZE == FILL_WORDS) {
            if (START_IS_KNOWN)
                number = NEW_OPERATION(OP_ADD_W, 0, number, NEW_CONSTANT_OPERATION(OP_CONST_W, START_VALUE << 1));
            else {
                unsigned start = COPY_OPERATION(LOOP_START);

                start = NEW_OPERATION(OP_SHL_W, 0, start, NEW_CONSTANT_OPERATION(OP_CONST_B, 1));
                number = NEW_OPERATION(OP_ADD_W, 0, number, start);
            }
        } else {
            unsigned offset;

            if (START_IS_KNOWN)
                offset = NEW_CONSTANT_OPERATION(OP_CONST_W, START_VALUE);
            else
                offset = COPY_OPERATION(LOOP_START);
            if (HAS_VARIABLE(OPERATION_AT(FILL_ADDRESS)) && ELEMENT_SIZE == FILL_BYTES)
                number = COPY_OPERATION(FILL_ADDRESS);
            number = NEW_OPERATION(OP_ADD_W, 0, number, offset);
        }
    }
    if (FILL_SEGMENT)
        NEW_OPERATION(OP_TO_DI_ES, 0, number, COPY_OPERATION(FILL_SEGMENT));
    else
        NEW_OPERATION(OP_TO_DI_ES, 0, number, NEW_OPERATION(OP_REG_W, 0, REG_DS, 0));
    if (ELEMENT_SIZE == FILL_BYTES) {
        if (VALUE_IS_CONSTANT) {
            OPERATION constant = OPERATION_AT(FILL_VALUE);
            int value = INT_VALUE(constant) << 8 | INT_VALUE(constant);

            NEW_OPERATION(OP_TO_AX, 0, NEW_CONSTANT_OPERATION(OP_CONST_W, value), 0);
        } else {
            NEW_OPERATION(OP_TO_AL, 0, COPY_OPERATION(FILL_VALUE), 0);
            NEW_OPERATION(OP_MOV_B, COPF_ASSIGN, NEW_OPERATION(OP_REG_B, 0, 1, 0), NEW_OPERATION(OP_REG_B, 0, REG_AX, 0));
        }
    } else
        NEW_OPERATION(OP_TO_AX, 0, COPY_OPERATION(FILL_VALUE), 0);
    if (!(LIMIT_IS_KNOWN && START_IS_KNOWN) && ELEMENT_SIZE != FILL_WORDS)
        NEW_OPERATION(OP_SHR_W, COPF_ASSIGN, NEW_OPERATION(OP_REG_W, 0, REG_CX, 0), NEW_CONSTANT_OPERATION(OP_CONST_B, 1));
    {
        number = BLOCK(block, count);
        op = OPERATION_AT(BLOCK(block, first) + number - 1);
        while (number) {
            OP_FLAGS(op) |= COPF_DEAD;
            number--;
            op--;
        }
        BLOCK(block, first) = first;
        BLOCK(block, count) = NEXT_OPERATION - first;
        LOWER_WEIGHT(block);
        block = (BLOCK_PLACE) BLOCK(block, next);
        LOWER_WEIGHT(block);
        number = BLOCK(block, first);
        op = OPERATION_AT(number);
        if (OPCODE(op) == OP_LINE) {
            number++;
            op++;
        }
        SET_OPERATION(op, OP_REP);
        op++;
        number++;
        SET_OPERATION(op, OP_STOSW);
        op++;
        number++;
        if (LIMIT_IS_KNOWN && START_IS_KNOWN) {
            if (ELEMENT_SIZE == FILL_BYTES && ITERATIONS & 1) {
                SET_OPERATION(op, OP_STOSB);
                op++;
                number++;
            } else
                OP_FLAGS(op) |= COPF_DEAD;
        } else {
            OP_FLAGS(op) |= COPF_DEAD;
            if (ELEMENT_SIZE == FILL_BYTES) {
                BLOCK(block, jump) = JUMP_JNC;
                BLOCK(block, target) = NEXT_CODE(block);
                other = (BLOCK_PLACE) NEW_BLOCK();
                BLOCK_INFO(other, weight) = BLOCK_INFO(block, weight);
                NEW_OPERATION(OP_STOSB, 0, 0, 0);
                INSERT_BEHIND(other, block);
                BLOCK(other, jump) = JUMP_NONE;
                BLOCK(other, target) = 0;
                block = other;
            }
        }
        block = (BLOCK_PLACE) BLOCK(block, next);
        number = BLOCK(block, count) + BLOCK(block, first) - 1;
        op = OPERATION_AT(number);
        OPCODE(op) = OP_MOV_B + is_word;
        OP_FLAGS(op) = COPF_ASSIGN;
        {
            operand = OPERATION_AT(RIGHT(op));
            if (IS_COUNTER(operand)) {
                unsigned left = RIGHT(op);

                RIGHT(op) = LEFT(op);
                LEFT(op) = left;
            } else if (LIMIT_IS_KNOWN && IS_INCLUSIVE)
                ADD_TO_OPERATION(operand, 1);
        }
        OP_FLAGS(OPERATION_AT(LEFT(op))) |= COPF_WRITTEN;
    }
    BLOCK(block, jump) = JUMP_NONE;
    OPTIMIZATIONS_DONE |= 0x40;
}

/* finds the start value: the block before the loop must end with its store. 0 when this loop cannot be compacted or runs not at all */
static int far pascal FIND_START(BLOCK_PLACE block)
{
    OPERATION op, operand;
    register OPERATION start;

    if (BLOCK(block, count) < 3)
        return 0;
    op = OPERATION_AT(BLOCK(block, first) + BLOCK(block, count) - 1);
    if (!IS_MOVE(op))
        return 0;
    operand = OPERATION_AT(LEFT(op));
    if (!IS_COUNTER(operand))
        return 0;
    start = OPERATION_AT(RIGHT(op));
    LOOP_START = RIGHT(op);
    if (IS_CONSTANT(start)) {
        START_VALUE = CONSTANT_OF(start);
        START_IS_KNOWN = 1;
        if (LIMIT_IS_KNOWN) {
            ITERATIONS = CONSTANT_OF(OPERATION_AT(LOOP_LIMIT)) - CONSTANT_OF(start);
            if (IS_INCLUSIVE)
                ITERATIONS++;
            if (ITERATIONS <= 0)
                return 0;
        }
    } else {
        if (OPCODE(start) < OP_VAR_B || OPCODE(start) > OP_VAR_LDBL)
            return 0;
        START_IS_KNOWN = 0;
    }
    if (BLOCK(block, jump) == JUMP_JMP)
        return 1;
    return 0;
}

/* whether the loop is one store of a value into an array, and i++. It looks at the body, and at the block behind it; the store must be
   the last operation of the body, and the only one. The address is a sum with the counter on one side; for words the
   counter can have a shift by 1 (but need not, see above). */
static int far pascal IS_FILL(BLOCK_PLACE block, BLOCK_PLACE head)
{
    register OPERATION op;
    register unsigned count;
    OPERATION other, operand;
    struct LoopBlock near *entry;

    for (entry = (struct LoopBlock near *) BLOCK_INFO(head, loop_blocks); entry; entry = (struct LoopBlock near *) LOOP_BLOCK(entry, next)) {
        count = BLOCK(LOOP_BLOCK(entry, block), count);
        for (op = OPERATION_AT(BLOCK(LOOP_BLOCK(entry, block), first)); count > 0; op++, count--)
            if (IS_CALL(op))
                return 0;
    }
    count = BLOCK(block, count);
    if (count < 6)
        return 0;
    op = OPERATION_AT(BLOCK(block, first) + count - 1);
    if (!IS_MOVE(op))
        return 0;
    for (other = op - 1; count > 1; count--, other--)
        if (OP_FLAGS(other) & COPF_ASSIGN)
            return 0;
    FILL_VALUE = RIGHT(op);
    if (!IS_INVARIANT(FILL_VALUE))
        return 0;
    VALUE_IS_CONSTANT = IS_CONSTANT(OPERATION_AT(FILL_VALUE)) ? 1 : 0;
    op = OPERATION_AT(LEFT(op));
    if (!IS_MEMORY(op) || OPCODE(op) == OP_MEM_LOW)
        return 0;
    FILL_SEGMENT = RIGHT(op);
    ELEMENT_SIZE = OPERATIONS[OPCODE(op)].result_size;
    if (ELEMENT_SIZE != FILL_BYTES && ELEMENT_SIZE != FILL_WORDS)
        return 0;
    other = OPERATION_AT(LEFT(op));
    if (OPCODE(other) != OP_ADD_B && OPCODE(other) != OP_ADD_W)
        return 0;
    operand = OPERATION_AT(LEFT(other));
    if (OPCODE(operand) == OP_MEM_LOW)
        return 0;
left:
    if (IS_COUNTER(operand)) {
        FILL_ADDRESS = RIGHT(other);
        goto found;
    }
    if (ELEMENT_SIZE == FILL_WORDS && (OPCODE(operand) == OP_SHL_W || OPCODE(operand) == OP_SHL_B)) {
        OPERATION shift = OPERATION_AT(RIGHT(operand));

        if (!(IS_CONSTANT(shift) && CONSTANT_OF(shift) == 1))
            return 0;
        operand = OPERATION_AT(LEFT(operand));
        goto left;
    }
    operand = OPERATION_AT(RIGHT(other));
right:
    if (IS_COUNTER(operand)) {
        FILL_ADDRESS = LEFT(other);
        goto found;
    }
    if (ELEMENT_SIZE == FILL_WORDS && (OPCODE(operand) == OP_SHL_W || OPCODE(operand) == OP_SHL_B)) {
        OPERATION shift = OPERATION_AT(RIGHT(operand));

        if (!(IS_CONSTANT(shift) && CONSTANT_OF(shift) == 1))
            return 0;
        operand = OPERATION_AT(LEFT(operand));
        goto right;
    }
    return 0;
found:
    if (BLOCK(block, jump))
        return 0;
    block = (BLOCK_PLACE) BLOCK(block, next);
    if (BLOCK(block, count) != 3 && BLOCK(block, count) != 4)
        return 0;
    op = OPERATION_AT(BLOCK(block, first));
    if (OPCODE(op) == OP_LINE)
        op++;
    if (IS_CONSTANT(op) && CONSTANT_OF(op) == 1)
        op++;
    else
        return 0;
    if (IS_COUNTER(op))
        op++;
    else
        return 0;
    if (OPCODE(op) != OP_ADD_B && OPCODE(op) != OP_ADD_W)
        return 0;
    if (BLOCK(block, jump))
        return 0;
    return 1;
}

/* whether a value is the same in all rounds of the loop: constants, variables that it does not change, and sums and the like of them */
int far pascal IS_INVARIANT(unsigned operation)
{
    register OPERATION op;
    register int is_invariant;

    if (!operation)
        return 0;
    op = OPERATION_AT(operation);
    if (IS_CONSTANT(op))
        return 1;
    if (IS_VARIABLE(op))
        return IS_UNCHANGED_IN_LOOP(op);
    if (OPERATIONS[OPCODE(op)].flags & OPF_OPERATIONS) {
        is_invariant = IS_INVARIANT(LEFT(op));
        if (is_invariant)
            is_invariant = IS_INVARIANT(RIGHT(op));
        return is_invariant;
    }
    return 0;
}

/* finds the counter and the limit in the test of the loop, and which variables the loop changes (LoopVariable.state). 1 when the test
   has the right form. */
static int far pascal FIND_LIMIT(BLOCK_PLACE head)
{
    unsigned number = BLOCK(head, count) + BLOCK(head, first) - 1;
    register OPERATION op = OPERATION_AT(number);
    unsigned left, right;
    OPERATION left_operand, right_operand;
    int effects = 0;
    struct LoopVariable near *loop_variable;
    struct Variable near *variable;
    unsigned count;
    unsigned block_count;
    struct LoopBlock near *entry;

    if (OPCODE(op) < OP_CMP_B || OPCODE(op) > OP_CMP_W)
        return 0;
    left = LEFT(op);
    left_operand = OPERATION_AT(left);
    right = RIGHT(op);
    right_operand = OPERATION_AT(right);
    if (IS_VARIABLE(left_operand)) {
        LOOP_COUNTER = LEFT(left_operand);
        number = right;
    } else if (IS_VARIABLE(right_operand)) {
        LOOP_COUNTER = LEFT(right_operand);
        number = left;
    } else
        return 0;
    LOOP_VARIABLES = (struct LoopVariable near *) TABLE_EXTEND(&LOOP_DATA, LOOP_VARIABLE_COUNT * sizeof(struct LoopVariable));
    for (count = LOOP_VARIABLE_COUNT, loop_variable = LOOP_VARIABLES; count > 0; count--, loop_variable++)
        LOOP_VARIABLE(loop_variable, state) = LOOPV_UNCHANGED;
/* it is changed, and nothing more is known of it */
#define CHANGE(variable) \
    LOOP_VARIABLE(LOOP_VARIABLES + VARIABLE(variable, number), state) = LOOPV_CHANGED
    for (entry = (struct LoopBlock near *) BLOCK_INFO(head, loop_blocks); entry; entry = (struct LoopBlock near *) LOOP_BLOCK(entry, next)) {
        block_count = BLOCK(LOOP_BLOCK(entry, block), count);
        for (op = OPERATION_AT(BLOCK(LOOP_BLOCK(entry, block), first)); block_count > 0; op++, block_count--) {
            if (OP_FLAGS(op) & COPF_DEAD)
                continue;
            if (OP_FLAGS(op) & COPF_ASSIGN) {
                register OPERATION operand = OPERATION_AT(LEFT(op));

                if (HAS_VARIABLE(operand))
                    CHANGE(LEFT(operand));
            } else if (HAS_VARIABLE(op)) {
                if (OP_FLAGS(op) & COPF_WRITTEN)
                    CHANGE(LEFT(op));
            } else if (IS_MEMORY(op) && OP_FLAGS(op) & COPF_WRITTEN)
                effects |= EFFECT_STORE;        /* nobody sets EFFECT_CALL */
        }
    }
    for (variable = (struct Variable near *) 2; (unsigned) variable < VARIABLES.used; variable++)
        if (effects & EFFECT_CALL && VARIABLE(variable, flags) & VARF_IN_MEMORY ||
            effects & EFFECT_STORE && VARIABLE(variable, flags) & VARF_ADDRESS_TAKEN ||
            effects & EFFECT_STORE && VARIABLE(variable, storage) <= SC_STATIC ||
            VARIABLE(variable, flags) & VARF_VOLATILE)
            CHANGE(variable);
    if (IS_INVARIANT(number)) {
        LOOP_LIMIT = number;
        LIMIT_IS_KNOWN = IS_CONSTANT(OPERATION_AT(number)) ? 1 : 0;
    } else
        return 0;
    LIMIT_IS_LEFT = number == left ? 1 : 0;
    if (number == right && (BLOCK(head, jump) == JUMP_JLE || BLOCK(head, jump) == JUMP_JBE))
        IS_INCLUSIVE = 1;
    else if (number == left && (BLOCK(head, jump) == JUMP_JGE || BLOCK(head, jump) == JUMP_JAE))
        IS_INCLUSIVE = 1;
    else {
        IS_INCLUSIVE = 0;
        if (number == right && BLOCK(head, jump) != JUMP_JL && BLOCK(head, jump) != JUMP_JB)
            return 0;
        if (number == left && BLOCK(head, jump) != JUMP_JG && BLOCK(head, jump) != JUMP_JA)
            return 0;
    }
    return 1;
}

/* of a loop that cannot be compacted: takes away the jump to the test in front of the loop, when the first test is true anyhow. It was
   to compare two constants, but as LIMIT_VALUE is always 0 that only works for loops that begin with 0: with for (i = 5; i < 10; i++)
   the jump stays. It does no harm, as FIND_START has found already that the loop runs. */
static void far pascal DROP_FIRST_TEST(BLOCK_PLACE entry, BLOCK_PLACE head)
{
    int is_true;

    if (LIMIT_IS_KNOWN) {
        if (!START_IS_KNOWN)
            return;
        if (NEXT_CODE(entry) != BLOCK(head, target))
            return;
        switch (BLOCK(head, jump)) {
        case JUMP_JG: is_true = LIMIT_VALUE <= START_VALUE; break;
        case JUMP_JA: is_true = (unsigned long) LIMIT_VALUE <= (unsigned long) START_VALUE; break;
        case JUMP_JL: is_true = LIMIT_VALUE >= START_VALUE; break;
        case JUMP_JB: is_true = (unsigned long) LIMIT_VALUE >= (unsigned long) START_VALUE; break;
        case JUMP_JGE: is_true = LIMIT_VALUE < START_VALUE; break;
        case JUMP_JAE: is_true = (unsigned long) LIMIT_VALUE < (unsigned long) START_VALUE; break;
        case JUMP_JLE: is_true = LIMIT_VALUE > START_VALUE; break;
        case JUMP_JBE: is_true = (unsigned long) LIMIT_VALUE > (unsigned long) START_VALUE; break;
        default: return;
        }
        if (is_true) {
            BLOCK(entry, jump) = JUMP_NONE;
            BLOCK(entry, target) = 0;
        }
    }
}

/* -Ol for one loop */
static void far pascal COMPACT_LOOP(register BLOCK_PLACE head)
{
    LIMIT_IS_KNOWN = START_IS_KNOWN = 0;
    if (FIND_LIMIT(head) && FIND_START((BLOCK_PLACE) BLOCK_INFO(head, loop_entry)))
        if (IS_FILL((BLOCK_PLACE) BLOCK(head, target), head))
            MAKE_STRING_FILL(head);
        else
            DROP_FIRST_TEST((BLOCK_PLACE) BLOCK_INFO(head, loop_entry), head);
    LOOP_DATA.free = 0;
    LOOP_DATA.used = 0;
}

static void near pascal INTERSECT(byte far *to, byte far *first, byte far *second)
{
    register unsigned count;

    for (count = BLOCK_SET_BYTES; count; count--)
        *to++ = *first++ & *second++;
}

static int near pascal SETS_DIFFER(byte far *first, byte far *second, unsigned count)
{
    while (count--)
        if (*first++ != *second++)
            return 1;
    return 0;
}

/* 1 when that changes it */
static int near pascal REPLACE_SET(byte far *to, byte far *from)
{
    if (SETS_DIFFER(from, to, BLOCK_SET_BYTES)) {
        RTL_MEMMOVE(to, from, BLOCK_SET_BYTES);
        return 1;
    }
    return 0;
}

/* the number of the first block of code from there on, -1 at the end of the function */
static int near pascal NUMBER_OF_BLOCK(unsigned place)
{
    register BLOCK_PLACE block = (BLOCK_PLACE) place;

    SKIP_TO_CODE(block);
    if (block)
        return BLOCK_NUMBER(block);
    return -1;
}

/* adds a block to a loop, and all that lead to it, up to the head, which is in the set from the start */
static void near pascal ADD_TO_LOOP(BLOCK_PLACE block)
{
    unsigned number = BLOCK_NUMBER(block);
    register struct FlowEdge near *edge;

    if (IS_IN_LOOP(LOOP_SET_PLACE, number))
        return;
    LOOP_BYTE(LOOP_SET_PLACE + BYTE_OF(number)) |= BIT_OF(number);
    ADDED_BLOCKS++;
    for (edge = (struct FlowEdge near *) BLOCK_INFO(block, edges); edge; edge = (struct FlowEdge near *) EDGE(edge, next))
        ADD_TO_LOOP((BLOCK_PLACE) EDGE(edge, block));
}

/* looks at one edge: when 'head' dominates 'block' it closes a loop. Two edges to the same head make one loop.
   The first entry in the edges of the head is taken for one from inside the loop, too; it is the one from the last block (only
   read: when that is a jump from outside the loop, the loop gets too many blocks). */
static void near pascal FIND_LOOP(BLOCK_PLACE block, register BLOCK_PLACE head)
{
    unsigned row, from, number;

    SKIP_TO_CODE(head);
    if (!head)
        return;
    from = BLOCK_NUMBER(block);
    number = BLOCK_NUMBER(head);
    row = ROW(from);
    if (!(*DOMINATOR_SET(row + BYTE_OF(number)) & BIT_OF(number)))
        return;
    ADDED_BLOCKS = 0;
    if (!(BLOCK(head, flags) & BLOCKF_LOOP_HEAD)) {
        BLOCK(head, flags) |= BLOCKF_LOOP_HEAD;
        BLOCK_INFO(head, loop_blocks) = TABLE_EXTEND(&LOOP_SET, BLOCK_SET_BYTES);
        RTL_MEMSET(MK_FP(LOOP_SET.segment, BLOCK_INFO(head, loop_blocks)), 0, BLOCK_SET_BYTES);
        LOOP_BYTE((byte near *) BLOCK_INFO(head, loop_blocks) + BYTE_OF(number)) = BIT_OF(number);
        ADDED_BLOCKS++;
    }
    LOOP_SET_PLACE = BLOCK_INFO(head, loop_blocks);
    ADD_TO_LOOP(block);
    ADD_TO_LOOP((BLOCK_PLACE) EDGE(BLOCK_INFO(head, edges), block));
    BLOCK_INFO(head, loop_size) += ADDED_BLOCKS;
}

/* notes that the code can go from 'block' to 'target' */
static void near pascal ADD_EDGE(BLOCK_PLACE target, BLOCK_PLACE block, unsigned flags)
{
    register BLOCK_PLACE to = target;
    register struct FlowEdge near *edge;

    SKIP_TO_CODE(to);
    if (!block)
        return;
    for (edge = (struct FlowEdge near *) BLOCK_INFO(to, edges); edge; edge = (struct FlowEdge near *) EDGE(edge, next))
        if (EDGE(edge, block) == (unsigned) block) {
            EDGE(edge, flags) |= flags;
            EDGE(edge, count)++;
            return;
        }
    edge = (struct FlowEdge near *) TABLE_EXTEND(&FLOW_EDGES, sizeof(struct FlowEdge));
    EDGE(edge, block) = (unsigned) block;
    EDGE(edge, flags) = flags;
    EDGE(edge, count) = 1;
    EDGE(edge, next) = BLOCK_INFO(to, edges);
    BLOCK_INFO(to, edges) = (unsigned) edge;
}

/* the flow graph */
static void near pascal MAKE_EDGES(void)
{
    register BLOCK_PLACE block;
    struct SwitchCase far *label;

    for (ALL_BLOCKS(block))
        BLOCK_INFO(block, edges) = 0;
    TABLE_SET_USED(&FLOW_EDGES, 2);
    for (ALL_BLOCKS(block))
        if (IS_CODE(block)) {
            if (BLOCK(block, jump) || BLOCK(block, kind) == BLOCK_SWITCH)
                ADD_EDGE((BLOCK_PLACE) BLOCK(block, target), block, EDGE_JUMP);
            if (BLOCK(block, kind) == BLOCK_SWITCH) {
                for (label = BLOCK_EXTRA(block, data); label; label = label->next)
                    ADD_EDGE((BLOCK_PLACE) label->target, block, EDGE_CASE);
                if (!(BLOCK(block, flags) & BLOCKF_JUMP_TABLE))
                    ADD_EDGE((BLOCK_PLACE) BLOCK(block, next), block, EDGE_NEXT);
            } else if (BLOCK(block, jump) != JUMP_JMP)
                ADD_EDGE((BLOCK_PLACE) BLOCK(block, next), block, EDGE_NEXT);
        }
}

void far pascal FIND_LOOPS(void)
{
    register BLOCK_PLACE block;
    int changed;
    struct SwitchCase far *label;
    unsigned size;
    byte near *first;
    unsigned row, target_row;
    int number;
    unsigned place;
    struct Variable near *variable;
    byte set[MAX_BLOCK_BYTES], no_set[MAX_BLOCK_BYTES];

    if (GLOBAL_SUBEXPRESSIONS == 0 && COMPACT_LOOPS == 0 && INDUCTION_VARIABLES == 0)
        return;
    MAKE_EDGES();
    FLOW_BLOCK_COUNT = 0;
    for (ALL_BLOCKS(block)) {
        BLOCK(block, flags) &= ~BLOCKF_LOOP_HEAD;
        if (IS_CODE(block)) {
            BLOCK_NUMBER(block) = FLOW_BLOCK_COUNT++;
            BLOCK_INFO(block, loop_size) = 0;
        }
    }
    LOOP_VARIABLE_COUNT = 0;
    for (variable = (struct Variable near *) 2; (unsigned) variable < VARIABLES.used; variable++)
        VARIABLE(variable, number) = LOOP_VARIABLE_COUNT++;
    if (!FLOW_BLOCK_COUNT)
        return;
    BLOCK_SET_BYTES = FLOW_BLOCK_COUNT + 8 - 1 >> 3;
    if ((long) BLOCK_SET_BYTES * FLOW_BLOCK_COUNT >= 0x10000L)
        return;
    RTL_MEMSET(no_set, 0, BLOCK_SET_BYTES);
    TABLE_SET_USED(&NUMBERED_BLOCKS, FLOW_BLOCK_COUNT * 2);
    place = 0;
    for (ALL_BLOCKS(block))
        if (IS_CODE(block)) {
            *(unsigned far *) MK_FP(NUMBERED_BLOCKS.segment, place) = (unsigned) block;
            place += 2;
        }
    size = BLOCK_SET_BYTES * FLOW_BLOCK_COUNT;
    TABLE_SET_USED(&DOMINATORS, size);
    first = 0;
    RTL_MEMSET(DOMINATOR_SET(first), 0, BLOCK_SET_BYTES);
    *DOMINATOR_SET(first) = 1;
    RTL_MEMSET(DOMINATOR_SET(BLOCK_SET_BYTES), 0xFF, size - BLOCK_SET_BYTES);
/* the block with this number is dominated only by itself and by what dominates the one in work, too */
#define NARROW_DOMINATORS() \
    target_row = ROW(number); \
    INTERSECT(set, DOMINATOR_SET(row), DOMINATOR_SET(target_row)); \
    set[BYTE_OF(number)] |= BIT_OF(number); \
    changed |= REPLACE_SET(DOMINATOR_SET(target_row), set)
    do {
        changed = 0;
        for (ALL_BLOCKS(block))
            if (IS_CODE(block)) {
                row = ROW(BLOCK_NUMBER(block));
                if (BLOCK(block, jump) || BLOCK(block, kind) == BLOCK_SWITCH) {
                    number = NUMBER_OF_BLOCK(BLOCK(block, target));
                    if (number != -1) {
                        NARROW_DOMINATORS();
                    }
                    if (BLOCK(block, jump) == JUMP_JMP) {
                        register BLOCK_PLACE next = (BLOCK_PLACE) BLOCK(block, next);

                        SKIP_TO_CODE(next);
                        if (next && !BLOCK_INFO(next, edges)) {
                            unsigned next_number = NUMBER_OF_BLOCK((unsigned) next);

                            target_row = ROW(next_number);
                            changed |= REPLACE_SET(DOMINATOR_SET(target_row), no_set);
                        }
                    }
                }
                if (BLOCK(block, kind) == BLOCK_SWITCH) {
                    for (label = BLOCK_EXTRA(block, data); label; label = label->next) {
                        number = NUMBER_OF_BLOCK(label->target);
                        if (number != -1) {
                            NARROW_DOMINATORS();
                        }
                    }
                    if (!(BLOCK(block, flags) & BLOCKF_JUMP_TABLE)) {
                        number = NUMBER_OF_BLOCK(BLOCK(block, next));
                        if (number != -1) {
                            NARROW_DOMINATORS();
                        }
                    }
                } else if (BLOCK(block, jump) != JUMP_JMP) {
                    number = NUMBER_OF_BLOCK(BLOCK(block, next));
                    if (number != -1) {
                        NARROW_DOMINATORS();
                    }
                }
            }
    } while (changed);
    TABLE_SET_USED(&LOOP_SET, 2);
    for (ALL_BLOCKS(block))
        if (IS_CODE(block)) {
            if (BLOCK(block, jump) || BLOCK(block, kind) == BLOCK_SWITCH)
                FIND_LOOP(block, (BLOCK_PLACE) BLOCK(block, target));
            if (BLOCK(block, kind) == BLOCK_SWITCH) {
                for (label = BLOCK_EXTRA(block, data); label; label = label->next)
                    FIND_LOOP(block, (BLOCK_PLACE) label->target);
                if (!(BLOCK(block, flags) & BLOCKF_JUMP_TABLE))
                    FIND_LOOP(block, (BLOCK_PLACE) BLOCK(block, next));
            } else if (BLOCK(block, jump) != JUMP_JMP)
                FIND_LOOP(block, (BLOCK_PLACE) BLOCK(block, next));
        }
    TABLE_SET_USED(&LOOP_BLOCKS, 2);
    for (ALL_BLOCKS(block))
        if (BLOCK(block, flags) & BLOCKF_LOOP_HEAD) {
            BLOCK_PLACE previous;
            struct LoopBlock near *loop_block;
            unsigned loop, i, bits, mask, loop_number;
            struct FlowEdge near *edge;
            unsigned entry;

            loop = BLOCK_INFO(block, loop_blocks);
            for (edge = (struct FlowEdge near *) BLOCK_INFO(block, edges); edge; edge = (struct FlowEdge near *) EDGE(edge, next)) {
                loop_number = BLOCK_NUMBER(EDGE(edge, block));
                if (IS_IN_LOOP(loop, loop_number))
                    EDGE(edge, flags) |= EDGE_BACK;
            }
            for (previous = (BLOCK_PLACE) CODE_FUNCTION.first_block; previous; previous = (BLOCK_PLACE) BLOCK(previous, next)) {
                loop_number = BLOCK_NUMBER(NEXT_CODE(previous));
                if (loop_number == 0xFFFF)
                    continue;
                if (IS_IN_LOOP(loop, loop_number)) {
                    if (BLOCK(previous, next) != (unsigned) block)
                        BLOCK_INFO(block, loop_entry) = (unsigned) previous;
                    else {
                        entry = NEW_BLOCK();
                        BLOCK(entry, jump) = JUMP_NONE;
                        BLOCK(entry, kind) = BLOCK_CODE;
                        BLOCK(entry, next) = (unsigned) block;
                        BLOCK(entry, previous) = BLOCK(block, previous);
                        BLOCK(BLOCK(block, previous), next) = entry;
                        BLOCK(block, previous) = entry;
                        ADD_EDGE(block, (BLOCK_PLACE) entry, EDGE_NEXT);
                        BLOCK_NUMBER(entry) = 0xFFFF;
                        /* jumps from outside the loop to the head were to go to the new block. But it asks for the first block of the loop
                           and not for the one that jumps, so they stay (only read) */
                        {
                            register BLOCK_PLACE other;

                            for (ALL_BLOCKS(other))
                                if (BLOCK_NUMBER(other) != 0xFFFF && BLOCK(other, target) == (unsigned) block &&
                                    !IS_IN_LOOP(loop, loop_number))
                                    BLOCK(other, target) = entry;
                        }
                        BLOCK_INFO(block, loop_entry) = entry;
                        break;
                    }
                    break;
                }
            }
            loop_block = (struct LoopBlock near *) (BLOCK_INFO(block, loop_blocks) =
                TABLE_EXTEND(&LOOP_BLOCKS, BLOCK_INFO(block, loop_size) * sizeof(struct LoopBlock)));
#define ADD_LOOP_BLOCK(added) \
            LOOP_BLOCK(loop_block, block) = (unsigned) (added); \
            LOOP_BLOCK(loop_block, next) = (unsigned) (loop_block + 1); \
            loop_block++
            ADD_LOOP_BLOCK(block);
            loop_number = BLOCK_NUMBER(block);
            for (i = 0; i < FLOW_BLOCK_COUNT; i++) {
                if (!(i & 7)) {
                    mask = 1;
                    bits = LOOP_BYTE(loop);
                    loop++;
                    if (!bits) {
                        i += 7;
                        continue;
                    }
                }
                if (bits & mask && i != loop_number) {
                    previous = (BLOCK_PLACE) *(unsigned far *) MK_FP(NUMBERED_BLOCKS.segment, i * 2);
                    ADD_LOOP_BLOCK(previous);
                }
                mask <<= 1;
            }
            LOOP_BLOCK(loop_block - 1, next) = 0;
            if (COMPACT_LOOPS)
                COMPACT_LOOP(block);
        }
    DOMINATORS.used = 0;
    DOMINATORS.free = 0;
    LOOP_SET.used = 0;
    LOOP_SET.free = 0;
    NUMBERED_BLOCKS.used = 0;
    NUMBERED_BLOCKS.free = 0;
}
