/* target: ovr148_C203UNIT */
/* Role: x86 code generation: expression generator. Entry points: GENERATE_EXPRESSION,
   EMIT_RETURN_VALUE, EMIT_TEST_ZERO, SEGMENT_REGISTER_CODE, EMIT_COMPARE, EMIT_STACK_CHECK,
   PUSH_STRUCT_VALUE, GENERATE_STRUCT_ASSIGN (+3 more). Map of all sources:
   docs/SOURCE-MAP.md. */
/* opts: -mm -y -G -O -Z -p -Y */
/* Overview: the entry to expression code generation. GENERATE_EXPRESSION turns an
   analysed expression tree (EXPR_POOL_SEG nodes, after LABEL_REGISTER_NEED has filled
   the register-need byte) into code ops for the current flow block and returns the
   result as an op pair packed in a long (low word: the op holding the value or its low
   word; high word: the op holding the high word or segment, 0 if none). It handles the
   shapes that need special code itself (comma lists, dereferences, struct and bit-field
   assignment, address-of, x++/x--, long division and shifts, comparisons and ?: as
   values, calls) and sends everything else to GENERATE_OPERATOR (CGOPER.C). 'mode' 0
   means the value is not needed (expression statement), 1 that it is.
   The file also has the condition code used by FLOWBLK.C's EMIT_COND_JUMP_*:
   EMIT_COMPARE (a comparison that ends the current block with a conditional jump, long
   comparisons split over several blocks) and EMIT_TEST_ZERO; the function-entry stack
   check; struct pushes and copies through run-time helpers (EMIT_HELPER_CALL makes the
   helper's name from a model prefix and declares it); and loads through pointers.
   The jump kinds set here (CNODE_JUMP_KIND, the JUMP_ numbers of OPCODE.H) come from
   COMPARE_OP_TO_JUMP's tables and from FLAGS_BIT_TEST_JUMP_KIND. Values go to the
   registers a helper or the caller wants with the OP_TO_ ops and come back from a
   helper with the OP_FROM_ ops. */
#include <dos.h>
#include "BUILD.H"
#include "CGEXPR.H"
#include <stdlib.h>
#include "DATA.H"
#include "OMF.H"
#include "OPCODE.H"
#include "SYMCLASS.H"
#include "EXPROP.H"
#include "MSG.H"
#include "POOL.H"
#ifdef TC101
#undef STACK_FLOOR
#define STACK_FLOOR 0x892C
#endif

extern unsigned int far pascal CODE_OP_FOR_NODE(unsigned int);


unsigned long far pascal GENERATE_STRUCT_ASSIGN(unsigned int node, unsigned int mode);
static void near pascal NARROW_STRUCT_TO_SCALAR(unsigned int node);
void far pascal EMIT_OPERATOR_HELPER(unsigned int node);
static unsigned long near pascal GENERATE_DEREF_OF_ADDRESS(unsigned int deref, unsigned int node, unsigned int amount);
static unsigned long near pascal GENERATE_POST_DECREMENT(unsigned int node);
static unsigned long near pascal GENERATE_POST_INCREMENT(unsigned int node);
static unsigned long near pascal GENERATE_ADDRESS_OF(unsigned int node, unsigned char mode);
static unsigned long near pascal GENERATE_INDIRECT_LOAD(unsigned int node, unsigned long address);
static unsigned long near pascal GEN_DEREF_FAR_ADD_ASSIGN(unsigned int node);

/* GENERATE_EXPRESSION: generates expression 'input' (see the overview); stops with
   MSG_OUT_MEMORY when the stack runs low (the generator is deeply recursive). Small
   structs (up to 4 bytes) are handled as integers and enums as int. Compound assignments
   to pseudo-variables or awkward targets are first rewritten by
   EXPAND_COMPOUND_ASSIGN_HOOK into 'x = x op y'. */
unsigned long far pascal GENERATE_EXPRESSION(unsigned int input,unsigned int mode)
{
    unsigned int operation;
    EmissionPair result;
    EmissionPair temporary_pair;
#ifndef TC101
    unsigned int temporary;
    EmissionPair left_pair;
#endif
#ifdef TC101
    register unsigned int node=input;
    register unsigned int item;
#else
    unsigned int node=input;
    unsigned int item;
#endif

    if(_SP<STACK_FLOOR) REPORT_FATAL(MSG_OUT_MEMORY);
    result.words.low=result.words.high=0;
    if(EXPR_W(node,EXPR_KIND)==TK_UNDEFINED) return result.value;
    if((EXPR_W(node,EXPR_KIND)==TK_STRUCT || EXPR_W(node,EXPR_KIND)==TK_UNION) && SIZE_OF_TYPE_CHECKED_HOOK(EXPR_W(node,EXPR_TYPE))<=4)
        NARROW_STRUCT_TO_SCALAR(node);
    else if(EXPR_W(node,EXPR_KIND)==TK_ENUM) EXPR_W(node,EXPR_KIND)=TK_INT;
    if((int)EXPR_W(node,EXPR_OP)>=EOP_ADD_ASSIGN && (int)EXPR_W(node,EXPR_OP)<=EOP_XOR_ASSIGN) {
#ifdef TC101
        if(EXPR_W(EXPR_W(node,EXPR_LEFT),EXPR_OP)==EOP_REGISTER &&
           SYMBOL_INDEX_HOOK(EXPR_W(EXPR_W(node,EXPR_LEFT),EXPR_LEFT))>=REG_ES &&
           SYMBOL_INDEX_HOOK(EXPR_W(EXPR_W(node,EXPR_LEFT),EXPR_LEFT))<=REG_SS) {
            node=EXPAND_COMPOUND_ASSIGN_HOOK(node);
#else
        if(EXPR_W(EXPR_W(node,EXPR_LEFT),EXPR_OP)==EOP_REGISTER) {
            item=SYMBOL_INDEX_HOOK(EXPR_W(EXPR_W(node,EXPR_LEFT),EXPR_LEFT));
            if((item>=REG_ES && item<=REG_SS) || item==0xFFFF)
                node=EXPAND_COMPOUND_ASSIGN_HOOK(node);
#endif
        } else if(EXPR_W(EXPR_W(node,EXPR_LEFT),EXPR_OP)==EOP_BITFIELD)
            return GENERATE_BITFIELD_OP_ASSIGN(node,mode);
    }
    switch(EXPR_W(node,EXPR_OP)) {
    case EOP_CAST:
        if(EXPR_W(node,EXPR_KIND)==TK_VOID) return GENERATE_EXPRESSION(EXPR_W(node,EXPR_LEFT),mode);
        break;
    case EOP_BITFIELD:
        return GENERATE_BITFIELD_LOAD(node);
    case EOP_POST_UPDATE:
        EXPR_SC(node,EXPR_NODE_FLAGS)=-1;
#ifdef TC101
        {
            EmissionPair value;
            value.value=GENERATE_EXPRESSION(EXPR_W(node,EXPR_LEFT),mode);
            GENERATE_EXPRESSION(EXPR_W(node,EXPR_RIGHT),0);
            return value.value;
        }
#else
        break;
#endif
    /* Comma list: the left-leaning chain of comma nodes is reversed in place so the left-most
       expression is generated first, each for its side effects; the last one gives the value. */
    case EOP_COMMA:
    {
#ifdef TC101
        unsigned int temporary;
        EmissionPair left_pair;
#endif
        EXPR_SC(node,EXPR_NODE_FLAGS)=-1;
        if(EXPR_W(EXPR_W(node,EXPR_LEFT),EXPR_OP)==EOP_COMMA) {
            item=EXPR_W(node,EXPR_LEFT);
            temporary=node;
            left_pair.words.high=node;
            for(;;) {
                left_pair.words.low=EXPR_W(item,EXPR_LEFT);
                {
                    unsigned int old_right=EXPR_W(item,EXPR_RIGHT);
                    EXPR_W(item,EXPR_RIGHT)=left_pair.words.high;
                    EXPR_W(item,EXPR_LEFT)=old_right;
                }
                left_pair.words.high=item;
                if(left_pair.words.low && EXPR_W(left_pair.words.low,EXPR_OP)==EOP_COMMA)
                    item=left_pair.words.low;
                else
                    break;
            }
            GENERATE_EXPRESSION(left_pair.words.low,1);
            node=left_pair.words.high;
            do {
                unsigned int next;

                EXPR_SC(node,EXPR_NODE_FLAGS)=-1;
                GENERATE_EXPRESSION(EXPR_W(node,EXPR_LEFT),1);
                next=EXPR_W(node,EXPR_RIGHT);
                EXPR_W(node,EXPR_RIGHT)=EXPR_W(node,EXPR_LEFT);
                EXPR_W(node,EXPR_LEFT)=left_pair.words.low;
                left_pair.words.low=node;
                node=next;
            } while(node!=temporary);
            EXPR_SC(node,EXPR_NODE_FLAGS)=-1;
            return GENERATE_EXPRESSION(EXPR_W(node,EXPR_RIGHT),1);
        } else
            break;
    }
    case EOP_DEREF:
        item=EXPR_W(node,EXPR_LEFT);
        if(EXPR_W(item,EXPR_KIND)==TK_SEG_PTR) {
            temporary_pair.value=GENERATE_EXPRESSION(item,1);
            temporary_pair.words.high=temporary_pair.words.low;
            temporary_pair.words.low=NEW_CONSTANT_NODE(OP_CONST_W,0UL);
            return GENERATE_INDIRECT_LOAD(node,temporary_pair.value);
        }
        if(EXPR_W(item,EXPR_OP)==EOP_ADDR)
            return GENERATE_DEREF_OF_ADDRESS(node,EXPR_W(item,EXPR_LEFT),0);
        else if(EXPR_W(item,EXPR_OP)==EOP_ADD && EXPR_W(EXPR_W(item,EXPR_LEFT),EXPR_OP)==EOP_ADDR && EXPR_W(EXPR_W(item,EXPR_RIGHT),EXPR_OP)==EOP_CONST)
            return GENERATE_DEREF_OF_ADDRESS(node,EXPR_W(EXPR_W(item,EXPR_LEFT),EXPR_LEFT),EXPR_W(EXPR_W(item,EXPR_RIGHT),EXPR_LEFT));
        temporary_pair.value=GEN_DEREF_FAR_ADD_ASSIGN(item);
        if(!temporary_pair.words.low) temporary_pair.value=GENERATE_EXPRESSION(item,1);
        return GENERATE_INDIRECT_LOAD(node,temporary_pair.value);
    /* Assignment: structs through GENERATE_STRUCT_ASSIGN, bit-fields through
       GENERATE_BITFIELD_STORE; a floating assignment drops a cast between floating kinds on
       its right side; assigning to _FLAGS (pseudo-variable 0xFFFF) pushes the value
       and pops it into the flags (POPF). */
    case EOP_ASSIGN:
#ifndef TC101
        item=EXPR_W(node,EXPR_LEFT);
#endif
        if(EXPR_W(node,EXPR_KIND)==TK_UNION || EXPR_W(node,EXPR_KIND)==TK_STRUCT)
            return GENERATE_STRUCT_ASSIGN(node,mode);
#ifdef TC101
        else if(EXPR_W(EXPR_W(node,EXPR_LEFT),EXPR_OP)==EOP_BITFIELD) return GENERATE_BITFIELD_STORE(EXPR_W(node,EXPR_LEFT),EXPR_W(node,EXPR_RIGHT),mode);
#else
        else if(EXPR_W(item,EXPR_OP)==EOP_BITFIELD) return GENERATE_BITFIELD_STORE(item,EXPR_W(node,EXPR_RIGHT),mode);
#endif
        else if(EXPR_FLAGS[EXPR_W(node,EXPR_KIND)]&REAL_KIND) {
#ifdef TC101
            item=EXPR_W(node,EXPR_RIGHT);
            if(EXPR_W(item,EXPR_OP)==EOP_CAST) {
                unsigned int child=EXPR_W(item,EXPR_LEFT);
#else
            unsigned int right=EXPR_W(node,EXPR_RIGHT);
            if(EXPR_W(right,EXPR_OP)==EOP_CAST) {
                unsigned int child=EXPR_W(right,EXPR_LEFT);
#endif
                if(EXPR_FLAGS[EXPR_W(child,EXPR_KIND)]&REAL_KIND) EXPR_W(node,EXPR_RIGHT)=child;
            }
#ifndef TC101
        } else if(EXPR_W(item,EXPR_OP)==EOP_REGISTER && SYMBOL_INDEX_HOOK(EXPR_W(item,EXPR_LEFT))==0xFFFF) {
            result.value=GENERATE_EXPRESSION(EXPR_W(node,EXPR_RIGHT),1);
            NEW_CODE_NODE(OP_PUSH_W,0,result.words.low,0);
            NEW_CODE_NODE(OP_POPF,0,0,0);
            return result.value;
#endif
        }
        break;
    case EOP_ADDR:
        if(EXPR_FLAGS[EXPR_W(EXPR_W(node,EXPR_LEFT),EXPR_KIND)]&REAL_KIND) CODE_OUTPUT_FLAGS|=CODEF_FLOAT_USED;
        return GENERATE_ADDRESS_OF(EXPR_W(node,EXPR_LEFT),(unsigned char)EXPR_W(node,EXPR_KIND));
    case EOP_POSTINC:
        if(EXPR_FLAGS[EXPR_W(node,EXPR_KIND)]&REAL_KIND) {
            result.words.low=GEN_FLOAT_POSTINC_DEC(node,mode);
            result.words.high=0;
            return result.value;
        }
        if(EXPR_W(EXPR_W(node,EXPR_LEFT),EXPR_OP)==EOP_BITFIELD) return GENERATE_BITFIELD_INC_DEC(node,mode);
        return GENERATE_POST_INCREMENT(node);
    /* Long division and remainder: both operands are pushed (right first, high word first) and
       the helper from OPERATOR_HELPER_NAME_TABLE is called; it pops its 8 bytes
       (OP_ARGS_DROPPED) and returns the result in DX:AX. OP_SPILL_REGS first frees AX, DX,
       BX and CX. */
    case EOP_DIV:case EOP_MOD:
        if(EXPR_W(node,EXPR_KIND)!=TK_LONG && EXPR_W(node,EXPR_KIND)!=TK_ULONG) break;
        NEW_CONSTANT_NODE(OP_SPILL_REGS,REGS_GENERAL);
        result.value=GENERATE_EXPRESSION(EXPR_W(node,EXPR_RIGHT),1);
        NEW_CODE_NODE(OP_PUSH_W,0,result.words.high,0);
        NEW_CODE_NODE(OP_PUSH_W,0,result.words.low,0);
        result.value=GENERATE_EXPRESSION(EXPR_W(node,EXPR_LEFT),1);
        NEW_CODE_NODE(OP_PUSH_W,0,result.words.high,0);
        NEW_CODE_NODE(OP_PUSH_W,0,result.words.low,0);
        EMIT_OPERATOR_HELPER(node);
        NEW_CONSTANT_NODE(OP_ARGS_DROPPED,8UL);
        result.words.low=NEW_CONSTANT_NODE(OP_FROM_AX,0UL);
        result.words.high=NEW_CONSTANT_NODE(OP_FROM_DX,0UL);
        return result.value;
    case EOP_POSTDEC:
        if(EXPR_FLAGS[EXPR_W(node,EXPR_KIND)]&REAL_KIND) {
            result.words.low=GEN_FLOAT_POSTINC_DEC(node,mode);
            result.words.high=0;
            return result.value;
        }
        if(EXPR_W(EXPR_W(node,EXPR_LEFT),EXPR_OP)==EOP_BITFIELD) return GENERATE_BITFIELD_INC_DEC(node,mode);
        return GENERATE_POST_DECREMENT(node);
    case EOP_DIV_ASSIGN:case EOP_MOD_ASSIGN:
        if((int)EXPR_W(node,EXPR_KIND)>=TK_SHORT && (int)EXPR_W(node,EXPR_KIND)<=TK_UINT) {
            node=EXPAND_COMPOUND_ASSIGN_HOOK(node);
            break;
        }
        /* fall through */
    case EOP_MUL_ASSIGN:case EOP_SHL_ASSIGN:case EOP_SHR_ASSIGN:
        if((EXPR_FLAGS[EXPR_W(node,EXPR_KIND)]&REAL_KIND) && ((int)EXPR_W(EXPR_W(node,EXPR_LEFT),EXPR_OP)>EOP_ELLIPSIS || mode)) {
            node=EXPAND_COMPOUND_ASSIGN_HOOK(node);
        } else if(EXPR_W(node,EXPR_KIND)==TK_LONG || EXPR_W(node,EXPR_KIND)==TK_ULONG) node=EXPAND_COMPOUND_ASSIGN_HOOK(node);
        break;
    case EOP_ADD_ASSIGN:case EOP_SUB_ASSIGN:
        if((EXPR_FLAGS[EXPR_W(node,EXPR_KIND)]&REAL_KIND) && ((int)EXPR_W(EXPR_W(node,EXPR_LEFT),EXPR_OP)>EOP_ELLIPSIS || mode)) {
            node=EXPAND_COMPOUND_ASSIGN_HOOK(node);
        } else if(!HUGE_PTR_AHSHIFT_MODE && EXPR_W(node,EXPR_KIND)==TK_HUGE_PTR)
            EXPR_W(node,EXPR_LEFT)=DECAY_TO_POINTER_HOOK(EXPR_W(EXPR_W(node,EXPR_LEFT),EXPR_TYPE),EXPR_W(node,EXPR_LEFT),1);
        break;
    /* Long shifts by the constants 16 and 1 are done inline: by 16 the words just move (CWD
       fills the high word for a signed right shift); by 1 a shift of one word and a
       rotate through carry of the other (RCR/RCL). */
    case EOP_SHL:case EOP_SHR:
    {
#ifdef TC101
#define shift_count item
        unsigned int count_node;
        EmissionPair left_pair;
#else
#define shift_count temporary
#define count_node item
#endif
        if(EXPR_W(node,EXPR_KIND)!=TK_LONG && EXPR_W(node,EXPR_KIND)!=TK_ULONG) break;
        if(EXPR_W(EXPR_W(node,EXPR_RIGHT),EXPR_OP)!=EOP_CONST) break;
#ifdef TC101
        shift_count=(unsigned int)EXPR_L(EXPR_W(node,EXPR_RIGHT),EXPR_VALUE);
#else
        if(EXPR_L(EXPR_W(node,EXPR_RIGHT),EXPR_VALUE)>0xFFFFL)
            break;
        else
            shift_count=(unsigned int)EXPR_L(EXPR_W(node,EXPR_RIGHT),EXPR_VALUE);
#endif
        if(shift_count!=0x10 && shift_count!=1) break;
        left_pair.value=GENERATE_EXPRESSION(EXPR_W(node,EXPR_LEFT),1);
        if(shift_count==0x10) {
            if(EXPR_W(node,EXPR_OP)==EOP_SHL) {
                result.words.high=left_pair.words.low;
                result.words.low=NEW_CONSTANT_NODE(OP_CONST_W,0UL);
            } else if(EXPR_W(node,EXPR_KIND)==TK_ULONG) {
                result.words.low=left_pair.words.high;
                result.words.high=NEW_CONSTANT_NODE(OP_CONST_W,0UL);
            } else {
                result.words.low=NEW_CODE_NODE(OP_CWD,0,left_pair.words.high,0);
                result.words.high=NEW_CONSTANT_NODE(OP_FROM_DX,0UL);
            }
        } else {
            count_node=NEW_CONSTANT_NODE(OP_CONST_B,(unsigned long)shift_count);
            if(EXPR_W(node,EXPR_OP)==EOP_SHL) {
                result.words.low=NEW_CODE_NODE(OP_SHL_W,0,left_pair.words.low,count_node);
                result.words.high=NEW_CODE_NODE(OP_RCL_W,0,left_pair.words.high,count_node);
            } else {
                result.words.high=NEW_CODE_NODE(EXPR_W(node,EXPR_KIND)==TK_ULONG?OP_SHR_W:OP_SAR_W,0,left_pair.words.high,count_node);
                result.words.low=NEW_CODE_NODE(OP_RCR_W,0,left_pair.words.low,count_node);
            }
        }
        return result.value;
    }
#undef shift_count
#ifndef TC101
#undef count_node
#endif
    case EOP_CALL:
        return GENERATE_CALL(node,mode);
    case EOP_NOT:
        operation=EXPR_W(EXPR_W(node,EXPR_LEFT),EXPR_OP);
        if(operation!=EOP_OROR && operation!=EOP_ANDAND && (int)EXPR_W(EXPR_W(node,EXPR_LEFT),EXPR_KIND)<=TK_UINT) break;
        /* fall through */
    /* A comparison or logical operator used as a value becomes 'cond ? 1 : 0', and ?: is
       generated with blocks: the condition jumps to the second arm, each arm ends with
       OP_SELECT (the value carried to the join), and the join's OP_SEQUENCE is the result.
       OP_SPILL_REGS of REGS_CALL first frees the registers, so both arms start from the
       same state. */
    case EOP_EQ:case EOP_NE:case EOP_GT:case EOP_LT:case EOP_GE:case EOP_LE:
    case EOP_ANDAND:case EOP_OROR:
    {
#ifdef TC101
        unsigned int temporary;
#endif
        item=NEW_CONST_NODE_HOOK(MODE_HOOK(TK_INT),1UL);
        temporary=NEW_CONST_NODE_HOOK(MODE_HOOK(TK_INT),0UL);
        temporary=NEW_EXPR_NODE_HOOK(EOP_COLON,EXPR_W(item,EXPR_TYPE),item,temporary);
        node=NEW_EXPR_NODE_HOOK(EOP_QUESTION,EXPR_W(item,EXPR_TYPE),node,temporary);
    }
        /* fall through */
    case EOP_QUESTION:
    {
#ifdef TC101
        unsigned int first_expression;
        unsigned int second_expression;
        unsigned int temporary;
        unsigned int join_label;
        unsigned int alternate_label;
        EmissionPair left_pair;
        EmissionPair right_pair;
        unsigned char expression_kind;
#else
        EmissionPair right_pair;
        unsigned int first_expression;
        unsigned char expression_kind;
        unsigned int second_expression;
        unsigned int join_label;
        unsigned int alternate_label;
#endif

        first_expression=EXPR_W(EXPR_W(node,EXPR_RIGHT),EXPR_LEFT);
        expression_kind=(unsigned char)EXPR_W(first_expression,EXPR_KIND);
        second_expression=EXPR_W(EXPR_W(node,EXPR_RIGHT),EXPR_RIGHT);
        item=CURRENT_CODE_BLOCK;
        join_label=NEW_LABEL();
        alternate_label=NEW_LABEL();
        NEW_CONSTANT_NODE(OP_SPILL_REGS,REGS_CALL);
        CNODE_W(item,CNODE_OP_COUNT)=CODE_OP_NEXT_INDEX-CNODE_W(item,CNODE_FIRST_OP);
        temporary=NEW_BRANCH_BLOCK(0,EXPR_W(node,EXPR_LEFT),alternate_label,0,0,0,0);
        JOIN_BLOCK_CHAINS(item,temporary);
        CURRENT_CODE_BLOCK=temporary=NEW_BLOCK();
        if(expression_kind!=TK_VOID) {
            left_pair.value=GENERATE_EXPRESSION(first_expression,1);
            left_pair.words.low=NEW_CODE_NODE(OP_SELECT,0,left_pair.words.low,0);
            if(left_pair.words.high)
                left_pair.words.high=NEW_CODE_NODE(OP_SELECT,0,left_pair.words.high,0);
        } else GENERATE_EXPRESSION(first_expression,0);
        CNODE_W(CURRENT_CODE_BLOCK,CNODE_OP_COUNT)=CODE_OP_NEXT_INDEX-CNODE_W(CURRENT_CODE_BLOCK,CNODE_FIRST_OP);
        JOIN_BLOCK_CHAINS(item,temporary);
        JOIN_BLOCK_CHAINS(item,NEW_JUMP_BLOCK(join_label,0,0,0,0));
        JOIN_BLOCK_CHAINS(item,alternate_label);
        CURRENT_CODE_BLOCK=temporary=NEW_BLOCK();
        if(expression_kind!=TK_VOID) {
            right_pair.value=GENERATE_EXPRESSION(second_expression,1);
            right_pair.words.low=NEW_CODE_NODE(OP_SELECT,0,right_pair.words.low,left_pair.words.low);
            if(right_pair.words.high)
                right_pair.words.high=NEW_CODE_NODE(OP_SELECT,0,right_pair.words.high,left_pair.words.high);
        } else GENERATE_EXPRESSION(second_expression,0);
        CNODE_W(CURRENT_CODE_BLOCK,CNODE_OP_COUNT)=CODE_OP_NEXT_INDEX-CNODE_W(CURRENT_CODE_BLOCK,CNODE_FIRST_OP);
        JOIN_BLOCK_CHAINS(item,temporary);
        JOIN_BLOCK_CHAINS(item,join_label);
        CURRENT_CODE_BLOCK=temporary=NEW_BLOCK();
        JOIN_BLOCK_CHAINS(item,temporary);
        if(expression_kind!=TK_VOID) {
            result.words.low=NEW_CODE_NODE(OP_SEQUENCE,0,left_pair.words.low,right_pair.words.low);
            if(left_pair.words.high)
                result.words.high=NEW_CODE_NODE(OP_SEQUENCE,0,left_pair.words.high,right_pair.words.high);
        }
        return result.value;
    }
    }
    /* Everything else, and the nodes rewritten above, which do not go through the switch again. */
    if((EXPR_W(node,EXPR_OP)==EOP_DIV || EXPR_W(node,EXPR_OP)==EOP_MOD) && (EXPR_W(node,EXPR_KIND)==TK_LONG || EXPR_W(node,EXPR_KIND)==TK_ULONG))
        NEW_CONSTANT_NODE(OP_SPILL_REGS,REGS_GENERAL);
    return GENERATE_OPERATOR(node);
}


extern unsigned int EXPR_POOL_SEG;
extern unsigned int far pascal LABEL_REGISTER_NEED(unsigned int);
extern unsigned int far pascal NEW_CODE_NODE(unsigned int,unsigned char,unsigned int,unsigned int);
union Result { unsigned long value; struct { unsigned int low,high; } words; };
/* EMIT_RETURN_VALUE: generates 'return node;' value and moves it where the caller expects
   it: AX (OP_TO_AX_DX with the low word only), DX:AX for longs and far and huge pointers,
   the 8087 stack for floating values (OP_TO_FPU_TOP). */
void far pascal EMIT_RETURN_VALUE(unsigned int node)
{
    union Result result;
        result.value=GENERATE_EXPRESSION(LABEL_REGISTER_NEED(node),1);
    _BX=*(unsigned int far *)MK_FP(EXPR_POOL_SEG,node+EXPR_KIND);
    _BX-=TK_LONG;
    switch(_BX) {
    default:
        _AX=OP_TO_AX_DX;NEW_CODE_NODE(_AX,0,result.words.low,0);
        break;
    case TK_LONG-TK_LONG:case TK_ULONG-TK_LONG:case TK_FAR_PTR-TK_LONG:case TK_HUGE_PTR-TK_LONG:
        NEW_CODE_NODE(OP_TO_AX_DX,0,result.words.low,result.words.high);
        break;
    case TK_FLOAT-TK_LONG:case TK_DOUBLE-TK_LONG:case TK_LDOUBLE-TK_LONG:
        _AX=OP_TO_FPU_TOP;
        NEW_CODE_NODE(_AX,0,result.words.low,0);
        break;
    }
}


static unsigned int near pascal RESULT_SETS_FLAGS(unsigned int node);
extern unsigned int far pascal NEW_CONSTANT_NODE(unsigned int,unsigned long);
extern void far pascal GEN_FPU_COMPARE(unsigned int, unsigned int);
#define LOW(v) ((unsigned int)(v))
#define HIGH(v) (((unsigned int near *)&(v))[1])

/* EMIT_TEST_ZERO: generates 'node' and sets the CPU flags for a test against zero: OR of
   the two words of a long or far pointer; TEST of the operands of an AND node; nothing
   extra when the last operation already set the flags (RESULT_SETS_FLAGS); otherwise CMP
   with 0; floating values are compared with 0.0 on the 8087 (GEN_FPU_COMPARE with FLDZ). */
void far pascal EMIT_TEST_ZERO(unsigned int node)
{
    unsigned int left;
    unsigned int right;
    unsigned long first;
    unsigned long second;
    unsigned int zero;
    unsigned int operation;

        node = LABEL_REGISTER_NEED(node);
    switch (EXPR_W(node, EXPR_KIND)) {
    case TK_LONG: case TK_ULONG: case TK_FAR_PTR: case TK_HUGE_PTR:
        first = GENERATE_EXPRESSION(node, 1);
        NEW_CODE_NODE(OP_OR_W, 0, LOW(first), HIGH(first));
        break;
    case TK_SHORT: case TK_USHORT: case TK_INT: case TK_UINT: case TK_NEAR_PTR: case TK_SEG_PTR:
        operation = EXPR_W(node, EXPR_OP);
        if (operation == EOP_AND) {
            right = EXPR_W(node, EXPR_RIGHT);
            left = EXPR_W(node, EXPR_LEFT);
            if (*((signed char far *)MK_FP(EXPR_POOL_SEG, node + EXPR_NODE_FLAGS)) > 0) {
                first = GENERATE_EXPRESSION(right, 1);
                second = GENERATE_EXPRESSION(left, 1);
            } else {
                first = GENERATE_EXPRESSION(left, 1);
                second = GENERATE_EXPRESSION(right, 1);
            }
            NEW_CODE_NODE(OP_TEST_W, 0, LOW(first), LOW(second));
        } else if (!RESULT_SETS_FLAGS(node)) {
            first = GENERATE_EXPRESSION(node, 1);
            zero = NEW_CONSTANT_NODE(OP_CONST_W, 0L);
            NEW_CODE_NODE(OP_CMP_W, 0, LOW(first), zero);
        } else {
            GENERATE_EXPRESSION(node, 1);
        }
        break;
    case TK_CHAR: case TK_UCHAR:
        operation = EXPR_W(node, EXPR_OP);
        if (operation == EOP_AND) {
            right = EXPR_W(node, EXPR_RIGHT);
            left = EXPR_W(node, EXPR_LEFT);
            if (*((signed char far *)MK_FP(EXPR_POOL_SEG, node + EXPR_NODE_FLAGS)) > 0) {
                first = GENERATE_EXPRESSION(right, 1);
                second = GENERATE_EXPRESSION(left, 1);
            } else {
                first = GENERATE_EXPRESSION(left, 1);
                second = GENERATE_EXPRESSION(right, 1);
            }
            NEW_CODE_NODE(OP_TEST_B, 0, LOW(first), LOW(second));
        } else if (!RESULT_SETS_FLAGS(node)) {
            first = GENERATE_EXPRESSION(node, 1);
            zero = NEW_CONSTANT_NODE(OP_CONST_B, 0L);
            NEW_CODE_NODE(OP_CMP_B, 0, LOW(first), zero);
        } else {
            GENERATE_EXPRESSION(node, 1);
        }
        break;
    case TK_FLOAT: case TK_DOUBLE: case TK_LDOUBLE:
        first = GENERATE_EXPRESSION(node, 1);
        GEN_FPU_COMPARE(LOW(first), NEW_CODE_NODE(OP_FLDZ, 0, 0, 0));
        break;
    }
}
#undef LOW
#undef HIGH


/* SEGMENT_REGISTER_CODE: the segment register a pointer of segment kind 'value' (from
   the type flags) is relative to: 1 ES, 2 CS, 3 SS, 4 DS; else REG_NONE. */
signed char far pascal SEGMENT_REGISTER_CODE(unsigned int value)
{
    switch (value) {
    case 2:
        return REG_CS;
    case 4:
        return REG_DS;
    case 1:
        return REG_ES;
    case 3:
        return REG_SS;
    default:
        return REG_NONE;
    }
}


static unsigned int near pascal SET_BLOCK_JUMP(unsigned int jump, unsigned int target);
static unsigned int near pascal FLAGS_BIT_TEST_JUMP_KIND(unsigned int jump, unsigned int node);
static int near pascal IS_IMMEDIATE_OPERAND(unsigned int node);
static int near pascal COMPARE_OP_TO_JUMP(unsigned int index, int kind);
void far pascal EMIT_HELPER_CALL(char near *helper,unsigned int regs);
extern unsigned int EXPR_POOL_SEG; extern unsigned int FLOW_BLOCK_POOL_SEG;
extern unsigned int far pascal MIRROR_COMPARE_OP(unsigned int);
extern unsigned int far pascal NEW_LABEL(void);
extern unsigned int far pascal NEW_BLOCK(void);
extern void far pascal JOIN_BLOCK_CHAINS(unsigned int,unsigned int);
#define LOW(v) (((unsigned int near *)&(v))[0])
#define HIGH(v) (((unsigned int near *)&(v))[1])
#define PAIR() do { \
    \
    if(EXPR_SC(node,EXPR_NODE_FLAGS)<0) { \
        first=GENERATE_EXPRESSION(_SI,1); \
        second=GENERATE_EXPRESSION(_DI,1); \
    } else { \
        second=GENERATE_EXPRESSION(_DI,1); \
        first=GENERATE_EXPRESSION(_SI,1); \
    } \
} while(0)

/* EMIT_COMPARE: ends the current block with 'if comparison 'node' holds, jump to block
   'target''. Operands are swapped (and the operator mirrored) so an immediate ends up on
   the right. 32-bit comparisons compare the high words first in their own block (with
   bit 8 of CNODE_FLAGS so live values flow on) and jump or fall to a low-word comparison done
   unsigned; a test against 0 uses EMIT_TEST_ZERO; '(_FLAGS & bit) ==/!= 0' becomes a
   direct jump on that flag; floating comparisons use GEN_FPU_COMPARE; huge pointers are
   compared by a helper (STR_PCMP). */
void far pascal EMIT_COMPARE(unsigned int node,unsigned int target)
{
    unsigned long first,second;
    unsigned int first_block,newnode,low_label,kind,operation,operand_kind,swap;
    node=LABEL_REGISTER_NEED(node);
    kind=EXPR_W(node,EXPR_OP);
    _SI=EXPR_W(node,EXPR_LEFT);
    _DI=EXPR_W(node,EXPR_RIGHT);
    if(!IS_IMMEDIATE_OPERAND(_DI) &&
       (IS_IMMEDIATE_OPERAND(_SI) ||
        (*((signed char far *)MK_FP(EXPR_POOL_SEG,node+EXPR_NODE_FLAGS))>0 && EXPR_W(_SI,EXPR_OP)!=EOP_REGISTER))) {
        swap=_SI;
        _SI=_DI;
        _DI=swap;
        kind=MIRROR_COMPARE_OP(kind);
        EXPR_SC(node,EXPR_NODE_FLAGS)=-EXPR_SC(node,EXPR_NODE_FLAGS);
    }
    operation=kind;
    operand_kind=EXPR_W(_SI,EXPR_KIND);
    kind=COMPARE_OP_TO_JUMP(kind,operand_kind);
    first_block=CURRENT_CODE_BLOCK;
    switch(EXPR_W(_SI,EXPR_KIND)) {
    case TK_LONG: case TK_ULONG: case TK_FAR_PTR:
        if(EXPR_W(_DI,EXPR_OP)==EOP_CONST && (kind==JUMP_JE || kind==JUMP_JNE)) {
            if(EXPR_UL(_DI,EXPR_LEFT)==0L) {
                EMIT_TEST_ZERO(_SI);
                break;
            }
        }
        PAIR();
        low_label=NEW_LABEL();
        NEW_CODE_NODE(OP_CMP_W,0,HIGH(first),HIGH(second));
        CNODE_W(CURRENT_CODE_BLOCK,CNODE_FLAGS)|=8;
        switch(operation) {
        case EOP_GT: case EOP_LT:
            SET_BLOCK_JUMP(kind,target);
            CURRENT_CODE_BLOCK=newnode=NEW_BLOCK();
            SET_BLOCK_JUMP(JUMP_JNE,low_label);
            JOIN_BLOCK_CHAINS(first_block,newnode);
            break;
        case EOP_EQ:
            SET_BLOCK_JUMP(JUMP_JNE,low_label);
            break;
        case EOP_NE:
            SET_BLOCK_JUMP(kind,target);
            break;
        case EOP_LE:
            SET_BLOCK_JUMP(COMPARE_OP_TO_JUMP(EOP_LT,operand_kind),target);
            CURRENT_CODE_BLOCK=newnode=NEW_BLOCK();
            SET_BLOCK_JUMP(COMPARE_OP_TO_JUMP(EOP_GT,operand_kind),low_label);
            JOIN_BLOCK_CHAINS(first_block,newnode);
            break;
        case EOP_GE:
            SET_BLOCK_JUMP(COMPARE_OP_TO_JUMP(EOP_GT,operand_kind),target);
            CURRENT_CODE_BLOCK=newnode=NEW_BLOCK();
            SET_BLOCK_JUMP(COMPARE_OP_TO_JUMP(EOP_LT,operand_kind),low_label);
            JOIN_BLOCK_CHAINS(first_block,newnode);
        }
        CURRENT_CODE_BLOCK=newnode=NEW_BLOCK();
        NEW_CODE_NODE(OP_CMP_W,0,LOW(first),LOW(second));
        SET_BLOCK_JUMP(COMPARE_OP_TO_JUMP(operation,TK_UINT),target);
        JOIN_BLOCK_CHAINS(newnode,low_label);
        JOIN_BLOCK_CHAINS(first_block,newnode);
        return;
    case TK_SHORT: case TK_USHORT: case TK_INT: case TK_UINT: case TK_NEAR_PTR: case TK_SEG_PTR:
        if(EXPR_W(_DI,EXPR_OP)==EOP_CONST && EXPR_UL(_DI,EXPR_LEFT)==0L) {
            if(EXPR_W(_SI,EXPR_OP)==EOP_AND && EXPR_W(EXPR_W(_SI,EXPR_LEFT),EXPR_OP)==EOP_REGISTER && EXPR_W(EXPR_W(_SI,EXPR_LEFT),EXPR_RIGHT)==0xFFFF)
                kind=FLAGS_BIT_TEST_JUMP_KIND(kind,_SI);
            else EMIT_TEST_ZERO(_SI);
            break;
        }
        PAIR();
        NEW_CODE_NODE(OP_CMP_W,0,LOW(first),LOW(second));
        break;
    case TK_CHAR: case TK_UCHAR:
        if(EXPR_W(_DI,EXPR_OP)==EOP_CONST && EXPR_UL(_DI,EXPR_LEFT)==0L) {
            EMIT_TEST_ZERO(_SI);
            break;
        }
        PAIR();
        NEW_CODE_NODE(OP_CMP_B,0,LOW(first),LOW(second));
        break;
    case TK_FLOAT: case TK_DOUBLE: case TK_LDOUBLE:
        GEN_FPU_COMPARE((unsigned int)GENERATE_EXPRESSION(_SI,1),
                      (unsigned int)GENERATE_EXPRESSION(_DI,1));
        break;
    case TK_HUGE_PTR:
        if(abs(EXPR_SC(_SI,EXPR_NODE_FLAGS))>abs(EXPR_SC(_DI,EXPR_NODE_FLAGS))) {
            first=GENERATE_EXPRESSION(_SI,1);
            second=GENERATE_EXPRESSION(_DI,1);
            NEW_CODE_NODE(OP_TO_AX_DX,0,LOW(first),HIGH(first));
            NEW_CODE_NODE(OP_TO_BX_CX,0,LOW(second),HIGH(second));
        } else {
            second=GENERATE_EXPRESSION(_DI,1);
            first=GENERATE_EXPRESSION(_SI,1);
            NEW_CODE_NODE(OP_TO_BX_CX,0,LOW(second),HIGH(second));
            NEW_CODE_NODE(OP_TO_AX_DX,0,LOW(first),HIGH(first));
        }
        EMIT_HELPER_CALL(STR_PCMP,REGS_GENERAL);
    }
    CNODE_W(CURRENT_CODE_BLOCK,CNODE_OP_COUNT)=CODE_OP_NEXT_INDEX-CNODE_W(CURRENT_CODE_BLOCK,CNODE_FIRST_OP);
    CNODE_W(CURRENT_CODE_BLOCK,CNODE_JUMP_KIND)=kind;
    CNODE_W(CURRENT_CODE_BLOCK,CNODE_TARGET)=target;
}
#undef LOW
#undef HIGH
#undef PAIR


extern unsigned int FLOW_BLOCK_POOL_SEG;

/* SET_BLOCK_JUMP: closes CURRENT_CODE_BLOCK's run of ops (sets CNODE_OP_COUNT) and ends
   the block with jump kind 'jump' to block 'target'; returns the block. */
static unsigned int near pascal SET_BLOCK_JUMP(unsigned int jump,
                                               unsigned int target)
{
    CNODE_W(CURRENT_CODE_BLOCK,CNODE_OP_COUNT) =
        CODE_OP_NEXT_INDEX - CNODE_W(CURRENT_CODE_BLOCK,CNODE_FIRST_OP);
    CNODE_W(CURRENT_CODE_BLOCK,CNODE_JUMP_KIND) = jump;
    CNODE_W(CURRENT_CODE_BLOCK,CNODE_TARGET) = target;
    return CURRENT_CODE_BLOCK;
}


extern int far pascal LOG2_POWER_OF_TWO(unsigned long);


/* FLAGS_BIT_TEST_JUMP_KIND: for '(_FLAGS & mask) == 0' or '!= 0' ('jump' JUMP_JE or
   JUMP_JNE) with a one-bit mask of a CPU flag (carry, parity, zero, sign or overflow),
   returns the jump kind that tests that flag directly; otherwise generates the test of
   'node' against zero (EMIT_TEST_ZERO) and returns 'jump'. */
static unsigned int near pascal FLAGS_BIT_TEST_JUMP_KIND(unsigned int jump,
                                             unsigned int node)
{
    unsigned int child;
    int bit;

    if (jump != JUMP_JE && jump != JUMP_JNE) {
        EMIT_TEST_ZERO(node);
        return jump;
    }
    child = EXPR_W(node, EXPR_RIGHT);
    if (EXPR_W(child, EXPR_OP) != EOP_CONST) {
        EMIT_TEST_ZERO(node);
        return jump;
    }
    bit = LOG2_POWER_OF_TWO(EXPR_L(child, EXPR_VALUE));
    if (bit < 0) {
        EMIT_TEST_ZERO(node);
        return jump;
    }
    switch (bit) {
    case 0:     /* carry */
        return jump == JUMP_JE ? JUMP_JNC : JUMP_JC;
    case 2:     /* parity */
        return jump == JUMP_JE ? JUMP_JNP : JUMP_JP;
    case 6:     /* zero */
        return jump == JUMP_JE ? JUMP_JNE : JUMP_JE;
    case 7:     /* sign */
        return jump == JUMP_JE ? JUMP_JNS : JUMP_JS;
    case 11:    /* overflow */
        return jump == JUMP_JE ? JUMP_JNO : JUMP_JO;
    }
    EMIT_TEST_ZERO(node);
    return jump;
}


/* RESULT_SETS_FLAGS: non-zero when the instruction that computes signed or plain node
   'node' already leaves the zero flag matching its result, so no compare with 0 is needed:
   add or subtract (4 when by the constant 1, which becomes INC or DEC, else 2), or, xor
   (2), and the in-place forms (3 for += 1 and -= 1, else 1). 0 for unsigned kinds. */
static unsigned int near pascal RESULT_SETS_FLAGS(unsigned int node)
{
        if (EXPR_FLAGS[EXPR_W(node, EXPR_KIND)] & UNSIGNED_KIND)
        return 0;
    {
        switch (EXPR_W(node, EXPR_OP)) {
        case EOP_ADD:
        case EOP_SUB:
            if (EXPR_W(EXPR_W(node, EXPR_RIGHT), EXPR_OP) == EOP_CONST) {
                if (EXPR_L(EXPR_W(node, EXPR_RIGHT), EXPR_VALUE) == 1L)
                    return 4;
            }
        case EOP_OR:
        case EOP_XOR:
            return 2;
        case EOP_ADD_ASSIGN:
        case EOP_SUB_ASSIGN:
            if (EXPR_W(EXPR_W(node, EXPR_RIGHT), EXPR_OP) == EOP_CONST) {
                if (EXPR_L(EXPR_W(node, EXPR_RIGHT), EXPR_VALUE) == 1L)
                    return 3;
            }
        case EOP_AND_ASSIGN:
        case EOP_OR_ASSIGN:
        case EOP_XOR_ASSIGN:
            return 1;
        }
    }
    return 0;
}


#define N(n) ((unsigned int far *)MK_FP(EXPR_POOL_SEG, (n)))
/* IS_IMMEDIATE_OPERAND: looking through casts, 1 when 'node' is a constant, 3 when it
   is the address of a symbol, else 0 (word 5 of a node is EXPR_LEFT). */
static int near pascal IS_IMMEDIATE_OPERAND(unsigned int node)
{
    while (*N(node) == EOP_CAST)
        node = N(node)[5];
    if (*N(node) == EOP_CONST)
        return 1;
    if (*N(node) != EOP_ADDR)
        return 0;
    if(*N(N(node)[5]) == EOP_SYMBOL)
        return 3;
    else
        return 0;
}
#undef N


/* COMPARE_OP_TO_JUMP: the jump kind for comparison operator 'index' (EOP_EQ to EOP_LE)
   on operands of kind 'kind': from the table of signed jumps for char, short, int, long
   and enum, else from the table of unsigned jumps. Both tables are addressed from
   OPERATOR_HELPER_NAME_TABLE and have one byte for each operator. */
static int near pascal COMPARE_OP_TO_JUMP(unsigned int index, int kind)
{
    switch (kind) {
    case TK_CHAR:
    case TK_SHORT:
    case TK_INT:
    case TK_LONG:
    case TK_ENUM:
        return ((signed char near *)((char near *)&OPERATOR_HELPER_NAME_TABLE+51))[index];
    default:
        return ((signed char near *)((char near *)&OPERATOR_HELPER_NAME_TABLE+45))[index];
    }
}


extern unsigned int STRING_POOL_SEG;
extern unsigned char OPTION_MEMORY_MODEL; extern unsigned char OPTION_WINDOWS_MODE;
extern unsigned int (far pascal *DECLARE_NAMED_GLOBAL_HOOK)(char near *,unsigned int);
extern unsigned int far pascal FIND_SEGMENT(unsigned int);
extern int far pascal STRING_COMPARE(char far *,char far *);
extern void far pascal APPEND_BLOCK_CHAIN(unsigned int,unsigned int,unsigned int);
extern unsigned int far pascal NEW_VARIABLE_NODE(unsigned int,unsigned int,unsigned int,unsigned char);

/* EMIT_STACK_CHECK: called when the function's outer scope opens (APPEND_BLOCK_CHAIN).
   Notes in ASM_OUTPUT_FLAGS (ASMF_DEFAULT_CODE) whether the code segment has the default
   name, which decides near or far helper calls. With the stack check option (not for
   Windows or interrupt functions) it appends blocks that compare SP with the stack limit
   variable and jump past the call of the overflow helper (STR_OVERFLOW): in the compact
   and large models and when DS is not SS, STR_STKLEN_2 with a jump if above; in the huge
   model the same, read through its far address; otherwise STR_BRKLVL with a jump if
   below. For frames over 200 bytes BP is compared with SP first, with a jump to the
   helper call if above. */
void far pascal EMIT_STACK_CHECK(void)
{
#ifdef TC101
    unsigned int code_segment,done_label,overflow_label,check_block,block,operand_node,condition,item,limit_symbol;
#else
    unsigned int item,block;
    unsigned int code_segment,overflow_label,check_block,operand_node,condition,limit_symbol,done_label;
#endif
    code_segment=FIND_SEGMENT(FUNCTION_CODE_SEGMENT);
    _BX=code_segment;
    _ES=SEGDEF_POOL_SEG;
    if (!STRING_COMPARE((char far *)MK_FP(STRING_POOL_SEG,ES_W(_BX,SEGDEF_NAME)),
                      (char far *)MK_FP(_DS,(unsigned)(STR_TEXT)))) ASM_OUTPUT_FLAGS|=ASMF_DEFAULT_CODE;
#ifndef TC101
    if (OPTION_WINDOWS_MODE) return;
#endif
    if (OPTION_STACK_CHECK==0) return;
    if (CODEGEN_CALL_CONV==CC_INTERRUPT) return;
    done_label=NEW_LABEL();
    if (FRAME_LOCALS_SIZE>200) {
        overflow_label=NEW_LABEL();
        CURRENT_CODE_BLOCK=check_block=NEW_BLOCK();
        item=NEW_CODE_NODE(OP_REG_W,0,REG_BP,0);
        operand_node=NEW_CODE_NODE(OP_REG_W,0,REG_SP,0);
        NEW_CODE_NODE(OP_CMP_W,0,item,operand_node);
        SET_BLOCK_JUMP(JUMP_JA,overflow_label);
        APPEND_BLOCK_CHAIN(FUNCTION_SERIAL,check_block,1);
    }
    CURRENT_CODE_BLOCK=check_block=NEW_BLOCK();
    if (OPTION_MEMORY_MODEL!=MM_HUGE) {
        if (OPTION_MEMORY_MODEL==MM_LARGE || OPTION_MEMORY_MODEL==MM_COMPACT || OPTION_DS_NOT_SS) {
            condition=JUMP_JA;
            limit_symbol=DECLARE_NAMED_GLOBAL_HOOK((char near *)(STR_STKLEN_2),0);
        } else {
            condition=JUMP_JB;
            limit_symbol=DECLARE_NAMED_GLOBAL_HOOK((char near *)(STR_BRKLVL),0);
        }
        item=NEW_VARIABLE_NODE(OP_VAR_W,limit_symbol,0,0);
    } else {
        limit_symbol=DECLARE_NAMED_GLOBAL_HOOK((char near *)(STR_STKLEN_2),0);
        item=NEW_VARIABLE_NODE(OP_VAR_ADDRESS,limit_symbol,0,0x10);
        operand_node=NEW_VARIABLE_NODE(OP_VAR_SEGMENT,limit_symbol,0,0x10);
        item=NEW_CODE_NODE(OP_MEM_W,0,item,operand_node);
        condition=JUMP_JA;
    }
    operand_node=NEW_CODE_NODE(OP_REG_W,0,REG_SP,0);
    NEW_CODE_NODE(OP_CMP_W,0,item,operand_node);
    SET_BLOCK_JUMP(condition,done_label);
    APPEND_BLOCK_CHAIN(FUNCTION_SERIAL,check_block,1);
    if (FRAME_LOCALS_SIZE>200) APPEND_BLOCK_CHAIN(FUNCTION_SERIAL,overflow_label,1);
    block=NEW_BLOCK();
    EMIT_HELPER_CALL(STR_OVERFLOW,0);
    CNODE_W(block,CNODE_OP_COUNT)=CODE_OP_NEXT_INDEX-CNODE_W(block,CNODE_FIRST_OP);
    APPEND_BLOCK_CHAIN(FUNCTION_SERIAL,block,1);
    APPEND_BLOCK_CHAIN(FUNCTION_SERIAL,done_label,1);
}


extern unsigned int (far pascal *SIZE_OF_TYPE_CHECKED_HOOK)(unsigned int);


/* PUSH_STRUCT_VALUE: pushes struct argument 'node': a struct of 1, 2 or 4 bytes is turned
   into an integer and 1 is returned so the caller pushes it as such; otherwise its
   address goes to DX:AX, its size made even to CX, the helper STR_SPUSH copies it onto
   the stack (the stack grows by the size: OP_ARGS_DROPPED with -size) and 0 is returned. */
unsigned int far pascal PUSH_STRUCT_VALUE(unsigned int node)
{
    unsigned int size;
    unsigned long value;
        size = SIZE_OF_TYPE_CHECKED_HOOK(*((unsigned int far *)MK_FP(EXPR_POOL_SEG, node + EXPR_TYPE)));
    if (size == 4 || size == 2 || size == 1) {
        NARROW_STRUCT_TO_SCALAR(node);
        return 1;
    }
    value = GENERATE_EXPRESSION(node, 1);
    NEW_CODE_NODE(OP_TO_AX_DX, 0, (unsigned int)value,
                 ((unsigned int near *)&value)[1]);
    if (size & 1)
        size++;
    NEW_CODE_NODE(OP_TO_BX_CX, 0, 0, NEW_CONSTANT_NODE(OP_CONST_W, (unsigned long)size));
    EMIT_HELPER_CALL(STR_SPUSH, 0x1050);
    NEW_CONSTANT_NODE(OP_ARGS_DROPPED, (unsigned long)(unsigned int)(-size));
    return 0;
}


#define LOW(v) ((unsigned int)(v))
#define HIGH(v) (((unsigned int near *)&(v))[1])

/* GENERATE_STRUCT_ASSIGN: struct assignment 'node': pushes the far addresses of the
   target and the source, puts the size in CX and calls STR_SCOPY (which pops 8 bytes);
   the value of the assignment, when 'mode' wants it, is the target generated again. */
unsigned long far pascal GENERATE_STRUCT_ASSIGN(unsigned int node, unsigned int mode)
{
#ifdef TC101
    register unsigned int target;
    register unsigned int source;
#else
    unsigned int target,cursor;
    unsigned int source;
#endif
    unsigned int size;
    unsigned long target_address;
    unsigned long source_address;

#ifdef TC101
    target = EXPR_W(node, EXPR_LEFT);
    source = EXPR_W(node, EXPR_RIGHT);
#else
    cursor = node;
    target = EXPR_W(cursor, EXPR_LEFT);
    source = EXPR_W(cursor, EXPR_RIGHT);
#endif
    size = SIZE_OF_TYPE_CHECKED_HOOK(EXPR_W(target, EXPR_TYPE));
    NEW_CONSTANT_NODE(OP_SPILL_REGS, REGS_CALL);
    target_address = GENERATE_EXPRESSION(target, 1);
    NEW_CODE_NODE(OP_PUSH_W, 0, HIGH(target_address), 0);
    NEW_CODE_NODE(OP_PUSH_W, 0, LOW(target_address), 0);
    source_address = GENERATE_EXPRESSION(source, 1);
    NEW_CODE_NODE(OP_PUSH_W, 0, HIGH(source_address), 0);
    NEW_CODE_NODE(OP_PUSH_W, 0, LOW(source_address), 0);
    NEW_CODE_NODE(OP_TO_BX_CX, 0, 0, NEW_CONSTANT_NODE(OP_CONST_W, (unsigned long)size));
    EMIT_HELPER_CALL(STR_SCOPY, 0x1040);
    NEW_CONSTANT_NODE(OP_ARGS_DROPPED, 8L);
    if (mode)
#ifdef TC101
        return GENERATE_EXPRESSION(target, mode);
    ((unsigned int near *)&target_address)[1] = 0;
    ((unsigned int near *)&target_address)[0] = 0;
#else
        return GENERATE_EXPRESSION(target, mode);
    target_address = 0L;
#endif
    return target_address;
}
#undef LOW
#undef HIGH


extern unsigned int (far pascal *MODE_HOOK)(unsigned int);

/* NARROW_STRUCT_TO_SCALAR: retypes struct node 'node' of 1, 2 or 4 bytes as unsigned
   char, unsigned int or unsigned long, and does the same to both sides of a struct
   assignment (EOP_C_INIT becomes EOP_ASSIGN). Other sizes are left alone. */
static void near pascal NARROW_STRUCT_TO_SCALAR(unsigned int node)
{
    unsigned int size;
    unsigned char kind;

    size = SIZE_OF_TYPE_CHECKED_HOOK(EXPR_W(node, EXPR_TYPE));
    if (size == 1)
        kind = TK_UCHAR;
    else if (size == 2)
        kind = TK_UINT;
    else if (size == 4)
        kind = TK_ULONG;
    else
        return;
    EXPR_W(node, EXPR_TYPE) = MODE_HOOK(kind);
    EXPR_W(node, EXPR_KIND) = kind;
    if (EXPR_W(node, EXPR_OP) == EOP_C_INIT)
        EXPR_W(node, EXPR_OP) = EOP_ASSIGN;
    if (EXPR_W(node, EXPR_OP) == EOP_ASSIGN) {
        NARROW_STRUCT_TO_SCALAR(EXPR_W(node, EXPR_LEFT));
        NARROW_STRUCT_TO_SCALAR(EXPR_W(node, EXPR_RIGHT));
    }
}


extern unsigned char OPTION_MEMORY_MODEL;
extern void far pascal STRING_COPY(char far *,char far *);
extern void far pascal STRING_APPEND(char far *,char far *);
/* EMIT_HELPER_CALL: builds a call op of the run-time helper 'helper', whose name gets
   the prefix for near calls (STR_N: tiny model or default code segment) or for far
   calls (STR_F) and is declared as a global. 'regs', a set of registers, goes into the
   call op's right operand: the register allocator frees these registers before the call
   (the registers the helper changes). */
#ifdef TC101
void far pascal EMIT_HELPER_CALL(char near *helper,unsigned int saved)
{
    char buffer[32];
#else
void far pascal EMIT_HELPER_CALL(char near *helper,unsigned int regs)
{
    char buffer[32];
    unsigned int saved = regs;
#endif
    unsigned int name;
    if (OPTION_MEMORY_MODEL == MM_TINY || (ASM_OUTPUT_FLAGS & ASMF_DEFAULT_CODE) != 0)
        STRING_COPY(buffer,(char far *)MK_FP(_DS,(unsigned)(STR_N)));
    else
        STRING_COPY(buffer,(char far *)MK_FP(_DS,(unsigned)(STR_F)));
    STRING_APPEND(buffer,helper);
    name=DECLARE_NAMED_GLOBAL_HOOK(buffer,1);
    if(ASM_OUTPUT_FLAGS & ASMF_DEFAULT_CODE)
        NEW_VARIABLE_NODE(OP_CALL_NEAR,name,saved,0x10);
    else
        NEW_VARIABLE_NODE(OP_CALL_FAR,name,saved,0x10);
}


/* EMIT_OPERATOR_HELPER: calls the helper for operator node 'node' from
   OPERATOR_HELPER_NAME_TABLE, indexed by operator*4 + value kind*2 bytes. */
void far pascal EMIT_OPERATOR_HELPER(unsigned int node)
{
        _BX = ((unsigned int far *)MK_FP(EXPR_POOL_SEG, node))[0];
    _BX <<= 2;
    _AX = ((unsigned int far *)MK_FP(EXPR_POOL_SEG, node))[1];
    _AX <<= 1;
    _BX += _AX;
    EMIT_HELPER_CALL((char near *)*(unsigned int near *)((char near *)OPERATOR_HELPER_NAME_TABLE + _BX), REGS_GENERAL);
}


#define LOW(v) (((unsigned int near *)&(v))[0])
#define HIGH(v) (((unsigned int near *)&(v))[1])

/* GENERATE_DEREF_OF_ADDRESS: '*(&node + amount)' read as the type of dereference node
   'deref'. When 'node' is 3 bytes or more than 4 the address is formed and read normally.
   Otherwise the value is generated and the wanted part taken from its registers, assuming
   it sits in DX:AX (probably a small struct returned by a function): byte 'amount' as AL,
   AH, DL or DH (OP_REG_B), the high word, or the middle two bytes moved into AX. */
static unsigned long near pascal GENERATE_DEREF_OF_ADDRESS(unsigned int deref, unsigned int node,
                                      unsigned int amount)
{
    unsigned int size;
    unsigned long result;

            size = SIZE_OF_TYPE_CHECKED_HOOK(EXPR_W(node,EXPR_TYPE));
    result = GENERATE_EXPRESSION(node,1);
    if (size == 3 || size > 4) {
        if (amount)
            LOW(result) = NEW_CODE_NODE(OP_ADD_W,0,LOW(result),
                                      NEW_CONSTANT_NODE(OP_CONST_W,(unsigned long)amount));
#ifdef TC101
        LOW(result) = NEW_CODE_NODE(CODE_OP_FOR_NODE(deref),0,LOW(result),HIGH(result));
        HIGH(result) = 0;
        return result;
#else
        return GENERATE_INDIRECT_LOAD(deref,result);
#endif
    }
    switch (EXPR_W(deref,EXPR_KIND)) {
    case TK_SHORT: case TK_USHORT: case TK_INT: case TK_UINT: case TK_NEAR_PTR: case TK_SEG_PTR:
        switch (amount) {
        case 1:
            NEW_CODE_NODE(OP_MOV_B,COPF_ASSIGN,NEW_CODE_NODE(OP_REG_W,0,REG_AX,0),
                                 NEW_CODE_NODE(OP_REG_W,0,REG_AX+1,0));
            NEW_CODE_NODE(OP_MOV_B,COPF_ASSIGN,NEW_CODE_NODE(OP_REG_W,0,REG_AX+1,0),
                                 NEW_CODE_NODE(OP_REG_W,0,REG_DX,0));
            LOW(result) = NEW_CONSTANT_NODE(OP_FROM_AX,0L);
            break;
        case 2:
            LOW(result) = HIGH(result);
        }
        HIGH(result) = 0;
        break;
    case TK_CHAR: case TK_UCHAR:
        switch (amount) {
#ifdef TC101
        case 1: LOW(result) = NEW_CODE_NODE(OP_REG_W,0,REG_AX+1,0); break;
        case 2: LOW(result) = HIGH(result); break;
        case 3: LOW(result) = NEW_CODE_NODE(OP_REG_W,0,REG_DX+1,0); break;
#else
        case 0: LOW(result) = NEW_CODE_NODE(OP_REG_B,0,REG_AX,0); break;
        case 1: LOW(result) = NEW_CODE_NODE(OP_REG_B,0,REG_AX+1,0); break;     /* AH */
        case 2: LOW(result) = NEW_CODE_NODE(OP_REG_B,0,REG_DX,0); break;
        case 3: LOW(result) = NEW_CODE_NODE(OP_REG_B,0,REG_DX+1,0); break;     /* DH */
#endif
        }
        HIGH(result) = 0;
    }
    return result;
}
#undef LOW
#undef HIGH


extern void far cdecl REPORT_FATAL(unsigned int);

#define LOW(v) (((unsigned int near *)&(v))[0])
#define HIGH(v) (((unsigned int near *)&(v))[1])

/* GENERATE_POST_DECREMENT: x--: the result is a copy of the old value (OP_COPY_B,
   OP_COPY_W, OP_COPY_W_SAME), then the variable is decreased in place by the right
   operand (SUB/SBB for longs; for huge pointers inline with the shift count STR_AHSHIFT
   when HUGE_PTR_AHSHIFT_MODE, else through the helpers STR_PDEA/STR_PINA on the address of
   the pointer). The huge pointer code asks for the operator again and so is the same text
   as in GENERATE_POST_INCREMENT. */
static unsigned long near pascal GENERATE_POST_DECREMENT(unsigned int node)
{
#ifdef TC101
    unsigned long first, second, result;
#else
    unsigned int item;
    unsigned long result, first, second;
    unsigned int temp1, temp2;
#endif
        first = GENERATE_EXPRESSION(EXPR_W(node,EXPR_LEFT),1);
    second = GENERATE_EXPRESSION(EXPR_W(node,EXPR_RIGHT),1);
    switch (EXPR_W(node,EXPR_KIND)) {
    default:
        REPORT_FATAL(MSG_IRREDUCIBLE_EXPRESSION);
    case TK_CHAR: case TK_UCHAR: case TK_SHORT: case TK_USHORT: case TK_INT: case TK_UINT: case TK_NEAR_PTR:
        HIGH(result) = 0;
        LOW(result) = NEW_CODE_NODE(OPER_OPCODE_KIND_OFFSET[EXPR_W(node,EXPR_KIND)]+OP_COPY_B,0,LOW(first),0);
        NEW_CODE_NODE(CODE_OP_FOR_NODE(node),COPF_ASSIGN,LOW(first),LOW(second));
        break;
    case TK_LONG: case TK_ULONG:
        LOW(result) = NEW_CODE_NODE(OP_COPY_W,0,LOW(first),0);
        HIGH(result) = NEW_CODE_NODE(OP_COPY_W_SAME,0,HIGH(first),0);
        NEW_CODE_NODE(OP_SUB_W_CARRY,COPF_ASSIGN|COPF_PAIR_FIRST,LOW(first),LOW(second));
        NEW_CODE_NODE(OP_SBB_W,COPF_ASSIGN|COPF_PAIR_SECOND,HIGH(first),HIGH(second));
        break;
    case TK_FAR_PTR:
        HIGH(result) = HIGH(first);
        LOW(result) = NEW_CODE_NODE(OP_COPY_W,0,LOW(first),0);
        NEW_CODE_NODE(CODE_OP_FOR_NODE(node),COPF_ASSIGN,LOW(first),LOW(second));
        break;
    case TK_HUGE_PTR:
#ifndef TC101
        if (HUGE_PTR_AHSHIFT_MODE) {
            LOW(result) = NEW_CODE_NODE(OP_COPY_W_SAME,0,LOW(first),0);
            HIGH(result) = NEW_CODE_NODE(OP_COPY_W_SAME,0,HIGH(first),0);
            temp1 = NEW_CONSTANT_NODE(OP_CONST_W,0L);
            temp2 = NEW_VARIABLE_NODE(OP_VAR_ADDRESS,DECLARE_NAMED_GLOBAL_HOOK((char near *)(STR_AHSHIFT),1),0,0x10);
            if (EXPR_W(node,EXPR_OP)==EOP_POSTINC) {
                NEW_CODE_NODE(OP_ADD_W_CARRY,COPF_ASSIGN|COPF_PAIR_FIRST,LOW(first),LOW(second));
                item = NEW_CODE_NODE(OP_ADC_W,COPF_PAIR_SECOND,temp1,HIGH(second));
            } else {
                NEW_CODE_NODE(OP_SUB_W_CARRY,COPF_ASSIGN|COPF_PAIR_FIRST,LOW(first),LOW(second));
                item = NEW_CODE_NODE(OP_ADC_W,COPF_PAIR_SECOND,temp1,HIGH(second));
            }
            item = NEW_CODE_NODE(OP_SHL_W,0,item,temp2);
            NEW_CODE_NODE(OP_SUB_W,COPF_ASSIGN,HIGH(first),item);
            break;
        } else
#endif
            first = GENERATE_ADDRESS_OF(EXPR_W(node,EXPR_LEFT),TK_FAR_PTR);
        NEW_CONSTANT_NODE(OP_SPILL_REGS,REGS_CX);
        NEW_CODE_NODE(OP_TO_BX_ES,0,LOW(first),HIGH(first));
        NEW_CODE_NODE(OP_TO_AX_DX,0,LOW(second),HIGH(second));
        if (EXPR_W(node,EXPR_OP)==EOP_POSTDEC)
            EMIT_HELPER_CALL(STR_PDEA,REGS_CALL);
        else
            EMIT_HELPER_CALL(STR_PINA,REGS_CALL);
        LOW(result) = NEW_CONSTANT_NODE(OP_FROM_AX,0L);
        HIGH(result) = NEW_CONSTANT_NODE(OP_FROM_DX,0L);
        break;
    }
    return result;
}
#undef LOW
#undef HIGH


#define LOW(v) (((unsigned int near *)&(v))[0])
#define HIGH(v) (((unsigned int near *)&(v))[1])

/* GENERATE_POST_INCREMENT: x++, the same with ADD/ADC. */
static unsigned long near pascal GENERATE_POST_INCREMENT(unsigned int node)
{
#ifdef TC101
    unsigned long first, second, result;
#else
    unsigned int item;
    unsigned long result, first, second;
    unsigned int temp2, temp1;
#endif
        first = GENERATE_EXPRESSION(EXPR_W(node,EXPR_LEFT),1);
    second = GENERATE_EXPRESSION(EXPR_W(node,EXPR_RIGHT),1);
    switch (EXPR_W(node,EXPR_KIND)) {
    default:
        REPORT_FATAL(MSG_IRREDUCIBLE_EXPRESSION);
    case TK_CHAR: case TK_UCHAR: case TK_SHORT: case TK_USHORT: case TK_INT: case TK_UINT: case TK_NEAR_PTR:
        LOW(result) = NEW_CODE_NODE(OPER_OPCODE_KIND_OFFSET[EXPR_W(node,EXPR_KIND)]+OP_COPY_B,0,LOW(first),0);
        HIGH(result) = 0;
        NEW_CODE_NODE(CODE_OP_FOR_NODE(node),COPF_ASSIGN,LOW(first),LOW(second));
        break;
    case TK_LONG: case TK_ULONG:
        LOW(result) = NEW_CODE_NODE(OP_COPY_W,0,LOW(first),0);
        HIGH(result) = NEW_CODE_NODE(OP_COPY_W_SAME,0,HIGH(first),0);
        NEW_CODE_NODE(OP_ADD_W_CARRY,COPF_ASSIGN|COPF_PAIR_FIRST,LOW(first),LOW(second));
        NEW_CODE_NODE(OP_ADC_W,COPF_ASSIGN|COPF_PAIR_SECOND,HIGH(first),HIGH(second));
        break;
    case TK_FAR_PTR:
        HIGH(result) = HIGH(first);
        LOW(result) = NEW_CODE_NODE(OP_COPY_W,0,LOW(first),0);
        NEW_CODE_NODE(CODE_OP_FOR_NODE(node),COPF_ASSIGN,LOW(first),LOW(second));
        break;
    case TK_HUGE_PTR:
#ifndef TC101
        if (HUGE_PTR_AHSHIFT_MODE) {
            LOW(result) = NEW_CODE_NODE(OP_COPY_W_SAME,0,LOW(first),0);
            HIGH(result) = NEW_CODE_NODE(OP_COPY_W_SAME,0,HIGH(first),0);
            temp1 = NEW_CONSTANT_NODE(OP_CONST_W,0L);
            temp2 = NEW_VARIABLE_NODE(OP_VAR_ADDRESS,DECLARE_NAMED_GLOBAL_HOOK((char near *)(STR_AHSHIFT),1),0,0x10);
            if (EXPR_W(node,EXPR_OP)==EOP_POSTINC) {
                NEW_CODE_NODE(OP_ADD_W_CARRY,COPF_ASSIGN|COPF_PAIR_FIRST,LOW(first),LOW(second));
                item = NEW_CODE_NODE(OP_ADC_W,COPF_PAIR_SECOND,temp1,HIGH(second));
            } else {
                NEW_CODE_NODE(OP_SUB_W_CARRY,COPF_ASSIGN|COPF_PAIR_FIRST,LOW(first),LOW(second));
                item = NEW_CODE_NODE(OP_ADC_W,COPF_PAIR_SECOND,temp1,HIGH(second));
            }
            item = NEW_CODE_NODE(OP_SHL_W,0,item,temp2);
            NEW_CODE_NODE(OP_ADD_W,COPF_ASSIGN,HIGH(first),item);
            break;
        } else
#endif
            first = GENERATE_ADDRESS_OF(EXPR_W(node,EXPR_LEFT),TK_FAR_PTR);
        NEW_CONSTANT_NODE(OP_SPILL_REGS,REGS_CX);
        NEW_CODE_NODE(OP_TO_BX_ES,0,LOW(first),HIGH(first));
        NEW_CODE_NODE(OP_TO_AX_DX,0,LOW(second),HIGH(second));
        if (EXPR_W(node,EXPR_OP)==EOP_POSTDEC)
            EMIT_HELPER_CALL(STR_PDEA,REGS_CALL);
        else
            EMIT_HELPER_CALL(STR_PINA,REGS_CALL);
        LOW(result) = NEW_CONSTANT_NODE(OP_FROM_AX,0L);
        HIGH(result) = NEW_CONSTANT_NODE(OP_FROM_DX,0L);
    }
    return result;
}
#undef LOW
#undef HIGH


#define LOW(v) (((unsigned int near *)&(v))[0])
#define HIGH(v) (((unsigned int near *)&(v))[1])

/* GENERATE_ADDRESS_OF: the address of object 'node' as a pointer of kind 'mode' (near:
   the offset only, _seg: the segment only, far and huge: both). '&*p' is just p. The
   segment is that of the symbol (OP_VAR_SEGMENT) for a symbol node, else SS; for
   EOP_ELLIPSIS the offset is the address behind the last named parameter (OP_VARARGS). */
static unsigned long near pascal GENERATE_ADDRESS_OF(unsigned int node, unsigned char mode)
{
    unsigned int segment;
    unsigned int offset;
    unsigned long result;
    if (EXPR_W(node,EXPR_OP) == EOP_DEREF)
        return GENERATE_EXPRESSION(EXPR_W(node,EXPR_LEFT),1);
    if (mode != TK_NEAR_PTR) {
        if (EXPR_W(node,EXPR_OP) == EOP_SYMBOL)
            segment = NEW_VARIABLE_NODE(OP_VAR_SEGMENT,EXPR_W(node,EXPR_LEFT),EXPR_W(node,EXPR_RIGHT),EXPR_B(node,EXPR_QUAL_FLAGS));
        else
            segment = NEW_CODE_NODE(OP_REG_W,0,REG_SS,0);
    }
    if (EXPR_W(node,EXPR_OP) == EOP_ELLIPSIS) {
        LOW(result) = NEW_CONSTANT_NODE(OP_VARARGS,0L);
        HIGH(result) = segment;
        return result;
    }
    if (mode != TK_SEG_PTR) {
        /* match: the same call in both arms */
        if (EXPR_W(node,EXPR_OP) == EOP_SYMBOL)
            offset = NEW_VARIABLE_NODE(OP_VAR_ADDRESS,EXPR_W(node,EXPR_LEFT),EXPR_W(node,EXPR_RIGHT),EXPR_B(node,EXPR_QUAL_FLAGS));
        else
            offset = NEW_VARIABLE_NODE(OP_VAR_ADDRESS,EXPR_W(node,EXPR_LEFT),EXPR_W(node,EXPR_RIGHT),EXPR_B(node,EXPR_QUAL_FLAGS));
    }
    switch (mode) {
    case TK_SEG_PTR:
        LOW(result) = segment;
        HIGH(result) = 0;
        break;
    case TK_FAR_PTR:
    case TK_HUGE_PTR:
        LOW(result) = offset;
        HIGH(result) = segment;
        break;
    case TK_NEAR_PTR:
        LOW(result) = offset;
        HIGH(result) = 0;
    }
    return result;
}
#undef LOW
#undef HIGH


extern unsigned int (far pascal *GET_TYPE_FLAGS_ALT_HOOK)(unsigned int);
extern unsigned int far pascal NEW_CODE_NODE(unsigned int, unsigned char,
                                           unsigned int, unsigned int);

/* DEFAULT_SEGMENT_NODE: for a dereference 'node' through a near pointer whose type names
   a segment (type flags 1 ES, 2 CS, 3 SS), an op for that segment register; else
   0 (the default DS). */
unsigned int far pascal DEFAULT_SEGMENT_NODE(unsigned int node)
{
    unsigned int kind;
    if (EXPR_W(EXPR_W(node, EXPR_LEFT), EXPR_KIND) == TK_NEAR_PTR) {
        kind = GET_TYPE_FLAGS_ALT_HOOK(EXPR_W(EXPR_W(node, EXPR_LEFT), EXPR_TYPE));
        switch (kind) {
        case 2:
            return NEW_CODE_NODE(OP_REG_W, 0, REG_CS, 0);
        case 3:
            return NEW_CODE_NODE(OP_REG_W, 0, REG_SS, 0);
        case 1:
            return NEW_CODE_NODE(OP_REG_W, 0, REG_ES, 0);
        }
    }
    return 0;
}


extern unsigned int far pascal NEW_CODE_NODE(unsigned int, unsigned char,
                                           unsigned int, unsigned int);

#define LOW(v) (((unsigned int near *)&(v))[0])
#define HIGH(v) (((unsigned int near *)&(v))[1])

/* GENERATE_INDIRECT_LOAD: reads the object 'node' points to, given 'address', an offset op
   (low word) and a segment op (high word, 0 for the default): one indirect op of the node's kind,
   or two (OP_MEM_W low word, OP_MEM_W_HIGH high word) for 32-bit values; a struct or union result is
   the address itself (with the segment its near pointer type implies, or offset 0 for a
   _seg pointer). */
static unsigned long near pascal GENERATE_INDIRECT_LOAD(unsigned int node, unsigned long address)
{
    unsigned long result;

    switch (EXPR_W(node, EXPR_KIND)) {
    default:
        HIGH(result) = 0;
        if (!HIGH(address))
            HIGH(address) = DEFAULT_SEGMENT_NODE(node);
        LOW(result) = NEW_CODE_NODE(CODE_OP_FOR_NODE(node), 0, LOW(address), HIGH(address));
        break;
    case TK_LONG: case TK_ULONG: case TK_FAR_PTR: case TK_HUGE_PTR:
        if (!HIGH(address))
            HIGH(address) = DEFAULT_SEGMENT_NODE(node);
        HIGH(result) = NEW_CODE_NODE(OP_MEM_W_HIGH, 0, LOW(address), HIGH(address));
        LOW(result) = NEW_CODE_NODE(OP_MEM_W, 0, LOW(address), HIGH(address));
        break;
    case TK_STRUCT: case TK_UNION:
        node = EXPR_W(node, EXPR_LEFT);
        if (EXPR_W(node, EXPR_KIND) == TK_NEAR_PTR) {
            LOW(result) = LOW(address);
            HIGH(result) = NEW_CODE_NODE(OP_REG_W, 0,
                SEGMENT_REGISTER_CODE(GET_TYPE_FLAGS_ALT_HOOK(EXPR_W(node, EXPR_TYPE))), 0);
        } else {
            if (EXPR_W(node, EXPR_KIND) == TK_SEG_PTR) {
                HIGH(result) = LOW(address);
                LOW(result) = NEW_CONSTANT_NODE(OP_CONST_W, 0L);
            } else {
                result = address;
            }
        }
    }
    return result;
}
#undef LOW
#undef HIGH


extern unsigned int far pascal NEW_CODE_NODE(unsigned int, unsigned char,
                                           unsigned int, unsigned int);
#define LOW(v) (((unsigned int near *)&(v))[0])
#define HIGH(v) (((unsigned int near *)&(v))[1])

/* GEN_DEREF_FAR_ADD_ASSIGN: for '*(p += n)' or '*(p -= n)' with a far pointer p, adds in
   place and returns a copy of p's new value as the address; returns low word 0 when
   'node' is not that shape (the high word is then not set; the caller tests the low one). */
static unsigned long near pascal GEN_DEREF_FAR_ADD_ASSIGN(unsigned int node)
{
    unsigned long result;
    unsigned long left;
    unsigned long right;

        /* match: only the low word is set when nothing is generated */
    LOW(result) = 0;
    if (EXPR_W(node, EXPR_KIND) != TK_FAR_PTR)
        return result;
    if (EXPR_W(node, EXPR_OP) != EOP_ADD_ASSIGN && EXPR_W(node, EXPR_OP) != EOP_SUB_ASSIGN)
        return result;
    right = GENERATE_EXPRESSION(EXPR_W(node, EXPR_RIGHT), 1);
    left = GENERATE_EXPRESSION(EXPR_W(node, EXPR_LEFT), 1);
    NEW_CODE_NODE(CODE_OP_FOR_NODE(node), COPF_ASSIGN, LOW(left), LOW(right));
    HIGH(result) = NEW_CODE_NODE(OP_COPY_W, 0, HIGH(left), 0);
    LOW(result) = NEW_CODE_NODE(OP_COPY_W_SAME, 0, LOW(left), 0);
    return result;
}
#undef LOW
#undef HIGH
