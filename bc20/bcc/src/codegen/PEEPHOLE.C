/* target: ovr173_C101UNIT */
/* Role: peephole pass over the code-node list: tracks register contents, drops redundant
   loads. Entry points: ELIMINATE_REDUNDANT_LOADS. Map of all sources: docs/SOURCE-MAP.md. */
/* opts: -mm -y -G -O -Z -p -Y */
/* Overview: the redundant-load pass, run by GENERATE_FUNCTION_CODE after register
   allocation when optimising. It walks the function's code ops in block order and keeps,
   for each of the 16 registers, a slot (struct Slot, 4 bytes each: the op
   whose value the register holds and the store stamp at that moment). An op whose value
   is already in its register is marked dead (COPF_DEAD) so no load is emitted; a
   memory operand folded into an instruction (COPF_FOLDED) whose value already sits in a
   register the instruction accepts is turned into a register (MARK_REDUNDANT_OPERAND).
   Validity is tracked with stamps: PEEPHOLE_STORE_STAMP counts stores, each variable
   keeps the stamp of its last store (VAR_STORE_STAMP) and PEEPHOLE_MEMORY_STORE_STAMP
   that of the last store through a pointer, which may change any variable kept in memory
   unless OPTION_SUPPRESS_RELOADS (inferred: -Z, 'suppress redundant loads') says to
   assume it does not. All slots are forgotten at a block whose register contents are
   unknown (BLOCKF_REGS_UNKNOWN, e.g. a jump target), at inline-assembler blocks and
   after a call (OPF_CALL); other ops forget the registers they destroy
   (REGISTER_MASK_TABLE[tail[5]]). Register history entries (pops, moves, exchanges) also
   overwrite slots. Table entry bytes used: flags (OPF_VARIABLE, OPF_NO_OPERANDS,
   OPF_NO_USE, OPF_STORES_LEFT, OPF_RESULT_IN_LEFT, OPF_CALL), tail[2]/tail[3] the
   register classes allowed for the left/right operand (REG_CLASS_MASK_TABLE), tail[5]
   the destroyed-register set. */
#include <dos.h>
#include "DATA.H"
#include "OPCODE.H"
#include "POOL.H"


static void near pascal CLEAR_REGISTER_SLOTS(void);
/* CLEAR_REGISTER_SLOTS: forgets the contents of all 16 register slots (the value word
   of each struct Slot behind PEEPHOLE_STORE_STAMP) and the last pointer store. */
static void near pascal CLEAR_REGISTER_SLOTS(void)
{
    register unsigned int near *cursor;
    for(cursor=(unsigned int near *)((char near *)&PEEPHOLE_STORE_STAMP+2);cursor<=(unsigned int near *)((char near *)&PEEPHOLE_STORE_STAMP+62);cursor+=2)
        *cursor=0;
    PEEPHOLE_MEMORY_STORE_STAMP=0;
}


/* CLEAR_SLOTS_BY_MASK: forgets the slots of the registers whose bits are set in 'mask'. */
static void near pascal CLEAR_SLOTS_BY_MASK(unsigned int mask)
{
    register unsigned int near *cursor;
    register unsigned int bits;
    bits=mask;
    cursor=(unsigned int near *)((char near *)&PEEPHOLE_STORE_STAMP+2);
    while(bits) {
        if(bits&1) *cursor=0;
        cursor+=2;
        bits>>=1;
    }
}


static int near pascal REGISTER_HOLDS_VALUE(unsigned int held,unsigned int wanted,unsigned int stamp);
extern unsigned int VARIABLE_TABLE_SEG;
struct Descriptor { unsigned char prefix[3]; long flags; unsigned char tail[12]; };
extern struct Descriptor OPCODE_DESCRIPTOR_TABLE[];
/* REGISTER_HOLDS_VALUE: true when op 'wanted' computes the same value as op 'held', the
   value a register was loaded with when the store stamp was 'stamp' ('held' 0: the
   register holds nothing known). Only leaves count: the same opcode (not a call) and
   either the same variable and offset (always true for the address or segment of a
   variable, OPF_VARIABLE with OPF_NO_OPERANDS; otherwise only if the variable was not
   stored since, not hit by a later pointer store when it lives in memory, and without
   VAR_FLAGS 0x80, inferred: volatile) or, for constants, the same long value. */
static int near pascal REGISTER_HOLDS_VALUE(unsigned int held,unsigned int wanted,unsigned int stamp)
{
    register unsigned int op,op2;
    if (held==0) return 0;
    op=held<<2;
    op2=wanted<<2;
    if (COP_B(op,COP_OPCODE)!=COP_B(op2,COP_OPCODE)) return 0;
    if (OPCODE_DESCRIPTOR_TABLE[COP_B(op,COP_OPCODE)].flags&OPF_CALL) return 0;
    if (OPCODE_DESCRIPTOR_TABLE[COP_B(op,COP_OPCODE)].flags&OPF_VARIABLE) {
        if (OPND_W(op,OPND_LEFT)!=OPND_W(op2,OPND_LEFT) || OPND_W(op,OPND_RIGHT)!=OPND_W(op2,OPND_RIGHT)) return 0;
        if (OPCODE_DESCRIPTOR_TABLE[COP_B(op,COP_OPCODE)].flags&OPF_NO_OPERANDS) return 1;
        _AX=OPND_W(op,OPND_LEFT);
        _CX=_AX;
        if (VAR_W(_CX,VAR_STORE_STAMP)>stamp) { op=op; return 0; }
        if ((VAR_B(_CX,VAR_FLAGS)&VARF_IN_MEMORY) && PEEPHOLE_MEMORY_STORE_STAMP>stamp) { op=op; return 0; }
        if (VAR_B(_CX,VAR_FLAGS)&0x80) { op=op; return 0; }
        return 1;
    }
    if (OPCODE_DESCRIPTOR_TABLE[COP_B(op,COP_OPCODE)].flags&OPF_NO_OPERANDS)
        return *((long far *)MK_FP(CODE_OPERAND_POOL_SEG,op))==*((long far *)MK_FP(CODE_OPERAND_POOL_SEG,op2));
    else {
        failed:
            return 0;
    }
}


static unsigned char near pascal FIND_ASSIGNED_REGISTER(unsigned int op);


/* FIND_ASSIGNED_REGISTER: the register that op number 'op' occupies at its own position:
   that of the last history entry at or before it that moves the value (following
   exchanges, HIST_EXCHANGE, backwards to the partner op), or else its COP_REGISTER.
   REGALLOC.C has the same search. */
static unsigned char near pascal FIND_ASSIGNED_REGISTER(unsigned int op)
{
    register unsigned int entry;

    entry = HISTORY_END_OFFSET;
    while (entry) {
        entry -= RHIST_SIZE;
        if (RHIST_W(entry, RHIST_INSN_INDEX) > op)
            continue;
        if (RHIST_W(entry, RHIST_VALUE_OP) == op) {
            if (RHIST_B(entry, RHIST_ACTION) == HIST_EXCHANGE) {
                op = RHIST_W(entry, RHIST_PARTNER);
                continue;
            }
            return RHIST_B(entry, RHIST_REGISTER);
        } else {
            if (RHIST_B(entry, RHIST_ACTION) == HIST_EXCHANGE && RHIST_W(entry, RHIST_PARTNER) == op)
                op = RHIST_W(entry, RHIST_VALUE_OP);
        }
    }
    return *((unsigned char far *)MK_FP(CODE_OP_POOL_SEG, (op << 2) + COP_REGISTER));
}


static void far pascal MARK_REDUNDANT_OPERAND(unsigned int operand, unsigned int regclass);

/* MARK_REDUNDANT_OPERAND: folded operand op 'operand' may use registers of class
   'regclass'. If one of them already holds its value, the operand becomes a register
   operand: the op keeps only COPF_FOLDED and gets COPF_DEAD, and COP_REGISTER is set to
   the register that FIND_ASSIGNED_REGISTER gives for the operand itself, not to the
   number of the slot that was found ('index' counts the slots and is not used). */
static void far pascal MARK_REDUNDANT_OPERAND(unsigned int operand, unsigned int regclass)
{
    unsigned int mask;
    unsigned char index;
    register unsigned int near *cursor;
    register unsigned int entry;

    mask = REG_CLASS_MASK_TABLE[regclass];
    cursor = (unsigned int near *)((char near *)&PEEPHOLE_STORE_STAMP+2);
    index = 0;
    while (mask) {
        if ((mask & 1) && cursor[0] &&
                REGISTER_HOLDS_VALUE(cursor[0], operand, cursor[1])) {
            entry = operand << 2;
            *((unsigned char far *)MK_FP(CODE_OP_POOL_SEG, entry + COP_REGISTER)) = FIND_ASSIGNED_REGISTER(operand);
            *((unsigned char far *)MK_FP(CODE_OP_POOL_SEG, entry + COP_FLAGS)) &= COPF_FOLDED;
            *((unsigned char far *)MK_FP(CODE_OP_POOL_SEG, entry + COP_FLAGS)) |= COPF_DEAD;
            return;
        }
        cursor += 2;
        index++;
        mask >>= 1;
    }
}


extern unsigned int FLOW_BLOCK_POOL_SEG; extern unsigned int VARIABLE_TABLE_SEG;

struct Slot { unsigned int value,stamp; };
extern signed char far pascal GET_ASSIGNED_REGISTER(unsigned int);
#define SLOT(n) (((struct Slot near *)((char near *)&PEEPHOLE_STORE_STAMP+2))+(n))
/* ELIMINATE_REDUNDANT_LOADS: the pass described in the overview, over the current
   function. Stamps start at 0 for every variable. */
void far pascal ELIMINATE_REDUNDANT_LOADS(void)
{
    unsigned int op;
    unsigned int block,left,right,history,variable,index,leftIndex,rightIndex,count;
    struct Slot near *slot;
    struct Descriptor near *entry;
    CLEAR_REGISTER_SLOTS();
    PEEPHOLE_STORE_STAMP=0;
    for (variable=2;variable<VARIABLE_TABLE_END;variable+=VAR_SIZE)
        VAR_W(variable,VAR_STORE_STAMP)=0;
    for (block=CODE_BLOCK_LIST_HEAD;block;block=CNODE_W(block,CNODE_NEXT)) {
        if (CNODE_W(block,CNODE_FLAGS)&BLOCKF_REGS_UNKNOWN) CLEAR_REGISTER_SLOTS();
        if (CNODE_W(block,CNODE_KIND)==BLOCK_ASM) CLEAR_REGISTER_SLOTS();
        if (CNODE_W(block,CNODE_KIND)==BLOCK_CODE || CNODE_W(block,CNODE_KIND)==BLOCK_SWITCH) {
            index=CNODE_W(block,CNODE_FIRST_OP);
            count=CNODE_W(block,CNODE_OP_COUNT);
            op=index<<2;
            history=CNODE_W(block,CNODE_HISTORY);
            for (;count;++index,--count,op+=4) {
                while (history<HISTORY_END_OFFSET && *((unsigned int far *)MK_FP(REG_HISTORY_POOL_SEG,history+RHIST_INSN_INDEX))==index) {
                    switch ((unsigned int)RHIST_B(history,RHIST_ACTION)) {
                    case HIST_EXCHANGE:
                        left=RHIST_W(history,RHIST_VALUE_OP)<<2;
                        SLOT((int)FAR_SC(CODE_OP_POOL_SEG,left,COP_REGISTER))->value=0;
                    case HIST_POP: case HIST_MOVE:
                        SLOT((int)FAR_SC(REG_HISTORY_POOL_SEG,history,RHIST_REGISTER))->value=0;
                    }
                    history+=RHIST_SIZE;
                }
                if (COP_B(op,COP_FLAGS)&(COPF_FOLDED|COPF_DEAD)) continue;
                entry=&OPCODE_DESCRIPTOR_TABLE[COP_B(op,COP_OPCODE)];
                /* An op computed into a register: if the register already holds the same value, drop the
                   op; otherwise the register now holds it. For the register copies (OP_COPY_B to
                   OP_COPY_W_SAME) the value compared is their left operand. */
                if (COP_B(op,COP_REGISTER)!=REG_NONE) {
                    unsigned int value;
                    value=index;
                    slot=SLOT((int)(signed char)FIND_ASSIGNED_REGISTER(index));
                    if (COP_B(op,COP_OPCODE)>=OP_COPY_B && COP_B(op,COP_OPCODE)<=OP_COPY_W_SAME) {
                        value=OPND_W(op,OPND_LEFT);
                    }
                    if (REGISTER_HOLDS_VALUE(slot->value,value,slot->stamp)) {
                        COP_B(op,COP_FLAGS)|=COPF_DEAD;
                    } else {
                        slot->value=value;
                        slot->stamp=PEEPHOLE_STORE_STAMP;
                    }
                /* OPF_RESULT_IN_LEFT: the op leaves its own value in its left operand's register. */
                } else if (entry->flags&OPF_RESULT_IN_LEFT) {
                    signed char reg;
                    reg=GET_ASSIGNED_REGISTER(OPND_W(op,OPND_LEFT));
                    if (reg!=-1) {
                        slot=SLOT((int)reg);
                        if (REGISTER_HOLDS_VALUE(slot->value,index,slot->stamp)) {
                            COP_B(op,COP_FLAGS)|=COPF_DEAD;
                        } else {
                            slot->value=index;
                            slot->stamp=PEEPHOLE_STORE_STAMP;
                        }
                    }
                }
                /* A store (the op works in place on its left operand): stamp it. A variable target gets
                   the new stamp and loses any register copy; when the op writes the value of a right
                   operand that sits in a register, that register now holds the variable. A register
                   target (a register op, OPF_NO_USE) forgets its slot; any other target is a store through
                   a pointer. */
                if (COP_B(op,COP_FLAGS)&COPF_ASSIGN) {
                    ++PEEPHOLE_STORE_STAMP;
                    left=OPND_W(op,OPND_LEFT)<<2;
                    if (OPCODE_DESCRIPTOR_TABLE[COP_B(left,COP_OPCODE)].flags&OPF_VARIABLE) {
                        variable=OPND_W(left,OPND_VARIABLE);
                        VAR_W(variable,VAR_STORE_STAMP)=PEEPHOLE_STORE_STAMP;
                        if (VAR_B(variable,VAR_FLAGS)&VARF_IN_REGISTER) SLOT((int)VAR_SC(variable,VAR_REGISTER))->value=0;
                        rightIndex=OPND_W(op,OPND_RIGHT);
                        right=rightIndex<<2;
                        if ((entry->flags&OPF_STORES_LEFT) && rightIndex) {
                            if (COP_B(right,COP_REGISTER)!=REG_NONE) {
                                slot=SLOT((int)(signed char)FIND_ASSIGNED_REGISTER(rightIndex));
                                slot->value=OPND_W(op,OPND_LEFT);
                                slot->stamp=PEEPHOLE_STORE_STAMP;
                            }
                        }
                    } else {
                        if (OPCODE_DESCRIPTOR_TABLE[COP_B(left,COP_OPCODE)].flags&OPF_NO_USE) {
                            SLOT(OPND_W(left,OPND_REGISTER))->value=0;
                        } else if (!OPTION_SUPPRESS_RELOADS) PEEPHOLE_MEMORY_STORE_STAMP=PEEPHOLE_STORE_STAMP;
                    }
                    rightIndex=OPND_W(op,OPND_RIGHT);
                    right=rightIndex<<2;
                    if (rightIndex) {
                        if (COP_B(right,COP_FLAGS)&COPF_FOLDED) MARK_REDUNDANT_OPERAND(rightIndex,(unsigned int)entry->tail[3]);
                    }
                /* An ordinary operation (not a variable, constant, register op or call, and not a
                   register copy): replace folded memory operands by registers holding the same value. */
                } else if (!(entry->flags&(OPF_CALL|OPF_NO_USE|OPF_NO_OPERANDS|OPF_VARIABLE))) {
                    if (COP_B(op,COP_OPCODE)<OP_COPY_B || COP_B(op,COP_OPCODE)>OP_COPY_W_SAME) {
                        leftIndex=OPND_W(op,OPND_LEFT);
                        left=leftIndex<<2;
                        if (leftIndex) {
                            if (COP_B(left,COP_FLAGS)&COPF_FOLDED) MARK_REDUNDANT_OPERAND(leftIndex,(unsigned int)entry->tail[2]);
                        }
                        rightIndex=OPND_W(op,OPND_RIGHT);
                        right=rightIndex<<2;
                        if (rightIndex) {
                            if (COP_B(right,COP_FLAGS)&COPF_FOLDED) MARK_REDUNDANT_OPERAND(rightIndex,(unsigned int)entry->tail[3]);
                        }
                    }
                }
                if (entry->flags&OPF_CALL) CLEAR_REGISTER_SLOTS();
                else if (entry->tail[5]) CLEAR_SLOTS_BY_MASK(REGISTER_MASK_TABLE[entry->tail[5]]);
            }
        }
    }
}
#undef SLOT
