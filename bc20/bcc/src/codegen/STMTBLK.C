/* target: ovr058_C77UNIT */
/* opts: -mm -G -O -Z -p -Y */
/* Role: code generation: parser-to-back-end interface; appends function, scope, jump,
   return and expression blocks to the flow graph only while code generation is enabled.
   Entry points: NEW_LABEL_IF_ENABLED, START_FUNCTION_STATE, FINISH_FUNCTION_STATE,
   APPEND_SCOPE_ENTER_BLOCK, APPEND_SCOPE_EXIT_BLOCK, APPEND_SWITCH_BLOCK,
   SET_SWITCH_INFO_IF_ENABLED, APPEND_JUMP_IF_FALSE_BLOCK (+17 more). Map of all sources:
   docs/SOURCE-MAP.md. */
/* Overview: the calls the statement parsers make to build a function for the back end.
   Each takes front-end trees and source locations and turns them into flow blocks
   (FLOWBLK.C), appending them to the current function's block list with
   APPEND_BLOCK_CHAIN and the current LOOP_NEST_FACTOR as the blocks' loop weight. All of
   them do nothing (and release the expression pool with RESET_EXPR_POOL_ALT) while
   NO_ERRORS_YET is clear, i.e. once an error has stopped code generation. Expressions go
   through LOWER_EXPRESSION (expr/LOWEREXP.C) first, which turns C++ trees into the shapes
   the back end knows.
   A 'record' argument (struct SourceLocation) is a source location: 'file' the file,
   'line' the line (0 for none); together with CURRENT_TOKEN_FILE/LINE it becomes the
   line-mark ops (OP_LINE) at the start of the new block. OPEN_FUNCTION_STATE holds what
   INIT_FUNCTION_STATE returned (always 1) and only says that a function is open.
   The MAKE_* functions return the new block without appending it (the caller places it
   later, e.g. with SPLICE_STATEMENT_CHAIN); the APPEND_* ones append it at once. */
#include <dos.h>
#include "STMTBLK.H"
#include "POOL.H"
#define STORAGE_FLAGS(n) (*(unsigned char far *)MK_FP(STORAGE_POOL_SEG,((n)&0xFFFE)+8))

/* NEW_LABEL_IF_ENABLED: a new label block (NEW_LABEL), or zero while code generation is off. */
unsigned int far pascal NEW_LABEL_IF_ENABLED(void)
{
    return NO_ERRORS_YET ? NEW_LABEL() : 0;
}

/* START_FUNCTION_STATE: opens the back-end state for the function being defined
   (BCC_TREE_SPECIAL): INIT_FUNCTION_STATE with its storage record, return type,
   parameters, calling convention, function flags, code segment and source position. When
   VTABLE_MODE is 3 and the function has a code segment of its own (probably the 'smart'
   -V mode, see cpp/CPPCTOR.C), that segment becomes CODE_SEGMENT_ID first. */
void far pascal START_FUNCTION_STATE(void)
{
    unsigned int type,storage,segment;

    if(NO_ERRORS_YET) {
        type=SYM_W(BCC_TREE_SPECIAL,SYM_TYPE);
        storage=PREPARE_SYMBOL(BCC_TREE_SPECIAL);
        if(VTABLE_MODE==3) {
            segment=(unsigned int)GET_SYMBOL_SEGMENT_HOOK(storage);
            if(segment!=0xFFFF && segment!=CODE_SEGMENT_ID) {
                CODE_SEGMENT_ID=segment;
                CURRENT_SOURCE_FILE=CLONE_NODE_KEEP_SERIAL(CURRENT_SOURCE_FILE);
            }
        }
        OPEN_FUNCTION_STATE=INIT_FUNCTION_STATE(storage,TYPE_W(type,TYPE_TARGET),TYPE_W(type,TYPE_PARAMS),
            TYPE_B(type,TYPE_CALL_CONV),TYPE_B(type,TYPE_FUNC_FLAGS),CODE_SEGMENT_ID,CURRENT_SOURCE_FILE,
            FUNCTION_DEF_LINE,FUNCTION_DEF_POSITION);
        POOL_TRIM((unsigned int far *)&CONTEXT_SEG,100);
    } else OPEN_FUNCTION_STATE=0;
}

/* FINISH_FUNCTION_STATE: closes the function: FINISH_FUNCTION_BLOCKS appends the return
   label and generates the code, with the current token's file and line as the closing
   position. */
void far pascal FINISH_FUNCTION_STATE(void)
{
    if(NO_ERRORS_YET)
        FINISH_FUNCTION_BLOCKS(OPEN_FUNCTION_STATE,CURRENT_TOKEN_FILE,CURRENT_TOKEN_LINE);
}

/* APPEND_SCOPE_ENTER_BLOCK: makes the scope entry block of CURRENT_SCOPE, linked under
   the parent scope's entry block, stores it in SCOPE_ENTER_BLOCK and appends it to the
   function's block list. Zero while code generation is off. */
void far pascal APPEND_SCOPE_ENTER_BLOCK(void)
{
    if(NO_ERRORS_YET) {
        SCOPE_W(CURRENT_SCOPE,SCOPE_ENTER_BLOCK)=NEW_SCOPE_ENTER_BLOCK(CURRENT_SCOPE,SCOPE_W(SCOPE_W(CURRENT_SCOPE,SCOPE_PARENT),SCOPE_ENTER_BLOCK));
        APPEND_BLOCK_CHAIN(OPEN_FUNCTION_STATE,SCOPE_W(CURRENT_SCOPE,SCOPE_ENTER_BLOCK),LOOP_NEST_FACTOR);
    } else SCOPE_W(CURRENT_SCOPE,SCOPE_ENTER_BLOCK)=0;
}

/* APPEND_SCOPE_EXIT_BLOCK: appends the scope exit block that belongs to CURRENT_SCOPE's entry block. */
void far pascal APPEND_SCOPE_EXIT_BLOCK(void)
{
    if(NO_ERRORS_YET)
        APPEND_BLOCK_CHAIN(OPEN_FUNCTION_STATE,NEW_SCOPE_EXIT_BLOCK(SCOPE_W(CURRENT_SCOPE,SCOPE_ENTER_BLOCK)),LOOP_NEST_FACTOR);
}

/* APPEND_SWITCH_BLOCK: switch statement head: a switch block evaluating selector 'selector'
   (NEW_SWITCH_BLOCK). Returns the block, later completed by SET_SWITCH_INFO_IF_ENABLED. */
unsigned int far pascal APPEND_SWITCH_BLOCK(unsigned int selector,struct SourceLocation record)
{
    unsigned int result;

    if(NO_ERRORS_YET) {
        result=NEW_SWITCH_BLOCK(LOWER_EXPRESSION(selector),record.file,record.line,
            CURRENT_TOKEN_FILE,CURRENT_TOKEN_LINE);
        APPEND_BLOCK_CHAIN(OPEN_FUNCTION_STATE,result,LOOP_NEST_FACTOR);
    } else {
        RESET_EXPR_POOL_ALT();
        result=0;
    }
    return result;
}

/* SET_SWITCH_INFO_IF_ENABLED: gives the first switch block of block chain 'chain' its
   default target ('default_label', as an unconditional jump) and its case list
   ('case_list'). */
void far pascal SET_SWITCH_INFO_IF_ENABLED(unsigned int chain,unsigned int default_label,unsigned int case_list)
{
    if(NO_ERRORS_YET) SET_SWITCH_BLOCK_INFO(chain,default_label,case_list);
}

/* APPEND_JUMP_IF_FALSE_BLOCK: appends 'if condition 'condition' is false, jump to label
   block 'label'' (NEW_BRANCH_BLOCK with 0). */
void far pascal APPEND_JUMP_IF_FALSE_BLOCK(unsigned int condition,unsigned int label,struct SourceLocation record)
{
    unsigned int result;

    if(NO_ERRORS_YET) {
        result=NEW_BRANCH_BLOCK(0,LOWER_EXPRESSION(condition),label,record.file,record.line,
            CURRENT_TOKEN_FILE,CURRENT_TOKEN_LINE);
        APPEND_BLOCK_CHAIN(OPEN_FUNCTION_STATE,result,LOOP_NEST_FACTOR);
    } else RESET_EXPR_POOL_ALT();
}

/* MAKE_JUMP_IF_TRUE_BLOCK: returns, without appending, the blocks for 'if condition
   'condition' is true, jump to label block 'label''; line marks only when 'record' has a
   line. */
unsigned int far pascal MAKE_JUMP_IF_TRUE_BLOCK(unsigned int condition,unsigned int label,struct SourceLocation record)
{
    unsigned int converted;

    if(NO_ERRORS_YET) {
        converted=LOWER_EXPRESSION(condition);
        return record.line ?
            NEW_BRANCH_BLOCK(1,converted,label,record.file,record.line,
                CURRENT_TOKEN_FILE,CURRENT_TOKEN_LINE) :
            NEW_BRANCH_BLOCK(1,converted,label,0,0,0,0);
    } else RESET_EXPR_POOL_ALT();
    return 0;
}

/* APPEND_JUMP_IF_TRUE_BLOCK: the same, appended at once. */
void far pascal APPEND_JUMP_IF_TRUE_BLOCK(unsigned int condition,unsigned int label,struct SourceLocation record)
{
    unsigned int result;

    if(NO_ERRORS_YET) {
        result=NEW_BRANCH_BLOCK(1,LOWER_EXPRESSION(condition),label,record.file,record.line,
            CURRENT_TOKEN_FILE,CURRENT_TOKEN_LINE);
        APPEND_BLOCK_CHAIN(OPEN_FUNCTION_STATE,result,LOOP_NEST_FACTOR);
    } else RESET_EXPR_POOL_ALT();
}

/* APPEND_JUMP_BLOCK: appends an unconditional jump to label block 'label' (goto, break,
   continue), with 'record' as both line marks. */
void far pascal APPEND_JUMP_BLOCK(unsigned int label,struct SourceLocation record)
{
    unsigned int result;

    if(NO_ERRORS_YET) {
        result=NEW_JUMP_BLOCK(label,record.file,record.line,
            record.file,record.line);
        APPEND_BLOCK_CHAIN(OPEN_FUNCTION_STATE,result,LOOP_NEST_FACTOR);
    }
}

/* MAKE_EXPRESSION_BLOCK: returns, without appending, a block evaluating expression 'node'
   for its side effects (0 when 'node' is 0). */
unsigned int far pascal MAKE_EXPRESSION_BLOCK(unsigned int node,struct SourceLocation record)
{
    unsigned int converted;

    if(NO_ERRORS_YET && node) {
        converted=LOWER_EXPRESSION(node);
        return record.line ?
            NEW_EXPRESSION_BLOCK(converted,record.file,record.line,
                CURRENT_TOKEN_FILE,CURRENT_TOKEN_LINE) :
            NEW_EXPRESSION_BLOCK(converted,0,0,0,0);
    } else RESET_EXPR_POOL_ALT();
    return 0;
}

/* APPEND_EXPRESSION_BLOCK: the same, appended at once. */
void far pascal APPEND_EXPRESSION_BLOCK(unsigned int node,struct SourceLocation record)
{
    unsigned int result;

    if(NO_ERRORS_YET && node) {
        result=NEW_EXPRESSION_BLOCK(LOWER_EXPRESSION(node),record.file,record.line,
            CURRENT_TOKEN_FILE,CURRENT_TOKEN_LINE);
        APPEND_BLOCK_CHAIN(OPEN_FUNCTION_STATE,result,LOOP_NEST_FACTOR);
    } else RESET_EXPR_POOL_ALT();
}

/* SPLICE_STATEMENT_CHAIN: inserts the block chain 'chain' (made earlier by a MAKE_*
   function) after block 'parent' (SPLICE_BLOCK_CHAIN); probably used where the parser
   makes code before it knows where it goes, such as a for loop's step expression. */
void far pascal SPLICE_STATEMENT_CHAIN(unsigned int chain,unsigned int parent)
{
    if(NO_ERRORS_YET) SPLICE_BLOCK_CHAIN(parent,chain,LOOP_NEST_FACTOR);
}

/* MAKE_RETURN_JUMP_BLOCK: 'return node;': analyses and simplifies 'node' (always, so
   errors are found even when no code is made), then returns, without appending, a block
   loading the return value followed by a jump to FUNCTION_RETURN_LABEL. */
unsigned int far pascal MAKE_RETURN_JUMP_BLOCK(unsigned int node,struct SourceLocation record)
{
    unsigned int converted;

    node=SIMPLIFY_EXPRESSION(ANALYZE_AND_DECAY(node,VOID_TYPE),(unsigned char)0);
    if(NO_ERRORS_YET) {
        converted=LOWER_EXPRESSION(node);
        return record.line ?
            NEW_RETURN_JUMP_BLOCK(converted,record.file,record.line,
                CURRENT_TOKEN_FILE,CURRENT_TOKEN_LINE) :
            NEW_RETURN_JUMP_BLOCK(converted,0,0,0,0);
    } else return 0;
}

/* APPEND_RETURN_JUMP_BLOCK: the same for an already analysed 'node', appended at once. */
void far pascal APPEND_RETURN_JUMP_BLOCK(unsigned int node,struct SourceLocation record)
{
#ifdef TC101
    register unsigned int result;

    node=SIMPLIFY_EXPRESSION(ANALYZE_AND_DECAY(node,VOID_TYPE),(unsigned char)0);
#else
    unsigned int result;

#endif
    if(NO_ERRORS_YET) {
        result=NEW_RETURN_JUMP_BLOCK(LOWER_EXPRESSION(node),record.file,record.line,
            CURRENT_TOKEN_FILE,CURRENT_TOKEN_LINE);
        APPEND_BLOCK_CHAIN(OPEN_FUNCTION_STATE,result,LOOP_NEST_FACTOR);
    } else RESET_EXPR_POOL_ALT();
}

/* APPEND_BLOCK_IF_NONZERO: appends block (chain) 'block' when it is not 0. */
void far pascal APPEND_BLOCK_IF_NONZERO(unsigned int block)
{
    if(NO_ERRORS_YET && block) APPEND_BLOCK_CHAIN(OPEN_FUNCTION_STATE,block,LOOP_NEST_FACTOR);
}

/* APPEND_BLOCK_AND_MARK: appends block 'block' and sets its CNODE_FLAGS bit 1
   (SET_BLOCK_1C_FLAG_1). */
void far pascal APPEND_BLOCK_AND_MARK(unsigned int block)
{
    if(NO_ERRORS_YET) {
        APPEND_BLOCK_CHAIN(OPEN_FUNCTION_STATE,block,LOOP_NEST_FACTOR);
        SET_BLOCK_1C_FLAG_1(block);
    }
}

/* APPEND_ANALYZED_EXPRESSION: expression statement: analyses and simplifies 'node' as a
   void expression (always), then appends a block for it unless nothing is left. */
void far pascal APPEND_ANALYZED_EXPRESSION(unsigned int node)
{
    unsigned int result;

    node=SIMPLIFY_EXPRESSION(ANALYZE_AND_DECAY(node,VOID_TYPE),(unsigned char)1);
    if(NO_ERRORS_YET && node && EXPR_W(node,EXPR_OP)) {
        result=NEW_EXPRESSION_BLOCK(LOWER_EXPRESSION(node),0,0,0,0);
        APPEND_BLOCK_CHAIN(OPEN_FUNCTION_STATE,result,LOOP_NEST_FACTOR);
    } else RESET_EXPR_POOL_ALT();
}

/* REGISTER_SYMBOL_VARIABLE: links 'symbol''s storage record to a new variable-table
   entry (FIND_OR_ADD_VARIABLE, with the record's flag byte as flags), or to none while
   code generation is off. */
void far pascal REGISTER_SYMBOL_VARIABLE(unsigned int symbol)
{
    unsigned int storage;

    storage=PREPARE_SYMBOL(symbol);
    SET_SYMBOL_VARIABLE_HOOK(storage,NO_ERRORS_YET ?
        FIND_OR_ADD_VARIABLE(storage,TYPE_B(SYM_W(symbol,SYM_TYPE),TYPE_KIND),STORAGE_FLAGS(storage)) : 0);
}

/* SELECT_SYMBOL_STREAM: before the initialiser of static 'symbol' is emitted: switches
   output to the symbol's segment (STREAM_HOOK), word-aligns when the object is bigger
   than a byte and BCC_PACK_FLAG is set, and defines the symbol at the current position.
   Returns the previous segment for SET_STREAM to restore. */
#ifdef TC101
unsigned int far pascal SELECT_SYMBOL_STREAM(unsigned int symbol)
#else
unsigned int far pascal SELECT_SYMBOL_STREAM(register unsigned int symbol)
#endif
{
#ifdef TC101
    register unsigned int storage;
    unsigned int previous;
#else
    unsigned int storage;
    register unsigned int previous;
#endif

    if(NO_ERRORS_YET) {
        storage=PREPARE_SYMBOL(symbol);
        previous=STREAM_HOOK((unsigned int)GET_SYMBOL_SEGMENT_HOOK(storage));
        if(TYPE_SIZE(SYM_W(symbol,SYM_TYPE))>1L && BCC_PACK_FLAG) ALIGN_OUTPUT_HOOK(2);
        DEFINE_SYMBOL_HERE_HOOK(storage);
    } else previous=0;
    return previous;
}

/* SET_STREAM: switches output to segment 'segment' (STREAM_HOOK). */
void far pascal SET_STREAM(unsigned int segment)
{
    if(NO_ERRORS_YET) STREAM_HOOK(segment);
}

#ifdef TC101
extern void (far pascal *RESERVE_BYTES_HOOK)(unsigned int);
#endif
/* EMIT_ZERO_BYTES: emits 'count' zero bytes to the current output; cpp/CPPINIT.C uses it
   to fill uninitialised parts of data. */
void far pascal EMIT_ZERO_BYTES(unsigned int count)
{
#ifdef TC101
    if(NO_ERRORS_YET) RESERVE_BYTES_HOOK(count);
#else
    unsigned int index;

    if(NO_ERRORS_YET) {
        index=0;
        while(index<count) {
            BYTE_HOOK((unsigned char)0);
            ++index;
        }
    }
#endif
}

/* EMIT_CONST_INIT_VALUE: emits constant initialiser 'node' through EMIT_INITIALIZER_VALUE
   (INITDATA.C) to the current output. */
void far pascal EMIT_CONST_INIT_VALUE(unsigned int node)
{
    if(NO_ERRORS_YET && node) EMIT_INITIALIZER_VALUE_FAR(LOWER_EXPRESSION(node),0);
    else RESET_EXPR_POOL_ALT();
}

/* EMIT_BYTE_IF_ENABLED: emits one byte to the current output. */
void far pascal EMIT_BYTE_IF_ENABLED(unsigned char code)
{
    if(NO_ERRORS_YET) BYTE_HOOK(code);
    else RESET_EXPR_POOL_ALT();
}
