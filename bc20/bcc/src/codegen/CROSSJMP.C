/* target: ovr172_C106UNIT */
/* Role: cross-jumping (merging common code tails). Map of all sources: docs/SOURCE-MAP.md. */
/* Original CO070 (ovr_1dc5_b0d9) as one source. */
/* opts: -mm -G -O -Z -p -Y */
/* Overview: the cross-jumping pass, run by GENERATE_FUNCTION_CODE (through
   CROSS_JUMP_PASS_STUB) after register allocation when optimising (OPTIMIZE_ENABLED).
   When several code blocks continue at the same place (by falling through or by an
   unconditional jump) and end with the same instructions, those instructions are kept
   once: one block keeps them in a new block of its own and the others are cut short and
   jump to it. This saves space and is why some original functions share code tails,
   which made them hard to byte-match (docs/SUBSYSTEMS.md).
   Data: each flow block's CNODE_PRED_LIST heads a list, linked through CNODE_PRED_NEXT,
   of the code blocks that reach it this way. Two ops are 'equal' when opcode, COP_FLAGS,
   register and operands match (OPERAND_TREES_EQUAL); because registers are already
   assigned, the register history entries (REGALLOC.C) attached to the ops must match too.
   Table flags used: 1 variable leaf, 8 constant, 0x20 raw operand word. The pass repeats
   while CROSS_JUMP_CHANGED says a block was emptied (which can open new merges). The
   _BX/_ES/_SI/_DI register code throughout is a shape kept for byte matching. */
#include <dos.h>
#include "RTL.H"
#include "DATA.H"
#include "POOL.H"



/* ---- OPERAND_TREES_EQUAL (listing ovr_1dc5_b0d9:0D90) ---- */
static int far pascal OPERAND_TREES_EQUAL(unsigned int left,unsigned int right);
extern unsigned int VARIABLE_TABLE_SEG;
struct Descriptor { unsigned char prefix[3]; long flags; unsigned char tail[12]; };
extern struct Descriptor OPCODE_DESCRIPTOR_TABLE[];
/* OPERAND_TREES_EQUAL: true when code ops 'left' and 'right' (op numbers, 0 for none)
   compute the same operand. Ops not folded into their parent (COP_FLAGS 1 clear) are
   equal when they sit in the same register. Folded ops must have the same opcode, flags
   and register, then: variable leaves name the same variable and offset, or register
   variables in the same register; constants have the same long value; raw-word ops the
   same word; other ops have equal operand trees, compared recursively. */
static int far pascal OPERAND_TREES_EQUAL(unsigned int left,unsigned int right)
{
    unsigned int first,second;
    struct Descriptor near *entry;
    register unsigned int lpos,rpos;
    if (left==0) return right==0;
    if (right==0) return 0;
    lpos=left<<2;
    rpos=right<<2;
    if ((COP_B(lpos,COP_FLAGS)&1)==0 && (COP_B(rpos,COP_FLAGS)&1)==0)
        return COP_B(lpos,COP_REGISTER)==COP_B(rpos,COP_REGISTER);
    if (COP_B(lpos,COP_OPCODE)!=COP_B(rpos,COP_OPCODE) ||
        COP_B(lpos,COP_FLAGS)!=COP_B(rpos,COP_FLAGS) ||
        COP_B(lpos,COP_REGISTER)!=COP_B(rpos,COP_REGISTER)) return 0;
    entry=&OPCODE_DESCRIPTOR_TABLE[COP_B(lpos,COP_OPCODE)];
    if (entry->flags&1L) {
        first=OPND_W(lpos,OPND_LEFT);
        second=OPND_W(rpos,OPND_LEFT);
        if (VAR_B(first,VAR_FLAGS)&2) {
            if (VAR_B(second,VAR_FLAGS)&2)
                return VAR_B(first,VAR_REGISTER)==VAR_B(second,VAR_REGISTER);
        }
        return first==second && OPND_W(lpos,OPND_RIGHT)==OPND_W(rpos,OPND_RIGHT);
    } else if (entry->flags&8L) {
        return OPND_L(lpos,OPND_LEFT)==OPND_L(rpos,OPND_LEFT);
    } else if (entry->flags&0x20L) {
        return OPND_W(lpos,OPND_LEFT)==OPND_W(rpos,OPND_LEFT);
    } else {
        return OPERAND_TREES_EQUAL(OPND_W(lpos,OPND_LEFT),OPND_W(rpos,OPND_LEFT)) &&
            OPERAND_TREES_EQUAL(OPND_W(lpos,OPND_RIGHT),OPND_W(rpos,OPND_RIGHT));
    }
}

/* ---- COUNT_BLOCK_HISTORY_ENTRIES (listing ovr_1dc5_b0d9:0F25) ---- */
static unsigned int far pascal COUNT_BLOCK_HISTORY_ENTRIES(unsigned int value);
extern unsigned int FLOW_BLOCK_POOL_SEG;

/* COUNT_BLOCK_HISTORY_ENTRIES: counts the register history entries of block 'value':
   those from its CNODE_HISTORY on whose op number lies in the block's op range. */
static unsigned int far pascal COUNT_BLOCK_HISTORY_ENTRIES(unsigned int value)
{
    register unsigned int item,index;
    unsigned int end;

    _DX = value;
    _BX = _DX;
    _AX = *((unsigned int far *)MK_FP(FLOW_BLOCK_POOL_SEG, _BX + CNODE_FIRST_OP));
    _CX = _AX;
    _AX += *((unsigned int far *)MK_FP(FLOW_BLOCK_POOL_SEG, _BX + CNODE_OP_COUNT));
    _AX--;
    end = _AX;
    item = *((unsigned int far *)MK_FP(FLOW_BLOCK_POOL_SEG, _BX + CNODE_HISTORY));
    index = 0;
    goto condition;
advance:
    item += 9;
    index++;
condition:
    if (item >= HISTORY_END_OFFSET)
        goto done;
    _ES = REG_HISTORY_POOL_SEG;
    _AX = *((unsigned int far *)MK_FP(_ES, item + RHIST_INSN_INDEX));
    if (_AX < _CX)
        goto done;
    if ((*((unsigned int far *)MK_FP(_ES, item + RHIST_INSN_INDEX))) <= end)
        goto advance;
done:
    return index;
}

/* ---- SPLIT_COMMON_TAIL (listing ovr_1dc5_b0d9:0F74) ---- */
static unsigned int far pascal SPLIT_COMMON_TAIL(unsigned int left,unsigned int right);
extern unsigned int FLOW_BLOCK_POOL_SEG; extern unsigned int VARIABLE_TABLE_SEG;
extern unsigned int far pascal NEW_BLOCK(void);
#define FLAGS (*((unsigned long near *)(description+3)))
/* SPLIT_COMMON_TAIL: compares blocks 'left' and 'right' backwards from their last ops
   (skipping dead ops, COP_FLAGS 0x40) and their history entries backwards in step. If at
   least one op matches, the matching tail of 'right' is moved into a new block placed
   after 'right' (taking over right's closing jump), 'right' now falls into it, 'left' is
   shortened by the same ops and jumps to it. The new block gets CNODE_FLAGS 0x10
   (register contents unknown at its start) and its history starts at the first entry of
   its ops. Returns the new block, or 'right' when nothing matched. */
static unsigned int far pascal SPLIT_COMMON_TAIL(unsigned int left,unsigned int right)
{
    unsigned int position1,position2,changed,equal,count1,count2,remaining1,remaining2,result;
    unsigned char near *description;
    unsigned int symbol1,symbol2;
    register unsigned int history2,history1;
    count1=CNODE_W(left,CNODE_OP_COUNT);
    count2=CNODE_W(right,CNODE_OP_COUNT);
    position1=(CNODE_W(left,CNODE_FIRST_OP)+count1-1)*4;
    position2=(CNODE_W(right,CNODE_FIRST_OP)+count2-1)*4;
    remaining1=COUNT_BLOCK_HISTORY_ENTRIES(left);
    remaining2=COUNT_BLOCK_HISTORY_ENTRIES(right);
    history1=CNODE_W(left,CNODE_HISTORY)+remaining1*9+(-9);
    history2=CNODE_W(right,CNODE_HISTORY)+remaining2*9+(-9);
    changed=0;
    /* Walk back over both blocks while the ops match. */
    while(count1!=0 && count2!=0) {
        if(COP_B(position1,COP_FLAGS)&0x40) {position1-=4;count1--;continue;}
        if(COP_B(position2,COP_FLAGS)&0x40) {position2-=4;count2--;continue;}
        _ES=CODE_OP_POOL_SEG;
        if(ES_B(position1,COP_OPCODE)!=ES_B(position2,COP_OPCODE)) break;
        if(ES_B(position1,COP_FLAGS)!=ES_B(position2,COP_FLAGS)) break;
        if(ES_B(position1,COP_REGISTER)!=ES_B(position2,COP_REGISTER)) break;
        description=CODE_OP_INFO_TABLE-3+COP_B(position1,COP_OPCODE)*19;
        if((FLAGS&1L)!=0L) {
            symbol1=OPND_W(position1,OPND_VARIABLE); symbol2=OPND_W(position2,OPND_VARIABLE);
            if((VAR_B(symbol1,VAR_FLAGS)&2) && (VAR_B(symbol2,VAR_FLAGS)&2)) {
                if(VAR_B(symbol1,VAR_REGISTER)!=VAR_B(symbol2,VAR_REGISTER)) break;
            } else {
                if(symbol1!=symbol2) break;
                _ES=CODE_OPERAND_POOL_SEG;
                if(ES_W(position1,OPND_RIGHT)!=ES_W(position2,OPND_RIGHT)) break;
            }
        } else if((FLAGS&8L)!=0L) {
            _ES=CODE_OPERAND_POOL_SEG;
            if(ES_UL(position1,OPND_CONST_VALUE)!=ES_UL(position2,OPND_CONST_VALUE)) break;
        } else if((FLAGS&32L)!=0L) {
            if(OPND_W(position1,OPND_LEFT)!=OPND_W(position2,OPND_LEFT)) break;
        } else {
            if(!OPERAND_TREES_EQUAL(OPND_W(position1,OPND_LEFT),OPND_W(position2,OPND_LEFT))) break;
            _ES=CODE_OPERAND_POOL_SEG;
            if(!OPERAND_TREES_EQUAL(ES_W(position1,OPND_RIGHT),ES_W(position2,OPND_RIGHT))) break;
        }
        /* The history entries of the two ops must match one for one: the same action, size and
           register, and the moved values in the same registers. 'equal' stays 1 when both ops
           have no (more) entries. */
        equal=1;
        for(;;) {
            if(remaining1==0 || *((unsigned int far *)MK_FP(REG_HISTORY_POOL_SEG,history1+RHIST_INSN_INDEX))!=(*((unsigned int far *)MK_FP(FLOW_BLOCK_POOL_SEG,left+CNODE_FIRST_OP)))+count1-1) {
                equal=remaining2==0 || *((unsigned int far *)MK_FP(REG_HISTORY_POOL_SEG,history2+RHIST_INSN_INDEX))!=(*((unsigned int far *)MK_FP(FLOW_BLOCK_POOL_SEG,right+CNODE_FIRST_OP)))+count2-1;
                break;
            }
            if(remaining2==0 || *((unsigned int far *)MK_FP(REG_HISTORY_POOL_SEG,history2+RHIST_INSN_INDEX))!=(*((unsigned int far *)MK_FP(FLOW_BLOCK_POOL_SEG,right+CNODE_FIRST_OP)))+count2-1) {equal=0;break;}
            if(RHIST_B(history1,RHIST_ACTION)!=RHIST_B(history2,RHIST_ACTION) || RHIST_B(history1,RHIST_IS_WORD)!=RHIST_B(history2,RHIST_IS_WORD) || RHIST_B(history1,RHIST_REGISTER)!=RHIST_B(history2,RHIST_REGISTER) ||
               (_BX=RHIST_W(history1,RHIST_VALUE_OP),_BX<<=2,COP_B(_BX,COP_REGISTER))!=
               (_BX=RHIST_W(history2,RHIST_VALUE_OP),_BX<<=2,COP_B(_BX,COP_REGISTER))) {equal=0;break;}
            history1-=9;history2-=9;remaining1--;remaining2--;
        }
        if(!equal) break;
        count1--; position1-=4; count2--; position2-=4;
        changed=1;
    }
    if(changed) {
        result=NEW_BLOCK();
        CNODE_W(result,CNODE_KIND)=0;
        CNODE_W(result,CNODE_JUMP_KIND)=CNODE_W(right,CNODE_JUMP_KIND);
        CNODE_W(result,CNODE_TARGET)=CNODE_W(right,CNODE_TARGET);
        CNODE_W(right,CNODE_JUMP_KIND)=0; CNODE_W(right,CNODE_TARGET)=0;
        CNODE_W(result,CNODE_OP_COUNT)=CNODE_W(right,CNODE_OP_COUNT)-count2;
        CNODE_W(result,CNODE_FIRST_OP)=CNODE_W(right,CNODE_FIRST_OP)+count2;
        CNODE_W(right,CNODE_OP_COUNT)=count2; CNODE_W(left,CNODE_OP_COUNT)=count1;
        CNODE_W(result,CNODE_NEXT)=CNODE_W(right,CNODE_NEXT);
        history2=CNODE_W(right,CNODE_HISTORY);
        while(history2<HISTORY_END_OFFSET && (RHIST_W(history2,RHIST_INSN_INDEX))!=0 &&
              RHIST_W(history2,RHIST_INSN_INDEX)<(CNODE_W(result,CNODE_FIRST_OP)))
            history2+=9;
        CNODE_W(result,CNODE_HISTORY)=history2;
        CNODE_W(right,CNODE_NEXT)=result;
        CNODE_W(CNODE_W(result,CNODE_NEXT),CNODE_PREV)=result;
        CNODE_W(result,CNODE_PREV)=right;
        CNODE_W(left,CNODE_TARGET)=result;
        CNODE_W(result,CNODE_FLAGS)=16;
        if(count1==0 || count2==0) CROSS_JUMP_CHANGED=1;
        return result;
    }
    return right;
}
#undef FLAGS

/* ---- CROSS_JUMP_PASS (listing ovr_1dc5_b0d9:13A2) ---- */
static void far pascal CROSS_JUMP_PASS(void);
extern unsigned int FLOW_BLOCK_POOL_SEG;
extern unsigned char OPTION_OPTIMIZE_SPEED;
/* CROSS_JUMP_PASS: runs the cross-jumping described in the overview over the current
   function's block list until nothing changes. */
static void far pascal CROSS_JUMP_PASS(void)
{
    unsigned int block,block2;
    unsigned int node,candidate,previous,flag;
    do {
        if(CTRL_BREAK_SEEN!=0) LINE_HOOK();
        CROSS_JUMP_CHANGED=0;
        for(node=CODE_BLOCK_LIST_HEAD;node!=0;node=ES_W(_BX,CNODE_NEXT)) {
            CNODE_W(node,CNODE_PRED_LIST)=0;
        }
        /* First walk: for each non-empty code block that falls through or jumps unconditionally,
           find where it really continues (skipping scope blocks and empty blocks, following
           empty jump blocks; a block that ends up reaching its target by a jump is given that
           jump directly) and add it to that block's predecessor list. A falling-through block
           goes to the head of the list, jumping blocks go after the head, so the head is the
           block that can keep the tail without a jump. */
        for(node=CODE_BLOCK_LIST_HEAD;node!=0;node=(CNODE_W(node,CNODE_NEXT))) {
            _ES=FLOW_BLOCK_POOL_SEG; _BX=node;
            if(ES_W(_BX,CNODE_KIND)!=0) goto next;
            if(ES_W(_BX,CNODE_OP_COUNT)==0) goto next;
            if(ES_W(_BX,CNODE_JUMP_KIND)==1) {block=ES_W(_BX,CNODE_TARGET);flag=0;}
            else {
                _BX=node;_ES=FLOW_BLOCK_POOL_SEG;
                if(ES_W(_BX,CNODE_JUMP_KIND)!=0) goto next;
                block=ES_W(_BX,CNODE_NEXT);flag=1;
                if(block==0) goto next;
            }
            while((CNODE_W(block,CNODE_NEXT))!=0) {
                if(CNODE_W(block,CNODE_KIND)==1 || CNODE_W(block,CNODE_KIND)==2) {
                    block=CNODE_W(block,CNODE_NEXT);continue;
                }
                _ES=FLOW_BLOCK_POOL_SEG;
                if(ES_W(block,CNODE_KIND)!=0 || ES_W(block,CNODE_OP_COUNT)!=0) break;
                if(ES_W(block,CNODE_JUMP_KIND)==0) {block=ES_W(block,CNODE_NEXT);continue;}
                if(CNODE_W(block,CNODE_JUMP_KIND)==1) {block=CNODE_W(block,CNODE_TARGET);flag=0;}
                break;
            }
            if(flag==0) {
                CNODE_W(node,CNODE_JUMP_KIND)=1;CNODE_W(node,CNODE_TARGET)=block;
            }
            if(flag!=0) goto insert;
            if(CNODE_W(block,CNODE_PRED_LIST)!=0) goto splice;
insert:
            {
                CNODE_W(node,CNODE_PRED_NEXT)=CNODE_W(block,CNODE_PRED_LIST);
                CNODE_W(block,CNODE_PRED_LIST)=node;
            }
            goto next;
splice:
            {
                CNODE_W(node,CNODE_PRED_NEXT)=CNODE_W(CNODE_W(block,CNODE_PRED_LIST),CNODE_PRED_NEXT);
                CNODE_W(CNODE_W(block,CNODE_PRED_LIST),CNODE_PRED_NEXT)=node;
            }
next:;
        }
        for(node=CODE_BLOCK_LIST_HEAD;node!=0;node=(CNODE_W(node,CNODE_NEXT))) {
            /* Second walk: for each block, take its predecessors in list order and compare each
               ('candidate', starting as the head) with every predecessor after it, splitting off
               common tails. Once a tail has been split off, 'candidate' is the new tail block and
               each later predecessor compared with it is unlinked from the list. When optimising
               for speed (OPTION_OPTIMIZE_SPEED), the walk stops at a predecessor that jumps, since
               merging would only add jumps. */
            block=CNODE_W(node,CNODE_PRED_LIST);
            while(block!=0) {
                if(OPTION_OPTIMIZE_SPEED!=0) {
                    if(CNODE_W(block,CNODE_JUMP_KIND)!=0) break;
                }
                candidate=block; previous=block;
                block2=CNODE_W(block,CNODE_PRED_NEXT);
                while(block2!=0) {
                    candidate=SPLIT_COMMON_TAIL(block2,candidate);
                    if(candidate!=block) {
                        block2=CNODE_W(block2,CNODE_PRED_NEXT);CNODE_W(previous,CNODE_PRED_NEXT)=block2;
                    } else {
                        previous=block2;block2=CNODE_W(block2,CNODE_PRED_NEXT);
                    }
                }
                block=CNODE_W(block,CNODE_PRED_NEXT);
            }
        }
    } while(CROSS_JUMP_CHANGED!=0);
}
