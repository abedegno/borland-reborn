/* in BCC: 49 at 0330 */
/* in the IDE: 130 at 0000 */
/* opts in the IDE: -K -b- */
/* FLOWBLK.C: the blocks of a function. The statements make them and put them together in chains; a chain is a list of blocks,
   known by its first. */
#include "CODE.H"
#include "RTL.H"
#include "OPTIONS.H"
#include "DIAG.H"
#include "MEMORY.H"

unsigned long far pascal HEAPAVAIL(void);

/* by operator, from EOP_EQ on */
static int OPPOSITE_COMPARISONS[] = { EOP_NE, EOP_EQ, EOP_LE, EOP_GE, EOP_LT, EOP_GT };
static int SWAPPED_COMPARISONS[] = { EOP_EQ, EOP_NE, EOP_LT, EOP_GT, EOP_LE, EOP_GE };

static unsigned near pascal JUMP_IF_TRUE(EXPR condition, unsigned target);
static unsigned near pascal JUMP_IF_FALSE(EXPR condition, unsigned target);

/* an empty block for the operations that come next */
unsigned far pascal NEW_BLOCK(void)
{
    register unsigned block;
    unsigned data, info;

    block = TABLE_NEW(&BLOCKS, BLOCK_SIZE);
    data = TABLE_NEW(&BLOCK_DATA, BLOCK_SIZE);
    info = TABLE_NEW(&BLOCK_INFOS, BLOCK_SIZE);
    RTL_MEMSET(MK_FP(BLOCK_DATA.segment, data), 0, BLOCK_SIZE);
    RTL_MEMSET(MK_FP(BLOCK_INFOS.segment, info), 0, BLOCK_SIZE);
    RTL_MEMSET(MK_FP(BLOCKS.segment, block), 0, BLOCK_SIZE);
    BLOCK(block, first) = NEXT_OPERATION;
    BLOCK_EXTRA(block, fragment) = 0xFFFF;
    return block;
}

/* an asm statement for the assembler. Its text begins with FFh, 1, the line as four letters a to p, and whether it is in the
   file where the function starts, as 0 or 1. */
unsigned far pascal NEW_ASM_BLOCK(char far *text, int unused, int file, unsigned line)
{
    register unsigned block;
    char far *record;
    unsigned length = STRING_LENGTH(text) + 1;

    block = NEW_BLOCK();
    BLOCK(block, kind) = BLOCK_ASM;
    record = HEAP_ALLOC(length + 7);
    BLOCK_EXTRA(block, data) = record;
    BLOCK(block, jump) = JUMP_NONE;
    record[0] = 0xFF;
    record[1] = 1;
    record[2] = (line >> 12 & 0xF) + 'a';
    record[3] = (line >> 8 & 0xF) + 'a';
    record[4] = (line >> 4 & 0xF) + 'a';
    record[5] = (line >> 0 & 0xF) + 'a';
    record[6] = (file == CODE_FUNCTION.file) + '0';
    RTL_MEMMOVE(record + 7, text, length);
    return block;
}

/* the start of a function */
int far pascal INIT_FUNCTION_STATE(SYMBOL function, TYPE result, struct Param far *params, byte convention, byte flags, int segment,
                                   int file, int line, unsigned long position)
{
    RTL_MEMSET(&CODE_FUNCTION, 0, sizeof CODE_FUNCTION);
    FUNCTION_NUMBER++;
    CODE_FUNCTION.symbol = function;
    CODE_FUNCTION.result = result;
    CODE_FUNCTION.params = params;
    CODE_FUNCTION.convention = convention;
    CODE_FUNCTION.flags = flags;
    CODE_FUNCTION.segment = segment;
    CODE_FUNCTION.file = file;
    CODE_FUNCTION.line = line;
    CODE_FUNCTION.position = position;
    CODE_FUNCTION.return_label = NEW_LABEL();
    NEXT_OPERATION = 1;
#ifndef IDE
    THIS_VARIABLE = 0;
#endif
    if (THIS_IN_REGISTER)
        USED_REGISTERS = 0x2100;
    else
        USED_REGISTERS = 0;
    CLAIMED_REGISTERS = 0;
    return 1;
}

int far pascal NEW_SCOPE_ENTER_BLOCK(SCOPE scope, register int outer)
{
    register unsigned block;

    block = NEW_BLOCK();
    BLOCK(block, kind) = BLOCK_SCOPE_ENTRY;
    BLOCK(block, target) = outer;
    if (BLOCK_INFO(outer, u.scope.inner))
        BLOCK_INFO(block, u.scope.sibling) = BLOCK_INFO(outer, u.scope.inner);
    BLOCK_INFO(outer, u.scope.inner) = block;
    BLOCK_EXTRA(block, data) = scope;
    BLOCK(block, first) = 0;
    if (!CODE_FUNCTION.outer_scope)
        CODE_FUNCTION.outer_scope = block;
    CURRENT_SCOPE_BLOCK = block;
    return block;
}

/* the lines of a statement: where it starts, and where the token after it is */
#define ADD_LINES() \
    if (OPTION_DEBUG || OPTION_LINE_NUMBERS || ASSEMBLY_OUTPUT) { \
        if (file) \
            NEW_OPERATION(OP_LINE, COPF_DEAD, file, line); \
        if (end_file && (end_file != file || end_line != line)) \
            NEW_OPERATION(OP_LINE, COPF_DEAD, end_file, end_line); \
    }
#define END_BLOCK(block) BLOCK(block, count) = NEXT_OPERATION - BLOCK(block, first)

/* a switch: the code of its value; SET_SWITCH_CASES comes later */
unsigned far pascal NEW_SWITCH_BLOCK(EXPR selector, register int file, int line, register int end_file, int end_line)
{
    struct Value value;

    CURRENT_BLOCK = NEW_BLOCK();
    ADD_LINES()
    if (!ERROR_COUNT)
        value = GENERATE_EXPRESSION(COUNT_NEEDED_REGISTERS(selector), 1);
    else
        value.low = value.high = 0;
    BLOCK_INFO(CURRENT_BLOCK, u.selector) = value;
    END_BLOCK(CURRENT_BLOCK);
    if (selector->kind >= TK_LONG)
        BLOCK(CURRENT_BLOCK, flags) |= BLOCKF_LONG_SWITCH;
    else if (selector->kind == TK_UCHAR || selector->kind == TK_USHORT || selector->kind == TK_UINT)
        BLOCK(CURRENT_BLOCK, flags) |= BLOCKF_UNSIGNED_SWITCH;
    BLOCK(CURRENT_BLOCK, kind) = BLOCK_SWITCH;
    return CURRENT_BLOCK;
}

#define EMPTY_TABLE(table, first) (table).free = 0, (table).used = (first)

/* the end of a function: turns its blocks into machine code */
void far pascal FINISH_FUNCTION_BLOCKS(int unused, int file, int line)
{
#ifndef IDE
    long left;                          /* as a signed number */
#endif

    APPEND_BLOCK_CHAIN(0, CODE_FUNCTION.return_label, 1);
    if (!ERROR_COUNT)
        GENERATE_FUNCTION(file, line);
#ifndef IDE
    left = HEAPAVAIL();
    if (left < (long) MIN_FREE_MEMORY)
        MIN_FREE_MEMORY = left;
#endif
    EMPTY_TABLE(OP_FLAG_WORDS, 2);
    EMPTY_TABLE(LEFT_OPERANDS, 2);
    EMPTY_TABLE(OP_REGISTERS, 2);
    EMPTY_TABLE(RIGHT_OPERANDS, 2);
    EMPTY_TABLE(OPCODES, 2);
    EMPTY_TABLE(BLOCKS, 2);
    EMPTY_TABLE(BLOCK_DATA, 2);
    EMPTY_TABLE(BLOCK_INFOS, 2);
    EMPTY_TABLE(UNUSED_TABLE, 2);
    EMPTY_TABLE(TARGET_VARIABLES, 0);
}

int far pascal NEW_SCOPE_EXIT_BLOCK(register int enter_block)
{
    register unsigned block;

    block = NEW_BLOCK();
    BLOCK(block, kind) = BLOCK_SCOPE_EXIT;
    BLOCK(block, target) = enter_block;
    CURRENT_SCOPE_BLOCK = BLOCK(enter_block, target);
    return block;
}

/* gives the switch in a chain its cases, and where it goes without one */
void far pascal SET_SWITCH_CASES(register unsigned chain, unsigned default_label, void far *cases)
{
    while (BLOCK(chain, kind) != BLOCK_SWITCH)
        chain = BLOCK(chain, next);
    BLOCK(chain, target) = default_label;
    BLOCK(chain, jump) = JUMP_JMP;
    BLOCK_EXTRA(chain, data) = cases;
}

/* the code of an expression (0 for none) whose value is not used */
unsigned far pascal NEW_EXPRESSION_BLOCK(EXPR value, register int file, int line, register int end_file, int end_line)
{
    unsigned block;

    CURRENT_BLOCK = block = NEW_BLOCK();
    ADD_LINES()
    if (value && !ERROR_COUNT)
        GENERATE_EXPRESSION(COUNT_NEEDED_REGISTERS(value), 0);
    END_BLOCK(CURRENT_BLOCK);
    return block;
}

/* puts a chain behind a block, with 0 at the start of the function */
void far pascal INSERT_BLOCK_CHAIN(register unsigned after, register unsigned chain, unsigned weight)
{
    unsigned next;

    if (!chain)
        return;
    MARK_VARIABLE_ACCESS(chain);
    BLOCK_INFO(chain, weight) = weight;
    BLOCK(chain, previous) = after;
    if (!after) {
        next = CODE_FUNCTION.first_block;
        CODE_FUNCTION.first_block = chain;
    } else {
        next = BLOCK(after, next);
        BLOCK(after, next) = chain;
    }
    while (BLOCK(chain, next)) {
        chain = BLOCK(chain, next);
        BLOCK_INFO(chain, weight) = weight;
    }
    BLOCK(chain, next) = next;
    BLOCK(next, previous) = chain;
}

/* puts one block in front of another */
unsigned far pascal INSERT_BLOCK_BEFORE(register unsigned block, register unsigned inserted)
{
    BLOCK(inserted, next) = block;
    BLOCK(inserted, previous) = BLOCK(block, previous);
    BLOCK(BLOCK(block, previous), next) = inserted;
    BLOCK(block, previous) = inserted;
    return block;
}

/* a block that only jumps */
unsigned far pascal NEW_JUMP_BLOCK(unsigned target, register int file, int line, int end_file, int end_line)
{
    register unsigned block;

    block = NEW_BLOCK();
    if (OPTION_DEBUG || OPTION_LINE_NUMBERS || ASSEMBLY_OUTPUT) {
        if (file)
            NEW_OPERATION(OP_LINE, COPF_DEAD, file, line);
        if (end_file && (end_file != file || end_line != line))
            NEW_OPERATION(OP_LINE, COPF_DEAD, end_file, end_line);
        END_BLOCK(block);
    }
    BLOCK(block, jump) = JUMP_JMP;
    BLOCK(block, target) = target;
    return block;
}

/* an empty block to jump to */
unsigned far pascal NEW_LABEL(void)
{
    register unsigned block;

    block = NEW_BLOCK();
    BLOCK(block, kind) = BLOCK_LABEL;
    return block;
}

void far pascal MARK_BLOCK_1(register unsigned block)
{
    BLOCK(block, flags) |= 1;
}

/* puts the chain that a block is in at the end of the function. 'weight' says how often it runs. */
void far pascal APPEND_BLOCK_CHAIN(int unused, register int chain, register int weight)
{
    if (!chain)
        return;
    while (BLOCK(chain, previous))
        chain = BLOCK(chain, previous);
    MARK_VARIABLE_ACCESS(chain);
    BLOCK_INFO(chain, weight) = weight;
    if (CODE_FUNCTION.first_block)
        JOIN_BLOCK_CHAINS(CODE_FUNCTION.last_block, chain);
    else {
        CODE_FUNCTION.first_block = chain;
        CODE_FUNCTION.last_block = chain;
    }
    while (BLOCK(CODE_FUNCTION.last_block, next)) {
        CODE_FUNCTION.last_block = BLOCK(CODE_FUNCTION.last_block, next);
        BLOCK_INFO(CODE_FUNCTION.last_block, weight) = weight;
    }
    if (BLOCK(chain, kind) == BLOCK_SCOPE_ENTRY && !BLOCK(chain, target))
        GENERATE_STACK_CHECK();
}

/* keeps JOIN_BLOCK_CHAINS from putting a block into the one before it */
void far pascal KEEP_BLOCK_APART(register unsigned block)
{
    BLOCK(block, flags) |= BLOCKF_APART;
}

/* a return statement: its value (0 for none) and the jump to the end */
unsigned far pascal NEW_RETURN_BLOCK(EXPR value, register int file, int line, register int end_file, int end_line)
{
    unsigned block;

    CURRENT_BLOCK = block = NEW_BLOCK();
    ADD_LINES()
    if (value && !ERROR_COUNT)
        GENERATE_RETURN_VALUE(value);
    END_BLOCK(CURRENT_BLOCK);
    JOIN_BLOCK_CHAINS(block, NEW_JUMP_BLOCK(CODE_FUNCTION.return_label, 0, 0, 0, 0));
    return block;
}

#define FREE_BLOCK(block) \
    TABLE_FREE(&BLOCKS, block); \
    TABLE_FREE(&BLOCK_DATA, block); \
    TABLE_FREE(&BLOCK_INFOS, block)

/* a jump if the condition is true ('sense' 1) or false (0); 0 if nothing is left of it */
unsigned far pascal NEW_BRANCH_BLOCK(int sense, EXPR condition, unsigned target, register int file, int line, register int end_file,
                                     int end_line)
{
    unsigned block;
    register unsigned first;

    block = CURRENT_BLOCK = NEW_BLOCK();
    ADD_LINES()
    if (!ERROR_COUNT) {
        if (sense)
            first = JUMP_IF_TRUE(condition, target);
        else
            first = JUMP_IF_FALSE(condition, target);
        if (!first) {
            FREE_BLOCK(block);
        }
    } else
        first = 0;
    return first;
}

/* ends CURRENT_BLOCK with a jump to TARGET for the case that CONDITION is true; the first block that was made */
static unsigned near pascal JUMP_IF_TRUE(EXPR condition, register unsigned target)
{
    unsigned second, skip;
    register unsigned first = CURRENT_BLOCK;

    switch (condition->op) {
    case EOP_CONST:
        if (!condition->left.number) {
            END_BLOCK(first);
            BLOCK(first, jump) = JUMP_NONE;
            return first;
        }
    case EOP_ADDR:
        END_BLOCK(first);
        BLOCK(first, jump) = JUMP_JMP;
        BLOCK(first, target) = target;
        return first;
    case EOP_NOT:
        return JUMP_IF_FALSE(condition->left.expr, target);
    case EOP_ANDAND:
        skip = NEW_LABEL();
        JUMP_IF_FALSE(condition->left.expr, skip);
        second = CURRENT_BLOCK = NEW_BLOCK();
        second = JUMP_IF_TRUE(condition->right.expr, target);
        JOIN_BLOCK_CHAINS(second, skip);
        JOIN_BLOCK_CHAINS(first, second);
        return first;
    case EOP_OROR:
        JUMP_IF_TRUE(condition->left.expr, target);
        second = CURRENT_BLOCK = NEW_BLOCK();
        second = JUMP_IF_TRUE(condition->right.expr, target);
        JOIN_BLOCK_CHAINS(first, second);
        return first;
    default:
        if (condition->kind <= TK_UINT)
            condition = MAKE_NODE(EOP_NE, TYPE_OF_KIND(TK_INT), condition, MAKE_INT_CONSTANT(condition->type, 0));
        else {
            EMIT_TEST_ZERO(condition);
            END_BLOCK(CURRENT_BLOCK);
            BLOCK(CURRENT_BLOCK, jump) = JUMP_JNE;
            BLOCK(CURRENT_BLOCK, target) = target;
            return first;
        }
    case EOP_EQ:
    case EOP_NE:
    case EOP_GT:
    case EOP_LT:
    case EOP_GE:
    case EOP_LE:
        EMIT_COMPARE(condition, target);
        return first;
    }
}

/* the same for the case that it is false */
static unsigned near pascal JUMP_IF_FALSE(EXPR condition, register unsigned target)
{
    unsigned second, skip;
    register unsigned first = CURRENT_BLOCK;

    switch (condition->op) {
    case EOP_CONST:
        if (!condition->left.number) {
            END_BLOCK(first);
            BLOCK(first, jump) = JUMP_JMP;
            BLOCK(first, target) = target;
            return first;
        } else {
            END_BLOCK(first);
            BLOCK(first, jump) = JUMP_NONE;
            return first;
        }
    case EOP_ADDR:
        END_BLOCK(first);
        BLOCK(first, jump) = JUMP_NONE;
        return first;
    case EOP_NOT:
        return JUMP_IF_TRUE(condition->left.expr, target);
    case EOP_OROR:
        skip = NEW_LABEL();
        JUMP_IF_TRUE(condition->left.expr, skip);
        second = CURRENT_BLOCK = NEW_BLOCK();
        second = JUMP_IF_FALSE(condition->right.expr, target);
        JOIN_BLOCK_CHAINS(second, skip);
        JOIN_BLOCK_CHAINS(first, second);
        return first;
    case EOP_ANDAND:
        JUMP_IF_FALSE(condition->left.expr, target);
        second = CURRENT_BLOCK = NEW_BLOCK();
        second = JUMP_IF_FALSE(condition->right.expr, target);
        JOIN_BLOCK_CHAINS(first, second);
        return first;
    default:
        if (condition->kind <= TK_UINT)
            condition = MAKE_NODE(EOP_NE, TYPE_OF_KIND(TK_INT), condition, MAKE_INT_CONSTANT(condition->type, 0));
        else {
            EMIT_TEST_ZERO(condition);
            END_BLOCK(CURRENT_BLOCK);
            BLOCK(CURRENT_BLOCK, jump) = JUMP_JE;
            BLOCK(CURRENT_BLOCK, target) = target;
            return first;
        }
    case EOP_EQ:
    case EOP_NE:
    case EOP_GT:
    case EOP_LT:
    case EOP_GE:
    case EOP_LE:
        condition->op = NEGATE_COMPARISON(condition->op);
        return JUMP_IF_TRUE(condition, target);
    }
}

static int near pascal OWN_REGISTERS(EXPR expr);

int cdecl __abs__(int number);          /* done without a call */
#define NEEDED(expr)    (*(signed char far *) &(expr)->w6)
#define MIN(a, b)       ((a) < (b) ? (a) : (b))
#define MAX(a, b)       ((a) > (b) ? (a) : (b))

/* Writes into every node of an expression how many registers its value needs, and gives the expression back. The number is that of
   the larger operand, or of both when they are in registers at the same time, in the better order. It is negative when the left
   operand needs as many as the right one or more, so that it is computed first. */
EXPR far pascal COUNT_NEEDED_REGISTERS(EXPR expr)
{
    int own, own_left, own_right, left, right;

    if (!expr || expr->kind == TK_UNDEFINED)
        return expr;
    switch (expr->op) {
    case EOP_SYMBOL:
        if (expr->flags & 0x10)
            NEEDED(expr) = 1;
    case EOP_CONST:
    case EOP_REAL_CONST:
    case EOP_REGISTER:
    case EOP_PARAM:
    case EOP_AUTO:
    case EOP_ELLIPSIS:
        return expr;
    case EOP_BITFIELD:
        expr->left.expr = COUNT_NEEDED_REGISTERS(expr->left.expr);
        NEEDED(expr) = -NEEDED(expr->left.expr);
        return expr;
    case EOP_ADDR:
        expr->left.expr = COUNT_NEEDED_REGISTERS(expr->left.expr);
        if (expr->left.expr->op == EOP_PARAM || expr->left.expr->op == EOP_AUTO)
            NEEDED(expr) = 1;
        else
            NEEDED(expr) = NEEDED(expr->left.expr);
        return expr;
    default:
        expr->left.expr = COUNT_NEEDED_REGISTERS(expr->left.expr);
        if (expr->right.expr)
            expr->right.expr = COUNT_NEEDED_REGISTERS(expr->right.expr);
        own = OWN_REGISTERS(expr);
        own_left = OWN_REGISTERS(expr->left.expr);
        left = __abs__(NEEDED(expr->left.expr));
        if (expr->op == EOP_POSTINC || expr->op == EOP_POSTDEC)
            left += own;
        if (expr->right.expr) {
            own_right = OWN_REGISTERS(expr->right.expr);
            right = __abs__(NEEDED(expr->right.expr));
        } else {
            NEEDED(expr) = -MAX(own, left);
            return expr;
        }
        NEEDED(expr) = MAX(right, MAX(left, MAX(own, MIN(right + own_left, left + own_right))));
        if (left < right)
            return expr;
        if (left == right && expr->op >= EOP_ASSIGN && expr->op <= EOP_XOR_ASSIGN)
            return expr;
        NEEDED(expr) = -NEEDED(expr);
        return expr;
    }
}

/* the registers that an operator needs for a kind of values */
extern char REGISTER_NEEDS[][TK_ENUM], OPERATOR_CLASSES[];       /* OWNREGS.C */

static int near pascal OWN_REGISTERS(EXPR expr)
{
    return REGISTER_NEEDS[OPERATOR_CLASSES[expr->op]][expr->kind - TK_CHAR];
}

/* appends the chain SECOND to the chain that FIRST is in. Blocks that run one after the other become one. */
void far pascal JOIN_BLOCK_CHAINS(register unsigned first, register unsigned second)
{
    unsigned next;

    if (!second)
        return;
    while (BLOCK(first, next))
        first = BLOCK(first, next);
    while (second)
        if (BLOCK(first, kind) == BLOCK_CODE && BLOCK(second, kind) == BLOCK_CODE && BLOCK(first, jump) == JUMP_NONE)
            if (BLOCK(second, count) == 0 && !(BLOCK(second, flags) & BLOCKF_APART)) {
                BLOCK(first, jump) = BLOCK(second, jump);
                BLOCK(first, target) = BLOCK(second, target);
                BLOCK(first, flags) |= BLOCK(second, flags);
                next = BLOCK(second, next);
                FREE_BLOCK(second);
                second = next;
            } else if (BLOCK(first, first) + BLOCK(first, count) == BLOCK(second, first) && !(BLOCK(second, flags) & BLOCKF_APART)) {
                BLOCK(first, count) += BLOCK(second, count);
                BLOCK(first, jump) = BLOCK(second, jump);
                BLOCK(first, target) = BLOCK(second, target);
                BLOCK(first, flags) |= BLOCK(second, flags);
                next = BLOCK(second, next);
                FREE_BLOCK(second);
                second = next;
            } else {
                BLOCK(second, previous) = first;
                break;
            }
        else {
            BLOCK(second, previous) = first;
            break;
        }
    BLOCK(first, next) = second;
}

/* the operator that is true when this one is not */
int far pascal NEGATE_COMPARISON(int op)
{
    return OPPOSITE_COMPARISONS[op - EOP_EQ];
}

/* the operator for the operands the other way round */
int far pascal SWAP_COMPARISON(int op)
{
    return SWAPPED_COMPARISONS[op - EOP_EQ];
}
