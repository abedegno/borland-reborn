/* segment: 12 at 0000 */
/* in BCC: 38 at 0000 */
/* opts: -B -b- */
/* CDECLR.C: declarators. One is read into a list of its parts first, with the part that is farthest from the name at the front.
   BIND_DECLARATOR then goes along the list and makes the type. */
#define CDECLR_C
#include "TREES.H"
#include "CPP.H"
#include "MEMORY.H"
#include "OPTIONS.H"
#include "DIAG.H"
#include "TOKEN.H"
#include "INPUT.H"
#include "DECL.H"
#include "EXPRPARS.H"

/* with -b- an enumeration is a byte, and a local variable of it has a word for itself */
enum StorageClass { STORAGE_NONE = 0, STORAGE_LAST = SC_INLINE };

#define TEXT_ARRAY_BOUNDS 0x0E          /* for GET_TEXT */

struct Declaration LAST_DECLARATION;
struct Declaration DECLARATION;
EXPR NEW_ARRAY_COUNT;                   /* after new: how many elements */
byte DECLARATOR_CONTEXT;                /* IN_NEW, IN_NEW_BARE or something else */
DECLARATOR UNUSED_DECLARATORS;          /* to be used again */
extern int PARAMETER_DEPTH;
extern struct Param far *OLD_STYLE_PARAMS;
extern void far *TOKEN_SCOPE;

static DECLARATOR far pascal PARSE_DECLARATOR_TREE(int names_allowed, int level);
static struct Param far *near pascal PARSE_PARAMETERS(int names_allowed);

/* copies a struct Declaration; segment is the one of to, and from is in DS */
#define COPY_DECLARATION(segment, to, from)                                 \
    _ES = _AX = segment; _SI = (unsigned) &from; _DI = (unsigned) &to;      \
    _CX = sizeof(struct Declaration) / 2; asm rep movsw

void far pascal INIT_DECLARATIONS(void)
{
    UNUSED_DECLARATORS = 0;
}

void far pascal FREE_DECLARATIONS(void)
{
    DECLARATOR declarator;

    while (UNUSED_DECLARATORS) {
        declarator = UNUSED_DECLARATORS;
        UNUSED_DECLARATORS = UNUSED_DECLARATORS->inner;
        HEAP_FREE(declarator);
    }
}

static DECLARATOR near pascal NEW_DECLARATOR(int kind, long count, DECLARATOR inner, void far *extra, byte flags,
                                             struct Modifiers modifiers)
{
    DECLARATOR declarator;

    if (UNUSED_DECLARATORS) {
        declarator = UNUSED_DECLARATORS;
        UNUSED_DECLARATORS = declarator->inner;
    } else
        declarator = HEAP_ALLOC(sizeof(struct Declarator));
    declarator->kind = kind;
    declarator->flags = flags;
    declarator->count = count;
    declarator->modifiers = modifiers;
    declarator->extra = extra;
    declarator->inner = inner;
    declarator->w13 = 0;
    return declarator;                  /* bug: this_qualifiers is not cleared */
}

/* the type that the declarator makes of the one before it */
TYPE far pascal BIND_DECLARATOR(DECLARATOR declarator, TYPE type)
{
    DECLARATOR inner;
    int convention;

    LAST_DECLARATION.convention = LAST_DECLARATION.distance = LAST_DECLARATION.mark = 0;
    while (declarator) {
        inner = declarator->inner;
        if (declarator->kind == TK_ARRAY) {
            TYPE element;

            if (type->kind == TK_FUNCTION || type->kind == TK_VOID)
                REPORT_ERROR(MSG_TYPE_NOT_ALLOWED);
            else if (type->kind == TK_ARRAY && type->more.count == 0)
                REPORT_ERROR(MSG_SIZE_UNKNOWN);
            if (type->kind == TK_ARRAY && type->attributes & TA_HUGE_ARRAY)
                declarator->flags = TA_HUGE_ARRAY;
            else if (CPLUSPLUS && declarator->flags & TA_HUGE_ARRAY) {
                for (element = type; element->kind == TK_ARRAY; element = element->target)
                    ;
                if (element->kind == TK_STRUCT && !(AS_STRUCT(element)->flags & STF_HUGE)) {
                    REPORT_ERROR(MSG_CONFLICTING_MODIFIERS);
                    declarator->flags &= ~TA_HUGE_ARRAY;
                }
            }
            type = NEW_ARRAY_TYPE(declarator->count, type, declarator->flags);
        } else if (declarator->kind == TK_FUNCTION) {
            int distance;
            int flags;

            distance = declarator->modifiers.distance;
            convention = declarator->modifiers.convention;
            if (inner) {
                /* in "int far f()" the modifiers stand with the name, but belong to the function */
                if (distance == 0)
                    distance = inner->modifiers.distance;
                if (declarator->modifiers.flags == 0) {
                    declarator->modifiers.flags = inner->modifiers.flags;
                    inner->modifiers.flags = 0;
                }
                if (inner->kind == TK_NEAR_PTR) {
                    if (inner->modifiers.distance == 0)
                        inner->modifiers.distance = distance;
                } else {
                    if (inner->modifiers.distance != distance)
                        REPORT_ERROR(MSG_CONFLICTING_MODIFIERS);
                    inner->modifiers.distance = 0;
                }
                if (convention == 0)
                    convention = inner->modifiers.convention;
                inner->modifiers.convention = 0;
            }
            DECL_QUALIFIERS = 0;
            flags = declarator->flags | declarator->modifiers.flags;
            switch (distance) {
            case DIST_NEAR:
                flags |= FF_NEAR;
                break;
            case DIST_FAR:
                flags |= FF_FAR;
                break;
            case DIST_HUGE:
                flags |= FF_FAR_GIVEN;
                break;
            }
            LAST_DECLARATION.mark = declarator->count;
            type = MAKE_FUNCTION_TYPE(type, declarator->extra, convention, flags);
        } else if (declarator->kind == TK_NEAR_PTR) {
            int qualifiers;

            if (inner && inner->kind == 0 && inner->modifiers.convention == 0) {
                inner->modifiers.convention = declarator->modifiers.convention;
                declarator->modifiers.convention = 0;
            }
            if (declarator->modifiers.convention || declarator->modifiers.flags)
                REPORT_ERROR(MSG_CONFLICTING_MODIFIERS);
            qualifiers = DECL_QUALIFIERS;
            DECL_QUALIFIERS = declarator->flags;
            if (DECL_QUALIFIERS & TA_REFERENCE) {
                qualifiers |= TA_REFERENCE;
                DECL_QUALIFIERS -= TA_REFERENCE;
                if (type->kind == TK_VOID)
                    REPORT_ERROR(MSG_REFERENCE_TO_VOID);
                if (KIND_FLAGS[type->kind] & KF_POINTER && type->attributes & TA_REFERENCE)
                    REPORT_ERROR(MSG_POINTER_TO_REFERENCE);
                if (inner) {
                    if (inner->kind == TK_ARRAY)
                        REPORT_ERROR(MSG_ARRAY_OF_REFERENCES);
                    if (inner->kind == TK_NEAR_PTR)
                        REPORT_ERROR(MSG_POINTER_TO_REFERENCE);
                }
            }
            if (declarator->count == 0)
                type = MAKE_POINTER_TYPE(type, qualifiers, declarator->extra, declarator->modifiers.distance);
        } else {
            LAST_DECLARATION.convention = declarator->modifiers.convention;
            if (declarator->modifiers.distance == DIST_FAR || declarator->modifiers.distance == DIST_HUGE)
                LAST_DECLARATION.distance = DIST_FAR;
            else if (declarator->modifiers.distance == DIST_NEAR)
                LAST_DECLARATION.distance = DIST_NEAR;
        }
        declarator->inner = UNUSED_DECLARATORS;
        UNUSED_DECLARATORS = declarator;
        declarator = inner;
    }
    return type;
}

/* a declarator with a name. names_allowed: a function can have a list of names instead of a prototype */
DECLARATOR far pascal PARSE_DECLARATOR(int names_allowed, byte context)
{
    DECLARATOR declarator;

    DECLARATOR_CONTEXT = context;
    declarator = PARSE_DECLARATOR_TREE(names_allowed, 1);
    DECLARATOR_CONTEXT = 0;
    COPY_DECLARATION(_DS, LAST_DECLARATION, DECLARATION);
    return declarator;
}

/* one without a name */
DECLARATOR far pascal PARSE_ABSTRACT_DECLARATOR(byte context)
{
    DECLARATOR declarator;

    DECLARATOR_CONTEXT = context;
    declarator = PARSE_DECLARATOR_TREE(0, -1);
    DECLARATOR_CONTEXT = 0;
    LAST_DECLARATION = DECLARATION;
    return declarator;
}

/* the same for a cast or sizeof */
DECLARATOR far pascal PARSE_TYPE_NAME_DECLARATOR(void)
{
    DECLARATOR_CONTEXT = 0;
    return PARSE_DECLARATOR_TREE(0, -1);
}

/* level: 1 there must be a name, 0 there can be one, -1 there is none. Returns 0 after a mistake. */
static DECLARATOR far pascal PARSE_DECLARATOR_TREE(int names_allowed, int level)
{
    int huge_array, dimensions;
    struct Modifiers modifiers;
    DECLARATOR declarator;
    int flags;
    void far *base;

    if (_SP < STACK_LIMIT)
        REPORT_FATAL(MSG_OUT_OF_MEMORY);
    modifiers = DECL_MODIFIERS;
    if (TOKEN_FLAGS[TOKEN.kind] & TF_MODIFIER)
        modifiers = PARSE_TYPE_MODIFIERS();
    DECL_MODIFIERS.distance = DECL_MODIFIERS.convention = DECL_MODIFIERS.flags = 0;
    flags = 0;
    if (TOKEN.kind == TOK_STAR) {
        NEXT_TOKEN();
        for (;; NEXT_TOKEN()) {
            switch (TOKEN.kind) {
            case TOK_CONST:
                if (flags & TA_CONST)
                    REPORT_ERROR(MSG_CONFLICTING_MODIFIERS);
                flags |= TA_CONST;
                continue;
            case TOK_VOLATILE:
                if (flags & TA_VOLATILE)
                    REPORT_ERROR(MSG_CONFLICTING_MODIFIERS);
                flags |= TA_VOLATILE;
                continue;
            }
            break;
        }
        if (TOKEN.kind == TOK_STRING) {
            base = READ_BASE_NAME();
            NEXT_TOKEN();
        } else
            base = 0;
        declarator = PARSE_DECLARATOR_TREE(names_allowed, level);
        if (declarator == 0)
            return 0;
        return NEW_DECLARATOR(TK_NEAR_PTR, 0L, declarator, base, flags, modifiers);
    }
    DECLARATION.name = 0;
    if (TOKEN.kind == TOK_LPAREN) {
        if (DECLARATOR_CONTEXT == IN_NEW_BARE)
            return NEW_DECLARATOR(0, 0L, 0, 0, 0, modifiers);
        NEXT_TOKEN();
        if (TOKEN.kind != TOK_RPAREN) {
            declarator = PARSE_DECLARATOR_TREE(names_allowed, level);
            if (declarator == 0)
                return 0;
            if (TOKEN.kind != TOK_RPAREN) {
                REPORT_AND_SKIP(MSG_PARENTHESIS_EXPECTED);
                return 0;
            }
        } else if (level <= 0) {
            declarator = NEW_DECLARATOR(TK_FUNCTION, 0L, 0, 0, 0, modifiers);
            modifiers.convention = 0;
            modifiers.distance = 0;
        } else {
            REPORT_AND_SKIP(MSG_BAD_DECLARATION_END);
            return 0;
        }
        NEXT_TOKEN();
    } else if (TOKEN.kind == TOK_IDENT && level >= 0) {
        DECLARATION.name = TOKEN.value.name;
        DECLARATION.line = TOKEN.line;
        DECLARATION.file = TOKEN.file;
        DECLARATION.scope = TOKEN_SCOPE;
        NEXT_TOKEN();
        declarator = NEW_DECLARATOR(0, 0L, 0, 0, 0, modifiers);
    } else if (CPLUSPLUS && level >= 0) {
        if (level > 0) {
            REPORT_AND_SKIP(MSG_BAD_DECLARATION_END);
            return 0;
        } else
            declarator = NEW_DECLARATOR(0, 0L, 0, 0, 0, modifiers);
    } else {
        if (level > 0) {
            REPORT_AND_SKIP(MSG_BAD_DECLARATION_END);
            return 0;
        } else
            declarator = NEW_DECLARATOR(0, 0L, 0, 0, 0, modifiers);
    }
    MESSAGE_LINE = TOKEN.line;
    if (TOKEN.kind != TOK_LPAREN && TOKEN.kind != TOK_LBRACKET) {
        if (modifiers.distance && modifiers.distance < DIST_NEAR)
            REPORT_ERROR(MSG_CONFLICTING_MODIFIERS);
        return declarator;
    }
    huge_array = dimensions = 0;
    do {
        if (TOKEN.kind == TOK_LPAREN) {
            enum ParamList list_kind;
            struct Param far *params;
            int function_flags;
            int mark;
            int qualifiers;
            enum StorageClass storage;
            int is_pointer, this_qualifiers;
            struct Declaration saved;

            NEXT_TOKEN();
            COPY_DECLARATION(_SS, saved, DECLARATION);
            qualifiers = DECL_QUALIFIERS;
            storage = DECL_STORAGE;
            PARAMETER_DEPTH--;
            params = PARSE_PARAMETERS(names_allowed);
            PARAMETER_DEPTH++;
            DECL_STORAGE = storage;
            DECL_QUALIFIERS = qualifiers;
            list_kind = DECLARATION.param_list;
            mark = DECLARATION.mark;
            COPY_DECLARATION(_DS, DECLARATION, saved);
            NEXT_TOKEN();
            if (CPLUSPLUS) {
                is_pointer = declarator && declarator->kind == TK_NEAR_PTR && declarator->count;
                if (PARAMETER_DEPTH == 1 || is_pointer) {
                    this_qualifiers = 0;
                    if (list_kind == PARAMS_PROTOTYPE) {
                        for (;;) {
                            if (TOKEN.kind == TOK_CONST)
                                this_qualifiers |= TA_CONST;
                            else if (TOKEN.kind == TOK_VOLATILE)
                                this_qualifiers |= TA_VOLATILE;
                            else
                                break;
                            NEXT_TOKEN();
                        }
                    }
                    if (is_pointer)
                        declarator->this_qualifiers |= this_qualifiers;
                    else
                        DECLARATION.this_qualifiers = this_qualifiers;
                }
            }
            if (list_kind == PARAMS_WRONG)
                return 0;
            function_flags = 0;
            if (list_kind == PARAMS_NONE) {
                names_allowed = 0;
                params = 0;
                function_flags = FF_NO_PROTOTYPE;
            } else if (list_kind == PARAMS_ELLIPSIS) {
                if (modifiers.convention == CONV_PASCAL || modifiers.convention == CONV_FASTCALL)
                    REPORT_ERROR(MSG_CONFLICTING_MODIFIERS);
                else if (modifiers.convention == 0)
                    modifiers.convention = CONV_CDECL;
                function_flags = FF_ELLIPSIS;
            }
            declarator = NEW_DECLARATOR(TK_FUNCTION, mark, declarator, params, function_flags, modifiers);
        } else {
            long count;
            NAME name;
            void far *qualifier;
            int constant;

            if (modifiers.distance == DIST_HUGE) {
                modifiers.distance = DIST_FAR;
                huge_array = 1;
            } else if (modifiers.distance && modifiers.distance != DIST_NEAR && modifiers.distance != DIST_FAR)
                REPORT_ERROR(MSG_CONFLICTING_MODIFIERS);
            NEXT_TOKEN();
            count = 0;
            if (TOKEN.kind != TOK_RBRACKET) {
                /* there can be a cast or sizeof in the expression, with a declarator of its own */
                if (dimensions == 0 && (DECLARATOR_CONTEXT == IN_NEW || DECLARATOR_CONTEXT == IN_NEW_BARE)) {
                    name = DECLARATION.name;
                    qualifier = DECLARATION.qualifier;
                    NEW_ARRAY_COUNT = PARSE_EXPRESSION(EXPR_ANY);
                    DECLARATION.name = name;
                    DECLARATION.qualifier = qualifier;
                    NEW_ARRAY_COUNT = SIMPLIFY_EXPRESSION(NEW_ARRAY_COUNT);
                    count = 1;
                } else {
                    name = DECLARATION.name;
                    qualifier = DECLARATION.qualifier;
                    constant = PARSE_CONSTANT_EXPR(CONST_ARRAY_SIZE, &count);
                    DECLARATION.name = name;
                    DECLARATION.qualifier = qualifier;
                    if (count <= 0) {
                        REPORT_ERROR(MSG_ARRAY_NEEDS_ELEMENT);
                        count = 1;
                    }
                    if (!constant) {
                        if (TOKEN.kind == TOK_RBRACKET)
                            NEXT_TOKEN();
                        return 0;
                    }
                }
                if (TOKEN.kind != TOK_RBRACKET) {
                    REPORT_TEXT_AND_SKIP(MSG_MISSING_BRACKET, GET_TEXT(TEXT_ARRAY_BOUNDS));
                    return 0;
                }
            }
            dimensions++;
            declarator = NEW_DECLARATOR(TK_ARRAY, count, declarator, 0, huge_array, modifiers);
            NEXT_TOKEN();
        }
        MESSAGE_LINE = TOKEN.line;
    } while (TOKEN.kind == TOK_LPAREN || TOKEN.kind == TOK_LBRACKET);
    return declarator;
}

/* what stands between the parentheses, up to ) itself. DECLARATION.param_list says what was there. The types are only checked:
   CPP makes no list of them. */
static struct Param far *near pascal PARSE_PARAMETERS(int names_allowed)
{
    struct Param far *params, far *last;
    DECLARATOR declarator;
    TYPE type;
    NAME name;
    int next;

    DECLARATION.mark = 0;
    if (TOKEN.kind == TOK_RPAREN) {
        DECLARATION.param_list = CPLUSPLUS ? PARAMS_PROTOTYPE : PARAMS_NONE;
        return 0;
    }
    params = last = 0;
    if (TOKEN_IS_TYPE_START(TOKEN.kind) || TOKEN.kind == TOK_ELLIPSIS && CPLUSPLUS) {
types:
        for (;;) {
            if (TOKEN.kind == TOK_ELLIPSIS && CPLUSPLUS) {
                NEXT_TOKEN();
                DECLARATION.param_list = PARAMS_ELLIPSIS;
                break;
            }
            type = PARSE_DECL_SPECIFIERS();
            if (type == 0) {
                DECLARATION.param_list = PARAMS_WRONG;
                return 0;
            }
            if (DECL_STORAGE != SC_DECL_REGISTER) {
                if (DECL_STORAGE && (DECL_STORAGE != SC_AUTO || !CPLUSPLUS))
                    REPORT_ERROR(MSG_STORAGE_NOT_ALLOWED, (char far *) STORAGE_TEXTS[DECL_STORAGE]);
                DECL_STORAGE = SC_PARAM;
            }
            name = 0;
            if (TOKEN.kind != TOK_COMMA && TOKEN.kind != TOK_RPAREN && TOKEN.kind != TOK_ASSIGN) {
                declarator = PARSE_DECLARATOR_TREE(0, 0);
                if (declarator == 0) {
                    DECLARATION.param_list = PARAMS_WRONG;
                    return 0;
                }
                type = BIND_DECLARATOR(declarator, type);
                name = DECLARATION.name;
                if (DECLARATION.qualifier && CPLUSPLUS && name)
                    REPORT_NAME_ERROR(MSG_NAME_WITH_QUALIFIER, DECLARATION.name);
            }
            if (TOKEN.kind != TOK_COMMA) {
                if (TOKEN.kind == TOK_ELLIPSIS && CPLUSPLUS) {
                    NEXT_TOKEN();
                    DECLARATION.param_list = PARAMS_ELLIPSIS;
                } else
                    DECLARATION.param_list = PARAMS_PROTOTYPE;
                break;
            }
            if (NEXT_TOKEN() == TOK_ELLIPSIS) {
                NEXT_TOKEN();
                DECLARATION.param_list = PARAMS_ELLIPSIS;
                break;
            }
            if (!TOKEN_IS_TYPE_START(TOKEN.kind)) {
                REPORT_AND_SKIP(TOKEN.kind == TOK_RPAREN ? MSG_DECLARATION_EXPECTED : MSG_PARENTHESIS_EXPECTED);
                DECLARATION.param_list = PARAMS_WRONG;
                return 0;
            }
        }
        if (TOKEN.kind != TOK_RPAREN) {
            REPORT_AND_SKIP(MSG_PARENTHESIS_EXPECTED);
            DECLARATION.param_list = PARAMS_WRONG;
            return 0;
        }
        return params;
    }
    if (TOKEN.kind == TOK_IDENT) {
        next = PEEK_TOKEN();
        if (next != TOK_COMMA && next != TOK_RPAREN) {  /* a misspelt type, and then the name */
            REPORT_NAME_ERROR(MSG_NOT_A_PARAMETER, TOKEN.value.name);
            NEXT_TOKEN();
            goto types;
        }
    }
    if (!names_allowed) {
        REPORT_AND_SKIP(MSG_NAMES_ONLY_WITH_BODY);
        DECLARATION.param_list = PARAMS_WRONG;
        return 0;
    }
    if (CPLUSPLUS)
        REPORT_WARNING(MSG_OLD_STYLE_FUNCTION);
    for (;;) {
        if (TOKEN.kind != TOK_IDENT) {
            REPORT_AND_SKIP(MSG_PARENTHESIS_EXPECTED);
            DECLARATION.param_list = PARAMS_WRONG;
            return 0;
        }
        if (NEXT_TOKEN() == TOK_RPAREN)
            break;
        if (TOKEN.kind == TOK_COMMA)
            NEXT_TOKEN();
        else {
            REPORT_AND_SKIP(MSG_COMMA_EXPECTED);
            DECLARATION.param_list = PARAMS_WRONG;
            return 0;
        }
    }
    OLD_STYLE_PARAMS = params;
    DECLARATION.param_list = PARAMS_NONE;
    return 0;
}
