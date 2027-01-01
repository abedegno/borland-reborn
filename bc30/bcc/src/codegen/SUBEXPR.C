/* in BCC: 66 at 0000 */
/* SUBEXPR.C: values that are there already are not computed again.

   The pass runs on the operations of a function before they get registers. It has four parts; the first two exclude each other:

   - common subexpressions in a block (-Oc, LOCAL_SUBEXPRESSIONS: ELIMINATE_IN_BLOCKS) or in the whole function (-Og,
     GLOBAL_SUBEXPRESSIONS: ELIMINATE_IN_FUNCTION):
         x = a * b + 1;                  t = a * b;  x = t + 1;
         y = a * b + 2;                  y = t + 2;
   - copies (-Op, PROPAGATE_COPIES, only with -Og): after x = 5 or x = y, x is read as 5 or as y, as long as neither changes; a comparison
     of two constants that comes out of this becomes a jump or nothing:
         x = 5;  if (x == 5) f(x);       x = 5;  f(5);
   - what does not change in a loop (-Om, MOVE_INVARIANTS, only with -Og) is computed in a new block before it:
         while (i < a * b) i++;          t = a * b;  while (i < t) i++;

   An expression is found by a hash of its operation and its operands. In a block the operations are taken in order, and every one that
   was there before is replaced when no variable in it has changed since (Variable.w1E and Expression.stamp are times of the same clock).
   For the whole function every expression gets a number, which is its bit in sets of expressions. Each block has the sets of what it
   makes, what it leaves alone and what is known at its start and end. Known at the start is what is known at the end of all the blocks
   that lead to it.

   The pass relies on the tree of operations as the code generator made it (an operand is the number of an earlier operation), on the
   COPF_... flags for operands that are part of another instruction, and for loops on the flow graph: BLOCK_INFO (loop_blocks,
   loop_entry, edges) and BLOCKF_LOOP_HEAD. Afterwards TARGET_VARIABLES has for every operation the new variable that its value is also
   stored into, or 0. OP_REGISTERS, which has no registers yet, says what an operation is replaced by. */
#define SUBEXPR_C
#include "CODE.H"
#include "OPTIONS.H"
#include "SYMCLASS.H"
#include "OPTIMIZE.H"

/* counted up whenever a variable gets a value and whenever an expression is noted */
static unsigned STAMP = 0;
static byte BITS[8] = { 1, 2, 4, 8, 16, 32, 64, 128 };
/* the type of a new variable for a value, by its size (OPS_...) - 1 */
int VARIABLE_KINDS_BY_SIZE[6] = { TK_UCHAR, TK_UINT, TK_ULONG, TK_FLOAT, TK_DOUBLE, TK_LDOUBLE };

#define HASH_HEADS      123
#define MAX_EXPRESSIONS (0xFFFF / sizeof(struct Expression))
#define MAX_SET         (MAX_EXPRESSIONS / 8)

static int AFTER_FLOW;                          /* 1 from REPLACE_EXPRESSIONS on; only written */
static unsigned WANTED_VARIABLE;                /* READS_WANTED_VARIABLE looks for it */
static int WHOLE_FUNCTION;                      /* 1: expressions are numbered for the whole function, 0: for one block */
static unsigned EXPRESSION_HEADS[HASH_HEADS];   /* the first expression with each hash */
static unsigned REPEATED_COUNT;                 /* expressions that are there more than once; they have the first numbers */
static unsigned EXPRESSION_COUNT;               /* all of them */
static unsigned FIRST_REPEATED, LAST_REPEATED;  /* a list through Expression.next_in_order */
static unsigned STAMP_THEN;                     /* when the expression was noted that is compared now */
static int SAME_VALUE;                          /* 0: a variable in it has changed since STAMP_THEN */
static int NOT_USABLE;                          /* 1: something in the expression must be done every time */
static unsigned SET_BYTES;                      /* the size of a set of expressions */
static unsigned BLOCK_COUNT;                    /* blocks that have sets */
static byte MEMORY_READERS[MAX_SET];            /* expressions that read through a pointer */
static byte EXPOSED_READERS[MAX_SET];           /* that read a local variable with flag 10h */
static byte VARIABLE_READERS[MAX_SET];          /* that read another variable */
static byte CHANGED_BY_CALL[MAX_SET];           /* the three together */
static unsigned VISITED;                        /* operations that READS_WANTED_VARIABLE saw; never read */
static byte MOVED_EXPRESSIONS[MAX_SET];         /* what went before the loop */
static BLOCK_PLACE NEW_HEAD;                    /* the new block before the loop */
static BLOCK_PLACE WORK_BLOCK;                  /* the block in work */

#define OPF_LEFT_OP     0x10000L
#define OPF_RIGHT_OP    0x20000L
#define OPF_NOT_SHARED  0x40000L
#define FLAGS_OF(op)    (OPERATIONS[OPCODE(op)].flags)
#define REPLACED_BY(op) OP_REGISTER(op)
typedef unsigned near *TARGET_PLACE;
#define TARGET_OF(place)        (*(unsigned far *) MK_FP(TARGET_VARIABLES.segment, place))
#define TARGET_PLACE_AT(number) ((TARGET_PLACE) ((number) * 2))
#define EXPRESSION(expression, field)   FIELD(EXPRESSIONS, Expression, expression, field)
typedef struct Expression near *EXPRESSION_PLACE;
#define NUMBER_OF(op)   ((unsigned) (op) >> 1)
#define IS_MEMORY(op)   (OPCODE(op) >= OP_MEM_B && OPCODE(op) <= OP_MEM_HIGH)
#define IS_CONSTANT(op) (OPCODE(op) == OP_CONST_W || OPCODE(op) == OP_CONST_B)
#define IS_VARIABLE(op) ((FLAGS_OF(op) & (OPF_VARIABLE | OPF_CALL)) == OPF_VARIABLE)
#define LONG_VALUE(op)  ((unsigned long) LEFT(op) + ((unsigned long) RIGHT(op) << 16))
#define INT_VALUE(op)   (LEFT(op) + (RIGHT(op) << 16))
#define IS_DIVISION(op) (OPCODE(op) == OP_IDIV_W || OPCODE(op) == OP_IDIV_B || OPCODE(op) == OP_IMOD_W || OPCODE(op) == OP_IMOD_B)
#define TAKES_FIRST_HALF(op, before_op) \
    (OP_FLAGS(op) & COPF_PAIR_SECOND && IS_DIVISION(op) && !(OP_FLAGS(before_op) & COPF_USED))
#define SET_KIND_FOR(kind, op) \
    if (FLAGS_OF(op) & OPF_FPU) \
        kind = VARIABLE_KINDS_BY_SIZE[REAL_SIZE(op)]; \
    else \
        kind = VARIABLE_KINDS_BY_SIZE[OPERATIONS[OPCODE(op)].result_size - 1]

static unsigned near pascal REAL_SIZE(OPERATION op);

/* the variable and the part of it that op reads; notes when it has changed or is volatile */
static unsigned long near pascal VARIABLE_KEY(register OPERATION op)
{
    unsigned variable;
    unsigned long key;

    if (VARIABLE(LEFT(op), w1E) >= STAMP_THEN)
        SAME_VALUE = 0;
    if (VARIABLE(LEFT(op), flags) & 0x80)
        NOT_USABLE = 1;
    variable = LEFT(op);
    key = (unsigned long) RIGHT(op) << 16;
    return key | variable;
}

/* a number that is equal for operands with the same value */
static unsigned long near pascal OPERAND_KEY(unsigned number)
{
    register OPERATION op;
    unsigned long flags;

    if (!number)
        return 0;
    op = OPERATION_AT(number);
    if (REPLACED_BY(op)) {
        number = REPLACED_BY(op);
        op = OPERATION_AT(number);
    }
    flags = FLAGS_OF(op);
    if (OP_FLAGS(op) & (COPF_ASSIGN | COPF_WRITTEN) || flags & OPF_NOT_SHARED) {
        NOT_USABLE = 1;
        return 0;
    }
    if (OP_FLAGS(op) & COPF_PAIR_SECOND && !(OP_FLAGS(op - 1) & COPF_USED) && OP_FLAGS(op - 1) & (COPF_ASSIGN | COPF_WRITTEN)) {
        NOT_USABLE = 1;
        return 0;
    }
    if (flags & OPF_VARIABLE)
        return VARIABLE_KEY(op);
    if (flags & OPF_NO_OPERANDS)
        return LONG_VALUE(op);
    return number;
}

/* the list of EXPRESSION_HEADS that op belongs to */
static unsigned long near pascal HASH_EXPRESSION(register OPERATION op)
{
    unsigned long hash = OPCODE(op);
    unsigned long flags = FLAGS_OF(op);

    if (flags & OPF_NOT_SHARED) {
        NOT_USABLE = 1;
        return 0;
    }
    if (flags & (OPF_LEFT_OP | OPF_RIGHT_OP)) {
        if (LEFT(op))
            hash *= flags & OPF_LEFT_OP ? OPERAND_KEY(LEFT(op)) : LEFT(op);
        if (RIGHT(op))
            hash *= flags & OPF_RIGHT_OP ? OPERAND_KEY(RIGHT(op)) : RIGHT(op);
        if (OP_FLAGS(op) & COPF_PAIR_SECOND && !(OP_FLAGS(op - 1) & COPF_USED) && OP_FLAGS(op - 1) & (COPF_ASSIGN | COPF_WRITTEN)) {
            NOT_USABLE = 1;
            return 0;
        }
    } else {
        unsigned number = NUMBER_OF(op);

        hash *= OPERAND_KEY(number);
    }
    return hash % HASH_HEADS;
}

#define HAS_ADDRESS_CONSTANT(before) (OPCODE(before) == OP_CONST_W && OP_FLAGS(before) & COPF_DEAD)
#define COMPARE_OPERANDS(operand, other_operand) \
    if (!operand || !other_operand) { \
        if (operand || other_operand) \
            return 0; \
    } else if (OPCODE(OPERATION_AT(operand)) != OPCODE(OPERATION_AT(other_operand)) || OPERAND_KEY(operand) != OPERAND_KEY(other_operand)) \
        return 0

/* 1: op has the value of the expression (in a block: it still has it) */
static int near pascal IS_SAME_EXPRESSION(OPERATION op, EXPRESSION_PLACE expression)
{
    OPERATION other = OPERATION_AT(EXPRESSION(expression, operation));
    unsigned long flags = FLAGS_OF(op), other_flags = FLAGS_OF(other);

    if (OPCODE(op) != OPCODE(other) || (OP_FLAGS(op) & (COPF_ASSIGN | COPF_PAIR_FIRST | COPF_PAIR_SECOND)) !=
                                   (OP_FLAGS(other) & (COPF_ASSIGN | COPF_PAIR_FIRST | COPF_PAIR_SECOND)))
        return 0;
    if (IS_MEMORY(op)) {
        OPERATION before = op - 1, other_before = other - 1;
        int value, other_value;

        if (HAS_ADDRESS_CONSTANT(before))
            value = INT_VALUE(before);
        else
            value = 0;
        if (HAS_ADDRESS_CONSTANT(other_before))
            other_value = INT_VALUE(other_before);
        else
            other_value = 0;
        if (value != other_value)
            return 0;
    }
    STAMP_THEN = EXPRESSION(expression, stamp);
    SAME_VALUE = 1;
    if (flags != other_flags)
        return 0;
    if (flags & (OPF_LEFT_OP | OPF_RIGHT_OP)) {
        unsigned operand, other_operand;

        operand = LEFT(op);
        other_operand = LEFT(other);
        COMPARE_OPERANDS(operand, other_operand);
        operand = RIGHT(op);
        other_operand = RIGHT(other);
        COMPARE_OPERANDS(operand, other_operand);
    } else if (flags & OPF_VARIABLE) {
        if (VARIABLE_KEY(op) != VARIABLE_KEY(other))
            return 0;
    }
    return WHOLE_FUNCTION ? 1 : SAME_VALUE;
}

/* EXPR_READS_...: which stores can change the value */
static unsigned near pascal WHAT_IT_READS(unsigned number)
{
    register unsigned reads = 0;
    register OPERATION op;
    int opcode;

    if (number) {
        op = OPERATION_AT(number);
        opcode = OPCODE(op);
        if (OPERATIONS[opcode].flags & OPF_VARIABLE) {
            unsigned storage = VARIABLE(LEFT(op), storage);

            if ((storage == SC_AUTO || storage == SC_PARAM) && VARIABLE(LEFT(op), flags) & 0x10)
                return EXPR_READS_EXPOSED;
            if (storage <= SC_PARAM)
                return EXPR_READS_VARIABLE;
            return 0;
        } else {
            unsigned long flags;

            if (opcode >= OP_MEM_B && opcode <= OP_MEM_HIGH)
                reads = EXPR_READS_MEMORY;
            else
                reads = 0;
            flags = OPERATIONS[opcode].flags;
            if (flags & OPF_LEFT_OP)
                reads |= WHAT_IT_READS(LEFT(op));
            if (flags & OPF_RIGHT_OP)
                reads |= WHAT_IT_READS(RIGHT(op));
        }
    }
    return reads;
}

/* 1: something in the tree must not be computed only once */
static int near pascal CANNOT_BE_SHARED(unsigned number)
{
    register OPERATION op;
    unsigned long flags;

    while (number) {
        op = OPERATION_AT(number);
        flags = FLAGS_OF(op);
        if (flags & OPF_NOT_SHARED)
            return 1;
        if (flags & OPF_RIGHT_OP && CANNOT_BE_SHARED(RIGHT(op)))
            return 1;
        if (!(flags & OPF_LEFT_OP))
            break;
        number = LEFT(op);
    }
    return 0;
}

/* variable << constant and near pointer + constant: an address in an instruction does them for nothing */
static int near pascal IS_PART_OF_ADDRESS(unsigned number)
{
    register OPERATION op = OPERATION_AT(number);
    register OPERATION left;

    switch (OPCODE(op)) {
    case OP_SHL_W:
        left = OPERATION_AT(LEFT(op));
        op = OPERATION_AT(RIGHT(op));
        return IS_VARIABLE(left) && IS_CONSTANT(op);
    case OP_ADD_W:
        left = OPERATION_AT(LEFT(op));
        op = OPERATION_AT(RIGHT(op));
        return IS_VARIABLE(left) && VARIABLE(LEFT(left), kind) == TK_NEAR_PTR && IS_CONSTANT(op);
    }
    return 0;
}

/* the first operation with the same value, or 0; then the expression is noted */
static unsigned near pascal FIND_EXPRESSION(unsigned number)
{
    register EXPRESSION_PLACE expression, before;
    OPERATION op;
    unsigned long hash;
    unsigned end;

    if (CANNOT_BE_SHARED(number) || IS_PART_OF_ADDRESS(number))
        return 0;
    op = OPERATION_AT(number);
    NOT_USABLE = 0;
    hash = HASH_EXPRESSION(op);
    if (NOT_USABLE)
        return 0;
    before = (EXPRESSION_PLACE) EXPRESSION_HEADS[(unsigned) hash];
    if (before) {
        expression = before;
        before = 0;
        while (expression) {
            if (IS_SAME_EXPRESSION(op, expression)) {
                if (WHOLE_FUNCTION) {
                    if (!(EXPRESSION(expression, flags) & EXPR_REPEATED) && REPEATED_COUNT < MAX_EXPRESSIONS) {
                        if (LAST_REPEATED)
                            EXPRESSION(LAST_REPEATED, next_in_order) = (unsigned) expression;
                        else
                            FIRST_REPEATED = (unsigned) expression;
                        LAST_REPEATED = (unsigned) expression;
                        EXPRESSION(expression, number) = REPEATED_COUNT;
                        REPEATED_COUNT++;
                        if (OPCODE(OPERATION_AT(EXPRESSION(expression, operation))) == OP_MEM_HIGH)
                            REPEATED_COUNT++;
                        EXPRESSION(expression, flags) |= EXPR_REPEATED;
                        TARGET_OF(TARGET_PLACE_AT(EXPRESSION(expression, operation))) = EXPRESSION(expression, number) + 1;
                    }
                    TARGET_OF(TARGET_PLACE_AT(number)) = EXPRESSION(expression, number) + 1;
                }
                return EXPRESSION(expression, operation);
            }
            before = expression;
            expression = (EXPRESSION_PLACE) EXPRESSION(expression, next);
        }
    }
    if (WHOLE_FUNCTION && EXPRESSION_COUNT >= MAX_EXPRESSIONS)
        return 0;
    expression = (EXPRESSION_PLACE) EXPRESSIONS.used;
    end = EXPRESSIONS.used + sizeof(struct Expression);
    if (end < EXPRESSIONS.used)
        return 0;
    if (end > EXPRESSIONS.size)
        TABLE_SET_USED(&EXPRESSIONS, end);
    EXPRESSIONS.used = end;
    EXPRESSION_COUNT++;
    if (OPCODE(op) == OP_MEM_HIGH)
        EXPRESSION_COUNT++;
    EXPRESSION(expression, next) = 0;
    EXPRESSION(expression, operation) = number;
    EXPRESSION(expression, stamp) = ++STAMP;
    EXPRESSION(expression, flags) = WHAT_IT_READS(number);
    if (WHOLE_FUNCTION) {
        EXPRESSION(expression, number) = 0xFFFF;
        EXPRESSION(expression, next_in_order) = 0;
    }
    if (before)
        EXPRESSION(before, next) = (unsigned) expression;
    else
        EXPRESSION_HEADS[(unsigned) hash] = (unsigned) expression;
    return 0;
}

/* something was stored through a pointer */
static void near pascal FORGET_MEMORY_READERS(void)
{
    register unsigned i;
    register EXPRESSION_PLACE expression;

    for (i = 0; i < HASH_HEADS; i++)
        for (expression = (EXPRESSION_PLACE) EXPRESSION_HEADS[i]; expression; expression = (EXPRESSION_PLACE) EXPRESSION(expression, next))
            if (EXPRESSION(expression, flags) & EXPR_READS_MEMORY)
                EXPRESSION(expression, stamp) = 0;
}

/* something was stored that may be any local variable with flag 10h */
static void near pascal FORGET_EXPOSED_READERS(void)
{
    register unsigned i;
    register EXPRESSION_PLACE expression;

    for (i = 0; i < HASH_HEADS; i++)
        for (expression = (EXPRESSION_PLACE) EXPRESSION_HEADS[i]; expression; expression = (EXPRESSION_PLACE) EXPRESSION(expression, next))
            if (EXPRESSION(expression, flags) & EXPR_READS_EXPOSED)
                EXPRESSION(expression, stamp) = 0;
}

/* with -Oa a pointer changes only variables of its own kind */
static void near pascal FORGET_EXPOSED_READERS_OF_KIND(int kind)
{
    unsigned i;
    register EXPRESSION_PLACE expression;
    register OPERATION op;

    for (i = 0; i < HASH_HEADS; i++)
        for (expression = (EXPRESSION_PLACE) EXPRESSION_HEADS[i]; expression; expression = (EXPRESSION_PLACE) EXPRESSION(expression, next))
            if (EXPRESSION(expression, flags) & EXPR_READS_EXPOSED) {
                int own_kind, opcode;

                op = OPERATION_AT(EXPRESSION(expression, operation));
                opcode = OPCODE(op);
                if (OPERATIONS[opcode].flags & OPF_FPU)
                    own_kind = VARIABLE_KINDS_BY_SIZE[REAL_SIZE(op)];
                else
                    own_kind = VARIABLE_KINDS_BY_SIZE[OPERATIONS[opcode].result_size - 1];
                if ((unsigned) (kind + 1) / 2 * 2 == own_kind)
                    EXPRESSION(expression, stamp) = 0;
            }
}

/* the first pointer or array variable in an address, or 0 */
static unsigned near pascal POINTER_IN_ADDRESS(unsigned number)
{
    register OPERATION op;
    unsigned pointer;

    if (!number)
        return 0;
    else {
        int opcode;

        op = OPERATION_AT(number);
        opcode = OPCODE(op);
        if (OPERATIONS[opcode].flags & OPF_VARIABLE) {
            int kind = VARIABLE(LEFT(op), kind);

            if (kind >= TK_NEAR_PTR && kind <= TK_ARRAY)
                return LEFT(op);
            return 0;
        }
        if (!(OPERATIONS[opcode].flags & (OPF_LEFT_OP | OPF_RIGHT_OP)))
            return 0;
        if ((pointer = POINTER_IN_ADDRESS(LEFT(op))) != 0)
            return pointer;
        if ((pointer = POINTER_IN_ADDRESS(RIGHT(op))) != 0)
            return pointer;
    }
    return 0;
}

/* in a block: forgets what the assignment changes */
static void near pascal NOTE_STORE(unsigned number)
{
    register OPERATION op = OPERATION_AT(number);
    register OPERATION left = OPERATION_AT(LEFT(op));
    unsigned pointer;

    if (OPCODE(left) == OP_MEM_LOW)
        left--;
    if (FLAGS_OF(left) & OPF_VARIABLE) {
        STAMP++;
        VARIABLE(LEFT(left), w1E) = STAMP;
        if (!ASSUME_NO_ALIASES)
            FORGET_MEMORY_READERS();
        return;
    }
    pointer = POINTER_IN_ADDRESS(LEFT(op));
    if (REPLACED_BY(left)) {
        TARGET_OF(TARGET_PLACE_AT(REPLACED_BY(left)))--;
        REPLACED_BY(left) = 0;
    }
    if (pointer) {
        STAMP++;
        VARIABLE(pointer, w1E) = STAMP;
        FORGET_MEMORY_READERS();
        if (ASSUME_NO_ALIASES)
            FORGET_EXPOSED_READERS_OF_KIND(KIND_OF_TYPE(TARGET_TYPE(VARIABLE(pointer, type))));
        else
            FORGET_EXPOSED_READERS();
    } else {
        FORGET_MEMORY_READERS();
        if (ASSUME_NO_ALIASES) {
            int kind;

            SET_KIND_FOR(kind, op);
            FORGET_EXPOSED_READERS_OF_KIND(kind);
        } else
            FORGET_EXPOSED_READERS();
    }
}

/* the operation and its operands make no code any more */
static void near pascal DROP_TREE(unsigned number)
{
    if (number) {
        register OPERATION op;
        unsigned long flags;
        int alone;

        op = OPERATION_AT(number);
        flags = FLAGS_OF(op);
        if (OPCODE(op) == OP_MEM_HIGH && OP_FLAGS(op) & COPF_USED && OPCODE(op + 1) == OP_MEM_LOW && !(OP_FLAGS(op + 1) & COPF_DEAD))
            alone = 0;
        else if (OPCODE(op) == OP_MEM_LOW && OP_FLAGS(op) & COPF_USED && OPCODE(op - 1) == OP_MEM_HIGH)
            alone = 0;
        else
            alone = 1;
        if (flags & OPF_LEFT_OP && !(OP_FLAGS(op) & COPF_COPIED) && alone) {
            DROP_TREE(LEFT(op));
            if (LEFT(op))
                OP_FLAGS(OPERATION_AT(LEFT(op))) &= ~COPF_COPIED;
        }
        if (flags & OPF_RIGHT_OP && !(OP_FLAGS(op) & COPF_COPIED) && alone) {
            DROP_TREE(RIGHT(op));
            if (RIGHT(op))
                OP_FLAGS(OPERATION_AT(RIGHT(op))) &= ~COPF_COPIED;
        }
        if (OP_FLAGS(op) & COPF_PAIR_SECOND && IS_DIVISION(op)) {
            if (!(OP_FLAGS(OPERATION_AT(number - 1)) & COPF_USED))
                DROP_TREE(number - 1);
        }
        OP_FLAGS(op) &= ~COPF_USED;
        OP_FLAGS(op) |= COPF_DEAD;
        TARGET_OF(TARGET_PLACE_AT(number)) = 0;
    }
}

/* nothing in the tree is replaced any more */
static void near pascal FORGET_REPLACEMENTS(unsigned number)
{
    register OPERATION op;
    unsigned long flags;

    if (!number)
        return;
    op = OPERATION_AT(number);
    REPLACED_BY(op) = 0;
    flags = FLAGS_OF(op);
    if (flags & OPF_LEFT_OP && !(OP_FLAGS(op) & COPF_COPIED))
        FORGET_REPLACEMENTS(LEFT(op));
    if (flags & OPF_RIGHT_OP && !(OP_FLAGS(op) & COPF_COPIED))
        FORGET_REPLACEMENTS(RIGHT(op));
    if (OP_FLAGS(op) & COPF_PAIR_SECOND && IS_DIVISION(op)) {
        if (!(OP_FLAGS(OPERATION_AT(number - 1)) & COPF_USED))
            FORGET_REPLACEMENTS(number - 1);
    }
}

/* the operation becomes a constant */
static void near pascal MAKE_IT_CONSTANT(unsigned number, OPERATION constant)
{
    OPERATION op = OPERATION_AT(number);

    OPCODE(op) = OP_OF_SIZE(OP_CONST_B, OPERATIONS[OPCODE(constant)].result_size);
    LEFT(op) = INT_VALUE(constant);
    RIGHT(op) = INT_VALUE(constant) << 16;
}

/* the operation becomes a read of the variable; a long in memory is two operations and two variables */
static void near pascal MAKE_IT_VARIABLE(unsigned number, unsigned variable)
{
    register OPERATION op = OPERATION_AT(number);
    int opcode = OPCODE(op);

    if (opcode == OP_MEM_HIGH) {
        OPERATION low = op + 1;

        OPCODE(low) = OP_OF_SIZE(OP_VAR_B, OPERATIONS[opcode].result_size);
        LEFT(low) = variable + sizeof(struct Variable);
        RIGHT(low) = 0;
    }
    if (OPERATIONS[opcode].flags & OPF_FPU)
        OPCODE(op) = OP_VAR_B + REAL_SIZE(op);
    else
        OPCODE(op) = OP_OF_SIZE(OP_VAR_B, OPERATIONS[opcode].result_size);
    LEFT(op) = variable;
    RIGHT(op) = 0;
}

/* the largest size (OPS_... - 1) in an expression of floating point */
static unsigned near pascal REAL_SIZE(OPERATION op)
{
    unsigned opcode;
    unsigned long flags;
    int size;
    int operand_size;

    if (!op)
        return 0;
    opcode = OPCODE(op);
    flags = OPERATIONS[opcode].flags;
    size = OPERATIONS[opcode].result_size - 1;
    if (flags & OPF_LEFT_OP) {
        operand_size = REAL_SIZE(OPERATION_AT(LEFT(op)));
        if (operand_size > size)
            size = operand_size;
    }
    if (flags & OPF_RIGHT_OP) {
        operand_size = REAL_SIZE(OPERATION_AT(RIGHT(op)));
        if (operand_size > size)
            size = operand_size;
    }
    return size;
}

/* a new variable that can take the value of op */
static unsigned near pascal NEW_VARIABLE_FOR(register OPERATION op)
{
    unsigned opcode = OPCODE(op);

    if (OPERATIONS[opcode].flags & OPF_FPU)
        return FIND_OR_ADD_VARIABLE(0, VARIABLE_KINDS_BY_SIZE[REAL_SIZE(op)], 0);
    return FIND_OR_ADD_VARIABLE(0, VARIABLE_KINDS_BY_SIZE[OPERATIONS[opcode].result_size - 1], 0);
}

/* the operands of a replaced operation don't need the variables of their own expressions */
static void near pascal DROP_LOCAL_USES(unsigned number)
{
    register OPERATION op;
    unsigned long flags;

    if (!number)
        return;
    op = OPERATION_AT(number);
    if (REPLACED_BY(op)) {
        TARGET_OF(TARGET_PLACE_AT(REPLACED_BY(op)))--;
        REPLACED_BY(op) = 0;
    }
    flags = FLAGS_OF(op);
    if (flags & OPF_LEFT_OP)
        DROP_LOCAL_USES(LEFT(op));
    if (flags & OPF_RIGHT_OP)
        DROP_LOCAL_USES(RIGHT(op));
}

#define FORGET_ALL_EXPRESSIONS() \
    EXPRESSIONS.used = 2; \
    RTL_MEMSET(EXPRESSION_HEADS, 0, sizeof(EXPRESSION_HEADS))

/* common subexpressions, each block for itself. First TARGET_VARIABLES counts the uses of an expression, then it has its variable */
static void far pascal ELIMINATE_IN_BLOCKS(void)
{
    unsigned before, variable;

    WHOLE_FUNCTION = 0;
    for (WORK_BLOCK = (BLOCK_PLACE) CODE_FUNCTION.first_block; WORK_BLOCK; WORK_BLOCK = (BLOCK_PLACE) BLOCK(WORK_BLOCK, next))
        if (BLOCK(WORK_BLOCK, kind) == BLOCK_CODE || BLOCK(WORK_BLOCK, kind) == BLOCK_SWITCH) {
            unsigned long flags;
            int opcode;
            unsigned number, count, first;
            register OPERATION op;
            register OPERATION before_op;
            register TARGET_PLACE target;

            number = BLOCK(WORK_BLOCK, first);
            count = BLOCK(WORK_BLOCK, count);
            op = OPERATION_AT(number);
            EXPRESSIONS.free = 0;
            FORGET_ALL_EXPRESSIONS();
            before = number - 1;
            before_op = OPERATION_AT(number - 1);
            for (; count; count--, before++, before_op++, number++, op++) {
                REPLACED_BY(op) = 0;
                opcode = OPCODE(op);
                flags = OPERATIONS[opcode].flags;
                if (opcode >= OP_CALL_NEAR_PTR && opcode <= OP_CALL_FAR) {
                    FORGET_ALL_EXPRESSIONS();
                    continue;
                }
                if (!(flags & (OPF_LEFT_OP | OPF_RIGHT_OP)))
                    continue;
                if (OP_FLAGS(op) & COPF_DEAD)
                    continue;
                if (OP_FLAGS(op) & COPF_ASSIGN) {
                    NOTE_STORE(number);
                    REPLACED_BY(OPERATION_AT(LEFT(op))) = 0;
                    TARGET_OF(TARGET_PLACE_AT(LEFT(op))) = 0;
                    continue;
                }
                if (OP_FLAGS(op) & COPF_PAIR_SECOND && !TAKES_FIRST_HALF(op, before_op))
                    continue;
                if (OP_FLAGS(op) & COPF_PAIR_FIRST)
                    continue;
                if (opcode == OP_MEM_LOW)
                    continue;
                if (!(first = FIND_EXPRESSION(number)))
                    continue;
                flags = OPERATIONS[opcode].flags;
                if (flags & OPF_LEFT_OP)
                    DROP_LOCAL_USES(LEFT(op));
                if (flags & OPF_RIGHT_OP)
                    DROP_LOCAL_USES(RIGHT(op));
                if (TAKES_FIRST_HALF(op, before_op))
                    DROP_LOCAL_USES(before);
                REPLACED_BY(op) = first;
                TARGET_OF(TARGET_PLACE_AT(first))++;
            }
            number = BLOCK(WORK_BLOCK, first);
            count = BLOCK(WORK_BLOCK, count);
            op = OPERATION_AT(number);
            target = TARGET_PLACE_AT(number);
            for (; count; count--, number++, op++, target++) {
                opcode = OPCODE(op);
                if (TARGET_OF(target)) {
                    if (opcode == OP_LEA || opcode == OP_VAR_ADDRESS || opcode == OP_VAR_SEGMENT)
                        TARGET_OF(target) = 0;
                    else if (opcode == OP_MEM_HIGH) {
                        TARGET_OF(target) = NEW_VARIABLE_FOR(op);
                        target++;
                        TARGET_OF(target) = NEW_VARIABLE_FOR(op);
                        count--;
                        number++;
                        op++;
                    } else
                        TARGET_OF(target) = NEW_VARIABLE_FOR(op);
                } else if (REPLACED_BY(op)) {
                    variable = TARGET_OF(TARGET_PLACE_AT(REPLACED_BY(op)));
                    if (variable) {
                        flags = OPERATIONS[opcode].flags;
                        if (flags & OPF_LEFT_OP)
                            DROP_TREE(LEFT(op));
                        if (flags & OPF_RIGHT_OP)
                            DROP_TREE(RIGHT(op));
                        if (TAKES_FIRST_HALF(op, OPERATION_AT(number - 1)))
                            DROP_TREE(number - 1);
                        OPTIMIZATIONS_DONE |= 2;
                        MAKE_IT_VARIABLE(number, variable);
                    }
                    REPLACED_BY(op) = 0;
                }
            }
        }
}

/* OP_FLAGS, only in this pass */
#define COPF_NO_COPY    0x0100          /* it must stay a variable: the instruction needs one, or writes to it */
#define COPF_COMPARED   0x0400          /* an operand of the comparison at the end of a block */
#define KEEP_OPERAND(operand) \
    if (operand) \
        OP_FLAGS(operand##_op) |= COPF_NO_COPY

/* finds all the expressions of the function, and marks the operands that must stay variables */
static void near pascal NUMBER_EXPRESSIONS(void)
{
    register BLOCK_PLACE block;

    BLOCK_COUNT = 0;
    AFTER_FLOW = 0;
    for (block = (BLOCK_PLACE) CODE_FUNCTION.first_block; block; block = (BLOCK_PLACE) BLOCK(block, next)) {
        BLOCK(block, flags) &= ~BLOCKF_LOOP_DONE;
        if (BLOCK(block, kind) == BLOCK_ASM)
            BLOCK_COUNT++;
        else if (BLOCK(block, kind) == BLOCK_CODE || BLOCK(block, kind) == BLOCK_SWITCH) {
            unsigned number, count, first;
            unsigned long flags;
            int opcode;
            register OPERATION op;

            number = BLOCK(block, first);
            op = OPERATION_AT(number);
            count = BLOCK(block, count);
            BLOCK_COUNT++;
            for (; count; count--, number++, op++) {
                opcode = OPCODE(op);
                flags = OPERATIONS[opcode].flags;
                REPLACED_BY(op) = 0;
                if (OP_FLAGS(op) & COPF_ASSIGN && !(flags & OPF_STORES_LEFT))
                    OP_FLAGS(OPERATION_AT(LEFT(op))) |= COPF_NO_COPY;
                if (opcode == OP_IDIV_W || opcode == OP_IDIV_B || opcode == OP_IMUL_W || opcode == OP_IMUL_B ||
                    opcode == OP_IMOD_W || opcode == OP_IMOD_B) {
                    unsigned right = RIGHT(op);
                    OPERATION right_op = OPERATION_AT(right);

                    KEEP_OPERAND(right);
                }
                if (OP_FLAGS(op) & COPF_PAIR_SECOND && !TAKES_FIRST_HALF(op, OPERATION_AT(number - 1)))
                    continue;
                if (OP_FLAGS(op) & (COPF_DEAD | COPF_PAIR_FIRST | COPF_WRITTEN))
                    continue;
                if (opcode >= OP_CALL_NEAR_PTR && opcode <= OP_CALL_FAR) {
                    if (opcode == OP_CALL_NEAR_PTR || opcode == OP_CALL_FAR_PTR) {
                        unsigned right = RIGHT(op);
                        OPERATION right_op = OPERATION_AT(right);
                        unsigned left = LEFT(op);
                        OPERATION left_op = OPERATION_AT(left);

                        KEEP_OPERAND(left);
                        KEEP_OPERAND(right);
                    }
                    continue;
                }
                if (opcode == OP_MEM_LOW)
                    continue;
                if (opcode >= OP_COPY_B && opcode <= OP_COPY_W_SAME) {
                    unsigned left = LEFT(op);
                    OPERATION left_op = OPERATION_AT(left);
                    unsigned right = RIGHT(op);
                    OPERATION right_op = OPERATION_AT(right);

                    KEEP_OPERAND(left);
                    KEEP_OPERAND(right);
                    continue;
                }
                if (opcode >= OP_MEM_B && opcode <= OP_MEM_HIGH || OPERATIONS[opcode].flags & OPF_FPU) {
                    unsigned right = RIGHT(op);
                    OPERATION right_op = OPERATION_AT(right);
                    unsigned left = LEFT(op);
                    OPERATION left_op = OPERATION_AT(left);

                    if (flags & OPF_LEFT_OP && left) {
                        OP_FLAGS(left_op) |= COPF_NO_COPY;
                        if (OPCODE(left_op) == OP_VAR_W_HIGH && VARIABLE(LEFT(left_op), kind) == TK_FAR_PTR)
                            OP_FLAGS(left_op + 1) |= COPF_NO_COPY;
                    }
                    if (flags & OPF_RIGHT_OP && right) {
                        OP_FLAGS(right_op) |= COPF_NO_COPY;
                        if ((OPCODE(right_op) == OP_VAR_W_HIGH || OPCODE(right_op) == OP_VAR_SEGMENT) &&
                            VARIABLE(LEFT(right_op), kind) == TK_FAR_PTR) {
                            OP_FLAGS(right_op + 1) |= COPF_NO_COPY;
                            if (opcode == OP_MEM_HIGH)
                                continue;
                        }
                    }
                }
                if (opcode == OP_SELECT || opcode == OP_NOT_W || opcode == OP_NOT_B) {
                    unsigned left = LEFT(op);
                    OPERATION left_op = OPERATION_AT(left);

                    KEEP_OPERAND(left);
                } else if (opcode >= OP_CMP_B && opcode <= OP_CMP_W) {
                    unsigned left = LEFT(op);
                    OPERATION left_op = OPERATION_AT(left);
                    unsigned right = RIGHT(op);
                    OPERATION right_op = OPERATION_AT(right);

                    if (BLOCK(block, flags) & BLOCKF_VALUES_PENDING)
                        OP_FLAGS(left_op) |= COPF_NO_COPY;
                    else {
                        OP_FLAGS(left_op) |= COPF_COMPARED;
                        OP_FLAGS(right_op) |= COPF_COMPARED;
                    }
                } else if (opcode == OP_OR_W || opcode == OP_OR_B) {
                    unsigned left = LEFT(op), right;
                    OPERATION left_op = OPERATION_AT(left), right_op;

                    if (left && OPCODE(left_op) == OP_VAR_W) {
                        right = RIGHT(op);
                        right_op = OPERATION_AT(right);
                        if (right && OPCODE(right_op) == OP_VAR_W_HIGH && LEFT(right_op) == LEFT(left_op)) {
                            OP_FLAGS(left_op) |= COPF_NO_COPY;
                            OP_FLAGS(right_op) |= COPF_NO_COPY;
                        }
                    }
                } else if (count == 1 && BLOCK(block, jump) >= JUMP_JL && BLOCK(block, jump) <= JUMP_JNP)
                    OP_FLAGS(op) |= COPF_KEPT;
                if (OP_FLAGS(op) & COPF_ASSIGN) {
                    unsigned left = LEFT(op);
                    OPERATION left_op = OPERATION_AT(left);

                    if (REPLACED_BY(left_op)) {
                        TARGET_OF(TARGET_PLACE_AT(left)) = 0;
                        REPLACED_BY(left_op) = 0;
                    }
                } else {
                    first = FIND_EXPRESSION(number);
                    if (first)
                        REPLACED_BY(op) = first;
                }
            }
        }
    }
}

/* to |= from */
static void near pascal ADD_SET(byte far *to, byte far *from)
{
    unsigned count;

    for (count = SET_BYTES; count; count--) {
        *to |= *from;
        from++;
        to++;
    }
}

/* to = set1 | set2 */
static void near pascal JOIN_SETS(byte far *to, byte far *set1, byte far *set2)
{
    unsigned count;

    for (count = SET_BYTES; count; count--) {
        *to = *set1 | *set2;
        set2++;
        set1++;
        to++;
    }
}

/* to &= ~from */
static void near pascal REMOVE_SET(byte far *to, byte far *from)
{
    unsigned count;

    for (count = SET_BYTES; count; count--) {
        *to &= ~*from;
        from++;
        to++;
    }
}

/* to = set1 & set2 */
static void near pascal COMMON_SET(byte far *to, byte far *set1, byte far *set2)
{
    unsigned count;

    for (count = SET_BYTES; count; count--) {
        *to = *set1 & *set2;
        set2++;
        set1++;
        to++;
    }
}

typedef struct GlobalExpression near *GLOBAL_PLACE;
#define GLOBAL_EXPRESSION(global, field) FIELD(GLOBAL_EXPRESSIONS, GlobalExpression, global, field)
#define FILL_GLOBAL_EXPRESSION(global, expression) \
    GLOBAL_EXPRESSION(global, operation) = EXPRESSION(expression, operation); \
    GLOBAL_EXPRESSION(global, flags) = EXPRESSION(expression, flags); \
    GLOBAL_EXPRESSION(global, uses) = 0; \
    GLOBAL_EXPRESSION(global, moves) = 0; \
    GLOBAL_EXPRESSION(global, variable) = 0

/* GLOBAL_EXPRESSIONS: first those that are there more than once, then the others; they get their numbers here */
static void near pascal LIST_EXPRESSIONS(void)
{
    register GLOBAL_PLACE global;
    register EXPRESSION_PLACE expression;
    unsigned i;
    unsigned number;

    global = 0;
    number = REPEATED_COUNT;
    TABLE_SET_USED(&GLOBAL_EXPRESSIONS, EXPRESSION_COUNT * sizeof(struct GlobalExpression));
    for (expression = (EXPRESSION_PLACE) FIRST_REPEATED; expression; expression = (EXPRESSION_PLACE) EXPRESSION(expression, next_in_order)) {
        FILL_GLOBAL_EXPRESSION(global, expression);
        if (OPCODE(OPERATION_AT(GLOBAL_EXPRESSION(global, operation))) == OP_MEM_HIGH) {
            global++;
            FILL_GLOBAL_EXPRESSION(global, expression);
        }
        global++;
    }
    for (i = 0; i < HASH_HEADS; i++)
        for (expression = (EXPRESSION_PLACE) EXPRESSION_HEADS[i]; expression; expression = (EXPRESSION_PLACE) EXPRESSION(expression, next))
            if (!(EXPRESSION(expression, flags) & EXPR_REPEATED)) {
                EXPRESSION(expression, number) = number;
                number++;
                TARGET_OF(TARGET_PLACE_AT(EXPRESSION(expression, operation))) = number;
                FILL_GLOBAL_EXPRESSION(global, expression);
                if (OPCODE(OPERATION_AT(GLOBAL_EXPRESSION(global, operation))) == OP_MEM_HIGH) {
                    global++;
                    number++;
                    FILL_GLOBAL_EXPRESSION(global, expression);
                }
                global++;
            }
}

/* the sets of expressions by what they read */
static void near pascal SORT_READERS(void)
{
    unsigned i;
    GLOBAL_PLACE global;
    int bit;
    unsigned place;

    RTL_MEMSET(MEMORY_READERS, 0, MAX_SET);
    RTL_MEMSET(EXPOSED_READERS, 0, MAX_SET);
    RTL_MEMSET(VARIABLE_READERS, 0, MAX_SET);
    for (i = 0, global = 0; i < EXPRESSION_COUNT; i++, global++) {
        bit = BITS[i & 7];
        place = i >> 3;
        if (GLOBAL_EXPRESSION(global, flags) & EXPR_READS_MEMORY)
            MEMORY_READERS[place] |= bit;
        if (GLOBAL_EXPRESSION(global, flags) & EXPR_READS_EXPOSED)
            EXPOSED_READERS[place] |= bit;
        if (GLOBAL_EXPRESSION(global, flags) & EXPR_READS_VARIABLE)
            VARIABLE_READERS[place] |= bit;
    }
    JOIN_SETS(CHANGED_BY_CALL, VARIABLE_READERS, MEMORY_READERS);
    ADD_SET(CHANGED_BY_CALL, EXPOSED_READERS);
}

/* 1: the tree reads WANTED_VARIABLE */
static int near pascal READS_WANTED_VARIABLE(unsigned number)
{
    register OPERATION op;
    unsigned long flags;

    if (!number)
        return 0;
    VISITED++;
    op = OPERATION_AT(number);
    flags = FLAGS_OF(op);
    if (flags & (OPF_LEFT_OP | OPF_RIGHT_OP))
        return READS_WANTED_VARIABLE(LEFT(op)) || READS_WANTED_VARIABLE(RIGHT(op));
    if (flags & OPF_VARIABLE)
        return LEFT(op) == WANTED_VARIABLE;
    return 0;
}

/* adds the known expressions that read the variable */
static void near pascal ADD_READERS_OF(unsigned variable, byte far *to, byte far *known)
{
    register unsigned i;
    register GLOBAL_PLACE global;

    for (i = 0, global = 0; i < EXPRESSION_COUNT; i++, global++) {
        int bit = BITS[i & 7];
        unsigned place = i >> 3;

        VISITED = 0;
        if (known[place] & bit) {
            WANTED_VARIABLE = variable;
            if (READS_WANTED_VARIABLE(GLOBAL_EXPRESSION(global, operation)))
                to[place] |= bit;
        }
    }
}

static void near pascal ADD_CHANGED_BY_STORE(unsigned number, byte far *to, byte far *known);

/* adds what a store to the operand number changes */
static void near pascal ADD_CHANGED_BY(unsigned number, byte far *to, byte far *known)
{
    register OPERATION op = OPERATION_AT(number);

    if (FLAGS_OF(op) & OPF_VARIABLE)
        ADD_READERS_OF(LEFT(op), to, known);
    else if (OP_FLAGS(op) & COPF_ASSIGN)
        ADD_CHANGED_BY_STORE(number, to, known);
    else if (ASSUME_NO_ALIASES)
        ADD_SET(to, VARIABLE_READERS);
    else
        ADD_SET(to, MEMORY_READERS);
}

/* as FORGET_EXPOSED_READERS_OF_KIND, for a set.
   known is tested with the number of an operation, not of an expression: probably a mistake (only read in the code) */
static void near pascal ADD_EXPOSED_READERS_OF_KIND(int kind, byte far *to, byte far *known)
{
    register unsigned i;
    register GLOBAL_PLACE global;

    for (i = 0, global = 0; i < EXPRESSION_COUNT; i++, global++) {
        int bit = BITS[i & 7];
        unsigned place = i >> 3;

        if (GLOBAL_EXPRESSION(global, flags) & EXPR_READS_EXPOSED) {
            if (known[GLOBAL_EXPRESSION(global, operation) >> 3] & 1 << (GLOBAL_EXPRESSION(global, operation) & 7)) {
                OPERATION op = OPERATION_AT(GLOBAL_EXPRESSION(global, operation));
                int opcode = OPCODE(op), own_kind;

                if (OPERATIONS[opcode].flags & OPF_FPU)
                    own_kind = VARIABLE_KINDS_BY_SIZE[REAL_SIZE(op)];
                else
                    own_kind = VARIABLE_KINDS_BY_SIZE[OPERATIONS[opcode].result_size - 1];
                if ((kind + 1) / 2 * 2 == own_kind)
                    to[place] |= bit;
            }
        }
    }
}

/* for an address that has an assignment in it */
static void near pascal ADD_CHANGED_BY_BOTH(unsigned number, byte far *to, byte far *known)
{
    register OPERATION op = OPERATION_AT(number);

    ADD_CHANGED_BY(LEFT(op), to, known);
    ADD_CHANGED_BY(RIGHT(op), to, known);
}

/* adds the known expressions that the assignment changes. A store to a local variable leaves out those that read through a pointer
   (NOTE_STORE doesn't). That is a mistake: with -Og, a = *p + 3; x = *q * 7; return a + (*p + 3); uses the old *p when p = &x */
static void near pascal ADD_CHANGED_BY_STORE(unsigned number, byte far *to, byte far *known)
{
    register OPERATION op = OPERATION_AT(number);
    register OPERATION left = OPERATION_AT(LEFT(op));

    if (OPCODE(left) == OP_MEM_LOW)
        left--;
    if (FLAGS_OF(left) & OPF_VARIABLE) {
        ADD_READERS_OF(LEFT(left), to, known);
        if (!ASSUME_NO_ALIASES) {
            unsigned storage = VARIABLE(LEFT(left), storage);

            if (storage <= SC_BLOCK_STATIC)
                ADD_SET(to, MEMORY_READERS);
        }
    } else {
        unsigned pointer;

        pointer = POINTER_IN_ADDRESS(LEFT(op));
        if (REPLACED_BY(left))
            REPLACED_BY(left) = 0;
        if (pointer) {
            if (IS_MEMORY(left) ? OP_FLAGS(OPERATION_AT(LEFT(left))) & COPF_ASSIGN : 0) {
                ADD_CHANGED_BY_BOTH(LEFT(left), to, known);
                return;
            }
            ADD_READERS_OF(pointer, to, known);
            ADD_SET(to, MEMORY_READERS);
            if (ASSUME_NO_ALIASES)
                ADD_EXPOSED_READERS_OF_KIND(KIND_OF_TYPE(TARGET_TYPE(VARIABLE(pointer, type))), to, known);
            else
                ADD_SET(to, EXPOSED_READERS);
        } else {
            ADD_SET(to, MEMORY_READERS);
            if (ASSUME_NO_ALIASES) {
                int kind;

                SET_KIND_FOR(kind, op);
                ADD_EXPOSED_READERS_OF_KIND(kind, to, known);
            } else
                ADD_SET(to, EXPOSED_READERS);
        }
    }
}

/* the sets of each block, at BLOCK_EXTRA(block, references); other passes use the tables for something else */
#define MADE_SETS       DOMINATORS              /* computed in the block, and not changed after that */
#define KEPT_SETS       LOOP_SET                /* not changed in the block */
#define KNOWN_BEFORE    NUMBERED_BLOCKS         /* known at its start */
#define KNOWN_AFTER     EXPRESSION_SET_1        /* known at its end */
#define COMPUTED_SETS   EXPRESSION_SET_2        /* computed somewhere in it */
#define SET_IN(table, set)      ((byte far *) MK_FP((table).segment, set))

/* the sets of every block, from its operations alone; 0: they are too large */
static int near pascal MAKE_BLOCK_SETS(void)
{
    BLOCK_PLACE block;
    unsigned i;
    unsigned long size;
    unsigned set;
    byte made[MAX_SET], kept[MAX_SET], known[MAX_SET], changed[MAX_SET], computed[MAX_SET];

    set = 0;
    SORT_READERS();
    size = (unsigned long) SET_BYTES * BLOCK_COUNT;
    if (size > 0xFFFF)
        return 0;
    else
        i = size;
    TABLE_SET_USED(&MADE_SETS, i);
    TABLE_SET_USED(&KEPT_SETS, i);
    TABLE_SET_USED(&KNOWN_BEFORE, i);
    TABLE_SET_USED(&KNOWN_AFTER, i);
    TABLE_SET_USED(&COMPUTED_SETS, i);
    for (block = (BLOCK_PLACE) CODE_FUNCTION.first_block; block; block = (BLOCK_PLACE) BLOCK(block, next))
        if (BLOCK(block, kind) == BLOCK_CODE || BLOCK(block, kind) == BLOCK_SWITCH || BLOCK(block, kind) == BLOCK_ASM) {
            BLOCK_EXTRA(block, references) = set;
            RTL_MEMSET(made, 0, MAX_SET);
            RTL_MEMSET(computed, 0, MAX_SET);
            if (BLOCK(block, kind) == BLOCK_ASM)
                RTL_MEMSET(kept, 0, MAX_SET);
            else {
                unsigned number, count;
                OPERATION op;
                TARGET_PLACE target;
                byte far *lost;

                number = BLOCK(block, first);
                count = BLOCK(block, count);
                op = OPERATION_AT(number);
                target = TARGET_PLACE_AT(number);
                RTL_MEMSET(kept, 0xFF, MAX_SET);
                RTL_MEMSET(known, 0xFF, MAX_SET);
                for (; count; count--, number++, op++, target++) {
                    int opcode = OPCODE(op);

                    if (OP_FLAGS(op) & (COPF_DEAD | COPF_FOLDED))
                        continue;
                    if (opcode >= OP_CALL_NEAR_PTR && opcode <= OP_CALL_FAR) {
                        lost = CHANGED_BY_CALL;
                        REMOVE_SET(kept, lost);
                        REMOVE_SET(made, lost);
                        REMOVE_SET(known, lost);
                    } else if (OP_FLAGS(op) & COPF_ASSIGN) {
                        RTL_MEMSET(changed, 0, MAX_SET);
                        ADD_CHANGED_BY_STORE(number, lost = changed, known);
                        REMOVE_SET(kept, lost);
                        REMOVE_SET(made, lost);
                        REMOVE_SET(known, lost);
                    } else {
                        unsigned place;
                        int bit;

                        if (!TARGET_OF(target))
                            continue;
                        i = TARGET_OF(target) - 1;
                        place = i >> 3;
                        bit = BITS[i & 7];
                        computed[place] |= bit;
                        made[place] |= bit;
                        known[place] |= bit;
                        if (opcode == OP_MEM_HIGH) {
                            i++;
                            place = i >> 3;
                            bit = BITS[i & 7];
                            computed[place] |= bit;
                            made[place] |= bit;
                            known[place] |= bit;
                        }
                    }
                }
            }
            RTL_MEMMOVE(SET_IN(MADE_SETS, set), made, SET_BYTES);
            RTL_MEMMOVE(SET_IN(KEPT_SETS, set), kept, SET_BYTES);
            RTL_MEMMOVE(SET_IN(KNOWN_AFTER, set), made, SET_BYTES);
            RTL_MEMMOVE(SET_IN(COMPUTED_SETS, set), computed, SET_BYTES);
            set += SET_BYTES;
        }
    return 1;
}

/* compares two sets */
static int near pascal ARE_DIFFERENT(byte far *set1, byte far *set2, unsigned count)
{
    while (count--)
        if (*set1++ != *set2++)
            return 1;
    return 0;
}

/* 1: the set was different before */
static int near pascal CHANGE_SET(byte far *to, byte far *from)
{
    if (ARE_DIFFERENT(from, to, SET_BYTES)) {
        RTL_MEMMOVE(to, from, SET_BYTES);
        return 1;
    }
    return 0;
}

#define GO_ON_AT(block_after) \
    after = BLOCK_EXTRA(block_after, references); \
    COMMON_SET(new_set, SET_IN(KNOWN_AFTER, set), SET_IN(KNOWN_BEFORE, after)); \
    changed |= CHANGE_SET(SET_IN(KNOWN_BEFORE, after), new_set)
#define FIND_CODE_AFTER(block) \
    follower = (BLOCK_PLACE) BLOCK(block, next); \
    while (follower && BLOCK(follower, kind) != BLOCK_CODE && BLOCK(follower, kind) != BLOCK_SWITCH && BLOCK(follower, kind) != BLOCK_ASM) \
        follower = (BLOCK_PLACE) BLOCK(follower, next)

/* what is known at the start of each block: nothing at the first one, and elsewhere what all ways to it know. Repeated until nothing changes */
static void near pascal FIND_KNOWN_EXPRESSIONS(void)
{
    register BLOCK_PLACE block;
    int changed;
    unsigned set;
    byte new_set[MAX_SET];
    register int fill = 0;

    for (block = (BLOCK_PLACE) CODE_FUNCTION.first_block; block; block = (BLOCK_PLACE) BLOCK(block, next))
        if (BLOCK(block, kind) == BLOCK_CODE || BLOCK(block, kind) == BLOCK_SWITCH) {
            RTL_MEMSET(SET_IN(KNOWN_BEFORE, BLOCK_EXTRA(block, references)), fill, SET_BYTES);
            if (!fill)
                fill = ~fill;
        }
    do {
        changed = 0;
        for (block = (BLOCK_PLACE) CODE_FUNCTION.first_block; block; block = (BLOCK_PLACE) BLOCK(block, next))
            if (BLOCK(block, kind) == BLOCK_CODE || BLOCK(block, kind) == BLOCK_SWITCH || BLOCK(block, kind) == BLOCK_ASM) {
                unsigned after;
                BLOCK_PLACE follower;

                set = BLOCK_EXTRA(block, references);
                COMMON_SET(new_set, SET_IN(KNOWN_BEFORE, set), SET_IN(KEPT_SETS, set));
                ADD_SET(new_set, SET_IN(MADE_SETS, set));
                changed |= CHANGE_SET(SET_IN(KNOWN_AFTER, set), new_set);
                if (BLOCK(block, jump) != JUMP_NONE || BLOCK(block, kind) == BLOCK_SWITCH) {
                    GO_ON_AT(BLOCK(block, target));
                }
                if (BLOCK(block, kind) == BLOCK_SWITCH) {
                    struct SwitchCase far *entry;

                    for (entry = (struct SwitchCase far *) BLOCK_EXTRA(block, data); entry; entry = entry->next) {
                        GO_ON_AT(entry->target);
                    }
                    if (!(BLOCK(block, flags) & BLOCKF_JUMP_TABLE)) {
                        FIND_CODE_AFTER(block);
                        if (follower) {
                            GO_ON_AT(follower);
                        }
                    }
                } else if (BLOCK(block, jump) != JUMP_JMP) {
                    FIND_CODE_AFTER(block);
                    if (follower) {
                        GO_ON_AT(follower);
                    }
                }
            }
    } while (changed);
    MADE_SETS.free = 0;
    MADE_SETS.used = 0;
    KEPT_SETS.free = 0;
    KEPT_SETS.used = 0;
    KNOWN_AFTER.free = 0;
    KNOWN_AFTER.used = 0;
}

/* as DROP_LOCAL_USES, for the whole function */
static void near pascal DROP_GLOBAL_USES(unsigned number)
{
    register OPERATION op;
    unsigned long flags;

    if (!number)
        return;
    op = OPERATION_AT(number);
    if (REPLACED_BY(op)) {
        GLOBAL_EXPRESSION((GLOBAL_PLACE) 0 + REPLACED_BY(op) - 1, uses)--;
        REPLACED_BY(op) = 0;
    }
    flags = FLAGS_OF(op);
    if (flags & OPF_LEFT_OP)
        DROP_GLOBAL_USES(LEFT(op));
    if (flags & OPF_RIGHT_OP)
        DROP_GLOBAL_USES(RIGHT(op));
    if (TAKES_FIRST_HALF(op, OPERATION_AT(number - 1)))
        DROP_GLOBAL_USES(number - 1);
}

/* as OPERAND_KEY, for places that were assigned to */
static unsigned long near pascal COPY_OPERAND_KEY(unsigned number)
{
    register OPERATION op;
    unsigned long flags;

    if (!number)
        return 0;
    op = OPERATION_AT(number);
    if (REPLACED_BY(op)) {
        number = REPLACED_BY(op);
        op = OPERATION_AT(number);
    }
    flags = FLAGS_OF(op);
    if (OP_FLAGS(op) & COPF_ASSIGN || flags & OPF_NOT_SHARED) {
        NOT_USABLE = 1;
        return 0;
    }
    if (flags & OPF_VARIABLE)
        return VARIABLE_KEY(op);
    if (flags & OPF_NO_OPERANDS)
        return LONG_VALUE(op);
    return 1;
}

/* as HASH_EXPRESSION */
static unsigned long near pascal HASH_COPY(register OPERATION op)
{
    unsigned long hash = OPCODE(op);
    unsigned long flags = FLAGS_OF(op);

    if (flags & OPF_NOT_SHARED) {
        NOT_USABLE = 1;
        return 0;
    }
    if (flags & (OPF_LEFT_OP | OPF_RIGHT_OP)) {
        if (LEFT(op))
            hash *= flags & OPF_LEFT_OP ? COPY_OPERAND_KEY(LEFT(op)) : 1;
        if (RIGHT(op))
            hash *= flags & OPF_RIGHT_OP ? COPY_OPERAND_KEY(RIGHT(op)) : 1;
    }
    return hash % HASH_HEADS;
}

/* 1: both read the same place, or have the same value */
static int near pascal IS_SAME_PLACE(register OPERATION op, OPERATION other)
{
    if (!op) {
        if (other)
            return 0;
        return 1;
    }
    if (!other)
        return 0;
    if (!(OPCODE(op) == OP_VAR_W_HIGH && OPCODE(other) == OP_VAR_W) && !(OPCODE(op) == OP_VAR_W && OPCODE(other) == OP_VAR_W_HIGH) &&
        OPCODE(op) != OPCODE(other))
        return 0;
    if (OPCODE(op) == OP_MEM_LOW) {
        op--;
        other--;
    }
    if (FLAGS_OF(op) & OPF_CALL)
        return 0;
    if (FLAGS_OF(op) & OPF_VARIABLE) {
        struct Variable near *variable;

        if (LEFT(op) != LEFT(other) || RIGHT(op) != RIGHT(other))
            return 0;
        if (FLAGS_OF(op) & OPF_NO_OPERANDS)
            return 1;
        variable = (struct Variable near *) LEFT(op);
        if (VARIABLE(variable, w1E) > STAMP)
            return 0;
        if (VARIABLE(variable, flags) & 0x80)
            return 0;
        return 1;
    }
    if (FLAGS_OF(op) & OPF_NO_OPERANDS)
        return LONG_VALUE(op) == LONG_VALUE(other);
    {
        unsigned long flags = FLAGS_OF(op), other_flags = FLAGS_OF(other);
        int same;

        if (flags == other_flags && flags & (OPF_LEFT_OP | OPF_RIGHT_OP)) {
            same = 1;
            if (OPCODE(op) == OP_MEM_HIGH) {
                register OPERATION before = op - 1;
                OPERATION other_before = other - 1;

                if (IS_CONSTANT(before)) {
                    if (!IS_CONSTANT(other_before))
                        return 0;
                    if (LONG_VALUE(before) != LONG_VALUE(other_before))
                        return 0;
                } else if (IS_CONSTANT(other_before))
                    return 0;
            }
            if (flags & OPF_LEFT_OP)
                same = IS_SAME_PLACE(OPERATION_AT(LEFT(op)), OPERATION_AT(LEFT(other)));
            if (flags & OPF_RIGHT_OP && same)
                same = IS_SAME_PLACE(OPERATION_AT(RIGHT(op)), OPERATION_AT(RIGHT(other)));
            return same;
        }
    }
    return 1;
}

/* copy 0: what has the same value as the place, or 0; else the place has the value of copy from now on */
static unsigned near pascal FIND_COPY(unsigned number, unsigned copy)
{
    register EXPRESSION_PLACE expression, before;
    OPERATION op;
    unsigned long hash;
    unsigned end;

    if (OPCODE(OPERATION_AT(number)) == OP_MEM_LOW || OPCODE(OPERATION_AT(number)) == OP_MEM_HIGH)
        return 0;
    if (CANNOT_BE_SHARED(number))
        return 0;
    op = OPERATION_AT(number);
    NOT_USABLE = 0;
    hash = HASH_COPY(op);
    if (NOT_USABLE)
        return 0;
    before = (EXPRESSION_PLACE) EXPRESSION_HEADS[(unsigned) hash];
    if (before) {
        expression = before;
        before = 0;
        while (expression) {
            OPERATION target = OPERATION_AT(EXPRESSION(expression, operation));

            if (IS_SAME_PLACE(op, target)) {
                if (copy)
                    EXPRESSION(expression, copy) = copy;
                return EXPRESSION(expression, copy);
            }
            before = expression;
            expression = (EXPRESSION_PLACE) EXPRESSION(expression, next);
        }
    }
    if (copy) {
        expression = (EXPRESSION_PLACE) EXPRESSIONS.used;
        end = EXPRESSIONS.used + sizeof(struct Expression);
        if (end < EXPRESSIONS.used)
            return 0;
        if (end > EXPRESSIONS.size)
            TABLE_SET_USED(&EXPRESSIONS, end);
        EXPRESSIONS.used = end;
        EXPRESSION(expression, next) = 0;
        EXPRESSION(expression, operation) = number;
        EXPRESSION(expression, stamp) = ++STAMP;
        EXPRESSION(expression, flags) = WHAT_IT_READS(number);
        EXPRESSION(expression, copy) = copy;
        if (before)
            EXPRESSION(before, next) = (unsigned) expression;
        else
            EXPRESSION_HEADS[(unsigned) hash] = (unsigned) expression;
    }
    return 0;
}

/* 1: op or an operand of it reads the place */
static int near pascal READS_PLACE(OPERATION place, OPERATION op)
{
    unsigned long flags = FLAGS_OF(op);
    int found = 0;

    if (IS_SAME_PLACE(place, op))
        return 1;
    if (flags & OPF_LEFT_OP && LEFT(op))
        found = READS_PLACE(place, OPERATION_AT(LEFT(op)));
    if (found)
        return 1;
    if (flags & OPF_RIGHT_OP && RIGHT(op))
        found = READS_PLACE(place, OPERATION_AT(RIGHT(op)));
    return found;
}

/* the place changes.
   Of two neighbours in a list that both go the second stays, and with the first of a list all go: probably mistakes (only read in the code) */
static void near pascal FORGET_COPIES_OF(OPERATION place)
{
    unsigned i;
    register EXPRESSION_PLACE expression, before;

    if (!(FLAGS_OF(place) & OPF_VARIABLE) && !ASSUME_NO_ALIASES) {
        FORGET_ALL_EXPRESSIONS();
        return;
    }
    for (i = 0; i < HASH_HEADS; i++) {
        before = (EXPRESSION_PLACE) EXPRESSION_HEADS[i];
        if (before) {
            expression = before;
            before = 0;
            while (expression) {
                OPERATION target = OPERATION_AT(EXPRESSION(expression, operation));
                OPERATION copy = (OPERATION) EXPRESSION(expression, copy);

                if (READS_PLACE(place, target) || READS_PLACE(place, copy)) {
                    if (before)
                        EXPRESSION(before, next) = EXPRESSION(expression, next);
                    else
                        EXPRESSION_HEADS[i] = 0;
                }
                before = expression;
                expression = (EXPRESSION_PLACE) EXPRESSION(expression, next);
            }
        }
    }
}

#define FORGET_IF_STATIC(op) \
    if (FLAGS_OF(op) & OPF_VARIABLE) { \
        unsigned storage = VARIABLE(LEFT(op), storage); \
        \
        if (storage <= SC_BLOCK_STATIC) { \
            if (before) \
                EXPRESSION(before, next) = EXPRESSION(expression, next); \
            else \
                EXPRESSION_HEADS[i] = 0; \
        } \
    }

/* a call changes them */
static void near pascal FORGET_COPIES_OF_STATICS(void)
{
    unsigned i;
    register EXPRESSION_PLACE expression, before;

    for (i = 0; i < HASH_HEADS; i++) {
        before = (EXPRESSION_PLACE) EXPRESSION_HEADS[i];
        if (before) {
            expression = before;
            before = 0;
            while (expression) {
                OPERATION target = OPERATION_AT(EXPRESSION(expression, operation));
                OPERATION copy = (OPERATION) EXPRESSION(expression, copy);

                FORGET_IF_STATIC(target)
                FORGET_IF_STATIC(copy)
                before = expression;
                expression = (EXPRESSION_PLACE) EXPRESSION(expression, next);
            }
        }
    }
}

#define GLOBAL_AT(number)       ((GLOBAL_PLACE) 0 + (number))

#define SIGNED_VALUE(op) ((long) (int) LEFT(op) + ((long) RIGHT(op) << 16))
#define SIGNED_RESULT(operator) \
    value1 = SIGNED_VALUE(first); \
    value2 = SIGNED_VALUE(second); \
    is_right = value1 operator value2; \
    break
#define UNSIGNED_RESULT(operator) \
    unsigned1 = LONG_VALUE(first); \
    unsigned2 = LONG_VALUE(second); \
    is_right = unsigned1 operator unsigned2; \
    break

/* replaces, after the sets are known: first copies and comparisons, and every known expression gets a use; then
   the expressions with uses get variables; then the operations read them */
static void near pascal REPLACE_EXPRESSIONS(void)
{
    BLOCK_PLACE block;
    unsigned count, number;
    unsigned long flags;
    byte far *lost;
    register OPERATION op;
    TARGET_PLACE target;
    unsigned global_number, i;
    byte known[MAX_SET], changed[MAX_SET];

    AFTER_FLOW = 1;
    FORGET_ALL_EXPRESSIONS();
    for (WORK_BLOCK = (BLOCK_PLACE) CODE_FUNCTION.first_block; WORK_BLOCK; WORK_BLOCK = (BLOCK_PLACE) BLOCK(WORK_BLOCK, next)) {
        if (BLOCK(WORK_BLOCK, flags) & BLOCKF_REGS_UNKNOWN) {
            FORGET_ALL_EXPRESSIONS();
        }
        if (BLOCK(WORK_BLOCK, kind) == BLOCK_CODE || BLOCK(WORK_BLOCK, kind) == BLOCK_SWITCH) {
            RTL_MEMMOVE(known, SET_IN(KNOWN_BEFORE, BLOCK_EXTRA(WORK_BLOCK, references)), SET_BYTES);
            number = BLOCK(WORK_BLOCK, first);
            count = BLOCK(WORK_BLOCK, count);
            op = OPERATION_AT(number);
            target = TARGET_PLACE_AT(number);
            for (; count; count--, number++, op++, target++) {
                int opcode = OPCODE(op);
                OPERATION copy;

                if (OP_FLAGS(op) & COPF_DEAD)
                    continue;
                if (ASSUME_NO_ALIASES && (opcode == OP_PUSH_W || opcode == OP_PUSH_B)) {
                    register OPERATION left = OPERATION_AT(LEFT(op));

                    if (OPCODE(left) == OP_VAR_ADDRESS || OPCODE(left) == OP_VAR_SEGMENT)
                        FORGET_COPIES_OF(left);
                }
                if (opcode >= OP_CALL_NEAR_PTR && opcode <= OP_CALL_FAR) {
                    lost = CHANGED_BY_CALL;
                    REMOVE_SET(known, lost);
                    if (!ASSUME_NO_ALIASES) {
                        FORGET_ALL_EXPRESSIONS();
                    } else
                        FORGET_COPIES_OF_STATICS();
                    continue;
                }
                if ((opcode == OP_CBW || opcode == OP_ZERO_EXTEND) && OPCODE(OPERATION_AT(LEFT(op))) == OP_CONST_B) {
                    register OPERATION left = OPERATION_AT(LEFT(op));

                    OPCODE(op) = OP_CONST_W;
                    LEFT(op) = INT_VALUE(left);
                    RIGHT(op) = INT_VALUE(left) << 16;
                    REPLACED_BY(op) = 0;
                    OP_FLAGS(left) |= COPF_DEAD;
                    continue;
                }
                if (OP_FLAGS(op) & COPF_ASSIGN) {
                    register OPERATION right;

                    RTL_MEMSET(changed, 0, MAX_SET);
                    ADD_CHANGED_BY_STORE(number, lost = changed, known);
                    REMOVE_SET(known, lost);
                    if (PROPAGATE_COPIES) {
                        FORGET_COPIES_OF(OPERATION_AT(LEFT(op)));
                        if (OPERATIONS[opcode].flags & OPF_STORES_LEFT) {
                            right = OPERATION_AT(RIGHT(op));
                            if (IS_VARIABLE(right) || IS_CONSTANT(right))
                                FIND_COPY(LEFT(op), (unsigned) right);
                        }
                    }
                    continue;
                }
                if (PROPAGATE_COPIES && (FLAGS_OF(op) & (OPF_NO_OPERANDS | OPF_CALL)) != OPF_NO_OPERANDS &&
                    !(OP_FLAGS(op) & (COPF_WRITTEN | COPF_NO_COPY))) {
                    copy = (OPERATION) FIND_COPY(number, 0);
                    if (!copy)
                        goto no_copy;
                    if (IS_VARIABLE(op) && KIND_FLAGS[VARIABLE(LEFT(op), kind)] & KF_REAL)
                        goto no_copy;
                    if (OPCODE(op) == OP_VAR_W && VARIABLE(LEFT(op), kind) == TK_FAR_PTR) {
                        if (BLOCK(WORK_BLOCK, first) < number && OPCODE(op - 1) == OP_VAR_W_HIGH && LEFT(op - 1) == LEFT(op) &&
                            !FIND_COPY(number - 1, 0))
                            goto no_copy;
                    } else if (IS_CONSTANT(copy) && OP_FLAGS(op) & COPF_COMPARED && !(BLOCK(WORK_BLOCK, flags) & BLOCKF_VALUES_PENDING)) {
                        unsigned compare_number = number + 1;
                        unsigned other;
                        register int is_right;
                        register OPERATION first;
                        OPERATION second;
                        long value1, value2;
                        unsigned long unsigned1, unsigned2;

                        first = OPERATION_AT(compare_number);
                        for (; BLOCK(WORK_BLOCK, first) + BLOCK(WORK_BLOCK, count) - 1 > compare_number; compare_number++, first++)
                            if (OPCODE(first) >= OP_CMP_B && OPCODE(first) <= OP_CMP_W)
                                break;
                        if (OPERATION_AT(RIGHT(first)) != op) {
                            other = RIGHT(first);
                            is_right = 0;
                        } else {
                            other = LEFT(first);
                            is_right = 1;
                        }
                        if (!(other = FIND_COPY(other, 0)))
                            goto no_copy;
                        if (!IS_CONSTANT((OPERATION) other))
                            goto no_copy;
                        if (is_right) {
                            first = (OPERATION) other;
                            second = copy;
                        } else {
                            first = copy;
                            second = (OPERATION) other;
                        }
                        switch (BLOCK(WORK_BLOCK, jump)) {
                        case JUMP_JNE:
                            is_right = LONG_VALUE(first) != LONG_VALUE(second);
                            break;
                        case JUMP_JE:
                            is_right = LONG_VALUE(first) == LONG_VALUE(second);
                            break;
                        case JUMP_JLE:
                            SIGNED_RESULT(<=);
                        case JUMP_JBE:
                            UNSIGNED_RESULT(<=);
                        case JUMP_JL:
                            SIGNED_RESULT(<);
                        case JUMP_JB:
                            UNSIGNED_RESULT(<);
                        case JUMP_JG:
                            SIGNED_RESULT(>);
                        case JUMP_JA:
                            UNSIGNED_RESULT(>);
                        case JUMP_JGE:
                            SIGNED_RESULT(>=);
                        case JUMP_JAE:
                            UNSIGNED_RESULT(>=);
                        default:
                            continue;
                        }
                        target += compare_number - number;
                        op += compare_number - number;
                        count -= compare_number - number;
                        number = compare_number;
                        TARGET_OF(target) = 0;
                        FORGET_REPLACEMENTS(LEFT(op));
                        DROP_TREE(LEFT(op));
                        DROP_GLOBAL_USES(LEFT(op));
                        FORGET_REPLACEMENTS(RIGHT(op));
                        DROP_TREE(RIGHT(op));
                        DROP_GLOBAL_USES(RIGHT(op));
                        OP_FLAGS(op) |= COPF_DEAD;
                        REPLACED_BY(op) = 0;
                        if (is_right)
                            BLOCK(WORK_BLOCK, jump) = JUMP_JMP;
                        else
                            BLOCK(WORK_BLOCK, jump) = JUMP_NONE;
                        OPTIMIZATIONS_DONE |= 0x200;
                        continue;
                    }
                    TARGET_OF(target) = 0;
                    opcode = OPCODE(op);
                    flags = OPERATIONS[opcode].flags;
                    if (flags & OPF_LEFT_OP) {
                        DROP_TREE(LEFT(op));
                        DROP_GLOBAL_USES(LEFT(op));
                    }
                    if (flags & OPF_RIGHT_OP) {
                        DROP_TREE(RIGHT(op));
                        DROP_GLOBAL_USES(RIGHT(op));
                    }
                    if (TAKES_FIRST_HALF(op, OPERATION_AT(number - 1))) {
                        DROP_TREE(number - 1);
                        DROP_GLOBAL_USES(number - 1);
                    }
                    if (IS_VARIABLE(copy)) {
                        MAKE_IT_VARIABLE(number, LEFT(copy));
                        RIGHT(op) = RIGHT(copy);
                        OPCODE(op) = OPCODE(copy);
                    } else
                        MAKE_IT_CONSTANT(number, copy);
                    REPLACED_BY(op) = 0;
                    OPTIMIZATIONS_DONE |= 0x200;
                    continue;
                }
            no_copy:
                if (!(global_number = TARGET_OF(target)))
                    continue;
                i = global_number - 1;
                if (OPERATIONS[opcode].flags & (OPF_LEFT_OP | OPF_RIGHT_OP) && !(OP_FLAGS(op) & (COPF_FOLDED | COPF_WRITTEN)) &&
                    known[i >> 3] & BITS[i & 7]) {
                    REPLACED_BY(op) = global_number;
                    GLOBAL_EXPRESSION(GLOBAL_AT(i), uses)++;
                    flags = OPERATIONS[opcode].flags;
                    if (flags & OPF_LEFT_OP)
                        DROP_GLOBAL_USES(LEFT(op));
                    if (flags & OPF_RIGHT_OP)
                        DROP_GLOBAL_USES(RIGHT(op));
                    if (TAKES_FIRST_HALF(op, OPERATION_AT(number - 1)))
                        DROP_GLOBAL_USES(number - 1);
                    TARGET_OF(target) = 0;
                } else {
                    if (!(OP_FLAGS(op) & COPF_FOLDED))
                        known[i >> 3] |= BITS[i & 7];
                    REPLACED_BY(op) = 0;
                }
            }
        }
    }
    for (block = (BLOCK_PLACE) CODE_FUNCTION.first_block; block; block = (BLOCK_PLACE) BLOCK(block, next))
        if (BLOCK(block, kind) == BLOCK_CODE || BLOCK(block, kind) == BLOCK_SWITCH) {
            number = BLOCK(block, first);
            count = BLOCK(block, count);
            op = OPERATION_AT(number);
            target = TARGET_PLACE_AT(number);
            for (; count; count--, op++, target++) {
                int opcode;
                register GLOBAL_PLACE global;

                if (!TARGET_OF(target))
                    continue;
                opcode = OPCODE(op);
                if (opcode == OP_LEA || opcode == OP_VAR_SEGMENT || opcode == OP_VAR_ADDRESS ||
                    !(OPERATIONS[opcode].flags & (OPF_LEFT_OP | OPF_RIGHT_OP)) || OP_FLAGS(op) & COPF_FOLDED)
                    TARGET_OF(target) = 0;
                else if (opcode == OP_MEM_HIGH) {
                    i = TARGET_OF(target) - 1;
                    global = GLOBAL_AT(i);
                    if (GLOBAL_EXPRESSION(global, uses) > 0) {
                        if (!GLOBAL_EXPRESSION(global, variable))
                            GLOBAL_EXPRESSION(global, variable) = NEW_VARIABLE_FOR(op);
                        TARGET_OF(target) = GLOBAL_EXPRESSION(global, variable);
                        global++;
                        count--;
                        op++;
                        target++;
                        if (!GLOBAL_EXPRESSION(global, variable))
                            GLOBAL_EXPRESSION(global, variable) = NEW_VARIABLE_FOR(op);
                        TARGET_OF(target) = GLOBAL_EXPRESSION(global, variable);
                    } else {
                        TARGET_OF(target) = 0;
                        target++;
                        TARGET_OF(target) = 0;
                        count--;
                        op++;
                    }
                } else {
                    i = TARGET_OF(target) - 1;
                    global = GLOBAL_AT(i);
                    if (GLOBAL_EXPRESSION(global, uses) > 0 && !(OP_FLAGS(OPERATION_AT(GLOBAL_EXPRESSION(global, operation))) & COPF_FOLDED)) {
                        if (!GLOBAL_EXPRESSION(global, variable))
                            GLOBAL_EXPRESSION(global, variable) = NEW_VARIABLE_FOR(op);
                        TARGET_OF(target) = GLOBAL_EXPRESSION(global, variable);
                    } else
                        TARGET_OF(target) = 0;
                }
            }
        }
    for (WORK_BLOCK = (BLOCK_PLACE) CODE_FUNCTION.first_block; WORK_BLOCK; WORK_BLOCK = (BLOCK_PLACE) BLOCK(WORK_BLOCK, next))
        if (BLOCK(WORK_BLOCK, kind) == BLOCK_CODE || BLOCK(WORK_BLOCK, kind) == BLOCK_SWITCH) {
            number = BLOCK(WORK_BLOCK, first);
            count = BLOCK(WORK_BLOCK, count);
            op = OPERATION_AT(number);
            for (; count; count--, number++, op++)
                if (REPLACED_BY(op)) {
                    register GLOBAL_PLACE global = GLOBAL_AT(REPLACED_BY(op)) - 1;

                    if (GLOBAL_EXPRESSION(global, variable)) {
                        i = OPCODE(op);
                        flags = OPERATIONS[i].flags;
                        if (flags & OPF_LEFT_OP)
                            DROP_TREE(LEFT(op));
                        if (flags & OPF_RIGHT_OP)
                            DROP_TREE(RIGHT(op));
                        if (TAKES_FIRST_HALF(op, OPERATION_AT(number - 1)))
                            DROP_TREE(number - 1);
                        OPTIMIZATIONS_DONE |= 1;
                        MAKE_IT_VARIABLE(number, GLOBAL_EXPRESSION(global, variable));
                    }
                }
        }
    KNOWN_BEFORE.free = 0;
    KNOWN_BEFORE.used = 0;
}

/* the operands of something that moves don't move for themselves.
   For the first half of a division it calls DROP_GLOBAL_USES, not itself: probably a mistake (only read in the code) */
static void near pascal KEEP_PARTS_IN_LOOP(unsigned number)
{
    register OPERATION op;
    unsigned long flags;
    int opcode;
    unsigned i;

    if (!number)
        return;
    op = OPERATION_AT(number);
    REPLACED_BY(op) = 0;
    i = TARGET_OF(TARGET_PLACE_AT(number));
    if (i) {
        GLOBAL_PLACE global = GLOBAL_AT(i) - 1;

        GLOBAL_EXPRESSION(global, moves) = 0x8000;
    }
    opcode = OPCODE(op);
    if (opcode == OP_SEQUENCE || opcode == OP_SELECT)
        NOT_USABLE = 1;
    flags = OPERATIONS[opcode].flags;
    if (flags & OPF_LEFT_OP)
        KEEP_PARTS_IN_LOOP(LEFT(op));
    if (flags & OPF_RIGHT_OP)
        KEEP_PARTS_IN_LOOP(RIGHT(op));
    if (TAKES_FIRST_HALF(op, OPERATION_AT(number - 1)))
        DROP_GLOBAL_USES(number - 1);
}

/* a way into the loop leads to NEW_HEAD now; blocks without code may lie between */
static void near pascal LEAD_TO_NEW_HEAD(unsigned far *way, unsigned head)
{
    register BLOCK_PLACE block = (BLOCK_PLACE) *way;

    if (block == NEW_HEAD)
        return;
    if ((unsigned) block == head) {
        *way = (unsigned) NEW_HEAD;
        return;
    }
    while (block && BLOCK(block, kind) != BLOCK_CODE && BLOCK(block, kind) != BLOCK_SWITCH && BLOCK(block, kind) != BLOCK_ASM &&
           BLOCK(block, next) != head)
        block = (BLOCK_PLACE) BLOCK(block, next);
    if (block != NEW_HEAD && block && BLOCK(block, next) == head)
        BLOCK(block, next) = (unsigned) NEW_HEAD;
}

/* REPLACED_BY has the number of the copy while a tree is copied; this clears it */
static void near pascal FORGET_COPIED(unsigned number)
{
    OPERATION op;
    unsigned long flags;

    while (number) {
        op = OPERATION_AT(number);
        flags = FLAGS_OF(op);
        REPLACED_BY(op) = 0;
        if (flags & OPF_RIGHT_OP)
            FORGET_COPIED(RIGHT(op));
        if (TAKES_FIRST_HALF(op, OPERATION_AT(number - 1)))
            FORGET_COPIED(number - 1);
        if (!(flags & OPF_LEFT_OP))
            break;
        number = LEFT(op);
    }
}

/* 1: part is in the tree of number */
static int near pascal IS_PART_OF(unsigned number, unsigned part)
{
    register OPERATION op;
    unsigned long flags;
    int found;

    if (!number)
        return 0;
    if (number == part)
        return 1;
    op = OPERATION_AT(number);
    flags = FLAGS_OF(op);
    if (flags & OPF_LEFT_OP)
        found = IS_PART_OF(LEFT(op), part);
    else
        found = 0;
    if (found)
        return 1;
    if (flags & OPF_RIGHT_OP)
        return IS_PART_OF(RIGHT(op), part);
    return 0;
}

#define COPY_TARGET(from_number, copy_number) \
    from = TARGET_PLACE_AT(from_number); \
    target = TARGET_PLACE_AT(copy_number); \
    TABLE_SET_USED(&TARGET_VARIABLES, (unsigned) (target + 1)); \
    TARGET_OF(target) = TARGET_OF(from); \
    if (TARGET_OF(from)) \
        MOVED_EXPRESSIONS[(TARGET_OF(from) - 1) >> 3] |= BITS[(TARGET_OF(from) - 1) & 7]

/* copies the tree to the end of the operations, where the block NEW_HEAD is made; returns the new number */
static unsigned near pascal COPY_BEFORE_LOOP(unsigned number)
{
    register OPERATION op, copied;
    TARGET_PLACE target;
    unsigned copy;
    unsigned long flags;
    unsigned left, right, first_half;
    register TARGET_PLACE from;

    if (!number)
        return 0;
    op = OPERATION_AT(number);
    if (REPLACED_BY(op))
        return REPLACED_BY(op);
    flags = FLAGS_OF(op);
    left = LEFT(op);
    right = RIGHT(op);
    if (OPCODE(op) == OP_MEM_LOW)
        return 0;
    if (IS_MEMORY(op)) {
        copied = op - 1;
        if (flags & OPF_RIGHT_OP)
            right = COPY_BEFORE_LOOP(right);
        if (flags & OPF_LEFT_OP) {
            if (OPCODE(OPERATION_AT(RIGHT(op))) == OP_MEM_HIGH)
                left = right + 1;
            else
                left = COPY_BEFORE_LOOP(left);
        }
        if (HAS_ADDRESS_CONSTANT(copied)) {
            copy = NEW_CONSTANT_OPERATION(OP_CONST_W, LONG_VALUE(copied));
            copied = OPERATION_AT(copy);
            target = TARGET_PLACE_AT(copy);
            TARGET_OF(target) = 0;
            OP_FLAGS(copied) |= COPF_DEAD;
        }
    } else {
        if (flags & OPF_LEFT_OP)
            left = COPY_BEFORE_LOOP(left);
        if (flags & OPF_RIGHT_OP) {
            right = COPY_BEFORE_LOOP(right);
            if (!left) {
                if (!IS_PART_OF(RIGHT(op), LEFT(op) - 1)) {
                    left = COPY_BEFORE_LOOP(LEFT(op) - 1) + 1;
                    OP_FLAGS(OPERATION_AT(left - 1)) &= ~COPF_USED;
                } else
                    left = right + 1;
            }
        }
        if (TAKES_FIRST_HALF(op, OPERATION_AT(number - 1)))
            first_half = COPY_BEFORE_LOOP(number - 1);
    }
    copy = NEW_CONSTANT_OPERATION(OP_NOP, 0);
    copied = OPERATION_AT(copy);
    OPCODE(copied) = OPCODE(op);
    OP_FLAGS(copied) = OP_FLAGS(op);
    LEFT(copied) = left;
    RIGHT(copied) = right;
    if (TAKES_FIRST_HALF(op, OPERATION_AT(number - 1))) {
        OPERATION before_op = OPERATION_AT(number - 1);

        copied = OPERATION_AT(first_half);
        if (LEFT(before_op))
            LEFT(copied) = left;
        else
            LEFT(copied) = 0;
        if (RIGHT(before_op))
            RIGHT(copied) = right;
        else
            RIGHT(copied) = 0;
    }
    COPY_TARGET(number, copy);
    REPLACED_BY(op) = copy;
    if (OPCODE(op) == OP_MEM_HIGH) {
        unsigned low = NEW_CONSTANT_OPERATION(OP_NOP, 0);

        copied = OPERATION_AT(low);
        OPCODE(copied) = OPCODE(op + 1);
        OP_FLAGS(copied) = OP_FLAGS(op + 1);
        LEFT(copied) = left;
        RIGHT(copied) = right;
        /* match: without the cast the compiler makes one sum of number * 2 + 2 */
        COPY_TARGET((int) (number + 1), low);
        REPLACED_BY(op) = 0;
    }
    return copy;
}

typedef struct LoopBlock near *LOOP_BLOCK_PLACE;
typedef struct FlowEdge near *EDGE_PLACE;
#define FOR_BLOCKS_OF_LOOP(head) \
    entry = (LOOP_BLOCK_PLACE) BLOCK_INFO(head, loop_blocks); \
    blocks = BLOCK_INFO(head, loop_size)
#define CLEAR_IN_LOOP() \
    FOR_BLOCKS_OF_LOOP(head); \
    do { \
        BLOCK(LOOP_BLOCK(entry, block), flags) &= ~BLOCKF_IN_LOOP; \
        entry = (LOOP_BLOCK_PLACE) LOOP_BLOCK(entry, next); \
    } while (--blocks)

/* what the blocks of the loop compute and none of them changes is computed in a new block before it */
static void near pascal MOVE_OUT_OF_LOOP(unsigned head)
{
    unsigned found;
    GLOBAL_PLACE global;
    EDGE_PLACE next_edge;
    unsigned blocks;
    register LOOP_BLOCK_PLACE entry;
    register BLOCK_PLACE block;
    byte computed[MAX_SET], kept[MAX_SET];

    FOR_BLOCKS_OF_LOOP(head);
    RTL_MEMSET(computed, 0, SET_BYTES);
    RTL_MEMSET(kept, 0xFF, SET_BYTES);
    do {
        unsigned set = BLOCK_EXTRA(LOOP_BLOCK(entry, block), references);

        ADD_SET(computed, SET_IN(COMPUTED_SETS, set));
        COMMON_SET(kept, kept, SET_IN(KEPT_SETS, set));
        entry = (LOOP_BLOCK_PLACE) LOOP_BLOCK(entry, next);
    } while (--blocks);
    COMMON_SET(computed, computed, kept);
    found = 0;
    FOR_BLOCKS_OF_LOOP(head);
    do {
        unsigned count, number;
        TARGET_PLACE target;
        register OPERATION op;
        unsigned in_loop = LOOP_BLOCK(entry, block);

        count = BLOCK(in_loop, count);
        number = BLOCK(in_loop, first);
        op = OPERATION_AT(number);
        target = TARGET_PLACE_AT(number);
        BLOCK(in_loop, flags) |= BLOCKF_IN_LOOP;
        for (; count; count--, number++, op++, target++) {
            unsigned long flags;
            unsigned i;
            int opcode;

            REPLACED_BY(op) = 0;
            if (!TARGET_OF(target))
                continue;
            i = TARGET_OF(target) - 1;
            if (!(computed[i >> 3] & BITS[i & 7]))
                continue;
            opcode = OPCODE(op);
            flags = OPERATIONS[opcode].flags;
            NOT_USABLE = 0;
            if (!(flags & (OPF_LEFT_OP | OPF_RIGHT_OP)))
                continue;
            if (OP_FLAGS(op) & COPF_FOLDED)
                continue;
            if (flags & OPF_LEFT_OP)
                KEEP_PARTS_IN_LOOP(LEFT(op));
            if (flags & OPF_RIGHT_OP)
                KEEP_PARTS_IN_LOOP(RIGHT(op));
            if (TAKES_FIRST_HALF(op, OPERATION_AT(number - 1)))
                KEEP_PARTS_IN_LOOP(number - 1);
            if (NOT_USABLE)
                continue;
            global = GLOBAL_AT(i);
            GLOBAL_EXPRESSION(global, moves)++;
            if (OP_FLAGS(OPERATION_AT(GLOBAL_EXPRESSION(global, operation))) & COPF_FOLDED)
                GLOBAL_EXPRESSION(global, operation) = number;
            REPLACED_BY(op) = 1;
            found++;
        }
        entry = (LOOP_BLOCK_PLACE) LOOP_BLOCK(entry, next);
    } while (--blocks);
    if (!found) {
        CLEAR_IN_LOOP();
        return;
    }
    REPEATED_COUNT = EXPRESSION_COUNT;
    NEW_HEAD = (BLOCK_PLACE) NEW_BLOCK();
    block = (BLOCK_PLACE) BLOCK_INFO(head, loop_entry);
    if (BLOCK(block, kind) != BLOCK_SCOPE_ENTRY)
        while (BLOCK(block, next) &&
               !(BLOCK(BLOCK(BLOCK(block, next), kind) == BLOCK_CODE || BLOCK(BLOCK(block, next), kind) == BLOCK_SWITCH ||
                       BLOCK(BLOCK(block, next), kind) == BLOCK_ASM ? BLOCK(block, next) :
                       CODE_BLOCK_AFTER((BLOCK_PLACE) BLOCK(block, next)), flags) & BLOCKF_IN_LOOP))
            block = (BLOCK_PLACE) BLOCK(block, next);
    {
        int jump = BLOCK(block, jump) == JUMP_NONE ? JUMP_NONE : JUMP_JMP;

        BLOCK(NEW_HEAD, previous) = (unsigned) block;
        BLOCK(NEW_HEAD, next) = BLOCK(block, next);
        BLOCK(BLOCK(block, next), previous) = (unsigned) NEW_HEAD;
        BLOCK(block, next) = (unsigned) NEW_HEAD;
        if (BLOCK(block, kind) != BLOCK_SWITCH && BLOCK(block, jump) == JUMP_JMP && BLOCK(block, target) == head)
            BLOCK(block, jump) = JUMP_NONE;
        BLOCK(NEW_HEAD, jump) = jump;
        if (jump)
            BLOCK(NEW_HEAD, target) = head;
    }
    CLEAR_IN_LOOP();
    BLOCK_INFO(NEW_HEAD, weight) = BLOCK_INFO(block, weight);
    BLOCK_INFO(NEW_HEAD, edges) = 0;
    BLOCK_EXTRA(NEW_HEAD, references) = SET_BYTES * BLOCK_COUNT;
    BLOCK_COUNT++;
    for (block = (BLOCK_PLACE) CODE_FUNCTION.first_block; block; block = (BLOCK_PLACE) BLOCK(block, next))
        if (BLOCK(block, flags) & BLOCKF_LOOP_HEAD && (unsigned) block != head) {
            FOR_BLOCKS_OF_LOOP(block);
            do {
                if (LOOP_BLOCK(entry, block) == head) {
                    entry = (LOOP_BLOCK_PLACE) TABLE_EXTEND(&LOOP_BLOCKS, sizeof(struct LoopBlock));
                    LOOP_BLOCK(entry, block) = (unsigned) NEW_HEAD;
                    LOOP_BLOCK(entry, next) = BLOCK_INFO(block, loop_blocks);
                    BLOCK_INFO(block, loop_blocks) = (unsigned) entry;
                    BLOCK_INFO(block, loop_size)++;
                    break;
                }
                entry = (LOOP_BLOCK_PLACE) LOOP_BLOCK(entry, next);
            } while (--blocks);
        }
    {
        register EDGE_PLACE edge;
        EDGE_PLACE previous = 0;

        for (edge = (EDGE_PLACE) BLOCK_INFO(head, edges); edge; previous = edge, edge = next_edge) {
            next_edge = (EDGE_PLACE) EDGE(edge, next);
            block = (BLOCK_PLACE) EDGE(edge, block);
            if (!(EDGE(edge, flags) & EDGE_BACK)) {
                if (previous)
                    EDGE(previous, next) = (unsigned) next_edge;
                else
                    BLOCK_INFO(head, edges) = (unsigned) next_edge;
                EDGE(edge, next) = BLOCK_INFO(NEW_HEAD, edges);
                BLOCK_INFO(NEW_HEAD, edges) = (unsigned) edge;
                if (EDGE(edge, flags) & EDGE_JUMP)
                    LEAD_TO_NEW_HEAD(&BLOCK(block, target), head);
                if (EDGE(edge, flags) & EDGE_CASE) {
                    struct SwitchCase far *entry;

                    for (entry = (struct SwitchCase far *) BLOCK_EXTRA(block, data); entry; entry = entry->next)
                        LEAD_TO_NEW_HEAD(&entry->target, head);
                } else if (EDGE(edge, flags) & EDGE_NEXT)
                    LEAD_TO_NEW_HEAD(&BLOCK(block, next), head);
            }
        }
    }
    RTL_MEMSET(MOVED_EXPRESSIONS, 0, SET_BYTES);
    for (global = 0, blocks = EXPRESSION_COUNT; blocks; blocks--, global++) {
        register OPERATION op = OPERATION_AT(GLOBAL_EXPRESSION(global, operation));
        register OPERATION moved;

        if (GLOBAL_EXPRESSION(global, moves) > 0) {
            FORGET_COPIED(GLOBAL_EXPRESSION(global, operation));
            moved = OPERATION_AT(COPY_BEFORE_LOOP(GLOBAL_EXPRESSION(global, operation)));
            OP_FLAGS(moved) &= ~COPF_USED;
            if (OPCODE(op) == OP_MEM_HIGH)
                OP_FLAGS(moved + 1) &= ~COPF_USED;
            FORGET_COPIED(GLOBAL_EXPRESSION(global, operation));
            GLOBAL_EXPRESSION(global, uses) = 0x7FFF;
            OPTIMIZATIONS_DONE |= 8;
        } else if (REPLACED_BY(op))
            GLOBAL_EXPRESSION(global, uses) = 0x7FFF;
    }
    BLOCK(NEW_HEAD, count) = NEXT_OPERATION - BLOCK(NEW_HEAD, first);
    {
        register unsigned size = SET_BYTES * BLOCK_COUNT;

        TABLE_SET_USED(&MADE_SETS, size);
        TABLE_SET_USED(&KEPT_SETS, size);
        TABLE_SET_USED(&KNOWN_BEFORE, size);
        TABLE_SET_USED(&KNOWN_AFTER, size);
        TABLE_SET_USED(&COMPUTED_SETS, size);
    }
    {
        register unsigned set = BLOCK_EXTRA(NEW_HEAD, references);

        RTL_MEMMOVE(SET_IN(MADE_SETS, set), MOVED_EXPRESSIONS, SET_BYTES);
        RTL_MEMSET(SET_IN(KEPT_SETS, set), 0xFF, SET_BYTES);
        RTL_MEMMOVE(SET_IN(KNOWN_AFTER, set), MOVED_EXPRESSIONS, SET_BYTES);
        RTL_MEMMOVE(SET_IN(COMPUTED_SETS, set), MOVED_EXPRESSIONS, SET_BYTES);
    }
}

/* every loop, the loops in it first */
static void far pascal MOVE_OUT_OF_LOOPS(void)
{
    BLOCK_PLACE block;
    unsigned blocks;
    register LOOP_BLOCK_PLACE entry;
    register BLOCK_PLACE inner;

    for (block = (BLOCK_PLACE) CODE_FUNCTION.first_block; block; block = (BLOCK_PLACE) BLOCK(block, next))
        if (BLOCK(block, flags) & BLOCKF_LOOP_HEAD && !(BLOCK(block, flags) & BLOCKF_LOOP_DONE)) {
            blocks = BLOCK_INFO(block, loop_size);
            entry = (LOOP_BLOCK_PLACE) BLOCK_INFO(block, loop_blocks);
            BLOCK(block, flags) |= BLOCKF_LOOP_DONE;
            do {
                inner = (BLOCK_PLACE) LOOP_BLOCK(entry, block);
                if (BLOCK(inner, flags) & BLOCKF_LOOP_HEAD && !(BLOCK(inner, flags) & BLOCKF_LOOP_DONE))
                    MOVE_OUT_OF_LOOP((unsigned) inner);
                entry = (LOOP_BLOCK_PLACE) LOOP_BLOCK(entry, next);
            } while (--blocks);
            MOVE_OUT_OF_LOOP((unsigned) block);
        }
}

#define CLEAR_TARGETS() RTL_MEMSET(MK_FP(TARGET_VARIABLES.segment, 0), 0, TARGET_VARIABLES.used)

/* the parts that need the whole function */
static void far pascal ELIMINATE_IN_FUNCTION(void)
{
    WHOLE_FUNCTION = 1;
    EXPRESSION_COUNT = REPEATED_COUNT = 0;
    FIRST_REPEATED = LAST_REPEATED = 0;
    FORGET_ALL_EXPRESSIONS();
    NUMBER_EXPRESSIONS();
    if (EXPRESSION_COUNT) {
        LIST_EXPRESSIONS();
        EXPRESSIONS.free = 0;
        EXPRESSIONS.used = 2;
        SET_BYTES = (EXPRESSION_COUNT + 8 - 1) / 8;
        if (MAKE_BLOCK_SETS()) {
            if (MOVE_INVARIANTS)
                MOVE_OUT_OF_LOOPS();
            if (REPEATED_COUNT || PROPAGATE_COPIES) {
                FIND_KNOWN_EXPRESSIONS();
                REPLACE_EXPRESSIONS();
                if (!REPEATED_COUNT && EXPRESSION_COUNT)
                    goto clear;
            } else if (EXPRESSION_COUNT)
                goto clear;
        } else {
        clear:
            CLEAR_TARGETS();
        }
    }
    GLOBAL_EXPRESSIONS.free = 0;
    GLOBAL_EXPRESSIONS.used = 2;
}

/* the pass */
void far pascal ELIMINATE_SUBEXPRESSIONS(void)
{
    register unsigned size = NEXT_OPERATION * 2 + 2;
    unsigned start = 0;

    TABLE_SET_USED(&TARGET_VARIABLES, size);
    RTL_MEMSET(MK_FP(TARGET_VARIABLES.segment, start), 0, size);
    if (GLOBAL_SUBEXPRESSIONS)
        ELIMINATE_IN_FUNCTION();
    else if (LOCAL_SUBEXPRESSIONS)
        ELIMINATE_IN_BLOCKS();
}
