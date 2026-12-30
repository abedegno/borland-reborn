/* target: ovr172_C106UNIT */
/* Role: cross-jumping (merging common code tails). Map of all sources: docs/SOURCE-MAP.md. */
/* opts: -mm -G -O -Z -p -Y */
/* Overview: the cross-jumping pass, run by GENERATE_FUNCTION_CODE (through
   CROSS_JUMP_PASS_STUB) after register allocation when optimising (OPTIMIZE_ENABLED).
   When several code blocks continue at the same place (by falling through or by an
   unconditional jump) and end with the same instructions, those instructions are kept
   once: one block keeps them in a new block of its own and the others are cut short and
   jump to it. This saves space at the cost of a jump.
   Data: each flow block's CNODE_PRED_LIST heads a list, linked through CNODE_PRED_NEXT,
   of the code blocks that reach it this way. Two ops are 'equal' when opcode, COP_FLAGS,
   register and operands match (OPERAND_TREES_EQUAL); because registers are already
   assigned, the register history entries (REGALLOC.C) attached to the ops must match too.
   Table flags used: OPF_VARIABLE (the operand words are a variable and an offset),
   OPF_NO_OPERANDS (they are a long constant), OPF_NO_USE (the left word is a number, not
   an op). The pass repeats while CROSS_JUMP_CHANGED says a block was emptied (which can
   open new merges). */
#include "VERSION.H"
#include <dos.h>
#include "RTL.H"
#include "DATA.H"
#include "OPCODE.H"
#include "POOL.H"
#include "IDE.H"


static int far pascal OPERAND_TREES_EQUAL(unsigned int left,unsigned int right);
extern unsigned int VARIABLE_TABLE_SEG;
struct Descriptor { unsigned char prefix[3]; long flags; unsigned char tail[12]; };
extern struct Descriptor OPCODE_DESCRIPTOR_TABLE[];
/* OPERAND_TREES_EQUAL: true when code ops 'left' and 'right' (op numbers, 0 for none)
   compute the same operand. Two ops that are both not folded into their parent
   (COPF_FOLDED clear) are equal when they sit in the same register. Folded ops must have the same opcode, flags
   and register, then: variables are the same variable and offset, or two register
   variables in the same register; constants have the same long value; ops whose left
   word is a number have the same number; other ops have equal operand trees, compared
   recursively. */
static int far pascal OPERAND_TREES_EQUAL(unsigned int left,unsigned int right)
{
#ifndef TC101
    unsigned int lvar,rvar;
#endif
    struct Descriptor near *entry;
    register unsigned int lpos,rpos;
    if (left==0) return right==0;
    if (right==0) return 0;
    lpos=left<<2;
    rpos=right<<2;
    if ((COP_B(lpos,COP_FLAGS)&COPF_FOLDED)==0 && (COP_B(rpos,COP_FLAGS)&COPF_FOLDED)==0)
        return COP_B(lpos,COP_REGISTER)==COP_B(rpos,COP_REGISTER);
    if (COP_B(lpos,COP_OPCODE)!=COP_B(rpos,COP_OPCODE) ||
        COP_B(lpos,COP_FLAGS)!=COP_B(rpos,COP_FLAGS) ||
        COP_B(lpos,COP_REGISTER)!=COP_B(rpos,COP_REGISTER)) return 0;
    entry=&OPCODE_DESCRIPTOR_TABLE[COP_B(lpos,COP_OPCODE)];
    if (entry->flags&OPF_VARIABLE) {
#ifdef TC101
        /* 1.01 does not see two register variables in one register as equal */
        return OPND_W(lpos,OPND_VARIABLE)==OPND_W(rpos,OPND_VARIABLE) && OPND_W(lpos,OPND_RIGHT)==OPND_W(rpos,OPND_RIGHT);
#else
        lvar=OPND_W(lpos,OPND_VARIABLE);
        rvar=OPND_W(rpos,OPND_VARIABLE);
        if (VAR_B(lvar,VAR_FLAGS)&VARF_IN_REGISTER) {
            if (VAR_B(rvar,VAR_FLAGS)&VARF_IN_REGISTER)
                return VAR_B(lvar,VAR_REGISTER)==VAR_B(rvar,VAR_REGISTER);
        }
        return lvar==rvar && OPND_W(lpos,OPND_RIGHT)==OPND_W(rpos,OPND_RIGHT);
#endif
    } else if (entry->flags&OPF_NO_OPERANDS) {
        return OPND_L(lpos,OPND_CONST_VALUE)==OPND_L(rpos,OPND_CONST_VALUE);
    } else if (entry->flags&OPF_NO_USE) {
        return OPND_W(lpos,OPND_LEFT)==OPND_W(rpos,OPND_LEFT);
    } else {
        return OPERAND_TREES_EQUAL(OPND_W(lpos,OPND_LEFT),OPND_W(rpos,OPND_LEFT)) &&
            OPERAND_TREES_EQUAL(OPND_W(lpos,OPND_RIGHT),OPND_W(rpos,OPND_RIGHT));
    }
}


static unsigned int far pascal COUNT_BLOCK_HISTORY_ENTRIES(unsigned int node);
extern unsigned int FLOW_BLOCK_POOL_SEG;

/* COUNT_BLOCK_HISTORY_ENTRIES: counts the register history entries of block 'node':
   those from its CNODE_HISTORY on whose op number lies in the block's op range. */
static unsigned int far pascal COUNT_BLOCK_HISTORY_ENTRIES(unsigned int node)
{
    unsigned int history,count,first,last;

    first = CNODE_W(node, CNODE_FIRST_OP);
    last = first + CNODE_W(node, CNODE_OP_COUNT) - 1;
    history = CNODE_W(node, CNODE_HISTORY);
    count = 0;
    while (history < HISTORY_END_OFFSET && RHIST_W(history, RHIST_INSN_INDEX) >= first &&
           RHIST_W(history, RHIST_INSN_INDEX) <= last) {
        history += RHIST_SIZE;
        count++;
    }
    return count;
}


static unsigned int far pascal SPLIT_COMMON_TAIL(unsigned int left,unsigned int right);
extern unsigned int FLOW_BLOCK_POOL_SEG; extern unsigned int VARIABLE_TABLE_SEG;
extern unsigned int far pascal NEW_BLOCK(void);
/* The two operand words of an op, as an array. */
#define OPERANDS(position) ((unsigned int far *)MK_FP(CODE_OPERAND_POOL_SEG,position))
#define FLAGS (*((unsigned long near *)(description+OP_INFO_FLAGS)))
/* SPLIT_COMMON_TAIL: compares blocks 'left' and 'right' backwards from their last ops
   (skipping dead ops, COPF_DEAD) and their history entries backwards in step. If at
   least one op matches, the matching tail of 'right' is moved into a new block placed
   after 'right' (taking over right's closing jump), 'right' now falls into it, 'left' is
   shortened by the same ops and gets the new block as its jump target (the caller made
   it end in an unconditional jump). The new block gets BLOCKF_REGS_UNKNOWN
   (register contents unknown at its start) and its history starts at the first entry of
   its ops. Returns the new block, or 'right' when nothing matched. */
static unsigned int far pascal SPLIT_COMMON_TAIL(unsigned int left,unsigned int right)
{
    unsigned int position1,position2,changed,equal,count1,count2,remaining1,remaining2,result;
    unsigned int history1,history2;
    unsigned char near *description;
#ifndef TC101
    unsigned int variable1,variable2;
#endif
    count1=CNODE_W(left,CNODE_OP_COUNT);
    count2=CNODE_W(right,CNODE_OP_COUNT);
    position1=(CNODE_W(left,CNODE_FIRST_OP)+count1-1)*4;
    position2=(CNODE_W(right,CNODE_FIRST_OP)+count2-1)*4;
    remaining1=COUNT_BLOCK_HISTORY_ENTRIES(left);
    remaining2=COUNT_BLOCK_HISTORY_ENTRIES(right);
    history1=CNODE_W(left,CNODE_HISTORY)+remaining1*RHIST_SIZE+(-RHIST_SIZE);
    history2=CNODE_W(right,CNODE_HISTORY)+remaining2*RHIST_SIZE+(-RHIST_SIZE);
    changed=0;
    /* Walk back over both blocks while the ops match. */
    while(count1!=0 && count2!=0) {
        if(COP_B(position1,COP_FLAGS)&COPF_DEAD) {
            position1-=4;
            count1--;
            continue;
        } else if(COP_B(position2,COP_FLAGS)&COPF_DEAD) {
            position2-=4;
            count2--;
            continue;
        } else if(COP_B(position1,COP_OPCODE)!=COP_B(position2,COP_OPCODE) ||
                  COP_B(position1,COP_FLAGS)!=COP_B(position2,COP_FLAGS) ||
                  COP_B(position1,COP_REGISTER)!=COP_B(position2,COP_REGISTER))
            break;
        description=CODE_OP_INFO_TABLE-OP_INFO_FLAGS+COP_B(position1,COP_OPCODE)*OP_INFO_SIZE;
        if((FLAGS&OPF_VARIABLE)!=0L) {
#ifdef TC101
            if(OPND_W(position1,OPND_VARIABLE)!=OPND_W(position2,OPND_VARIABLE) || OPERANDS(position1)[1]!=OPERANDS(position2)[1])
                break;
#else
            variable1=OPND_W(position1,OPND_VARIABLE);
            variable2=OPND_W(position2,OPND_VARIABLE);
            if((VAR_B(variable1,VAR_FLAGS)&VARF_IN_REGISTER) && (VAR_B(variable2,VAR_FLAGS)&VARF_IN_REGISTER)) {
                if(VAR_B(variable1,VAR_REGISTER)!=VAR_B(variable2,VAR_REGISTER)) break;
            } else if(variable1!=variable2 || OPERANDS(position1)[1]!=OPERANDS(position2)[1])
                break;
#endif
        } else if((FLAGS&OPF_NO_OPERANDS)!=0L) {
            if(OPND_L(position1,OPND_CONST_VALUE)!=OPND_L(position2,OPND_CONST_VALUE)) break;
        } else if((FLAGS&OPF_NO_USE)!=0L) {
            if(OPND_W(position1,OPND_LEFT)!=OPND_W(position2,OPND_LEFT)) break;
        } else if(!OPERAND_TREES_EQUAL(OPND_W(position1,OPND_LEFT),OPND_W(position2,OPND_LEFT)) ||
                  !OPERAND_TREES_EQUAL(OPERANDS(position1)[1],OPERANDS(position2)[1]))
            break;
        /* The history entries of the two ops must match one for one: the same action, size and
           register, and the moved values in the same registers. 'equal' stays 1 when both ops
           have no (more) entries. */
        equal=1;
        for(;;) {
            if(remaining1==0 || RHIST_W(history1,RHIST_INSN_INDEX)!=CNODE_W(left,CNODE_FIRST_OP)+count1-1) {
                equal=remaining2==0 || RHIST_W(history2,RHIST_INSN_INDEX)!=CNODE_W(right,CNODE_FIRST_OP)+count2-1;
                break;
            }
            if(remaining2==0 || RHIST_W(history2,RHIST_INSN_INDEX)!=CNODE_W(right,CNODE_FIRST_OP)+count2-1) {
                equal=0;
                break;
            }
            if(RHIST_B(history1,RHIST_ACTION)!=RHIST_B(history2,RHIST_ACTION) ||
               RHIST_B(history1,RHIST_IS_WORD)!=RHIST_B(history2,RHIST_IS_WORD) ||
               RHIST_B(history1,RHIST_REGISTER)!=RHIST_B(history2,RHIST_REGISTER) ||
               COP_B(RHIST_W(history1,RHIST_VALUE_OP)<<2,COP_REGISTER)!=
               COP_B(RHIST_W(history2,RHIST_VALUE_OP)<<2,COP_REGISTER)) {
                equal=0;
                break;
            }
            history1-=RHIST_SIZE;
            history2-=RHIST_SIZE;
            remaining1--;
            remaining2--;
        }
        if(equal) {
            count1--;
            position1-=4;
            count2--;
            position2-=4;
            changed=1;
        } else
            break;
    }
    if(changed) {
        result=NEW_BLOCK();
        CNODE_W(result,CNODE_KIND)=BLOCK_CODE;
        CNODE_W(result,CNODE_JUMP_KIND)=CNODE_W(right,CNODE_JUMP_KIND);
        CNODE_W(result,CNODE_TARGET)=CNODE_W(right,CNODE_TARGET);
        CNODE_W(right,CNODE_JUMP_KIND)=JUMP_NONE; CNODE_W(right,CNODE_TARGET)=0;
        CNODE_W(result,CNODE_OP_COUNT)=CNODE_W(right,CNODE_OP_COUNT)-count2;
        CNODE_W(result,CNODE_FIRST_OP)=CNODE_W(right,CNODE_FIRST_OP)+count2;
        CNODE_W(right,CNODE_OP_COUNT)=count2; CNODE_W(left,CNODE_OP_COUNT)=count1;
        CNODE_W(result,CNODE_NEXT)=CNODE_W(right,CNODE_NEXT);
        history2=CNODE_W(right,CNODE_HISTORY);
        while(history2<HISTORY_END_OFFSET && (RHIST_W(history2,RHIST_INSN_INDEX))!=0 &&
              RHIST_W(history2,RHIST_INSN_INDEX)<(CNODE_W(result,CNODE_FIRST_OP)))
            history2+=RHIST_SIZE;
        CNODE_W(result,CNODE_HISTORY)=history2;
        CNODE_W(right,CNODE_NEXT)=result;
        CNODE_W(CNODE_W(result,CNODE_NEXT),CNODE_PREV)=result;
        CNODE_W(result,CNODE_PREV)=right;
        CNODE_W(left,CNODE_TARGET)=result;
        CNODE_W(result,CNODE_FLAGS)=BLOCKF_REGS_UNKNOWN;
        if(count1==0 || count2==0) CROSS_JUMP_CHANGED=1;
        return result;
    } else
        return right;
}
#undef FLAGS
#undef OPERANDS


STATIC_20 void far pascal CROSS_JUMP_PASS(void);
extern unsigned char OPTION_OPTIMIZE_SPEED;
/* CROSS_JUMP_PASS: runs the cross-jumping described in the overview over the current
   function's block list until nothing changes. */
STATIC_20 void far pascal CROSS_JUMP_PASS(void)
{
    unsigned int node,block,candidate,block2,previous,falls;
    do {
        if(CTRL_BREAK_SEEN!=0) ABORT_AFTER_BREAK();
        CROSS_JUMP_CHANGED=0;
        for(node=CODE_BLOCK_LIST_HEAD;node!=0;node=CNODE_W(node,CNODE_NEXT))
            CNODE_W(node,CNODE_PRED_LIST)=0;
        /* First walk: for each non-empty code block that falls through or jumps unconditionally,
           find where it really continues (skipping scope blocks and empty blocks, following
           empty jump blocks; a block that ends up reaching its target by a jump is given that
           jump directly) and add it to that block's predecessor list. A falling-through block
           goes to the head of the list, jumping blocks go after the head, so the head is the
           block that can keep the tail without a jump. */
        for(node=CODE_BLOCK_LIST_HEAD;node!=0;node=CNODE_W(node,CNODE_NEXT)) {
            if(CNODE_W(node,CNODE_KIND)==BLOCK_CODE && CNODE_W(node,CNODE_OP_COUNT)!=0) {
                if(CNODE_W(node,CNODE_JUMP_KIND)==JUMP_JMP) {
                    block=CNODE_W(node,CNODE_TARGET);
                    falls=0;
                } else if(CNODE_W(node,CNODE_JUMP_KIND)==JUMP_NONE) {
                    block=CNODE_W(node,CNODE_NEXT);
                    falls=1;
                    if(block==0) continue;
                } else
                    continue;
                while(CNODE_W(block,CNODE_NEXT)!=0) {
                    if(CNODE_W(block,CNODE_KIND)==BLOCK_SCOPE_ENTRY || CNODE_W(block,CNODE_KIND)==BLOCK_SCOPE_EXIT)
                        block=CNODE_W(block,CNODE_NEXT);
                    else if(CNODE_W(block,CNODE_KIND)==BLOCK_CODE && CNODE_W(block,CNODE_OP_COUNT)==0) {
                        if(CNODE_W(block,CNODE_JUMP_KIND)==JUMP_NONE)
                            block=CNODE_W(block,CNODE_NEXT);
                        else if(CNODE_W(block,CNODE_JUMP_KIND)==JUMP_JMP) {
                            block=CNODE_W(block,CNODE_TARGET);
                            falls=0;
                            break;
                        } else
                            break;
                    } else
                        break;
                }
                if(falls==0) {
                    CNODE_W(node,CNODE_JUMP_KIND)=JUMP_JMP;
                    CNODE_W(node,CNODE_TARGET)=block;
                }
                if(falls!=0 || CNODE_W(block,CNODE_PRED_LIST)==0) {
                    CNODE_W(node,CNODE_PRED_NEXT)=CNODE_W(block,CNODE_PRED_LIST);
                    CNODE_W(block,CNODE_PRED_LIST)=node;
                } else {
                    CNODE_W(node,CNODE_PRED_NEXT)=CNODE_W(CNODE_W(block,CNODE_PRED_LIST),CNODE_PRED_NEXT);
                    CNODE_W(CNODE_W(block,CNODE_PRED_LIST),CNODE_PRED_NEXT)=node;
                }
            }
        }
        /* Second walk: for each block, take its predecessors in list order and compare each
           ('candidate', starting as the head) with every predecessor after it, splitting off
           common tails. Once a tail has been split off, 'candidate' is the new tail block and
           each later predecessor compared with it is unlinked from the list. When optimising
           for speed (OPTION_OPTIMIZE_SPEED), the walk stops at a predecessor that jumps, since
           merging would only add jumps. */
        for(node=CODE_BLOCK_LIST_HEAD;node!=0;node=CNODE_W(node,CNODE_NEXT)) {
            for(block=CNODE_W(node,CNODE_PRED_LIST);block!=0;block=CNODE_W(block,CNODE_PRED_NEXT)) {
                if(OPTION_OPTIMIZE_SPEED!=0 && CNODE_W(block,CNODE_JUMP_KIND)!=JUMP_NONE) break;
                candidate=block;
                previous=block;
                block2=CNODE_W(block,CNODE_PRED_NEXT);
                while(block2!=0) {
                    candidate=SPLIT_COMMON_TAIL(block2,candidate);
                    if(candidate!=block) {
                        block2=CNODE_W(block2,CNODE_PRED_NEXT);
                        CNODE_W(previous,CNODE_PRED_NEXT)=block2;
                    } else {
                        previous=block2;
                        block2=CNODE_W(block2,CNODE_PRED_NEXT);
                    }
                }
            }
        }
    } while(CROSS_JUMP_CHANGED!=0);
}
