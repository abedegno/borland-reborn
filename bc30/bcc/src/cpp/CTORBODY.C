/* in BCC: 22 at 0000 */
/* in the IDE: 151 at 0000 */
/* opts: -b- */
/* CTORBODY.C: the definitions of functions in C++, with what a constructor or a destructor does besides its own statements; and
   unions without a name. */
#include "CODE.H"
#include "TOKEN.H"
#include "DIAG.H"
#include "DECL.H"
#include "MEMORY.H"
#include "OPTIONS.H"
#include "CLASSES.H"

/* with -b- an enumeration is a byte, and a local variable of it has a word for itself */
enum StorageClass { STORAGE_NONE = 0, STORAGE_LAST = SC_INLINE };
#define BIT_FIELD_WIDTH(member) (*((byte far *) &(member)->segment + 1))

#define MSG_ANONYMOUS_NOT_STATIC 0x17
#define MSG_NOT_IN_ANONYMOUS_UNION 0x18
#define MSG_INLINE_AFTER_USE 0xA7

#define FF_ADDED_BY_DEFINITION 0xB2     /* Type.attributes of a function that the definition can add to the declaration */
#define COMMON_BY_NAME  0x4000          /* in Symbol.segment: a number of DEFINE_COMMON_SEGMENT (probably) */

void far pascal UNREAD_TOKEN(void);
int far pascal PARSE_OLD_PARAMETERS(byte storage, TYPE base);
extern int SCRATCH_COUNT;
extern struct Param far *OLD_STYLE_PARAMS;

#define APPEND_BLOCK(block) APPEND_BLOCK_CHAIN(FUNCTION_STATE.blocks, block, FUNCTION_STATE.weight)
#define SIMPLIFY_VALUE(node) \
    node = SIMPLIFY_EXPRESSION(node); \
    MARK_USES(node); \
    node = SIMPLIFY_HOOK(node)

/* a union without a name: one variable for all of it, and its members become names of the present scope */
void far pascal DECLARE_ANONYMOUS_UNION(TYPE type, int at_file)
{
    SYMBOL variable;
    enum StorageClass storage;
    SYMBOL member;

    storage = SC_BLOCK_STATIC;
    if (at_file) {
        if (DECL_STORAGE != SC_STATIC)
            REPORT_ERROR(MSG_ANONYMOUS_NOT_STATIC);
    } else if (DECL_STORAGE != SC_STATIC)
        storage = SC_AUTO;
    variable = DECLARE_SYMBOL(BLANK_NAME, CURRENT_SCOPE, 0, storage, type, 0, SYMF_NAMELESS | SYMF_USED | 0x40);
    if (at_file) {
        variable->segment = BSS_SEGMENT;
        RESERVE_VARIABLE(variable);
        variable->flags |= SYMF_ASSIGNED;
    }
    for (member = AS_STRUCT(type)->members; member; member = member->next) {
        NAME name = member->name;
        TYPE its_type = member->type;

        if (name == BLANK_NAME)
            continue;
        if (member->storage == SC_MEMBER && its_type->kind != TK_FUNCTION &&
            (AS_MEMBER(member)->flags & ACCESS_BITS) == ACCESS_PUBLIC && BIT_FIELD_WIDTH(member) == 0) {
            SYMBOL alias = DECLARE_SYMBOL(name, CURRENT_SCOPE, 0, SC_ALIAS, its_type, 0, SYMF_ADDRESSED | SYMF_USED | 0x40);

            alias->next = variable;
        } else
            REPORT_SYMBOL_ERROR(MSG_NOT_IN_ANONYMOUS_UNION, member);
    }
}

/* when this is 0, a constructor gets the memory itself, and returns when there is none */
static void near pascal BEGIN_CONSTRUCTOR(void)
{
    EXPR memory;
    EXPR value;
    register int label;

    FUNCTION_STATE.in_constructor = 1;
    FUNCTION_STATE.result = BASIC_TYPES[TK_VOID];
    FUNCTION_STATE.end_label = NEW_LABEL();
    memory = CALL_OPERATOR_NEW(LOOKUP_CLASS);
    if (memory) {
        label = NEW_LABEL();
        value = MAKE_SYMBOL_NODE(FUNCTION_STATE.this_symbol);
        APPEND_BLOCK(NEW_BRANCH_BLOCK(1, value, label, 0, 0, TOKEN.file, TOKEN.line));
        value = MAKE_SYMBOL_NODE(FUNCTION_STATE.this_symbol);
        value = MAKE_NODE(EOP_ASSIGN, value->type, value, memory);
        SIMPLIFY_VALUE(value);
        APPEND_BLOCK(NEW_BRANCH_BLOCK(0, value, FUNCTION_STATE.end_label, 0, 0, 0, 0));
        APPEND_BLOCK(label);
    }
    CONSTRUCT_BASES_AND_MEMBERS(LOOKUP_CLASS, 0, 0);
}

/* a destructor does nothing when this is 0; in it the object is one of this class, and no longer one of a derived class */
static void near pascal BEGIN_DESTRUCTOR(void)
{
    EXPR value;

    FUNCTION_STATE.in_destructor = 1;
    FUNCTION_STATE.end_label = NEW_LABEL();
    APPEND_BLOCK(NEW_BRANCH_BLOCK(0, MAKE_SYMBOL_NODE(FUNCTION_STATE.this_symbol), FUNCTION_STATE.end_label, 0, 0, TOKEN.file,
                                  TOKEN.line));
    FUNCTION_STATE.members_label = NEW_LABEL();
    if (AS_CLASS(LOOKUP_CLASS)->flags & STF_VIRTUAL) {
        value = SET_VTABLE_POINTERS(FUNCTION_STATE.this_symbol, LOOKUP_CLASS);
        SIMPLIFY_VALUE(value);
        APPEND_BLOCK(NEW_EXPRESSION_BLOCK(value, 0, 0, 0, 0));
    }
}

static void near pascal END_DESTRUCTOR(void)
{
    APPEND_BLOCK(FUNCTION_STATE.members_label);
    DESTROY_MEMBERS_AND_BASES(LOOKUP_CLASS, 0);
    APPEND_BLOCK(FUNCTION_STATE.end_label);
}

/* the body of FUNCTION_STATE.symbol, which ENTER_FUNCTION has begun */
void far pascal READ_FUNCTION_BODY(void)
{
    SYMBOL function = FUNCTION_STATE.symbol;
    int end_reached;

    if (function->storage == SC_MEMBER) {
        if (AS_MEMBER(function)->kind == FK_CONSTRUCTOR)
            BEGIN_CONSTRUCTOR();
        else if (AS_MEMBER(function)->kind == FK_DESTRUCTOR)
            BEGIN_DESTRUCTOR();
    }
    if (TOKEN.kind == TOK_COLON) {
        REPORT_ERROR(MSG_BRACE_EXPECTED);
        while (TOKEN.kind != TOK_LBRACE && TOKEN.kind != TOK_EOF)
            NEXT_TOKEN();
    }
    if (TOKEN.kind != TOK_EOF) {
        end_reached = PARSE_BLOCK_BODY(1);
        REPORT_UNDEFINED_LABELS();
        if (end_reached) {
            if (FUNCTION_STATE.result->kind != TK_VOID)
                REPORT_WARNING(MSG_NO_RESULT);
            if (FUNCTION_STATE.destructions)
                DESTROY_OBJECTS(FUNCTION_STATE.destructions, 0, 1);
        }
        if (FUNCTION_STATE.in_constructor) {
            APPEND_BLOCK(FUNCTION_STATE.end_label);
            APPEND_BLOCK(NEW_RETURN_BLOCK(MAKE_SYMBOL_NODE(FUNCTION_STATE.this_symbol), TOKEN.file, TOKEN.line, TOKEN.file, TOKEN.line));
        } else if (FUNCTION_STATE.in_destructor)
            END_DESTRUCTOR();
    }
    LEAVE_SCOPE();
    LEAVE_FUNCTION(1);
    SCRATCH_COUNT ? RESET_SCRATCH() : (void) 0;
    if (TOKEN.kind == TOK_RBRACE)
        NEXT_TOKEN();
}

/* a function definition in C++, after its parameter list. DISTANCE: as the program gives it; IS_COMMON: one from a template, of
   which several files can have a copy */
void far pascal DEFINE_CPP_FUNCTION(byte storage, TYPE type, int flags, int distance, int is_common)
{
    SYMBOL symbol;
    struct Param far *params;
    int function_flags;
    enum StorageClass its_storage;
    int w6;

    its_storage = storage;
    if (storage == SC_EXTERN)
        its_storage = SC_GLOBAL;
    if (storage == SC_INLINE)
        its_storage = SC_STATIC;
    if (LAST_DECLARATION.qualifier) {
        if (storage == SC_STATIC || storage == SC_EXTERN) {
            REPORT_ERROR(MSG_STORAGE_NOT_ALLOWED, (char far *) STORAGE_TEXTS[storage]);
            storage = its_storage = SC_GLOBAL;
        }
        if (AS_CLASS(LAST_DECLARATION.qualifier)->flags & STF_EXPORT) {
            if (!(type->attributes & FF_FAR) && !distance) {
                type = NEW_FUNCTION_TYPE(type->target, type->more.params, type->mode, type->attributes & ~FF_NEAR | FF_FAR);
                flags |= SYMF_FAR;
            }
        }
    }
    symbol = DECLARE_CPP_FUNCTION(GLOBAL_SCOPE, its_storage, type, CODE_SEGMENT, flags | SYMF_ASSIGNED | SYMF_IN_NEAR_SEGMENT, &w6);
    if (!symbol) {
        int depth = 0;                  /* of { } */

        for (;;) {
            if (TOKEN.kind == TOK_LBRACE)
                depth++;
            else if (TOKEN.kind == TOK_RBRACE) {
                if ((unsigned) --depth == 0) {  /* match: without the cast the value is not read back */
                    NEXT_TOKEN();
                    break;
                }
            } else if (TOKEN.kind == TOK_EOF)
                break;
            NEXT_TOKEN();
        }
        LEAVE_FUNCTION(0);
        return;
    }
    if (symbol->type->kind == TK_FUNCTION) {
        symbol->type->attributes |= type->attributes & FF_ADDED_BY_DEFINITION;
        if ((type->attributes | symbol->type->attributes) & TA_REFERENCE)
            symbol->flags |= SYMF_EXPORT;
        type = symbol->type;
    }
    symbol->type = type;
    if (is_common) {
        if (!MODEL_FAR_CODE || symbol->flags & SYMF_FAR) {
            int segment = DEFAULT_CODE_SEGMENT;

            if (symbol->flags & SYMF_FAR)
                segment |= 0x8000;
            segment = DEFINE_COMMON_SEGMENT(COMMON_SEGMENTS + COMMON_BY_NAME, segment, 2, KEEP_TEXT(LINKER_NAME(symbol)));
            symbol->flags |= SYMF_COMMON;
            symbol->segment = segment;
            symbol->value = COMMON_SEGMENTS;
            COMMON_SEGMENTS++;
        }
    } else
        symbol->flags &= ~SYMF_COMMON;
    function_flags = symbol->storage == SC_MEMBER ? AS_MEMBER(symbol)->flags : AS_FUNCTION(symbol)->flags;
    if (storage == SC_INLINE) {
        LEAVE_SCOPE();
        if (symbol->storage == SC_MEMBER && !(function_flags & FNF_INLINE) && symbol->flags & SYMF_USED)
            REPORT_ERROR(MSG_INLINE_AFTER_USE);
        KEEP_INLINE_BODY(symbol);
        READ_INLINE_BODY(symbol);
        if (TOKEN.kind == TOK_RBRACE) {
            NEXT_TOKEN();
            return;
        }
        return;
    }
    if (function_flags & FNF_INLINE) {
        if (symbol->storage == SC_MEMBER)
            AS_MEMBER(symbol)->flags &= ~FNF_INLINE;
        else
            AS_FUNCTION(symbol)->flags &= ~FNF_INLINE;
    }
    if (symbol->storage == SC_EXTERN)
        symbol->storage = its_storage;
    FUNCTION_STATE.file = DECLARATION_FILE;
    FUNCTION_STATE.line = DECLARATION_LINE;
    FUNCTION_STATE.position = DECLARATION_POSITION;
    if (!type->more.params && OLD_STYLE_PARAMS) {
        while (TOKEN.kind && TOKEN.kind != TOK_LBRACE) {
            if (TOKEN_IS_TYPE_START(TOKEN.kind)) {
                TYPE base = PARSE_DECL_SPECIFIERS();

                if (!base)
                    continue;
                if (DECL_STORAGE == 0)
                    DECL_STORAGE = SC_PARAM;
                else if (DECL_STORAGE != SC_DECL_REGISTER && DECL_STORAGE != SC_TYPEDEF) {
                    REPORT_ERROR(MSG_STORAGE_NOT_ALLOWED, (char far *) STORAGE_TEXTS[DECL_STORAGE]);
                    DECL_STORAGE = SC_PARAM;
                }
                if (TOKEN.kind != TOK_SEMICOLON && !PARSE_OLD_PARAMETERS(DECL_STORAGE, base)) {
                    LEAVE_SCOPE();
                    return;
                }
            } else {
                REPORT_AND_SKIP(MSG_DECLARATION_EXPECTED);
                if (TOKEN.kind == TOK_RBRACE) {
                    UNREAD_TOKEN();
                    break;
                }
            }
            NEXT_TOKEN();
        }
        DEFAULT_PARAMETER_TYPES(params = OLD_STYLE_PARAMS);
        if ((symbol->type->attributes & FF_NO_PROTOTYPE) == 0)
            CHECK_OLD_PARAMETERS(symbol, symbol->type->more.params, params);
    } else
        params = type->more.params;
    ENTER_FUNCTION(1, symbol, params);
    READ_FUNCTION_BODY();
}
