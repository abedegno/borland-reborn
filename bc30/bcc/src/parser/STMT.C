/* in BCC: 25 at 0000 */
/* in the IDE: 152 at 0000 */
/* STMT.C: the statements of a function, in C and in C++; 2.0 had STMTC.C and STMTCPP.C for that. A statement is not kept as a
   tree: each one becomes blocks of code at once, which APPEND_BLOCK_CHAIN adds to the function. So "while (c) s" is: a jump to
   the test; label: s; label for continue: the test, and a jump back when it is true; label for break. FUNCTION_STATE.weight is
   the weight of new blocks: with -G it is three times as high in each loop.
   REACHABLE says whether the program can come to the place that is read now.
   In C++ an object with a destructor is an entry of the list FUNCTION_STATE.destructions. Whoever wants to destroy what a part of
   the program has made keeps the list from before it, and compares. */
#include "CODE.H"
#include "TOKEN.H"
#include "DIAG.H"
#include "INPUT.H"
#include "DECL.H"
#include "MEMORY.H"
#include "OPTIONS.H"
#include "EXPRPARS.H"
#include "CPPEXPR.H"
#include "CPPFILE.H"
#include "STATEMNT.H"

int far pascal PEEK_KIND(void);
void far pascal UNREAD_TOKEN(void);
void far pascal WRITE_STRING(int how);
void far pascal RESET_EXPR_POOL(void);
EXPR far pascal SIMPLIFY_IF_TYPED(EXPR node);

struct ForwardGoto far *FORWARD_GOTOS;
SYMBOL LABELS;
struct StatementState STATEMENT_STATE;
int REACHABLE;

static void near pascal PARSE_STATEMENT(int first_token_read);
static void near pascal PARSE_LOCAL_DECLARATION(int declaration_follows);
static void near pascal APPEND_JUMP(unsigned target, int file, int line, int end_file, int end_line);
static void near pascal APPEND_JUMP_TO(unsigned target);
static int near pascal CLASSIFY_CONDITION(EXPR condition);
static int near pascal BRANCH_IF_FALSE(EXPR condition, unsigned target, int file, int line, int end_file, int end_line);
static int near pascal BRANCH_IF_TRUE(EXPR condition, unsigned target, int file, int line, int end_file, int end_line);
static void near pascal ENTER_LOOP_WEIGHT(void);
static void near pascal LEAVE_LOOP_WEIGHT(void);

#define APPEND_BLOCK(block) APPEND_BLOCK_CHAIN(FUNCTION_STATE.blocks, block, FUNCTION_STATE.weight)

/* the inside of a block, after its {. The body of a function has its scope already. */
int far pascal PARSE_BLOCK_BODY(int whole_function)
{
    int outer_scope_block;
    int had_scope;
    int saved_has_scope;
    struct Destruction far *destructions;
    unsigned initialized;
    int declarations_allowed;

    destructions = FUNCTION_STATE.destructions;
    initialized = FUNCTION_STATE.initialized;
    NEXT_TOKEN();
    outer_scope_block = FUNCTION_STATE.scope_block;
    had_scope = whole_function;
    if (whole_function) {
        SYMBOL parameter;

        RTL_MEMSET(&STATEMENT_STATE, 0, sizeof STATEMENT_STATE);
        REACHABLE = 1;
        FUNCTION_STATE.initialized = 0;
        FORWARD_GOTOS = 0;
        LABELS = 0;
        for (parameter = FUNCTION_SCOPE->names.symbols; parameter; parameter = NEXT_IN_SCOPE(parameter)) {
            if (parameter->storage != SC_PARAM)
                continue;
            if (parameter->type->kind == TK_STRUCT && (AS_STRUCT(parameter->type)->flags & STF_DESTRUCTOR))
                FUNCTION_STATE.destructions = ADD_DESTRUCTION(parameter, parameter->type, 0, FUNCTION_STATE.destructions);
        }
    }
    saved_has_scope = STATEMENT_STATE.has_scope;
    STATEMENT_STATE.has_scope = whole_function;
    declarations_allowed = 1;
    while (TOKEN.kind != TOK_RBRACE && TOKEN.kind != TOK_EOF) {
        if (TOKEN_IS_TYPE_START(TOKEN.kind)) {
            if (!CPLUSPLUS || ARE_TOKENS_A_DECLARATION()) {
                if (!declarations_allowed)
                    REPORT_ERROR(MSG_DECLARATION_NOT_ALLOWED);
                PARSE_LOCAL_DECLARATION(1);
                if (TOKEN.kind == TOK_SEMICOLON)
                    NEXT_TOKEN();
                continue;
            }
        } else if (TOKEN.kind == TOK_TEMPLATE) {
            REPORT_AND_SKIP(MSG_TEMPLATE_NOT_AT_FILE);
            continue;
        }
        PARSE_STATEMENT(1);
        RESET_EXPR_POOL();
        declarations_allowed = CPLUSPLUS;
        NEXT_TOKEN();
    }
    MESSAGE_LINE = TOKEN.line;
    SET_MESSAGE_COLUMN();
    if (FORWARD_GOTOS) {
        struct ForwardGoto far *entry;

        /* these leave the block: they destroy what has been made in it */
        for (entry = FORWARD_GOTOS; entry; entry = entry->next) {
            if (entry->initialized < initialized)
                continue;
            entry->initialized = initialized;
            if (entry->destructions != destructions) {
                EXPR calls = DESTROY_OBJECTS(entry->destructions, destructions, 1);

                entry->block = INSERT_BLOCK_BEFORE(entry->block, NEW_EXPRESSION_BLOCK(calls, 0, 0, 0, 0));
            }
            entry->destructions = destructions;
        }
    }
    if (LABELS) {
        SYMBOL label;

        /* a goto to a label in the block comes from outside from now on */
        label = LABELS;
        do {
            unsigned at_label = LABEL_INITIALIZED(label);

            if (at_label >= initialized) {
                LABEL_DESTRUCTIONS(label) = destructions;
                LABEL_INITIALIZED(label) = initialized;
                if (at_label > initialized)
                    label->flags |= SYMF_LABEL_BYPASSES;
            }
            label = NEXT_LABEL(label);
        } while (label);
    }
    if (destructions != FUNCTION_STATE.destructions)
        DESTROY_DOWN_TO(destructions);
    FUNCTION_STATE.initialized = initialized;
    if (STATEMENT_STATE.has_scope) {
        if (!had_scope)
            LEAVE_SCOPE();
        if (!whole_function)
            APPEND_BLOCK(NEW_SCOPE_EXIT_BLOCK(FUNCTION_STATE.scope_block));
        FUNCTION_STATE.scope_block = outer_scope_block;
    }
    STATEMENT_STATE.has_scope = saved_has_scope;
    if (TOKEN.kind != TOK_RBRACE)
        REPORT_ERROR(MSG_BLOCK_NEEDS_BRACE);
    return REACHABLE;
}

/* a statement where the program cannot come gets a warning */
#define CHECK_REACHABLE() (!REACHABLE ? REPORT_WARNING(MSG_UNREACHABLE_CODE) : (void) 0)

#define EXPECT_LEFT_PARENTHESIS() \
    if (NEXT_TOKEN() != TOK_LPAREN) { \
        REPORT_TEXT_AND_SKIP(MSG_NEEDS_LEFT_PARENTHESIS, text); \
        return; \
    }
#define EXPECT_TOKEN(expected, message) \
    if (TOKEN.kind != expected) { \
        REPORT_TEXT_AND_SKIP(message, text); \
        return; \
    }

/* the objects that an expression has made go with it */
#define DESTROY_ITS_TEMPORARIES(node) \
    if (destructions != FUNCTION_STATE.destructions) \
        node = DESTROY_TEMPORARIES(node, destructions)
#define SIMPLIFY_CONDITION(node) \
    node = SIMPLIFY_EXPRESSION(node); \
    MARK_USES(node); \
    node = SIMPLIFY_HOOK(node)

/* a statement that is a part of another one. In C++ it can be a declaration, and its objects end with it. */
#define PARSE_INNER_STATEMENT() \
    destructions = FUNCTION_STATE.destructions; \
    PARSE_STATEMENT(0); \
    if (destructions != FUNCTION_STATE.destructions) \
        DESTROY_DOWN_TO(destructions)

/* a for after if () or else gets a scope for its variables */
#define OPEN_SCOPE_FOR_LOOP() \
    saved_has_scope = STATEMENT_STATE.has_scope; \
    STATEMENT_STATE.has_scope = 0; \
    block = FUNCTION_STATE.scope_block; \
    PARSE_LOCAL_DECLARATION(0); \
    opened++
#define CLOSE_SCOPE_OF_LOOP() \
    if (opened) { \
        LEAVE_SCOPE(); \
        APPEND_BLOCK(NEW_SCOPE_EXIT_BLOCK(FUNCTION_STATE.scope_block)); \
        FUNCTION_STATE.scope_block = block; \
        STATEMENT_STATE.has_scope = saved_has_scope; \
    }

/* no label, case or default in the body of a loop: it is entered only at its beginning */
#define NO_LABEL_INSIDE() \
    (saved.cases == STATEMENT_STATE.cases && STATEMENT_STATE.labelled == 0 && \
     saved.default_label == STATEMENT_STATE.default_label)

/* one statement. At the end TOKEN is its last token: a ; or a } */
static void near pascal PARSE_STATEMENT(int first_token_read)
{
    unsigned label;
    unsigned second_label;
    unsigned block;
    unsigned step_block;
    EXPR node;
    NAME name;
    struct SwitchCase far *entry, far *previous;
    char near *text;
    struct Destruction far *destructions;
    int file, line;
    int condition;
    int saved_has_scope;
    int opened;
    struct EnclosingStatement this;
    struct StatementState saved;

    if (first_token_read)
        goto start;
    /* a label, a case and default stand before a statement, so they go round once more */
    for (;;) {
        NEXT_TOKEN();
start:
        CHECK_CTRL_BREAK();
        MESSAGE_LINE = TOKEN.line;
        SET_MESSAGE_COLUMN();
        file = TOKEN.file;
        line = TOKEN.line;
        saved = STATEMENT_STATE;
        if (CPLUSPLUS) {
            while (TOKEN_IS_TYPE_START(TOKEN.kind) && ARE_TOKENS_A_DECLARATION()) {
                if (!first_token_read) {
                    REPORT_ERROR(MSG_DECLARATION_NOT_ALLOWED);
                    PARSE_LOCAL_DECLARATION(1);
                    if (TOKEN.kind == TOK_SEMICOLON)
                        NEXT_TOKEN();
                    return;
                }
                PARSE_LOCAL_DECLARATION(1);
                if (TOKEN.kind == TOK_RBRACE)
                    return;
                if (TOKEN.kind == TOK_SEMICOLON)
                    NEXT_TOKEN();
            }
            if (TOKEN.kind == TOK_TEMPLATE) {
                REPORT_AND_SKIP(MSG_TEMPLATE_NOT_AT_FILE);
                return;
            }
        }
        switch (TOKEN.kind) {
        case TOK_CASE: {
            long value, other;
            int kind;

            if (STATEMENT_STATE.enclosing_switch == 0) {
                REPORT_ERROR(MSG_CASE_OUTSIDE_SWITCH);
                REACHABLE = 1;
                if (NEXT_TOKEN() == TOK_COLON)
                    NEXT_TOKEN();
                continue;
            }
            if (CPLUSPLUS)
                START_CASE();
            REACHABLE = 1;
            NEXT_TOKEN();
            if (!PARSE_CONSTANT_EXPR(CONST_CASE, &value))
                return;
            if (TOKEN.kind != TOK_COLON) {
                REPORT_ERROR(MSG_CASE_NEEDS_COLON);
                continue;
            }
            kind = STATEMENT_STATE.enclosing_switch->selector_kind;
            value = TRUNCATE_CONSTANT(value, kind);
            previous = 0;
            for (entry = STATEMENT_STATE.cases; entry; entry = entry->next) {
                if (entry->value == value) {
                    REPORT_ERROR(MSG_DUPLICATE_CASE);
                    NEXT_TOKEN();
                    break;
                }
                other = TRUNCATE_CONSTANT(entry->value, kind);
                if (KIND_FLAGS[kind] & KF_UNSIGNED) {
                    if ((unsigned long) other > (unsigned long) value) {
                        entry = 0;
                        break;
                    }
                } else if (other > value) {
                    entry = 0;
                    break;
                }
                previous = entry;
            }
            label = NEW_LABEL();
            entry = HEAP_ALLOC(sizeof(struct SwitchCase));
            if (previous == 0) {
                entry->next = STATEMENT_STATE.cases;
                STATEMENT_STATE.cases = entry;
            } else {
                entry->next = previous->next;
                previous->next = entry;
            }
            entry->target = label;
            entry->value = value;
            APPEND_BLOCK(label);
            continue;
        }
        case TOK_DEFAULT:
            if (NEXT_TOKEN() != TOK_COLON) {
                REPORT_ERROR(MSG_INCORRECT_DEFAULT);
                REACHABLE = 1;
                continue;
            }
            if (STATEMENT_STATE.enclosing_switch == 0)
                REPORT_ERROR(MSG_DEFAULT_OUTSIDE_SWITCH);
            else if (STATEMENT_STATE.default_label)
                REPORT_ERROR(MSG_TWO_DEFAULTS);
            else {
                STATEMENT_STATE.default_label = NEW_LABEL();
                APPEND_BLOCK(STATEMENT_STATE.default_label);
                if (CPLUSPLUS)
                    START_CASE();
            }
            REACHABLE = 1;
            continue;
        case TOK_RBRACE:
        case TOK_EOF:
            REPORT_ERROR(MSG_STATEMENT_NEEDS_SEMICOLON);
            return;
        case TOK_ASM:
            CHECK_REACHABLE();
            PARSE_ASM();
            return;
        case TOK_SEMICOLON:
            return;
        case TOK_ELSE:
            REPORT_ERROR(MSG_ELSE_WITHOUT_IF);
            continue;
        case TOK_IF:
            CHECK_REACHABLE();
            text = "If";
            EXPECT_LEFT_PARENTHESIS();
            NEXT_TOKEN();
            label = NEW_LABEL();
            destructions = FUNCTION_STATE.destructions;
            node = PARSE_EXPRESSION(EXPR_ANY);
            if (!node)
                return;
            node = COMPLETE_HOOK(node);
            node = MAKE_CONDITION(node);
            DESTROY_ITS_TEMPORARIES(node);
            SIMPLIFY_CONDITION(node);
            condition = BRANCH_IF_FALSE(node, label, file, line, TOKEN.file, TOKEN.line);
            if (condition != 0)
                REPORT_WARNING(MSG_CONDITION_IS_ALWAYS, condition > 0 ? (char far *) "true" : (char far *) "false");
            REACHABLE = condition >= 0;
            EXPECT_TOKEN(TOK_RPAREN, MSG_NEEDS_RIGHT_PARENTHESIS);
            opened = 0;
            if (CPLUSPLUS && PEEK_KIND() == TOK_FOR) {
                OPEN_SCOPE_FOR_LOOP();
            }
            PARSE_INNER_STATEMENT();
            CLOSE_SCOPE_OF_LOOP();
            RESET_EXPR_POOL();
            file = TOKEN.file;
            line = TOKEN.line;
            if (NEXT_TOKEN() != TOK_ELSE) {
                UNREAD_TOKEN();
                if (condition <= 0)
                    REACHABLE = 1;
                APPEND_BLOCK(label);
            } else {
                int reachable;

                reachable = REACHABLE;
                if (condition > 0)
                    REACHABLE = 0;
                else
                    REACHABLE = 1;
                second_label = NEW_LABEL();
                APPEND_JUMP(second_label, file, line, 0, 0);
                APPEND_BLOCK(label);
                opened = 0;
                if (TOKEN.kind == TOK_FOR && CPLUSPLUS) {
                    OPEN_SCOPE_FOR_LOOP();
                }
                PARSE_INNER_STATEMENT();
                CLOSE_SCOPE_OF_LOOP();
                RESET_EXPR_POOL();
                APPEND_BLOCK(second_label);
                if (condition > 0)
                    REACHABLE = reachable;
                else
                    REACHABLE |= reachable;
            }
            return;
        /* for (first; test; step) body: first, a jump to the test when there is something to test, second_label: the body, the
           label for continue: the step, the test with a jump back to second_label, the label for break */
        case TOK_FOR:
            CHECK_REACHABLE();
            text = "For";
            this.outer = STATEMENT_STATE.enclosing;
            this.break_label = NEW_LABEL();
            this.continue_label = NEW_LABEL();
            this.kind = TOK_FOR;
            this.broken = 0;
            second_label = NEW_LABEL();
            EXPECT_LEFT_PARENTHESIS();
            file = 0;
            node = 0;
            if (NEXT_TOKEN() != TOK_SEMICOLON) {
                if (CPLUSPLUS && TOKEN_IS_TYPE_START(TOKEN.kind) && ARE_TOKENS_A_DECLARATION()) {
                    PARSE_LOCAL_DECLARATION(1);
                    if (TOKEN.kind == TOK_SEMICOLON)
                        NEXT_TOKEN();
                    goto test;
                }
                node = PARSE_EXPRESSION(EXPR_ANY);
                if (!node)
                    return;
                CHECK_UNUSED_VALUE(node);
                node = SIMPLIFY_IF_TYPED(node);
                label = NEW_EXPRESSION_BLOCK(node, file, line, TOKEN.file, TOKEN.line);
                APPEND_BLOCK(label);
                file = TOKEN.file;
                line = TOKEN.line;
                EXPECT_TOKEN(TOK_SEMICOLON, MSG_NEEDS_SEMICOLON);
            }
            NEXT_TOKEN();
    test:
            ENTER_LOOP_WEIGHT();
            condition = 1;
            block = 0;
            if (TOKEN.kind != TOK_SEMICOLON) {
                int test_file, test_line, end_file, end_line;

                test_file = TOKEN.file;
                test_line = TOKEN.line;
                if (line == test_line && file == test_file)
                    test_file = 0;
                destructions = FUNCTION_STATE.destructions;
                node = PARSE_EXPRESSION(EXPR_ANY);
                if (!node)
                    return;
                EXPECT_TOKEN(TOK_SEMICOLON, MSG_NEEDS_SEMICOLON);
                end_file = 0;
                if (test_file) {
                    end_file = TOKEN.file;
                    end_line = TOKEN.line;
                }
                node = COMPLETE_HOOK(node);
                DESTROY_ITS_TEMPORARIES(node);
                SIMPLIFY_CONDITION(node);
                condition = CLASSIFY_CONDITION(node);
                if (condition == 0)
                    block = NEW_BRANCH_BLOCK(1, node, second_label, test_file, test_line, end_file, end_line);
            }
            step_block = 0;
            if (NEXT_TOKEN() != TOK_RPAREN) {
                EXPR step;
                int saved_warning;

                if (line != TOKEN.line || file != TOKEN.file) {
                    file = TOKEN.file;
                    line = TOKEN.line;
                } else
                    file = 0;
                destructions = FUNCTION_STATE.destructions;
                step = PARSE_EXPRESSION(EXPR_ANY);
                if (!step)
                    return;
                EXPECT_TOKEN(TOK_RPAREN, MSG_NEEDS_RIGHT_PARENTHESIS);
                step = CONVERT_EXPR_TO_TYPE(step, BASIC_TYPES[TK_VOID]);
                DESTROY_ITS_TEMPORARIES(step);
                step = SIMPLIFY_EXPRESSION(step);
                if (step->op == EOP_CAST) {
                    int op = step->left.expr->op;

                    if (op == EOP_POSTINC || op == EOP_POSTDEC)
                        step = step->left.expr;
                }
                /* the body, which comes first, has not been read yet */
                saved_warning = WARNING_ENABLED[MSG_USED_UNDEFINED - FIRST_WARNING];
                WARNING_ENABLED[MSG_USED_UNDEFINED - FIRST_WARNING] = 0;
                CHECK_UNUSED_VALUE(step);
                WARNING_ENABLED[MSG_USED_UNDEFINED - FIRST_WARNING] = saved_warning;
                step = SIMPLIFY_HOOK(step);
                step_block = NEW_EXPRESSION_BLOCK(step, file, line, TOKEN.file, TOKEN.line);
            }
            STATEMENT_STATE.enclosing = &this;
            this.break_destructions = FUNCTION_STATE.destructions;
            this.continue_destructions = FUNCTION_STATE.destructions;
            if (condition < 0)
                REACHABLE = 0;
            else {
                if (condition == 0) {
                    label = NEW_LABEL();
                    APPEND_JUMP_TO(label);
                }
                APPEND_BLOCK(second_label);
            }
            STATEMENT_STATE.labelled = 0;
            PARSE_INNER_STATEMENT();
            RESET_EXPR_POOL();
            if (condition >= 0 && NO_LABEL_INSIDE())
                MARK_BLOCK_1(second_label);
            STATEMENT_STATE.labelled |= saved.labelled;
            APPEND_BLOCK(this.continue_label);
            if (step_block)
                APPEND_BLOCK(step_block);
            if (condition == 0) {
                APPEND_BLOCK(label);
                APPEND_BLOCK(block);
                this.broken = 1;
            } else if (condition > 0)
                APPEND_JUMP_TO(second_label);
            else
                this.broken = 1;
            LEAVE_LOOP_WEIGHT();
            REACHABLE = this.broken;
            STATEMENT_STATE.enclosing = this.outer;
            APPEND_BLOCK(this.break_label);
            return;
        case TOK_DO:
            CHECK_REACHABLE();
            text = "Do-while";
            this.kind = TOK_DO;
            this.continue_label = NEW_LABEL();
            this.break_label = NEW_LABEL();
            this.broken = 0;
            this.outer = STATEMENT_STATE.enclosing;
            STATEMENT_STATE.enclosing = &this;
            this.break_destructions = FUNCTION_STATE.destructions;
            this.continue_destructions = FUNCTION_STATE.destructions;
            label = NEW_LABEL();
            APPEND_BLOCK(label);
            ENTER_LOOP_WEIGHT();
            REACHABLE = 1;
            STATEMENT_STATE.labelled = 0;
            PARSE_STATEMENT(0);
            RESET_EXPR_POOL();
            if (NO_LABEL_INSIDE())
                MARK_BLOCK_1(label);
            STATEMENT_STATE.labelled |= saved.labelled;
            if (NEXT_TOKEN() != TOK_WHILE) {
                REPORT_AND_SKIP(MSG_DO_NEEDS_WHILE);
                return;
            }
            file = TOKEN.file;
            line = TOKEN.line;
            EXPECT_LEFT_PARENTHESIS();
            NEXT_TOKEN();
            STATEMENT_STATE.enclosing = this.outer;
            APPEND_BLOCK(this.continue_label);
            destructions = FUNCTION_STATE.destructions;
            node = PARSE_EXPRESSION(EXPR_ANY);
            if (!node)
                return;
            node = COMPLETE_HOOK(node);
            node = MAKE_CONDITION(node);
            DESTROY_ITS_TEMPORARIES(node);
            SIMPLIFY_CONDITION(node);
            if (BRANCH_IF_TRUE(node, label, file, line, TOKEN.file, TOKEN.line) <= 0)
                this.broken = 1;
            LEAVE_LOOP_WEIGHT();
            REACHABLE = this.broken;
            APPEND_BLOCK(this.break_label);
            EXPECT_TOKEN(TOK_RPAREN, MSG_NEEDS_RIGHT_PARENTHESIS);
            if (NEXT_TOKEN() == TOK_SEMICOLON)
                return;
            REPORT_TEXT_AND_SKIP(MSG_NEEDS_SEMICOLON, text);
            return;
        case TOK_WHILE:
            CHECK_REACHABLE();
            text = "While";
            EXPECT_LEFT_PARENTHESIS();
            NEXT_TOKEN();
            this.kind = TOK_WHILE;
            this.continue_label = NEW_LABEL();
            this.break_label = NEW_LABEL();
            this.broken = 0;
            this.outer = STATEMENT_STATE.enclosing;
            STATEMENT_STATE.enclosing = &this;
            this.break_destructions = FUNCTION_STATE.destructions;
            this.continue_destructions = FUNCTION_STATE.destructions;
            REACHABLE = 1;
            destructions = FUNCTION_STATE.destructions;
            node = PARSE_EXPRESSION(EXPR_ANY);
            if (!node)
                return;
            EXPECT_TOKEN(TOK_RPAREN, MSG_NEEDS_RIGHT_PARENTHESIS);
            ENTER_LOOP_WEIGHT();
            node = COMPLETE_HOOK(node);
            DESTROY_ITS_TEMPORARIES(node);
            SIMPLIFY_CONDITION(node);
            condition = CLASSIFY_CONDITION(node);
            if (condition <= 0)
                APPEND_JUMP_TO(this.continue_label);
            if (condition >= 0) {
                label = NEW_LABEL();
                APPEND_BLOCK(label);
            }
            block = 0;
            if (condition == 0)
                block = NEW_BRANCH_BLOCK(1, node, label, file, line, TOKEN.file, TOKEN.line);
            else if (condition < 0) {
                REACHABLE = 0;
                this.broken = 1;
            }
            STATEMENT_STATE.labelled = 0;
            PARSE_INNER_STATEMENT();
            RESET_EXPR_POOL();
            if (NO_LABEL_INSIDE())
                MARK_BLOCK_1(this.continue_label);
            STATEMENT_STATE.labelled |= saved.labelled;
            LEAVE_LOOP_WEIGHT();
            STATEMENT_STATE.enclosing = this.outer;
            APPEND_BLOCK(this.continue_label);
            if (condition == 0) {
                APPEND_BLOCK(block);
                this.broken = 1;
            } else if (condition > 0)
                APPEND_JUMP_TO(label);
            REACHABLE = this.broken;
            APPEND_BLOCK(this.break_label);
            return;
        /* the cases are found while the body is read, and the block of the switch gets them after it. A switch without a default
           gets one at its end. */
        case TOK_SWITCH:
            CHECK_REACHABLE();
            text = "Switch";
            EXPECT_LEFT_PARENTHESIS();
            NEXT_TOKEN();
            destructions = FUNCTION_STATE.destructions;
            node = PARSE_EXPRESSION(EXPR_ANY);
            if (!node)
                return;
            if (!(KIND_FLAGS[node->kind] & KF_INTEGER)) {
                if (node->kind == TK_STRUCT && CPLUSPLUS) {
                    SYMBOL function;

                    function = FIND_USER_CONVERSION(0, 1, node->type, node->flags, 0, 1);
                    if (CONVERSION_FAILED)
                        node = MAKE_ERROR_NODE();
                    else if (function)
                        node = CALL_CONVERSION(node, function);
                    else
                        node = REPORT_EXPR_ERROR(MSG_SELECTOR_NOT_INTEGRAL);
                } else
                    node = REPORT_EXPR_ERROR(MSG_SELECTOR_NOT_INTEGRAL);
            }
            if (node->kind <= TK_SHORT || node->kind == TK_ENUM)
                node = CONVERT_FOR_ASSIGNMENT(node, BASIC_TYPES[TK_INT], 0);
            DESTROY_ITS_TEMPORARIES(node);
            SIMPLIFY_CONDITION(node);
            STATEMENT_STATE.default_label = 0;
            STATEMENT_STATE.cases = 0;
            this.selector_kind = node->kind;
            label = NEW_SWITCH_BLOCK(node, file, line, TOKEN.file, TOKEN.line);
            APPEND_BLOCK(label);
            EXPECT_TOKEN(TOK_RPAREN, MSG_NEEDS_RIGHT_PARENTHESIS);
            this.kind = TOK_SWITCH;
            this.broken = 0;
            this.break_label = NEW_LABEL();
            this.continue_label = STATEMENT_STATE.enclosing ? STATEMENT_STATE.enclosing->continue_label : 0;
            this.outer = STATEMENT_STATE.enclosing;
            this.outer_switch = STATEMENT_STATE.enclosing_switch;
            this.break_destructions = FUNCTION_STATE.destructions;
            this.continue_destructions = STATEMENT_STATE.enclosing ? STATEMENT_STATE.enclosing->continue_destructions : 0;
            this.cases = 0;
            this.initialized = FUNCTION_STATE.initialized;
            STATEMENT_STATE.enclosing = STATEMENT_STATE.enclosing_switch = &this;
            REACHABLE = 0;
            PARSE_STATEMENT(0);
            RESET_EXPR_POOL();
            if (STATEMENT_STATE.default_label == 0) {
                STATEMENT_STATE.default_label = NEW_LABEL();
                APPEND_BLOCK(STATEMENT_STATE.default_label);
                REACHABLE = 1;
            } else if (this.broken)
                REACHABLE = 1;
            SET_SWITCH_CASES(label, STATEMENT_STATE.default_label, STATEMENT_STATE.cases);
            APPEND_BLOCK(this.break_label);
            saved.labelled = STATEMENT_STATE.labelled;
            saved.has_scope = STATEMENT_STATE.has_scope;
            STATEMENT_STATE = saved;
            return;
        case TOK_BREAK:
            CHECK_REACHABLE();
            if (NEXT_TOKEN() != TOK_SEMICOLON) {
                REPORT_TEXT_AND_SKIP(MSG_NEEDS_SEMICOLON, "Break");
                return;
            }
            if (STATEMENT_STATE.enclosing == 0 || STATEMENT_STATE.enclosing->break_label == 0)
                REPORT_ERROR(MSG_MISPLACED_BREAK);
            else {
                if (STATEMENT_STATE.enclosing->break_destructions != FUNCTION_STATE.destructions)
                    DESTROY_OBJECTS(FUNCTION_STATE.destructions, STATEMENT_STATE.enclosing->break_destructions, 0);
                APPEND_JUMP(STATEMENT_STATE.enclosing->break_label, file, line, TOKEN.file, TOKEN.line);
                STATEMENT_STATE.enclosing->broken = 1;
            }
            REACHABLE = 0;
            return;
        case TOK_CONTINUE:
            CHECK_REACHABLE();
            if (NEXT_TOKEN() != TOK_SEMICOLON) {
                REPORT_TEXT_AND_SKIP(MSG_NEEDS_SEMICOLON, "Continue");
                return;
            }
            if (STATEMENT_STATE.enclosing == 0 || STATEMENT_STATE.enclosing->continue_label == 0)
                REPORT_ERROR(MSG_MISPLACED_CONTINUE);
            else {
                if (STATEMENT_STATE.enclosing->continue_destructions != FUNCTION_STATE.destructions)
                    DESTROY_OBJECTS(FUNCTION_STATE.destructions, STATEMENT_STATE.enclosing->continue_destructions, 0);
                APPEND_JUMP(STATEMENT_STATE.enclosing->continue_label, file, line, TOKEN.file, TOKEN.line);
            }
            REACHABLE = 0;
            return;
        case TOK_RETURN:
            CHECK_REACHABLE();
            PARSE_RETURN(0);
            REACHABLE = 0;
            return;
        case TOK_LBRACE:
            PARSE_BLOCK_BODY(0);
            return;
        case TOK_GOTO: {
            SYMBOL symbol;

            CHECK_REACHABLE();
            if (NEXT_TOKEN() != TOK_IDENT) {
                REPORT_AND_SKIP(MSG_GOTO_NEEDS_LABEL);
                return;
            }
            symbol = FIND_IN_SCOPE(TOKEN.value.name, SPACE_LABEL, FUNCTION_SCOPE);
            if (symbol == 0) {
                symbol = DECLARE_SYMBOL(TOKEN.value.name, FUNCTION_SCOPE, SPACE_LABEL, SC_LABEL, 0, 0, 0);
                symbol->value = NEW_LABEL();
                NEXT_LABEL(symbol) = LABELS;
                LABELS = symbol;
            }
            symbol->flags |= SYMF_USED;
            label = NEW_JUMP_BLOCK(symbol->value, file, line, TOKEN.file, TOKEN.line);
            if (CPLUSPLUS)
                if (symbol->flags & SYMF_LABEL_DEFINED)
                    DESTROY_BEFORE_GOTO(symbol);
                else
                    ADD_GOTO_FORWARD(symbol, label);
            APPEND_BLOCK(label);
            if (NEXT_TOKEN() != TOK_SEMICOLON) {
                REPORT_TEXT_AND_SKIP(MSG_NEEDS_SEMICOLON, "Goto");
                return;
            }
            REACHABLE = 0;
            return;
        }
        case TOK_IDENT:
            name = TOKEN.value.name;
            if (NEXT_TOKEN() == TOK_COLON) {
                SYMBOL symbol;

                STATEMENT_STATE.labelled = 1;
                REACHABLE = 1;
                symbol = FIND_IN_SCOPE(name, SPACE_LABEL, FUNCTION_SCOPE);
                if (symbol == 0) {
                    symbol = DECLARE_SYMBOL(name, FUNCTION_SCOPE, SPACE_LABEL, SC_LABEL, 0, 0, SYMF_LABEL_DEFINED);
                    symbol->value = NEW_LABEL();
                    NEXT_LABEL(symbol) = LABELS;
                    LABELS = symbol;
                } else {
                    if (symbol->flags & SYMF_LABEL_DEFINED) {
                        REPORT_SYMBOL_ERROR(MSG_MULTIPLE_DECLARATION, symbol);
                        continue;
                    }
                    if (FORWARD_GOTOS)
                        CHECK_GOTOS_TO_LABEL(symbol);
                }
                LABEL_DESTRUCTIONS(symbol) = FUNCTION_STATE.destructions;
                LABEL_INITIALIZED(symbol) = FUNCTION_STATE.initialized;
                symbol->flags |= SYMF_LABEL_DEFINED;
                APPEND_BLOCK(symbol->value);
                /* a label at the end of a block needs no statement */
                if (PEEK_KIND() != TOK_RBRACE)
                    continue;
                if (LANGUAGE != LANG_ANSI)
                    return;
                continue;
            }
            UNREAD_TOKEN();
            TOKEN.kind = TOK_IDENT;
            TOKEN.value.name = name;
        default:
            CHECK_REACHABLE();
            destructions = FUNCTION_STATE.destructions;
            node = PARSE_EXPRESSION(EXPR_ANY);
            if (!node)
                return;
            CHECK_UNUSED_VALUE(node);
            node = SIMPLIFY_IF_TYPED(node);
            label = NEW_EXPRESSION_BLOCK(node, file, line, TOKEN.file, TOKEN.line);
            APPEND_BLOCK(label);
            if (destructions != FUNCTION_STATE.destructions)
                DESTROY_DOWN_TO(destructions);
            REACHABLE = 1;
            if (TOKEN.kind == TOK_SEMICOLON)
                return;
            REPORT_AND_SKIP(MSG_STATEMENT_NEEDS_SEMICOLON);
            return;
        }
    }
}

/* a declaration in a block: the first one opens a scope for it. With 0 only the scope is opened. */
static void near pascal PARSE_LOCAL_DECLARATION(int declaration_follows)
{
    if (!STATEMENT_STATE.has_scope) {
        ENTER_SCOPE(SCOPE_FUNCTION, CURRENT_SCOPE);
        STATEMENT_STATE.has_scope = 1;
        FUNCTION_STATE.scope_block = NEW_SCOPE_ENTER_BLOCK(CURRENT_SCOPE, FUNCTION_STATE.scope_block);
        APPEND_BLOCK(FUNCTION_STATE.scope_block);
    }
    if (declaration_follows) {
        if (TOKEN.kind == TOK_EXTERN && PEEK_KIND() == TOK_STRING) {
            REPORT_ERROR(MSG_LINKAGE_NOT_ALLOWED);
            NEXT_TOKEN();
            WRITE_STRING(0);
            NEXT_TOKEN();
            UNREAD_TOKEN();
            TOKEN.kind = TOK_EXTERN;
        }
        PARSE_BLOCK_DECLARATION();
    }
}

static void near pascal APPEND_JUMP(unsigned target, int file, int line, int end_file, int end_line)
{
    APPEND_BLOCK(NEW_JUMP_BLOCK(target, file, line, end_file, end_line));
}

/* a jump that is not in the source */
static void near pascal APPEND_JUMP_TO(unsigned target)
{
    APPEND_BLOCK(NEW_JUMP_BLOCK(target, 0, 0, 0, 0));
}

/* 1 always true, -1 always false, 0 not known */
static int near pascal CLASSIFY_CONDITION(EXPR condition)
{
    if (condition->kind == TK_STRUCT) {
        REPORT_ERROR(MSG_STRUCT_MISUSED);
        return 0;
    }
    switch (condition->op) {
    case EOP_CONST:
        if (condition->left.number == 0)
            return -1;
        return 1;
    case EOP_ADDR:
        return 1;
    case EOP_ASSIGN:
        REPORT_WARNING(MSG_POSSIBLY_ASSIGNMENT);
    }
    return 0;
}

/* a jump to TARGET when the condition is false; nothing when it is always true. What CLASSIFY_CONDITION says. */
static int near pascal BRANCH_IF_FALSE(EXPR condition, unsigned target, int file, int line, int end_file, int end_line)
{
    unsigned block;
    int always;

    always = CLASSIFY_CONDITION(condition);
    if (always < 0)
        APPEND_JUMP(target, file, line, end_file, end_line);
    else if (always == 0) {
        block = NEW_BRANCH_BLOCK(0, condition, target, file, line, end_file, end_line);
        APPEND_BLOCK(block);
    }
    return always;
}

/* the same when it is true */
static int near pascal BRANCH_IF_TRUE(EXPR condition, unsigned target, int file, int line, int end_file, int end_line)
{
    unsigned block;
    int always;

    always = CLASSIFY_CONDITION(condition);
    if (always > 0)
        APPEND_JUMP(target, file, line, end_file, end_line);
    else if (always == 0) {
        block = NEW_BRANCH_BLOCK(1, condition, target, file, line, end_file, end_line);
        APPEND_BLOCK(block);
    }
    return always;
}

static void near pascal ENTER_LOOP_WEIGHT(void)
{
    if (OPTIMIZE_SPEED && FUNCTION_STATE.weight <= 0x1FFF)
        FUNCTION_STATE.weight *= 3;
}

static void near pascal LEAVE_LOOP_WEIGHT(void)
{
    if (FUNCTION_STATE.weight > 1)
        FUNCTION_STATE.weight /= 3;
}

/* return value; in a function whose result goes to memory: the value is copied to where the hidden parameter points, and the
   function returns that pointer */
static EXPR near pascal COPY_STRUCT_RETURN(EXPR value)
{
    EXPR result;

    if (value == 0 || value->op == EOP_ERROR)
        return value;
    result = MAKE_NAME_NODE(EOP_AUTO, FUNCTION_STATE.result_pointer);
    result = MAKE_NODE(EOP_DEREF, FUNCTION_STATE.result, result, 0);
    value = MAKE_NODE(EOP_ASSIGN, FUNCTION_STATE.result, result, value);
    result = MAKE_NAME_NODE(EOP_AUTO, FUNCTION_STATE.result_pointer);
    value = MAKE_NODE(EOP_COMMA, result->type, value, result);
    return value;
}

/* the return statement. In a function that is expanded inline its value is an expression, and there are no blocks. */
EXPR far pascal PARSE_RETURN(int as_expression)
{
    EXPR value;
    int file, line;

    file = TOKEN.file;
    line = TOKEN.line;
    if (NEXT_TOKEN() != TOK_SEMICOLON) {
        int constructed;

        constructed = 0;
        value = PARSE_EXPRESSION_FOR(EXPR_ANY, FUNCTION_STATE.result);
        if (!value)
            return value;
        if (FUNCTION_STATE.result->kind == TK_VOID) {
            if (CPLUSPLUS)
                REPORT_ERROR(MSG_CANNOT_RETURN_VALUE, (char far *) SPELL_SYMBOL(FUNCTION_STATE.symbol));
            else
                REPORT_WARNING(MSG_VOID_RETURNS_VALUE);
        } else {
            if (CPLUSPLUS)
                value = CONVERT_FOR_INITIALIZATION(2, value, (EXPR) FUNCTION_STATE.result_pointer, FUNCTION_STATE.result, 0, &constructed);
            else
                value = CONVERT_FOR_ASSIGNMENT(value, FUNCTION_STATE.result, 0);
            if (FUNCTION_STATE.returns_value == 1)
                REPORT_WARNING(MSG_RETURNS_MIXED);
        }
        FUNCTION_STATE.returns_value = 2;
        if (TOKEN.kind != TOK_SEMICOLON) {
            REPORT_TEXT_AND_SKIP(MSG_NEEDS_SEMICOLON, "Return");
            return value;
        }
        if (RETURNED_IN_MEMORY(FUNCTION_STATE.result))
            if (constructed) {
                EXPR pointer;

                if (value->op == EOP_DEREF)
                    value = value->left.expr;
                value = DROP_UNUSED_VALUE(value);
                pointer = MAKE_NAME_NODE(EOP_AUTO, FUNCTION_STATE.result_pointer);
                value = MAKE_NODE(EOP_COMMA, pointer->type, value, pointer);
            } else
                value = COPY_STRUCT_RETURN(value);
    } else {
        if (CPLUSPLUS) {
            if (FUNCTION_STATE.result->kind != TK_VOID)
                REPORT_ERROR(MSG_RETURN_NEEDS_VALUE);
        } else if (FUNCTION_STATE.result->kind != TK_VOID && FUNCTION_STATE.result != BASIC_TYPES[TK_INT])
            REPORT_WARNING(MSG_NO_RESULT);
        else if (FUNCTION_STATE.returns_value == 2)
            REPORT_WARNING(MSG_RETURNS_MIXED);
        FUNCTION_STATE.returns_value = 1;
        value = 0;
        if (FUNCTION_STATE.in_constructor)
            value = MAKE_SYMBOL_NODE(FUNCTION_STATE.this_symbol);
    }
    if (FUNCTION_STATE.destructions) {
        SYMBOL temporary;
        EXPR object;
        EXPR calls;
        EXPR result;
        int keep;

        keep = value != 0;
        if (FUNCTION_STATE.result->kind == TK_VOID || FUNCTION_STATE.in_constructor ||
            value && (value->op == EOP_CONST || value->op == EOP_REAL_CONST))
            keep = 0;
        else if ((FUNCTION_STATE.result->kind == TK_MEMBER_PTR || FUNCTION_STATE.result->kind == TK_STRUCT) &&
                 RETURNED_IN_MEMORY(FUNCTION_STATE.result)) {
            result = MAKE_SYMBOL_NODE(FUNCTION_STATE.result_pointer);
            keep = 0;
            if (as_expression)
                value = value ? MAKE_NODE(EOP_COMMA, result->type, value, result) : result;
            else if (value) {
                SIMPLIFY_CONDITION(value);
                APPEND_BLOCK(NEW_EXPRESSION_BLOCK(value, file, line, TOKEN.file, TOKEN.line));
                value = result;
            }
        }
        if (keep) {
            temporary = NEW_TEMPORARY(FUNCTION_STATE.result);
            object = MAKE_SYMBOL_NODE(temporary);
            value = MAKE_NODE(EOP_ASSIGN, FUNCTION_STATE.result, object, value);
            if (!as_expression) {
                SIMPLIFY_CONDITION(value);
                APPEND_BLOCK(NEW_EXPRESSION_BLOCK(value, file, line, TOKEN.file, TOKEN.line));
            }
        }
        calls = DESTROY_OBJECTS(FUNCTION_STATE.destructions, 0, as_expression);
        if (keep) {
            object = MAKE_SYMBOL_NODE(temporary);
            if (as_expression) {
                value = MAKE_NODE(EOP_COMMA, FUNCTION_STATE.result, value, calls);
                value = MAKE_NODE(EOP_COMMA, FUNCTION_STATE.result, value, object);
            } else
                value = object;
        } else if (calls)
            value = value ? MAKE_NODE(EOP_COMMA, value->type, calls, value)
                          : CONVERT_EXPR_TO_TYPE(calls, BASIC_TYPES[TK_VOID]);
    }
    if (!as_expression) {
        SIMPLIFY_CONDITION(value);
        APPEND_BLOCK(NEW_RETURN_BLOCK(value, file, line, TOKEN.file, TOKEN.line));
    }
    return value;
}
