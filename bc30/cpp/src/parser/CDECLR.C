/* segment: 12 at 0000 */
/* in BCC: 38 at 0000 */
/* in the IDE: 166 at 0000 */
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
#ifdef BCC
#include "TYPES.H"
#include "COMPILER.H"
#include "CPPEXPR.H"
#endif

/* with -b- an enumeration is a byte, and a local variable of it has a word for itself */
enum StorageClass { STORAGE_NONE = 0, STORAGE_LAST = SC_INLINE };

#ifdef BCC
enum ThisDistance { THIS_NEAR = DIST_NEAR, THIS_FAR = DIST_FAR };
enum Context { LAST_CONTEXT = AFTER_CONVERSION };
enum Bases { LAST_BASES = BASES_VIRTUAL };      /* BASES_... */
#endif

#define TEXT_ARRAY_BOUNDS TEXT_NUMBER(0x0E) /* for GET_TEXT */

struct Declaration LAST_DECLARATION;
struct Declaration DECLARATION;
EXPR NEW_ARRAY_COUNT;                   /* after new: how many elements */
byte DECLARATOR_CONTEXT;                /* IN_NEW, IN_NEW_BARE or something else */
DECLARATOR UNUSED_DECLARATORS;          /* to be used again */
extern int PARAMETER_DEPTH;
extern struct Param far *OLD_STYLE_PARAMS;
extern unsigned long LINE_POSITION;

#ifdef BCC                              /* OPNAMES.C calls it, too */
#define SHARED_WITH_CPLUSPLUS
#else
#define SHARED_WITH_CPLUSPLUS static
#endif
SHARED_WITH_CPLUSPLUS DECLARATOR far pascal PARSE_DECLARATOR_TREE(int names_allowed, int level);
static struct Param far *near pascal PARSE_PARAMETERS(int names_allowed);
#ifdef BCC
static struct Param far *near pascal ADD_PARAMETER(struct Param far *params, struct Param far *_ss *last, NAME name, TYPE type,
                                                   int qualifiers);
#endif

/* in ANSI C and C++ the names of a prototype have a scope of their own */
#ifdef BCC
#define LEAVE_PROTOTYPE_SCOPE() if (in_scope) LEAVE_SCOPE()
#else
#define LEAVE_PROTOTYPE_SCOPE()
#endif

/* copies a struct Declaration; segment is the one of to, and from is in DS */
#define COPY_DECLARATION(segment, to, from)                                 \
    _ES = _AX = segment; _SI = (unsigned) &from; _DI = (unsigned) &to;      \
    _CX = sizeof(struct Declaration) / 2; asm rep movsw
/* and to and from a local variable */
#define SAVE_DECLARATION(to)                                                \
    _ES = _AX = _SS; _SI = (unsigned) &DECLARATION; asm lea di, to;         \
    _CX = sizeof(struct Declaration) / 2; asm rep movsw
#define RESTORE_DECLARATION(from)                                           \
    _ES = _AX = _DS; asm lea si, from; _DI = (unsigned) &DECLARATION;       \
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
#ifdef BCC
    int flags;
#endif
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
                if (element->kind == TK_STRUCT && !(AS_STRUCT(element)->flags & STF_FAR_THIS)) {
                    REPORT_ERROR(MSG_CONFLICTING_MODIFIERS);
                    declarator->flags &= ~TA_HUGE_ARRAY;
                }
            }
            type = NEW_ARRAY_TYPE(declarator->count, type, declarator->flags);
        } else if (declarator->kind == TK_FUNCTION) {
            int distance;
#ifndef BCC
            int flags;
#endif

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
#ifdef BCC
            if (type->kind == TK_STRUCT) {
                if (CPLUSPLUS && AS_STRUCT(type)->flags & STF_ABSTRACT)
                    REPORT_ERROR(MSG_ABSTRACT_CLASS, (char far *) SPELL_STRUCT(type));
                else if (AS_STRUCT(type)->size == 0 && CPLUSPLUS && type == CLASS_BEING_DEFINED)
                    CLASS_IN_ITS_FUNCTIONS = 1;
            }
#endif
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
#ifdef BCC
            else {                      /* a pointer to a member */
                TYPE owner;
                int this_qualifiers;
                enum Bases bases;
                int distance;
                TYPE this_type;
                int warn;

                owner = declarator->owner;
                this_qualifiers = declarator->this_qualifiers;
                if (type->kind == TK_FUNCTION) {
                    if (declarator->owner->kind == TK_STRUCT)
                        distance = AS_STRUCT(declarator->owner)->flags & (STF_FAR_THIS | STF_FAR_OBJECT) ? THIS_FAR : THIS_NEAR;
                    else
                        distance = MODEL_FAR_DATA || DS_IS_NOT_SS ? THIS_FAR : THIS_NEAR;
                    this_type = MAKE_POINTER_TYPE(declarator->owner, this_qualifiers & 3, 0, distance);
                    ADD_FIRST_PARAMETER(type, KEYWORDS[TOK_THIS], this_type);
                    switch (declarator->modifiers.distance) {
                    case 0:
                        if (MODEL_FAR_CODE)
                            this_qualifiers |= MPF_FAR;
                        break;
                    case DIST_FAR:
                        this_qualifiers |= MPF_FAR;
                        break;
                    case DIST_NEAR:
                        break;
                    default:
                        REPORT_ERROR(MSG_CONFLICTING_MODIFIERS);
                    }
                } else if (declarator->modifiers.distance)
                    REPORT_ERROR(MSG_CONFLICTING_MODIFIERS);
                warn = 0;
                bases = MEMBER_POINTERS;
                if (bases == 0) {
                    if (AS_STRUCT(owner)->size) {
                        if (AS_STRUCT(owner)->flags & STF_VIRTUAL_BASES)
                            bases = BASES_VIRTUAL;
                        else if (HAS_SEVERAL_BASES(owner))
                            bases = BASES_MULTIPLE;
                        else
                            bases = BASES_SINGLE;
                    } else {
                        bases = BASES_VIRTUAL;
                        warn = 1;
                    }
                }
                if (type->kind != TK_FUNCTION && bases == BASES_MULTIPLE)
                    bases = BASES_SINGLE;
                type = NEW_MEMBER_PTR_TYPE(type, owner, bases, this_qualifiers);
                if (warn)
                    REPORT_WARNING(MSG_MAXIMUM_PRECISION, (char far *) SPELL_TYPE(type, 0));
            }
#endif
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

#ifdef BCC
/* the parameters of a function whose name has been read: an operator for a type */
DECLARATOR far pascal PARSE_CONVERSION_PARAMETERS(void)
{
    DECLARATOR declarator;

    DECLARATOR_CONTEXT = AFTER_CONVERSION;
    declarator = PARSE_DECLARATOR_TREE(0, -1);
    DECLARATOR_CONTEXT = 0;
    LAST_DECLARATION = DECLARATION;
    return declarator;
}

/* the type that a declarator makes of this one, and its name when it has one: a parameter of a template */
TYPE far pascal PARSE_TEMPLATE_PARAMETER(TYPE type, NAME _ss *name)
{
    DECLARATOR declarator;

    DECLARATOR_CONTEXT = 0;
    declarator = PARSE_DECLARATOR_TREE(0, 0);
    if (declarator == 0)
        return 0;
    *name = DECLARATION.name;
    return BIND_DECLARATOR(declarator, type);
}
#endif

/* level: 1 there must be a name, 0 there can be one, -1 there is none. Returns 0 after a mistake. */
SHARED_WITH_CPLUSPLUS DECLARATOR far pascal PARSE_DECLARATOR_TREE(int names_allowed, int level)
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
#ifdef BCC
pointer:
#endif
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
#ifdef BCC
    if (CPLUSPLUS) {
        if (DECLARATOR_CONTEXT == AFTER_CONVERSION) {
            DECLARATOR_CONTEXT = 0;
            DECLARATION.qualifier = 0;
            declarator = NEW_DECLARATOR(0, 0L, 0, 0, 0, modifiers);
            goto parameters;
        }
        if (TOKEN.kind == TOK_AMPERSAND) {
            flags = TA_REFERENCE;
            goto pointer;
        }
        if (DECLARATOR_CONTEXT == IN_CONVERSION)
            return NEW_DECLARATOR(0, 0L, 0, 0, 0, modifiers);
        DECLARATION.qualifier = 0;
        DECLARATION.name_kind = NAME_ORDINARY;
        if (TOKEN.kind == TOK_QUALIFIED_IDENT || TOKEN.kind == TOK_IDENT) {
            int next;

            next = PEEK_TOKEN();
            if (next == TOK_LT) {
                SYMBOL symbol, expanded;
                struct Token first;

                symbol = TOKEN.kind == TOK_QUALIFIED_IDENT ? TOKEN.value.qualified.symbol : FIND_SYMBOL(TOKEN.value.name, 0);
                if (symbol && symbol->storage == SC_TEMPLATE) {
                    expanded = EXPAND_TEMPLATE(symbol, 1, 0);
                    if (expanded == 0)
                        return 0;
                    TOKEN.value.qualified.owner = expanded->type;
                    next = PEEK_TOKEN();
                    if (next == TOK_SCOPE) {
                        first = TOKEN;
                        NEXT_TOKEN();
                        NEXT_TOKEN();
                        first.value.name = TOKEN.value.name;
                        first.value.qualified.kind = TOKEN.kind;
                        TOKEN = first;
                    }
                }
            }
            if (TOKEN.kind == TOK_QUALIFIED_IDENT || next == TOK_SCOPE) {
                PARSE_QUALIFIED_NAME(0);
                if (TOKEN.value.qualified.kind == TOK_STAR) {
                    TYPE owner;
                    int qualifiers;
                    DECLARATOR member_pointer;
                    int qualifier;

                    owner = TOKEN.value.qualified.owner;
                    NEXT_TOKEN();
                    qualifiers = 0;
                    for (;;) {
                        if (TOKEN.kind == TOK_CONST)
                            qualifier = TA_CONST;
                        else if (TOKEN.kind == TOK_VOLATILE)
                            qualifier = TA_VOLATILE;
                        else
                            break;
                        if (qualifiers & qualifier)
                            REPORT_ERROR(MSG_CONFLICTING_MODIFIERS);
                        qualifiers |= qualifier;
                        NEXT_TOKEN();
                    }
                    declarator = PARSE_DECLARATOR_TREE(names_allowed, level);
                    if (declarator == 0)
                        return 0;
                    member_pointer = NEW_DECLARATOR(TK_NEAR_PTR, 1L, declarator, 0, qualifiers, modifiers);
                    member_pointer->owner = owner;
                    member_pointer->this_qualifiers = 0;
                    return member_pointer;
                }
                DECLARATION.qualifier = TOKEN.value.qualified.owner;
                if (TOKEN.value.qualified.kind == TOK_EOF) {
                    REPORT_AND_SKIP(0);
                    return 0;
                }
                TOKEN.kind = TOKEN.value.qualified.kind;
                if (TOKEN.kind == TOK_IDENT && TOKEN.value.name == CONSTRUCTOR_NAME)
                    DECLARATION.name_kind = NAME_CONSTRUCTOR;
            }
        }
    }
#endif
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
        DECLARATION.position = LINE_POSITION;
        NEXT_TOKEN();
        declarator = NEW_DECLARATOR(0, 0L, 0, 0, 0, modifiers);
    } else if (CPLUSPLUS && level >= 0) {
#ifdef BCC
        if (TOKEN.kind == TOK_OPERATOR) {
            if (!PARSE_OPERATOR_NAME())
                return 0;
        } else if (TOKEN.kind == TOK_TILDE) {
            if (!PARSE_DESTRUCTOR_NAME(0))
                return 0;
        } else if (level > 0) {
            REPORT_AND_SKIP(MSG_BAD_DECLARATION_END);
            return 0;
        }
        declarator = NEW_DECLARATOR(0, 0L, 0, 0, 0, modifiers);
#else
        if (level > 0) {
            REPORT_AND_SKIP(MSG_BAD_DECLARATION_END);
            return 0;
        } else
            declarator = NEW_DECLARATOR(0, 0L, 0, 0, 0, modifiers);
#endif
    } else {
        if (level > 0) {
            REPORT_AND_SKIP(MSG_BAD_DECLARATION_END);
            return 0;
        } else
            declarator = NEW_DECLARATOR(0, 0L, 0, 0, 0, modifiers);
    }
    MESSAGE_LINE = TOKEN.line;
    SET_MESSAGE_COLUMN();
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
#ifdef BCC
            SCOPE scope;
            TYPE owner;
#endif
            int qualifiers;
            enum StorageClass storage;
            struct Declaration saved;

#ifdef BCC
parameters:
            if (CPLUSPLUS) {
                switch (DECLARATOR_CONTEXT) {
                case IN_NEW_BARE:
                    return declarator;
                case IN_NEW:
                    break;
                case 0:
                    /* "X a(...": parameters, or the values for a constructor? */
                    if (level > 0 && DECL_TYPE && (DECL_TYPE->kind == TK_STRUCT || DECL_TYPE->kind == TK_TEMPLATE_PARAM)
                        && DECLARATION.name && DECLARATION.name_kind == NAME_ORDINARY) {
                        SCOPE outer_scope;
                        TYPE outer_class;
                        int is_list;

                        outer_scope = LOOKUP_SCOPE;
                        outer_class = LOOKUP_CLASS;
                        if (DECLARATION.qualifier) {
                            LOOKUP_CLASS = DECLARATION.qualifier;
                            LOOKUP_SCOPE = CLASS_SCOPE(DECLARATION.qualifier);
                        }
                        is_list = IS_PARAMETER_LIST();
                        if (DECLARATION.qualifier) {
                            LOOKUP_CLASS = outer_class;
                            LOOKUP_SCOPE = outer_scope;
                        }
                        if (!is_list)
                            return declarator;
                    }
                }
            }
#endif
            NEXT_TOKEN();
#ifdef BCC
            scope = LOOKUP_SCOPE;
            owner = LOOKUP_CLASS;
            if (DECLARATION.qualifier) {
                LOOKUP_CLASS = DECLARATION.qualifier;
                LOOKUP_SCOPE = CLASS_SCOPE(DECLARATION.qualifier);
            }
#endif
            SAVE_DECLARATION(saved);
            qualifiers = DECL_QUALIFIERS;
            storage = DECL_STORAGE;
            PARAMETER_DEPTH--;
            params = PARSE_PARAMETERS(names_allowed);
            PARAMETER_DEPTH++;
            DECL_STORAGE = storage;
            DECL_QUALIFIERS = qualifiers;
            list_kind = DECLARATION.param_list;
            mark = DECLARATION.mark;
            RESTORE_DECLARATION(saved);
#ifdef BCC
            if (DECLARATION.qualifier) {
                LOOKUP_CLASS = owner;
                LOOKUP_SCOPE = scope;
            }
#endif
            NEXT_TOKEN();
            if (CPLUSPLUS) {
                int is_pointer, this_qualifiers;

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
        SET_MESSAGE_COLUMN();
    } while (TOKEN.kind == TOK_LPAREN || TOKEN.kind == TOK_LBRACKET);
    return declarator;
}

#ifdef BCC
/* puts a parameter at the end of the list, and returns the list */
static struct Param far *near pascal ADD_PARAMETER(struct Param far *params, struct Param far *_ss *last, NAME name, TYPE type,
                                                   int qualifiers)
{
    struct Param far *param;

    if (name)
        for (param = params; param; param = param->next)
            if (param->name == name) {
                REPORT_MULTIPLE_DECLARATION(name);
                return param;           /* bug, only read in the code: the parameters before it are lost */
            }
    if (type) {
        if (type->kind == TK_ARRAY) {
            int distance = 0;

            if (type->attributes & TA_HUGE_ARRAY)
                distance = DIST_HUGE;
            type = MAKE_POINTER_TYPE(type->target, qualifiers & 3, 0, distance);
        } else if (type->kind == TK_FUNCTION)
            type = MAKE_POINTER_TYPE(type, 0, 0, 0);
        else if (type->kind == TK_STRUCT && CPLUSPLUS) {
            if (AS_STRUCT(type)->flags & STF_ABSTRACT)
                REPORT_ERROR(MSG_ABSTRACT_CLASS, (char far *) SPELL_STRUCT(type));
            else if (AS_STRUCT(type)->size == 0 && type == CLASS_BEING_DEFINED)
                CLASS_IN_ITS_FUNCTIONS = 1;
        }
    }
    param = KEEP_ALLOC(PARAM_RECORD_SIZE, KEEP_PARAM);
    param->wC = qualifiers & 8 ? 0xFE : 0xFF;
    param->wD = 0xFF;
    param->next = 0;
    param->name = name;
    param->type = type;
    param->qualifiers = qualifiers & 3;
    if (*last)
        (*last)->next = param;
    else
        params = param;
    *last = param;
    return params;
}
#endif

/* what stands between the parentheses, up to ) itself. DECLARATION.param_list says what was there. The types are only checked:
   CPP makes no list of them. */
static struct Param far *near pascal PARSE_PARAMETERS(int names_allowed)
{
    struct Param far *params, far *last;
#ifdef BCC
    struct Param far *declared;         /* the last one that has a symbol: default values can use the names before them */
#endif
    DECLARATOR declarator;
    TYPE type;
    NAME name;

    DECLARATION.mark = 0;
    if (TOKEN.kind == TOK_RPAREN) {
        DECLARATION.param_list = CPLUSPLUS ? PARAMS_PROTOTYPE : PARAMS_NONE;
        return 0;
    }
#ifdef BCC
    params = last = declared = 0;
#else
    params = last = 0;
#endif
    if (TOKEN_IS_TYPE_START(TOKEN.kind) || TOKEN.kind == TOK_ELLIPSIS && CPLUSPLUS) {
#ifdef BCC
        int in_scope;

types:
        in_scope = 0;
        if (LANGUAGE == LANG_ANSI || CPLUSPLUS) {
            ENTER_SCOPE(SCOPE_PROTOTYPE, CURRENT_SCOPE);
            in_scope = 1;
        }
#else
types:
#endif
        for (;;) {
            if (TOKEN.kind == TOK_ELLIPSIS && CPLUSPLUS) {
                NEXT_TOKEN();
                DECLARATION.param_list = PARAMS_ELLIPSIS;
                break;
            }
            type = PARSE_DECL_SPECIFIERS();
            if (type == 0) {
                LEAVE_PROTOTYPE_SCOPE();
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
                    LEAVE_PROTOTYPE_SCOPE();
                    DECLARATION.param_list = PARAMS_WRONG;
                    return 0;
                }
                type = BIND_DECLARATOR(declarator, type);
                name = DECLARATION.name;
                if (DECLARATION.qualifier && CPLUSPLUS && name)
                    REPORT_NAME_ERROR(MSG_NAME_WITH_QUALIFIER, name);
            }
#ifdef BCC
            if (type == BASIC_TYPES[TK_VOID]) {
                if (TOKEN.kind == TOK_RPAREN && name == 0 && params == 0) {
                    DECLARATION.param_list = PARAMS_PROTOTYPE;
                    LEAVE_PROTOTYPE_SCOPE();
                    return 0;
                }
                REPORT_ERROR(MSG_VOID_VALUE);
            }
            params = ADD_PARAMETER(params, &last, name, type, DECL_QUALIFIERS);
            if (TOKEN.kind != TOK_COMMA) {
                if (TOKEN.kind == TOK_ELLIPSIS && CPLUSPLUS) {
                    NEXT_TOKEN();
                    DECLARATION.param_list = PARAMS_ELLIPSIS;
                    break;
                }
                if (!CPLUSPLUS || TOKEN.kind != TOK_ASSIGN) {
                    DECLARATION.param_list = PARAMS_PROTOTYPE;
                    break;
                } else {
                    enum Context context;

                    NEXT_TOKEN();
                    if (declared == 0)
                        declared = params;
                    else
                        declared = declared->next;
                    for (;; declared = declared->next) {
                        NAME name;

                        name = declared->name;
                        if (name && name != BLANK_NAME)
                            DECLARE_SYMBOL(name, CURRENT_SCOPE, 0, SC_PARAM, declared->type, 0, 0);
                        if (declared == last)
                            break;
                    }
                    context = DECLARATOR_CONTEXT;
                    PARSE_DEFAULT_ARGUMENT(last);
                    DECLARATOR_CONTEXT = context;
                    DECLARATION.mark = 1;
                    if (TOKEN.kind != TOK_COMMA) {
                        DECLARATION.param_list = PARAMS_PROTOTYPE;
                        break;
                    }
                }
            }
#else
            if (TOKEN.kind != TOK_COMMA) {
                if (TOKEN.kind == TOK_ELLIPSIS && CPLUSPLUS) {
                    NEXT_TOKEN();
                    DECLARATION.param_list = PARAMS_ELLIPSIS;
                } else
                    DECLARATION.param_list = PARAMS_PROTOTYPE;
                break;
            }
#endif
            if (NEXT_TOKEN() == TOK_ELLIPSIS) {
                NEXT_TOKEN();
                DECLARATION.param_list = PARAMS_ELLIPSIS;
                break;
            }
            if (!TOKEN_IS_TYPE_START(TOKEN.kind)) {
                LEAVE_PROTOTYPE_SCOPE();
                REPORT_AND_SKIP(TOKEN.kind == TOK_RPAREN ? MSG_DECLARATION_EXPECTED : MSG_PARENTHESIS_EXPECTED);
                DECLARATION.param_list = PARAMS_WRONG;
                return 0;
            }
        }
        LEAVE_PROTOTYPE_SCOPE();
        if (TOKEN.kind != TOK_RPAREN) {
            REPORT_AND_SKIP(MSG_PARENTHESIS_EXPECTED);
            DECLARATION.param_list = PARAMS_WRONG;
            return 0;
        }
        return params;
    }
    if (TOKEN.kind == TOK_IDENT) {
        int next = PEEK_TOKEN();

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
#ifdef BCC
        params = ADD_PARAMETER(params, &last, TOKEN.value.name, 0, 0);
#endif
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
