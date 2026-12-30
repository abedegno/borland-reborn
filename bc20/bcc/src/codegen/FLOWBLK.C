/* target: ovr146_C113UNIT */
/* Role: flow-graph blocks for the code generator. Entry points: NEW_BLOCK,
   NEW_ASM_STATEMENT_BLOCK, INIT_FUNCTION_STATE, NEW_SCOPE_ENTER_BLOCK, NEW_SWITCH_BLOCK,
   FINISH_FUNCTION_BLOCKS, NEW_SCOPE_EXIT_BLOCK, SET_SWITCH_BLOCK_INFO (+12 more). Map of
   all sources: docs/SOURCE-MAP.md. */
/* opts: -mm -G -O -Z -p -Y */
/* Overview: the flow graph the back end works on. A function is a doubly linked list of
   flow blocks (FLOW_BLOCK_POOL_SEG, 0x2E bytes, fields CNODE_*; list in
   CODE_BLOCK_LIST_HEAD/TAIL, links CNODE_NEXT/CNODE_PREV). A code block (BLOCK_CODE) owns a
   run of code ops (CNODE_FIRST_OP, CNODE_OP_COUNT: ops are numbered in creation order,
   so a block simply records CODE_OP_NEXT_INDEX before and after generating its
   expression) and may end in a jump (CNODE_JUMP_KIND: JUMP_NONE, JUMP_JMP, JUMP_JE
   when a value is zero, JUMP_JNE when it is not, other conditions from EMIT_COMPARE,
   CGEXPR.C; CNODE_TARGET the target block). Other kinds: scope entry and scope exit
   (debug information and register-variable lifetimes), label (an empty target), switch,
   inline assembler. The statement layer (STMTBLK.C) calls the NEW_* builders here and
   links their results with APPEND_BLOCK_CHAIN, SPLICE_BLOCK_CHAIN and JOIN_BLOCK_CHAINS;
   JOIN_BLOCK_CHAINS merges a code block into the one before it when nothing separates
   them, so straight-line code ends up in few blocks. When a block chain enters the list
   its loop weight (CNODE_LOOP_WEIGHT, from LOOP_NEST_FACTOR) is set and its variables'
   access flags are recorded (MARK_VARIABLE_ACCESS, CODENODE.C).
   Conditions become jumps through EMIT_COND_JUMP_TRUE/FALSE, which split && and || into
   several blocks. LABEL_REGISTER_NEED labels an expression tree with the registers each
   node needs before it is generated.
   When source debugging, line numbers or assembler output are on, each new block starts
   with line-mark ops (OP_LINE with COPF_DEAD: file in the left word, line in the right)
   for two source positions, 'file1'/'line1' and, when it differs, 'file2'/'line2'
   (inferred from the callers' names: the statement's and the current token's). */
#include <dos.h>
#include <stdlib.h>
#include "DATA.H"
#include "OPCODE.H"
#include "EXPROP.H"
#include "HEAP.H"
#include "POOL.H"


extern unsigned int FLOW_BLOCK_POOL_SEG;
extern unsigned int far pascal POOL_ALLOC_REUSE(unsigned int far *,unsigned int);
extern void far * far pascal RTL_MEMSET(void far *,int,unsigned int);
/* NEW_BLOCK: allocates a zeroed flow block (BLOCK_CODE) whose op run starts at the next op
   number, with no code fragment yet (CNODE_FRAGMENT 0xFFFF). Returns its offset. */
unsigned int far pascal NEW_BLOCK(void)
{
    register unsigned int node=POOL_ALLOC_REUSE(&FLOW_BLOCK_POOL_SEG,0x2E);
    RTL_MEMSET(MK_FP(FLOW_BLOCK_POOL_SEG,node),0,0x2E);
    CNODE_W(node,CNODE_FIRST_OP)=CODE_OP_NEXT_INDEX;
    CNODE_W(node,CNODE_FRAGMENT)=0xFFFF;
    return node;
}


extern unsigned int STRING_POOL_SEG;
extern unsigned int far pascal STRING_LENGTH(unsigned int, unsigned int);
extern unsigned int far pascal POOL_ALLOC(char far *, unsigned int);
extern void far pascal RTL_MEMMOVE(
    unsigned char far *, unsigned int, unsigned int, unsigned int);

/* NEW_ASM_STATEMENT_BLOCK: makes the block (BLOCK_ASM) of an inline-assembler statement.
   Its CNODE_ASM_TEXT is a text record in STRING_POOL_SEG: bytes 0xFF, 1, the four hex
   digits of the source line 'line' (as EMIT_ASM_STATEMENT reads it back) written as
   letters 'a' to 'p', '1' when source file 'file' is the function's own file (else '0'),
   then the text of the statement with its ending 0, which 'first' and 'second' give as
   STRING_LENGTH and RTL_MEMMOVE take it. 'third' is not used. EMIT_FUNCTION_BODY passes
   the record to EMIT_ASM_STATEMENT. */
unsigned int far pascal NEW_ASM_STATEMENT_BLOCK(
    unsigned int first, unsigned int second, unsigned int third,
    unsigned int file, unsigned int line)
{
    unsigned int size;
    register unsigned int node;
    register unsigned int text;

#ifdef TC101
    node = NEW_BLOCK();
    ((unsigned int far *)MK_FP(FLOW_BLOCK_POOL_SEG, node))[CNODE_KIND/2] = BLOCK_ASM;
    size = STRING_LENGTH(first, second) + 1;
#else
    size = STRING_LENGTH(first, second) + 1;
    node = NEW_BLOCK();
    ((unsigned int far *)MK_FP(FLOW_BLOCK_POOL_SEG, node))[CNODE_KIND/2] = BLOCK_ASM;
#endif
    text = POOL_ALLOC((char far *)&STRING_POOL_SEG, size + 7);
    ((unsigned int far *)MK_FP(FLOW_BLOCK_POOL_SEG, node))[CNODE_ASM_TEXT/2] = text;
    ((unsigned int far *)MK_FP(FLOW_BLOCK_POOL_SEG, node))[CNODE_JUMP_KIND/2] = JUMP_NONE;
    ((unsigned char far *)MK_FP(STRING_POOL_SEG, text))[0] = 0xFF;
    ((unsigned char far *)MK_FP(STRING_POOL_SEG, text))[1] = 1;
    ((unsigned char far *)MK_FP(STRING_POOL_SEG, text))[2] =
        ((line >> 12) & 0xF) + 'a';
    ((unsigned char far *)MK_FP(STRING_POOL_SEG, text))[3] =
        ((line >> 8) & 0xF) + 'a';
    ((unsigned char far *)MK_FP(STRING_POOL_SEG, text))[4] =
        ((line >> 4) & 0xF) + 'a';
    ((unsigned char far *)MK_FP(STRING_POOL_SEG, text))[5] =
        ((line >> 0) & 0xF) + 'a';
    ((unsigned char far *)MK_FP(STRING_POOL_SEG, text))[6] =
        (file == FUNCTION_SOURCE_FILE) + '0';
    RTL_MEMMOVE(
        &((unsigned char far *)MK_FP(STRING_POOL_SEG, text))[7],
        first, second, size);
    return node;
}


unsigned int far pascal NEW_LABEL(void);

#ifdef TC101
#define FUNCTION_STATE_SIZE 0x22        /* bytes from CODEGEN_FUNCTION_SYMBOL on */
#else
#define FUNCTION_STATE_SIZE 0x21
#endif

/* INIT_FUNCTION_STATE: starts a new function for the back end (called by
   START_FUNCTION_STATE): clears the per-function globals from CODEGEN_FUNCTION_SYMBOL up
   to CODEGEN_FUNCTION_FLAGS (0x21 bytes), counts FUNCTION_SERIAL, stores the
   function's symbol, return type, parameters, calling convention, flags, code segment and
   source position, makes FUNCTION_RETURN_LABEL, restarts op numbering at 1 and clears the
   register masks. Always returns 1. */
unsigned int far pascal INIT_FUNCTION_STATE(
    unsigned int symbol, unsigned int type, unsigned int params,
    unsigned char convention, unsigned char flags, unsigned int segment,
    unsigned int file, unsigned int line, unsigned int poshigh,
    unsigned int poslow)
{
    RTL_MEMSET((char far *)MK_FP(_DS, (unsigned)&CODEGEN_FUNCTION_SYMBOL), 0, FUNCTION_STATE_SIZE);
    FUNCTION_SERIAL++;
    CODEGEN_FUNCTION_SYMBOL = symbol;
    CODEGEN_RETURN_TYPE = type;
    CODEGEN_PARAM_LIST = params;
    CODEGEN_CALL_CONV = convention;
    CODEGEN_FUNCTION_FLAGS = flags;
    FUNCTION_CODE_SEGMENT = segment;
    FUNCTION_SOURCE_FILE = file;
    FUNCTION_START_LINE = line;
    _AX = poshigh;
    _DX = poslow;
#ifdef TC101
    FUNCTION_SOURCE_POS_LOW = _DX;
    FUNCTION_SOURCE_POS_HIGH = _AX;
#else
    FUNCTION_SOURCE_POS_HIGH = _AX;
    FUNCTION_SOURCE_POS_LOW = _DX;
#endif
    FUNCTION_RETURN_LABEL = NEW_LABEL();
    CODE_OP_NEXT_INDEX = 1;
    CODEGEN_USED_REG_MASK = 0;
    FUNCTION_CLAIMED_REG_MASK = 0;
    return 1;
}


/* NEW_SCOPE_ENTER_BLOCK: makes the scope entry block for scope record 'scope' under the
   entry block 'parent' of the enclosing scope, linking it as the first child of 'parent'.
   The first one made in a function becomes FUNCTION_OUTER_SCOPE_BLOCK; each becomes
   CURRENT_SCOPE_BLOCK. Returns the block. */
unsigned int far pascal NEW_SCOPE_ENTER_BLOCK(unsigned int scope, register unsigned int parent)
{
    register unsigned int result;

    result = NEW_BLOCK();
    CNODE_W(result, CNODE_KIND) = BLOCK_SCOPE_ENTRY;
    CNODE_W(result, CNODE_SCOPE_PARENT) = parent;
    if (CNODE_W(parent, CNODE_SCOPE_CHILD) != 0)
        CNODE_W(result, CNODE_SCOPE_SIBLING) = CNODE_W(parent, CNODE_SCOPE_CHILD);
    CNODE_W(parent, CNODE_SCOPE_CHILD) = result;
    CNODE_W(result, CNODE_SCOPE_INFO) = scope;
    CNODE_W(result, CNODE_SCOPE_REG_MASK) = 0;
    if (FUNCTION_OUTER_SCOPE_BLOCK == 0)
        FUNCTION_OUTER_SCOPE_BLOCK = result;
    CURRENT_SCOPE_BLOCK = result;
    return result;
}


unsigned int far pascal LABEL_REGISTER_NEED(register unsigned int node);
extern unsigned char OPTION_SOURCE_DEBUG;
extern unsigned char OPTION_LINE_NUMBERS;
extern unsigned char COMPILER_MODE;
extern unsigned int EXPR_POOL_SEG;
extern unsigned int ERROR_COUNT;
extern void far pascal NEW_CODE_NODE(unsigned int, unsigned char,
                                    unsigned int, unsigned int);
extern long far pascal GENERATE_EXPRESSION(unsigned int, unsigned int);
extern void (far pascal *RESET_EXPR_POOL_HOOK)(void);

/* NEW_SWITCH_BLOCK: makes the switch block (BLOCK_SWITCH, the new CURRENT_CODE_BLOCK) for
   selector expression 'selector': generates it (after LABEL_REGISTER_NEED) and keeps the
   result ops in CNODE_SWITCH_LOW_OP/HIGH_OP. BLOCKF_LONG_SWITCH marks a long selector
   (TK_LONG and up), BLOCKF_UNSIGNED_SWITCH an unsigned char, short or int. The case list
   and default come later (SET_SWITCH_BLOCK_INFO); SWITCH.C lowers the block. */
unsigned int far pascal NEW_SWITCH_BLOCK(
#ifdef TC101
    register unsigned int selector, unsigned int file1, unsigned int line1,
    register unsigned int file2, unsigned int line2)
#else
    register unsigned int selector, register unsigned int file1, unsigned int line1,
    unsigned int file2, unsigned int line2)
#endif
{
    long value;

            CURRENT_CODE_BLOCK = NEW_BLOCK();
    if (OPTION_SOURCE_DEBUG || OPTION_LINE_NUMBERS || COMPILER_MODE) {
        if (file1)
            NEW_CODE_NODE(OP_LINE, COPF_DEAD, file1, line1);
        if (file2 && (file2 != file1 || line2 != line1))
            NEW_CODE_NODE(OP_LINE, COPF_DEAD, file2, line2);
    }
    if (ERROR_COUNT == 0) {
#ifdef TC101
        value = GENERATE_EXPRESSION(LABEL_REGISTER_NEED(selector), 1);
#else
        GENERATE_EXPRESSION(LABEL_REGISTER_NEED(selector), 1);
        ((unsigned int *)&value)[1] = _DX;
        ((unsigned int *)&value)[0] = _AX;
#endif
    } else {
        _AX = 0;
        ((unsigned int *)&value)[1] = _AX;
        ((unsigned int *)&value)[0] = _AX;
    }
    *((long far *)MK_FP(FLOW_BLOCK_POOL_SEG, CURRENT_CODE_BLOCK + CNODE_SWITCH_LOW_OP)) = value;
    CNODE_W(CURRENT_CODE_BLOCK, CNODE_OP_COUNT) = CODE_OP_NEXT_INDEX - CNODE_W(CURRENT_CODE_BLOCK, CNODE_FIRST_OP);
    if (*((int far *)MK_FP(EXPR_POOL_SEG, selector + EXPR_KIND)) >= TK_LONG) {
        *((unsigned int far *)MK_FP(FLOW_BLOCK_POOL_SEG, CURRENT_CODE_BLOCK + CNODE_FLAGS)) |= BLOCKF_LONG_SWITCH;
    } else if (*((int far *)MK_FP(EXPR_POOL_SEG, selector + EXPR_KIND)) == TK_UCHAR ||
               *((int far *)MK_FP(EXPR_POOL_SEG, selector + EXPR_KIND)) == TK_USHORT ||
               *((int far *)MK_FP(EXPR_POOL_SEG, selector + EXPR_KIND)) == TK_UINT) {
        *((unsigned int far *)MK_FP(FLOW_BLOCK_POOL_SEG, CURRENT_CODE_BLOCK + CNODE_FLAGS)) |= BLOCKF_UNSIGNED_SWITCH;
    }
    *((unsigned int far *)MK_FP(FLOW_BLOCK_POOL_SEG, CURRENT_CODE_BLOCK)) = BLOCK_SWITCH;
    RESET_EXPR_POOL_HOOK();
    return CURRENT_CODE_BLOCK;
}


void far pascal APPEND_BLOCK_CHAIN( unsigned int unused, register unsigned int chain, register unsigned int weight);
extern void far pascal GENERATE_FUNCTION_CODE(unsigned int, unsigned int);

/* FINISH_FUNCTION_BLOCKS: ends the function: appends FUNCTION_RETURN_LABEL, generates the
   code when there were no errors (GENERATE_FUNCTION_CODE, with 'second'/'third' the
   closing source position), records the lowest free heap seen in MIN_FREE_HEAP and empties
   the code-op, operand, code-node and case pools. 'first' is not used. */
void far pascal FINISH_FUNCTION_BLOCKS(
    unsigned int first, unsigned int second, unsigned int third)
{
#ifndef IDE     /* the IDE does not report the memory left */
    long value;
#endif

    APPEND_BLOCK_CHAIN(0, FUNCTION_RETURN_LABEL, 1);
    if (ERROR_COUNT == 0)
        GENERATE_FUNCTION_CODE(second, third);
#ifndef IDE
    value = HEAP_SPACE_BELOW_LIMIT() - HEAP_RESERVE_BYTES;
    if (value < MIN_FREE_HEAP)
        MIN_FREE_HEAP = value;
#endif
    CODE_OP_POOL_USED = 0;
    CODE_OP_POOL_UNIT = 4;
    CODE_OPERAND_POOL_USED = 0;
    CODE_OPERAND_POOL_UNIT = 4;
    CODE_NODE_POOL_USED = 0;
    CODE_NODE_POOL_UNIT = 2;
    CASE_ENTRY_POOL_USED = 0;
    CASE_ENTRY_POOL_UNIT = 2;
}


/* NEW_SCOPE_EXIT_BLOCK: makes the scope exit block for scope entry block 'entry' and
   goes back to the enclosing scope (CURRENT_SCOPE_BLOCK becomes the entry's
   CNODE_SCOPE_PARENT). Returns the new block. */
unsigned int far pascal NEW_SCOPE_EXIT_BLOCK(unsigned int entry)
{
    register unsigned int result;
    register unsigned int node = entry;

    result = NEW_BLOCK();
    ((unsigned int far *)MK_FP(FLOW_BLOCK_POOL_SEG, result))[CNODE_KIND/2] = BLOCK_SCOPE_EXIT;
    ((unsigned int far *)MK_FP(FLOW_BLOCK_POOL_SEG, result))[CNODE_SCOPE_ENTRY/2] = node;
    CURRENT_SCOPE_BLOCK = ((unsigned int far *)MK_FP(FLOW_BLOCK_POOL_SEG, node))[CNODE_SCOPE_PARENT/2];
    return result;
}


#define WORD_AT(offset) (*(unsigned int far *)MK_FP(FLOW_BLOCK_POOL_SEG,(offset)))
/* SET_SWITCH_BLOCK_INFO: finds the first switch block from 'start' along CNODE_NEXT (there
   must be one) and sets its default target 'target' (with JUMP_JMP as its jump kind) and
   its case list 'cases'. */
void far pascal SET_SWITCH_BLOCK_INFO(unsigned int start,unsigned int target,unsigned int cases)
{
    register unsigned int node=start;
    while(WORD_AT(node)!=BLOCK_SWITCH) node=WORD_AT(node+CNODE_NEXT);
    WORD_AT(node+CNODE_TARGET)=target;
    WORD_AT(node+CNODE_JUMP_KIND)=JUMP_JMP;
    WORD_AT(node+CNODE_CASE_LIST)=cases;
}
#undef WORD_AT


extern void far pascal NEW_CODE_NODE(unsigned int, unsigned char,
                                    unsigned int, unsigned int);

/* NEW_EXPRESSION_BLOCK: makes a code block (the new CURRENT_CODE_BLOCK) that evaluates
   expression 'expression' (0 for none) for its side effects (GENERATE_EXPRESSION with mode
   0, after LABEL_REGISTER_NEED; skipped after errors). Returns the block. */
unsigned int far pascal NEW_EXPRESSION_BLOCK(
#ifdef TC101
    unsigned int expression, unsigned int left, unsigned int line1,
    register unsigned int right, unsigned int line2)
#else
    unsigned int expression, unsigned int file1, unsigned int line1,
    unsigned int file2, unsigned int line2)
#endif
{
#ifdef TC101
    register unsigned int result;
#else
    unsigned int result;
    register unsigned int left = file1;
    register unsigned int right = file2;
#endif

    CURRENT_CODE_BLOCK = result = NEW_BLOCK();
    if (OPTION_SOURCE_DEBUG || OPTION_LINE_NUMBERS || COMPILER_MODE) {
        if (left)
            NEW_CODE_NODE(OP_LINE, COPF_DEAD, left, line1);
        if (right && (right != left || line2 != line1))
            NEW_CODE_NODE(OP_LINE, COPF_DEAD, right, line2);
    }
    if (expression && ERROR_COUNT == 0)
        GENERATE_EXPRESSION(LABEL_REGISTER_NEED(expression), 0);
    *(unsigned int far *)MK_FP(FLOW_BLOCK_POOL_SEG, CURRENT_CODE_BLOCK + CNODE_OP_COUNT) =
        CODE_OP_NEXT_INDEX - *(unsigned int far *)MK_FP(FLOW_BLOCK_POOL_SEG, CURRENT_CODE_BLOCK + CNODE_FIRST_OP);
    RESET_EXPR_POOL_HOOK();
    return result;
}


extern void far pascal MARK_VARIABLE_ACCESS(unsigned int value);


/* SPLICE_BLOCK_CHAIN: inserts the block chain starting at 'chain' after block 'after'
   (at the list head when 'after' is 0), giving its blocks loop weight 'weight' and
   recording their variable accesses. */
void far pascal SPLICE_BLOCK_CHAIN(unsigned int after, unsigned int chain,
                        unsigned int weight)
{
    unsigned int previous;

    if (chain == 0)
        return;
    MARK_VARIABLE_ACCESS(chain);
    CNODE_W(chain, CNODE_LOOP_WEIGHT) = weight;
    CNODE_W(chain, CNODE_PREV) = after;
    if (after == 0) {
        previous = CODE_BLOCK_LIST_HEAD;
        CODE_BLOCK_LIST_HEAD = chain;
    } else {
        previous = CNODE_W(after, CNODE_NEXT);
        CNODE_W(after, CNODE_NEXT) = chain;
    }
    while (CNODE_W(chain, CNODE_NEXT) != 0) {
        chain = CNODE_W(chain, CNODE_NEXT);
        CNODE_W(chain, CNODE_LOOP_WEIGHT) = weight;
    }
    CNODE_W(chain, CNODE_NEXT) = previous;
    CNODE_W(previous, CNODE_PREV) = chain;
}


extern void far pascal NEW_CODE_NODE(unsigned int, unsigned char,
                                    unsigned int, unsigned int);

/* NEW_JUMP_BLOCK: makes a block that only jumps unconditionally to block 'target' (after
   its line marks). Returns the block. */
unsigned int far pascal NEW_JUMP_BLOCK(
#ifdef TC101
    unsigned int target, unsigned int file1, unsigned int line1,
    register unsigned int file2, unsigned int line2)
#else
    unsigned int target, register unsigned int file1, unsigned int line1,
    unsigned int file2, unsigned int line2)
#endif
{
    register unsigned int result;

    result = NEW_BLOCK();
    if (OPTION_SOURCE_DEBUG || OPTION_LINE_NUMBERS || COMPILER_MODE) {
        if (file1)
            NEW_CODE_NODE(OP_LINE, COPF_DEAD, file1, line1);
        if (file2 && (file2 != file1 || line2 != line1))
            NEW_CODE_NODE(OP_LINE, COPF_DEAD, file2, line2);
        CNODE_W(result, CNODE_OP_COUNT) = CODE_OP_NEXT_INDEX - CNODE_W(result, CNODE_FIRST_OP);
    }
    CNODE_W(result, CNODE_JUMP_KIND) = JUMP_JMP;
    CNODE_W(result, CNODE_TARGET) = target;
    return result;
}


/* NEW_LABEL: makes an empty label block (BLOCK_LABEL), a jump target, and returns it. */
unsigned int far pascal NEW_LABEL(void)
{
    register unsigned int node;

    node = NEW_BLOCK();
    *(unsigned int far *)MK_FP(FLOW_BLOCK_POOL_SEG, node) = BLOCK_LABEL;
    return node;
}


/* SET_BLOCK_1C_FLAG_1: sets bit 1 in CNODE_FLAGS of 'node'. Used by
   APPEND_BLOCK_AND_MARK and by the switch statement parser (parser/STMTC.C); what the bit
   means is not visible here. */
void far pascal SET_BLOCK_1C_FLAG_1(unsigned int node)
{
    CNODE_W(node, CNODE_FLAGS) |= 1;
}


void far pascal JOIN_BLOCK_CHAINS(unsigned int first, unsigned int second);
extern void far pascal MARK_VARIABLE_ACCESS(unsigned int);
extern void far pascal EMIT_STACK_CHECK(void);

/* APPEND_BLOCK_CHAIN: appends the chain containing block 'chain' (first rewound to its
   first block through CNODE_PREV) to the end of the function's list, merging where
   possible, and gives the appended blocks loop weight 'weight'. 'unused' is not used.
   Appending the outermost scope's entry block (a scope entry with no parent) also emits
   the stack check (EMIT_STACK_CHECK, CGEXPR.C). */
void far pascal APPEND_BLOCK_CHAIN(
    unsigned int unused, register unsigned int chain, register unsigned int weight)
{
    if (chain == 0)
        return;
    while (((unsigned int far *)MK_FP(FLOW_BLOCK_POOL_SEG, chain))[CNODE_PREV/2] != 0)
        chain = ((unsigned int far *)MK_FP(FLOW_BLOCK_POOL_SEG, chain))[CNODE_PREV/2];
    MARK_VARIABLE_ACCESS(chain);
    *((unsigned int far *)MK_FP(FLOW_BLOCK_POOL_SEG, chain + CNODE_LOOP_WEIGHT)) = weight;
    if (CODE_BLOCK_LIST_HEAD != 0) {
        JOIN_BLOCK_CHAINS(CODE_BLOCK_LIST_TAIL, chain);
    } else {
        CODE_BLOCK_LIST_HEAD = chain;
        CODE_BLOCK_LIST_TAIL = chain;
    }
    while (*((unsigned int far *)MK_FP(FLOW_BLOCK_POOL_SEG, CODE_BLOCK_LIST_TAIL + CNODE_NEXT)) != 0) {
        CODE_BLOCK_LIST_TAIL = *((unsigned int far *)MK_FP(FLOW_BLOCK_POOL_SEG, CODE_BLOCK_LIST_TAIL + CNODE_NEXT));
        *((unsigned int far *)MK_FP(FLOW_BLOCK_POOL_SEG, CODE_BLOCK_LIST_TAIL + CNODE_LOOP_WEIGHT)) = weight;
    }
    if (*((unsigned int far *)MK_FP(FLOW_BLOCK_POOL_SEG, chain)) == BLOCK_SCOPE_ENTRY &&
        *((unsigned int far *)MK_FP(FLOW_BLOCK_POOL_SEG, chain + CNODE_SCOPE_PARENT)) == 0)
        EMIT_STACK_CHECK();
}


extern void far pascal NEW_CODE_NODE(unsigned int, unsigned char,
                                    unsigned int, unsigned int);
extern void far pascal EMIT_RETURN_VALUE(unsigned int);

/* NEW_RETURN_JUMP_BLOCK: 'return expression;' ('expression' 0 for a plain return): a code block that loads the return value
   (EMIT_RETURN_VALUE) followed by a jump to FUNCTION_RETURN_LABEL. Returns the first block. */
unsigned int far pascal NEW_RETURN_JUMP_BLOCK(
#ifdef TC101
    unsigned int expression, unsigned int left, unsigned int line1,
    register unsigned int right, unsigned int line2)
#else
    unsigned int expression, unsigned int file1, unsigned int line1,
    unsigned int file2, unsigned int line2)
#endif
{
#ifdef TC101
    register unsigned int result;
#else
    register unsigned int left = file1;
    register unsigned int right = file2;
    unsigned int result;
#endif
    CURRENT_CODE_BLOCK = result = NEW_BLOCK();
    if (OPTION_SOURCE_DEBUG || OPTION_LINE_NUMBERS || COMPILER_MODE) {
        if (left)
            NEW_CODE_NODE(OP_LINE, COPF_DEAD, left, line1);
        if (right && (right != left || line2 != line1))
            NEW_CODE_NODE(OP_LINE, COPF_DEAD, right, line2);
    }
    if (expression && ERROR_COUNT == 0)
        EMIT_RETURN_VALUE(expression);
    *(unsigned int far *)MK_FP(FLOW_BLOCK_POOL_SEG, CURRENT_CODE_BLOCK + CNODE_OP_COUNT) =
        CODE_OP_NEXT_INDEX - *(unsigned int far *)MK_FP(FLOW_BLOCK_POOL_SEG, CURRENT_CODE_BLOCK + CNODE_FIRST_OP);
    RESET_EXPR_POOL_HOOK();
    JOIN_BLOCK_CHAINS(result, NEW_JUMP_BLOCK(FUNCTION_RETURN_LABEL, 0, 0, 0, 0));
    return result;
}


static unsigned int near pascal EMIT_COND_JUMP_TRUE( unsigned int node, unsigned int target);
static unsigned int near pascal EMIT_COND_JUMP_FALSE( unsigned int node, unsigned int target);
extern void far pascal NEW_CODE_NODE(unsigned int, unsigned char,
                                    unsigned int, unsigned int);
extern void far pascal POOL_FREE_ITEM(unsigned int far *,unsigned int);

/* NEW_BRANCH_BLOCK: makes the blocks for 'if condition 'condition' is true ('sense' not
   0) or false ('sense' 0), jump to block 'target''. Returns the first block, or 0 after
   errors (the new block is freed when the condition made nothing). */
unsigned int far pascal NEW_BRANCH_BLOCK(
    unsigned int sense, unsigned int condition, unsigned int target,
#ifdef TC101
    unsigned int file1, unsigned int line1, unsigned int file2,
    unsigned int line2)
{
    register unsigned int result;
    register unsigned int found;
#else
    register unsigned int file1, unsigned int line1, unsigned int file2,
    unsigned int line2)
{
    unsigned int result;
    register unsigned int found;
#endif

    result = CURRENT_CODE_BLOCK = NEW_BLOCK();
    if (OPTION_SOURCE_DEBUG || OPTION_LINE_NUMBERS || COMPILER_MODE) {
        if (file1)
            NEW_CODE_NODE(OP_LINE, COPF_DEAD, file1, line1);
        if (file2 && (file2 != file1 || line2 != line1))
            NEW_CODE_NODE(OP_LINE, COPF_DEAD, file2, line2);
    }
    if (ERROR_COUNT == 0) {
        if (sense)
            found = EMIT_COND_JUMP_TRUE(condition, target);
        else
            found = EMIT_COND_JUMP_FALSE(condition, target);
        if (found == 0)
            POOL_FREE_ITEM(&FLOW_BLOCK_POOL_SEG, result);
    } else {
        found = 0;
    }
    return found;
}


extern void far pascal EMIT_TEST_ZERO(unsigned int);
extern void far pascal EMIT_COMPARE(unsigned int, unsigned int);
extern unsigned int (far pascal *MODE_HOOK)(unsigned int);
extern unsigned int (far pascal *NEW_CONST_NODE_HOOK)(unsigned int, unsigned long);
extern unsigned int (far pascal *NEW_EXPR_NODE_HOOK)(unsigned int, unsigned int,
                                             unsigned int, unsigned int);


/* EMIT_COND_JUMP_TRUE: ends CURRENT_CODE_BLOCK with code for 'jump to block 'target' if
   expression 'node' is true' and returns the first block made. Constants decide at
   compile time; '&x' is always true; '!x' becomes 'jump if x is false'; 'a && b' skips
   over the test of b when a is false; 'a || b' tests both; comparisons go to EMIT_COMPARE;
   values up to unsigned int are compared with 0, others tested by EMIT_TEST_ZERO and JUMP_JNE. */
static unsigned int near pascal EMIT_COND_JUMP_TRUE(
    unsigned int node, unsigned int target)
{
    unsigned int result;
    unsigned int saved;
    register unsigned int current = CURRENT_CODE_BLOCK;

    switch (EXPR_I(node, EXPR_OP)) {
    case EOP_CONST:
        if (!EXPR_L(node, EXPR_LEFT)) {
            CNODE_W(current, CNODE_OP_COUNT) = CODE_OP_NEXT_INDEX - CNODE_W(current, CNODE_FIRST_OP);
            CNODE_W(current, CNODE_JUMP_KIND) = JUMP_NONE;
            return current;
        }
    case EOP_ADDR:
        CNODE_W(current, CNODE_OP_COUNT) = CODE_OP_NEXT_INDEX - CNODE_W(current, CNODE_FIRST_OP);
        CNODE_W(current, CNODE_JUMP_KIND) = JUMP_JMP;
        CNODE_W(current, CNODE_TARGET) = target;
        return current;
    case EOP_NOT:
        return EMIT_COND_JUMP_FALSE(EXPR_W(node, EXPR_LEFT), target);
    case EOP_ANDAND:
        saved = NEW_LABEL();
        EMIT_COND_JUMP_FALSE(EXPR_W(node, EXPR_LEFT), saved);
        result = CURRENT_CODE_BLOCK = NEW_BLOCK();
        result = EMIT_COND_JUMP_TRUE(EXPR_W(node, EXPR_RIGHT), target);
        JOIN_BLOCK_CHAINS(result, saved);
        JOIN_BLOCK_CHAINS(current, result);
        return current;
    case EOP_OROR:
        EMIT_COND_JUMP_TRUE(EXPR_W(node, EXPR_LEFT), target);
        result = CURRENT_CODE_BLOCK = NEW_BLOCK();
        result = EMIT_COND_JUMP_TRUE(EXPR_W(node, EXPR_RIGHT), target);
        JOIN_BLOCK_CHAINS(current, result);
        return current;
    default:
        if (EXPR_I(node, EXPR_KIND) <= TK_UINT) {
            node = NEW_EXPR_NODE_HOOK(EOP_NE, MODE_HOOK(TK_INT), node,
                NEW_CONST_NODE_HOOK(EXPR_W(node, EXPR_TYPE), 0L));
        } else {
            EMIT_TEST_ZERO(node);
            CNODE_W(CURRENT_CODE_BLOCK, CNODE_OP_COUNT) = CODE_OP_NEXT_INDEX - CNODE_W(CURRENT_CODE_BLOCK, CNODE_FIRST_OP);
            CNODE_W(CURRENT_CODE_BLOCK, CNODE_JUMP_KIND) = JUMP_JNE;
            CNODE_W(CURRENT_CODE_BLOCK, CNODE_TARGET) = target;
            return current;
        }
    case EOP_EQ:
    case EOP_NE:
    case EOP_GT:
    case EOP_LT:
    case EOP_GE:
    case EOP_LE:
        EMIT_COMPARE(node, target);
        return current;
    }
}


unsigned int far pascal INVERT_COMPARE_OP(unsigned int op);
extern unsigned int (far pascal *NEW_EXPR_NODE_HOOK)(unsigned int, unsigned int,
                                             unsigned int, unsigned int);


/* EMIT_COND_JUMP_FALSE: the same for 'jump if false': '&&' and '||' change roles, a
   comparison is inverted (INVERT_COMPARE_OP) and handed to EMIT_COND_JUMP_TRUE, and a
   plain test jumps with JUMP_JE. */
static unsigned int near pascal EMIT_COND_JUMP_FALSE(
    register unsigned int node, unsigned int target)
{
    unsigned int result;
    unsigned int saved;
    register unsigned int current = CURRENT_CODE_BLOCK;

    switch (EXPR_I(node, EXPR_OP)) {
    case EOP_CONST:
        if (!EXPR_L(node, EXPR_LEFT)) {
            CNODE_W(current, CNODE_OP_COUNT) = CODE_OP_NEXT_INDEX - CNODE_W(current, CNODE_FIRST_OP);
            CNODE_W(current, CNODE_JUMP_KIND) = JUMP_JMP;
            CNODE_W(current, CNODE_TARGET) = target;
            return current;
        } else {
            CNODE_W(current, CNODE_OP_COUNT) = CODE_OP_NEXT_INDEX - CNODE_W(current, CNODE_FIRST_OP);
            CNODE_W(current, CNODE_JUMP_KIND) = JUMP_NONE;
            return current;
        }
    case EOP_ADDR:
        CNODE_W(current, CNODE_OP_COUNT) = CODE_OP_NEXT_INDEX - CNODE_W(current, CNODE_FIRST_OP);
        CNODE_W(current, CNODE_JUMP_KIND) = JUMP_NONE;
        return current;
    case EOP_NOT:
        return EMIT_COND_JUMP_TRUE(EXPR_W(node, EXPR_LEFT), target);
    case EOP_OROR:
        saved = NEW_LABEL();
        EMIT_COND_JUMP_TRUE(EXPR_W(node, EXPR_LEFT), saved);
        result = CURRENT_CODE_BLOCK = NEW_BLOCK();
        result = EMIT_COND_JUMP_FALSE(EXPR_W(node, EXPR_RIGHT), target);
        JOIN_BLOCK_CHAINS(result, saved);
        JOIN_BLOCK_CHAINS(current, result);
        return current;
    case EOP_ANDAND:
        EMIT_COND_JUMP_FALSE(EXPR_W(node, EXPR_LEFT), target);
        result = CURRENT_CODE_BLOCK = NEW_BLOCK();
        result = EMIT_COND_JUMP_FALSE(EXPR_W(node, EXPR_RIGHT), target);
        JOIN_BLOCK_CHAINS(current, result);
        return current;
    default:
        if (EXPR_I(node, EXPR_KIND) <= TK_UINT) {
            node = NEW_EXPR_NODE_HOOK(EOP_NE, MODE_HOOK(TK_INT), node,
                NEW_CONST_NODE_HOOK(EXPR_W(node, EXPR_TYPE), 0L));
        } else {
            EMIT_TEST_ZERO(node);
            CNODE_W(CURRENT_CODE_BLOCK, CNODE_OP_COUNT) = CODE_OP_NEXT_INDEX - CNODE_W(CURRENT_CODE_BLOCK, CNODE_FIRST_OP);
            CNODE_W(CURRENT_CODE_BLOCK, CNODE_JUMP_KIND) = JUMP_JE;
            CNODE_W(CURRENT_CODE_BLOCK, CNODE_TARGET) = target;
            return current;
        }
    case EOP_EQ:
    case EOP_NE:
    case EOP_GT:
    case EOP_LT:
    case EOP_GE:
    case EOP_LE:
        EXPR_W(node, EXPR_OP) = INVERT_COMPARE_OP(EXPR_W(node, EXPR_OP));
        return EMIT_COND_JUMP_TRUE(node, target);
    }
}


static int near pascal EXPR_REGISTER_NEED(register unsigned int node);

#define WORD(o) (*(int far *)MK_FP(EXPR_POOL_SEG, (o)))
#define BYTE(o) (*(signed char far *)MK_FP(EXPR_POOL_SEG, (o)))
#define MIN(a,b) ((a) < (b) ? (a) : (b))
#define MAX(a,b) ((a) > (b) ? (a) : (b))

/* LABEL_REGISTER_NEED: labels expression tree 'node' bottom-up with the number of
   registers each node needs, stored as a signed byte in EXPR_NODE_FLAGS, which the code
   generator uses for this from here on. A node without a value kind and the leaves are
   left alone (a symbol with bit 0x10 in the word at node+4 gets 1). EXPR_REGISTER_NEED gives the
   registers an operator needs for a value kind. For a binary node the need is the larger
   of each operand's need and the cheaper of the two evaluation orders; the sign records
   which operand needs more (negative unless the right operand needs strictly more, or
   equally for an assignment, EOP_ASSIGN to EOP_XOR_ASSIGN); GENERATE_OPERATOR (CGOPER.C) generates the
   left operand first when it is negative. Returns 'node'. Called before each expression
   is generated (FLOWBLK.C, CGEXPR.C). */
unsigned int far pascal LABEL_REGISTER_NEED(register unsigned int node)
{
    int own, leftop, rightop, left, right;
    if (!node || WORD(node + EXPR_KIND) == 0) return node;
    switch (WORD(node)) {
    case EOP_SYMBOL:
        if (WORD(node + 4) & 0x10) BYTE(node + EXPR_NODE_FLAGS) = 1;
    case EOP_CONST:
    case EOP_REAL_CONST:
    case EOP_REGISTER:
    case EOP_LOCAL:
    case EOP_ELLIPSIS:
        node = node; /* match: keeps the join of the branches */
        return node;
    case EOP_BITFIELD:
        WORD(node + EXPR_LEFT) = LABEL_REGISTER_NEED(WORD(node + EXPR_LEFT));
        BYTE(node + EXPR_NODE_FLAGS) = -BYTE(WORD(node + EXPR_LEFT) + EXPR_NODE_FLAGS);
        return node;
    case EOP_ADDR:
        WORD(node + EXPR_LEFT) = LABEL_REGISTER_NEED(WORD(node + EXPR_LEFT));
        if (WORD(WORD(node + EXPR_LEFT)) == EOP_LOCAL || WORD(WORD(node + EXPR_LEFT)) == 6)
            BYTE(node + EXPR_NODE_FLAGS) = 1;
        else {
            _AL = *(signed char far *)MK_FP(EXPR_POOL_SEG, (*(unsigned int far *)MK_FP(EXPR_POOL_SEG, node + EXPR_LEFT)) + EXPR_NODE_FLAGS);
            *(signed char far *)MK_FP(EXPR_POOL_SEG, node + EXPR_NODE_FLAGS) = _AL;
        }
        node = node; /* match: keeps the join of the branches */
        return node;
    default:
    WORD(node + EXPR_LEFT) = LABEL_REGISTER_NEED(WORD(node + EXPR_LEFT));
    if (WORD(node + EXPR_RIGHT))
        WORD(node + EXPR_RIGHT) = LABEL_REGISTER_NEED(WORD(node + EXPR_RIGHT));
    own = EXPR_REGISTER_NEED(node);
    leftop = EXPR_REGISTER_NEED(WORD(node + EXPR_LEFT));
    left = abs(BYTE(WORD(node + EXPR_LEFT) + EXPR_NODE_FLAGS));
    if (WORD(node) == EOP_POSTINC || WORD(node) == EOP_POSTDEC) left += own;
    if (WORD(node + EXPR_RIGHT)) {
        rightop = EXPR_REGISTER_NEED(WORD(node + EXPR_RIGHT));
        right = abs(BYTE(WORD(node + EXPR_RIGHT) + EXPR_NODE_FLAGS));
    } else {
        BYTE(node + EXPR_NODE_FLAGS) = -MAX(own,left);
        return node;
    }
        BYTE(node + EXPR_NODE_FLAGS) = MAX(right,MAX(left,MAX(own,MIN(right+leftop,left+rightop))));
        if (left < right) return node;
        if (left == right && WORD(node) >= EOP_ASSIGN && WORD(node) <= EOP_XOR_ASSIGN) return node;
        BYTE(node + EXPR_NODE_FLAGS) = -BYTE(node + EXPR_NODE_FLAGS);

    }
    return node;
}
#undef WORD
#undef BYTE
#undef MIN
#undef MAX


/* EXPR_REGISTER_NEED: the registers that the operator of 'node' needs by itself, from
   REGISTER_NEED_TABLE: 21 bytes, one for each value kind, for each class of operators
   (the class of an operator is in the byte table that ends just before
   OPERATOR_HELPER_NAME_TABLE). */
static int near pascal EXPR_REGISTER_NEED(register unsigned int node)
{
    return ((signed char near *)REGISTER_NEED_TABLE)[
        *((signed char near *)(*(unsigned int far *)MK_FP(EXPR_POOL_SEG, node) + (unsigned)((char near *)OPERATOR_HELPER_NAME_TABLE - 1))) * 21 +
        ((unsigned int far *)MK_FP(EXPR_POOL_SEG, node))[1]];
}


/* JOIN_BLOCK_CHAINS: appends the chain 'second' after the last block of the chain
   containing 'first'. While both ends are plain code blocks and the first does not jump,
   they are merged: an empty block just hands over its jump, and a block whose ops directly
   follow the previous block's ops extends it; merged blocks are freed. */
void far pascal JOIN_BLOCK_CHAINS(unsigned int first, unsigned int second)
{
    unsigned int next;
    register unsigned int source,destination;

    destination = first;
    source = second;
    if (!source) return;

    while (CNODE_W(destination, CNODE_NEXT)) {

        destination = CNODE_W(destination, CNODE_NEXT);
    }
    while (source) {

        if (CNODE_W(destination, CNODE_KIND) == BLOCK_CODE &&
            CNODE_W(source, CNODE_KIND) == BLOCK_CODE &&
            CNODE_W(destination, CNODE_JUMP_KIND) == JUMP_NONE) {
            if (CNODE_W(source, CNODE_OP_COUNT) == 0) {
                CNODE_W(destination, CNODE_JUMP_KIND) = CNODE_W(source, CNODE_JUMP_KIND);
                CNODE_W(destination, CNODE_TARGET) = CNODE_W(source, CNODE_TARGET);
                CNODE_W(destination, CNODE_FLAGS) |= CNODE_W(source, CNODE_FLAGS);
                next = CNODE_W(source, CNODE_NEXT);
                POOL_FREE_ITEM(&FLOW_BLOCK_POOL_SEG, source);
                source = next;
            } else {

                if (CNODE_W(destination, CNODE_FIRST_OP) + CNODE_W(destination, CNODE_OP_COUNT) == CNODE_W(source, CNODE_FIRST_OP)) {
                    CNODE_W(destination, CNODE_OP_COUNT) += CNODE_W(source, CNODE_OP_COUNT);
                    CNODE_W(destination, CNODE_JUMP_KIND) = CNODE_W(source, CNODE_JUMP_KIND);
                    CNODE_W(destination, CNODE_TARGET) = CNODE_W(source, CNODE_TARGET);
                    CNODE_W(destination, CNODE_FLAGS) |= CNODE_W(source, CNODE_FLAGS);
                    next = CNODE_W(source, CNODE_NEXT);
                    POOL_FREE_ITEM(&FLOW_BLOCK_POOL_SEG, source);
                    source = next;
                } else {

                    CNODE_W(source, CNODE_PREV) = destination;
                    break;
                }
            }
        } else {

            CNODE_W(source, CNODE_PREV) = destination;
            break;
        }
    }

    CNODE_W(destination, CNODE_NEXT) = source;
}


/* INVERT_COMPARE_OP: the comparison operator with the opposite result of 'op' (e.g. ==
   for !=), from INVERT_COMPARE_TABLE. */
unsigned int far pascal INVERT_COMPARE_OP(unsigned int op)
{
    return INVERT_COMPARE_TABLE[op];
}


/* MIRROR_COMPARE_OP: the comparison operator that gives the result of 'op' with the
   operands swapped (e.g. > for <), from MIRROR_COMPARE_TABLE. */
unsigned int far pascal MIRROR_COMPARE_OP(unsigned int op)
{
    return MIRROR_COMPARE_TABLE[op];
}
