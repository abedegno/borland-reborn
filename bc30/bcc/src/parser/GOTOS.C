/* in BCC: 26 at 0000 */
/* in the IDE: 153 at 0000 */
/* GOTOS.C: C++: whether a statement is a declaration, and what a goto, a case and the end of a block have to do with the
   variables that they leave or go past. In 2.0 this is a part of STMTCPP.C. */
#include "TREES.H"
#include "CPP.H"
#include "TOKEN.H"
#include "DIAG.H"
#include "MEMORY.H"
#include "CODE.H"
#include "STATEMNT.H"

int far pascal SCAN_TYPE_SPECIFIERS(void);
int far pascal SCAN_DECLARATOR(int w6);

/* whether the tokens from TOKEN on, which can begin a type, are a declaration, and not an expression as in int(a) */
int far pascal ARE_TOKENS_A_DECLARATION(void)
{
    int stream;
    int result = 1;

    if (TOKEN_FLAGS[TOKEN.kind] & (TF_TYPE | TF_STORAGE | TF_QUALIFIER))
        return result;
    result = 0;
    stream = NEW_TOKEN_STREAM(0);
    if (stream < 0)
        return result;
    START_RECORDING(stream);
    if (SCAN_TYPE_SPECIFIERS())
        result = SCAN_DECLARATOR(1);
    READ_TOKENS_AGAIN();
    return result;
}

/* a label has its place now: reports the gotos before it that go past a variable with a value, and forgets them */
void far pascal CHECK_GOTOS_TO_LABEL(SYMBOL label)
{
    struct ForwardGoto far *entry, far *previous, far *next;

    previous = 0;
    entry = FORWARD_GOTOS;
    do {
        next = entry->next;
        if (entry->label == label) {
            if (entry->initialized < FUNCTION_STATE.initialized) {
                MESSAGE_LINE = entry->line;
                REPORT_ERROR(MSG_GOTO_BYPASSES);
            }
            if (previous)
                previous->next = next;
            else
                FORWARD_GOTOS = next;
            HEAP_FREE(entry);
        } else
            previous = entry;
        entry = next;
    } while (entry);
}

/* a goto back to a label: what has been made since then is destroyed before it */
void far pascal DESTROY_BEFORE_GOTO(SYMBOL label)
{
    if (label->flags & SYMF_LABEL_BYPASSES) {
        REPORT_ERROR(MSG_GOTO_BYPASSES);
        return;
    }
    if (LABEL_DESTRUCTIONS(label) != FUNCTION_STATE.destructions)
        DESTROY_OBJECTS(FUNCTION_STATE.destructions, LABEL_DESTRUCTIONS(label), 0);
}

/* a goto to a label that has not been seen yet. What it has to destroy is known when the blocks around it end. */
void far pascal ADD_GOTO_FORWARD(SYMBOL label, int block)
{
    struct ForwardGoto far *entry;

    entry = HEAP_ALLOC(sizeof(struct ForwardGoto));
    entry->label = label;
    entry->destructions = FUNCTION_STATE.destructions;
    entry->block = block;
    entry->initialized = FUNCTION_STATE.initialized;
    entry->next = FORWARD_GOTOS;
    FORWARD_GOTOS = entry;
    entry->line = TOKEN.line;
    KEEP_BLOCK_APART(block);
}

/* case or default: in the switch there is nothing that was not there before it */
void far pascal START_CASE(void)
{
    if (STATEMENT_STATE.enclosing_switch->cases++ == 0 || REACHABLE)
        if (STATEMENT_STATE.enclosing_switch->initialized < FUNCTION_STATE.initialized)
            REPORT_ERROR(MSG_CASE_BYPASSES);
    if (STATEMENT_STATE.enclosing_switch->break_destructions != FUNCTION_STATE.destructions)
        FUNCTION_STATE.destructions = FORGET_DESTRUCTIONS(FUNCTION_STATE.destructions,
                                                          STATEMENT_STATE.enclosing_switch->break_destructions);
    FUNCTION_STATE.destructions = STATEMENT_STATE.enclosing_switch->break_destructions;
    STATEMENT_STATE.enclosing_switch->initialized = FUNCTION_STATE.initialized;
}

/* the end of a scope */
void far pascal DESTROY_DOWN_TO(struct Destruction far *last)
{
    if (REACHABLE)
        DESTROY_OBJECTS(FUNCTION_STATE.destructions, last, 0);
    FUNCTION_STATE.destructions = FORGET_DESTRUCTIONS(FUNCTION_STATE.destructions, last);
}
