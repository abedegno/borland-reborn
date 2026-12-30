/* target: ovr157_C204UNIT */
/* Role: register allocator. Entry points: ALLOCATE_REGISTERS, GET_ASSIGNED_REGISTER,
   HIGH_BIT_INDEX. Map of all sources: docs/SOURCE-MAP.md. */
/* opts: -mm -y -G -O -Z -p -Y */
/* Overview: the register allocator, run once per function by GENERATE_FUNCTION_CODE
   after register variables are chosen. It is a local allocator: it walks each code and
   switch block's ops in order and gives every op whose result is used a register
   (COP_REGISTER) from the class its CODE_OP_INFO_TABLE entry allows. It never rewrites
   the ops: when a value must move it appends register history entries
   (REG_HISTORY_POOL_SEG, RECORD_REGISTER_MOVE: HIST_PUSH, HIST_POP, HIST_MOVE and
   HIST_EXCHANGE; the two 8087 actions come from SAVEREGS.C), which the emitter replays (EMITFUNC.C).
   Data: register classes are indexes into REG_CLASS_MASK_TABLE (allowed registers) and
   REG_CLASS_IS_WORD; an op's wanted class is COP_REG_CLASS (low 6 bits), first filled
   backwards from its users by COLLECT_REGISTER_HINTS. The table entry gives the operand
   classes (description[9] left, [10] right), the result class ([0x0B]) and the set of
   registers the op destroys ([0x0C], REGISTER_MASK_TABLE). Values computed but not yet
   used are 'live': LIVE_VALUE_POOL_SEG holds 4-byte entries (op, remaining uses
   LVAL_USE_COUNT) up to LIVE_VALUE_END; those below LIVE_VALUE_SPILL_END were pushed on
   the stack to free their register and are popped back in reverse order.
   ALLOCATABLE_REGISTER_MASK is the set free right now, BLOCK_FREE_REGISTER_MASK the set
   the current scope allows (no register variables); CLAIM_REGISTERS takes registers
   and records them in BLOCK_CLAIMED_REG_MASK, FUNCTION_CLAIMED_REG_MASK and the scope
   masks. Before each op, the registers its operands must be in are 'pending requests'
   (PENDING_REQUESTS, 12-byte struct Entry); RESOLVE_PENDING_REGISTERS satisfies them with
   moves, exchanges and pops. When no register is free, SPILL_REGISTER pushes the oldest
   live value. Special ops: OP_SELECT carries a value to the join of a ?: (the second
   arm's OP_SELECT names the first arm's as the register to use), OP_SEQUENCE is the joined
   value and takes the register of its left operand, OP_NEED_REGS and OP_SPILL_REGS carry
   a mask of registers that must be free (before calls and branches). Running out of
   registers or leaving values live at the end is fatal (MSG_REGISTER_ALLOCATION).
   Note: JUMP_OPT_CHANGED is declared here as an Entry array because it sits
   exactly one 12-byte entry before PENDING_REQUESTS, so
   JUMP_OPT_CHANGED+PENDING_REQUEST_COUNT is the last pending request; the name belongs to
   the jump optimiser's flag at that address. The _SI/_DI/_ES register code throughout is
   a shape kept for byte matching. */
#include <dos.h>
#include "DATA.H"
#include "OPCODE.H"
#include "MSG.H"
#include "POOL.H"
#include "VERSION.H"


static void near pascal COLLECT_REGISTER_HINTS(unsigned int node);
static void near pascal ALLOCATE_BLOCK_REGISTERS(unsigned int node);
extern unsigned int FLOW_BLOCK_POOL_SEG;
extern void far cdecl REPORT_FATAL(unsigned int);
extern unsigned int far pascal ALLOCATABLE_REGISTERS_MASK(void);
extern unsigned int far pascal BLOCK_FREE_REGISTERS(unsigned int);

/* ALLOCATE_REGISTERS: allocates registers for the current function: empties the history
   and live-value pools, collects register hints over the blocks from last to first, then
   walks the blocks from first to last: each block's CNODE_HISTORY is set to where its
   history entries start; scope entry and exit blocks change the registers allowed (those
   of register variables in scope are excluded; a scope exit goes back to the enclosing
   scope); code and switch blocks are allocated. Values still live after the last block
   are fatal (MSG_REGISTER_ALLOCATION). 'unused' is not read. */
void far pascal ALLOCATE_REGISTERS(unsigned int unused)
{
    register unsigned int node;

    HISTORY_END_OFFSET = 0;
    REG_HISTORY_POOL_FREE_LIST = 0;
    LIVE_VALUE_POOL_USED = 0;
    LIVE_VALUE_POOL_FREE_LIST = 0;
    node = CODE_BLOCK_LIST_TAIL;
    while (node) {
        switch (CNODE_W(node, CNODE_KIND)) {
        case BLOCK_CODE: case BLOCK_SWITCH:
            COLLECT_REGISTER_HINTS(node);
        }
        node = CNODE_W(node, CNODE_PREV);
    }
    LIVE_VALUE_SPILL_END = 0;
    LIVE_VALUE_END = 0;
    BLOCK_FREE_REGISTER_MASK = ALLOCATABLE_REGISTER_MASK = ALLOCATABLE_REGISTERS_MASK();
    node = CODE_BLOCK_LIST_HEAD;
    while (node) {
        CNODE_W(node, CNODE_HISTORY) = HISTORY_END_OFFSET;
        switch (CNODE_W(node, CNODE_KIND)) {
        case BLOCK_SCOPE_ENTRY:
            REGALLOC_SCOPE_NODE = node;
            BLOCK_FREE_REGISTER_MASK = ALLOCATABLE_REGISTER_MASK = BLOCK_FREE_REGISTERS(REGALLOC_SCOPE_NODE);
            break;
        case BLOCK_SCOPE_EXIT:
            REGALLOC_SCOPE_NODE = CNODE_W(REGALLOC_SCOPE_NODE, CNODE_SCOPE_PARENT);
            BLOCK_FREE_REGISTER_MASK = ALLOCATABLE_REGISTER_MASK = BLOCK_FREE_REGISTERS(REGALLOC_SCOPE_NODE);
            break;
        case BLOCK_CODE: case BLOCK_SWITCH:
            ALLOCATE_BLOCK_REGISTERS(node);
        }
        node = CNODE_W(node, CNODE_NEXT);
    }
#ifndef TC101
    if (LIVE_VALUE_END)
        REPORT_FATAL(MSG_REGISTER_ALLOCATION);
#endif
}


extern unsigned int VARIABLE_TABLE_SEG;
#define FLAGS (*((unsigned long near *)(entry+OP_INFO_FLAGS)))

/* TREE_USES_REGISTER_MASK: true when the operand tree of op 'node' reads a register
   variable living in exactly the register 'mask' (a one-bit mask). Ops whose operand
   words are not ops (OPF_NO_OPERANDS, OPF_NO_USE) stop the search. */
static int near pascal TREE_USES_REGISTER_MASK(unsigned int mask,unsigned int node)
{
    register unsigned int offset;
    register unsigned char near *entry;

#ifdef TC101
    if (node==0) return 0;
    offset=node*4;
    entry=CODE_OP_INFO_TABLE-OP_INFO_FLAGS+COP_B(offset,COP_OPCODE)*OP_INFO_SIZE;
#else
    offset=node*4;
    entry=CODE_OP_INFO_TABLE-OP_INFO_FLAGS+COP_B(offset,COP_OPCODE)*OP_INFO_SIZE;
    if (node==0) return 0;
#endif
    if (FLAGS&OPF_VARIABLE) {
        if (VAR_B(OPND_W(offset,OPND_LEFT),VAR_FLAGS)&VARF_IN_REGISTER)
            return (1<<VAR_B(OPND_W(offset,OPND_LEFT),VAR_REGISTER))==mask;
        else return 0;
    } else if (FLAGS&(OPF_NO_OPERANDS|OPF_NO_USE))
        return 0;
    else
        return TREE_USES_REGISTER_MASK(mask,OPND_W(offset,OPND_LEFT)) ||
           TREE_USES_REGISTER_MASK(mask,OPND_W(offset,OPND_RIGHT));
}
#undef FLAGS


static void near pascal NARROW_REGISTER_HINT(unsigned int op, unsigned int wanted);
extern unsigned int FLOW_BLOCK_POOL_SEG; extern unsigned int VARIABLE_TABLE_SEG;
extern unsigned int far pascal REGISTER_CLASS_FOR_SIZE(unsigned int,unsigned int);
extern unsigned int far pascal REFINE_KIND_10_OPERAND_STUB(unsigned int,unsigned int);
extern int far pascal IS_MARKED_MEM_OPERAND(unsigned int,unsigned int);
#define FLAGS(p) (*((unsigned long near *)((p)+OP_INFO_FLAGS)))

/* COLLECT_REGISTER_HINTS: walks block 'node''s ops backwards and passes register class
   wishes down to the operand ops (NARROW_REGISTER_HINT): from the operand classes in the
   table (REFINE_ADDRESS_CLASS for ops with a folded operand), from OP_SEQUENCE and
   OP_SELECT to their values, and, for ops that leave their result in their left
   operand's register (OPF_RESULT_IN_LEFT), the op's own wanted class to its left operand,
   unless the right operand needs that register or the class does not fit. */
static void near pascal COLLECT_REGISTER_HINTS(unsigned int node)
{
    register unsigned int op,op2;
    unsigned int count,wanted,mask,operand_mask;
    unsigned char near *description;
    count=CNODE_W(node,CNODE_OP_COUNT);
    op=(CNODE_W(node,CNODE_FIRST_OP)+count-1)*4;
    for (;count;--count,op-=4) {
        if (COP_B(op,COP_FLAGS)&COPF_DEAD) continue;
        description=CODE_OP_INFO_TABLE-OP_INFO_FLAGS+COP_B(op,COP_OPCODE)*OP_INFO_SIZE;
        if (FLAGS(description)&(OPF_VARIABLE|OPF_NO_OPERANDS|OPF_NO_USE)) continue;
        if (COP_B(op,COP_OPCODE)==OP_SEQUENCE) {
            /* the first argument is the count of ops still to walk, not a size: the class is
               11 unless the op is the first of its block */
            wanted=REGISTER_CLASS_FOR_SIZE(count,COP_B(op,COP_REG_CLASS));
            op2=OPND_W(op,OPND_RIGHT)*4;
            NARROW_REGISTER_HINT(op2,wanted);
            op2=OPND_W(op,OPND_LEFT)*4;
            NARROW_REGISTER_HINT(op2,wanted);
            continue;
        } else if (COP_B(op,COP_OPCODE)==OP_SELECT) {
            op2=OPND_W(op,OPND_LEFT)*4;
            NARROW_REGISTER_HINT(op2,COP_B(op,COP_REG_CLASS));
            continue;
        }
        if (COP_B(op,COP_FLAGS)&COPF_FOLDED) {
            if (OPND_W(op,OPND_LEFT)) {
                op2=OPND_W(op,OPND_LEFT)*4;
                if ((COP_B(op2,COP_FLAGS)&COPF_FOLDED)==0)
                    NARROW_REGISTER_HINT(op2,REFINE_KIND_10_OPERAND_STUB(description[OP_INFO(9)],OPND_W(op,OPND_RIGHT)));
            }
            if (OPND_W(op,OPND_RIGHT)) {
                op2=OPND_W(op,OPND_RIGHT)*4;
                if ((COP_B(op2,COP_FLAGS)&COPF_FOLDED)==0)
                    NARROW_REGISTER_HINT(op2,REFINE_KIND_10_OPERAND_STUB(description[OP_INFO(10)],OPND_W(op,OPND_LEFT)));
            }
        } else {
            if (OPND_W(op,OPND_RIGHT)) {
                op2=OPND_W(op,OPND_RIGHT)*4;
                if ((COP_B(op2,COP_FLAGS)&COPF_FOLDED)==0) NARROW_REGISTER_HINT(op2,description[OP_INFO(10)]);
            }
            if (OPND_W(op,OPND_LEFT)!=0) {
                op2=OPND_W(op,OPND_LEFT)*4;
                if (COP_B(op2,COP_FLAGS)&COPF_FOLDED) continue;
                NARROW_REGISTER_HINT(op2,description[OP_INFO(9)]);
                if ((FLAGS(description)&OPF_RESULT_IN_LEFT)==0) continue;
                operand_mask=REG_CLASS_MASK_TABLE[COP_B(op2,COP_REG_CLASS)];
                mask=REG_CLASS_MASK_TABLE[COP_B(op,COP_REG_CLASS)];
                if ((mask&REG_MASK_HIGH_BYTES) &&
                    (*((unsigned long near *)(CODE_OP_INFO_TABLE+COP_B(op2,COP_OPCODE)*OP_INFO_SIZE))&OPF_VARIABLE)) {
                    if (VAR_B(OPND_W(op2,OPND_LEFT),VAR_FLAGS)&VARF_IN_REGISTER) {
                        if ((REG_MASK_LOW_BYTES&(1<<VAR_B(OPND_W(op2,OPND_LEFT),VAR_REGISTER)))==0) continue;
                    }
                }
                if (IS_MARKED_MEM_OPERAND(mask,OPND_W(op,OPND_RIGHT)))
                    continue;
                if (mask!=0 && (operand_mask&mask)==mask) {
                    if (OPND_W(op,OPND_LEFT)>OPND_W(op,OPND_RIGHT) || !TREE_USES_REGISTER_MASK(mask,OPND_W(op,OPND_RIGHT)))
                        NARROW_REGISTER_HINT(op2,COP_B(op,COP_REG_CLASS));
                }
            }
        }
    }
}
#undef FLAGS


/* NARROW_REGISTER_HINT: sets op record 'op''s wanted class to 'wanted' when it has
   none yet, or when 'wanted' allows a subset of its current class of the same width. */
#ifdef TC101
static void near pascal NARROW_REGISTER_HINT(unsigned int op, unsigned int wanted)
{
    register unsigned int wanted_mask;
    unsigned int current_mask;

    if (COP_B(op, COP_REG_CLASS) != 0) {
        current_mask = REG_CLASS_MASK_TABLE[COP_B(op, COP_REG_CLASS)];
        wanted_mask = REG_CLASS_MASK_TABLE[wanted];
        if ((wanted_mask & current_mask) != wanted_mask)
            return;
        if (REG_CLASS_IS_WORD[COP_B(op, COP_REG_CLASS)] != REG_CLASS_IS_WORD[wanted])
            return;
    }
    COP_B(op, COP_REG_CLASS) = wanted;
}
#else
static void near pascal NARROW_REGISTER_HINT(register unsigned int op, unsigned int wanted)
{
    register unsigned int wanted_mask;
    unsigned int current_mask;

        _DX = wanted;
    if (*((unsigned char far *)MK_FP(CODE_OP_POOL_SEG, op + COP_REG_CLASS)) != 0) {
        current_mask = REG_CLASS_MASK_TABLE[*((unsigned char far *)MK_FP(CODE_OP_POOL_SEG, op + COP_REG_CLASS))];
        wanted_mask = REG_CLASS_MASK_TABLE[_DX];
        if ((wanted_mask & current_mask) != wanted_mask)
            return;
        if (REG_CLASS_IS_WORD[*((unsigned char far *)MK_FP(CODE_OP_POOL_SEG, op + COP_REG_CLASS))] !=
            REG_CLASS_IS_WORD[_DX])
            return;
    }
    _ES = CODE_OP_POOL_SEG;
    _AL = _DL;
    *((unsigned char far *)MK_FP(_ES, op + COP_REG_CLASS)) = _AL;
}
#endif


static void near pascal ENSURE_REGISTERS_FREE(unsigned int mask);
static void near pascal RESOLVE_PENDING_REGISTERS(unsigned int node,unsigned int mode);
STATIC_20 unsigned char near pascal PICK_FREE_REGISTER(unsigned int preferred, unsigned int allowed);
static void near pascal SPILL_REGISTER(void);
static void near pascal RECORD_REGISTER_MOVE(unsigned char action, unsigned char is_word, unsigned char reg, unsigned int value_op, unsigned int partner);
static unsigned char near pascal FIND_VALUE_REGISTER(unsigned int value);
static void near pascal RESOLVE_PENDING_NEXT_BLOCK(register unsigned int node);
static void near pascal CLAIM_REGISTERS(register unsigned int mask);
static void near pascal ADD_LIVE_VALUE(unsigned int value, unsigned char reg);
static void near pascal COUNT_REGISTER_USES(unsigned int node);
extern int far pascal IS_COPY_OR_LONG_MEM_PAIR(unsigned int);
extern int far pascal IS_LONG_MEM_PAIR(unsigned int);
extern unsigned char far pascal REGISTER_HINT_CODE(unsigned char,unsigned int);
extern void far pascal POP_EVAL_STACK_OPERANDS(unsigned int,unsigned int);
extern void far pascal SPILL_EVAL_STACK_TO_TEMPS(unsigned int);
extern void far pascal PUSH_EVAL_STACK(unsigned int);
#define FIELD(n) description[OP_INFO(n)]
#define FLAGS (*((unsigned long near *)(description+OP_INFO_FLAGS)))

/* ALLOCATE_BLOCK_REGISTERS: allocates the ops of block 'node' in order (CURRENT_INSN_INDEX
   is the op number, so history entries land before the right op). For each live op:
   operand requests are resolved; 8087 ops only update the 8087 stack model; registers the
   op destroys are freed; ops whose result is unused only handle their side effects; ops
   whose result is used get a register: a specific high byte when the wanted class is one,
   the operand's register for OPF_RESULT_IN_LEFT ops when allowed, else PICK_FREE_REGISTER.
   A result with uses ahead becomes a live value (ADD_LIVE_VALUE). At the end of a block
   marked CNODE_FLAGS 8 the next block's first op requests are resolved here, so values can
   flow into it. */
static void near pascal ALLOCATE_BLOCK_REGISTERS(unsigned int node)
{
#ifdef TC101
    unsigned int right,count,mask,allowed,temp;
    register unsigned char near *description;
    register unsigned int cursor;
#else
    unsigned int right,count,mask,allowed,temp;
    unsigned char near *description;
    unsigned int cursor;
#endif
    unsigned char previous;
    count=CNODE_W(node,CNODE_OP_COUNT);
    CURRENT_INSN_INDEX=CNODE_W(node,CNODE_FIRST_OP);
    cursor=CURRENT_INSN_INDEX*4;
    BLOCK_CLAIMED_REG_MASK=0;
    for(;count;--count,cursor+=4,++CURRENT_INSN_INDEX) {
        description=CODE_OP_INFO_TABLE-OP_INFO_FLAGS+COP_B(cursor,COP_OPCODE)*OP_INFO_SIZE;
        /* Register copies and long-pair reads use their operands' values one more time, so the
           live values they read get an extra expected use. */
        if(IS_COPY_OR_LONG_MEM_PAIR(cursor)) {
            COUNT_REGISTER_USES(OPND_W(cursor,OPND_LEFT));
            COUNT_REGISTER_USES(OPND_W(cursor,OPND_RIGHT));
        }
        if(COP_B(cursor,COP_FLAGS)&(COPF_FOLDED|COPF_DEAD)) continue;
        PENDING_RESULT_REGISTER=-1;
        if((FLAGS&(OPF_VARIABLE|OPF_NO_OPERANDS|OPF_NO_USE))==0L && (COP_B(cursor,COP_OPCODE)!=OP_SELECT || OPND_W(cursor,OPND_RIGHT)==0)) {
            if(count<=1 || !IS_LONG_MEM_PAIR(cursor))
                RESOLVE_PENDING_REGISTERS(CURRENT_INSN_INDEX,0);
            else
                RESOLVE_PENDING_REGISTERS(CURRENT_INSN_INDEX,1);
        }
        if(FLAGS&OPF_FPU) {
            COP_B(cursor,COP_REGISTER)=REG_NONE;
            if((FLAGS&OPF_VARIABLE)==0L) POP_EVAL_STACK_OPERANDS(cursor,CURRENT_INSN_INDEX);
            if((COP_B(cursor,COP_FLAGS)&(COPF_FOLDED|COPF_USED))==COPF_USED) PUSH_EVAL_STACK(CURRENT_INSN_INDEX);
            continue;
        }
        if(FIELD(0x0C))
            ENSURE_REGISTERS_FREE(REGISTER_MASK_TABLE[FIELD(0x0C)]);
        else if(COP_B(cursor,COP_OPCODE)==OP_NEED_REGS)
            ENSURE_REGISTERS_FREE(OPND_W(cursor,OPND_LEFT));
        else if((FLAGS&(OPF_VARIABLE|OPF_CALL))==(OPF_VARIABLE|OPF_CALL))
            ENSURE_REGISTERS_FREE(OPND_W(cursor,OPND_RIGHT));
        if((COP_B(cursor,COP_FLAGS)&COPF_USED)==0) {
            /* OP_SPILL_REGS with an unused result: spill until every register in its mask (OPND_LEFT) is free,
               and spill the 8087 stack. */
            if(COP_B(cursor,COP_OPCODE)==OP_SPILL_REGS) {
                while(LIVE_VALUE_SPILL_END<LIVE_VALUE_END &&
#ifdef TC101
                      (ALLOCATABLE_REGISTER_MASK&OPND_L(cursor,OPND_CONST_VALUE))!=OPND_L(cursor,OPND_CONST_VALUE))
#else
                      (ALLOCATABLE_REGISTER_MASK&OPND_W(cursor,OPND_LEFT))!=OPND_W(cursor,OPND_LEFT))
#endif
                    SPILL_REGISTER();
                SPILL_EVAL_STACK_TO_TEMPS(CURRENT_INSN_INDEX);
            } else if(COP_B(cursor,COP_OPCODE)==OP_SEQUENCE)
                POP_EVAL_STACK_OPERANDS(cursor,CURRENT_INSN_INDEX);
            else if(FLAGS&OPF_RESULT_IN_LEFT) {
                temp=1<<PENDING_RESULT_REGISTER;
                CLAIM_REGISTERS(temp);
                ALLOCATABLE_REGISTER_MASK|=temp&BLOCK_FREE_REGISTER_MASK;
            }
            continue;
        }
        if(COP_B(cursor,COP_OPCODE)==OP_SELECT) {
            /* OP_SELECT (a value carried to a ?: join): its register is the one of the value; in the
               second arm (right operand set) it must be the register the first arm's OP_SELECT got, so a
               move is recorded when they differ. */
            if(OPND_W(cursor,OPND_RIGHT)) {
                previous=COP_B(OPND_W(cursor,OPND_RIGHT)<<2,COP_REGISTER);
                right=OPND_W(cursor,OPND_LEFT)*4;
                COP_B(right,COP_REG_CLASS)=COP_B(cursor,COP_REG_CLASS)=
                    REGISTER_HINT_CODE(previous,CODE_OP_INFO_TABLE[COP_B(right,COP_OPCODE)*OP_INFO_SIZE+4]);
                mask=1<<previous;
            }
            RESOLVE_PENDING_REGISTERS(CURRENT_INSN_INDEX,0);
            if(OPND_W(cursor,OPND_RIGHT)==0) POP_EVAL_STACK_OPERANDS(cursor,CURRENT_INSN_INDEX);
            COP_B(cursor,COP_REGISTER)=FIND_VALUE_REGISTER(OPND_W(cursor,OPND_LEFT));
            if(OPND_W(cursor,OPND_RIGHT)!=0 && COP_B(cursor,COP_REGISTER)!=previous) {
                COP_B(cursor,COP_REGISTER)=PICK_FREE_REGISTER(mask,mask);
                RECORD_REGISTER_MOVE(HIST_MOVE,REG_CLASS_IS_WORD[FIELD(0x0B)],COP_B(cursor,COP_REGISTER),
                             OPND_W(cursor,OPND_LEFT),0);
            }
            continue;
        } else if(COP_B(cursor,COP_OPCODE)==OP_SEQUENCE) {
#ifdef TC101
            right=OPND_W(cursor,OPND_LEFT)*4;
            right=OPND_W(right,OPND_LEFT)*4;
#else
            right=cursor;
            do {
                right=OPND_W(right,OPND_LEFT)*4;
                right=OPND_W(right,OPND_LEFT)*4;
            } while(COP_B(right,COP_OPCODE)==OP_SEQUENCE);
#endif
            if((*((unsigned long near *)(CODE_OP_INFO_TABLE+COP_B(right,COP_OPCODE)*OP_INFO_SIZE))&OPF_FPU)!=0L) continue;
            COP_B(cursor,COP_REGISTER)=COP_B(OPND_W(cursor,OPND_LEFT)<<2,COP_REGISTER);
        } else if(COP_B(cursor,COP_OPCODE)==OP_MEM_W_HIGH && (COP_B(cursor,COP_REG_CLASS)&0x3F)==0x15 &&
                  OPND_W(cursor,OPND_RIGHT)!=0 && ((1<<REG_ES)&ALLOCATABLE_REGISTER_MASK)==0) {
            /* High word of an indirect long read that wants class 0x15 while ES is taken:
               use any register of the op's result class instead. */
            allowed=REG_CLASS_MASK_TABLE[FIELD(0x0B)];
            COP_B(cursor,COP_REGISTER)=PICK_FREE_REGISTER(allowed,allowed);
        } else if(FIELD(0x0B)!=0) {
            allowed=REG_CLASS_MASK_TABLE[FIELD(0x0B)];
            if(COP_B(cursor,COP_REG_CLASS)&0x3F)
                mask=REG_CLASS_MASK_TABLE[COP_B(cursor,COP_REG_CLASS)&0x3F];
            else
                mask=allowed;
            if((mask&REG_MASK_HIGH_BYTES)==mask && (mask&allowed)) {
                FAR_SC(CODE_OP_POOL_SEG,cursor,COP_REGISTER)=(FAR_SC(CODE_OP_POOL_SEG,cursor,COP_REG_CLASS)&0x3F)-1;
                continue;
            }
            if(FLAGS&OPF_RESULT_IN_LEFT) {
                if(allowed&(1<<PENDING_RESULT_REGISTER))
                    COP_B(cursor,COP_REGISTER)=PENDING_RESULT_REGISTER;
                else
                    COP_B(cursor,COP_REGISTER)=PICK_FREE_REGISTER(mask,allowed);
            } else
                COP_B(cursor,COP_REGISTER)=PICK_FREE_REGISTER(mask,allowed);
        } else
            continue;
        ADD_LIVE_VALUE(CURRENT_INSN_INDEX,COP_B(cursor,COP_REGISTER));
    }
    if(CNODE_W(node,CNODE_FLAGS)&8) RESOLVE_PENDING_NEXT_BLOCK(node);
}
#undef FIELD
#undef FLAGS


/* ENSURE_REGISTERS_FREE: spills live values until all registers in 'mask' are free, then
   marks them used for the scope chain without taking them out of the free set. */
static void near pascal ENSURE_REGISTERS_FREE(unsigned int mask)
{
    unsigned int saved;
    while (LIVE_VALUE_SPILL_END < LIVE_VALUE_END && (ALLOCATABLE_REGISTER_MASK & mask) != mask)
        SPILL_REGISTER();
    saved = ALLOCATABLE_REGISTER_MASK;
    CLAIM_REGISTERS(mask);
    ALLOCATABLE_REGISTER_MASK = saved;
}


/* GET_ASSIGNED_REGISTER: the register of op 'value', or REG_NONE when the op is 0 or is
   folded into its parent's operand. Used by the emitters. */
unsigned char far pascal GET_ASSIGNED_REGISTER(unsigned int value)
{
    register unsigned int index;
    if (value == 0)
        return REG_NONE;
    index = value << 2;
    if (((unsigned char far *)MK_FP(CODE_OP_POOL_SEG, index))[COP_FLAGS] & COPF_FOLDED)
        return REG_NONE;
    else
        return ((unsigned char far *)MK_FP(CODE_OP_POOL_SEG, index))[COP_REGISTER];
}


static void near pascal ADD_NODE_REGISTER_REQUESTS(unsigned int index, unsigned int mode);
static unsigned char near pascal ACQUIRE_VALUE_REGISTER(unsigned int node,unsigned int hint);
struct Entry {
    unsigned int node;
    signed char reg;
    unsigned char previous,reg_class;   /* reg_class: the class the instruction needs */
    signed char own_class;              /* the class the value's op wanted */
    unsigned int mask,own_mask;         /* the registers of reg_class and of own_class */
    int references;
};
extern struct Entry PENDING_REQUESTS[];

/* RESOLVE_PENDING_REGISTERS: gets the operands of op 'node' into the registers its
   instruction needs ('mode' goes to ADD_NODE_REGISTER_REQUESTS; it is 1 when
   IS_LONG_MEM_PAIR holds for the op and it is not the last of its block). The requests
   are collected first; spilled values are popped back; values in a wrong register are
   moved when the right one is free, otherwise two values swap places with an exchange
   (HIST_EXCHANGE). Finally each request's value is released when this was its last use
   or stays live when more uses follow, and PENDING_RESULT_REGISTER notes the register of
   the op's left operand. */
static void near pascal RESOLVE_PENDING_REGISTERS(unsigned int node,unsigned int mode)
{
#ifdef TC101
    struct Entry far *p;
    struct Entry far *q;
    int i,changed;
    unsigned int index;
#else
    struct Entry far *p;
    int i,changed;
    unsigned int index;
    struct Entry far *q;
#endif
    register int j;
    index=node*4;
    PENDING_REQUEST_COUNT=0;
    RESOLVED_REQUEST_COUNT=0;
    PENDING_REGISTER_MASK=0;
    SPILLED_REQUEST_COUNT=0;
    ADD_NODE_REGISTER_REQUESTS(node,mode);
    if (PENDING_REQUEST_COUNT==0) return;
    if (RESOLVED_REQUEST_COUNT==PENDING_REQUEST_COUNT) goto finalize;
    if (PENDING_REQUEST_COUNT==1) {
        PENDING_REQUESTS[0].reg=ACQUIRE_VALUE_REGISTER(PENDING_REQUESTS[0].node,PENDING_REQUESTS[0].own_class);
        goto finalize;
    }
    if (SPILLED_REQUEST_COUNT>=PENDING_REQUEST_COUNT) {
        for (i=0,p=PENDING_REQUESTS;i<PENDING_REQUEST_COUNT;p++,i++)
            p->reg=ACQUIRE_VALUE_REGISTER(p->node,p->own_class);
        goto finalize;
    }
    for (;;) {
        changed=0;
        for (i=0,p=PENDING_REQUESTS;i<PENDING_REQUEST_COUNT;p++,i++) {
            if (p->reg==-1) continue;
            if (((1<<p->reg)&p->mask)==0 &&
                (p->mask&PENDING_REGISTER_MASK)==0) {
                p->reg=ACQUIRE_VALUE_REGISTER(p->node,p->own_class);
                p->mask=1<<p->reg;
                RESOLVED_REQUEST_COUNT++;
                changed=1;
            }
        }
        if (RESOLVED_REQUEST_COUNT==PENDING_REQUEST_COUNT-SPILLED_REQUEST_COUNT) break;
        if (changed) continue;
        for (i=0,p=PENDING_REQUESTS;i<PENDING_REQUEST_COUNT;p++,i++) {
            if ((1<<p->reg)&p->mask) continue;
            for (q=PENDING_REQUESTS,j=0;((1<<p->reg)&q->mask)==0 && j<PENDING_REQUEST_COUNT;q++,j++) ;
            if (j<PENDING_REQUEST_COUNT) {
                RECORD_REGISTER_MOVE(HIST_EXCHANGE,0,q->reg,p->node,q->node);
                i=q->reg;
                q->reg=p->reg;
                p->reg=(signed char)i;
                RESOLVED_REQUEST_COUNT++;
                if (((1<<q->reg)&q->mask) && ((1<<p->reg)&q->mask)==0)
                    RESOLVED_REQUEST_COUNT++;
            } else REPORT_FATAL(MSG_REGISTER_ALLOCATION);
            break;
        }
        if (RESOLVED_REQUEST_COUNT==PENDING_REQUEST_COUNT-SPILLED_REQUEST_COUNT) break;
    }
    for (i=0,p=PENDING_REQUESTS;i<PENDING_REQUEST_COUNT;p++,i++)
        if (p->reg==-1) p->reg=ACQUIRE_VALUE_REGISTER(p->node,p->own_class);
finalize:
    p=PENDING_REQUESTS;
    while (PENDING_REQUEST_COUNT) {
        if (p->references>1) ADD_LIVE_VALUE(p->node,p->reg);
#ifdef TC101
        else if (BLOCK_FREE_REGISTER_MASK&(1<<p->reg))
#else
        else if (p->references && (BLOCK_FREE_REGISTER_MASK&(1<<p->reg)))
#endif
            ALLOCATABLE_REGISTER_MASK|=1<<p->reg;
        if (*((unsigned int far *)MK_FP(CODE_OPERAND_POOL_SEG,index))==p->node) PENDING_RESULT_REGISTER=p->reg;
        p++;
        --PENDING_REQUEST_COUNT;
    }
    PENDING_REGISTER_MASK=0;
}


static void near pascal ADD_OPERAND_REQUEST(register unsigned int op, unsigned int mode, unsigned int reg_class);
static void near pascal ADD_REGISTER_REQUEST(unsigned int node,unsigned int mode);
#define FLAGS (*((unsigned long near *)(description+OP_INFO_FLAGS)))
#define FIELD(n) description[OP_INFO(n)]

/* ADD_NODE_REGISTER_REQUESTS: adds requests for the operands of op 'index': for a leaf only
   the leaf itself (when it has a register and is not folded); otherwise each operand with
   the operand class from the table (refined for folded operands). Folded operands are
   searched recursively (ADD_OPERAND_REQUEST). With 'mode' 0 a leaf whose COP_REG_CLASS has
   bit 0x80 is requested even when it is folded. */
static void near pascal ADD_NODE_REGISTER_REQUESTS(unsigned int index, unsigned int mode)
{
    unsigned int first;
    unsigned int second;
    unsigned int node;
    unsigned char near *description;

    node = index * 4;
    description = CODE_OP_INFO_TABLE - OP_INFO_FLAGS + COP_B(node, COP_OPCODE) * OP_INFO_SIZE;
    if (FLAGS & OPF_NO_USE)
        return;
    if (FLAGS & (OPF_VARIABLE|OPF_NO_OPERANDS)) {
        if (FLAGS & OPF_FPU)
            return;
        if ((COP_B(node, COP_REG_CLASS) & 0x80) && mode == 0)
            ADD_REGISTER_REQUEST(index, 0);
        else if ((COP_B(node, COP_FLAGS) & COPF_FOLDED) == 0)
            ADD_REGISTER_REQUEST(index, 0);
    } else {
        if (COP_B(node, COP_FLAGS) & COPF_FOLDED) {
            first = REFINE_KIND_10_OPERAND_STUB(FIELD(9), OPND_W(node, OPND_RIGHT));
            second = REFINE_KIND_10_OPERAND_STUB(FIELD(10), OPND_W(node, OPND_LEFT));
        } else {
            first = FIELD(9);
            second = FIELD(10);
        }
        ADD_OPERAND_REQUEST(OPND_W(node, OPND_LEFT), mode, first);
#ifndef TC101
        if (COP_B(node, COP_OPCODE) != OP_SELECT)
#endif
            ADD_OPERAND_REQUEST(OPND_W(node, OPND_RIGHT), mode, second);
    }
}
#undef FLAGS
#undef FIELD


/* ADD_OPERAND_REQUEST: requests register class 'reg_class' for operand op 'op', or looks
   inside it when it is folded ('mode' is the mode for that); 8087 values need no CPU
   register. */
static void near pascal ADD_OPERAND_REQUEST(register unsigned int op,
                                      unsigned int mode,
                                      unsigned int reg_class)
{
    register unsigned int entry;

    if (op) {
        entry = op << 2;
        if (*((unsigned char far *)MK_FP(CODE_OP_POOL_SEG, entry + COP_FLAGS)) & COPF_FOLDED) {
            ADD_NODE_REGISTER_REQUESTS(op, mode);
            return;
        }
        if ((*((unsigned long near *)(CODE_OP_INFO_TABLE +
            *((unsigned char far *)MK_FP(CODE_OP_POOL_SEG, entry)) * OP_INFO_SIZE)) & OPF_FPU) == 0L)
            ADD_REGISTER_REQUEST(op, reg_class);
    }
}


/* PICK_FREE_REGISTER: returns the lowest free register in mask 'allowed', preferring those
   also in 'preferred' that no pending request holds; spills live values until one is free. */
STATIC_20 unsigned char near pascal PICK_FREE_REGISTER(unsigned int preferred,
                                               unsigned int allowed)
{
    unsigned int bits;
    unsigned char position;
    unsigned int mask;

    if (preferred & allowed) {
        mask = allowed & preferred;
        if ((mask & PENDING_REGISTER_MASK) != mask && (BLOCK_FREE_REGISTER_MASK & mask))
            allowed = mask;
    }
    for (;;) {
#ifdef TC101
        bits = ALLOCATABLE_REGISTER_MASK & allowed;
        position = 0;
#else
        position = 0;
        bits = ALLOCATABLE_REGISTER_MASK & allowed;
#endif
        if (bits) {
            mask = 1;
            while (mask) {
                if ((mask & bits) == mask)
                    return position;
                mask <<= 1;
                position++;
            }
        }
        SPILL_REGISTER();
    }
}


/* SPILL_REGISTER: frees the register of the oldest unspilled live value: normally by
   PUSHing it (HIST_PUSH) and moving LIVE_VALUE_SPILL_END past it; when the current op is
   itself a PUSH, which would upset the stack order, the value is moved to
   another free register instead. */
static void near pascal SPILL_REGISTER(void)
{
#ifdef TC101
    unsigned char selected;
    unsigned int reg_class;
#else
    unsigned int reg_class;
    unsigned char selected;
#endif
    register unsigned int slot;
    register unsigned int offset;
    for (slot=LIVE_VALUE_SPILL_END;slot<LIVE_VALUE_END &&
         *((unsigned int far *)MK_FP(LIVE_VALUE_POOL_SEG,slot))==0;slot+=4) ;
    if (slot>=LIVE_VALUE_END) REPORT_FATAL(MSG_REGISTER_ALLOCATION);
    offset=CURRENT_INSN_INDEX*4;
    if (COP_B(offset,COP_OPCODE)==OP_PUSH_W || COP_B(offset,COP_OPCODE)==OP_PUSH_B) {
        if (ALLOCATABLE_REGISTER_MASK&BLOCK_FREE_REGISTER_MASK) {
            selected=PICK_FREE_REGISTER(ALLOCATABLE_REGISTER_MASK,ALLOCATABLE_REGISTER_MASK);
            offset=LVAL_W(slot,LVAL_OP)*4;
            reg_class=COP_B(offset,COP_REG_CLASS)&0x3F;
            ALLOCATABLE_REGISTER_MASK|=(1<<FIND_VALUE_REGISTER(*((unsigned int far *)MK_FP(LIVE_VALUE_POOL_SEG,slot))))&BLOCK_FREE_REGISTER_MASK;
            RECORD_REGISTER_MOVE(HIST_MOVE,REG_CLASS_IS_WORD[reg_class],selected,
                          *((unsigned int far *)MK_FP(LIVE_VALUE_POOL_SEG,slot)),0);
            ALLOCATABLE_REGISTER_MASK&=~(1<<selected);
        } else REPORT_FATAL(MSG_REGISTER_ALLOCATION);
    } else {
        ALLOCATABLE_REGISTER_MASK|=(1<<FIND_VALUE_REGISTER(*((unsigned int far *)MK_FP(LIVE_VALUE_POOL_SEG,slot))))&BLOCK_FREE_REGISTER_MASK;
        RECORD_REGISTER_MOVE(HIST_PUSH,0,REG_NONE,*((unsigned int far *)MK_FP(LIVE_VALUE_POOL_SEG,slot)),0);
        LIVE_VALUE_SPILL_END=slot+4;
    }
}


extern unsigned int far pascal POOL_ALLOC(unsigned int far *pool,
                                          unsigned int size);

/* RECORD_REGISTER_MOVE: appends a history entry before the current op: 'action' (HIST_),
   'is_word' for a word value, target register 'reg', the op 'value_op' whose value moves
   and the op 'partner' it changes places with. */
static void near pascal RECORD_REGISTER_MOVE(unsigned char action,
                                      unsigned char is_word,
                                      unsigned char reg,
                                      unsigned int value_op,
                                      unsigned int partner)
{
    register unsigned int entry = POOL_ALLOC(&REG_HISTORY_POOL_SEG, RHIST_SIZE);

    *((unsigned char far *)MK_FP(REG_HISTORY_POOL_SEG, entry)) = action;
    *((unsigned int far *)MK_FP(REG_HISTORY_POOL_SEG, entry + RHIST_INSN_INDEX)) = CURRENT_INSN_INDEX;
    *((unsigned char far *)MK_FP(REG_HISTORY_POOL_SEG, entry + RHIST_IS_WORD)) = is_word;
    *((unsigned char far *)MK_FP(REG_HISTORY_POOL_SEG, entry + RHIST_REGISTER)) = reg;
    *((unsigned int far *)MK_FP(REG_HISTORY_POOL_SEG, entry + RHIST_VALUE_OP)) = value_op;
    *((unsigned int far *)MK_FP(REG_HISTORY_POOL_SEG, entry + RHIST_PARTNER)) = partner;
}


extern void far * far pascal RTL_MEMMOVE(void far *,void far *,unsigned int);

/* ADD_REGISTER_REQUEST: adds a request that value op 'node' be in a register of class
   'mode'. A value requested twice for the same op only counts one use less. A live value
   is taken off the live list (its remaining uses go into the request); a spilled one is
   marked for popping (reg REG_NONE). */
static void near pascal ADD_REGISTER_REQUEST(unsigned int node,unsigned int mode)
{
    unsigned int other,references;
    register struct Entry near *entry;
    register unsigned int offset;
    references=0;
    offset=0;
    for(;;) {
        if(offset>=LIVE_VALUE_END) {
            for(entry=PENDING_REQUESTS+PENDING_REQUEST_COUNT-1;entry>=PENDING_REQUESTS;--entry) {
                if(entry->node==node) {
                    --entry->references;
                    return;
                }
            }
#ifdef TC101
            return;
#else
            break;
#endif
        }
        if(LVAL_W(offset,LVAL_OP)==node) {
#ifndef TC101
            for(entry=PENDING_REQUESTS+PENDING_REQUEST_COUNT-1;entry>=PENDING_REQUESTS;--entry) {
                if(entry->node==node) {
                    --entry->references;
                    return;
                }
            }
#endif
            references=LVAL_W(offset,LVAL_USE_COUNT);
            break;
        }
        offset+=4;
    }
    entry=PENDING_REQUESTS+PENDING_REQUEST_COUNT;
    ++PENDING_REQUEST_COUNT;
    entry->node=node;
    entry->mask=REG_CLASS_MASK_TABLE[mode];
    entry->reg_class=mode;
#ifdef TC101
    other=*((unsigned char far *)MK_FP(CODE_OP_POOL_SEG,node*4+COP_REG_CLASS))&0x3F;
    entry->own_mask=REG_CLASS_MASK_TABLE[other];
    entry->own_class=other;
#else
    entry->own_class=(other=*((unsigned char far *)MK_FP(CODE_OP_POOL_SEG,node*4+COP_REG_CLASS))&0x3F);
    entry->own_mask=REG_CLASS_MASK_TABLE[other];
#endif
    entry->references=references;
    if(offset<LIVE_VALUE_SPILL_END) {
#ifdef TC101
        entry->reg=REG_NONE;
        entry->previous=REG_NONE;
#else
        entry->reg=entry->previous=REG_NONE;
#endif
        SPILLED_REQUEST_COUNT++;
    } else {
        entry->reg=FIND_VALUE_REGISTER(node);
        PENDING_REGISTER_MASK|=1<<entry->reg;
        entry->previous=REG_NONE;
        if(offset<LIVE_VALUE_END) {
            if(entry->mask&(1<<entry->reg)) RESOLVED_REQUEST_COUNT++;
            LIVE_VALUE_END-=4;
            RTL_MEMMOVE(MK_FP(LIVE_VALUE_POOL_SEG,offset),(char far *)MK_FP(LIVE_VALUE_POOL_SEG,offset)+4,LIVE_VALUE_END-offset);
            LIVE_VALUE_POOL_FREE_LIST=0;
            LIVE_VALUE_POOL_USED=LIVE_VALUE_END;
        } else RESOLVED_REQUEST_COUNT++;
    }
}


static unsigned char near pascal FREE_REGISTER_FROM(unsigned int available);
#define SLOT(r) (*((unsigned int far *)MK_FP(LIVE_VALUE_POOL_SEG,(r))))

/* ACQUIRE_VALUE_REGISTER: returns the register value op 'node' will be read from, taking
   it off the live list: spilled values are popped back (with every value pushed after
   it, in reverse order); a value whose register does not fit its wanted class is moved to
   one that does (or to class 'hint'). */
static unsigned char near pascal ACQUIRE_VALUE_REGISTER(unsigned int node,unsigned int hint)
{
    unsigned int index,reg_class;
    unsigned char selected,replacement;
    unsigned int mask;
    unsigned int wanted,offset;
    offset=LIVE_VALUE_END;
    while (offset) {
        offset-=4;
        if (SLOT(offset)!=node) continue;
        if (offset<LIVE_VALUE_SPILL_END) {
            do {
                LIVE_VALUE_SPILL_END-=4;
                wanted=REG_CLASS_MASK_TABLE[COP_B(SLOT(LIVE_VALUE_SPILL_END)*4,COP_REG_CLASS)&0x3F];
                if (wanted&ALLOCATABLE_REGISTER_MASK) selected=PICK_FREE_REGISTER(wanted,wanted);
                else selected=FREE_REGISTER_FROM(wanted);
                RECORD_REGISTER_MOVE(HIST_POP,0,selected,SLOT(LIVE_VALUE_SPILL_END),0);
                CLAIM_REGISTERS(1<<selected);
            } while (offset<LIVE_VALUE_SPILL_END);
        } else selected=FIND_VALUE_REGISTER(node);
        LIVE_VALUE_END-=4;
        RTL_MEMMOVE(MK_FP(LIVE_VALUE_POOL_SEG,offset),
                     (char far *)MK_FP(LIVE_VALUE_POOL_SEG,offset)+4,LIVE_VALUE_END-offset);
        LIVE_VALUE_POOL_FREE_LIST=0;
        LIVE_VALUE_POOL_USED=LIVE_VALUE_END;
        return selected;
    }
    index=node*4;
    selected=FIND_VALUE_REGISTER(node);
    if (selected==REG_NONE) return selected;
    reg_class=COP_B(index,COP_REG_CLASS)&0x3F;
    mask=REG_CLASS_MASK_TABLE[reg_class];
    if (((1<<selected)&mask)==0 &&
        ((mask&ALLOCATABLE_REGISTER_MASK)!=0 || ((1<<selected)&REG_CLASS_MASK_TABLE[hint])==0)) {
        replacement=PICK_FREE_REGISTER(mask,REG_CLASS_MASK_TABLE[hint]);
        RECORD_REGISTER_MOVE(HIST_MOVE,REG_CLASS_IS_WORD[reg_class],replacement,node,0);
        ALLOCATABLE_REGISTER_MASK|=(1<<selected)&BLOCK_FREE_REGISTER_MASK;
        PENDING_REGISTER_MASK&=~(1<<selected);
        PENDING_REGISTER_MASK|=1<<replacement;
        CLAIM_REGISTERS(1<<replacement);
        selected=replacement;
    }
    return selected;
}
#undef SLOT


#define NW(n) (*((unsigned int near *)(_SI+(n))))
#define NB(n) (*((signed char near *)(_SI+(n))))

/* FREE_REGISTER_FROM: frees one register of 'available' by moving its live value or
   pending request elsewhere (first to a register of the value's own class, then to any
   free register), returning the freed register. NW/NB read the words and bytes of a
   pending request (node at 0, reg at 2, requested class at 4, mask at 6). */
#ifdef TC101
#define RETURN_SELECTED goto done;
#else
#define RETURN_SELECTED return selected;
#endif
static unsigned char near pascal FREE_REGISTER_FROM(unsigned int available)
{
    unsigned char selected,replacement;
    unsigned int index,reg_class,node,mask;
    for (_DI=LIVE_VALUE_SPILL_END+4;_DI<LIVE_VALUE_END;_DI+=4) {
        node=LVAL_W(_DI,LVAL_OP);
        index=node*4;
        selected=FIND_VALUE_REGISTER(node);
        reg_class=COP_B(index,COP_REG_CLASS)&0x3F;
        mask=REG_CLASS_MASK_TABLE[reg_class];
        if (((1<<selected)&available) && (mask&ALLOCATABLE_REGISTER_MASK)) {
            replacement=PICK_FREE_REGISTER(mask,mask);
            RECORD_REGISTER_MOVE(HIST_MOVE,REG_CLASS_IS_WORD[reg_class],replacement,node,0);
            CLAIM_REGISTERS(1<<replacement);
            ALLOCATABLE_REGISTER_MASK|=(1<<selected)&BLOCK_FREE_REGISTER_MASK;
            RETURN_SELECTED
        }
    }
    for (_DI=LIVE_VALUE_SPILL_END+4;_DI<LIVE_VALUE_END;_DI+=4) {
        node=LVAL_W(_DI,LVAL_OP);
        index=node*4;
        selected=FIND_VALUE_REGISTER(node);
        if ((1<<selected)&available) {
            replacement=PICK_FREE_REGISTER(ALLOCATABLE_REGISTER_MASK,ALLOCATABLE_REGISTER_MASK);
            RECORD_REGISTER_MOVE(HIST_MOVE,1,replacement,node,0);
            CLAIM_REGISTERS(1<<replacement);
            ALLOCATABLE_REGISTER_MASK|=(1<<selected)&BLOCK_FREE_REGISTER_MASK;
            RETURN_SELECTED
        }
    }
    for (_SI=(unsigned int)(PENDING_REQUESTS+PENDING_REQUEST_COUNT-1);
         _SI>=(unsigned int)PENDING_REQUESTS;_SI-=sizeof(struct Entry)) {
        if (((1<<NB(2))&available) && (NW(6)&ALLOCATABLE_REGISTER_MASK)) {
            selected=NB(2);
            replacement=PICK_FREE_REGISTER(NW(6),NW(6));
            RECORD_REGISTER_MOVE(HIST_MOVE,REG_CLASS_IS_WORD[NB(4)],replacement,NW(0),0);
            CLAIM_REGISTERS(1<<replacement);
            NB(2)=replacement;
            ALLOCATABLE_REGISTER_MASK|=(1<<selected)&BLOCK_FREE_REGISTER_MASK;
            RETURN_SELECTED
        }
    }
    for (_SI=(unsigned int)(PENDING_REQUESTS+PENDING_REQUEST_COUNT-1);
         _SI>=(unsigned int)PENDING_REQUESTS;_SI-=sizeof(struct Entry)) {
        if ((1<<NB(2))&available) {
            selected=NB(2);
            replacement=PICK_FREE_REGISTER(ALLOCATABLE_REGISTER_MASK,ALLOCATABLE_REGISTER_MASK);
            RECORD_REGISTER_MOVE(HIST_MOVE,REG_CLASS_IS_WORD[NB(4)],replacement,NW(0),0);
            CLAIM_REGISTERS(1<<replacement);
            NB(2)=replacement;
            ALLOCATABLE_REGISTER_MASK|=(1<<selected)&BLOCK_FREE_REGISTER_MASK;
            RETURN_SELECTED
        }
    }
    REPORT_FATAL(MSG_REGISTER_ALLOCATION);
#ifdef TC101
done:
    return selected;
#endif
}
#undef NW
#undef NB


/* FIND_VALUE_REGISTER: the register value op 'value' is in now: the latest history entry
   that moved it (following exchanges), else its COP_REGISTER. PEEPHOLE.C has the same
   search as FIND_ASSIGNED_REGISTER. */
static unsigned char near pascal FIND_VALUE_REGISTER(unsigned int value)
{
    register unsigned int entry;

    entry = HISTORY_END_OFFSET;
    while (entry) {
        entry -= RHIST_SIZE;
        if (RHIST_W(entry, RHIST_INSN_INDEX) < value)
            break;
        if (RHIST_W(entry, RHIST_VALUE_OP) == value) {
            if (RHIST_B(entry, RHIST_ACTION) == HIST_EXCHANGE) {
                value = RHIST_W(entry, RHIST_PARTNER);
                continue;
            }
            return RHIST_B(entry, RHIST_REGISTER);
        } else {
            if (RHIST_B(entry, RHIST_ACTION) == HIST_EXCHANGE && RHIST_W(entry, RHIST_PARTNER) == value)
                value = RHIST_W(entry, RHIST_VALUE_OP);
        }
    }
    return *((unsigned char far *)MK_FP(CODE_OP_POOL_SEG, (value << 2) + COP_REGISTER));
}


/* RESOLVE_PENDING_NEXT_BLOCK: when values are still live at the end of block 'node',
   resolves the requests of the first op of the next non-empty block now, recording the
   moves with the negated op number so they are replayed at the end of 'node'. */
static void near pascal RESOLVE_PENDING_NEXT_BLOCK(register unsigned int node)
{
    if (!LIVE_VALUE_END)
        return;
    node = *((unsigned int far *)MK_FP(FLOW_BLOCK_POOL_SEG, node + CNODE_NEXT));
    if (*((unsigned int far *)MK_FP(FLOW_BLOCK_POOL_SEG, node + CNODE_OP_COUNT)) == 0)
        node = *((unsigned int far *)MK_FP(FLOW_BLOCK_POOL_SEG, node + CNODE_NEXT));
    CURRENT_INSN_INDEX = -CURRENT_INSN_INDEX;
    RESOLVE_PENDING_REGISTERS(*((unsigned int far *)MK_FP(FLOW_BLOCK_POOL_SEG, node + CNODE_FIRST_OP)), 0);
}


/* CLAIM_REGISTERS: takes the registers in 'mask' out of the free set and records them as
   used in the block, the function and every scope from the current one outwards
   (CNODE_SCOPE_REG_MASK, CNODE_SCOPE_PARENT). */
static void near pascal CLAIM_REGISTERS(register unsigned int mask)
{
    register unsigned int cursor;
    BLOCK_CLAIMED_REG_MASK |= mask;
    FUNCTION_CLAIMED_REG_MASK |= mask;
    ALLOCATABLE_REGISTER_MASK &= ~mask;
    cursor = REGALLOC_SCOPE_NODE;
    while (cursor) {
        ((unsigned int far *)MK_FP(FLOW_BLOCK_POOL_SEG, cursor))[CNODE_SCOPE_REG_MASK/2] |= mask;
        cursor = ((unsigned int far *)MK_FP(FLOW_BLOCK_POOL_SEG, cursor))[CNODE_SCOPE_PARENT/2];
    }
}


/* -Z: ES is kept across far stores into the same segment. */


extern unsigned int far pascal POOL_ALLOC(unsigned int far *segment,
                                            unsigned int size);

/* ADD_LIVE_VALUE: op 'value' now holds register 'reg' with uses ahead: the register is
   claimed and the value appended to the live list. */
static void near pascal ADD_LIVE_VALUE(unsigned int value, unsigned char reg)
{
    register unsigned int entry;
    CLAIM_REGISTERS(1 << reg);
    entry = POOL_ALLOC(&LIVE_VALUE_POOL_SEG, 4);
    *((unsigned int far *)MK_FP(LIVE_VALUE_POOL_SEG, entry)) = value;
    *((unsigned int far *)MK_FP(LIVE_VALUE_POOL_SEG, entry + LVAL_USE_COUNT)) = 1;
    LIVE_VALUE_END = entry + 4;
}


/* HIGH_BIT_INDEX: number of the highest set bit of 'value' (REG_NONE for 0): the register
   of a mask of one register. */
unsigned char far pascal HIGH_BIT_INDEX(unsigned int value)
{
    unsigned char result;

    result = REG_NONE;
    while (value != 0) {
        result++;
        value >>= 1;
    }
    return result;
}


#ifdef TC101
/* COUNT_BITS: the number of bits set in 'mask'. Only 1.01 has it; nothing calls it. */
static int near pascal COUNT_BITS(unsigned int mask)
{
    register int count;

    count = 0;
    while (mask) {
        if (mask & 1) count++;
        mask >>= 1;
    }
    return count;
}
#endif


/* COUNT_REGISTER_USES: adds one expected use to the live value of op 'node', or, for an op
   without a register, to the live values in its operand tree (not below a leaf). */
static void near pascal COUNT_REGISTER_USES(unsigned int node)
{
    unsigned int cursor,record;
    if (!node)
        return;
    record=node*4;
    if (COP_B(record,COP_REGISTER)!=REG_NONE) {
        for (cursor=0;cursor<LIVE_VALUE_END;cursor+=4) {
            if (LVAL_W(cursor,LVAL_OP)==node) {
                ++LVAL_W(cursor,LVAL_USE_COUNT);
                return;
            }
        }
    } else if ((*((unsigned long near *)(CODE_OP_INFO_TABLE+COP_B(record,COP_OPCODE)*OP_INFO_SIZE))&(OPF_VARIABLE|OPF_NO_OPERANDS|OPF_NO_USE))!=0L)
        return;
    else {
        COUNT_REGISTER_USES(OPND_W(record,OPND_LEFT));
        COUNT_REGISTER_USES(OPND_W(record,OPND_RIGHT));
    }
}
