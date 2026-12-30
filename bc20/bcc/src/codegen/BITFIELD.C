/* target: ovr177_C215UNIT */
/* Role: bitfield load, store and increment. Entry points: GENERATE_BITFIELD_STORE,
   GENERATE_BITFIELD_OP_ASSIGN, GENERATE_BITFIELD_INC_DEC, NEW_SHIFT_NODE. Map of all
   sources: docs/SOURCE-MAP.md. */
/* opts: -mm -G -O -Z -p -Y */
/* Overview: code for bit-field accesses, called from GENERATE_EXPRESSION (CGEXPR.C) when
   it meets a bit-field node (EOP_BITFIELD: EXPR_LEFT the containing storage unit,
   EXPR_BIT_SHIFT the bit offset, EXPR_BIT_WIDTH the width). A field that fits in the low
   byte (shift+width <= 8) is accessed as a char, otherwise as an int. Loading extracts
   the field with shifts (signed: shift left to the top, then arithmetic right) or shift
   and mask (unsigned: UNSIGNED_KIND of the field's kind). Storing clears the field with
   AND and sets it with OR; increments read, add, mask and merge. Results are returned as
   an op pair packed in a long (low word: the op number of the value; high word 0).
   COPF_ASSIGN on an AND or OR means it works on its left operand in place (a
   read-modify-write of the storage unit). match: GENERATE_BITFIELD_INC_DEC holds its two
   nodes in _SI and _DI by name. */
#include <dos.h>
#include "DATA.H"
#include "OPCODE.H"
#include "EXPROP.H"
#include "POOL.H"


unsigned int far pascal NEW_SHIFT_NODE(unsigned int operand, unsigned int shift_op, int count);
extern unsigned int EXPR_POOL_SEG;
extern unsigned long far pascal GENERATE_EXPRESSION(unsigned int,unsigned int);
extern unsigned int far pascal NEW_CONSTANT_NODE(unsigned int,long);
extern unsigned int far pascal NEW_CODE_NODE(unsigned int,unsigned char,unsigned int,unsigned int);
#define LOW(v) (*((unsigned int near *)&(v)))
/* GENERATE_BITFIELD_LOAD: generates the value of bit-field node 'input'. Retypes the
   storage-unit node to char or int first, then generates it and isolates the field as
   described in the overview. */
#ifdef TC101
long far pascal GENERATE_BITFIELD_LOAD(unsigned int input)
{
    int mask;
    int shift,width;
    long value;
    unsigned int constant;
    register int amount;
    register unsigned int node;
#else
long far pascal GENERATE_BITFIELD_LOAD(register unsigned int input)
{
    int mask;
    long value;
    unsigned int constant;
    int shift,width;
    unsigned int node;
    register int amount;
#endif
        shift=EXPR_SC(input,EXPR_BIT_SHIFT);
    width=EXPR_SC(input,EXPR_BIT_WIDTH);
    node=EXPR_W(input,EXPR_LEFT);
    if(shift+width<=8) {
        EXPR_W(node,EXPR_KIND)=TK_CHAR;
        mask=255;
    } else {
        EXPR_W(node,EXPR_KIND)=TK_INT;
        mask=-1;
    }
    value=GENERATE_EXPRESSION(node,1);
    if(!(EXPR_FLAGS[EXPR_W(input,EXPR_KIND)]&UNSIGNED_KIND)) {
        amount=16-(shift+width);
        if(amount) LOW(value)=NEW_SHIFT_NODE(LOW(value),OP_SHL_W,amount);
        amount=16-width;
        if(amount) {
            LOW(value)=NEW_SHIFT_NODE(LOW(value),OP_SAR_W,amount);
            /* match: keeps the store of the result apart */
            amount=amount;
        }
    } else {
        amount=(1<<width)-1;
        if(shift) LOW(value)=NEW_SHIFT_NODE(LOW(value),OP_SHR_W,shift);
        constant=NEW_CONSTANT_NODE(OP_CONST_W,(long)(amount&mask));
        LOW(value)=NEW_CODE_NODE(OP_AND_W,0,LOW(value),constant);
    }
    return value;
}
#undef LOW


#define LOW(v) (((volatile unsigned int near *)&(v))[0])
#define HIGH(v) (((volatile unsigned int near *)&(v))[1])
/* GENERATE_BITFIELD_STORE: generates 'dest = source' for bit-field node 'dest'; 'keep'
   non-zero means the assigned value is needed as the result (it is then returned, masked
   to the field width and not sign-extended; without 'keep' the low word of the result is
   not set). A one-bit field set from a constant becomes a single OR or AND; a constant
   source is shifted at compile time; other sources are masked, shifted into place and
   ORed in after the field is cleared. */
unsigned long far pascal GENERATE_BITFIELD_STORE(unsigned int dest,register unsigned int source,unsigned int keep)
{
#ifdef TC101
    unsigned int temp;
    int mask,clear;
    unsigned long value,unit,result;
    int shift,width;
    unsigned int const_op,orop,andop;
#else
    unsigned long value,unit,result;
    unsigned int temp,const_op,orop,andop;
    int shift,width,mask,clear;
#endif
#ifdef TC101
    width=EXPR_SC(dest,EXPR_BIT_WIDTH);
    shift=EXPR_SC(dest,EXPR_BIT_SHIFT);
#else
    shift=EXPR_SC(dest,EXPR_BIT_SHIFT);
    width=EXPR_SC(dest,EXPR_BIT_WIDTH);
#endif
    mask=(1<<width)-1;
    clear=~(mask<<shift);
    if (shift+width<=8) {
        EXPR_W(EXPR_W(dest,EXPR_LEFT),EXPR_KIND)=TK_CHAR;
        const_op=OP_CONST_B;orop=OP_OR_B;andop=OP_AND_B;
        clear&=0xFF;mask&=0xFF;
    } else {const_op=OP_CONST_W;orop=OP_OR_W;andop=OP_AND_W;}
    if (width==1 && EXPR_W(source,EXPR_OP)==EOP_CONST) {
        unit=GENERATE_EXPRESSION(EXPR_W(dest,EXPR_LEFT),1);
        EXPR_L(source,EXPR_VALUE)&=1L;
        if (EXPR_L(source,EXPR_VALUE)) {
            temp=NEW_CONSTANT_NODE(const_op,(long)(1<<shift));
            LOW(unit)=NEW_CODE_NODE(orop,COPF_ASSIGN,LOW(unit),temp);
        } else {
            temp=NEW_CONSTANT_NODE(const_op,(long)clear);
            LOW(unit)=NEW_CODE_NODE(andop,COPF_ASSIGN,LOW(unit),temp);
        }
        LOW(result)=NEW_CONSTANT_NODE(OP_CONST_W,EXPR_L(source,EXPR_VALUE));
        HIGH(result)=0;
        return result;
    }
    if (EXPR_W(source,EXPR_OP)!=EOP_CONST) {
        value=GENERATE_EXPRESSION(source,1);
        LOW(value)=NEW_CODE_NODE(OP_AND_W,0,LOW(value),NEW_CONSTANT_NODE(OP_CONST_W,(long)mask));
    }
    unit=GENERATE_EXPRESSION(EXPR_W(dest,EXPR_LEFT),1);
    temp=NEW_CONSTANT_NODE(const_op,(long)clear);
    NEW_CODE_NODE(andop,COPF_ASSIGN,LOW(unit),temp);
    clear=shift;
    if (EXPR_W(source,EXPR_OP)==EOP_CONST) {
        EXPR_L(source,EXPR_VALUE)&=(long)mask;
        clear=EXPR_W(source,EXPR_LEFT)<<clear;
        if (clear) {
            LOW(value)=NEW_CONSTANT_NODE(const_op,(long)clear);
            NEW_CODE_NODE(orop,COPF_ASSIGN,LOW(unit),LOW(value));
        }
        if (keep) LOW(result)=NEW_CONSTANT_NODE(OP_CONST_W,EXPR_L(source,EXPR_VALUE));
    } else {
        if (keep) LOW(result)=NEW_CODE_NODE(OP_COPY_W,0,LOW(value),0);
        LOW(value)=NEW_SHIFT_NODE(LOW(value),OP_SHL_W,clear);
        NEW_CODE_NODE(orop,COPF_ASSIGN,LOW(unit),LOW(value));
    }
    HIGH(result)=0;
    return result;
}
#undef LOW
#undef HIGH


extern unsigned int (far pascal *EXPAND_COMPOUND_ASSIGN_HOOK)(unsigned int);

/* GENERATE_BITFIELD_OP_ASSIGN: compound assignment 'node' to a bit-field: rewritten by
   EXPAND_COMPOUND_ASSIGN_HOOK into 'field = field op value' and generated normally;
   'keep' non-zero when the value is needed. */
unsigned long far pascal GENERATE_BITFIELD_OP_ASSIGN(unsigned int node, unsigned int keep)
{
    return GENERATE_EXPRESSION(EXPAND_COMPOUND_ASSIGN_HOOK(node), keep);
}


extern int (far pascal *TREE_HAS_SIDE_EFFECTS_HOOK)(unsigned int);
extern unsigned int (far pascal *EXPAND_INC_DEC_HOOK)(unsigned int);
#define LOW(v) (((volatile unsigned int near *)&(v))[0])
#define HIGH(v) (((volatile unsigned int near *)&(v))[1])
/* GENERATE_BITFIELD_INC_DEC: x++ or x-- (EOP_POSTINC, EOP_POSTDEC) on a bit-field. The
   code also takes EOP_ADD_ASSIGN and EOP_SUB_ASSIGN nodes as ++x and --x (the step is
   always 1), but GENERATE_EXPRESSION sends only the postfix operators here. When the
   storage unit's address has side effects the node is rewritten
   through the hooks instead, so the address is evaluated once. Otherwise: copy the unit,
   add or subtract 1<<shift, mask to the field, clear the field in memory, OR the new bits
   in. With 'keep', the result is the old value (postfix) or the new one, extracted like
   GENERATE_BITFIELD_LOAD does. */
unsigned long far pascal GENERATE_BITFIELD_INC_DEC(unsigned int node,unsigned int keep)
{
    int value;
    unsigned int op;
#ifdef TC101
    unsigned int unit_node;
    unsigned long unit,result,updated;
    unsigned int mask;
#else
    unsigned long unit,result,updated;
    unsigned int mask,unit_node;
#endif
    _SI=node;
    _DI=EXPR_W(_SI,EXPR_LEFT);
    unit_node=EXPR_W(_DI,EXPR_LEFT);
    if (TREE_HAS_SIDE_EFFECTS_HOOK(unit_node)) {
        if (EXPR_W(_SI,EXPR_OP)==EOP_ADD_ASSIGN || EXPR_W(_SI,EXPR_OP)==EOP_SUB_ASSIGN)
            return GENERATE_EXPRESSION(EXPAND_COMPOUND_ASSIGN_HOOK(_SI),keep);
        else
            return GENERATE_EXPRESSION(EXPAND_INC_DEC_HOOK(_SI),keep);
    }
    value=1<<EXPR_SC(_DI,EXPR_BIT_SHIFT);
    unit=GENERATE_EXPRESSION(unit_node,1);
    mask=((1<<EXPR_SC(_DI,EXPR_BIT_WIDTH))-1)<<EXPR_SC(_DI,EXPR_BIT_SHIFT);
    HIGH(updated)=HIGH(result)=0;
    LOW(updated)=NEW_CODE_NODE(OP_COPY_W,0,LOW(unit),0);
    if (keep) {
        if ((int)EXPR_W(_SI,EXPR_OP)>EOP_SUB_ASSIGN) LOW(result)=NEW_CODE_NODE(OP_COPY_W,0,LOW(updated),0);
    }
    if (EXPR_W(_SI,EXPR_OP)==EOP_POSTINC || EXPR_W(_SI,EXPR_OP)==EOP_ADD_ASSIGN) op=OP_ADD_W;
    else op=OP_SUB_W;
    LOW(updated)=NEW_CODE_NODE(op,0,LOW(updated),NEW_CONSTANT_NODE(OP_CONST_W,(long)value));
    LOW(updated)=NEW_CODE_NODE(OP_AND_W,0,LOW(updated),NEW_CONSTANT_NODE(OP_CONST_W,(long)mask));
    unit=GENERATE_EXPRESSION(unit_node,1);
    NEW_CODE_NODE(OP_AND_W,COPF_ASSIGN,LOW(unit),NEW_CONSTANT_NODE(OP_CONST_W,(long)(unsigned int)~mask));
    unit=GENERATE_EXPRESSION(unit_node,1);
    NEW_CODE_NODE(OP_OR_W,COPF_ASSIGN,LOW(unit),LOW(updated));
    if (keep) {
        if ((int)EXPR_W(_SI,EXPR_OP)<=EOP_SUB_ASSIGN) LOW(result)=LOW(updated);
        if (EXPR_FLAGS[EXPR_W(_DI,EXPR_KIND)]&UNSIGNED_KIND) {
            value=(1<<EXPR_SC(_DI,EXPR_BIT_WIDTH))-1;
            LOW(result)=NEW_SHIFT_NODE(LOW(result),OP_SHR_W,(int)EXPR_SC(_DI,EXPR_BIT_SHIFT));
            LOW(result)=NEW_CODE_NODE(OP_AND_W,0,LOW(result),NEW_CONSTANT_NODE(OP_CONST_W,(long)value));
        } else {
            value=16-(EXPR_SC(_DI,EXPR_BIT_SHIFT)+EXPR_SC(_DI,EXPR_BIT_WIDTH));
            LOW(result)=NEW_SHIFT_NODE(LOW(result),OP_SHL_W,value);
            value=16-EXPR_SC(_DI,EXPR_BIT_WIDTH);
            LOW(result)=NEW_SHIFT_NODE(LOW(result),OP_SAR_W,value);
        }
    }
    return result;
}
#undef LOW
#undef HIGH


/* NEW_SHIFT_NODE: returns op 'operand' shifted with 'shift_op' (OP_SHL_W, OP_SHR_W or
   OP_SAR_W) by 'count' bits, or 'operand' itself when 'count' is 0. */
#ifdef TC101
unsigned int far pascal NEW_SHIFT_NODE(unsigned int operand, unsigned int shift_op, int count)
#else
unsigned int far pascal NEW_SHIFT_NODE(register unsigned int operand, unsigned int shift_op, register int count)
#endif
{
    if (count == 0)
        return operand;
    return NEW_CODE_NODE(shift_op, 0, operand, NEW_CONSTANT_NODE(OP_CONST_B, (long)(int)count));
}
