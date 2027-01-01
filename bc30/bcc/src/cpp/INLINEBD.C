/* in BCC: 42 at 0000 */
/* in the IDE: 171 at 0000 */
/* opts: -b- */
/* INLINEBD.C: inline functions. KEEP_INLINE_BODY keeps the tokens of a body where the program defines the function. A call reads the
   tokens again, as an expression: an if becomes ?:, and statements become operands of the comma operator. BIND_ARGUMENTS then puts
   the arguments in the place of the parameters. A body that cannot become an expression makes the function one like any other; to
   see that early, READ_INLINE_BODY tries it once as soon as the function is defined. */
#define INLINEBD_C
#include "CODE.H"
#include "TOKEN.H"
#include "INPUT.H"
#include "DIAG.H"
#include "DECL.H"
#include "MEMORY.H"
#include "OPTIONS.H"
#include "EXPRPARS.H"
#include "CLASSES.H"

#define MSG_ASM_IN_INLINE 0xA8
#define MSG_NOT_EXPANDED 0x15D          /* Functions containing %s are not expanded inline */
#define TEXT_IF_RETURNS 0x10            /* for GET_TEXT: an if of which only one way returns */
#define OPF_NOT_INLINE  0x10            /* TOKEN_USES: a statement that cannot become an expression */
#define EF_NOT_EXPANDED 0x4000          /* Expr.flags: a real call of an inline function */
#define MOST_IN_TABLE   16

int far pascal PEEK_TOKEN(void);
void far pascal SKIP_ASM_STATEMENT(void);
void far pascal RESET_EXPR_POOL(void);
extern int WARNINGS_OFF;
extern byte EXPAND_INLINES;

/* VALUE after FIRST, when there is one */
#define JOIN(type, first, value) ((first) ? MAKE_NODE(EOP_COMMA, type, first, value) : (value))
#define MAKE_VOID_ZERO() MAKE_NODE(EOP_CAST, BASIC_TYPES[TK_VOID], MAKE_INT_CONSTANT(BASIC_TYPES[TK_INT], 0), 0)
#define DESTRUCTIONS    FUNCTION_STATE.destructions
#define DESTROY_ITS_TEMPORARIES(node) \
    if (destructions != FUNCTION_STATE.destructions) \
        node = DESTROY_TEMPORARIES(node, destructions)

/* a parameter of the function that is expanded, and what takes its place */
struct Binding {
    EXPR value;
    SYMBOL parameter;                   /* 4h */
    SYMBOL variable;                    /* 8h: has the value, or 0 */
};
/* the calls that are being expanded, one in the other */
struct ExpandedCall { struct ExpandedCall far *outer; SYMBOL function; };

struct ExpandedCall far *EXPANDED_CALLS;
unsigned NESTED_BODIES;
int READING_INLINE_BODY;
struct NestedBody NESTED_BODY;
struct WaitingClass far *WAITING_CLASSES;
struct WaitingClass far *LAST_WAITING_CLASS;
static struct Binding BINDING_TABLE[MOST_IN_TABLE];     /* enough for most functions */
static struct Binding far *BINDINGS;
static unsigned BINDING_COUNT;
static int HAS_SCOPE;                   /* the present block has its scope already */
static unsigned STATEMENT_DEPTH;
static SYMBOL OLD_SYMBOL;               /* for REPLACE_SYMBOL */
static SYMBOL NEW_SYMBOL;
static char IF_TEXT[] = "If";

static EXPR near pascal EXPAND_STATEMENT(int may_declare, int unreachable, int _ss *returned);
static EXPR near pascal EXPAND_BLOCK(int whole_function, int unreachable, int _ss *returned);
static EXPR near pascal BIND_ARGUMENTS(EXPR body, EXPR arguments, SYMBOL parameters, unsigned count);

/* an if statement as condition ? then_value : else_value. When only one way returns, the statements after the if belong to the
   other one. RETURNED is set when both return */
static EXPR near pascal EXPAND_IF(int unreachable, int _ss *returned)
{
    EXPR condition;
    EXPR value;
    EXPR then_value;
    int then_returns;
    EXPR else_value;
    int else_returns;
    void far *destructions;

    *returned = 0;
    if (NEXT_TOKEN() != TOK_LPAREN) {
        REPORT_TEXT_AND_SKIP(MSG_NEEDS_LEFT_PARENTHESIS, IF_TEXT);
        return 0;
    }
    NEXT_TOKEN();
    destructions = FUNCTION_STATE.destructions;
    condition = PARSE_EXPRESSION(EXPR_ANY);
    if (!condition)
        return condition;
    condition = SIMPLIFY_EXPRESSION(MAKE_CONDITION(condition));
    DESTROY_ITS_TEMPORARIES(condition);
    if (TOKEN.kind != TOK_RPAREN) {
        REPORT_TEXT_AND_SKIP(MSG_NEEDS_RIGHT_PARENTHESIS, IF_TEXT);
        return 0;
    }
    NEXT_TOKEN();
    destructions = FUNCTION_STATE.destructions;
    then_value = EXPAND_STATEMENT(0, unreachable, &then_returns);
    DESTROY_ITS_TEMPORARIES(then_value);
    if (TOKEN.kind != TOK_ELSE) {
        if (!then_returns) {
            value = MAKE_IF(condition, then_value, 1);
            return value;
        }
        else_value = 0;
    read_rest:
        while (TOKEN.kind != TOK_RBRACE && TOKEN.kind != TOK_EOF) {
            value = EXPAND_STATEMENT(1, unreachable, &else_returns);
            if (value)
                else_value = JOIN(value->type, else_value, value);
            if (else_returns)
                goto both_return;
        }
        if (STATEMENT_DEPTH > 1) {
            if (!NESTED_BODY.failed) {
                REPORT_WARNING(MSG_NOT_EXPANDED, GET_TEXT(TEXT_NUMBER(TEXT_IF_RETURNS)));
                NESTED_BODY.failed = 1;
            }
            return 0;
        }
        if (FUNCTION_STATE.result->kind != TK_VOID)
            return 0;
        if (FUNCTION_STATE.destructions) {
            EXPR destruction = DESTROY_OBJECTS(DESTRUCTIONS, 0, 1);

            else_value = JOIN(BASIC_TYPES[TK_VOID], else_value, destruction);
        }
    } else {
        NEXT_TOKEN();
        destructions = FUNCTION_STATE.destructions;
        else_value = EXPAND_STATEMENT(0, unreachable, &else_returns);
        DESTROY_ITS_TEMPORARIES(else_value);
        if (then_returns != else_returns)
            goto one_returns;
    }
both_return:
    {
        TYPE type;

        if (then_returns) {
            if (FUNCTION_STATE.result->kind == TK_VOID) {
                if (!then_value)
                    then_value = MAKE_VOID_ZERO();
                then_value = CONVERT_EXPR_TO_TYPE(then_value, BASIC_TYPES[TK_VOID]);
                if (!else_value)
                    else_value = MAKE_VOID_ZERO();
                else_value = CONVERT_EXPR_TO_TYPE(else_value, BASIC_TYPES[TK_VOID]);
            }
            *returned = 1;
            type = then_value->type;
        } else {
            type = BASIC_TYPES[TK_VOID];
            if (then_value && then_value->kind != TK_VOID)
                then_value = MAKE_NODE(EOP_CAST, type, then_value, 0);
            if (else_value && else_value->kind != TK_VOID)
                else_value = MAKE_NODE(EOP_CAST, type, else_value, 0);
        }
        value = MAKE_NODE(EOP_COLON, type, then_value, else_value);
        value = MAKE_NODE(EOP_QUESTION, type, condition, value);
        return value;
    }
one_returns:
    if (then_returns)
        goto read_rest;
    while (TOKEN.kind != TOK_RBRACE && TOKEN.kind != TOK_EOF) {
        value = EXPAND_STATEMENT(1, unreachable, &then_returns);
        if (value)
            then_value = JOIN(value->type, then_value, value);
        if (then_returns)
            goto both_return;
    }
    if (!NESTED_BODY.failed) {
        REPORT_WARNING(MSG_NOT_EXPANDED, GET_TEXT(TEXT_NUMBER(TEXT_IF_RETURNS)));
        NESTED_BODY.failed = 1;
    }
    return 0;
}

/* UNREACHABLE: a return came before it, and its value is not used */
static EXPR near pascal EXPAND_STATEMENT(int may_declare, int unreachable, int _ss *returned)
{
    EXPR value;

    while (TOKEN.kind == TOK_IDENT && PEEK_TOKEN() == TOK_COLON) {
        NEXT_TOKEN();
        NEXT_TOKEN();
    }
    *returned = 0;
    STATEMENT_DEPTH++;
    switch (TOKEN.kind) {
    case TOK_RETURN:
        value = PARSE_RETURN(1);
        if (TOKEN.kind == TOK_SEMICOLON)
            NEXT_TOKEN();
        if (unreachable)
            value = 0;
        *returned = 1;
        break;
    case TOK_SEMICOLON:
        NEXT_TOKEN();
        value = 0;
        break;
    case TOK_LBRACE:
        value = EXPAND_BLOCK(0, unreachable, returned);
        if (TOKEN.kind == TOK_RBRACE)
            NEXT_TOKEN();
        break;
    case TOK_IF:
        value = EXPAND_IF(unreachable, returned);
        break;
    default:
        if (may_declare && TOKEN_IS_TYPE_START(TOKEN.kind) && ARE_TOKENS_A_DECLARATION()) {
            if (!HAS_SCOPE) {
                ENTER_SCOPE(SCOPE_FUNCTION, CURRENT_SCOPE);
                HAS_SCOPE = 1;
            }
            NESTED_BODY.value = 0;
            PARSE_BLOCK_DECLARATION();
            if (TOKEN.kind == TOK_SEMICOLON)
                NEXT_TOKEN();
            value = NESTED_BODY.value;
            break;
        }
        value = PARSE_EXPRESSION(EXPR_ANY);
        value = DROP_UNUSED_VALUE(value);
        value = SIMPLIFY_EXPRESSION(value);
        if (value->kind != TK_VOID) {
            int op = value->op;

            if (op == EOP_POSTINC)
                value->op = EOP_ADD_ASSIGN;
            else if (op == EOP_POSTDEC)
                value->op = EOP_SUB_ASSIGN;
            value = CONVERT_EXPR_TO_TYPE(value, BASIC_TYPES[TK_VOID]);
        }
        if (TOKEN.kind == TOK_SEMICOLON)
            NEXT_TOKEN();
        else
            REPORT_AND_SKIP(MSG_STATEMENT_NEEDS_SEMICOLON);
        break;
    }
    STATEMENT_DEPTH--;
    return value;
}

/* from the { on; the } is left */
static EXPR near pascal EXPAND_BLOCK(int whole_function, int unreachable, int _ss *returned)
{
    EXPR statement;
    EXPR value;
    int outer_has_scope;
    void far *destructions = FUNCTION_STATE.destructions;

    NEXT_TOKEN();
    outer_has_scope = HAS_SCOPE;
    HAS_SCOPE = whole_function;
    if (whole_function)
        STATEMENT_DEPTH = 0;
    value = 0;
    *returned = 0;
    while (TOKEN.kind != TOK_RBRACE && TOKEN.kind != TOK_EOF) {
        TYPE type = BASIC_TYPES[TK_VOID];

        if (TOKEN_IS_TYPE_START(TOKEN.kind) && ARE_TOKENS_A_DECLARATION()) {
            if (!HAS_SCOPE) {
                ENTER_SCOPE(SCOPE_FUNCTION, CURRENT_SCOPE);
                HAS_SCOPE = 1;
            }
            NESTED_BODY.value = 0;
            PARSE_BLOCK_DECLARATION();
            if (TOKEN.kind == TOK_SEMICOLON)
                NEXT_TOKEN();
            statement = NESTED_BODY.value;
            if (unreachable)
                continue;
        } else {
            int returns;
            int was_unreachable = unreachable;

            statement = EXPAND_STATEMENT(1, unreachable, &returns);
            if (returns) {
                *returned = 1;
                unreachable = 1;
                type = statement ? statement->type : BASIC_TYPES[TK_VOID];
            }
            if (was_unreachable)
                continue;
        }
        if (statement)
            value = JOIN(type, value, statement);
    }
    if (destructions != FUNCTION_STATE.destructions) {
        if (*returned)
            FUNCTION_STATE.destructions = FORGET_DESTRUCTIONS(DESTRUCTIONS, destructions);
        else
            value = DESTROY_TEMPORARIES(value, destructions);
    }
    if (HAS_SCOPE)
        LEAVE_SCOPE();
    HAS_SCOPE = outer_has_scope;
    if (TOKEN.kind != TOK_RBRACE)
        REPORT_ERROR(MSG_BLOCK_NEEDS_BRACE);
    return value;
}

/* the value of a constructor: this ? VALUE : this, where this gets memory first when it is 0. POINTER: what the call passes for this */
static EXPR near pascal ADD_ALLOCATION(EXPR value, EXPR pointer)
{
    TYPE type = FUNCTION_STATE.this_symbol->type;
    EXPR this_value;
    EXPR place;

    if (pointer && pointer->flags & EF_NEW_POINTER)
        place = MAKE_SYMBOL_NODE(FUNCTION_STATE.this_symbol);
    else {
        EXPR memory = CALL_OPERATOR_NEW(LOOKUP_CLASS);

        if (!memory)
            return value;
        this_value = MAKE_SYMBOL_NODE(FUNCTION_STATE.this_symbol);
        place = MAKE_NODE(EOP_ASSIGN, type, this_value, memory);
        if (pointer && IS_NULL_POINTER(pointer))
            NESTED_BODY.this_is_null = 1;
        else {
            this_value = MAKE_SYMBOL_NODE(FUNCTION_STATE.this_symbol);
            place = MAKE_NODE(EOP_COLON, type, this_value, place);
            this_value = MAKE_SYMBOL_NODE(FUNCTION_STATE.this_symbol);
            place = MAKE_NODE(EOP_QUESTION, type, this_value, place);
            FUNCTION_STATE.this_symbol->flags |= SYMF_ASSIGNED;
        }
    }
    this_value = MAKE_SYMBOL_NODE(FUNCTION_STATE.this_symbol);
    value = MAKE_NODE(EOP_COLON, type, value, this_value);
    value = MAKE_NODE(EOP_QUESTION, type, place, value);
    return value;
}

/* keeps the tokens from the present one, { or the : of a constructor, to the } */
void far pascal KEEP_INLINE_BODY(SYMBOL function)
{
    unsigned long body = START_RECORDING(BODY_STREAM);
    int asm_reported;
    register unsigned flags;
    register unsigned depth;

    if (function->storage == SC_MEMBER)
        AS_MEMBER(function)->more.body = body;
    else
        AS_FUNCTION(function)->body = body;
    flags = FNF_INLINE | FNF_EXPANDS;
    if (ARGSUSED_PENDING) {
        ARGSUSED_PENDING = 0;
        flags |= FNF_ARGSUSED;
    }
    if (function->type->attributes & FF_ELLIPSIS)
        flags &= ~FNF_EXPANDS;
    if (TOKEN.kind == TOK_COLON)
        while (TOKEN_USES[NEXT_TOKEN()] & TU_EXPRESSION)
            ;
    asm_reported = 0;
    if (TOKEN.kind == TOK_LBRACE) {
        depth = 0;
        for (;;) {
            switch (TOKEN.kind) {
            case TOK_EOF:
                REPORT_ERROR(MSG_BLOCK_NEEDS_BRACE);
                goto done;
            case TOK_STRUCT:
            case TOK_UNION:
            case TOK_CLASS:
                if (!(flags & FNF_EXPANDS))
                    break;
                do
                    NEXT_TOKEN();
                while (TOKEN_FLAGS[TOKEN.kind] & TF_MODIFIER);
                if (TOKEN.kind == TOK_IDENT)
                    NEXT_TOKEN();
                if (TOKEN.kind != TOK_LBRACE)
                    break;
                REPORT_WARNING(MSG_NOT_EXPANDED, (char far *) "local classes");
                flags &= ~FNF_EXPANDS;
                /* and it is a { */
            case TOK_LBRACE:
                depth++;
                break;
            case TOK_RBRACE:
                if (--depth == 0)
                    goto done;
                break;
            default:
                if (TOKEN_USES[TOKEN.kind] & OPF_NOT_INLINE) {
                    if (TOKEN.kind == TOK_ASM) {
                        if (!asm_reported) {
                            REPORT_ERROR(MSG_ASM_IN_INLINE);
                            asm_reported = 1;
                        }
                        SKIP_ASM_STATEMENT();
                    } else {
                        if (AS_FUNCTION(function)->template_params)
                            break;
                        if (flags & FNF_EXPANDS)
                            REPORT_NAME_WARNING(MSG_NOT_EXPANDED, KEYWORDS[TOKEN.kind]);
                    }
                    flags &= ~FNF_EXPANDS;
                }
                break;
            }
            NEXT_TOKEN();
        }
    }
done:
    STOP_RECORDING();
    function->flags |= SYMF_ASSIGNED;
    if (function->storage == SC_MEMBER)
        AS_MEMBER(function)->flags |= flags;
    else {
        AS_FUNCTION(function)->flags |= flags;
        if (function->storage == SC_EXTERN)
            function->storage = SC_STATIC;
    }
}

/* POINTER: the arguments of the call; the first one is this */
static EXPR near pascal EXPAND_CONSTRUCTOR(EXPR pointer)
{
    EXPR members = CONSTRUCT_BASES_AND_MEMBERS(LOOKUP_CLASS, 1, 0);
    EXPR value;
    int returned;

    if (TOKEN.kind != TOK_LBRACE)
        return members;
    value = EXPAND_BLOCK(1, 0, &returned);
    if (!returned) {
        EXPR this_value = MAKE_SYMBOL_NODE(FUNCTION_STATE.this_symbol);

        value = JOIN(this_value->type, value, this_value);
    }
    if (members)
        value = value ? MAKE_NODE(EOP_COMMA, value->type, members, value) : members;
    if (pointer && pointer->op == EOP_LIST)
        pointer = pointer->left.expr;
    if (!pointer || !IS_NEVER_NULL(pointer))
        value = ADD_ALLOCATION(value, pointer);
    return value;
}

static EXPR near pascal EXPAND_DESTRUCTOR(EXPR pointer)
{
    EXPR members;
    EXPR value;
    int returned;

    value = EXPAND_BLOCK(1, 0, &returned);
    if (value && AS_CLASS(LOOKUP_CLASS)->flags & STF_VIRTUAL) {
        EXPR pointers = SET_VTABLE_POINTERS(FUNCTION_STATE.this_symbol, LOOKUP_CLASS);

        value = MAKE_NODE(EOP_COMMA, BASIC_TYPES[TK_VOID], pointers, value);
    }
    members = DESTROY_MEMBERS_AND_BASES(LOOKUP_CLASS, 1);
    if (members)
        value = JOIN(BASIC_TYPES[TK_VOID], value, members);
    if (pointer && pointer->op == EOP_LIST)
        pointer = pointer->left.expr;
    if (!pointer || !IS_NEVER_NULL(pointer))
        value = MAKE_IF(MAKE_SYMBOL_NODE(FUNCTION_STATE.this_symbol), value, 1);
    return value;
}

static EXPR near pascal EXPAND_FUNCTION(void)
{
    int returned;
    EXPR value = EXPAND_BLOCK(1, 0, &returned);

    if (!returned && !NESTED_BODY.failed && FUNCTION_STATE.result->kind != TK_VOID) {
        REPORT_WARNING(MSG_NOT_EXPANDED, (char far *) "missing return statements");
        NESTED_BODY.failed = 1;
    }
    return value;
}

/* the body of FUNCTION as an expression. ARGUMENTS 0: only to see whether it can be one */
static EXPR near pascal EXPAND_BODY(SYMBOL function, EXPR arguments)
{
    int in_function;
    SCOPE scope;
    SCOPE lookup_scope;
    TYPE lookup_class;
    SCOPE function_scope;
    struct NestedBody outer_body;
    int argsused;
    EXPR value;
    int count;
    SYMBOL parameters;
    int is_member;
    struct FunctionState function_state;

    if (NESTED_BODIES++)
        outer_body = NESTED_BODY;
    NESTED_BODY.this_is_null = 0;
    scope = CURRENT_SCOPE;
    in_function = 0;
    if (FUNCTION_STATE.symbol) {
        in_function = 1;
        function_state = FUNCTION_STATE;
        function_scope = FUNCTION_SCOPE;
        argsused = ARGSUSED_PENDING;
        lookup_scope = LOOKUP_SCOPE;
        LOOKUP_SCOPE = 0;
        lookup_class = LOOKUP_CLASS;
        LOOKUP_CLASS = 0;
        CURRENT_SCOPE = GLOBAL_SCOPE;
    }
    RTL_MEMSET(&FUNCTION_STATE, 0, sizeof FUNCTION_STATE);
    FUNCTION_STATE.file = TOKEN.file;
    FUNCTION_STATE.line = TOKEN.line;
    FUNCTION_STATE.position = 0;
    FUNCTION_SCOPE = ENTER_SCOPE(SCOPE_FUNCTION, CURRENT_SCOPE);
    count = ENTER_FUNCTION(0, function, function->type->more.params);
    is_member = function->storage == SC_MEMBER;
    if (is_member && AS_MEMBER(function)->flags & FNF_HIDDEN) {
        EXPR pointer = arguments->op == EOP_LIST ? arguments->left.expr : arguments;

        value = MAKE_BODY(function, pointer);
    } else {
        int line = CURRENT_LINE;
        int file = CURRENT_FILE;
        char far *message_file = MESSAGE_FILE;
        unsigned long body;
        struct Token token;
        struct Token next_one;

        token = TOKEN;
        next_one = NEXT_ONE;
        NEXT_ONE.kind = TOK_NONE;
        if (function->storage == SC_MEMBER)
            body = AS_MEMBER(function)->more.body;
        else {
            struct FunctionSymbol far *symbol = AS_FUNCTION(function);

            if (symbol->flags & FNF_FROM_TEMPLATE) {
                struct Expansion far *expansion = (struct Expansion far *) symbol->body;

                symbol = AS_FUNCTION(expansion->template);
                DECLARE_TEMPLATE_NAMES(expansion, symbol->template_params);
            }
            body = symbol->body;
        }
        REPLAY_TOKENS(BODY_STREAM, body);
        if (is_member && AS_MEMBER(function)->kind == FK_CONSTRUCTOR)
            value = EXPAND_CONSTRUCTOR(arguments);
        else {
            if (TOKEN.kind == TOK_COLON) {
                REPORT_ERROR(MSG_BRACE_EXPECTED);
                while (TOKEN.kind != TOK_LBRACE && TOKEN.kind != TOK_EOF)
                    NEXT_TOKEN();
            }
            if (is_member && AS_MEMBER(function)->kind == FK_DESTRUCTOR)
                value = EXPAND_DESTRUCTOR(arguments);
            else
                value = EXPAND_FUNCTION();
        }
        if (TOKEN.kind == TOK_RBRACE)
            NEXT_TOKEN();
        TOKEN = token;
        NEXT_ONE = next_one;
        MESSAGE_FILE = message_file;
        CURRENT_FILE = file;
        MESSAGE_LINE = CURRENT_LINE = line;
        if (NEXT_ONE.kind != TOK_NONE)
            NEXT_TOKEN = TAKE_NEXT_ONE;
    }
    parameters = FUNCTION_SCOPE->names.symbols;
    LEAVE_FUNCTION(0);
    CURRENT_SCOPE = scope;
    if (CURRENT_SCOPE->kind == SCOPE_FUNCTION)
        TEMPORARIES = &FUNCTION_STATE.destructions;
    else
        TEMPORARIES = &FILE_DESTRUCTORS;
    if (in_function) {
        FUNCTION_STATE = function_state;
        ARGSUSED_PENDING = argsused;
        FUNCTION_SCOPE = function_scope;
        LOOKUP_SCOPE = lookup_scope;
        LOOKUP_CLASS = lookup_class;
    }
    if (value) {
        TYPE type = function->type->target;

        if ((type->kind == TK_MEMBER_PTR || type->kind == TK_STRUCT) && RETURNED_IN_MEMORY(type) &&
            KIND_FLAGS[value->kind] & KF_POINTER)
            value = MAKE_CHECKED_NODE(EOP_DEREF, value, 0);
        if (arguments) {
            while (parameters && parameters->storage != SC_PARAM)
                parameters = NEXT_IN_SCOPE(parameters);
            value = BIND_ARGUMENTS(value, arguments, parameters, count);
        }
    }
    if (--NESTED_BODIES)
        NESTED_BODY = outer_body;
    return value;
}

/* tries whether a function that has just been defined can be expanded */
void far pascal READ_INLINE_BODY(SYMBOL function)
{
    unsigned flags;

    flags = function->storage == SC_MEMBER ? AS_MEMBER(function)->flags : AS_FUNCTION(function)->flags;
    if (flags & FNF_INLINE && flags & FNF_EXPANDS) {
        NESTED_BODY.failed = 0;
        READING_INLINE_BODY = 1;
        EXPAND_BODY(function, 0);
        READING_INLINE_BODY = 0;
        if (NESTED_BODY.failed || !EXPAND_INLINES && CURRENT_SCOPE->kind != SCOPE_FUNCTION) {
            if (function->storage == SC_MEMBER)
                AS_MEMBER(function)->flags &= ~FNF_EXPANDS;
            else
                AS_FUNCTION(function)->flags &= ~FNF_EXPANDS;
        }
        RESET_EXPR_POOL();
        if (!READING_MEMBERS && WAITING_CLASSES)
            READ_WAITING_CLASSES();
    }
}

/* the body of the function in the place of its call. A function that calls itself gets a real call there */
void far pascal EXPAND_INLINE_CALL(EXPR call)
{
    SYMBOL function;
    EXPR arguments;
    EXPR value;
    struct ExpandedCall far *entry;

    if (NESTED_BODIES)
        return;
    function = call->left.expr->left.symbol;
    for (entry = EXPANDED_CALLS; entry; entry = entry->outer)
        if (entry->function == function) {
            call->flags |= EF_NOT_EXPANDED;
            NEED_FUNCTION(function);
            return;
        }
    entry = HEAP_ALLOC(sizeof(struct ExpandedCall));
    entry->function = function;
    entry->outer = EXPANDED_CALLS;
    EXPANDED_CALLS = entry;
    arguments = call->right.expr;
    WARNINGS_OFF++;
    value = EXPAND_BODY(function, arguments);
    WARNINGS_OFF--;
    if (!value)
        value = MAKE_VOID_ZERO();
    value = SIMPLIFY_EXPRESSION(value);
    MARK_USES(value);
    if (call->type != value->type) {
        if (call->kind == TK_VOID && !HAS_SIDE_EFFECTS(value))
            value = MAKE_VOID_ZERO();
        value = CONVERT_EXPR_TO_TYPE(value, call->type);
    }
    RTL_MEMMOVE(call, value, sizeof(struct Expr));
    EXPANDED_CALLS = entry->outer;
    HEAP_FREE(entry);
}

/* the arguments in the place of the parameters */
static EXPR near pascal REPLACE_PARAMETERS(EXPR node)
{
    int op;

    if (!node)
        return node;
    op = node->op;
    if (op <= EOP_ELLIPSIS) {
        if (op == EOP_AUTO) {
            SYMBOL parameter = node->left.symbol;
            unsigned number = (unsigned) parameter->value - 1;
            struct Binding far *binding;
            TYPE type;
            register unsigned offset;

            if (number >= BINDING_COUNT)
                return node;
            binding = &BINDINGS[number];
            if (binding->parameter != parameter)
                return node;
            type = node->type;
            offset = node->right.offset;
            if (binding->variable)
                node = MAKE_SYMBOL_NODE(binding->variable);
            else
                node = DUPLICATE_EXPR(binding->value);
            if (type->kind == TK_SEG_PTR && node->type != type)
                offset -= 2;
            if (offset) {
                if (node->op == EOP_SYMBOL || node->op == EOP_PARAM || node->op == EOP_AUTO)
                    node->right.offset = offset;
                else
                    node = MAKE_CHECKED_NODE(EOP_ADD, node, MAKE_INT_CONSTANT(BASIC_TYPES[TK_UINT], offset));
            }
            if (node->type != type) {
                node = CONVERT_EXPR_TO_TYPE(node, type);
                if (node->op == EOP_CAST) {
                    EXPR value = node->left.expr;

                    if (value->op != EOP_ADDR) {
                        node = value;
                        node->type = type;
                        node->kind = type->kind;
                    }
                }
            }
        }
        return node;
    }
    if (op >= EOP_VIRTUAL_CALL) switch (op) {
    case EOP_BITFIELD:
        node->left.expr = REPLACE_PARAMETERS(node->left.expr);
        return node;
    case EOP_ARGUMENT_OBJECT:
        node->left.expr = REPLACE_PARAMETERS(node->left.expr);
        return node;
    case EOP_VIRTUAL_CALL:
        AS_VIRTUAL_CALL(node)->object = REPLACE_PARAMETERS(AS_VIRTUAL_CALL(node)->object);
        AS_VIRTUAL_CALL(node)->arguments = REPLACE_PARAMETERS(AS_VIRTUAL_CALL(node)->arguments);
        return node;
    case EOP_BOUND_MEMBER:
        AS_BOUND_MEMBER(node)->object = REPLACE_PARAMETERS(AS_BOUND_MEMBER(node)->object);
        return node;
    case EOP_IF_NOT_NULL:
        break;
    case EOP_MEMBER_PTR_CONVERT:
        node->left.expr = REPLACE_PARAMETERS(node->left.expr);
        return node;
    case EOP_KEEP:
        break;
    case EOP_MEMBER_NAME:
    case EOP_OVERLOADED:
    case EOP_OVERLOADED_MEMBER:
        return node;
    }
    node->left.expr = REPLACE_PARAMETERS(node->left.expr);
    node->right.expr = REPLACE_PARAMETERS(node->right.expr);
    return node;
}

/* NEW_SYMBOL in the place of OLD_SYMBOL */
static EXPR near pascal REPLACE_SYMBOL(EXPR node)
{
    int op;

    if (!node)
        return node;
    op = node->op;
    if (op <= EOP_ELLIPSIS) {
        if (node->left.symbol == OLD_SYMBOL)
            node->left.symbol = NEW_SYMBOL;
        return node;
    }
    if (op >= EOP_VIRTUAL_CALL) switch (op) {
    case EOP_BITFIELD:
        node->left.expr = REPLACE_SYMBOL(node->left.expr);
        return node;
    case EOP_ARGUMENT_OBJECT:
        return node;
    case EOP_VIRTUAL_CALL:
        AS_VIRTUAL_CALL(node)->object = REPLACE_SYMBOL(AS_VIRTUAL_CALL(node)->object);
        AS_VIRTUAL_CALL(node)->arguments = REPLACE_SYMBOL(AS_VIRTUAL_CALL(node)->arguments);
        return node;
    case EOP_BOUND_MEMBER:
        AS_BOUND_MEMBER(node)->object = REPLACE_SYMBOL(AS_BOUND_MEMBER(node)->object);
        return node;
    case EOP_IF_NOT_NULL:
        break;
    case EOP_MEMBER_PTR_CONVERT:
        node->left.expr = REPLACE_SYMBOL(node->left.expr);
        return node;
    case EOP_KEEP:
        break;
    case EOP_MEMBER_NAME:
    case EOP_OVERLOADED:
    case EOP_OVERLOADED_MEMBER:
        return node;
    }
    node->left.expr = REPLACE_SYMBOL(node->left.expr);
    node->right.expr = REPLACE_SYMBOL(node->right.expr);
    return node;
}

/* BODY with the arguments for its parameters. An argument that is used and that cannot simply stand in every place of its parameter
   gets a variable, which has its value before the body begins */
static EXPR near pascal BIND_ARGUMENTS(EXPR body, EXPR arguments, SYMBOL parameters, unsigned count)
{
    TYPE type;
    struct Binding far *binding;
    SYMBOL symbol;
    int has_effects;
    EXPR first;

    if (ERROR_COUNT)
        return body;
    has_effects = HAS_SIDE_EFFECTS(body);
    MARK_USES(body);
    type = body->type;
    BINDING_COUNT = count;
    if (count > MOST_IN_TABLE)
        BINDINGS = HEAP_ALLOC(          /* only read in the code: nothing gives it back */
                              count * sizeof(struct Binding));
    else
        BINDINGS = BINDING_TABLE;
    first = 0;
    for (symbol = parameters; symbol; symbol = NEXT_IN_SCOPE(symbol))
        if (symbol->storage == SC_PARAM)
            BINDINGS[(unsigned) symbol->value - 1].parameter = symbol;
    binding = BINDINGS;
    for (;;) {
        EXPR argument;
        SYMBOL variable;
        int use_count;
        SYMBOL parameter;
        EXPR value;
        register int is_simple;
        register int this_is_null;

        argument = arguments;
        if (argument->op == EOP_LIST)
            argument = argument->left.expr;
        argument = SIMPLIFY_EXPRESSION(argument);
        MARK_USES(argument);
        variable = 0;
        parameter = binding->parameter;
        use_count = parameter->uses;
        if (!use_count) {
            if (HAS_SIDE_EFFECTS(argument)) {
                if (argument->op == EOP_ARGUMENT_OBJECT)
                    argument = argument->left.expr;
                argument = DROP_UNUSED_VALUE(argument);
                first = JOIN(BASIC_TYPES[TK_VOID], first, argument);
            }
            goto bind;
        }
        while (argument->op == EOP_COMMA) {
            EXPR right;
            TYPE its_type;

            value = argument->left.expr;
            right = argument->right.expr;
            its_type = argument->type;
            if (HAS_SIDE_EFFECTS(value)) {
                value = DROP_UNUSED_VALUE(value);
                first = JOIN(BASIC_TYPES[TK_VOID], first, value);
            }
            argument = right;
            if (argument->type != its_type)
                argument = CONVERT_EXPR_TO_TYPE(argument, its_type);
        }
        this_is_null = NESTED_BODY.this_is_null && parameter->name == THIS_NAME;
        is_simple = 0;
        if (argument->op == EOP_CONST || argument->op == EOP_REAL_CONST || argument->op == EOP_MEMBER_PTR_CONST)
            is_simple = 1;
        else if (argument->op == EOP_ADDR && argument->left.expr->op <= EOP_ELLIPSIS)
            is_simple = 1;
        else if (parameter->name == THIS_NAME)
            is_simple = 1;
        if (!this_is_null && (!has_effects || is_simple) && !(parameter->flags & (SYMF_ASSIGNED | SYMF_ADDRESSED)) &&
            !HAS_SIDE_EFFECTS(argument))
            goto bind;
        if (argument->op == EOP_SYMBOL || argument->op == EOP_PARAM) {
            variable = argument->left.symbol;
            if (variable->name == TEMPORARY_NAME && argument->right.offset == 0)
                goto bind;
        }
        variable = NEW_TEMPORARY(parameter->type);
        if (this_is_null)
            goto bind;
        if (parameter->name == THIS_NAME)
            value = argument;
        else {
            int is_complete;

            if (argument->op == EOP_ARGUMENT_OBJECT) {
                OLD_SYMBOL = TEMPORARY_OF(argument);
                NEW_SYMBOL = variable;
                value = REPLACE_SYMBOL(argument->left.expr);
                is_complete = 1;
            } else
                value = CONVERT_FOR_INITIALIZATION(FOR_VARIABLE, argument, variable, variable->type, 0, &is_complete);
            if (is_complete)
                goto join;
        }
        value = MAKE_NODE(EOP_ASSIGN, parameter->type, MAKE_SYMBOL_NODE(variable), value);
    join:
        first = JOIN(BASIC_TYPES[TK_VOID], first, value);
    bind:
        binding->value = argument;
        binding->variable = variable;
        if (arguments->op != EOP_LIST)
            break;
        arguments = arguments->right.expr;
        binding++;
    }
    body = REPLACE_PARAMETERS(body);
    if (first)
        body = MAKE_NODE(EOP_COMMA, type, first, body);
    return body;
}

/* the body of a function that the program does not define */
EXPR far pascal MAKE_BODY(SYMBOL function, EXPR pointer)
{
    EXPR members;
    EXPR value;

    switch (AS_MEMBER(function)->more.made) {
    case MADE_CONSTRUCTOR:
        members = CONSTRUCT_BASES_AND_MEMBERS(LOOKUP_CLASS, 1, 1);
    add_this:
        value = MAKE_SYMBOL_NODE(FUNCTION_STATE.this_symbol);
        if (members && HAS_SIDE_EFFECTS(members))
            value = MAKE_NODE(EOP_COMMA, value->type, members, value);
        if (pointer && (IS_NULL_POINTER(pointer) || pointer->flags & EF_NEW_POINTER))
            value = ADD_ALLOCATION(value, pointer);
        return value;
    case MADE_COPY_CONSTRUCTOR:
        members = MAKE_COPY_CONSTRUCTOR_BODY();
        goto add_this;
    case MADE_DESTRUCTOR:
        members = DESTROY_MEMBERS_AND_BASES(LOOKUP_CLASS, 1);
        if (!pointer || !IS_NEVER_NULL(pointer))
            members = MAKE_IF(MAKE_SYMBOL_NODE(FUNCTION_STATE.this_symbol), members, 1);
        return members;
    case MADE_ASSIGNMENT:
        return MAKE_ASSIGNMENT_BODY();
    }
    return value;
}

/* the inline functions of the classes that stood in another class */
void far pascal READ_WAITING_CLASSES(void)
{
    while (WAITING_CLASSES) {
        struct WaitingClass far *waiting = WAITING_CLASSES;

        CLASS_STATE = waiting->state;
        WAITING_CLASSES = waiting->next;
        if (!WAITING_CLASSES)           /* only read in the code: LAST_WAITING_CLASS was probably meant. It does no harm, because */
            WAITING_CLASSES = 0;        /* it is not used while the list is empty */
        HEAP_FREE(waiting);
        if (AS_CLASS(CLASS_STATE.type)->expansion)
            READ_TEMPLATE_CLASS_BODIES();
        else
            READ_INLINE_BODIES();
    }
}
