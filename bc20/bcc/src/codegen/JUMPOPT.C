/* target: ovr171_C105UNIT */
/* Role: jump optimisation. Entry points: OPTIMIZE_JUMPS, IS_BLOCK_EMPTY,
   INVERT_JUMP_CONDITION, UNLINK_NODE. Map of all sources: docs/SOURCE-MAP.md. */
/* opts: -mm -y -G -O -Z -p -Y */
/* Overview: jump optimisation on the flow-block list, run by GENERATE_FUNCTION_CODE first
   when OPTIMIZE_ENABLED is set (RESOLVE_JUMP_TARGETS through its stub, then
   OPTIMIZE_JUMPS), before any code is laid out. RESOLVE_JUMP_TARGETS points every jump
   and case at the block that really holds code, counting references in CNODE_JUMP_REFS,
   and removes the label blocks. OPTIMIZE_JUMPS then repeats, until JUMP_OPT_CHANGED stays
   0: jumps to blocks that only jump are sent straight to the final target; unreachable
   blocks after an unconditional jump are unlinked; a jump to the next block is dropped;
   a block that falls into an empty unconditional jump takes that jump over; a target
   reached only by one jump is moved right after it (MOVE_TARGET_AFTER_JUMP);
   'conditional jump over an unconditional jump' becomes one inverted conditional jump
   (MERGE_JUMP_OVER_JUMP); switch cases that go to the default are removed. Blocks with
   BLOCKF_JUMP_FIXED keep their jump. Scope entry and exit blocks are skipped over when
   looking for the next or previous block of code. */
#include <dos.h>
#include "DATA.H"
#include "OPCODE.H"
#include "POOL.H"


static void far pascal RESOLVE_JUMP_TARGETS(void);
static unsigned int near pascal FIND_REAL_TARGET(unsigned int node);
extern unsigned int FLOW_BLOCK_POOL_SEG;
extern void far pascal POOL_FREE_ITEM(unsigned int far *,unsigned int);
/* RESOLVE_JUMP_TARGETS: first pass: replaces each jump target and switch case target by
   FIND_REAL_TARGET; inline-assembler blocks get 0x7FFF references so they are never
   removed (inferred: the text of the statement may name them), scope blocks 1. Second
   pass: unlinks and frees the label blocks; a label at the very end becomes an empty
   code block with one more reference instead, and the pass ends there. With
   JUMP_OPT_KEEP_EMPTY_BLOCKS set the removal stops at the first label. */
static void far pascal RESOLVE_JUMP_TARGETS(void)
{
    unsigned int next;
    register unsigned int node,member;
    node=CODE_BLOCK_LIST_HEAD;
    while(node!=0) {
        next=CNODE_W(node,CNODE_NEXT);
        switch(CNODE_W(node,CNODE_KIND)) {
        case BLOCK_ASM:
            CNODE_W(node,CNODE_JUMP_REFS)=0x7FFF;
        case BLOCK_CODE:
            if(CNODE_W(node,CNODE_JUMP_KIND)!=JUMP_NONE) {
                CNODE_W(node,CNODE_TARGET)=FIND_REAL_TARGET(CNODE_W(node,CNODE_TARGET));
            }
            break;
        case BLOCK_SWITCH:
            CNODE_W(node,CNODE_TARGET)=FIND_REAL_TARGET(CNODE_W(node,CNODE_TARGET)); member=CNODE_W(node,CNODE_CASE_LIST);
            while(member!=0) {
                SWCASE_W(member,SWCASE_TARGET)=FIND_REAL_TARGET(SWCASE_W(member,SWCASE_TARGET));
                member=SWCASE_W(member,SWCASE_NEXT);
            }
            break;
        case BLOCK_SCOPE_ENTRY: case BLOCK_SCOPE_EXIT:
            CNODE_W(node,CNODE_JUMP_REFS)=1;
        }
        node=next;
    }
    node=CODE_BLOCK_LIST_HEAD;
    while(node!=0) {
        next=CNODE_W(node,CNODE_NEXT);
        if(CNODE_W(node,CNODE_KIND)==BLOCK_LABEL) {
            if(JUMP_OPT_KEEP_EMPTY_BLOCKS!=0) break;
            if(CNODE_W(node,CNODE_NEXT)!=0) {
                CNODE_W(CNODE_W(node,CNODE_NEXT),CNODE_PREV)=CNODE_W(node,CNODE_PREV);
            } else {
                CNODE_W(node,CNODE_KIND)=BLOCK_CODE; CNODE_W(node,CNODE_JUMP_REFS)++;break;
            }
            if(CNODE_W(node,CNODE_PREV)!=0) {
                CNODE_W(CNODE_W(node,CNODE_PREV),CNODE_NEXT)=CNODE_W(node,CNODE_NEXT);
            } else {
                CODE_BLOCK_LIST_HEAD=CNODE_W(node,CNODE_NEXT);
            }
            POOL_FREE_ITEM(&FLOW_BLOCK_POOL_SEG,node);
        }
        node=next;
    }
}


static int near pascal IS_JUMP_ONLY_BLOCK(register unsigned int node);
int far pascal IS_BLOCK_EMPTY(register unsigned int node);
static int near pascal IS_SKIPPABLE_JUMP_TARGET(unsigned int node);
#ifdef TC101
static void near pascal MOVE_TARGET_AFTER_JUMP(unsigned int jumper,unsigned int target);
#else
static void near pascal MOVE_TARGET_AFTER_JUMP(unsigned int jumper,register unsigned int target);
#endif
static void near pascal MERGE_JUMP_OVER_JUMP(unsigned int first, unsigned int second);
static void near pascal RETARGET_JUMP(register unsigned int node, unsigned int target);
void far pascal UNLINK_NODE(register unsigned int node);
static unsigned int near pascal NEXT_CODE_NODE(register unsigned int node);
extern unsigned int FLOW_BLOCK_POOL_SEG; extern unsigned int JUMP_OPT_CHANGED;
extern void far pascal CHECK_CTRL_BREAK(void);
/* OPTIMIZE_JUMPS: the main loop described in the overview, over the current function's
   block list; 'candidate' is the next block of code after the current one. */
void far pascal OPTIMIZE_JUMPS(void)
{
    unsigned int node,candidate,child,next,member,previous;
    do {
        JUMP_OPT_CHANGED=0;
        for (node=CODE_BLOCK_LIST_HEAD;node;node=next) {
            CHECK_CTRL_BREAK();
            next=CNODE_W(node,CNODE_NEXT);
            while (IS_SKIPPABLE_JUMP_TARGET(node)) {
                RETARGET_JUMP(node,(CNODE_W(CNODE_W(node,CNODE_TARGET),CNODE_NEXT)));
            }
            if (CNODE_W(node,CNODE_KIND)==BLOCK_CODE || CNODE_W(node,CNODE_KIND)==BLOCK_SWITCH) {
                if (CNODE_W(node,CNODE_JUMP_KIND) && IS_JUMP_ONLY_BLOCK(CNODE_W(node,CNODE_TARGET))) {
                    if (!(CNODE_W(node,CNODE_FLAGS)&BLOCKF_JUMP_FIXED)) RETARGET_JUMP(node,(CNODE_W(CNODE_W(node,CNODE_TARGET),CNODE_TARGET)));
                }
            }
            candidate=NEXT_CODE_NODE(node);
            if (CNODE_W(node,CNODE_JUMP_KIND)==JUMP_JMP && !(CNODE_W(node,CNODE_FLAGS)&BLOCKF_JUMP_FIXED)) {
                while (candidate && CNODE_W(candidate,CNODE_JUMP_REFS)==0) {
                    UNLINK_NODE(candidate);
                    next=CNODE_W(node,CNODE_NEXT);
                    candidate=NEXT_CODE_NODE(node);
                }
            }
            switch (CNODE_W(node,CNODE_KIND)) {
            /* Code or asm block with no jump: an empty unreferenced code block is unlinked; a code
               block followed by an empty block that only jumps takes over that jump (and its 'jump
               fixed' flag). With a jump: a jump to the next block is removed; an unconditional jump
               to a block with one reference may pull that block up behind it; a conditional jump
               followed by an empty unconditional jump may be merged with it. */
            case BLOCK_CODE: case BLOCK_ASM:
                if (CNODE_W(node,CNODE_JUMP_KIND)==JUMP_NONE) {
                    if (CNODE_W(node,CNODE_OP_COUNT)==0 && CNODE_W(node,CNODE_KIND)==BLOCK_CODE && CNODE_W(node,CNODE_JUMP_REFS)==0)
                        UNLINK_NODE(node);
                    else if (CNODE_W(node,CNODE_KIND)!=BLOCK_ASM && candidate && CNODE_W(candidate,CNODE_KIND)==BLOCK_CODE &&
                             CNODE_W(candidate,CNODE_OP_COUNT)==0 && CNODE_W(candidate,CNODE_TARGET)!=candidate &&
                             CNODE_W(candidate,CNODE_JUMP_KIND)==JUMP_JMP) {
                        CNODE_W(node,CNODE_JUMP_KIND)=JUMP_JMP;
                        CNODE_W(node,CNODE_FLAGS)|=CNODE_W(candidate,CNODE_FLAGS)&BLOCKF_JUMP_FIXED;
                        CNODE_W(node,CNODE_TARGET)=CNODE_W(candidate,CNODE_TARGET);
                        ++CNODE_W(CNODE_W(node,CNODE_TARGET),CNODE_JUMP_REFS);
                        JUMP_OPT_CHANGED=1;
                    }
                    break;
                }
                if (CNODE_W(node,CNODE_FLAGS)&BLOCKF_JUMP_FIXED) break;
                if (candidate && CNODE_W(node,CNODE_TARGET)==candidate) {
                    --CNODE_W(candidate,CNODE_JUMP_REFS);
                    CNODE_W(node,CNODE_JUMP_KIND)=JUMP_NONE;
                    CNODE_W(node,CNODE_TARGET)=0;
                    JUMP_OPT_CHANGED=1;
                    break;
                }
                if (CNODE_W(node,CNODE_JUMP_KIND)==JUMP_JMP) {
                    candidate=CNODE_W(node,CNODE_TARGET);
                    if (CNODE_W(candidate,CNODE_JUMP_REFS)==1)
                        MOVE_TARGET_AFTER_JUMP(node,candidate);
                } else if (candidate && CNODE_W(candidate,CNODE_JUMP_KIND)==JUMP_JMP && IS_BLOCK_EMPTY(candidate)) {
                    MERGE_JUMP_OVER_JUMP(node,candidate);
                    next=CNODE_W(node,CNODE_NEXT);
                }
                break;
            /* Switch block: cases whose target only jumps are retargeted; cases that go to the
               default target are taken out of the list; with no cases left the block becomes a code
               block that jumps to the default. */
            case BLOCK_SWITCH:
                previous=0;
                for (member=CNODE_W(node,CNODE_CASE_LIST);member;member=SWCASE_W(member,SWCASE_NEXT)) {
                    child=SWCASE_W(member,SWCASE_TARGET);
                    if (IS_JUMP_ONLY_BLOCK(child)) {
                        --CNODE_W(child,CNODE_JUMP_REFS);
                        SWCASE_W(member,SWCASE_TARGET)=CNODE_W(child,CNODE_TARGET);
                        ++CNODE_W(SWCASE_W(member,SWCASE_TARGET),CNODE_JUMP_REFS);
                        child=SWCASE_W(member,SWCASE_TARGET);
                        JUMP_OPT_CHANGED=1;
                    }
                    if (CNODE_W(node,CNODE_TARGET)==child) {
                        --CNODE_W(child,CNODE_JUMP_REFS);
                        if (previous)
                            SWCASE_W(previous,SWCASE_NEXT)=SWCASE_W(member,SWCASE_NEXT);
                        else
                            CNODE_W(node,CNODE_CASE_LIST)=SWCASE_W(member,SWCASE_NEXT);
                        JUMP_OPT_CHANGED=1;
                    } else
                        previous=member;
                }
                if (CNODE_W(node,CNODE_CASE_LIST)==0) {
                    CNODE_W(node,CNODE_KIND)=BLOCK_CODE;
                    CNODE_W(node,CNODE_JUMP_KIND)=JUMP_JMP;
                    JUMP_OPT_CHANGED=1;
                    break;
                }
                break;
            }
        }
    } while(JUMP_OPT_CHANGED);
}


/* IS_JUMP_ONLY_BLOCK: true when 'node' is an empty code block (IS_BLOCK_EMPTY) whose only
   effect is an unconditional jump to another block. */
static int near pascal IS_JUMP_ONLY_BLOCK(register unsigned int node)
{
    if (node && CNODE_W(node, CNODE_KIND) == BLOCK_CODE && CNODE_W(node, CNODE_JUMP_KIND) == JUMP_JMP &&
        IS_BLOCK_EMPTY(node) && CNODE_W(node, CNODE_TARGET) != node)
        return 1;
    else
        return 0;
}


struct Descriptor { unsigned char prefix[3];long flags;unsigned char tail[12]; };
extern struct Descriptor OPCODE_DESCRIPTOR_TABLE[];
/* IS_BLOCK_EMPTY: true when code block 'node' produces no instructions: no ops, a single
   op whose table flags are all 0 in a block that no jump targets, or only dead ops
   (COPF_DEAD). Blocks of other kinds are never empty. */
int far pascal IS_BLOCK_EMPTY(register unsigned int node)
{
    unsigned int offset;
    struct Descriptor near *entry;
    register unsigned int slot;
    unsigned int count;
    if(CNODE_W(node,CNODE_KIND)!=BLOCK_CODE) return 0;
    if(CNODE_W(node,CNODE_OP_COUNT)==0) return 1;
    if(CNODE_W(node,CNODE_OP_COUNT)==1 && CNODE_W(node,CNODE_JUMP_REFS)==0) {
        offset=CNODE_W(node,CNODE_FIRST_OP)<<2;
        entry=&OPCODE_DESCRIPTOR_TABLE[COP_B(offset,COP_OPCODE)];
        if(entry->flags==0L) return 1;
    }
    count=CNODE_W(node,CNODE_OP_COUNT);
    slot=CNODE_W(node,CNODE_FIRST_OP)<<2;
    while(count!=0) {
        if(!((unsigned int)COP_B(slot,COP_FLAGS)&COPF_DEAD)) return 0;
        count--;
        slot+=4;
    }
    return 1;
}


/* IS_SKIPPABLE_JUMP_TARGET: true when block 'node' jumps to a block that can be jumped
   past: a scope entry or exit block, or an empty code block that falls through to a next
   block. */
static int near pascal IS_SKIPPABLE_JUMP_TARGET(register unsigned int node)
{
    if (!node || !*((unsigned int far *)MK_FP(FLOW_BLOCK_POOL_SEG, node + CNODE_JUMP_KIND)))
        return 0;
    node = *((unsigned int far *)MK_FP(FLOW_BLOCK_POOL_SEG, node + CNODE_TARGET));
    if (*((unsigned int far *)MK_FP(FLOW_BLOCK_POOL_SEG, node)) == BLOCK_SCOPE_ENTRY ||
        *((unsigned int far *)MK_FP(FLOW_BLOCK_POOL_SEG, node)) == BLOCK_SCOPE_EXIT)
        return 1;
    if (CNODE_W(node, CNODE_KIND) == BLOCK_CODE && IS_BLOCK_EMPTY(node) &&
        CNODE_W(node, CNODE_JUMP_KIND) == JUMP_NONE && CNODE_W(node, CNODE_NEXT) != 0)
        return 1;
    else
        return 0;
}


#define BLOCK_KIND(r) (*((unsigned int far *)MK_FP(FLOW_BLOCK_POOL_SEG,(r))))

/* FIND_REAL_TARGET: from jump target 'node', skips labels, scope blocks and empty code
   blocks that fall through, and returns the first block that does something (the last
   block of the list if it runs off the end). That block gets one more reference and
   BLOCKF_REGS_UNKNOWN (register contents unknown when it is entered). */
static unsigned int near pascal FIND_REAL_TARGET(register unsigned int node)
{
    for (; node; node = CNODE_W(node, CNODE_NEXT)) {
        if (BLOCK_KIND(node) == BLOCK_LABEL || BLOCK_KIND(node) == BLOCK_SCOPE_ENTRY || BLOCK_KIND(node) == BLOCK_SCOPE_EXIT)
            continue;
        if (BLOCK_KIND(node) != BLOCK_CODE || CNODE_W(node, CNODE_JUMP_KIND) != JUMP_NONE || !IS_BLOCK_EMPTY(node))
            break;
    }
    if (!node)
        node = CODE_BLOCK_LIST_TAIL;
    CNODE_W(node, CNODE_JUMP_REFS)++;
    CNODE_W(node, CNODE_FLAGS) |= BLOCKF_REGS_UNKNOWN;
    return node;
}
#undef BLOCK_KIND


static void near pascal ADD_TARGET_REF(unsigned int node);

/* ADD_TARGET_REF: counts one more reference on the jump target of block 'node'. */
static void near pascal ADD_TARGET_REF(unsigned int node)
{
#ifdef TC101
    register unsigned int target;
    target=CNODE_W(node,CNODE_TARGET);
#else
    register unsigned int cursor=node;
    register unsigned int target;
    target=((unsigned int far *)MK_FP(FLOW_BLOCK_POOL_SEG,cursor))[CNODE_TARGET/2];
#endif
    ((unsigned int far *)MK_FP(FLOW_BLOCK_POOL_SEG,target))[CNODE_JUMP_REFS/2]++;
}


#ifdef TC101
static void near pascal DROP_TARGET_REF(unsigned int node);
#else
static void near pascal DROP_TARGET_REF(register unsigned int node);
#endif

/* DROP_TARGET_REF: counts one reference less on the jump target of block 'node'. */
#ifdef TC101
static void near pascal DROP_TARGET_REF(unsigned int node)
#else
static void near pascal DROP_TARGET_REF(register unsigned int node)
#endif
{
#ifdef TC101
    CNODE_W(CNODE_W(node,CNODE_TARGET),CNODE_JUMP_REFS)--;
#else
    ((unsigned int far *)MK_FP(FLOW_BLOCK_POOL_SEG,
        ((unsigned int far *)MK_FP(FLOW_BLOCK_POOL_SEG,node))[CNODE_TARGET/2]))[CNODE_JUMP_REFS/2]--;
#endif
}


static unsigned int near pascal PREV_CODE_NODE(register unsigned int node);
/* MOVE_TARGET_AFTER_JUMP: block 'jumper' jumps unconditionally to 'target', and that is
   the only reference to 'target'. If the block of code before 'target' ends with an
   unconditional jump (so nothing falls into 'target'), the run of blocks from 'target'
   through the first block after it that ends in an unconditional jump, none of those
   after 'target' referenced, is moved to just after 'jumper', which then falls into it
   instead of jumping. If that
   run ends at 'jumper' itself, the whole run is a loop nothing else reaches, and its
   blocks are unlinked. */
#ifdef TC101
static void near pascal MOVE_TARGET_AFTER_JUMP(unsigned int jumper,unsigned int target)
#else
static void near pascal MOVE_TARGET_AFTER_JUMP(unsigned int jumper,register unsigned int target)
#endif
{
    unsigned int previous,next,after;
    register unsigned int cursor;
    previous=PREV_CODE_NODE(target);
    if(previous==0 || CNODE_W(previous,CNODE_JUMP_KIND)!=JUMP_JMP) return;
    cursor=CNODE_W(target,CNODE_NEXT);
    while(cursor!=0) {
        if(CNODE_W(cursor,CNODE_JUMP_REFS)!=0) return;
        else if(CNODE_W(cursor,CNODE_JUMP_KIND)==JUMP_JMP) break;
        cursor=CNODE_W(cursor,CNODE_NEXT);
    }
    if(cursor==0) return;
    if(cursor==jumper) {
        for(;;) {
            cursor=NEXT_CODE_NODE(target);
            if(CNODE_W(target,CNODE_JUMP_KIND)!=JUMP_NONE && CNODE_W(target,CNODE_JUMP_KIND)!=JUMP_JMP)
                CNODE_W(CNODE_W(target,CNODE_TARGET),CNODE_JUMP_REFS)--;
            UNLINK_NODE(target);
            if(target==jumper) break;
            target=cursor;
        }
    } else {
        after=CNODE_W(jumper,CNODE_NEXT);
        next=CNODE_W(cursor,CNODE_NEXT);
        previous=CNODE_W(target,CNODE_PREV);
        CNODE_W(previous,CNODE_NEXT)=next;
        if(next!=0)
            CNODE_W(next,CNODE_PREV)=previous;
        CNODE_W(cursor,CNODE_NEXT)=after;
        CNODE_W(after,CNODE_PREV)=cursor;
        CNODE_W(jumper,CNODE_NEXT)=target;
        CNODE_W(target,CNODE_PREV)=jumper;
        CNODE_W(jumper,CNODE_JUMP_KIND)=JUMP_NONE;
        CNODE_W(jumper,CNODE_TARGET)=0;
    }
}


int far pascal INVERT_JUMP_CONDITION(unsigned int kind);

/* MERGE_JUMP_OVER_JUMP: 'first' jumps conditionally to the block after 'second', which is
   an empty block with an unconditional jump. The condition of 'first' is inverted and it
   now jumps to the target of 'second', which is unlinked ('jcc L1; jmp L2; L1:' becomes
   'jncc L2; L1:'). Nothing is done when 'first' jumps elsewhere. */
#ifdef TC101
static void near pascal MERGE_JUMP_OVER_JUMP(register unsigned int destination, unsigned int source)
{
    register unsigned int current;
#else
static void near pascal MERGE_JUMP_OVER_JUMP(unsigned int first, unsigned int second)
{
    register unsigned int destination = first;
    register unsigned int source = second;
    unsigned int current;
#endif

    current = NEXT_CODE_NODE(source);
    if (!current)
        return;
    if (*(unsigned int far *)MK_FP(FLOW_BLOCK_POOL_SEG, destination + CNODE_TARGET) != current)
        return;
    --*(unsigned int far *)MK_FP(FLOW_BLOCK_POOL_SEG, current + CNODE_JUMP_REFS);
    *(unsigned int far *)MK_FP(FLOW_BLOCK_POOL_SEG, destination + CNODE_TARGET) =
        *(unsigned int far *)MK_FP(FLOW_BLOCK_POOL_SEG, source + CNODE_TARGET);
    ++*(unsigned int far *)MK_FP(FLOW_BLOCK_POOL_SEG,
        *(unsigned int far *)MK_FP(FLOW_BLOCK_POOL_SEG, destination + CNODE_TARGET) + CNODE_JUMP_REFS);
    *(unsigned int far *)MK_FP(FLOW_BLOCK_POOL_SEG, destination + CNODE_JUMP_KIND) =
        INVERT_JUMP_CONDITION(*(unsigned int far *)MK_FP(FLOW_BLOCK_POOL_SEG, destination + CNODE_JUMP_KIND));
    UNLINK_NODE(source);
}


/* INVERT_JUMP_CONDITION: the jump kind (JUMP_) with the opposite condition of 'kind',
   from JUMP_CONDITION_INVERSE_TABLE. */
int far pascal INVERT_JUMP_CONDITION(unsigned int kind)
{
    return JUMP_CONDITION_INVERSE_TABLE[kind];
}


extern unsigned int JUMP_OPT_CHANGED;

/* RETARGET_JUMP: makes block 'node' jump to 'target' instead, moving the reference count. */
static void near pascal RETARGET_JUMP(register unsigned int node, unsigned int target)
{
    DROP_TARGET_REF(node);
    ((unsigned int far *)MK_FP(FLOW_BLOCK_POOL_SEG, node))[CNODE_TARGET/2] = target;
    ADD_TARGET_REF(node);
    JUMP_OPT_CHANGED = 1;
}


/* UNLINK_NODE: takes block 'node' out of the function's list (fixing the head and tail)
   and, if it was a jump-only block, drops its reference on its target. The block is not
   freed. */
void far pascal UNLINK_NODE(register unsigned int node)
{
    if (node == CODE_BLOCK_LIST_HEAD)
        CODE_BLOCK_LIST_HEAD = CNODE_W(node, CNODE_NEXT);
    if (node == CODE_BLOCK_LIST_TAIL)
        CODE_BLOCK_LIST_TAIL = CNODE_W(node, CNODE_PREV);
    if (IS_JUMP_ONLY_BLOCK(node))
        DROP_TARGET_REF(node);
    if (CNODE_W(node, CNODE_PREV) != 0)
        CNODE_W(CNODE_W(node, CNODE_PREV), CNODE_NEXT) = CNODE_W(node, CNODE_NEXT);
    if (CNODE_W(node, CNODE_NEXT) != 0)
        CNODE_W(CNODE_W(node, CNODE_NEXT), CNODE_PREV) = CNODE_W(node, CNODE_PREV);
    JUMP_OPT_CHANGED = 1;
}


/* NEXT_CODE_NODE: the next block after 'node' that is not a scope entry or exit block, or
   0. */
static unsigned int near pascal NEXT_CODE_NODE(register unsigned int node)
{
    for(;;) {
        node=CNODE_W(node,CNODE_NEXT);
        if(!node)
            return node;
        switch(CNODE_W(node,CNODE_KIND)) {
        case BLOCK_SCOPE_ENTRY:
        case BLOCK_SCOPE_EXIT:
            break;
        default:
            return node;
        }
    }
}


/* PREV_CODE_NODE: the same backwards. */
static unsigned int near pascal PREV_CODE_NODE(register unsigned int node)
{
    for(;;) {
        node=CNODE_W(node,CNODE_PREV);
        if(!node)
            return node;
        switch(CNODE_W(node,CNODE_KIND)) {
        case BLOCK_SCOPE_ENTRY:
        case BLOCK_SCOPE_EXIT:
            break;
        default:
            return node;
        }
    }
}
