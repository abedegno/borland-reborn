/* target: ovr152_C209UNIT */
/* Role: switch lowering (compare tree, table scan, jump table). Entry points: LOWER_SWITCH,
   EMIT_SWITCH_TABLES. Map of all sources: docs/SOURCE-MAP.md. */
/* opts: -mm -G -O -Z -p -Y */
/* Overview: switch statements. The parser leaves one switch block (BLOCK_SWITCH,
   FLOWBLK.C NEW_SWITCH_BLOCK) per switch: the selector's ops (CNODE_SWITCH_LOW_OP, and
   CNODE_SWITCH_HIGH_OP for a long selector, BLOCKF_LONG_SWITCH), its case list
   (CNODE_CASE_LIST: CASE_ENTRY_POOL_SEG entries sorted by value, SWCASE_*), and the
   default target (CNODE_TARGET). LOWER_SWITCH (called for each one by LOWER_SWITCHES,
   CGDRIVER.C) replaces it by ordinary blocks in one of three shapes:
   - a compare tree (LOWER_SWITCH_COMPARES): a binary search on the case values, with
     short linear runs of compares at the leaves;
   - a jump table (LOWER_SWITCH_JUMP_TABLE), used inside the compare tree for a run of
     cases dense enough (span at most three times the count): subtract the first value,
     check the range, then jump through a table of labels indexed by BX;
   - a table scan (LOWER_SWITCH_TABLE_SCAN) for long selectors and for sparse switches
     with four or more cases when not optimising for speed: a loop compares the selector
     with a table of case values and jumps through the matching entry of a label table.
   The tables themselves are emitted after the function (EMIT_SWITCH_TABLES, called by
   GENERATE_FUNCTION_CODE after the epilogue) from table records: flow blocks reused as
   records (CNODE_KIND is SWITCH_VALUE_TABLE or SWITCH_JUMP_TABLE; CNODE_CASE_LIST the
   first case, CNODE_CASE_COUNT the number of cases) linked through CNODE_NEXT on
   SWITCH_TABLE_LIST.
   LOWER_SWITCH gives every long selector to the table scan, so the branches for a long
   selector in LOWER_SWITCH_COMPARES and LOWER_SWITCH_JUMP_TABLE are never reached. */
#include "VERSION.H"
#include <dos.h>
#include "DATA.H"
#include "OPCODE.H"
#include "POOL.H"

/* CNODE_KIND of a table record */
#define SWITCH_VALUE_TABLE 1    /* case values, then a label for each: a table scan */
#define SWITCH_JUMP_TABLE  2    /* a label for each value from the first to the last case */


extern unsigned int FLOW_BLOCK_POOL_SEG;

/* ADD_SWITCH_TABLE: pushes table record 'record' on SWITCH_TABLE_LIST (linked through
   CNODE_NEXT). */
static void near pascal ADD_SWITCH_TABLE(unsigned int record)
{
    ((unsigned int far *)MK_FP(FLOW_BLOCK_POOL_SEG, record))[CNODE_NEXT/2] = SWITCH_TABLE_LIST;
    SWITCH_TABLE_LIST = record;
}


static void near pascal LOWER_SWITCH_TABLE_SCAN(register unsigned int node, int count, unsigned int first_case);
static void near pascal LOWER_SWITCH_COMPARES(unsigned int node, int count, unsigned int case_entry, unsigned int out);
extern unsigned char OPTION_OPTIMIZE_SPEED;
extern unsigned int far pascal NEW_BLOCK(void);
extern void far pascal SPLICE_BLOCK_CHAIN(unsigned int,unsigned int,unsigned int);
extern unsigned int far pascal NEW_CODE_NODE(unsigned int,unsigned char,unsigned int,unsigned int);

/* LOWER_SWITCH: lowers switch block 'node' (see the overview for the choice of shape).
   Without cases it just becomes a code block (selector evaluated, then the default jump
   stays). For a compare tree, the selector is copied into fresh ops in a new block,
   SWITCH_SELECTOR_UNSIGNED records an unsigned selector (BLOCKF_UNSIGNED_SWITCH) for the
   signed or unsigned comparisons, and the compare blocks are spliced in after 'node',
   which becomes a plain block without a jump. low_expr and high_expr lie next to each
   other and are read and written as one long, the two selector ops of the block. */
void far pascal LOWER_SWITCH(register unsigned int node)
{
#ifdef TC101
    unsigned int first_case;
    REGISTER_NOT_TC unsigned int entry;
    int count;
    unsigned int high_expr,low_expr,compare_block;
#else
    register unsigned int entry;
    unsigned int count,high_expr,low_expr,compare_block,first_case;
#endif
        first_case=CNODE_W(node,CNODE_CASE_LIST);
    if (first_case==0) {
        CNODE_W(node,CNODE_KIND)=BLOCK_CODE;
        return;
    }
    for (count=1,entry=first_case; (SWCASE_W(entry,SWCASE_NEXT));
         ++count,entry=SWCASE_W(entry,SWCASE_NEXT)) ;
    if (CNODE_W(node,CNODE_FLAGS)&BLOCKF_LONG_SWITCH)  {
    LOWER_SWITCH_TABLE_SCAN(node,count,first_case);
    return;
    }
#ifdef TC101
    if (count*3UL<SWCASE_L(entry,SWCASE_VALUE)-SWCASE_L(first_case,SWCASE_VALUE) && OPTION_OPTIMIZE_SPEED==0 && count>=4) goto simple;
#else
    if (SWCASE_W(entry,SWCASE_VALUE)-SWCASE_W(first_case,SWCASE_VALUE)>count*3 && OPTION_OPTIMIZE_SPEED==0 && count>=4) goto simple;
#endif
    compare_block=NEW_BLOCK();
    *(unsigned long near *)&low_expr=*(unsigned long far *)MK_FP(FLOW_BLOCK_POOL_SEG,node+CNODE_SWITCH_LOW_OP);
    low_expr=NEW_CODE_NODE(OP_COPY_W_SAME,0,low_expr,0);
    if (high_expr) high_expr=NEW_CODE_NODE(OP_COPY_W_SAME,0,high_expr,0);
    CNODE_W(compare_block,CNODE_OP_COUNT)=CODE_OP_NEXT_INDEX-CNODE_W(compare_block,CNODE_FIRST_OP);
    *(unsigned long far *)MK_FP(FLOW_BLOCK_POOL_SEG,node+CNODE_SWITCH_LOW_OP)=*(unsigned long near *)&low_expr;
    SWITCH_SELECTOR_UNSIGNED=CNODE_W(node,CNODE_FLAGS)&BLOCKF_UNSIGNED_SWITCH;
    LOWER_SWITCH_COMPARES(node,count,first_case,compare_block);
    CNODE_W(node,CNODE_KIND)=BLOCK_CODE;
    CNODE_W(node,CNODE_JUMP_KIND)=JUMP_NONE;
    CNODE_W(node,CNODE_TARGET)=0;
    SPLICE_BLOCK_CHAIN(node,compare_block,CNODE_W(node,CNODE_LOOP_WEIGHT));
    return;
simple:
    LOWER_SWITCH_TABLE_SCAN(node,count,first_case);
}


extern unsigned int far pascal FIND_OR_ADD_VARIABLE(unsigned int, unsigned char, unsigned char);
extern unsigned int far pascal NEW_PLAIN_CODE_NODE(unsigned int, unsigned int, unsigned int);
extern unsigned int far pascal NEW_CONSTANT_NODE(unsigned int, long);
extern void far pascal JOIN_BLOCK_CHAINS(unsigned int, unsigned int);
extern unsigned int far pascal NEW_JUMP_BLOCK(unsigned int, unsigned int, unsigned int, unsigned int, unsigned int);
#define LOW(v) (((volatile unsigned int near *)&(v))[0])
#define HIGH(v) (((volatile unsigned int near *)&(v))[1])

/* LOWER_SWITCH_TABLE_SCAN: table-scan lowering of switch block 'node' with 'count' cases
   starting at case entry 'first_case'. Builds a value-table record, stores the selector
   in a new temporary (unsigned int, or unsigned long with two stores), and makes: a
   setup block (OP_TO_BX_CX with the case count into CX, and OP_SWITCH_TABLE, the table
   address into BX); a loop block comparing the selector with CS:[BX] (for a long
   selector the high word is compared with CS:[BX+count*2] as well) and jumping to the
   dispatch block on a match; a step block (ADD BX,2, then LOOP back to the loop block);
   a jump to the default label, made a BLOCK_SWITCH block with the case list, probably so
   later passes still see the case targets as used; and the dispatch block, one
   OP_SWITCH_JUMP that jumps through the label part of the table (offset count*2, or
   count*4 for longs, from BX). */
static void near pascal LOWER_SWITCH_TABLE_SCAN(register unsigned int node, int count, unsigned int first_case)
{
    unsigned int setup_block,jump_block,dispatch_block,step_block,default_label,temp_expr,high_offset;
    unsigned long selector_ops;
    unsigned int selector_var;
    int table_record;
    register unsigned int loop_block;
    table_record = NEW_BLOCK();
    CNODE_W(table_record,CNODE_KIND) = SWITCH_VALUE_TABLE;
    CNODE_W(table_record,CNODE_CASE_LIST) = first_case;
    CNODE_W(table_record,CNODE_FLAGS) = CNODE_W(node,CNODE_FLAGS);
    CNODE_W(table_record,CNODE_CASE_COUNT) = count;
    ADD_SWITCH_TABLE(table_record);
    selector_ops = *((unsigned long far *)MK_FP(FLOW_BLOCK_POOL_SEG,node+CNODE_SWITCH_LOW_OP));
    selector_var = FIND_OR_ADD_VARIABLE(0,(CNODE_W(node,CNODE_FLAGS)&BLOCKF_LONG_SWITCH) ? TK_ULONG : TK_UINT,0);
    setup_block = NEW_BLOCK();
    temp_expr = NEW_PLAIN_CODE_NODE(OP_VAR_W,selector_var,0);
    NEW_CODE_NODE(OP_MOV_W,COPF_ASSIGN,temp_expr,LOW(selector_ops));
    if (CNODE_W(node,CNODE_FLAGS)&BLOCKF_LONG_SWITCH) {
        temp_expr = NEW_PLAIN_CODE_NODE(OP_VAR_W,selector_var,2);
        NEW_CODE_NODE(OP_MOV_W,COPF_ASSIGN,temp_expr,HIGH(selector_ops));
    }
    NEW_CODE_NODE(OP_TO_BX_CX,0,0,NEW_CONSTANT_NODE(OP_CONST_W,(long)count));
    NEW_CONSTANT_NODE(OP_SWITCH_TABLE,(long)table_record);
    CNODE_W(setup_block,CNODE_OP_COUNT) = CODE_OP_NEXT_INDEX - CNODE_W(setup_block,CNODE_FIRST_OP);
    CNODE_W(setup_block,CNODE_KIND) = BLOCK_CODE;
    CNODE_W(setup_block,CNODE_JUMP_KIND) = JUMP_JMP;
    CNODE_W(setup_block,CNODE_TARGET) = 0;
    CNODE_W(node,CNODE_JUMP_KIND) = JUMP_NONE;
    default_label = CNODE_W(node,CNODE_TARGET);
    CNODE_W(node,CNODE_TARGET) = 0;
    CNODE_W(node,CNODE_KIND) = BLOCK_CODE;
    loop_block = NEW_BLOCK();
    dispatch_block = NEW_BLOCK();
    temp_expr = NEW_CODE_NODE(OP_MEM_W,0,NEW_CODE_NODE(OP_REG_W,0,REG_BX,0),NEW_CODE_NODE(OP_REG_W,0,REG_CS,0));
    NEW_CODE_NODE(OP_CMP_W,0,temp_expr,NEW_PLAIN_CODE_NODE(OP_VAR_W,selector_var,0));
    CNODE_W(loop_block,CNODE_OP_COUNT) = CODE_OP_NEXT_INDEX - CNODE_W(loop_block,CNODE_FIRST_OP);
    if ((CNODE_W(node,CNODE_FLAGS)&BLOCKF_LONG_SWITCH)==0) {
        CNODE_W(loop_block,CNODE_JUMP_KIND) = JUMP_JE;
        CNODE_W(loop_block,CNODE_TARGET) = dispatch_block;
        step_block = NEW_BLOCK();
    } else {
        CNODE_W(loop_block,CNODE_JUMP_KIND) = JUMP_JNE;
        jump_block = NEW_BLOCK();
        high_offset = NEW_CODE_NODE(OP_ADD_W,0,NEW_CODE_NODE(OP_REG_W,0,REG_BX,0),NEW_CONSTANT_NODE(OP_CONST_W,(long)(count*2)));
        temp_expr = NEW_CODE_NODE(OP_MEM_W,0,high_offset,NEW_CODE_NODE(OP_REG_W,0,REG_CS,0));
        NEW_CODE_NODE(OP_CMP_W,0,temp_expr,NEW_PLAIN_CODE_NODE(OP_VAR_W,selector_var,2));
        CNODE_W(jump_block,CNODE_JUMP_KIND) = JUMP_JE;
        CNODE_W(jump_block,CNODE_TARGET) = dispatch_block;
        CNODE_W(jump_block,CNODE_OP_COUNT) = CODE_OP_NEXT_INDEX - CNODE_W(jump_block,CNODE_FIRST_OP);
        JOIN_BLOCK_CHAINS(loop_block,jump_block);
        step_block = NEW_BLOCK();
        CNODE_W(loop_block,CNODE_TARGET) = step_block;
    }
    temp_expr = NEW_CODE_NODE(OP_REG_W,0,REG_BX,0);
    NEW_CODE_NODE(OP_ADD_W,COPF_ASSIGN,temp_expr,NEW_CONSTANT_NODE(OP_CONST_W,2L));
    CNODE_W(step_block,CNODE_JUMP_KIND) = JUMP_LOOP;
    CNODE_W(step_block,CNODE_TARGET) = loop_block;
    CNODE_W(step_block,CNODE_OP_COUNT) = CODE_OP_NEXT_INDEX - CNODE_W(step_block,CNODE_FIRST_OP);
    JOIN_BLOCK_CHAINS(loop_block,step_block);
    jump_block = NEW_JUMP_BLOCK(default_label,0,0,0,0);
    CNODE_W(jump_block,CNODE_KIND) = BLOCK_SWITCH;
    CNODE_W(jump_block,CNODE_CASE_LIST) = first_case;
    JOIN_BLOCK_CHAINS(loop_block,jump_block);
    CNODE_W(dispatch_block,CNODE_FIRST_OP) = CODE_OP_NEXT_INDEX;
    NEW_CONSTANT_NODE(OP_SWITCH_JUMP,(long)((CNODE_W(node,CNODE_FLAGS)&BLOCKF_LONG_SWITCH) ? count*4 : count*2));
    CNODE_W(dispatch_block,CNODE_OP_COUNT) = 1;
    JOIN_BLOCK_CHAINS(loop_block,dispatch_block);
    JOIN_BLOCK_CHAINS(setup_block,loop_block);
    SPLICE_BLOCK_CHAIN(node,setup_block,CNODE_W(node,CNODE_LOOP_WEIGHT));
    CNODE_W(setup_block,CNODE_JUMP_KIND) = JUMP_NONE;
}
#undef LOW
#undef HIGH


static unsigned int near pascal LOWER_SWITCH_JUMP_TABLE(unsigned int node, unsigned int count, unsigned int first_case, unsigned int last_case);

/* LOWER_SWITCH_COMPARES: appends to block chain 'out' the compares for 'count' cases of
   switch block 'node' starting at case entry 'case_entry'. Up to three
   cases: compare and jump-if-equal for each (a long selector first skips on a different
   high word), then jump to the default. More cases: find the middle case and the span of
   values; if dense enough, hand the run to LOWER_SWITCH_JUMP_TABLE (with fresh copies of
   the selector ops, put back afterwards); otherwise test the middle value (jump if equal
   to its target), jump to the upper half when greater (JG, or JA when unsigned), do
   the lower half recursively, and loop on the upper half. */
static void near pascal LOWER_SWITCH_COMPARES(unsigned int node, int count, register unsigned int case_entry, unsigned int out)
{
    register unsigned int block;
#ifdef TC101
    unsigned int last_case,mid_case,lower_count,span,high_copy,low_copy,default_block,branch_block,skip_block,high_expr,low_expr;
#else
    unsigned int high_expr,low_expr,last_case,mid_case,span,lower_count,high_copy,low_copy,default_block,branch_block,skip_block;
#endif
        *(unsigned long near *)&low_expr = *(unsigned long far *)MK_FP(FLOW_BLOCK_POOL_SEG,node+CNODE_SWITCH_LOW_OP);
    for (;;) {
        if (count <= 3) {
            for (lower_count=0; (int)lower_count < count;) {
                if (high_expr) {
                    skip_block = NEW_BLOCK();
                    block = NEW_BLOCK();
                    NEW_CODE_NODE(OP_CMP_W,0,high_expr,NEW_CONSTANT_NODE(OP_CONST_W,(long)(int)*((unsigned int far *)MK_FP(CASE_ENTRY_POOL_SEG,case_entry+SWCASE_VALUE_HIGH))));
                    CNODE_W(block,CNODE_OP_COUNT) = CODE_OP_NEXT_INDEX-CNODE_W(block,CNODE_FIRST_OP);
                    CNODE_W(block,CNODE_JUMP_KIND) = JUMP_JNE;
                    CNODE_W(block,CNODE_TARGET) = skip_block;
                    JOIN_BLOCK_CHAINS(out,block);
                }
                block = NEW_BLOCK();
                NEW_CODE_NODE(OP_CMP_W,0,low_expr,NEW_CONSTANT_NODE(OP_CONST_W,*((long far *)MK_FP(CASE_ENTRY_POOL_SEG,case_entry+SWCASE_VALUE))));
                CNODE_W(block,CNODE_OP_COUNT) = CODE_OP_NEXT_INDEX-CNODE_W(block,CNODE_FIRST_OP);
                CNODE_W(block,CNODE_JUMP_KIND) = JUMP_JE;
                CNODE_W(block,CNODE_TARGET) = SWCASE_W(case_entry,SWCASE_TARGET);
                JOIN_BLOCK_CHAINS(out,block);
                if (high_expr) JOIN_BLOCK_CHAINS(out,skip_block);
                ++lower_count;
                case_entry = SWCASE_W(case_entry,SWCASE_NEXT);
            }
            default_block = NEW_JUMP_BLOCK(CNODE_W(node,CNODE_TARGET),0,0,0,0);
            JOIN_BLOCK_CHAINS(out,default_block);
            break;
        }
        lower_count = (unsigned int)count >> 1;
        last_case = case_entry;
#ifdef TC101
        for (span=1; (int)span<count;) {
#else
        for (span=1; span<(unsigned int)count;) {
#endif
            if (span-1 == lower_count) mid_case = last_case;
            ++span;
            last_case = SWCASE_W(last_case,SWCASE_NEXT);
        }
        span = SWCASE_W(last_case,SWCASE_VALUE)-SWCASE_W(case_entry,SWCASE_VALUE);
        if ((unsigned int)(count*3) >= span) {
            block = NEW_BLOCK();
            low_copy = NEW_CODE_NODE(OP_COPY_W_SAME,0,low_expr,0);
            if (high_expr) high_copy = NEW_CODE_NODE(OP_COPY_W_SAME,0,high_expr,0);
            else high_copy = 0;
            *(unsigned long far *)MK_FP(FLOW_BLOCK_POOL_SEG,node+CNODE_SWITCH_LOW_OP) = *(unsigned long near *)&low_copy;
            CNODE_W(block,CNODE_OP_COUNT) = CODE_OP_NEXT_INDEX-CNODE_W(block,CNODE_FIRST_OP);
            JOIN_BLOCK_CHAINS(out,block);
            block = LOWER_SWITCH_JUMP_TABLE(node,count,case_entry,last_case);
            *(unsigned long far *)MK_FP(FLOW_BLOCK_POOL_SEG,node+CNODE_SWITCH_LOW_OP) = *(unsigned long near *)&low_expr;
            JOIN_BLOCK_CHAINS(out,block);
            break;
        }
        block = NEW_BLOCK();
        NEW_CODE_NODE(OP_CMP_W,0,low_expr,NEW_CONSTANT_NODE(OP_CONST_W,*((long far *)MK_FP(CASE_ENTRY_POOL_SEG,mid_case+SWCASE_VALUE))));
        CNODE_W(block,CNODE_JUMP_KIND) = JUMP_JE;
        CNODE_W(block,CNODE_TARGET) = SWCASE_W(mid_case,SWCASE_TARGET);
        CNODE_W(block,CNODE_OP_COUNT) = CODE_OP_NEXT_INDEX-CNODE_W(block,CNODE_FIRST_OP);
        branch_block = NEW_BLOCK();
        skip_block = NEW_BLOCK();
        if (SWITCH_SELECTOR_UNSIGNED) {
            CNODE_W(branch_block,CNODE_JUMP_KIND) = JUMP_JA;
        } else {
            CNODE_W(branch_block,CNODE_JUMP_KIND) = JUMP_JG;
        }
        CNODE_W(branch_block,CNODE_TARGET) = skip_block;
        JOIN_BLOCK_CHAINS(block,branch_block);
        JOIN_BLOCK_CHAINS(out,block);
        LOWER_SWITCH_COMPARES(node,lower_count,case_entry,out);
        JOIN_BLOCK_CHAINS(out,skip_block);
        count -= (int)(lower_count+1);
        case_entry = SWCASE_W(mid_case,SWCASE_NEXT);
    }
}


#define LOW(v) (((volatile unsigned int near *)&(v))[0])
#define HIGH(v) (((volatile unsigned int near *)&(v))[1])

/* LOWER_SWITCH_JUMP_TABLE: jump-table lowering of the 'count' cases from case entry
   'first_case' to 'last_case' of switch block 'node'; returns the first block made. The
   selector minus the first case value is checked (for a long selector the high word must
   become 0, else jump to the default), loaded into BX and compared with the last value
   minus the first (jump to the default when above). The dispatch block is a switch block
   with CNODE_FLAGS 2, whose code EMIT_FUNCTION_BODY makes (SHL BX,1 and the jump through
   the table record kept in CNODE_SWITCH_TABLE), with the default as its jump for the
   flow passes. The case list is cut after 'last_case' (SWCASE_NEXT set to 0). */
static unsigned int near pascal LOWER_SWITCH_JUMP_TABLE(unsigned int node, unsigned int count,
                                     unsigned int first_case, unsigned int last_case)
{
#ifdef TC101
    unsigned int constant,low_constant;
    unsigned long selector_ops;
    unsigned int table_record,head_block;
#else
    unsigned int constant,low_constant,table_record,head_block;
    unsigned long selector_ops;
#endif
    register unsigned int cur;
    head_block = NEW_BLOCK();
    selector_ops = *((unsigned long far *)MK_FP(FLOW_BLOCK_POOL_SEG,node+CNODE_SWITCH_LOW_OP));
    if (CNODE_W(node,CNODE_FLAGS)&BLOCKF_LONG_SWITCH) {
        if (SWCASE_L(first_case,SWCASE_VALUE)) {
            constant = NEW_CONSTANT_NODE(OP_CONST_W,(long)(int)SWCASE_W(first_case,SWCASE_VALUE_HIGH));
            low_constant = NEW_CONSTANT_NODE(OP_CONST_W,SWCASE_L(first_case,SWCASE_VALUE));
            HIGH(selector_ops) = NEW_CODE_NODE(OP_SUB_W,0,HIGH(selector_ops),constant);
            LOW(selector_ops) = NEW_CODE_NODE(OP_SBB_W,0,LOW(selector_ops),low_constant);
        }
        constant = HIGH(selector_ops);
        NEW_CODE_NODE(OP_OR_W,0,constant,constant);
        CNODE_W(head_block,CNODE_OP_COUNT) = CODE_OP_NEXT_INDEX - CNODE_W(head_block,CNODE_FIRST_OP);
        CNODE_W(head_block,CNODE_JUMP_KIND) = JUMP_JNE;
        CNODE_W(head_block,CNODE_TARGET) = CNODE_W(node,CNODE_TARGET);
        cur = NEW_BLOCK();
    } else {
        if (SWCASE_L(first_case,SWCASE_VALUE)) {
            constant = NEW_CONSTANT_NODE(OP_CONST_W,SWCASE_L(first_case,SWCASE_VALUE));
            LOW(selector_ops) = NEW_CODE_NODE(OP_SUB_W,0,LOW(selector_ops),constant);
        }
        cur = head_block;
    }
    NEW_CODE_NODE(OP_TO_BX_CX,0,LOW(selector_ops),0);
    LOW(selector_ops) = NEW_CODE_NODE(OP_REG_W,0,REG_BX,0);
    constant = NEW_CONSTANT_NODE(OP_CONST_W,SWCASE_L(last_case,SWCASE_VALUE)-SWCASE_L(first_case,SWCASE_VALUE));
    NEW_CODE_NODE(OP_CMP_W,0,LOW(selector_ops),constant);
    CNODE_W(cur,CNODE_JUMP_KIND) = JUMP_JA;
    CNODE_W(cur,CNODE_OP_COUNT) = CODE_OP_NEXT_INDEX - CNODE_W(cur,CNODE_FIRST_OP);
    CNODE_W(cur,CNODE_TARGET) = CNODE_W(node,CNODE_TARGET);
    if (cur != head_block) JOIN_BLOCK_CHAINS(head_block,cur);
    cur = NEW_BLOCK();
    CNODE_W(cur,CNODE_KIND) = BLOCK_SWITCH;
    CNODE_W(cur,CNODE_CASE_LIST) = first_case;
    SWCASE_W(last_case,SWCASE_NEXT) = 0;
    CNODE_W(cur,CNODE_OP_COUNT) = CODE_OP_NEXT_INDEX - CNODE_W(cur,CNODE_FIRST_OP);
    CNODE_W(cur,CNODE_FLAGS) = 2;
    CNODE_W(cur,CNODE_JUMP_KIND) = JUMP_JMP;
    CNODE_W(cur,CNODE_TARGET) = CNODE_W(node,CNODE_TARGET);
    JOIN_BLOCK_CHAINS(head_block,cur);
    table_record = NEW_BLOCK();
    CNODE_W(table_record,CNODE_KIND) = SWITCH_JUMP_TABLE;
    CNODE_W(table_record,CNODE_CASE_LIST) = first_case;
    CNODE_W(table_record,CNODE_CASE_COUNT) = count;
    CNODE_W(table_record,CNODE_TARGET) = CNODE_W(node,CNODE_TARGET);
    ADD_SWITCH_TABLE(table_record);
    CNODE_W(cur,CNODE_SWITCH_TABLE) = table_record;
    return head_block;
}
#undef LOW
#undef HIGH


extern unsigned char BCC_PACK_FLAG;
extern void (far pascal *ALIGN_OUTPUT_HOOK)(unsigned int);
extern void (far pascal *DEFINE_NODE_LABEL_HOOK)(unsigned int);
extern void (far pascal *EMIT_LABEL_WORD_HOOK)(unsigned int);
extern void (far pascal *BYTE_HOOK)(unsigned char);
#define VALUE_AT(r) (*((unsigned long far *)MK_FP(CASE_ENTRY_POOL_SEG, (r)+SWCASE_VALUE)))

/* EMIT_SWITCH_VALUE_TABLE: emits the value table of a table-scan switch at the current
   position: word-aligned when BCC_PACK_FLAG is set, labelled with the record, then the
   low words of all case values, the high words for a long switch, then one label word
   per case target. */
static void near pascal EMIT_SWITCH_VALUE_TABLE(unsigned int node)
{
#ifdef TC101
    int count;
    unsigned int head;
    unsigned long value;
#else
    unsigned long value;
    unsigned int head;
    int count;
#endif
    register unsigned int item;
    register int index;

    head = CNODE_W(node, CNODE_CASE_LIST);
    count = CNODE_W(node, CNODE_CASE_COUNT);
    if (BCC_PACK_FLAG)
        ALIGN_OUTPUT_HOOK(2);
    DEFINE_NODE_LABEL_HOOK(node);
    index = 0;
    item = head;
    while (index < count) {
        value = VALUE_AT(item);
        BYTE_HOOK((unsigned char)value);
        BYTE_HOOK(value >> 8);
        index++;
        item = SWCASE_W(item, SWCASE_NEXT);
    }
    if (CNODE_W(node, CNODE_FLAGS) & BLOCKF_LONG_SWITCH) {
        index = 0;
        item = head;
        while (index < count) {
            value = VALUE_AT(item);
            BYTE_HOOK(value >> 16);
            BYTE_HOOK(value >> 24);
            index++;
            item = SWCASE_W(item, SWCASE_NEXT);
        }
    }
    index = 0;
    item = head;
    while (index < count) {
        EMIT_LABEL_WORD_HOOK(SWCASE_W(item, SWCASE_TARGET));
        index++;
        item = SWCASE_W(item, SWCASE_NEXT);
    }
}
#undef VALUE_AT


/* EMIT_SWITCH_JUMP_TABLE: emits a jump table: one label word for every value from the
   first case to the last, the default target filling the gaps. */
static void near pascal EMIT_SWITCH_JUMP_TABLE(register unsigned int node)
{
#ifdef TC101
    int count;
    long emitted;
    long position;
#else
    long position;
    long emitted;
    int count;
#endif
    register unsigned int item;

    item = CNODE_W(node, CNODE_CASE_LIST);
    count = CNODE_W(node, CNODE_CASE_COUNT);
    if (BCC_PACK_FLAG)
        ALIGN_OUTPUT_HOOK(2);
    DEFINE_NODE_LABEL_HOOK(node);
    emitted = 0L;
    position = SWCASE_L(item, SWCASE_VALUE);
    while (emitted < count) {
        while (SWCASE_L(item, SWCASE_VALUE) > position) {
            position++;
            EMIT_LABEL_WORD_HOOK(CNODE_W(node, CNODE_TARGET));
        }
        EMIT_LABEL_WORD_HOOK(SWCASE_W(item, SWCASE_TARGET));
        position++;
        emitted++;
        item = SWCASE_W(item, SWCASE_NEXT);
    }
}


/* EMIT_SWITCH_TABLES: emits every table record on SWITCH_TABLE_LIST (a value table or
   else a jump table). */
void far pascal EMIT_SWITCH_TABLES(void)
{
    register unsigned int node;

    node = SWITCH_TABLE_LIST;
    while (node != 0) {
        if (*(unsigned int far *)MK_FP(FLOW_BLOCK_POOL_SEG, node) == SWITCH_VALUE_TABLE)
            EMIT_SWITCH_VALUE_TABLE(node);
        else
            EMIT_SWITCH_JUMP_TABLE(node);
        node = ((unsigned int far *)MK_FP(FLOW_BLOCK_POOL_SEG, node))[CNODE_NEXT/2];
    }
}
