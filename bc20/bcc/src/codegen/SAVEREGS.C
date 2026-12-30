/* target: ovr158_C109UNIT */
/* Role: code generation: 8087 support (floating-point operations, compares, stores, the
   8087 register stack) and the saved-register pushes. Entry points: SWAP_OPERAND_OPCODE,
   GEN_FPU_BINARY_OP, GEN_FPU_COMPARE, GEN_FPU_STORE, PUSH_FLOAT_ARGUMENT,
   GEN_FLOAT_POSTINC_DEC, EMIT_FLOAT_CONSTANT, RESOLVE_STACK_BALANCE (+12 more). Map of all
   sources: docs/SOURCE-MAP.md. */
/* opts: -mm -G -O -Z -p -Y */
/* Overview: most of this file is the code generator's 8087
   support. It builds floating-point code ops (binary ops, compares, stores, float
   arguments, x++ on floats, constants) and keeps track of the 8087 register stack while
   the register allocator walks the ops (REGALLOC.C calls PUSH_EVAL_STACK,
   POP_EVAL_STACK_OPERANDS and SPILL_EVAL_STACK_TO_TEMPS). The 8087 stack has only eight
   registers; at an OP_SPILL_REGS op whose value is not used the values on it are
   spilled into 10-byte temporaries and reloaded when they are used; spills and reloads
   are register history entries (HIST_FPU_SPILL and HIST_FPU_RELOAD) that
   EMIT_REGISTER_HISTORY (EMITFUNC.C) replays. A reloaded value can end up above the
   other operand, so the reload records that the next op must use its operand-swapped
   form (SWAP_OPERAND_OPCODE).
   State: EVAL_STACK_TOP (top index, -1 when empty), EVAL_STACK_SPILLED (entries up to
   this index are in temporaries), EVAL_STACK_VALUES/EVAL_STACK_TEMPS (the op and the
   temporary of each level; level*2 indexes these interleaved word arrays), EVAL_STACK_MAX;
   FREE_SPILL_TEMPS/FREE_SPILL_TEMP_TOP (free spill temporaries), SCRATCH_TEMP_VARIABLE (one
   temporary for conversions, FLOAT_TEMP_NODE).
   The file also resolves stack offsets of pushed float arguments (RESOLVE_STACK_BALANCE)
   and fills and empties one 8087 register for each bit of FPU_SLOT_MASK around the
   function body (called from FRAME.C). No source writes FPU_SLOT_MASK, an uninitialised
   variable, so the mask is always 0 and no such code is ever made; with the case of a
   variable that lives in a register in EMIT_FPU_OP_ON_OPERAND and the loads of floating
   register parameters in FRAME.C it reads as support for floating register variables
   that was not finished (inferred).
   The 8087 ops come in families of three, float, double and long double in this order
   (OPCODE.H); the code here names the long double op and adds OPERAND_KIND_OPCODE_DELTA. */
#include <dos.h>
#include "RTL.H"
#include "DATA.H"
#include "OPCODE.H"
#include "POOL.H"


/* OPERAND_KIND_OPCODE_DELTA: how far the 8087 op for an operand of the size of op 'op'
   lies from the long double op of its family: reads the size class of the op's table
   entry (CODE_OP_INFO_TABLE+4: 4 float, 5 double, 6 long double) and returns 0 for the
   classes below 4 (integers), else the class less 6 (-2 float, -1 double, 0 long
   double). */
static int near pascal OPERAND_KIND_OPCODE_DELTA(unsigned int op)
{
    register int size;
    size = ((unsigned char near *)((char near *)&CODE_OP_INFO_TABLE+4))[
        *(unsigned char far *)MK_FP(CODE_OP_POOL_SEG, op << 2) * OP_INFO_SIZE];
    if (size < 4)
        return 0;
    else
        return size - 6;
}


/* SWAP_OPERAND_OPCODE: the operand-reversed form of 8087 op 'op': FSUB becomes FSUBR and
   FDIV becomes FDIVR (3 ops up), FSUBR and FDIVR go back; other ops are returned
   unchanged. */
int far pascal SWAP_OPERAND_OPCODE(register int op)
{
    if ((op >= OP_FSUB_FLT && op <= OP_FSUB_LDBL) ||
        (op >= OP_FDIV_FLT && op <= OP_FDIV_LDBL))
        return op + 3;
    else {
        if ((op >= OP_FSUBR_FLT && op <= OP_FSUBR_LDBL) ||
            (op >= OP_FDIVR_FLT && op <= OP_FDIVR_LDBL))
            return op - 3;
        else
            return op;
    }
}


extern unsigned int EXPR_POOL_SEG;
extern unsigned int far pascal NEW_CODE_NODE(unsigned int,unsigned char,unsigned int,unsigned int);
extern unsigned int far pascal CODE_OP_FOR_NODE(unsigned int);
/* GEN_FPU_BINARY_OP: builds the 8087 op for binary expression 'node' (its value kind is
   set to long double to pick the long double op of the family) on operand ops 'left' and
   'right'. If 'right' was generated before 'left' the operands are swapped and the
   reversed op is used. The op is sized by the operand that then stands on the right.
   Returns the new op. */
#ifdef TC101
unsigned int far pascal GEN_FPU_BINARY_OP(unsigned int node,unsigned int left,unsigned int right)
#else
unsigned int far pascal GEN_FPU_BINARY_OP(unsigned int node,register unsigned int left,register unsigned int right)
#endif
{
#ifdef TC101
    unsigned int swap;
    register unsigned int op;
#else
    unsigned int op,swap;
#endif
    *((unsigned int far *)MK_FP(EXPR_POOL_SEG,node+EXPR_KIND))=TK_LDOUBLE;
    op=CODE_OP_FOR_NODE(node);
    if(right<left) {
        op=SWAP_OPERAND_OPCODE(op);
        swap=left; left=right; right=swap;
    }
    return NEW_CODE_NODE(op+OPERAND_KIND_OPCODE_DELTA(right),0,left,right);
}


unsigned int far pascal FLOAT_TEMP_NODE(int kind, unsigned int offset);
extern unsigned int far pascal NEW_CONSTANT_NODE(unsigned int,long);

/* GEN_FPU_COMPARE: builds an 8087 compare (FCOMP sized by 'right') of ops 'left' and
   'right', then moves the 8087 status word into the CPU flags: FSTSW AX, which only the
   80287 has, when OPTION_FLOAT_MODE is 3, otherwise FSTSW into a word temporary that is
   then loaded into AX; FWAIT after the FSTSW, and at the end SAHF, so that the jumps for
   unsigned compares can follow (see REMAP_JUMP_KIND). */
#ifdef TC101
void far pascal GEN_FPU_COMPARE(unsigned int left,unsigned int right)
#else
void far pascal GEN_FPU_COMPARE(unsigned int left,register unsigned int right)
#endif
{
    NEW_CODE_NODE(OPERAND_KIND_OPCODE_DELTA(right)+OP_FCOMP_LDBL,0,left,right);
    if(OPTION_FLOAT_MODE==3) {
        NEW_CODE_NODE(OP_FSTSW,COPF_ASSIGN,NEW_CODE_NODE(OP_REG_W,0,REG_AX,0),0);
        NEW_CONSTANT_NODE(OP_FWAIT,0L);
        NEW_CODE_NODE(OP_TO_AX,0,NEW_CODE_NODE(OP_REG_W,0,REG_AX,0),0);
    } else {
        NEW_CODE_NODE(OP_FSTSW,COPF_ASSIGN,FLOAT_TEMP_NODE(TK_SHORT,0),0);
        NEW_CONSTANT_NODE(OP_FWAIT,0L);
        NEW_CODE_NODE(OP_TO_AX,0,FLOAT_TEMP_NODE(TK_SHORT,0),0);
    }
    NEW_CONSTANT_NODE(OP_SAHF,0L);
}


/* GEN_FPU_STORE: builds the store of 8087 value 'source' into 'destination' (FSTP
   sized by 'destination', working in place on it) followed by FWAIT; returns the store
   op. */
#ifdef TC101
unsigned int far pascal GEN_FPU_STORE(unsigned int target, unsigned int source)
#else
unsigned int far pascal GEN_FPU_STORE(unsigned int destination, unsigned int source)
#endif
{
#ifndef TC101
    register unsigned int target = destination;
#endif
    unsigned int result;

    result = NEW_CODE_NODE(OPERAND_KIND_OPCODE_DELTA(target) + OP_FSTP_LDBL, COPF_ASSIGN, target, source);
    NEW_CONSTANT_NODE(OP_FWAIT, 0L);
    return result;
}


extern unsigned int (far pascal *SIZE_OF_TYPE_CHECKED_HOOK)(unsigned int);
extern unsigned long far pascal GENERATE_EXPRESSION(unsigned int,unsigned int);

/* PUSH_FLOAT_ARGUMENT: passes floating argument 'node': SP is lowered by its size
   (OP_DROP_ARGS with -size), and the value is stored with the FSTP of its kind into the
   new stack slot (OP_STACK_SLOT, whose offset RESOLVE_STACK_BALANCE fills in later, hence
   STACK_BALANCE_NEEDED), then FWAIT. Returns the store op. */
unsigned int far pascal PUSH_FLOAT_ARGUMENT(register unsigned int node)
{
    register unsigned int result;
#ifdef TC101
    unsigned long value;
    unsigned int size;
    unsigned int store_op;
#else
    unsigned int store_op;
    unsigned long value;
    unsigned int size;
#endif
    store_op=EXPR_W(node,EXPR_KIND)+(OP_FSTP_FLT-TK_FLOAT);
    value=GENERATE_EXPRESSION(node,1);
    size=SIZE_OF_TYPE_CHECKED_HOOK(EXPR_W(node,EXPR_TYPE));
    NEW_CONSTANT_NODE(OP_DROP_ARGS,(unsigned long)(unsigned int)(-size));
    result=NEW_CONSTANT_NODE(OP_STACK_SLOT,0L);
    STACK_BALANCE_NEEDED=1;
    result=NEW_CODE_NODE(store_op,COPF_ASSIGN,result,(unsigned int)value);
    NEW_CONSTANT_NODE(OP_FWAIT,0L);
    return result;
}


extern unsigned int (far pascal *EXPAND_COMPOUND_ASSIGN_HOOK)(unsigned int);

/* GEN_FLOAT_POSTINC_DEC: x++ or x-- on a floating x (EOP_POSTINC/EOP_POSTDEC): loads x
   (the result), adds or subtracts 1 to a copy (FLD ST(0), FLD1 and the op of the
   compound assignment EXPAND_COMPOUND_ASSIGN_HOOK builds) and stores the copy back with
   FSTP. Returns the op that loaded x. The second parameter is not used. */
unsigned int far pascal GEN_FLOAT_POSTINC_DEC(register unsigned int node,unsigned int unused)
{
    unsigned int target,copy,one,op;
    register unsigned int result;
    EXPR_W(node,EXPR_KIND)=TK_LDOUBLE;
    op=CODE_OP_FOR_NODE(node);
    node=EXPAND_COMPOUND_ASSIGN_HOOK(node);
    result=GENERATE_EXPRESSION(EXPR_W(EXPR_W(node,EXPR_RIGHT),EXPR_LEFT),1);
    result=NEW_CODE_NODE(OPERAND_KIND_OPCODE_DELTA(result)+OP_FLD_LDBL,0,0,result);
    copy=NEW_CONSTANT_NODE(OP_FLD_ST,0L);
    one=NEW_CONSTANT_NODE(OP_FLD1,0L);
    copy=NEW_CODE_NODE(op,0,copy,one);
    target=GENERATE_EXPRESSION(EXPR_W(node,EXPR_LEFT),1);
    NEW_CODE_NODE(OPERAND_KIND_OPCODE_DELTA(target)+OP_FSTP_LDBL,COPF_ASSIGN,target,copy);
    return result;
}


/* COMPARE_TEN_BYTES: 0 when the two 10-byte long doubles are identical, else 1. */
static int near pascal COMPARE_TEN_BYTES(unsigned char far *first,
                                      unsigned char far *second)
{
    register int count;

    count = 10;
    while (--count >= 0) {
        if (*first != *second)
            return 1;
        first++;
        second++;
    }
    return 0;
}


extern unsigned char BCC_PACK_FLAG;
extern unsigned int (far pascal *STRING_LITERAL_SYMBOL_HOOK)(void);
extern void far pascal RTL_LONG_TO_LDOUBLE(long,void far *);
extern void far pascal RTL_LDOUBLE_ROUND_TO_FLOAT(void far *);
extern void far pascal RTL_LDOUBLE_TO_FLOAT(void far *,void far *);
extern void far pascal RTL_LDOUBLE_TO_DOUBLE(void far *,void far *);
extern unsigned int far pascal NEW_VARIABLE_NODE(unsigned int,unsigned int,unsigned int,unsigned char);
extern unsigned int far pascal BYTE_POOL_LENGTH(void);
extern unsigned int far pascal MERGE_DUPLICATE_BYTES(unsigned int);
extern void far pascal APPEND_POOL_BYTE(unsigned char);
#define OPERAND ((void far *)MK_FP(EXPR_POOL_SEG,node+10))

/* EMIT_FLOAT_CONSTANT: the op for floating constant 'node' (its long double at node+10).
   0.0 and 1.0 become FLDZ and FLD1. Other values are stored in the data byte pool in the
   smallest exact form (float when rounding to float loses nothing, else the node's own
   kind), at an even offset when BCC_PACK_FLAG is set and merged with an identical earlier
   copy, and read as a variable op at that offset of the string-literal symbol. */
unsigned int far pascal EMIT_FLOAT_CONSTANT(unsigned int node)
{
    unsigned char packed[10],value[10],zero[10],one[10];
    unsigned int offset;
    int i;
    int size,kind;
    RTL_LONG_TO_LDOUBLE(0L,zero);
    if (!COMPARE_TEN_BYTES(OPERAND,zero)) return NEW_CONSTANT_NODE(OP_FLDZ,0L);
    RTL_LONG_TO_LDOUBLE(1L,one);
    if (!COMPARE_TEN_BYTES(OPERAND,one)) return NEW_CONSTANT_NODE(OP_FLD1,0L);
    kind=*((unsigned int far *)MK_FP(EXPR_POOL_SEG,node+EXPR_KIND));
    RTL_MEMMOVE(packed,OPERAND,10);
    RTL_LDOUBLE_ROUND_TO_FLOAT(packed);
    if (!COMPARE_TEN_BYTES(packed,OPERAND)) kind=TK_FLOAT;
    RTL_MEMMOVE(value,OPERAND,10);
    switch (kind) {
    case TK_FLOAT:
        RTL_LDOUBLE_TO_FLOAT(value,packed);
        size=4;
        break;
    case TK_DOUBLE:
        RTL_LDOUBLE_TO_DOUBLE(value,packed);
        size=8;
        break;
    case TK_LDOUBLE:
        RTL_MEMMOVE(packed,OPERAND,10);
        size=10;
        break;
    }
    offset=BYTE_POOL_LENGTH();
    if (BCC_PACK_FLAG && (offset&1)) {
        APPEND_POOL_BYTE(0);
        ++offset;
    }
    for (i=0;i<size;++i) APPEND_POOL_BYTE(((unsigned char far *)packed)[i]);
    offset=MERGE_DUPLICATE_BYTES(offset);
    return NEW_VARIABLE_NODE(LEAF_OPCODE_KIND_OFFSET[kind]+OP_VAR_B,STRING_LITERAL_SYMBOL_HOOK(),offset,0);
}
#undef OPERAND


extern unsigned int FLOW_BLOCK_POOL_SEG;

/* RESOLVE_STACK_BALANCE: when STACK_BALANCE_NEEDED, walks all ops in block order counting
   how far SP has moved (pushes and PUSHF without a register -2, pops +2, history pushes
   and pops, the SP adjustments OP_DROP_ARGS and OP_ARGS_DROPPED) and stores the running
   value as the constant of each OP_STACK_SLOT, which OPERAND_FROM_NODE (EMITINSN.C) turns
   into a BP-relative address. The count carries on from block to block in the order of
   the list, whatever the jumps between the blocks are. */
void far pascal RESOLVE_STACK_BALANCE(void)
{
    unsigned int node;
#if defined(TC101) && defined(IDE)
    unsigned int cursor,index,count;
#endif
    register unsigned int history;
    register int balance;
    if(STACK_BALANCE_NEEDED==0) return;
    balance=0;
    for(node=CODE_BLOCK_LIST_HEAD;node;) {
#if !defined(TC101) || !defined(IDE)
        unsigned int cursor,index,count;
#endif
        index=CNODE_W(node,CNODE_FIRST_OP);
        cursor=index*4;
        history=CNODE_W(node,CNODE_HISTORY);
        count=CNODE_W(node,CNODE_OP_COUNT);
        while(count>0) {
            while(history<HISTORY_END_OFFSET &&
                  RHIST_W(history,RHIST_INSN_INDEX)==index) {
                switch((int)RHIST_B(history,RHIST_ACTION)) {
                case HIST_PUSH: balance-=2; break;
                case HIST_POP: balance+=2; break;
                }
                history+=RHIST_SIZE;
            }
            switch((int)COP_B(cursor,COP_OPCODE)) {
            case OP_PUSHF:
                if(COP_B(cursor,COP_REGISTER)!=REG_NONE) break;
            case OP_PUSH_B: case OP_PUSH_W:
                balance-=2;
                break;
            case OP_POP:
                balance+=2;
                break;
            case OP_DROP_ARGS: case OP_ARGS_DROPPED:
#ifdef TC101
                balance=balance+(int)OPND_W(cursor,OPND_LEFT);
#else
                balance+=(int)OPND_W(cursor,OPND_LEFT);
#endif
                break;
            case OP_STACK_SLOT:
                *((long far *)MK_FP(CODE_OPERAND_POOL_SEG,cursor))=(long)balance;
                break;
            }
            cursor+=4;
            ++index;
            --count;
        }
        while(history<HISTORY_END_OFFSET &&
              RHIST_W(history,RHIST_INSN_INDEX)==-index) {
            switch((int)RHIST_B(history,RHIST_ACTION)) {
            case HIST_PUSH: balance-=2; break;
            case HIST_POP: balance+=2; break;
            }
            history+=RHIST_SIZE;
        }
        node=CNODE_W(node,CNODE_NEXT);
    }
}


/* RESET_TEMP_POOL: forgets the spill temporaries, the scratch temporary and the 8087 stack
   depth (called by RELEASE_VARIABLE_TABLE after each function). */
void far pascal RESET_TEMP_POOL(void)
{
    FREE_SPILL_TEMP_TOP = -1;
    SCRATCH_TEMP_VARIABLE = 0;
    EVAL_STACK_MAX = -1;
}


unsigned int far pascal ACQUIRE_SPILL_TEMP(void);


extern unsigned int VARIABLE_TABLE_SEG;
extern unsigned int far pascal FIND_OR_ADD_VARIABLE(unsigned int, unsigned char, unsigned char);

/* ACQUIRE_SPILL_TEMP: a 10-byte temporary for an 8087 spill: a released one if any, else
   a new variable-table entry (long double, kept in memory). Returns the variable. */
unsigned int far pascal ACQUIRE_SPILL_TEMP(void)
{
    register unsigned int variable;
    if (FREE_SPILL_TEMP_TOP < 0) {
        variable = FIND_OR_ADD_VARIABLE(0, TK_LDOUBLE, 0);
        *((unsigned char far *)MK_FP(VARIABLE_TABLE_SEG, variable + VAR_FLAGS)) |= VARF_IN_MEMORY;
        *((unsigned int far *)MK_FP(VARIABLE_TABLE_SEG, variable + VAR_USE_COUNT)) = 1;
        return variable;
    } else
        return FREE_SPILL_TEMPS[FREE_SPILL_TEMP_TOP--];
}


/* RELEASE_SPILL_TEMP: gives spill temporary 'variable' back for reuse (at most 100 are
   kept; one more is not remembered). */
void far pascal RELEASE_SPILL_TEMP(unsigned int variable)
{
    if (FREE_SPILL_TEMP_TOP < 99) {
        FREE_SPILL_TEMP_TOP++;
        FREE_SPILL_TEMPS[FREE_SPILL_TEMP_TOP] = variable;
    }
}


extern unsigned int far pascal FIND_OR_ADD_VARIABLE(unsigned int,
    unsigned char, unsigned char);
extern unsigned int far pascal NEW_PLAIN_CODE_NODE(unsigned int,
    unsigned int, unsigned int);

/* FLOAT_TEMP_NODE: a variable op of type kind 'kind' reading the scratch temporary at
   offset 'offset'. The temporary is created on first use as a short and its kind grows to
   the largest 'kind' asked for (the kinds are compared by number, which follows their
   size for the integer and floating kinds used here), so it is big enough for every use
   (CGOPER.C uses it to move values between the CPU and the 8087). */
unsigned int far pascal FLOAT_TEMP_NODE(int kind, unsigned int offset)
{
    if (SCRATCH_TEMP_VARIABLE == 0) {
        SCRATCH_TEMP_VARIABLE = FIND_OR_ADD_VARIABLE(0, TK_SHORT, 0);
        *((unsigned char far *)MK_FP(VARIABLE_TABLE_SEG, SCRATCH_TEMP_VARIABLE + VAR_FLAGS)) |= VARF_IN_MEMORY;
        *((unsigned int far *)MK_FP(VARIABLE_TABLE_SEG, SCRATCH_TEMP_VARIABLE + VAR_USE_COUNT)) = 1;
    }
    if (*((unsigned char far *)MK_FP(VARIABLE_TABLE_SEG, SCRATCH_TEMP_VARIABLE + VAR_TYPE_KIND)) < kind)
        *((unsigned char far *)MK_FP(VARIABLE_TABLE_SEG, SCRATCH_TEMP_VARIABLE + VAR_TYPE_KIND)) = kind;
    return NEW_PLAIN_CODE_NODE(LEAF_OPCODE_KIND_OFFSET[kind] + OP_VAR_B, SCRATCH_TEMP_VARIABLE, offset);
}


extern unsigned int far pascal POOL_ALLOC(char far *pool, unsigned int size);

/* SPILL_EVAL_STACK_TO_TEMPS: before op number 'op_index', records a spill
   (HIST_FPU_SPILL) of every 8087 stack entry not yet spilled, from the top down, each
   into its own pooled temporary. */
void far pascal SPILL_EVAL_STACK_TO_TEMPS(unsigned int op_index)
{
    register unsigned int entry;
    register int level;
    for (level = EVAL_STACK_TOP; level > EVAL_STACK_SPILLED; level--) {
        entry = POOL_ALLOC((char far *)&REG_HISTORY_POOL_SEG, RHIST_SIZE);
        *((unsigned char far *)MK_FP(REG_HISTORY_POOL_SEG, entry + RHIST_ACTION)) = HIST_FPU_SPILL;
        *((unsigned int far *)MK_FP(REG_HISTORY_POOL_SEG, entry + RHIST_INSN_INDEX)) = op_index;
        *((unsigned char far *)MK_FP(REG_HISTORY_POOL_SEG, entry + RHIST_IS_WORD)) = 0;
        *((unsigned char far *)MK_FP(REG_HISTORY_POOL_SEG, entry + RHIST_REGISTER)) = 0;
        *((unsigned int far *)MK_FP(REG_HISTORY_POOL_SEG, entry + RHIST_VALUE_OP)) = EVAL_STACK_VALUES[level * 2];
        *((unsigned int far *)MK_FP(REG_HISTORY_POOL_SEG, entry + RHIST_PARTNER)) = ACQUIRE_SPILL_TEMP();
        EVAL_STACK_TEMPS[level * 2] = *((unsigned int far *)MK_FP(REG_HISTORY_POOL_SEG, entry + RHIST_PARTNER));
    }
    EVAL_STACK_SPILLED = EVAL_STACK_TOP;
}


/* FPU_STACK_OPERAND_OR_ZERO: returns op 'op' when its result is a value on the 8087
   stack (an OPF_FPU op that is neither dead nor folded into the instruction of its user;
   from an OP_SEQUENCE it goes to the left operand of the op on the right of the
   sequence, as often as that is a sequence again), else 0. */
unsigned int far pascal FPU_STACK_OPERAND_OR_ZERO(unsigned int op)
{
    register unsigned int slot;

    if (!op)
        return 0;
    slot = op << 2;
#ifndef TC101
    if (*((unsigned char far *)MK_FP(CODE_OP_POOL_SEG, slot + COP_FLAGS)) & COPF_DEAD)
        return 0;
#endif
    while (*((unsigned char far *)MK_FP(CODE_OP_POOL_SEG, slot)) == OP_SEQUENCE) {
        slot = *((unsigned int far *)MK_FP(CODE_OPERAND_POOL_SEG, slot + OPND_RIGHT)) << 2;
        op = *((unsigned int far *)MK_FP(CODE_OPERAND_POOL_SEG, slot));
        slot = op << 2;
    }
    if (*((unsigned char far *)MK_FP(CODE_OP_POOL_SEG, slot + COP_FLAGS)) & COPF_FOLDED)
        return 0;
    if ((*((unsigned long near *)(CODE_OP_INFO_TABLE +
        *((unsigned char far *)MK_FP(CODE_OP_POOL_SEG, slot)) * OP_INFO_SIZE)) & OPF_FPU) != 0L)
        return op;
    return 0;
}


/* RELOAD_SPILLED_EVAL_ENTRY: before op number 'op_index', records the reload
   (HIST_FPU_RELOAD) of spilled value 'op' from the top spilled level's temporary, which
   is released. RHIST_REGISTER is 1 when unspilled values remain above it, so the replay
   sets SWAP_OPCODE_FLAG. */
static void far pascal RELOAD_SPILLED_EVAL_ENTRY(unsigned int op, unsigned int op_index)
{
    register unsigned int entry;
    entry = POOL_ALLOC((char far *)&REG_HISTORY_POOL_SEG, RHIST_SIZE);
    *((unsigned char far *)MK_FP(REG_HISTORY_POOL_SEG, entry + RHIST_ACTION)) = HIST_FPU_RELOAD;
    *((unsigned int far *)MK_FP(REG_HISTORY_POOL_SEG, entry + RHIST_INSN_INDEX)) = op_index;
    *((unsigned char far *)MK_FP(REG_HISTORY_POOL_SEG, entry + RHIST_IS_WORD)) = 0;
    *((unsigned char far *)MK_FP(REG_HISTORY_POOL_SEG, entry + RHIST_REGISTER)) = EVAL_STACK_SPILLED < EVAL_STACK_TOP;
    *((unsigned int far *)MK_FP(REG_HISTORY_POOL_SEG, entry + RHIST_VALUE_OP)) = op;
    *((unsigned int far *)MK_FP(REG_HISTORY_POOL_SEG, entry + RHIST_PARTNER)) = EVAL_STACK_TEMPS[EVAL_STACK_SPILLED * 2];
    RELEASE_SPILL_TEMP(*((unsigned int far *)MK_FP(REG_HISTORY_POOL_SEG, entry + RHIST_PARTNER)));
    EVAL_STACK_SPILLED--;
}


/* POP_EVAL_STACK_OPERANDS: the op at record offset 'slot', op number 'op_index', consumes
   its 8087 operands: right (for an OP_SEQUENCE the left operand of its right op), then
   left (not for an OP_SEQUENCE), each reloaded first if it was spilled; EVAL_STACK_TOP
   drops accordingly. */
#ifdef TC101
void far pascal POP_EVAL_STACK_OPERANDS(unsigned int slot,unsigned int op_index)
#else
void far pascal POP_EVAL_STACK_OPERANDS(register unsigned int slot,unsigned int op_index)
#endif
{
#ifdef TC101
    unsigned int left;
    register unsigned int right;
    register int level;
#else
    unsigned int left,right;
    int level;
#endif
    level=EVAL_STACK_TOP;
#ifdef TC101
    right=((unsigned int far *)MK_FP(CODE_OPERAND_POOL_SEG,slot))[OPND_RIGHT/2];
#else
    right=OPND_W(slot,OPND_RIGHT);
#endif
    if (COP_B(slot,COP_OPCODE)==OP_SEQUENCE)
        right=OPND_W(right<<2,OPND_LEFT);
    right=FPU_STACK_OPERAND_OR_ZERO(right);
    if (right) {
        if (EVAL_STACK_SPILLED==level) RELOAD_SPILLED_EVAL_ENTRY(right,op_index);
        --level;
    }
    left=FPU_STACK_OPERAND_OR_ZERO(OPND_W(slot,OPND_LEFT));
    if (left) {
        if (COP_B(slot,COP_OPCODE)!=OP_SEQUENCE) {
            if (EVAL_STACK_SPILLED==level) RELOAD_SPILLED_EVAL_ENTRY(left,op_index);
            --level;
        }
    }
    EVAL_STACK_TOP=level;
}


/* PUSH_EVAL_STACK: op 'op' leaves its result on the 8087 stack. The depth is not
   checked against the eight registers of the 8087: EVAL_STACK_MAX, the deepest level
   reached, is kept here and read nowhere. */
void far pascal PUSH_EVAL_STACK(unsigned int op)
{
    EVAL_STACK_TOP++;
    EVAL_STACK_VALUES[EVAL_STACK_TOP * 2] = op;
    if (EVAL_STACK_TOP > EVAL_STACK_MAX)
        EVAL_STACK_MAX = EVAL_STACK_TOP;
}


extern void far pascal EMIT_INSN_NO_OPERANDS(unsigned int);
extern void far pascal EMIT_INSN_NODE(unsigned int,unsigned int);
extern void far pascal EMIT_INSN_NODE_REG(unsigned int,unsigned int,unsigned char);

/* EMIT_FPU_OP_ON_OPERAND: emits 8087 instruction 'insn' that works in place on the
   variable of variable op 'operand' (called from EMIT_BLOCK_INSTRUCTIONS). If the
   variable lives in a register (VARF_IN_REGISTER) the instruction takes the operand with
   register 0. Otherwise the reversed instruction is applied with the memory operand and
   the result stored back with FSTP; the 8087 has no arithmetic on a long double in
   memory, so a long double variable is loaded with FLD first and the reversed
   instruction has no operand. */
void far pascal EMIT_FPU_OP_ON_OPERAND(unsigned int insn,register unsigned int operand)
{
    unsigned int variable;
    register unsigned int slot;
    slot=operand*4;
    variable=OPND_W(slot,OPND_LEFT);
    if(VAR_B(variable,VAR_FLAGS)&VARF_IN_REGISTER) EMIT_INSN_NODE_REG(insn,operand,0);
    else {
        if(COP_B(slot,COP_OPCODE)==OP_VAR_LDBL) {
            EMIT_INSN_NODE(OP_FLD_LDBL,operand);
            EMIT_INSN_NO_OPERANDS(SWAP_OPERAND_OPCODE(insn));
            EMIT_INSN_NODE(OP_FSTP_LDBL,operand);
        } else {
            EMIT_INSN_NODE(SWAP_OPERAND_OPCODE(insn),operand);
            EMIT_INSN_NODE(OPERAND_KIND_OPCODE_DELTA(operand)+OP_FSTP_LDBL,operand);
        }
    }
}


/* REMAP_JUMP_KIND: the jump kind that tests the same condition as 'kind' after a compare
   whose operands stand the other way round, from JUMP_KIND_REMAP_TABLE: JB and JA change
   places, JBE and JAE too, JE and JNE stay; the table has 0xFF for the other kinds. Used
   for the 8087 compare without an operand (EMITFUNC.C). */
int far pascal REMAP_JUMP_KIND(register unsigned int kind)
{
    kind = JUMP_KIND_REMAP_TABLE[kind];
    return kind;
}


/* EMIT_FPU_SLOT_FILLS: emits one FLDZ for each bit set in FPU_SLOT_MASK, which fills
   that many registers of the 8087 stack at function entry (called from the prologue in
   FRAME.C). */
void far pascal EMIT_FPU_SLOT_FILLS(void)
{
    unsigned int bits = FPU_SLOT_MASK;

    while (bits != 0) {
        if (bits & 1)
            EMIT_INSN_NO_OPERANDS(OP_FLDZ);
        bits >>= 1;
    }
}


extern void far pascal EMIT_INSN_REG(unsigned int insn, unsigned char reg);

/* EMIT_FPU_SLOT_DROPS: empties those registers again at function exit: one OP_FPOP (FSTP
   ST(0)) for each, except that when 'returns_real' is not 0 (the function returns a
   floating value, which is on top of them) the first instruction is FSTP ST(count),
   which moves the result into the deepest of them so that it is on top when the others
   are dropped. */
void far pascal EMIT_FPU_SLOT_DROPS(unsigned int returns_real)
{
    int count;
    register unsigned int bits;

    count = 0;
    bits = FPU_SLOT_MASK;
    while (bits != 0) {
        count = count + (bits & 1);
        bits >>= 1;
    }
    if (returns_real != 0 && count > 0) {
        EMIT_INSN_REG(OP_FSTP_LDBL, count);
        count--;
    }
    while (count != 0) {
        EMIT_INSN_NO_OPERANDS(OP_FPOP);
        count--;
    }
}
