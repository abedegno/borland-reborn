/* in BCC: 49 at 0330 */
/* FLOWBLK.C: the blocks of a function. The statements make them and put them together in chains; a chain is a list of blocks,
   known by its first. */
#include "CODE.H"
#include "RTL.H"
#include "OPTIONS.H"
#include "DIAG.H"
#include "MEMORY.H"

unsigned long far pascal HEAPAVAIL(void);
static unsigned near pascal JUMP_IF_TRUE(EXPR condition, unsigned target);
static unsigned near pascal JUMP_IF_FALSE(EXPR condition, unsigned target);

/* an empty block for the operations that come next */
static unsigned far pascal NEW_BLOCK(void)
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
    THIS_VARIABLE = 0;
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
    long left;                          /* as a signed number */

    APPEND_BLOCK_CHAIN(0, CODE_FUNCTION.return_label, 1);
    if (!ERROR_COUNT)
        GENERATE_FUNCTION(file, line);
    left = HEAPAVAIL();
    if (left < (long) MIN_FREE_MEMORY)
        MIN_FREE_MEMORY = left;
    EMPTY_TABLE(OP_FLAG_WORDS, 2);
    EMPTY_TABLE(LEFT_OPERANDS, 2);
    EMPTY_TABLE(OP_REGISTERS, 2);
    EMPTY_TABLE(RIGHT_OPERANDS, 2);
    EMPTY_TABLE(OPCODES, 2);
    EMPTY_TABLE(BLOCKS, 2);
    EMPTY_TABLE(BLOCK_DATA, 2);
    EMPTY_TABLE(BLOCK_INFOS, 2);
    EMPTY_TABLE(TABLE_8159, 2);
    EMPTY_TABLE(TABLE_80CA, 0);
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
