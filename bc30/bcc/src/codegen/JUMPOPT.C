/* in BCC: 50 at 0000 */
/* opts: -O-g */
/* JUMPOPT.C: makes the jumps between the blocks better. First every jump is led to a block that does something and the labels go
   away; BLOCK_EXTRA(block, references) counts the jumps to a block from then on. Then jumps to jumps, jumps to the next block,
   jumps over jumps and blocks that nothing reaches are taken away until nothing changes any more. */
#include "CODE.H"
#include "OPTIONS.H"

static unsigned near pascal FIND_REAL_TARGET(unsigned block);
static int near pascal IS_JUMP_ONLY_BLOCK(unsigned block);
static int near pascal JUMPS_TO_NOTHING(unsigned block);
static int near pascal JUMPS_OVER_NOTHING(unsigned block);
static void near pascal REMOVE_USELESS_JUMP(unsigned block, unsigned target);
static void near pascal RETARGET_JUMP(unsigned block, unsigned target);
static void near pascal MOVE_TARGET_AFTER_JUMP(unsigned jumper, unsigned target);
static void near pascal MERGE_JUMP_OVER_JUMP(unsigned first, unsigned second);
static unsigned near pascal NEXT_CODE_BLOCK(unsigned block);
static unsigned near pascal PREVIOUS_CODE_BLOCK(unsigned block);

static int JUMPS_CHANGED;
static int KEEP_LABELS;                 /* always 0 */

static char OPPOSITE_JUMPS[] = {
    JUMP_JMP, JUMP_NONE, JUMP_JGE, JUMP_JLE, JUMP_JAE, JUMP_JBE, JUMP_JG, JUMP_JL, JUMP_JA, JUMP_JB, JUMP_JNE, JUMP_JE,
    JUMP_JNC, JUMP_JC, JUMP_JNO, JUMP_JO, JUMP_JNS, JUMP_JS, JUMP_JNP, JUMP_JP
};

/* leads all jumps and cases to blocks with code, and takes the labels away */
void far pascal RESOLVE_JUMP_TARGETS(void)
{
    register unsigned block, next;
    struct SwitchCase far *member;

    if (!(OPTIMIZE_JUMPS || GLOBAL_SUBEXPRESSIONS || COMPACT_LOOPS || INDUCTION_VARIABLES || SUPPRESS_RELOADS))
        return;
    for (block = CODE_FUNCTION.first_block; block; block = BLOCK(block, next))
        BLOCK_EXTRA(block, references) = 0;
    for (block = SWITCH_TABLES; block; block = BLOCK(block, next))
        if (BLOCK(block, target))
            BLOCK_EXTRA(BLOCK(block, target), references) = 0x7FFF;
    for (block = CODE_FUNCTION.first_block; block; block = next) {
        next = BLOCK(block, next);
        switch (BLOCK(block, kind)) {
        case BLOCK_CODE:
            if (BLOCK(block, jump)) {
                BLOCK(block, target) = FIND_REAL_TARGET(BLOCK(block, target));
                BLOCK_EXTRA(BLOCK(block, target), references)++;
            }
            break;
        case BLOCK_SWITCH:
            BLOCK(block, target) = FIND_REAL_TARGET(BLOCK(block, target));
            BLOCK_EXTRA(BLOCK(block, target), references)++;
            for (member = BLOCK_EXTRA(block, data); member; member = member->next) {
                member->target = FIND_REAL_TARGET(member->target);
                BLOCK_EXTRA(member->target, references)++;
            }
            break;
        case BLOCK_SCOPE_ENTRY:
        case BLOCK_SCOPE_EXIT:
            BLOCK_EXTRA(block, references) = 1;
        case BLOCK_ASM:
            BLOCK_EXTRA(block, references) = 0x7FFF;
        }
    }
    for (block = CODE_FUNCTION.first_block; block; block = next) {
        next = BLOCK(block, next);
        if (BLOCK(block, kind) == BLOCK_LABEL) {
            if (KEEP_LABELS)
                return;
            if (BLOCK(block, next))
                BLOCK(BLOCK(block, next), previous) = BLOCK(block, previous);
            else {
                BLOCK(block, kind) = BLOCK_CODE;
                BLOCK_EXTRA(block, references)++;
                return;
            }
            if (BLOCK(block, previous))
                BLOCK(BLOCK(block, previous), next) = BLOCK(block, next);
            else
                CODE_FUNCTION.first_block = BLOCK(block, next);
            TABLE_FREE(&BLOCKS, block);
            TABLE_FREE(&BLOCK_DATA, block);
            TABLE_FREE(&BLOCK_INFOS, block);
        }
    }
}

void far pascal IMPROVE_JUMPS(void)
{
    register unsigned block, follower;
    unsigned next;

    if (!OPTIMIZE_JUMPS)
        return;
    do {
        JUMPS_CHANGED = 0;
        for (block = CODE_FUNCTION.first_block; block; block = next) {
            CHECK_CTRL_BREAK();
            next = BLOCK(block, next);
            while (JUMPS_TO_NOTHING(block))
                RETARGET_JUMP(block, BLOCK(BLOCK(block, target), next));
            while (JUMPS_OVER_NOTHING(block))
                REMOVE_USELESS_JUMP(block, BLOCK(block, target));
            if ((BLOCK(block, kind) == BLOCK_CODE || BLOCK(block, kind) == BLOCK_SWITCH) &&
                BLOCK(block, jump) && IS_JUMP_ONLY_BLOCK(BLOCK(block, target)) && !(BLOCK(block, flags) & BLOCKF_JUMP_FIXED))
                RETARGET_JUMP(block, BLOCK(BLOCK(block, target), target));
            follower = NEXT_CODE_BLOCK(block);
            if (BLOCK(block, jump) == JUMP_JMP && !(BLOCK(block, flags) & BLOCKF_JUMP_FIXED))
                while (follower && !BLOCK_EXTRA(follower, references)) {
                    UNLINK_BLOCK(follower);
                    next = BLOCK(block, next);
                    follower = NEXT_CODE_BLOCK(block);
                }
            switch (BLOCK(block, kind)) {
            case BLOCK_CODE:
            case BLOCK_ASM:
                if (!BLOCK(block, jump)) {
                    if (!BLOCK(block, count) && BLOCK(block, kind) == BLOCK_CODE && !BLOCK_EXTRA(block, references))
                        UNLINK_BLOCK(block);
                    else if (BLOCK(block, kind) != BLOCK_ASM && follower && BLOCK(follower, kind) == BLOCK_CODE &&
                             IS_BLOCK_EMPTY(follower) && BLOCK(follower, target) != follower && BLOCK(follower, jump) == JUMP_JMP) {
                        BLOCK(block, jump) = JUMP_JMP;
                        BLOCK(block, flags) |= BLOCK(follower, flags) & BLOCKF_JUMP_FIXED;
                        BLOCK(block, target) = BLOCK(follower, target);
                        BLOCK_EXTRA(BLOCK(block, target), references)++;
                        JUMPS_CHANGED = 1;
                    }
                    break;
                }
                if (BLOCK(block, flags) & BLOCKF_JUMP_FIXED)
                    break;
                if (follower && BLOCK(block, target) == follower) {
                    BLOCK_EXTRA(follower, references)--;
                    BLOCK(block, jump) = JUMP_NONE;
                    BLOCK(block, target) = 0;
                    JUMPS_CHANGED = 1;
                    break;
                }
                if (BLOCK(block, jump) == JUMP_JMP) {
                    follower = BLOCK(block, target);
                    if (BLOCK_EXTRA(follower, references) == 1)
                        MOVE_TARGET_AFTER_JUMP(block, follower);
                } else if (follower && BLOCK(follower, jump) == JUMP_JMP && IS_BLOCK_EMPTY(follower)) {
                    MERGE_JUMP_OVER_JUMP(block, follower);
                    next = BLOCK(block, next);
                }
            }
        }
    } while (JUMPS_CHANGED);
}

/* cases that lead to a jump, or to where the switch goes without a case */
void far pascal IMPROVE_SWITCH_CASES(void)
{
    register unsigned block, target;
    unsigned next;
    struct SwitchCase far *member, far *following, far *previous;

    if (!OPTIMIZE_JUMPS)
        return;
    do {
        JUMPS_CHANGED = 0;
        for (block = CODE_FUNCTION.first_block; block; block = next) {
            CHECK_CTRL_BREAK();
            next = BLOCK(block, next);
            if (BLOCK(block, kind) == BLOCK_SWITCH) {
                previous = 0;
                for (member = BLOCK_EXTRA(block, data); member; member = member->next) {
                    target = member->target;
                    if (IS_JUMP_ONLY_BLOCK(target)) {
                        BLOCK_EXTRA(target, references)--;
                        member->target = BLOCK(target, target);
                        BLOCK_EXTRA(member->target, references)++;
                        target = member->target;
                        JUMPS_CHANGED = 1;
                    }
                    if (BLOCK(block, target) == target) {
                        BLOCK_EXTRA(target, references)--;
                        if (previous)
                            previous->next = member->next;
                        else
                            BLOCK_EXTRA(block, data) = member->next;
                        JUMPS_CHANGED = 1;
                    } else
                        previous = member;
                }
                if (!BLOCK_EXTRA(block, data)) {
                    BLOCK(block, kind) = BLOCK_CODE;
                    BLOCK(block, jump) = JUMP_JMP;
                    JUMPS_CHANGED = 1;
                    break;
                }
            }
        }
    } while (JUMPS_CHANGED);
}

/* whether a block does nothing but jump to another one */
static int near pascal IS_JUMP_ONLY_BLOCK(register unsigned block)
{
    if (block && BLOCK(block, kind) == BLOCK_CODE && BLOCK(block, jump) == JUMP_JMP && IS_BLOCK_EMPTY(block) &&
        BLOCK(block, target) != block)
        return 1;
    else
        return 0;
}

/* whether a block makes no instructions, but for its jump */
int far pascal IS_BLOCK_EMPTY(register unsigned block)
{
    unsigned only, op, count;
    struct Operation near *known;

    if (BLOCK(block, kind) != BLOCK_CODE)
        return 0;
    if (!BLOCK(block, count))
        return 1;
    if (BLOCK(block, count) == 1 && !BLOCK_EXTRA(block, references)) {
        only = BLOCK(block, first) * 2;
        known = &OPERATIONS[OPCODE(only)];
        if (!known->flags)
            return 1;
    }
    count = BLOCK(block, count);
    op = BLOCK(block, first) * 2;
    while (count) {
        if (!(OP_FLAGS(op) & COPF_DEAD) && !(REMOVE_DEAD_STORES && OP_FLAGS(op) & COPF_ASSIGN && OP_FLAGS(op) & COPF_DONE))
            return 0;
        count--;
        op += 2;
    }
    return 1;
}

/* whether a block jumps to one that has no code, so that the jump can go to the block after it */
static int near pascal JUMPS_TO_NOTHING(register unsigned block)
{
    if (!block || !BLOCK(block, jump))
        return 0;
    block = BLOCK(block, target);
    if (BLOCK(block, kind) == BLOCK_SCOPE_ENTRY || BLOCK(block, kind) == BLOCK_SCOPE_EXIT)
        return 1;
    if (BLOCK(block, kind) == BLOCK_CODE && IS_BLOCK_EMPTY(block) && !BLOCK(block, jump) && BLOCK(block, next))
        return 1;
    else
        return 0;
}

/* the first block from this one on that does something */
static unsigned near pascal FIND_REAL_TARGET(register unsigned block)
{
    for (; block; block = BLOCK(block, next)) {
        if (BLOCK(block, kind) == BLOCK_LABEL || BLOCK(block, kind) == BLOCK_SCOPE_ENTRY || BLOCK(block, kind) == BLOCK_SCOPE_EXIT)
            continue;
        if (BLOCK(block, kind) != BLOCK_CODE || BLOCK(block, jump) || !IS_BLOCK_EMPTY(block))
            break;
    }
    if (!block)
        block = CODE_FUNCTION.last_block;
    BLOCK_EXTRA(block, references)++;
    BLOCK(block, flags) |= BLOCKF_REGS_UNKNOWN;
    return block;
}

static void near pascal ADD_REFERENCE(register unsigned block)
{
    register unsigned target = BLOCK(block, target);

    BLOCK_EXTRA(target, references)++;
}

static void near pascal DROP_REFERENCE(register unsigned block)
{
    BLOCK_EXTRA(BLOCK(block, target), references)--;
}

/* Only the block JUMPER jumps to TARGET, and nothing runs into it from above. So TARGET, and what follows it up to the next jump,
   goes behind JUMPER. When that is JUMPER itself, it is a loop that nothing reaches. */
static void near pascal MOVE_TARGET_AFTER_JUMP(unsigned jumper, register unsigned target)
{
    unsigned last, previous, after, next;

    previous = PREVIOUS_CODE_BLOCK(target);
    if (!previous || BLOCK(previous, jump) != JUMP_JMP)
        return;
    for (last = BLOCK(target, next); last; last = BLOCK(last, next)) {
        if (BLOCK_EXTRA(last, references))
            return;
        if (BLOCK(last, jump) == JUMP_JMP)
            break;
    }
    if (!last)
        return;
    if (last == jumper)
        for (;;) {
            last = NEXT_CODE_BLOCK(target);
            if (BLOCK(target, jump) && BLOCK(target, jump) != JUMP_JMP)
                BLOCK_EXTRA(BLOCK(target, target), references)--;
            UNLINK_BLOCK(target);
            if (target == jumper)
                break;
            target = last;
        }
    else {
        after = BLOCK(jumper, next);
        next = BLOCK(last, next);
        previous = BLOCK(target, previous);
        BLOCK(previous, next) = next;
        if (next)
            BLOCK(next, previous) = previous;
        BLOCK(last, next) = after;
        BLOCK(after, previous) = last;
        BLOCK(jumper, next) = target;
        BLOCK(target, previous) = jumper;
        BLOCK(jumper, jump) = JUMP_NONE;
        BLOCK(jumper, target) = 0;
    }
}

/* a jump on a condition over a block that only jumps becomes one jump on the opposite condition */
static void near pascal MERGE_JUMP_OVER_JUMP(register unsigned first, register unsigned second)
{
    unsigned after;

    if (SWITCH_TABLES)
        return;
    after = NEXT_CODE_BLOCK(second);
    if (!after || BLOCK(first, target) != after)
        return;
    BLOCK_EXTRA(after, references)--;
    BLOCK(first, target) = BLOCK(second, target);
    BLOCK_EXTRA(BLOCK(first, target), references)++;
    BLOCK(first, jump) = INVERT_JUMP_CONDITION(BLOCK(first, jump));
    UNLINK_BLOCK(second);
}

/* the jump for the opposite condition */
int far pascal INVERT_JUMP_CONDITION(register unsigned jump)
{
    return OPPOSITE_JUMPS[jump];
}

static void near pascal RETARGET_JUMP(register unsigned block, unsigned target)
{
    DROP_REFERENCE(block);
    BLOCK(block, target) = target;
    ADD_REFERENCE(block);
    JUMPS_CHANGED = 1;
}

/* whether only empty blocks are between a jump on a condition and its target */
static int near pascal JUMPS_OVER_NOTHING(register unsigned block)
{
    register unsigned follower;

    if (!block || BLOCK(block, jump) < JUMP_JL || BLOCK(block, jump) > JUMP_JNE)
        return 0;
    follower = BLOCK(block, next);
    for (;;) {
        if (!follower || BLOCK(follower, jump))
            return 0;
        if (IS_BLOCK_EMPTY(follower)) {
            if (BLOCK(follower, next) == BLOCK(block, target))
                return 1;
        } else
            return 0;
        follower = BLOCK(follower, next);
    }
}

/* takes away the jump at the end of a block, and its compare */
static void near pascal REMOVE_USELESS_JUMP(register unsigned block, unsigned target)
{
    register unsigned op;

    op = (BLOCK(block, first) + BLOCK(block, count) - 1) * 2;
    BLOCK(block, jump) = JUMP_NONE;
    DROP_REFERENCE(block);
    if (OPCODE(op) >= OP_CMP_B && OPCODE(op) <= OP_CMP_W) {
        FLAG_9490 = 0;
        sub_69_041C(LEFT(op));
        sub_69_041C(RIGHT(op));
        OP_FLAGS(op) |= COPF_DEAD;
    }
    JUMPS_CHANGED = 1;
}

/* takes a block out of the function */
void far pascal UNLINK_BLOCK(register unsigned block)
{
    if (block == CODE_FUNCTION.first_block)
        CODE_FUNCTION.first_block = BLOCK(block, next);
    if (block == CODE_FUNCTION.last_block)
        CODE_FUNCTION.last_block = BLOCK(block, previous);
    if (IS_JUMP_ONLY_BLOCK(block))
        DROP_REFERENCE(block);
    if (BLOCK(block, previous))
        BLOCK(BLOCK(block, previous), next) = BLOCK(block, next);
    if (BLOCK(block, next))
        BLOCK(BLOCK(block, next), previous) = BLOCK(block, previous);
    JUMPS_CHANGED = 1;
}

/* the next block that does not begin or end a scope, or 0 */
static unsigned near pascal NEXT_CODE_BLOCK(register unsigned block)
{
    for (;;) {
        block = BLOCK(block, next);
        if (!block)
            return block;
        switch (BLOCK(block, kind)) {
        case BLOCK_SCOPE_ENTRY:
        case BLOCK_SCOPE_EXIT:
            break;
        default:
            return block;
        }
    }
}

/* the same backwards */
static unsigned near pascal PREVIOUS_CODE_BLOCK(register unsigned block)
{
    for (;;) {
        block = BLOCK(block, previous);
        if (!block)
            return block;
        switch (BLOCK(block, kind)) {
        case BLOCK_SCOPE_ENTRY:
        case BLOCK_SCOPE_EXIT:
            break;
        default:
            return block;
        }
    }
}
