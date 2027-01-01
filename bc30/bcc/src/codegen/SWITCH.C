/* in BCC: 59 at 0000 */
/* in the IDE: 140 at 0000 */
/* opts in the IDE: -K -b- */
/* SWITCH.C: turns switch statements into code, in one of three ways:
   - comparisons, which look for the value by halves, with up to three cases in a row at the end;
   - within these a table of jumps, when a part of the cases lies close together;
   - a loop that looks for the value in a table. That is for a long value, and for cases far apart when the program shall be small.
   The tables come after the code of the function. */
#include "CODE.H"
#include "OPTIONS.H"

static void near pascal LOWER_SWITCH_TABLE_SCAN(unsigned block, int count, struct SwitchCase far *cases);
static void near pascal LOWER_SWITCH_COMPARES(unsigned block, int count, struct SwitchCase far *cases, unsigned out);
static unsigned near pascal LOWER_SWITCH_JUMP_TABLE(unsigned block, int count, struct SwitchCase far *first, struct SwitchCase far *last);

static int UNSIGNED_SWITCH = 0;         /* the value of the switch in work is unsigned */

unsigned SWITCH_TABLES;

#define SET_COUNT(block)    BLOCK(block, count) = NEXT_OPERATION - BLOCK(block, first)

static void near pascal ADD_SWITCH_TABLE(register unsigned table)
{
    BLOCK(table, next) = SWITCH_TABLES;
    SWITCH_TABLES = table;
}

void far pascal LOWER_SWITCH(register unsigned block)
{
    unsigned count;
    struct SwitchCase far *last;
    struct Value selector;
    unsigned compares;
    struct SwitchCase far *cases;

    cases = BLOCK_EXTRA(block, data);
    if (!cases) {
        BLOCK(block, kind) = BLOCK_CODE;
        return;
    }
    for (count = 1, last = cases; last->next; count++, last = last->next)
        ;
    if (BLOCK(block, flags) & BLOCKF_LONG_SWITCH) {
        LOWER_SWITCH_TABLE_SCAN(block, count, cases);
        return;
    }
    if ((unsigned) last->value - (unsigned) cases->value <= count * 3 || OPTIMIZE_SPEED || count < 4) {
        compares = NEW_BLOCK();
        selector = BLOCK_INFO(block, u.selector);
        selector.low = NEW_OPERATION(OP_COPY_W_SAME, 0, selector.low, 0);
        if (selector.high)
            selector.high = NEW_OPERATION(OP_COPY_W_SAME, 0, selector.high, 0);
        SET_COUNT(compares);
        BLOCK_INFO(block, u.selector) = selector;
        UNSIGNED_SWITCH = BLOCK(block, flags) & BLOCKF_UNSIGNED_SWITCH;
        LOWER_SWITCH_COMPARES(block, count, cases, compares);
        BLOCK(block, kind) = BLOCK_CODE;
        BLOCK(block, jump) = JUMP_NONE;
        BLOCK(block, target) = 0;
        INSERT_BLOCK_CHAIN(block, compares, BLOCK_INFO(block, weight));
    } else
        LOWER_SWITCH_TABLE_SCAN(block, count, cases);
}

/* Looks for the value with a loop: CX counts the cases, BX goes through the table. The labels stand behind the values, so the
   jump is the same distance from BX for every case. */
static void near pascal LOWER_SWITCH_TABLE_SCAN(register unsigned block, int count, struct SwitchCase far *cases)
{
    unsigned setup, jump, found, step, default_label, operation, address;
    struct Value selector;
    unsigned variable;
    unsigned loop;
    int table;

    table = NEW_BLOCK();
    BLOCK(table, kind) = SWITCH_VALUE_TABLE;
    BLOCK_EXTRA(table, data) = cases;
    BLOCK(table, flags) = BLOCK(block, flags);
    CASE_COUNT(table) = count;
    ADD_SWITCH_TABLE(table);
    selector = BLOCK_INFO(block, u.selector);
    variable = FIND_OR_ADD_VARIABLE(0, BLOCK(block, flags) & BLOCKF_LONG_SWITCH ? TK_ULONG : TK_UINT, 0);
    setup = NEW_BLOCK();
    operation = NEW_KNOWN_VARIABLE_OPERATION(OP_VAR_W, variable, 0);
    NEW_OPERATION(OP_MOV_W, COPF_ASSIGN, operation, selector.low);
    if (BLOCK(block, flags) & BLOCKF_LONG_SWITCH) {
        operation = NEW_KNOWN_VARIABLE_OPERATION(OP_VAR_W, variable, 2);
        NEW_OPERATION(OP_MOV_W, COPF_ASSIGN, operation, selector.high);
    }
    NEW_OPERATION(OP_TO_BX_CX, 0, 0, NEW_CONSTANT_OPERATION(OP_CONST_W, count));
    NEW_CONSTANT_OPERATION(OP_SWITCH_TABLE, table);
    SET_COUNT(setup);
    BLOCK(setup, kind) = BLOCK_CODE;
    BLOCK(setup, jump) = JUMP_JMP;
    BLOCK(setup, target) = 0;
    BLOCK(block, jump) = JUMP_NONE;
    default_label = BLOCK(block, target);
    BLOCK(block, target) = 0;
    BLOCK(block, kind) = BLOCK_CODE;
    loop = NEW_BLOCK();
    found = NEW_BLOCK();
    operation = NEW_OPERATION(OP_MEM_W, 0, NEW_OPERATION(OP_REG_W, 0, REG_BX, 0), NEW_OPERATION(OP_REG_W, 0, REG_CS, 0));
    NEW_OPERATION(OP_CMP_W, 0, operation, NEW_KNOWN_VARIABLE_OPERATION(OP_VAR_W, variable, 0));
    SET_COUNT(loop);
    if (!(BLOCK(block, flags) & BLOCKF_LONG_SWITCH)) {
        BLOCK(loop, jump) = JUMP_JE;
        BLOCK(loop, target) = found;
        step = NEW_BLOCK();
    } else {
        /* the high words have a table of their own behind the low ones */
        BLOCK(loop, jump) = JUMP_JNE;
        jump = NEW_BLOCK();
        address = NEW_OPERATION(OP_ADD_W, 0, NEW_OPERATION(OP_REG_W, 0, REG_BX, 0), NEW_CONSTANT_OPERATION(OP_CONST_W, count * 2));
        operation = NEW_OPERATION(OP_MEM_W, 0, address, NEW_OPERATION(OP_REG_W, 0, REG_CS, 0));
        NEW_OPERATION(OP_CMP_W, 0, operation, NEW_KNOWN_VARIABLE_OPERATION(OP_VAR_W, variable, 2));
        BLOCK(jump, jump) = JUMP_JE;
        BLOCK(jump, target) = found;
        SET_COUNT(jump);
        JOIN_BLOCK_CHAINS(loop, jump);
        step = NEW_BLOCK();
        BLOCK(loop, target) = step;
    }
    operation = NEW_OPERATION(OP_REG_W, 0, REG_BX, 0);
    NEW_OPERATION(OP_ADD_W, COPF_ASSIGN, operation, NEW_CONSTANT_OPERATION(OP_CONST_W, 2));
    BLOCK(step, jump) = JUMP_LOOP;
    BLOCK(step, target) = loop;
    SET_COUNT(step);
    JOIN_BLOCK_CHAINS(loop, step);
    /* this block is no switch any more, but the labels of the cases are still in use */
    jump = NEW_JUMP_BLOCK(default_label, 0, 0, 0, 0);
    BLOCK(jump, kind) = BLOCK_SWITCH;
    BLOCK_EXTRA(jump, data) = cases;
    JOIN_BLOCK_CHAINS(loop, jump);
    BLOCK(found, first) = NEXT_OPERATION;
    NEW_CONSTANT_OPERATION(OP_SWITCH_JUMP, BLOCK(block, flags) & BLOCKF_LONG_SWITCH ? count * 4 : count * 2);
    BLOCK(found, count) = 1;
    JOIN_BLOCK_CHAINS(loop, found);
    JOIN_BLOCK_CHAINS(setup, loop);
    INSERT_BLOCK_CHAIN(block, setup, BLOCK_INFO(block, weight));
    BLOCK_EXTRA(found, references) = 0xFFFF;
    BLOCK(setup, jump) = JUMP_NONE;
}

/* Adds the comparisons for COUNT cases to the blocks of OUT */
static void near pascal LOWER_SWITCH_COMPARES(unsigned block, int count, struct SwitchCase far *cases, unsigned out)
{
    unsigned compare, half;
    struct Value selector;
    struct SwitchCase far *last, far *middle;
    unsigned span;
    struct Value copy;
    unsigned default_jump, branch, skip;

    selector = BLOCK_INFO(block, u.selector);
    for (;;) {
        if (count <= 3) {
            for (half = 0; (int) half < count; half++, cases = cases->next) {
                if (selector.high) {
                    skip = NEW_BLOCK();
                    compare = NEW_BLOCK();
                    NEW_OPERATION(OP_CMP_W, 0, selector.high, NEW_CONSTANT_OPERATION(OP_CONST_W, ((int far *) &cases->value)[1]));
                    SET_COUNT(compare);
                    BLOCK(compare, jump) = JUMP_JNE;
                    BLOCK(compare, target) = skip;
                    JOIN_BLOCK_CHAINS(out, compare);
                }
                compare = NEW_BLOCK();
                NEW_OPERATION(OP_CMP_W, 0, selector.low, NEW_CONSTANT_OPERATION(OP_CONST_W, cases->value));
                SET_COUNT(compare);
                BLOCK(compare, jump) = JUMP_JE;
                BLOCK(compare, target) = cases->target;
                JOIN_BLOCK_CHAINS(out, compare);
                if (selector.high)
                    JOIN_BLOCK_CHAINS(out, skip);
            }
            default_jump = NEW_JUMP_BLOCK(BLOCK(block, target), 0, 0, 0, 0);
            JOIN_BLOCK_CHAINS(out, default_jump);
            return;
        }
        half = (unsigned) count >> 1;
        last = cases;
        for (span = 1; span < count; span++, last = last->next)
            if (span - 1 == half)
                middle = last;
        span = (unsigned) last->value - (unsigned) cases->value;
        if ((unsigned) (count * 3) >= span) {
            compare = NEW_BLOCK();
            copy.low = NEW_OPERATION(OP_COPY_W_SAME, 0, selector.low, 0);
            if (selector.high)
                copy.high = NEW_OPERATION(OP_COPY_W_SAME, 0, selector.high, 0);
            else
                copy.high = 0;
            BLOCK_INFO(block, u.selector) = copy;
            SET_COUNT(compare);
            JOIN_BLOCK_CHAINS(out, compare);
            compare = LOWER_SWITCH_JUMP_TABLE(block, count, cases, last);
            BLOCK_INFO(block, u.selector) = selector;
            JOIN_BLOCK_CHAINS(out, compare);
            return;
        }
        compare = NEW_BLOCK();
        NEW_OPERATION(OP_CMP_W, 0, selector.low, NEW_CONSTANT_OPERATION(OP_CONST_W, middle->value));
        BLOCK(compare, jump) = JUMP_JE;
        BLOCK(compare, target) = middle->target;
        SET_COUNT(compare);
        branch = NEW_BLOCK();
        skip = NEW_BLOCK();
        if (UNSIGNED_SWITCH)
            BLOCK(branch, jump) = JUMP_JA;
        else
            BLOCK(branch, jump) = JUMP_JG;
        BLOCK(branch, target) = skip;
        JOIN_BLOCK_CHAINS(compare, branch);
        JOIN_BLOCK_CHAINS(out, compare);
        LOWER_SWITCH_COMPARES(block, half, cases, out);
        JOIN_BLOCK_CHAINS(out, skip);
        count -= (int) (half + 1);
        cases = middle->next;
    }
}

/* A table of jumps for the cases from FIRST to LAST. The value goes to BX, less that of the first case, and may not be above the
   last one. Returns the first block. */
static unsigned near pascal LOWER_SWITCH_JUMP_TABLE(unsigned block, int count, struct SwitchCase far *first, struct SwitchCase far *last)
{
    unsigned constant, low_constant, table, head;
    struct Value selector;
    register unsigned work;

    head = NEW_BLOCK();
    selector = BLOCK_INFO(block, u.selector);
    if (BLOCK(block, flags) & BLOCKF_LONG_SWITCH) {
        if (first->value) {
            constant = NEW_CONSTANT_OPERATION(OP_CONST_W, ((int far *) &first->value)[1]);
            low_constant = NEW_CONSTANT_OPERATION(OP_CONST_W, first->value);
            selector.high = NEW_OPERATION(OP_SUB_W, 0, selector.high, constant);
            selector.low = NEW_OPERATION(OP_SBB_W, 0, selector.low, low_constant);
        }
        constant = selector.high;
        NEW_OPERATION(OP_OR_W, 0, constant, constant);
        SET_COUNT(head);
        BLOCK(head, jump) = JUMP_JNE;
        BLOCK(head, target) = BLOCK(block, target);
        work = NEW_BLOCK();
    } else {
        if (first->value) {
            constant = NEW_CONSTANT_OPERATION(OP_CONST_W, first->value);
            selector.low = NEW_OPERATION(OP_SUB_W, 0, selector.low, constant);
        }
        work = head;
    }
    NEW_OPERATION(OP_TO_BX_CX, 0, selector.low, 0);
    selector.low = NEW_OPERATION(OP_REG_W, 0, REG_BX, 0);
    constant = NEW_CONSTANT_OPERATION(OP_CONST_W, last->value - first->value);
    NEW_OPERATION(OP_CMP_W, 0, selector.low, constant);
    BLOCK(work, jump) = JUMP_JA;
    SET_COUNT(work);
    BLOCK(work, target) = BLOCK(block, target);
    if (work != head)
        JOIN_BLOCK_CHAINS(head, work);
    work = NEW_BLOCK();
    BLOCK(work, kind) = BLOCK_SWITCH;
    BLOCK_EXTRA(work, data) = first;
    last->next = 0;
    SET_COUNT(work);
    BLOCK(work, flags) = BLOCKF_JUMP_TABLE;
    BLOCK(work, jump) = JUMP_JMP;
    BLOCK(work, target) = BLOCK(block, target);
    JOIN_BLOCK_CHAINS(head, work);
    table = NEW_BLOCK();
    BLOCK(table, kind) = SWITCH_JUMP_TABLE;
    BLOCK_EXTRA(table, data) = first;
    CASE_COUNT(table) = count;
    BLOCK(table, target) = BLOCK(block, target);
    ADD_SWITCH_TABLE(table);
    SWITCH_TABLE(work) = table;
    return head;
}

/* the low words of the values, the high words for a long, and the labels */
static void near pascal EMIT_SWITCH_VALUE_TABLE(unsigned table)
{
    struct SwitchCase far *item;
    unsigned long value;
    struct SwitchCase far *cases;
    register int i, count;

    cases = BLOCK_EXTRA(table, data);
    count = CASE_COUNT(table);
    if (OPTION_ALIGN)
        ALIGN_SEGMENT(2);
    DEFINE_NODE_LABEL_HOOK(table);
    for (i = 0, item = cases; i < count; i++, item = item->next) {
        value = item->value;
        EMIT_BYTE(value);
        EMIT_BYTE(value >> 8);
    }
    if (BLOCK(table, flags) & BLOCKF_LONG_SWITCH)
        for (i = 0, item = cases; i < count; i++, item = item->next) {
            value = item->value;
            EMIT_BYTE(value >> 16);
            EMIT_BYTE(value >> 24);
        }
    for (i = 0, item = cases; i < count; i++, item = item->next)
        EMIT_LABEL_WORD_HOOK(item->target);
}

/* a label for every value from the first case to the last one; values without a case get the default label */
static void near pascal EMIT_SWITCH_JUMP_TABLE(unsigned table)
{
    long value, done;
    struct SwitchCase far *item;
    int count;

    item = BLOCK_EXTRA(table, data);
    count = CASE_COUNT(table);
    if (OPTION_ALIGN)
        ALIGN_SEGMENT(2);
    DEFINE_NODE_LABEL_HOOK(table);
    done = 0;
    value = item->value;
    for (; done < count; item = item->next) {
        while (item->value > value) {
            value++;
            EMIT_LABEL_WORD_HOOK(BLOCK(table, target));
        }
        EMIT_LABEL_WORD_HOOK(item->target);
        value++;
        done++;
    }
}

/* the tables of the function, after its code */
void far pascal EMIT_SWITCH_TABLES(void)
{
    register unsigned table;

    for (table = SWITCH_TABLES; table; table = BLOCK(table, next))
        if (BLOCK(table, kind) == SWITCH_VALUE_TABLE)
            EMIT_SWITCH_VALUE_TABLE(table);
        else
            EMIT_SWITCH_JUMP_TABLE(table);
}
