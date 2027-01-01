/* in BCC: 39 at 052B */
/* in the IDE: 167 at 0530 */
/* opts: -b- -d */
/* CLASSDEF.C: classes. Reads the body of one with its bases, members and friends, declares functions in C++, finds what a virtual
   function overrides, and decides where everything is in an object and which functions the compiler has to make. */
#define CLASSDEF_C
#include "TREES.H"
#include "CPP.H"
#include "DIAG.H"
#include "TOKEN.H"
#include "INPUT.H"
#include "MEMORY.H"
#include "OPTIONS.H"
#include "DECL.H"
#include "TYPES.H"
#include "EXPRPARS.H"
#include "CLASSES.H"
#include "CPPFILE.H"

#define MSG_INDISTINGUISHABLE   0x13
#define MSG_NOT_IN_ANONYMOUS_UNION 0x18
#define MSG_ARROW_RESULT        0x20
#define MSG_BASE_UNDEFINED      0x21
#define MSG_CONVERSION_WITH_RESULT 0x26
#define MSG_BAD_CONSTRUCTOR     0x27
#define MSG_DELETE_PARAMETERS   0x2B
#define MSG_DELETE_RESULT       0x2C
#define MSG_BAD_FRIEND          0x38
#define MSG_NEW_PARAMETER       0x3F
#define MSG_NEW_RESULT          0x40
#define MSG_ONE_OR_NO_PARAMETERS 0x43
#define MSG_ONE_OR_TWO_PARAMETERS 0x44
#define MSG_NO_PARAMETERS       0x45
#define MSG_ONE_PARAMETER       0x46
#define MSG_TWO_PARAMETERS      0x47
#define MSG_NEEDS_CLASS_PARAMETER 0x48
#define MSG_LAST_PARAMETER_INT  0x49
#define MSG_BAD_PURE_FUNCTION   0x4E
#define MSG_QUALIFIER_NOT_CLASS 0x50
#define MSG_CONFLICTS_WITH_BASE 0x57
#define MSG_BITFIELD_INTEGRAL   0x5C
#define MSG_PURE_IN_USED_CLASS  0x5F
#define MSG_NOT_CONST_OR_VOLATILE 0x69
#define MSG_CONSTRUCTOR_WITH_RESULT 0x6B
#define MSG_BASE_HAS_DISPATCHED 0x6F
#define MSG_OTHER_DISPATCH_NUMBER 0x70
#define MSG_BASE_NOT_DISPATCHED 0x71
#define MSG_SAME_DISPATCH_NUMBER 0x72
#define MSG_DEFAULT_REDECLARED  0x75
#define MSG_DEFAULT_REDECLARED_FOR 0x76
#define MSG_FAR_FROM_HUGE       0x7E
#define MSG_FAR_FROM_NEAR       0x7F
#define MSG_HUGE_FROM_FAR       0x80
#define MSG_HUGE_FROM_NEAR      0x81
#define MSG_NEAR_FROM_FAR       0x82
#define MSG_NEAR_FROM_HUGE      0x83
#define MSG_DESTRUCTOR_WITH_RESULT 0x84
#define MSG_OTHER_LANGUAGE      0x86
#define MSG_DUPLICATE_ACCESS    0x88
#define MSG_DUPLICATE_BASE      0x89
#define MSG_BODY_ALREADY_DEFINED 0x8A
#define MSG_DUPLICATE_VIRTUAL   0x8E
#define MSG_NOT_IN_LOCAL_CLASS  0xA9
#define MSG_INITIALIZED_MEMBER  0xB7
#define MSG_NEEDS_CONSTRUCTOR   0xB8
#define MSG_MUST_BE_MEMBER      0xBD
#define MSG_NEAR_MEMBER_IN_FAR  0xBE
#define MSG_COLON_AFTER         0xC9
#define MSG_DEFAULT_MISSING     0xCD
#define MSG_DEFAULT_MISSING_AFTER 0xCE
#define MSG_QUALIFIED_ORDINARY  0xDB
#define MSG_PURE_NOT_VIRTUAL    0xDC
#define MSG_OPERATOR_WITH_DEFAULT 0xFA
#define MSG_DECLARED_OUTSIDE    0xFD
#define MSG_MAIN_OVERLOADED     0xFF
#define MSG_TWO_C_FUNCTIONS     0x100
#define MSG_STATIC_BITFIELD     0x116
#define MSG_CANNOT_BE_STATIC    0x11B
#define MSG_UNION_AS_BASE       0x138
#define MSG_UNION_WITH_BASE     0x139
#define MSG_UNION_MEMBER_WITH   0x13A
#define MSG_VIRTUAL_DATA        0x13C
#define MSG_VIRTUAL_IN_UNION    0x13D
#define MSG_EXTERNAL_AND_STATIC 0x152
#define MSG_BASE_INACCESSIBLE   0x154
#define MSG_HIDES_VIRTUAL       0x155
#define WARN_HIDES_VIRTUAL      0x13                    /* in WARNING_ENABLED */

/* for GET_TEXT */
#define TEXT_STATIC_MEMBER      4
#define TEXT_CONSTRUCTOR        5
#define TEXT_DESTRUCTOR         6
#define TEXT_A_CONSTRUCTOR      7
#define TEXT_A_DESTRUCTOR       8
#define TEXT_DISPATCH_NUMBER    9
#define TEXT_FUNCTION_WITHOUT_BODY 10
#define TEXT_CONSTANT           11
#define TEXT_REFERENCE          12

/* FuncType.attributes */
#define FF_EXPORT       0x80
#define FF_MAY_DIFFER   (FF_EXPORT | FF_NO_PROTOTYPE | 0x32)    /* in two declarations of one function */

#define INT_TYPE        BASIC_TYPES[TK_INT]
#define UINT_TYPE       BASIC_TYPES[TK_UINT]
#define ULONG_TYPE      BASIC_TYPES[TK_ULONG]
#define VOID_TYPE       BASIC_TYPES[TK_VOID]
#define IS_POINTER(type) (KIND_FLAGS[(type)->kind] & KF_POINTER)
#define ACCESS_OF(member) (AS_MEMBER(member)->flags & ACCESS_BITS)
/* the first parameter that the program passes */
#define SKIP_HIDDEN(param) while (param && param->qualifiers & PARAM_HIDDEN) param = param->next
/* a count and the byte that allows the word, which are saved together */
#define WITH_ALLOWED(count) (*(int near *) &(count))

/* with -b- an enumeration is a byte, and a local variable of it has a word for itself */
enum StorageClass { STORAGE_NONE = 0, STORAGE_LAST = SC_INLINE };
enum Language { LANGUAGE_NONE, LANGUAGE_C, LANGUAGE_CPP };

extern NAME TEMPLATE_NAME;              /* of a class that is made from a template */
extern NAME MAIN_NAME;
extern TYPE VOID_FAR_POINTER, VOID_NEAR_POINTER;

#ifdef IDE
void far pascal PARSE_DEBUG_QUALIFIED_NAME(int global);        /* the same for an expression that the debugger reads */
#endif

struct ClassState CLASS_STATE;
unsigned READING_MEMBERS;
int LOOKING_FOR_SIMILAR;                          /* FIND_SAME_FUNCTION is called for a declaration: it also looks for functions that a call
                                           cannot tell from the new one */
SYMBOL SIMILAR_FUNCTION;                /* and this is the one that it has found */
int TEMPLATE_MAY_MATCH;
/* while MAKE_VIRTUAL looks for what FUNCTION overrides */
static SYMBOL OVERRIDING;
static SYMBOL ITS_NAMESAKES;
static TYPE ITS_TYPE;
static int VIRTUAL_INDEX;               /* in the table of the first base that has a table; 0 when the function is not in it */
static int OVERRIDES;                   /* some function of some base */
/* while ADD_INDIRECT_BASES works */
static struct Base far *ALL_BASES;
static struct Base far *LAST_BASE;
static unsigned BASES_END;

static SYMBOL near pascal ADD_MEMBER(NAME name, byte space, byte storage, TYPE type, unsigned member_flags, unsigned flags);
static SYMBOL near pascal ADD_DATA_MEMBER(NAME name, TYPE type, int member_flags, int width);
static void near pascal PARSE_MEMBERS(TYPE type);
static int near pascal DECLARE_MEMBER_FUNCTION(NAME name, TYPE type, int distance, byte storage);
static void near pascal PARSE_FRIEND(TYPE type);
static void near pascal FINISH_CLASS(void);
static void near pascal ADD_ANONYMOUS_UNION(TYPE type);

/* A::B::c becomes one token, TOK_QUALIFIED_IDENT. TOKEN is A; GLOBAL: :: stands before it. A name of a type that stands alone
   becomes such a token too, and that of a template with its arguments. Where something is wrong the last part is TOK_NONE. */
void far pascal PARSE_QUALIFIED_NAME(int global)
{
    SYMBOL symbol;
    TYPE type;
    struct Expansion far *expansion;
    int next;

    if (TOKEN.kind == TOK_QUALIFIED_IDENT)
        return;
#ifdef IDE
    if (COMPILER_USE == USE_EXPRESSION) {
        PARSE_DEBUG_QUALIFIED_NAME(global);
        return;
    }
#endif
    next = PEEK_TOKEN();
    if (next == TOK_SCOPE) {
        symbol = global ? FIND_IN_SCOPE(TOKEN.value.name, SPACE_TAG, GLOBAL_SCOPE) : FIND_SYMBOL(TOKEN.value.name, SPACE_TAG);
        if (LOOKUP_FAILED)
            goto failed;
        if (symbol)
            goto found;
    }
    symbol = global ? FIND_IN_SCOPE(TOKEN.value.name, 0, GLOBAL_SCOPE) : FIND_SYMBOL(TOKEN.value.name, 0);
    if (LOOKUP_FAILED)
        goto failed;
    if (!symbol)
        symbol = FIND_NESTED_TYPE(TOKEN.value.name, 1);
found:
    type = 0;
    for (;;) {
        if (symbol && symbol->storage == SC_TEMPLATE) {
            symbol = EXPAND_TEMPLATE(symbol, 0, 0);
            if (!symbol)
                goto failed;
            TOKEN.kind = TOK_IDENT;
            next = PEEK_TOKEN();
        }
        if (next != TOK_SCOPE) {
            TOKEN.value.qualified.symbol = symbol;
            TOKEN.value.qualified.kind = TOKEN.kind;
            TOKEN.kind = TOK_QUALIFIED_IDENT;
            TOKEN.value.qualified.owner = type;
            TOKEN.value.qualified.global = global;
            return;
        }
        if (!symbol || symbol->storage != SC_TAG && symbol->storage != SC_TYPEDEF)
            break;
        type = symbol->type;
        if (type->kind != TK_STRUCT && type->kind != TK_TEMPLATE_PARAM)
            break;
        global = 0;
        NEXT_TOKEN();
        NEXT_TOKEN();
        TOKEN.value.qualified.kind = TOKEN.kind;
        if (TOKEN.kind != TOK_IDENT) {
            switch (TOKEN.kind) {
            case TOK_TILDE:
                if (NEXT_TOKEN() != TOK_IDENT)
                    REPORT_ERROR(MSG_IDENTIFIER_EXPECTED);
                else if (symbol->name != TOKEN.value.name &&
                         (symbol->name != TEMPLATE_NAME ||
                          AS_CLASS(type)->expansion->template->name != TOKEN.value.name))
                    REPORT_ERROR(MSG_DESTRUCTOR_NAME);
                TOKEN.value.qualified.name = DESTRUCTOR_NAME;
                TOKEN.value.qualified.kind = TOK_IDENT;
                break;
            case TOK_STAR:
            case TOK_NEW:
            case TOK_DELETE:
            case TOK_OPERATOR:
                TOKEN.value.qualified.name = KEYWORDS[TOKEN.kind];
                break;
            default:
                if (!RECORDING_STREAM)
                    REPORT_ERROR(MSG_IDENTIFIER_EXPECTED);
                TOKEN.value.qualified.name = 0;
            }
            TOKEN.value.qualified.symbol = 0;
            TOKEN.kind = TOK_QUALIFIED_IDENT;
            TOKEN.value.qualified.owner = type;
            TOKEN.value.qualified.global = global;
            return;
        }
        if (symbol->name == TOKEN.value.name)
            TOKEN.value.name = CONSTRUCTOR_NAME;
        else if (symbol->name == TEMPLATE_NAME) {
            expansion = AS_CLASS(symbol->type)->expansion;
            if (expansion->template->name == TOKEN.value.name)
                TOKEN.value.name = CONSTRUCTOR_NAME;
        }
        if (PEEK_TOKEN() != TOK_SCOPE) {
            TOKEN.value.qualified.symbol = type->kind == TK_STRUCT ? FIND_MEMBER(TOKEN.value.name, type) : 0;
            TOKEN.value.qualified.kind = TOKEN.kind;
            TOKEN.kind = TOK_QUALIFIED_IDENT;
            TOKEN.value.qualified.owner = type;
            return;
        }
        symbol = FIND_OWN_MEMBER(TOKEN.value.name, type);
        next = PEEK_TOKEN();
    }
    if (!RECORDING_STREAM)
        REPORT_NAME_ERROR(MSG_QUALIFIER_NOT_CLASS, TOKEN.value.name);
failed:
    TOKEN.kind = TOK_QUALIFIED_IDENT;
    TOKEN.value.qualified.owner = 0;
    TOKEN.value.qualified.kind = TOK_NONE;
}

/* the name of a class, which can be a qualified one; 0 after a mistake */
TYPE far pascal PARSE_CLASS_NAME(int global)
{
    SYMBOL symbol;
    TYPE type;

    PARSE_QUALIFIED_NAME(global);
    if (!TOKEN.value.qualified.name)
        return 0;
    if (TOKEN.value.qualified.kind == TOK_IDENT) {
        symbol = TOKEN.value.qualified.symbol;
        if (symbol && (symbol->storage == SC_TAG || symbol->storage == SC_TYPEDEF)) {
            type = symbol->type;
            if (type->kind == TK_STRUCT) {
                NEXT_TOKEN();
                return type;
            }
        }
    }
    REPORT_ERROR(MSG_TYPE_NAME_EXPECTED);
    NEXT_TOKEN();
    return 0;
}

/* whether the parameters and the result of an operator, or of a constructor, are what they must be */
void far pascal CHECK_OPERATOR_FUNCTION(SYMBOL function)
{
    int is_member;
    int must_be_member;
    TYPE result;
    struct Param far *params;
    struct Param far *param;
    unsigned count;
    int wanted;

    params = function->type->more.params;
    result = function->type->target;
    count = 0;
    for (param = params; param; param = param->next)
        count++;
    is_member = function->storage == SC_MEMBER ? 1 : 0;
    wanted = 2;
    must_be_member = 1;
    switch (function->name->token) {
    case TOK_NEW:
        if (!count)
            REPORT_ERROR(MSG_ONE_PARAMETER, "operator new");
        else if (params->type != UINT_TYPE) {
            if (params->type != ULONG_TYPE)
                REPORT_ERROR(MSG_NEW_PARAMETER);
            else if (result->kind != TK_FAR_PTR || result->target->kind != TK_VOID)
                REPORT_ERROR(MSG_NEW_RESULT);
        } else if (!(IS_POINTER(result) && result->target->kind == TK_VOID))
            REPORT_ERROR(MSG_NEW_RESULT);
        if (is_member && !(AS_CLASS(MEMBER_OWNER(function))->flags & (STF_FAR_THIS | STF_FAR_OBJECT)) && result->kind != TK_NEAR_PTR)
            REPORT_ERROR(MSG_NEW_RESULT);
        return;
    case TOK_DELETE:
        if (result->kind != TK_VOID)
            REPORT_ERROR(MSG_DELETE_RESULT);
        else if (!count || count > 2)
            REPORT_ERROR(MSG_ONE_PARAMETER, "operator delete");
        else if (!(IS_POINTER(params->type) && params->type->target->kind == TK_VOID))
            REPORT_ERROR(MSG_DELETE_PARAMETERS);
        else if (count == 2 && (!is_member || params->next->type != UINT_TYPE))
            REPORT_ERROR(MSG_DELETE_PARAMETERS);
        if (is_member && !(AS_CLASS(MEMBER_OWNER(function))->flags & (STF_FAR_THIS | STF_FAR_OBJECT)) &&
            params->type->kind != TK_NEAR_PTR)
            REPORT_ERROR(MSG_DELETE_PARAMETERS);
        return;
    case TOK_ASSIGN:                    /* match: the cases with only a break, here and below */
        break;
    case TOK_LPAREN:
        wanted = count;
        break;
    case TOK_LBRACE:                    /* a constructor */
        for (param = params->next; param && param->qualifiers & PARAM_HIDDEN; param = param->next)
            ;
        if (param) {
            struct Param far *next;
            TYPE type;

            next = param->next;
            if (!next || next->default_value) {
                type = param->type;
                if (type == MEMBER_OWNER(function)) {
                    REPORT_ERROR(MSG_BAD_CONSTRUCTOR, (char far *) SPELL_SYMBOL(function));
                    param->type = VOID_TYPE;
                } else if (IS_REFERENCE(type) && type->target == MEMBER_OWNER(function) && READING_MEMBERS)
                    CLASS_STATE.has_copy_constructor = 1;
            }
        }
        wanted = count;
        break;
    case TOK_ARROW:
        wanted = 1;
        if (IS_POINTER(result)) {
            if (result->target->kind != TK_STRUCT)
                REPORT_ERROR(MSG_ARROW_RESULT);
            break;
        }
        if (IS_REFERENCE(result))
            result = result->target;
        if (result->kind != TK_STRUCT || !FIND_CLASS_MEMBER(KEYWORDS[TOK_ARROW], 0, result, 0))
            REPORT_ERROR(MSG_ARROW_RESULT);
        break;
    case TOK_LBRACKET:
        break;
    case TOK_OPERATOR_CONVERSION:
        wanted = 1;
        break;
    case TOK_RBRACE:
        break;
    case TOK_INC:
    case TOK_DEC:
        if (count >= 2) {
            if (count == 2) {
                if (params->next->type != INT_TYPE)
                    REPORT_ERROR(MSG_LAST_PARAMETER_INT, (char far *) SPELL_SYMBOL(function));
                must_be_member = 0;
                break;
            }
            REPORT_ERROR(is_member ? MSG_ONE_OR_NO_PARAMETERS : MSG_ONE_OR_TWO_PARAMETERS, (char far *) SPELL_SYMBOL(function));
            return;
        }
    case TOK_TILDE:
        must_be_member = 0;
        wanted = 1;
        break;
    case TOK_COMMA:
    case TOK_ADD_ASSIGN:
    case TOK_SUB_ASSIGN:
    case TOK_MUL_ASSIGN:
    case TOK_DIV_ASSIGN:
    case TOK_MOD_ASSIGN:
    case TOK_AND_ASSIGN:
    case TOK_OR_ASSIGN:
    case TOK_XOR_ASSIGN:
    case TOK_SHL_ASSIGN:
    case TOK_SHR_ASSIGN:
    case TOK_DIVIDE:
    case TOK_MODULO:
    case TOK_OR:
    case TOK_XOR:
    case TOK_SHL:
    case TOK_SHR:
    case TOK_OROR:
    case TOK_ANDAND:
    case TOK_ARROW_STAR:
    case TOK_EQ:
    case TOK_NE:
    case TOK_LT:
    case TOK_GT:
    case TOK_LE:
    case TOK_GE:
        must_be_member = 0;
        break;
    case TOK_PLUS:
    case TOK_MINUS:
    case TOK_STAR:
    case TOK_AMPERSAND:
    case TOK_NOT:
        must_be_member = 0;
        if (count == 1)
            wanted--;
        break;
    }
    if (must_be_member && !is_member) {
        REPORT_ERROR(MSG_MUST_BE_MEMBER, (char far *) SPELL_SYMBOL(function));
        return;
    }
    if (wanted != count) {
        if (is_member && wanted == 1) {
            REPORT_ERROR(MSG_NO_PARAMETERS, (char far *) SPELL_SYMBOL(function));
            return;
        }
        if (is_member && wanted == 2 || wanted == 1) {
            REPORT_ERROR(MSG_ONE_PARAMETER, (char far *) SPELL_SYMBOL(function));
            return;
        }
        REPORT_ERROR(MSG_TWO_PARAMETERS, (char far *) SPELL_SYMBOL(function));
        return;
    }
    if (!is_member && count) {
        TYPE type;

        type = params->type;
        if (IS_REFERENCE(type))
            type = type->target;
        if (type->kind == TK_STRUCT)
            return;
        params = params->next;
        if (params) {
            type = params->type;
            if (IS_REFERENCE(type))
                type = type->target;
            if (type->kind == TK_STRUCT)
                return;
        }
        REPORT_ERROR(MSG_NEEDS_CLASS_PARAMETER, (char far *) SPELL_SYMBOL(function));
    }
}

/* a number and a reference to the same kind of number: a call cannot tell them apart */
static int near pascal DIFFER_BY_REFERENCE(TYPE a, TYPE b)
{
    if (KIND_FLAGS[a->kind] & (KF_INTEGER | KF_REAL)) {
        if (IS_REFERENCE(b) && TYPES_COMPATIBLE(b->target, a, COMPARE_EXACTLY))
            return 1;
    } else if (KIND_FLAGS[b->kind] & (KF_INTEGER | KF_REAL)) {
        if (IS_REFERENCE(a) && TYPES_COMPATIBLE(a->target, b, COMPARE_EXACTLY))
            return 1;
    }
    return 0;
}

/* whether FUNCTION has the parameters of TYPE, and the const or volatile of FLAGS behind them */
static int near pascal HAS_PARAMETERS_OF(SYMBOL function, TYPE type, unsigned flags)
{
    struct Param far *a;
    struct Param far *b;
    TYPE own_type;
    int similar;
    TYPE type_a, type_b;
    int qualifiers_a, qualifiers_b;

    if ((function->flags & (TA_CONST | TA_VOLATILE)) != (flags & (TA_CONST | TA_VOLATILE)))
        return 0;
    own_type = function->type;
    if ((own_type->attributes & FF_ELLIPSIS) != (type->attributes & FF_ELLIPSIS))
        return 0;
    if (own_type->mode != type->mode)
        return 0;
    similar = 0;
    a = own_type->more.params;
    b = type->more.params;
    for (a = own_type->more.params, b = type->more.params;; a = a->next, b = b->next) {
        SKIP_HIDDEN(a);
        SKIP_HIDDEN(b);
        if (!a || !b)
            break;
        type_a = a->type;
        qualifiers_a = a->qualifiers & (TA_CONST | TA_VOLATILE);
        type_b = b->type;
        qualifiers_b = b->qualifiers & (TA_CONST | TA_VOLATILE);
        if (type_a != type_b) {
            if (!TYPES_COMPATIBLE(type_a, type_b, COMPARE_EXACTLY)) {
                if (!LOOKING_FOR_SIMILAR)
                    return 0;
                if (!DIFFER_BY_REFERENCE(type_a, type_b))
                    return 0;
                if (qualifiers_a != qualifiers_b)
                    return 0;
                similar = 1;
            }
        } else if (qualifiers_a != qualifiers_b) {
            if (!LOOKING_FOR_SIMILAR)
                return 0;
            similar = 1;
        }
    }
    if (a == b) {
        if (similar) {
            SIMILAR_FUNCTION = function;
            LOOKING_FOR_SIMILAR = 0;
            return 0;
        }
        return 1;
    }
    return 0;
}

/* the one of FUNCTIONS, all with the same name, that has this type. Of conversions only the result counts; IS_RESULT: TYPE is
   the result itself. */
SYMBOL far pascal FIND_SAME_FUNCTION(SYMBOL functions, TYPE type, int flags, int is_result)
{
    TYPE result;

    if (functions->type->kind != TK_FUNCTION)
        return 0;
    if (FUNCTION_KIND(functions) == FK_CONVERSION) {
        result = is_result ? type : type->target;
        do {
            if (functions->type->target == result)
                break;
            functions = AS_MEMBER(functions)->overloaded;
        } while (functions);
    } else
        do {
            if (HAS_PARAMETERS_OF(functions, type, flags))
                break;
            functions = AS_MEMBER(functions)->overloaded;
        } while (functions);
    return functions;
}

static void near pascal NOTE_HIDDEN_FUNCTION(SYMBOL hidden, SYMBOL function)
{
    struct HiddenFunction far *entry = HEAP_ALLOC(sizeof(struct HiddenFunction));

    entry->hidden = hidden;
    entry->function = function;
    entry->next = 0;
    if (CLASS_STATE.last_hidden)
        CLASS_STATE.last_hidden->next = entry;
    else
        CLASS_STATE.hidden = entry;
    CLASS_STATE.last_hidden = entry;
}

/* at the end of the class: virtual functions of bases that it hides, when it has not overridden them as well */
static void near pascal WARN_HIDDEN_FUNCTIONS(void)
{
    struct HiddenFunction far *entry;
    struct HiddenFunction far *next;
    SYMBOL hidden, function, other;

    entry = CLASS_STATE.hidden;
    do {
        next = entry->next;
        hidden = entry->hidden;
        function = entry->function;
        for (other = FIRST_OF_NAME(function->name); other; other = NEXT_OF_NAME(other))
            if (SCOPE_NUMBER(other) == CLASS_STATE.number && SYMBOL_SPACE(other) == 0) {
                if (!FIND_SAME_FUNCTION(other, hidden->type, hidden->flags, 0))
                    REPORT_WARNING(MSG_HIDES_VIRTUAL, (char far *) SPELL_SYMBOL(function), (char far *) SPELL_SYMBOL(hidden));
                break;
            }
        HEAP_FREE(entry);
        entry = next;
    } while (entry);
}

/* the function that is being declared overrides BASE_FUNCTION of BASE */
static void near pascal OVERRIDE(SYMBOL base_function, struct Base far *base)
{
    TYPE type;

    OVERRIDES = 1;
    if ((ITS_TYPE->attributes & ~TA_REFERENCE) != (base_function->type->attributes & ~TA_REFERENCE)) {
conflict:
        REPORT_ERROR(MSG_CONFLICTS_WITH_BASE, (char far *) SPELL_SYMBOL(OVERRIDING), (char far *) SPELL_STRUCT(base->type));
        return;
    }
    if (!TYPES_COMPATIBLE(ITS_TYPE->target, base_function->type->target, COMPARE_EXACTLY))
        goto conflict;
    if (AS_MEMBER(OVERRIDING)->flags & FNF_DISPATCHED) {
        if (!(AS_MEMBER(base_function)->flags & FNF_DISPATCHED))
            REPORT_ERROR(MSG_BASE_NOT_DISPATCHED, (char far *) SPELL_SYMBOL(base_function));
        else if (AS_MEMBER(base_function)->virtual_index != AS_MEMBER(OVERRIDING)->virtual_index)
            REPORT_ERROR(MSG_OTHER_DISPATCH_NUMBER, (char far *) SPELL_SYMBOL(base_function));
    } else {
        if (!(AS_MEMBER(base_function)->flags & FNF_DISPATCHED))
            goto not_dispatched;
        AS_MEMBER(OVERRIDING)->flags |= FNF_DISPATCHED;
        AS_MEMBER(OVERRIDING)->virtual_index = AS_MEMBER(base_function)->virtual_index;
        AS_CLASS(CLASS_STATE.type)->dispatched_functions++;
    }
    CLASS_STATE.flags |= STF_DISPATCHED;
    AS_MEMBER(OVERRIDING)->flags |= FNF_OVERRIDES;
    return;
not_dispatched:
    if (base->flags & BASE_VIRTUAL && AS_MEMBER(base_function)->kind != FK_DESTRUCTOR &&
        !(CLASS_STATE.options & STO_NO_HIDDEN_MEMBERS)) {
        type = base->type;
        for (base = (struct Base far *) AS_CLASS(CLASS_STATE.type)->virtual_bases; base->type != type; base = base->next)
            ;
        base->flags |= VBF_HIDDEN;
    }
}

/* goes through the bases of TYPE; SHARES_TABLE: the first one of them has the table of the class that is being read */
static void near pascal FIND_OVERRIDDEN(TYPE type, int shares_table)
{
    struct Base far *base;
    TYPE base_type;
    int number;
    SYMBOL member;
    SYMBOL same;
    int index, shares;

    for (base = AS_CLASS(type)->bases; base; base = base->next) {
        base_type = base->type;
        number = AS_CLASS(base_type)->scope->names.number;
        shares = shares_table;
        if (!(base->flags & BASE_TABLE))
            shares = 0;
        for (member = ITS_NAMESAKES; member; member = NEXT_OF_NAME(member))
            if (SCOPE_NUMBER(member) == number && SYMBOL_SPACE(member) == 0) {
                if (member->storage != SC_MEMBER)
                    break;
                if (!(AS_MEMBER(member)->flags & FNF_MEMBER_FUNCTION))
                    break;
                same = FIND_SAME_FUNCTION(member, OVERRIDING->type, OVERRIDING->flags, 0);
                if (same) {
                    index = AS_MEMBER(same)->virtual_index;
                    if (index || AS_MEMBER(same)->flags & FNF_DISPATCHED) {
                        OVERRIDE(same, base);
                        if (shares)
                            VIRTUAL_INDEX = index;
                    }
                    goto next;
                }
                if (WARNING_ENABLED[WARN_HIDES_VIRTUAL])
                    for (same = member; same; same = AS_MEMBER(same)->overloaded)
                        if (AS_MEMBER(same)->virtual_index)
                            NOTE_HIDDEN_FUNCTION(same, OVERRIDING);
                break;
            }
        FIND_OVERRIDDEN(base_type, shares);
next:
        continue;                       /* match: the loop ends here anyhow */
    }
}

/* another dispatched function than EXCEPT with this number, in MEMBERS or in the bases of TYPE */
static SYMBOL near pascal FIND_DISPATCHED(TYPE type, SYMBOL members, SYMBOL except, int index)
{
    struct Base far *base;
    SYMBOL found;

    for (; members; members = members->next) {
        if (members->storage != SC_MEMBER)
            continue;
        if (members->type->kind == TK_FUNCTION && AS_MEMBER(members)->flags & FNF_DISPATCHED &&
            AS_MEMBER(members)->virtual_index == index && members != except)
            return members;
    }
    for (base = AS_CLASS(type)->bases; base; base = base->next) {
        type = base->type;
        if (AS_CLASS(type)->flags & STF_DISPATCHED) {
            found = FIND_DISPATCHED(type, AS_CLASS(type)->members, except, index);
            if (found)
                return found;
        }
    }
    return 0;
}

/* gives the virtual_index of a new member function, 0 when it is not virtual */
static int near pascal MAKE_VIRTUAL(SYMBOL function)
{
    OVERRIDING = function;
    ITS_NAMESAKES = FIRST_OF_NAME(function->name);
    ITS_TYPE = OVERRIDING->type;
    VIRTUAL_INDEX = 0;
    OVERRIDES = 0;
    FIND_OVERRIDDEN(CLASS_STATE.type, 1);
    if (VIRTUAL_INDEX)
        return VIRTUAL_INDEX;
    if (OVERRIDES || CLASS_STATE.is_virtual) {
        int kind;
        SYMBOL same;
        int index;

        if (AS_MEMBER(function)->flags & FNF_DISPATCHED) {
            AS_MEMBER(function)->flags |= FNF_OVERRIDES;
            index = AS_MEMBER(function)->virtual_index;
            if (!OVERRIDES) {
                same = FIND_DISPATCHED(CLASS_STATE.type, CLASS_STATE.members, function, index);
                if (same)
                    REPORT_ERROR(MSG_SAME_DISPATCH_NUMBER, (char far *) SPELL_SYMBOL(function), (char far *) SPELL_SYMBOL(same));
            }
            return index;
        }
        VIRTUAL_INDEX = CLASS_STATE.vtable_size + 1;
        kind = function->flags & SYMF_FAR ? TK_FAR_PTR : TK_NEAR_PTR;
        CLASS_STATE.vtable_size += KIND_SIZES[kind].size;
    }
    return VIRTUAL_INDEX;
}

/* another base than ENTRY with the same class, in LIST or in the bases of those in it */
static struct Base far *near pascal FIND_OTHER_BASE(struct Base far *list, struct Base far *entry)
{
    struct Base far *bases;

    if (_SP < STACK_LIMIT)
        REPORT_FATAL(MSG_OUT_OF_MEMORY);
    do {
        if (entry != list && entry->type == list->type && !(entry->flags & list->flags & BASE_VIRTUAL))
            return list;
        bases = AS_CLASS(list->type)->bases;
        if (bases && FIND_OTHER_BASE(bases, entry))
            break;
        list = list->next;
    } while (list);
    return list;
}

static void near pascal REPORT_BASE_DISTANCE(TYPE derived, TYPE base)
{
    unsigned base_flags = AS_CLASS(base)->flags & (STF_FAR_THIS | STF_FAR_OBJECT);
    int message;
    unsigned flags = AS_CLASS(derived)->flags & (STF_FAR_THIS | STF_FAR_OBJECT);

    if (flags & STF_FAR_OBJECT)
        message = base_flags ? MSG_HUGE_FROM_FAR : MSG_HUGE_FROM_NEAR;
    else if (flags & STF_FAR_THIS)
        message = base_flags ? MSG_FAR_FROM_HUGE : MSG_FAR_FROM_NEAR;
    else
        message = base_flags & STF_FAR_OBJECT ? MSG_NEAR_FROM_HUGE : MSG_NEAR_FROM_FAR;
    REPORT_ERROR(message, (char far *) SPELL_STRUCT(base));
}

/* whether BASE is a virtual base in LIST or below it; otherwise LAST_BASE is the end of LIST */
static int near pascal HAS_VIRTUAL_BASE(struct Base far *list, TYPE base)
{
    struct Base far *last;
    TYPE type;

    while (list) {
        type = list->type;
        if (list->flags & BASE_VIRTUAL) {
            if (type == base)
                return 1;
        } else if (HAS_VIRTUAL_BASE(AS_CLASS(type)->bases, base))
            return 1;
        last = list;
        list = list->next;
    }
    LAST_BASE = last;
    return 0;
}

/* the class gets pointers of its own to the virtual bases of its virtual bases */
static void near pascal ADD_INDIRECT_BASES(struct Base far *list, int below_virtual)
{
    TYPE type;
    struct Base far *entry;
    int below;

    for (; list; list = list->next) {
        type = list->type;
        below = below_virtual;
        if (list->flags & BASE_VIRTUAL) {
            below++;
            if (below_virtual) {
                if (HAS_VIRTUAL_BASE(ALL_BASES, type))
                    continue;
                entry = KEEP_ALLOC(sizeof(struct Base), KEEP_BASE);
                entry->type = type;
                entry->offset = BASES_END;
                entry->flags = BASE_VIRTUAL | BASE_UNREACHABLE;
                entry->next = 0;
                LAST_BASE->next = entry;
                BASES_END += KIND_SIZES[VIRTUAL_BASE_PLACE_TYPE(type)->kind].size;
            }
        }
        ADD_INDIRECT_BASES(AS_CLASS(type)->bases, below);
    }
}

/* where the bases are in an object, and what the class has from them */
static struct Base far *near pascal PLACE_BASES(struct Base far *bases)
{
    struct Base far *entry = bases;
    int has_virtual;
    struct Base far *other;
    TYPE type;
    unsigned type_flags;
    unsigned flags = 0;
    unsigned offset;

    has_virtual = 0;
    offset = 0;
    do {
        type = entry->type;
        type_flags = AS_CLASS(type)->flags;
        other = FIND_OTHER_BASE(bases, entry);
        if (other)
            REPORT_WARNING(MSG_BASE_INACCESSIBLE, (char far *) SPELL_STRUCT(type), (char far *) SPELL_STRUCT(other->type));
        flags |= type_flags & STF_VIRTUAL;
        if (type_flags & STF_ABSTRACT)
            CLASS_STATE.has_abstract_base = 1;
        if (type_flags & STF_VIRTUAL_BASES)
            has_virtual = 1;
        entry->offset = offset;
        if (entry->flags & BASE_VIRTUAL) {
            flags |= STF_VIRTUAL_BASES;
            offset += KIND_SIZES[VIRTUAL_BASE_PLACE_TYPE(type)->kind].size;
        } else {
            flags |= type_flags & STF_VIRTUAL_BASES;
            if (type_flags & STF_VIRTUAL && !offset) {
                entry->flags |= BASE_TABLE;
                CLASS_STATE.vtable_size = AS_CLASS(type)->vtable_size;
            }
            offset += AS_CLASS(type)->own_size;
        }
        entry = entry->next;
    } while (entry);
    if (has_virtual && !(CLASS_STATE.options & STO_DEEP_VIRTUAL_BASES)) {
        ALL_BASES = bases;
        BASES_END = offset;
        ADD_INDIRECT_BASES(bases, 0);
        bases = ALL_BASES;
        offset = BASES_END;
    }
    CLASS_STATE.flags |= flags;
    CLASS_STATE.size = CLASS_STATE.bases_size = offset;
    return bases;
}

void far pascal READ_INLINE_BODIES(void)
{
    if (CLASS_STATE.has_bodies) {
        SYMBOL member;

        for (member = CLASS_STATE.members; member; member = member->next)
            if (member->storage == SC_MEMBER && member->type->kind == TK_FUNCTION) {
                unsigned flags = AS_MEMBER(member)->flags;

                if (flags & FNF_INLINE && !(flags & FNF_HIDDEN))
                    READ_INLINE_BODY(member);
            }
    }
    while (CLASS_STATE.friend_bodies) {
        struct SymbolList far *entry;

        entry = CLASS_STATE.friend_bodies;
        CLASS_STATE.friend_bodies = entry->next;
        READ_INLINE_BODY(entry->symbol);
        HEAP_FREE(entry);
    }
}

/* the body of a class, from { or the : before the bases on. IS_TEMPLATE: TYPE is made from a template, and the names of its
   parameters are known in it. 0 after a mistake from which there is no way on. */
TYPE far pascal PARSE_CLASS_BODY(TYPE type, int has_modifier, int is_template)
{
    int storage, no_type, overload, virtuals, friends;  /* what the declaration around the class has said */
    struct Base far *bases;
    int is_class;
    struct ClassState outer_class;

    if (READING_MEMBERS++)
        outer_class = CLASS_STATE;
    RTL_MEMSET(&CLASS_STATE, 0, sizeof CLASS_STATE);
    ENTER_SCOPE(SCOPE_CLASS, CURRENT_SCOPE);
    CURRENT_SCOPE->type = type;
    is_class = AS_CLASS(type)->flags & STF_CLASS ? 1 : 0;
    AS_CLASS(type)->scope = CLASS_STATE.scope = CURRENT_SCOPE;
    CLASS_STATE.number = CURRENT_SCOPE->names.number;
    CLASS_STATE.type = type;
    CLASS_STATE.name = AS_CLASS(type)->tag->name;
    CLASS_STATE.flags = AS_CLASS(type)->flags;
    CLASS_STATE.options = AS_CLASS(type)->options;
    CLASS_STATE.access = is_class ? ACCESS_PRIVATE : ACCESS_PUBLIC;
    if (READING_MEMBERS > 1)
        CLASS_STATE.flags |= STF_CPP;
    storage = DECL_STORAGE;
    friends = WITH_ALLOWED(FRIEND_COUNT);
    virtuals = WITH_ALLOWED(VIRTUAL_COUNT);
    overload = WITH_ALLOWED(OVERLOAD_COUNT);
    no_type = WITH_ALLOWED(NO_TYPE_GIVEN);
    if (is_template) {
        struct Expansion far *expansion;
        struct TemplateArgument far *argument;
        struct TemplateParam far *param;
        NAME name;
        SYMBOL symbol;
        int flags;

        expansion = AS_CLASS(type)->expansion;
        argument = ARGUMENTS_OF(expansion);
        param = PARAMETERS_OF(expansion->template);
        for (; argument; argument = argument->next) {
            name = param->name;
            flags = 0;
            if (!name) {
                name = BLANK_NAME;
                flags |= SYMF_NAMELESS;
            }
            if (param->is_value) {
                symbol = DECLARE_MEMBER(name, 0, SC_TEMPLATE_VALUE, param->type, flags);
                VALUE_ARGUMENT(symbol) = argument;
            } else
                symbol = DECLARE_MEMBER(name, SPACE_TAG, SC_TAG, argument->what.type, flags);
            AS_MEMBER(symbol)->flags |= FNF_TEMPLATE_NAME;
            AS_MEMBER(symbol)->flags &= ~ACCESS_BITS;
            AS_MEMBER(symbol)->flags |= ACCESS_PUBLIC;
            param = param->next;
        }
    }

    bases = 0;
    if (TOKEN.kind == TOK_COLON) {
        struct Base far *last;
        int global;
        int access;
        TYPE base;
        struct Base far *entry;
        struct Base far *other;
        int is_virtual, count;

        if (CLASS_STATE.flags & STF_UNION)
            REPORT_ERROR(MSG_UNION_WITH_BASE);
        NEXT_TOKEN();
        for (;;) {
            access = is_class ? BASE_PRIVATE : BASE_PUBLIC;
            is_virtual = 0;
            count = 0;
            for (;;) {
                switch (TOKEN.kind) {
                case TOK_PUBLIC:
                    access = BASE_PUBLIC;
                    if (count++)
                        REPORT_TOKEN_ERROR(MSG_DUPLICATE_ACCESS);
                    NEXT_TOKEN();
                    continue;
                case TOK_PRIVATE:
                    access = BASE_PRIVATE;
                    if (count++)
                        REPORT_TOKEN_ERROR(MSG_DUPLICATE_ACCESS);
                    NEXT_TOKEN();
                    continue;
                case TOK_PROTECTED:
                    access = 0;
                    if (count++)
                        REPORT_TOKEN_ERROR(MSG_DUPLICATE_ACCESS);
                    NEXT_TOKEN();
                    continue;
                case TOK_VIRTUAL:
                    if (is_virtual)
                        REPORT_TOKEN_ERROR(MSG_DUPLICATE_VIRTUAL);
                    is_virtual = BASE_VIRTUAL;
                    NEXT_TOKEN();
                    continue;
                }
                break;
            }
            global = 0;
            if (TOKEN.kind == TOK_SCOPE) {
                global = 1;
                NEXT_TOKEN();
            }
            if (TOKEN.kind != TOK_IDENT) {
                REPORT_ERROR(MSG_IDENTIFIER_EXPECTED);
skip:
                for (;;) {
                    NEXT_TOKEN();
                    if (TOKEN.kind == TOK_IDENT)
                        break;
                    if (TOKEN.kind == TOK_LBRACE)
                        goto body;
                    if (TOKEN.kind == TOK_EOF) {
                        type = 0;
                        goto done;
                    }
                    if (TOKEN.kind == TOK_COMMA)
                        goto comma;
                }
            }
            base = PARSE_CLASS_NAME(global);
            if (!base)
                goto base_read;
            if (AS_CLASS(base)->flags & STF_UNION) {
                REPORT_ERROR(MSG_UNION_AS_BASE, (char far *) SPELL_STRUCT(base));
                goto base_read;
            }
            if (!AS_CLASS(base)->size) {
                REPORT_ERROR(MSG_BASE_UNDEFINED, (char far *) SPELL_STRUCT(base));
                goto base_read;
            }
            AS_CLASS(base)->flags |= STF_CPP;
            if (!bases) {
                AS_CLASS(type)->options &= ~STO_ALL;
                AS_CLASS(type)->options |= AS_CLASS(base)->options & STO_ALL;
            } else if ((AS_CLASS(base)->options & STO_ALL) != (AS_CLASS(type)->options & STO_ALL))
                REPORT_ERROR(MSG_CONFLICTING_MODIFIERS);
            if (!has_modifier) {
                CLASS_STATE.flags |= AS_CLASS(base)->flags & (STF_FAR_THIS | STF_FAR_OBJECT);
                AS_CLASS(type)->flags = CLASS_STATE.flags;
                has_modifier = 1;
            } else if ((AS_CLASS(base)->flags & (STF_FAR_THIS | STF_FAR_OBJECT)) !=
                       (AS_CLASS(type)->flags & (STF_FAR_THIS | STF_FAR_OBJECT)))
                REPORT_BASE_DISTANCE(type, base);
            access |= is_virtual;
            entry = KEEP_ALLOC(sizeof(struct Base), KEEP_BASE);
            entry->type = base;
            entry->flags = access;
            if (!bases) {
                last = bases = entry;
                if (is_virtual && AS_CLASS(base)->flags & STF_DISPATCHED)
                    REPORT_ERROR(MSG_BASE_HAS_DISPATCHED, (char far *) SPELL_STRUCT(base));
            } else {
                other = bases;
                do {
                    if (other->type == base) {
                        REPORT_ERROR(MSG_DUPLICATE_BASE, (char far *) SPELL_STRUCT(base));
                        break;
                    }
                    other = other->next;
                } while (other);
                if (AS_CLASS(base)->flags & STF_DISPATCHED)
                    REPORT_ERROR(MSG_BASE_HAS_DISPATCHED, (char far *) SPELL_STRUCT(base));
                last->next = entry;
                last = entry;
            }
base_read:
            if (TOKEN.kind == TOK_LBRACE)
                break;
            if (TOKEN.kind == TOK_COMMA) {
comma:
                NEXT_TOKEN();
                continue;
            }
            REPORT_ERROR(MSG_BRACE_EXPECTED);
            goto skip;
        }
        if (TOKEN.kind != TOK_LBRACE) {
            REPORT_AND_SKIP(MSG_BRACE_EXPECTED);
            type = 0;
            goto done;
        }
        if (bases)
            bases = PLACE_BASES(bases);
    } else if (!has_modifier) {
        if (FAR_VTABLES) {
            AS_CLASS(type)->flags = CLASS_STATE.flags |= STF_FAR_THIS | STF_FAR_OBJECT;
        } else if (MODEL_FAR_DATA || DS_IS_NOT_SS) {
            AS_CLASS(type)->flags = CLASS_STATE.flags |= STF_FAR_THIS;
        }
    }

body:
    if (CLASS_STATE.flags & STF_FAR_THIS) {
        CLASS_STATE.this_kind = TK_FAR_PTR;
        CLASS_STATE.this_mode = 0;
    } else {
        CLASS_STATE.this_kind = TK_NEAR_PTR;
        CLASS_STATE.this_mode = PM_DATA;
    }
    CLASS_STATE.this_types[0] = NEW_POINTER_TYPE(CLASS_STATE.type, CLASS_STATE.this_kind, 0, 0, CLASS_STATE.this_mode);
    AS_CLASS(type)->bases = bases;
    if (CLASS_STATE.flags & STF_VIRTUAL_BASES)
        LIST_VIRTUAL_BASES(type);
    NEXT_TOKEN();
    while (TOKEN.kind != TOK_RBRACE && TOKEN.kind != TOK_EOF) {
        TYPE declared;
        int word;

        if (TOKEN.kind >= TOK_PRIVATE && TOKEN.kind <= TOK_PUBLIC) {
            switch (word = TOKEN.kind) {
            case TOK_PUBLIC:
                CLASS_STATE.access = ACCESS_PUBLIC;
                break;
            case TOK_PROTECTED:
                CLASS_STATE.access = ACCESS_PROTECTED;
                break;
            case TOK_PRIVATE:
                CLASS_STATE.access = ACCESS_PRIVATE;
                break;
            }
            if (NEXT_TOKEN() == TOK_COLON) {
                NEXT_TOKEN();
                continue;
            }
            REPORT_KEYWORD_ERROR(MSG_COLON_AFTER, word);
            continue;
        }
        if (TOKEN.kind == TOK_QUALIFIED_IDENT || TOKEN.kind == TOK_IDENT && PEEK_TOKEN() == TOK_SCOPE) {
            struct Base far *base;

            PARSE_QUALIFIED_NAME(0);
            if (TOKEN.value.qualified.owner && TOKEN.value.qualified.owner != CLASS_STATE.type &&
                (TOKEN.value.qualified.kind == TOK_OPERATOR || PEEK_TOKEN() == TOK_SEMICOLON))
                for (base = bases; base; base = base->next)
                    if (base->type == TOKEN.value.qualified.owner) {
                        PARSE_ACCESS_DECLARATION();
                        goto declaration_read;
                    }
        }
        if (TEMPLATE_DEPTH && TOKEN.kind == TOK_IDENT && PEEK_TOKEN() == TOK_LPAREN) {
            SYMBOL symbol;

            symbol = FIND_SYMBOL(TOKEN.value.name, 0);
            if (symbol == EXPANDED_TEMPLATE) {  /* the constructor of a class that is made from a template */
                declared = type;
                DECL_STORAGE = 0;
                DECL_QUALIFIERS = CLASS_STATE.qualifiers = CLASS_STATE.is_virtual = 0;
                FRIEND_COUNT = VIRTUAL_COUNT = STATIC_WITH_INLINE = 0;
                NEXT_TOKEN();
                goto constructor;
            }
        }
        FRIEND_ALLOWED = VIRTUAL_ALLOWED = 1;
        NO_TYPE_GIVEN = FRIEND_COUNT = VIRTUAL_COUNT = STATIC_WITH_INLINE = 0;
        declared = PARSE_DECL_SPECIFIERS();
        CLASS_STATE.qualifiers = DECL_QUALIFIERS;
        CLASS_STATE.is_friend = FRIEND_COUNT;
        CLASS_STATE.is_virtual = VIRTUAL_COUNT;
        CLASS_STATE.no_type_given = NO_TYPE_GIVEN;
        FRIEND_ALLOWED = VIRTUAL_ALLOWED = 0;
        if (!declared)
            continue;
        if (declared == type && TOKEN.kind == TOK_LPAREN && !is_template) {
constructor:
            if (IS_PARAMETER_LIST()) {
                DECLARATOR declarator;
                enum StorageClass its_storage;

                its_storage = DECL_STORAGE;
                if (CLASS_STATE.qualifiers & (TA_CONST | TA_VOLATILE))
                    REPORT_ERROR(MSG_NOT_CONST_OR_VOLATILE, GET_TEXT(TEXT_NUMBER(TEXT_A_CONSTRUCTOR)));
                PARAMETER_DEPTH = 1;
                declarator = PARSE_CONVERSION_PARAMETERS();
                PARAMETER_DEPTH = 0;
                if (!declarator)
                    goto declaration_read;
                DECL_QUALIFIERS = CLASS_STATE.qualifiers;
                declared = BIND_DECLARATOR(declarator, INT_TYPE);
                CLASS_STATE.qualifiers = DECL_QUALIFIERS;
                CLASS_STATE.no_type_given = 1;
                LAST_DECLARATION.name_kind = NAME_CONSTRUCTOR;
                if (DECLARE_MEMBER_FUNCTION(CONSTRUCTOR_NAME, declared, declarator->modifiers.distance, its_storage)) {
                    if (TOKEN.kind == TOK_SEMICOLON)
                        NEXT_TOKEN();
                    continue;
                }
                if (TOKEN.kind == TOK_COMMA) {
                    NEXT_TOKEN();
                    continue;
                }
                goto declaration_read;
            }
        }
        if (DECL_STORAGE && DECL_STORAGE != SC_STATIC && DECL_STORAGE != SC_INLINE && DECL_STORAGE != SC_TYPEDEF) {
            REPORT_ERROR(MSG_STORAGE_NOT_ALLOWED, (char far *) STORAGE_TEXTS[DECL_STORAGE]);
            DECL_STORAGE = 0;
        }
        if (CLASS_STATE.is_friend) {
            PARSE_FRIEND(declared);
            continue;
        }
        if (TOKEN.kind != TOK_SEMICOLON) {
            PARSE_MEMBERS(declared);
            continue;
        }
        CLASS_STATE.flags |= STF_CPP;
        if (declared->kind == TK_STRUCT && AS_CLASS(declared)->flags & STF_UNION && AS_CLASS(declared)->tag->name == BLANK_NAME) {
            ADD_ANONYMOUS_UNION(declared);
            NEXT_TOKEN();
            continue;
        }
        if (declared->kind == TK_ENUM)          /* match: two conditions, each with its goto */
            goto declaration_read;
        if (declared->kind == TK_STRUCT && AS_CLASS(declared)->tag)
            goto declaration_read;
        REPORT_ERROR(MSG_NOTHING_DECLARED);
declaration_read:
        if (TOKEN.kind == TOK_SEMICOLON)
            NEXT_TOKEN();
        else
            REPORT_AND_SKIP(0);
    }
    if (TOKEN.kind == TOK_RBRACE)
        NEXT_TOKEN();

done:
    FINISH_CLASS();
    if (CLASS_STATE.hidden)
        WARN_HIDDEN_FUNCTIONS();
    LEAVE_SCOPE();
    if (CURRENT_SCOPE == GLOBAL_SCOPE)
        CLASS_STATE.scope->outer = 0;
    if (OUTER_INLINE_BODY || NESTED_BODIES || READING_FUNCTION_TEMPLATE || TEMPLATE_DEPTH > 1) {
        struct WaitingClass far *waiting;

        waiting = HEAP_ALLOC(sizeof(struct WaitingClass));
        waiting->next = 0;
        waiting->state = CLASS_STATE;
        if (WAITING_CLASSES)
            LAST_WAITING_CLASS->next = waiting;
        else
            WAITING_CLASSES = waiting;
        LAST_WAITING_CLASS = waiting;
    } else if (CLASS_STATE.has_bodies || CLASS_STATE.friend_bodies)
        READ_INLINE_BODIES();
    DECL_STORAGE = storage;
    WITH_ALLOWED(FRIEND_COUNT) = friends;
    WITH_ALLOWED(VIRTUAL_COUNT) = virtuals;
    WITH_ALLOWED(OVERLOAD_COUNT) = overload;
    WITH_ALLOWED(NO_TYPE_GIVEN) = no_type;
    if (--READING_MEMBERS)
        CLASS_STATE = outer_class;
    else if (WAITING_CLASSES && !NESTED_BODIES && !READING_FUNCTION_TEMPLATE)
        READ_WAITING_CLASSES();
    return type;
}

/* a new symbol in the class. MEMBER_FLAGS: FNF_..., or the access of an anonymous union's members; FLAGS: SYMF_... */
static SYMBOL near pascal ADD_MEMBER(NAME name, byte space, byte storage, TYPE type, unsigned member_flags, unsigned flags)
{
    SYMBOL other;
    SYMBOL symbol;

    member_flags |= CLASS_STATE.access;
    if (storage != SC_ENUM_CONST) {
        if (member_flags & FNF_MEMBER_FUNCTION) {
            symbol = KEEP_ALLOC(sizeof(struct MemberSymbol), KEEP_SYMBOL);
            AS_MEMBER(symbol)->kind = LAST_DECLARATION.name_kind;
            if (!(member_flags & FNF_HIDDEN)) {
                NEXT_IN_FILE(symbol) = ALL_SYMBOLS;
                ALL_SYMBOLS = symbol;
            }
        } else {
            symbol = KEEP_ALLOC(SYMBOL_SIZES[SC_MEMBER], KEEP_SYMBOL);
            if (member_flags & FNF_STATIC) {
                NEXT_IN_FILE(symbol) = ALL_SYMBOLS;
                ALL_SYMBOLS = symbol;
            }
        }
        if (CLASS_STATE.last_member)
            CLASS_STATE.last_member->next = symbol;
        else
            CLASS_STATE.members = symbol;
        CLASS_STATE.last_member = symbol;
        AS_MEMBER(symbol)->flags = member_flags;
        MEMBER_OWNER(symbol) = CLASS_STATE.type;
    } else {
        symbol = KEEP_ALLOC(ENUM_CONSTANT_SIZE, KEEP_SYMBOL);
        AS_MEMBER(symbol)->flags = member_flags;
        MEMBER_OWNER(symbol) = CLASS_STATE.type;
    }
    symbol->storage = storage;
    SYMBOL_SPACE(symbol) = space;
    symbol->name = name;
    symbol->type = type;
    symbol->flags = flags | SYMF_CLASS_MEMBER;
    SCOPE_NUMBER(symbol) = CLASS_STATE.number;
    if (CLASS_STATE.access != ACCESS_PUBLIC)
        CLASS_STATE.flags |= STF_NOT_PUBLIC;
    if (name == BLANK_NAME)
        return symbol;
    if (CLASS_STATE.published) {
        struct SymbolList far *entry;
        SYMBOL member;

        for (entry = CLASS_STATE.published; entry; entry = entry->next) {
            member = entry->symbol;
            if (member && member->name == name) {
                if (AS_MEMBER(member)->flags & FNF_MEMBER_FUNCTION)
                    switch (AS_MEMBER(member)->kind) {
                    case FK_OPERATOR:   /* match: does nothing */
                        break;
                    case FK_CONVERSION:
                        if (!TYPES_COMPATIBLE(type->target, member->type->target, COMPARE_EXACTLY))
                            continue;
                        break;
                    case FK_CONSTRUCTOR:
                    case FK_DESTRUCTOR:
                        continue;
                    }
                REPORT_ERROR(MSG_MULTIPLE_DECLARATION, (char far *) SPELL_SYMBOL(entry->symbol));
                entry->symbol = 0;
                break;
            }
        }
    }
    for (other = FIRST_OF_NAME(name); other && (unsigned) SCOPE_NUMBER(other) >= CLASS_STATE.number; other = NEXT_OF_NAME(other))
        if (SCOPE_NUMBER(other) == CLASS_STATE.number && SYMBOL_SPACE(other) == 0) {
            if (other->type->kind != TK_FUNCTION || type->kind != TK_FUNCTION) {
                enum StorageClass old_storage = other->storage;
                enum StorageClass new_storage = storage;

                if ((old_storage == SC_TAG && new_storage == SC_TYPEDEF || old_storage == SC_TYPEDEF && new_storage == SC_TAG) &&
                    TYPES_COMPATIBLE(other->type, type, COMPARE_EXACTLY)) {
                    other = 0;
                    break;
                }
                REPORT_NAME_ERROR(MSG_MULTIPLE_DECLARATION, name);
                other = 0;
                break;
            } else {
                SYMBOL next;

                LOOKING_FOR_SIMILAR = 1;
                SIMILAR_FUNCTION = 0;
                if (FIND_SAME_FUNCTION(other, symbol->type, symbol->flags, 0))
                    REPORT_ERROR(MSG_MULTIPLE_DECLARATION, (char far *) SPELL_SYMBOL(symbol));
                else {
                    if (SIMILAR_FUNCTION)
                        REPORT_ERROR(MSG_INDISTINGUISHABLE, (char far *) SPELL_SYMBOL(symbol),
                                     (char far *) SPELL_SYMBOL(SIMILAR_FUNCTION));
                    for (;;) {
                        next = AS_MEMBER(other)->overloaded;
                        if (!next)
                            break;
                        other = next;
                    }
                    AS_MEMBER(symbol)->overloaded = 0;
                    AS_MEMBER(other)->overloaded = symbol;
                }
                LOOKING_FOR_SIMILAR = 0;
                return symbol;
            }
        }
    NEXT_OF_NAME(symbol) = FIRST_OF_NAME(name);
    FIRST_OF_NAME(name) = symbol;
    return symbol;
}

SYMBOL far pascal DECLARE_MEMBER(NAME name, byte space, byte storage, TYPE type, int flags)
{
    CLASS_STATE.flags |= STF_CPP;
    if (name == CLASS_STATE.name && name != BLANK_NAME)
        REPORT_NAME_ERROR(MSG_MEMBER_NAMED_AS_CLASS, name);
    return ADD_MEMBER(name, space, storage, type, 0, flags);
}

/* a member behind the bases and in front of all others, which move up: the pointer to the table of virtual functions */
static void near pascal INSERT_MEMBER(NAME name, TYPE type, int member_flags)
{
    SYMBOL symbol;
    int size;

    symbol = KEEP_ALLOC(SYMBOL_SIZES[SC_MEMBER], KEEP_SYMBOL);
    symbol->next = CLASS_STATE.members;
    CLASS_STATE.members = symbol;
    if (!CLASS_STATE.last_member)
        CLASS_STATE.last_member = symbol;
    NEXT_OF_NAME(symbol) = FIRST_OF_NAME(name);
    FIRST_OF_NAME(name) = symbol;
    symbol->storage = SC_MEMBER;
    SYMBOL_SPACE(symbol) = 0;
    symbol->name = name;
    symbol->type = type;
    symbol->flags = CLASS_STATE.qualifiers | SYMF_CLASS_MEMBER;
    SCOPE_NUMBER(symbol) = CLASS_STATE.number;
    MEMBER_OWNER(symbol) = CLASS_STATE.type;
    AS_MEMBER(symbol)->flags = member_flags;
    symbol->value = CLASS_STATE.bases_size;
    BIT_POSITION(symbol) = BIT_WIDTH(symbol) = 0;
    size = OBJECT_SIZE(type);
    CLASS_STATE.size += (unsigned) size;
    for (symbol = symbol->next; symbol; symbol = symbol->next)
        if (symbol->storage != SC_MEMBER)       /* match: and not one condition for all three */
            continue;
        else if (symbol->type->kind == TK_FUNCTION || AS_MEMBER(symbol)->flags & FNF_STATIC)
            continue;
        else
            symbol->value += size;
}

/* a member that is in every object; WIDTH: of a bit field, or 0 */
static SYMBOL near pascal ADD_DATA_MEMBER(NAME name, TYPE type, int member_flags, int width)
{
    int position;
    TYPE base;
    SYMBOL member;
    int is_union;
    unsigned offset;

    for (base = type; base->kind == TK_ARRAY; base = base->target)
        ;
    if (base->kind == TK_STRUCT) {
        unsigned flags;

        if (CLASS_STATE.flags & STF_FAR_THIS && !(AS_CLASS(base)->flags & STF_FAR_THIS))
            REPORT_ERROR(MSG_NEAR_MEMBER_IN_FAR);
        flags = AS_CLASS(base)->flags;
        CLASS_STATE.flags |= flags &
            (STF_CONSTRUCTOR_RUNS | STF_CPP | STF_ASSIGNMENT | STF_NOT_PUBLIC | STF_DESTRUCTOR | STF_CONSTRUCTOR);
        CLASS_STATE.member_flags |= flags & (STF_CONSTRUCTOR_RUNS | STF_ASSIGNMENT | STF_CONSTRUCTOR);
    }
    if (IS_REFERENCE(type) || CLASS_STATE.qualifiers & TA_CONST)
        CLASS_STATE.has_fixed_member = 1;
    is_union = CLASS_STATE.flags & STF_UNION;
    if (is_union) {
        offset = position = 0;
    } else {
        if (!width && CLASS_STATE.bits) {
            CLASS_STATE.size += (CLASS_STATE.bits + 8 - 1) / 8;
            CLASS_STATE.bits = 0;
        }
        if (OPTION_ALIGN)
            CLASS_STATE.size += (unsigned) CLASS_STATE.size % TYPE_ALIGNMENT(type);
        offset = CLASS_STATE.size;
        position = CLASS_STATE.bits;
    }
    member = ADD_MEMBER(name, 0, SC_MEMBER, type, member_flags, CLASS_STATE.qualifiers);
    member->value = offset;
    BIT_POSITION(member) = position;
    BIT_WIDTH(member) = width;
    if (is_union) {
        if (!width) {
            if (TYPE_SIZE(type) > CLASS_STATE.size)
                CLASS_STATE.size = TYPE_SIZE(type);
        } else if (KIND_SIZES[TK_SHORT].size > CLASS_STATE.size)
            CLASS_STATE.size = KIND_SIZES[TK_SHORT].size;
    } else if (!width)
        CLASS_STATE.size += TYPE_SIZE(type);
    else {
        CLASS_STATE.bits += width;
        if (!OPTION_ALIGN && CLASS_STATE.bits >= 8) {
            CLASS_STATE.size += CLASS_STATE.bits / 8;
            CLASS_STATE.bits %= 8;
        }
    }
    return member;
}

static void near pascal ADD_STATIC_MEMBER(NAME name, TYPE type)
{
    SYMBOL member;
    int segment;

    CLASS_STATE.flags |= STF_CPP;
    if (CLASS_STATE.flags & STF_UNION)
        REPORT_ERROR(MSG_STORAGE_NOT_ALLOWED, (char far *) STORAGE_TEXTS[SC_STATIC]);
    else if (name == CLASS_STATE.name)
        REPORT_NAME_ERROR(MSG_MEMBER_NAMED_AS_CLASS, name);
    if (CURRENT_SCOPE->outer->kind == SCOPE_FUNCTION)
        REPORT_ERROR(MSG_NOT_IN_LOCAL_CLASS, GET_TEXT(TEXT_NUMBER(TEXT_STATIC_MEMBER)));
    segment = BSS_SEGMENT;
    if (LAST_DECLARATION.distance == DIST_FAR || LAST_DECLARATION.distance != DIST_NEAR && CLASS_STATE.flags & STF_FAR_OBJECT ||
        type->kind == TK_ARRAY && type->attributes & TA_HUGE_ARRAY) {
        segment = -1;
        CLASS_STATE.qualifiers |= SYMF_FAR;
    }
    member = ADD_MEMBER(name, 0, SC_MEMBER, type, FNF_STATIC, CLASS_STATE.qualifiers);
    if (CLASS_STATE.flags & STF_EXPORT)
        member->flags |= SYMF_EXPORT;
    member->flags |= SYMF_USED;
    member->segment = segment;
}

static void near pascal ADD_ORDINARY_MEMBER(NAME name, TYPE type, byte storage)
{
    SYMBOL member;

    if (storage == SC_INLINE)
        REPORT_ERROR(MSG_STORAGE_NOT_ALLOWED, (char far *) STORAGE_TEXTS[SC_INLINE]);
    if (NO_TYPE_GIVEN && storage == 0 && !DECL_QUALIFIERS)
        REPORT_ERROR(MSG_TYPE_NAME_EXPECTED);
    if (LANGUAGE == LANG_ANSI && !TYPE_SIZE(type) && type != CLASS_STATE.type)
        REPORT_NAME_ERROR(MSG_SIZE_OF_UNKNOWN, name);
    member = ADD_DATA_MEMBER(name, type, 0, 0);
    if (CLASS_STATE.flags & STF_UNION && type->kind == TK_STRUCT) {
        unsigned flags;

        flags = AS_CLASS(type)->flags;
        if (flags & STF_CONSTRUCTOR)
            REPORT_ERROR(MSG_UNION_MEMBER_WITH, (char far *) SPELL_SYMBOL(member), GET_TEXT(TEXT_NUMBER(TEXT_CONSTRUCTOR)));
        else if (flags & STF_DESTRUCTOR)
            REPORT_ERROR(MSG_UNION_MEMBER_WITH, (char far *) SPELL_SYMBOL(member), GET_TEXT(TEXT_NUMBER(TEXT_DESTRUCTOR)));
        else if (flags & STF_ASSIGNMENT)
            REPORT_ERROR(MSG_UNION_MEMBER_WITH, (char far *) SPELL_SYMBOL(member), "operator=");
    }
}

/* the members of one declaration: TOKEN stands behind the specifiers, and TYPE is what they say */
static void near pascal PARSE_MEMBERS(TYPE type)
{
    enum StorageClass storage;
    TYPE member_type;
    NAME name;
    DECLARATOR declarator;
    int qualifiers;

    storage = DECL_STORAGE;
    qualifiers = CLASS_STATE.qualifiers;
    for (;;) {
        DECL_QUALIFIERS = qualifiers;
        if (TOKEN.kind == TOK_COLON) {          /* bits without a name */
            long value;
            unsigned width;

            if (storage == SC_STATIC)
                REPORT_ERROR(MSG_STATIC_BITFIELD);
            NEXT_TOKEN();
            if (!PARSE_CONSTANT_EXPR(CONST_BITFIELD, &value))
                continue;
            width = value;
            if (value > 16) {
                REPORT_ERROR(MSG_BITFIELD_TOO_LARGE);
                width = 1;
            }
            if (width == 0) {
                if (CLASS_STATE.bits) {
                    if (OPTION_ALIGN)
                        CLASS_STATE.size += KIND_SIZES[TK_SHORT].size;
                    else
                        CLASS_STATE.size += 1;
                    CLASS_STATE.bits = 0;
                }
            } else if (CLASS_STATE.bits + width > 16) {
                if (OPTION_ALIGN)
                    CLASS_STATE.size += KIND_SIZES[TK_SHORT].size;
                else
                    CLASS_STATE.size += 1;
                CLASS_STATE.bits = 0;
            }
            CLASS_STATE.bits += width;
            if (!OPTION_ALIGN && CLASS_STATE.bits > 8) {
                CLASS_STATE.size += CLASS_STATE.bits / 8;
                CLASS_STATE.bits %= 8;
            }
            if (TOKEN.kind == TOK_COMMA) {
                NEXT_TOKEN();
                continue;
            }
            if (TOKEN.kind != TOK_SEMICOLON)
                REPORT_AND_SKIP(MSG_SEMICOLON_MISSING);
            break;
        }
        PARAMETER_DEPTH = 1;
        declarator = PARSE_DECLARATOR(0, 2);
        PARAMETER_DEPTH = 0;
        if (!declarator)
            break;
        name = LAST_DECLARATION.name;
        member_type = BIND_DECLARATOR(declarator, type);
        CLASS_STATE.qualifiers = DECL_QUALIFIERS;
        if (TOKEN.kind == TOK_COLON && member_type->kind != TK_FUNCTION) {
            long value;
            unsigned width;

            if (storage == SC_STATIC)
                REPORT_ERROR(MSG_STATIC_BITFIELD);
            NEXT_TOKEN();
            if (!PARSE_CONSTANT_EXPR(CONST_BITFIELD, &value))
                continue;
            width = value;
            if (value > 16) {
                REPORT_ERROR(MSG_BITFIELD_TOO_LARGE);
                width = 1;
            }
            if (value <= 0)
                REPORT_ERROR(MSG_BITFIELD_EMPTY);
            if (width == 16)
                width = 0;
            if (CLASS_STATE.bits + width > 16) {
                if (OPTION_ALIGN)
                    CLASS_STATE.size += KIND_SIZES[TK_SHORT].size;
                else
                    CLASS_STATE.size += 1;
                CLASS_STATE.bits = 0;
            }
            if (member_type->kind <= TK_UCHAR) {
                if (value > 8) {
                    REPORT_ERROR(MSG_BITFIELD_TOO_LARGE);
                    width = 1;
                }
            } else if (member_type->kind > TK_UINT && member_type->kind != TK_ENUM) {
                REPORT_ERROR(MSG_BITFIELD_INTEGRAL);
                member_type = INT_TYPE;
            }
            ADD_DATA_MEMBER(name, member_type, 0, width);
        } else {
            if (LAST_DECLARATION.qualifier && LAST_DECLARATION.qualifier != CLASS_STATE.type) {
                if (LAST_DECLARATION.name_kind == NAME_CONVERSION)
                    REPORT_ERROR(MSG_NAME_WITH_QUALIFIER, (char far *) SPELL_CONVERSION(LAST_DECLARATION.conversion_type));
                else
                    REPORT_NAME_ERROR(MSG_NAME_WITH_QUALIFIER, name);
            }
            if (storage == SC_TYPEDEF) {
                if (LAST_DECLARATION.name_kind) {
                    REPORT_ERROR(MSG_IDENTIFIER_EXPECTED);
                    name = BLANK_NAME;
                } else if (name == CLASS_STATE.name)
                    REPORT_NAME_ERROR(MSG_MEMBER_NAMED_AS_CLASS, name);
                if (LAST_DECLARATION.distance == DIST_FAR && member_type->kind != TK_FUNCTION)
                    CLASS_STATE.qualifiers |= SYMF_FAR;
                DECLARE_MEMBER(name, 0, SC_TYPEDEF, member_type, CLASS_STATE.qualifiers);
            } else if (member_type->kind == TK_FUNCTION) {
                if (DECLARE_MEMBER_FUNCTION(name, member_type, declarator->modifiers.distance, storage)) {
                    if (TOKEN.kind == TOK_SEMICOLON)
                        NEXT_TOKEN();
                    return;
                }
                if (TOKEN.kind != TOK_COMMA) {
                    if (TOKEN.kind == TOK_SEMICOLON)
                        NEXT_TOKEN();
                    return;
                }
                NEXT_TOKEN();
                continue;
            } else {
                if (CLASS_STATE.is_virtual)
                    REPORT_ERROR(MSG_VIRTUAL_DATA);
                if (LAST_DECLARATION.name_kind) {
                    REPORT_ERROR(MSG_OPERATOR_NOT_FUNCTION);
                    break;
                }
                if (member_type->kind == TK_STRUCT && AS_CLASS(member_type)->flags & STF_ABSTRACT)
                    REPORT_ERROR(MSG_ABSTRACT_CLASS, (char far *) SPELL_STRUCT(member_type));
                if (storage == SC_STATIC)
                    ADD_STATIC_MEMBER(name, member_type);
                else
                    ADD_ORDINARY_MEMBER(name, member_type, storage);
            }
        }
        if (TOKEN.kind == TOK_COMMA) {
            NEXT_TOKEN();
            continue;
        }
        if (TOKEN.kind != TOK_SEMICOLON)
            REPORT_AND_SKIP(TOKEN.kind == TOK_ASSIGN ? MSG_INITIALIZED_MEMBER : MSG_SEMICOLON_MISSING);
        break;
    }
    if (TOKEN.kind == TOK_SEMICOLON)
        NEXT_TOKEN();
}

/* a parameter that the program does not pass, in front of all others */
void far pascal ADD_FIRST_PARAMETER(TYPE function, NAME name, TYPE type)
{
    struct Param far *param = KEEP_ALLOC(sizeof(struct Param), KEEP_PARAM);

    param->next = function->more.params;
    function->more.params = param;
    param->wC = 0xFE;                   /* in no register (probably) */
    param->wD = 0xFF;
    param->name = name;
    param->type = type;
    param->qualifiers = PARAM_HIDDEN;
    if (name == KEYWORDS[TOK_THIS])
        param->qualifiers |= TA_CONST;
}

/* the type of this in a member function with these TA_... behind its parameters */
static TYPE near pascal THIS_TYPE(int qualifiers)
{
    int is_const, is_volatile;
    TYPE type;
    TYPE near *place;

    is_const = qualifiers & TA_CONST;
    is_volatile = qualifiers & TA_VOLATILE;
    if (is_const)
        place = is_volatile ? &CLASS_STATE.this_types[3] : &CLASS_STATE.this_types[1];
    else
        place = is_volatile ? &CLASS_STATE.this_types[2] : &CLASS_STATE.this_types[0];
    type = *place;
    if (!type)
        type = *place = NEW_POINTER_TYPE(CLASS_STATE.type, CLASS_STATE.this_kind, qualifiers & (TA_CONST | TA_VOLATILE), 0,
                                         CLASS_STATE.this_mode);
    return type;
}

/* a member function; TOKEN stands behind its declarator. 1 when the declaration ends here, because the function has a body. */
static int near pascal DECLARE_MEMBER_FUNCTION(NAME name, TYPE type, int distance, byte storage)
{
    SYMBOL member;
    long value;
    unsigned member_flags;
    unsigned flags;

    if (CLASS_STATE.flags & STF_UNION && CLASS_STATE.is_virtual)
        REPORT_ERROR(MSG_VIRTUAL_IN_UNION);
    if (CLASS_STATE.flags & STF_EXPORT) {
        if (!(type->attributes & FF_FAR) && !distance)
            type = NEW_FUNCTION_TYPE(type->target, type->more.params, type->mode, type->attributes & ~FF_NEAR | FF_FAR);
    }
    CLASS_STATE.flags |= STF_CPP;
    if (LAST_DECLARATION.name_kind == 0 && name == CLASS_STATE.name) {
        LAST_DECLARATION.name_kind = NAME_CONSTRUCTOR;
        name = CONSTRUCTOR_NAME;
    }
    if ((TOKEN.kind == TOK_LBRACE || TOKEN.kind == TOK_COLON && LAST_DECLARATION.name_kind == NAME_CONSTRUCTOR) && storage == 0)
        storage = SC_INLINE;
    flags = CLASS_STATE.qualifiers | (type->attributes & FF_FAR ? SYMF_FAR : SYMF_IN_NEAR_SEGMENT);
    member_flags = FNF_MEMBER_FUNCTION;
    if (storage == SC_STATIC || STATIC_WITH_INLINE)
        member_flags |= FNF_STATIC;
    if (storage == SC_INLINE)
        member_flags |= FNF_INLINE;
    switch (LAST_DECLARATION.name_kind) {
    case 0:                             /* match: does nothing */
        break;
    case NAME_OPERATOR:
        if (name == KEYWORDS[TOK_NEW] || name == KEYWORDS[TOK_DELETE])
            member_flags |= FNF_STATIC;
        if (name == KEYWORDS[TOK_ASSIGN]) {
            CLASS_STATE.flags |= STF_ASSIGNMENT;
            CLASS_STATE.has_assignment = 1;
        }
        break;
    case NAME_CONVERSION:
        if (!CLASS_STATE.no_type_given)
            REPORT_ERROR(MSG_CONVERSION_WITH_RESULT);
        type->target = LAST_DECLARATION.conversion_type;
        break;
    case NAME_DESTRUCTOR_KIND:
        if (!CLASS_STATE.no_type_given)
            REPORT_ERROR(MSG_DESTRUCTOR_WITH_RESULT);
        if (LAST_DECLARATION.this_qualifiers & (TA_CONST | TA_VOLATILE)) {
            LAST_DECLARATION.this_qualifiers &= ~(TA_CONST | TA_VOLATILE);
            REPORT_ERROR(MSG_NOT_CONST_OR_VOLATILE, GET_TEXT(TEXT_NUMBER(TEXT_A_DESTRUCTOR)));
        }
        if (storage && storage != SC_INLINE) {
            REPORT_ERROR(MSG_STORAGE_NOT_ALLOWED, (char far *) STORAGE_TEXTS[storage]);
            storage = 0;
            member_flags &= ~FNF_STATIC;
        }
        CLASS_STATE.has_destructor = 1;
        CLASS_STATE.flags |= STF_DESTRUCTOR;
        type->target = VOID_TYPE;
        ADD_FIRST_PARAMETER(type, DESTRUCTOR_FLAGS_NAME, BASIC_TYPES[TK_SHORT]);
        break;
    case NAME_CONSTRUCTOR:
        if (!CLASS_STATE.no_type_given)
            REPORT_ERROR(MSG_CONSTRUCTOR_WITH_RESULT);
        if (CLASS_STATE.is_virtual) {
            CLASS_STATE.is_virtual = 0;
            REPORT_ERROR(MSG_STORAGE_NOT_ALLOWED, "virtual");
        }
        if (LAST_DECLARATION.this_qualifiers & (TA_CONST | TA_VOLATILE)) {
            LAST_DECLARATION.this_qualifiers &= ~(TA_CONST | TA_VOLATILE);
            REPORT_ERROR(MSG_NOT_CONST_OR_VOLATILE, GET_TEXT(TEXT_NUMBER(TEXT_A_CONSTRUCTOR)));
        }
        if (storage && storage != SC_INLINE) {
            REPORT_ERROR(MSG_STORAGE_NOT_ALLOWED, (char far *) STORAGE_TEXTS[storage]);
            storage = 0;
            member_flags &= ~FNF_STATIC;
        }
        type->target = CLASS_STATE.this_types[0];
        CLASS_STATE.flags |= STF_CONSTRUCTOR_RUNS | STF_NOT_PUBLIC | STF_CONSTRUCTOR;
        CLASS_STATE.has_constructor = 1;
        if (CLASS_STATE.flags & STF_VIRTUAL_BASES)
            ADD_FIRST_PARAMETER(type, MAKE_VIRTUAL_NAME, BASIC_TYPES[TK_SHORT]);
        break;
    }
    if (!(member_flags & FNF_STATIC))
        ADD_FIRST_PARAMETER(type, KEYWORDS[TOK_THIS], THIS_TYPE(LAST_DECLARATION.this_qualifiers));
    if (TOKEN.kind == TOK_ASSIGN && PEEK_KIND() == TOK_LBRACKET) {
        NEXT_TOKEN();
        NEXT_TOKEN();
        if (PARSE_CONSTANT_EXPR(CONST_ARRAY_SIZE, &value)) {
            if (TOKEN.kind != TOK_RBRACKET)
                REPORT_TEXT_AND_SKIP(MSG_MISSING_BRACKET, GET_TEXT(TEXT_NUMBER(TEXT_DISPATCH_NUMBER)));
            else
                NEXT_TOKEN();
        }
        AS_CLASS(CLASS_STATE.type)->dispatched_functions++;
        CLASS_STATE.is_virtual = 1;
        CLASS_STATE.flags |= STF_DISPATCHED;
        member_flags |= FNF_DISPATCHED;
    }
    member = ADD_MEMBER(name, 0, SC_MEMBER, type, member_flags, flags | LAST_DECLARATION.this_qualifiers);
    AS_MEMBER(member)->virtual_index = value;
    member->segment = flags & SYMF_FAR ? -1 : CODE_SEGMENT;
    if (CLASS_STATE.flags & STF_EXPORT) {
        type->attributes |= FF_EXPORT;
        member->flags |= SYMF_EXPORT;
    }
    if (LAST_DECLARATION.name_kind && storage && storage != SC_INLINE) {
        if (storage == SC_STATIC || STATIC_WITH_INLINE) {
            if (name != KEYWORDS[TOK_NEW] && name != KEYWORDS[TOK_DELETE])
                REPORT_ERROR(MSG_CANNOT_BE_STATIC, (char far *) SPELL_SYMBOL(member));
        } else
            REPORT_ERROR(MSG_STORAGE_NOT_ALLOWED, (char far *) STORAGE_TEXTS[storage]);
    }
    AS_MEMBER(member)->virtual_index = MAKE_VIRTUAL(member);
    if (LAST_DECLARATION.name_kind == 0) {
        if (LAST_DECLARATION.mark) {
            struct Param far *param;
            struct Param far *previous;

            param = member->type->more.params;
            if (param)
                for (;;) {
                    previous = param;
                    param = param->next;
                    if (!param)
                        break;
                    if (previous->default_value && !param->default_value) {
                        if (previous->name)
                            REPORT_NAME_ERROR(MSG_DEFAULT_MISSING_AFTER, previous->name);
                        else
                            REPORT_ERROR(MSG_DEFAULT_MISSING);
                        break;
                    }
                }
        }
    } else {
        if (LAST_DECLARATION.mark && LAST_DECLARATION.name_kind == NAME_OPERATOR && name != KEYWORDS[TOK_NEW] &&
            name != KEYWORDS[TOK_DELETE])
            REPORT_ERROR(MSG_OPERATOR_WITH_DEFAULT);
        CHECK_OPERATOR_FUNCTION(member);
    }
    if (TOKEN.kind == TOK_SEMICOLON || TOKEN.kind == TOK_COMMA) {
        if (CURRENT_SCOPE->outer->kind == SCOPE_FUNCTION)
            REPORT_ERROR(MSG_NOT_IN_LOCAL_CLASS, GET_TEXT(TEXT_NUMBER(TEXT_FUNCTION_WITHOUT_BODY)));
        return 0;
    }
    if (TOKEN.kind == TOK_ASSIGN) {
        if (!AS_MEMBER(member)->virtual_index)
            REPORT_ERROR(MSG_PURE_NOT_VIRTUAL, (char far *) SPELL_SYMBOL(member));
        if (CLASS_STATE.in_its_functions) {
            REPORT_NAME_ERROR(MSG_PURE_IN_USED_CLASS, CLASS_STATE.name);
            CLASS_STATE.in_its_functions = 0;
        }
        AS_CLASS(CLASS_STATE.type)->flags |= STF_ABSTRACT;
        if (NEXT_TOKEN() != TOK_INT_CONST || TOKEN.value.number) {
            REPORT_AND_SKIP(MSG_BAD_PURE_FUNCTION);
            return 0;
        }
        NEXT_TOKEN();
        if (TOKEN.kind != TOK_SEMICOLON && TOKEN.kind != TOK_COMMA)
            REPORT_AND_SKIP(MSG_BAD_DECLARATION_END);
        else if (CURRENT_SCOPE->outer->kind == SCOPE_FUNCTION)
            REPORT_ERROR(MSG_NOT_IN_LOCAL_CLASS, GET_TEXT(TEXT_NUMBER(TEXT_FUNCTION_WITHOUT_BODY)));
        AS_MEMBER(member)->flags |= FNF_PURE;
        return 0;
    }
    if (TOKEN.kind == TOK_COLON) {
        if (LAST_DECLARATION.name_kind != NAME_CONSTRUCTOR) {
            REPORT_AND_SKIP(MSG_BAD_DECLARATION_END);
            return 1;
        }
    } else if (TOKEN.kind != TOK_LBRACE) {
        REPORT_AND_SKIP(MSG_BAD_DECLARATION_END);
        return 0;
    }
    KEEP_INLINE_BODY(member);
    CLASS_STATE.has_bodies = 1;
    if (TOKEN.kind == TOK_RBRACE)
        NEXT_TOKEN();
    return 1;
}

/* the one of FUNCTION and its overloaded ones that has the parameters of TYPE; for functions that are not members */
SYMBOL far pascal FIND_OVERLOADED(SYMBOL function, TYPE type)
{
    TYPE own_type;
    int similar;
    struct Param far *a;
    struct Param far *b;
    TYPE type_a, type_b;
    int qualifiers_a, qualifiers_b;
    struct AnySymbol other;

    do {
        own_type = function->type;
        similar = 0;
        if (AS_FUNCTION(function)->template_params)
            TEMPLATE_MAY_MATCH = 1;
        if ((own_type->attributes & FF_ELLIPSIS) != (type->attributes & FF_ELLIPSIS))
            goto differs;
        for (a = own_type->more.params, b = type->more.params; a && b; a = a->next, b = b->next) {
            type_a = a->type;
            qualifiers_a = a->qualifiers & (TA_CONST | TA_VOLATILE);
            type_b = b->type;
            qualifiers_b = b->qualifiers & (TA_CONST | TA_VOLATILE);
            if (type_a != type_b) {
                if (!TYPES_COMPATIBLE(a->type, b->type, COMPARE_EXACTLY)) {
                    if (!DIFFER_BY_REFERENCE(type_a, type_b))
                        goto differs;
                    if (qualifiers_a != qualifiers_b)
                        goto differs;
                    similar = 1;
                }
            } else if (qualifiers_a != qualifiers_b)
                similar = 1;
        }
        if (a == b) {
            if (!similar)
                return function;
            ((SYMBOL) &other)->name = function->name;
            ((SYMBOL) &other)->type = type;
            ((SYMBOL) &other)->storage = SC_GLOBAL;
            ((SYMBOL) &other)->flags = 0;
            AS_FUNCTION(&other)->kind = FK_ORDINARY;
            REPORT_ERROR(MSG_INDISTINGUISHABLE, (char far *) SPELL_SYMBOL((SYMBOL) &other), (char far *) SPELL_SYMBOL(function));
            return 0;
        }
differs:
        function = AS_FUNCTION(function)->overloaded;
    } while (function);
    return function;
}

/* FUNCTION takes the place of FIRST, which now comes after it, both in the list of the name and among the overloaded ones */
static void near pascal PUT_IN_FRONT(SYMBOL first, SYMBOL function)
{
    SYMBOL previous;
    SYMBOL symbol;

    symbol = FIRST_OF_NAME(first->name);
    previous = 0;
    while (symbol != first) {
        previous = symbol;
        symbol = NEXT_OF_NAME(symbol);
    }
    if (previous)
        NEXT_OF_NAME(previous) = function;
    else
        FIRST_OF_NAME(first->name) = function;
    NEXT_OF_NAME(function) = first;
    symbol = first;
    do {
        previous = symbol;
        symbol = AS_FUNCTION(symbol)->overloaded;
    } while (symbol != function);
    AS_FUNCTION(previous)->overloaded = AS_FUNCTION(function)->overloaded;
    AS_FUNCTION(function)->overloaded = first;
}

/* the default values that the new declaration gives go into the old one */
static void near pascal TAKE_DEFAULT_VALUES(TYPE old, TYPE new)
{
    struct Param far *param;
    struct Param far *old_param;
    NAME name;
    NAME redeclared;
    int old_has, new_has;

    old_has = 0;
    old_param = old->more.params;
    new_has = 0;
    param = new->more.params;
    do {
        if ((old_param->qualifiers | param->qualifiers) & PARAM_HIDDEN) {
            SKIP_HIDDEN(old_param);
            SKIP_HIDDEN(param);
            if (!old_param || !param)
                break;
        }
        if (old_param->default_value && !old_has) {
            name = old_param->name;
            old_has = 1;
        }
        if (param->default_value) {
            if (old_has) {
                redeclared = param->name;
                if (!redeclared)
                    redeclared = old_param->name;
                if (redeclared)
                    REPORT_NAME_ERROR(MSG_DEFAULT_REDECLARED_FOR, redeclared);
                else
                    REPORT_ERROR(MSG_DEFAULT_REDECLARED);
                return;
            }
            old_param->default_value = param->default_value;
            if (!new_has) {
                name = old_param->name;
                new_has = 1;
            }
        } else if (new_has && !old_has) {
            if (name)
                REPORT_NAME_ERROR(MSG_DEFAULT_MISSING_AFTER, name);
            else
                REPORT_ERROR(MSG_DEFAULT_MISSING);
            return;
        }
        old_param = old_param->next;
        param = param->next;
    } while (old_param && param);
}

/* the overloaded function with the parameters of TYPE, known already or made after FUNCTION */
SYMBOL far pascal DECLARE_OVERLOADED(SYMBOL function, TYPE type)
{
    SYMBOL symbol;

    symbol = FIND_OVERLOADED(function, type);
    if (symbol) {
        if (!TYPES_COMPATIBLE(symbol->type->target, type->target, COMPARE_EXACTLY))
            REPORT_ERROR(MSG_REDECLARED_TYPE, (char far *) SPELL_SYMBOL(symbol));
        return symbol;
    }
    symbol = NEW_SYMBOL(function->name, SC_EXTERN, type, function->segment, function->flags, GLOBAL_SCOPE);
    SYMBOL_SPACE(symbol) = SPACE_HIDDEN;
    AS_FUNCTION(symbol)->overloaded = AS_FUNCTION(function)->overloaded;
    AS_FUNCTION(function)->overloaded = symbol;
    return symbol;
}

/* the names of the parameters in the last declaration are the ones that count */
static void near pascal COPY_PARAMETER_NAMES(struct Param far *to, struct Param far *from)
{
    SKIP_HIDDEN(to);
    while (to) {
        to->name = from->name;
        to = to->next;
        from = from->next;
    }
}

static char near *LANGUAGE_NAMES[] = { "", "C", "C++", "PASCAL" };      /* by enum Language */

/* a function in C++ that stands outside of a class; LAST_DECLARATION has its name. IS_MEMBER says whether it is one of a class. */
SYMBOL far pascal DECLARE_CPP_FUNCTION(SCOPE scope, byte storage, TYPE type, int segment, unsigned flags, int _ss *is_member)
{
    SYMBOL symbol;
    enum Language language;

    language = CURRENT_LINKAGE;
    if (CURRENT_LINKAGE == 0)
        language = LANGUAGE_CPP;
    if (!segment) {
        segment = CODE_SEGMENT;
        if (flags & SYMF_FAR)
            segment = -1;
    }
    TEMPLATE_MAY_MATCH = 0;
    if (LAST_DECLARATION.qualifier) {
        *is_member = 1;
        if (LAST_DECLARATION.name_kind == NAME_CONVERSION) {
            if (!NO_TYPE_GIVEN)
                REPORT_ERROR(MSG_CONVERSION_WITH_RESULT);
            type->target = LAST_DECLARATION.conversion_type;
        }
        symbol = FIND_MEMBER(LAST_DECLARATION.name, LAST_DECLARATION.qualifier);
        if (symbol)
            symbol = FIND_SAME_FUNCTION(symbol, type, flags, 0);
        if (symbol) {
            if (symbol->flags & flags & SYMF_ASSIGNED)
                REPORT_ERROR(MSG_BODY_ALREADY_DEFINED, (char far *) SPELL_SYMBOL(symbol));
            else if (!(flags & SYMF_ASSIGNED))
                REPORT_ERROR(MSG_DECLARED_OUTSIDE, (char far *) SPELL_SYMBOL(symbol));
            else if (AS_MEMBER(symbol)->kind < FK_CONVERSION &&
                     !TYPES_COMPATIBLE(symbol->type->target, type->target, COMPARE_EXACTLY))
                REPORT_ERROR(MSG_NOT_A_MEMBER, (char far *) SPELL_SYMBOL(symbol),
                             (char far *) SPELL_STRUCT(LAST_DECLARATION.qualifier));
            else if ((symbol->flags & SYMF_FAR) != (flags & SYMF_FAR))
                REPORT_ERROR(MSG_REDECLARED_TYPE, (char far *) SPELL_SYMBOL(symbol));
            else {
                COPY_PARAMETER_NAMES(symbol->type->more.params, type->more.params);
                if (LAST_DECLARATION.mark)
                    TAKE_DEFAULT_VALUES(symbol->type, type);
            }
        } else {
            symbol = KEEP_ALLOC(sizeof(struct MemberSymbol), KEEP_SYMBOL);
            symbol->name = LAST_DECLARATION.name;
            symbol->storage = SC_MEMBER;
            SYMBOL_SPACE(symbol) = 0;
            symbol->type = type;
            symbol->flags = flags | SYMF_ASSIGNED | SYMF_IN_NEAR_SEGMENT;
            AS_MEMBER(symbol)->flags = FNF_MEMBER_FUNCTION;
            MEMBER_OWNER(symbol) = LAST_DECLARATION.qualifier;
            AS_MEMBER(symbol)->kind = LAST_DECLARATION.name_kind;
            REPORT_ERROR(MSG_NOT_A_MEMBER, (char far *) SPELL_SYMBOL(symbol), (char far *) SPELL_STRUCT(LAST_DECLARATION.qualifier));
            return 0;
        }
        goto known;
    }
    *is_member = 0;
    if (flags & (TA_CONST | TA_VOLATILE))
        REPORT_ERROR(MSG_QUALIFIED_ORDINARY);
    if (LAST_DECLARATION.name == MAIN_NAME)
        language = LANGUAGE_C;
    if (scope == GLOBAL_SCOPE) {
        int number;

in_file:
        number = scope->names.number;
        /* match: only the segment is compared with 0 */
        for (symbol = FIRST_OF_NAME(LAST_DECLARATION.name); (void _seg *) symbol; symbol = NEXT_OF_NAME(symbol))
            if (SCOPE_NUMBER(symbol) == number && (SYMBOL_SPACE(symbol) == 0 || SYMBOL_SPACE(symbol) == SPACE_HIDDEN))
                break;
    } else {
        for (symbol = scope->names.symbols; symbol; symbol = NEXT_IN_SCOPE(symbol))
            if (symbol->name == LAST_DECLARATION.name && SYMBOL_SPACE(symbol) == 0)
                break;
        if (symbol && symbol->storage == SC_EXTERN) {
            scope = GLOBAL_SCOPE;
            goto in_file;
        }
    }
    if (symbol) {
        SYMBOL first;

        switch (symbol->storage) {
        case SC_TAG:
            goto declare;
        case SC_INTRINSIC:
            if (!symbol->type) {
                symbol->type = type;
                AS_FUNCTION(symbol)->language = language;
                if (INLINE_INTRINSICS)
                    SWITCH_INTRINSIC(symbol, (byte) INLINE_INTRINSICS);
                return symbol;
            }
            break;
        case SC_GLOBAL:
        case SC_EXTERN:
        case SC_STATIC:
        case SC_BLOCK_STATIC:
            if (symbol->type->kind == TK_FUNCTION)
                break;
        default:
            REPORT_MULTIPLE_DECLARATION(LAST_DECLARATION.name);
            goto known;
        }
        first = symbol;
        symbol = FIND_OVERLOADED(symbol, type);
        if (symbol) {
            if (!TYPES_COMPATIBLE(symbol->type->target, type->target, COMPARE_EXACTLY))
                REPORT_ERROR(MSG_REDECLARED_TYPE, (char far *) SPELL_SYMBOL(symbol));
            else if (symbol->type->mode != type->mode)
                REPORT_ERROR(MSG_REDECLARED_TYPE, (char far *) SPELL_SYMBOL(symbol));
            else if (symbol->flags & flags & SYMF_ASSIGNED)
                REPORT_ERROR(MSG_BODY_ALREADY_DEFINED, (char far *) SPELL_SYMBOL(symbol));
            else {
                int attributes, old_attributes;

                attributes = type->attributes;
                old_attributes = symbol->type->attributes;
                if ((attributes & ~FF_MAY_DIFFER) != (old_attributes & ~FF_MAY_DIFFER))
                    REPORT_ERROR(MSG_REDECLARED_TYPE, (char far *) SPELL_SYMBOL(symbol));
            }
            if (symbol->segment && symbol->segment != -1)
                segment = symbol->segment;
            if (LANGUAGE == LANG_ANSI && storage == SC_STATIC && symbol->storage == SC_EXTERN)
                REPORT_SYMBOL_WARNING(MSG_EXTERNAL_AND_STATIC, symbol);
            if (LAST_DECLARATION.mark)
                TAKE_DEFAULT_VALUES(symbol->type, type);
            if (CURRENT_LINKAGE && AS_FUNCTION(symbol)->language != CURRENT_LINKAGE)
                REPORT_ERROR(MSG_OTHER_LANGUAGE, (char far *) SPELL_SYMBOL(symbol),
                             (char far *) LANGUAGE_NAMES[AS_FUNCTION(symbol)->language]);
            COPY_PARAMETER_NAMES(symbol->type->more.params, type->more.params);
            if (SYMBOL_SPACE(symbol) == SPACE_HIDDEN) {
                SYMBOL_SPACE(symbol) = 0;
                if (SYMBOL_SPACE(first) == SPACE_HIDDEN)
                    PUT_IN_FRONT(first, symbol);
            }
            goto known;
        }
        if (language == LANGUAGE_C) {
            SYMBOL other;

            other = first;
            do {
                if (AS_FUNCTION(other)->language == LANGUAGE_C) {
                    if (LAST_DECLARATION.name == MAIN_NAME)
                        REPORT_ERROR(MSG_MAIN_OVERLOADED);
                    else
                        REPORT_ERROR(MSG_TWO_C_FUNCTIONS);
                    break;
                }
                other = AS_FUNCTION(other)->overloaded;
            } while (other);
        }
        symbol = NEW_SYMBOL(LAST_DECLARATION.name, storage, type, segment, flags, scope);
        AS_FUNCTION(symbol)->kind = LAST_DECLARATION.name_kind;
        AS_FUNCTION(symbol)->language = language;
        AS_FUNCTION(symbol)->overloaded = AS_FUNCTION(first)->overloaded;
        AS_FUNCTION(first)->overloaded = symbol;
        if (scope == GLOBAL_SCOPE && SYMBOL_SPACE(first) == SPACE_HIDDEN)
            PUT_IN_FRONT(first, symbol);
    } else {
declare:
        symbol = DECLARE_SYMBOL(LAST_DECLARATION.name, scope, 0, storage, type, segment, flags);
        AS_FUNCTION(symbol)->kind = LAST_DECLARATION.name_kind;
        AS_FUNCTION(symbol)->language = language;
    }
    if (LAST_DECLARATION.mark) {
        if (LAST_DECLARATION.name_kind == NAME_OPERATOR && LAST_DECLARATION.name != KEYWORDS[TOK_NEW] &&
            LAST_DECLARATION.name != KEYWORDS[TOK_DELETE])
            REPORT_ERROR(MSG_OPERATOR_WITH_DEFAULT);
        else {
            struct Param far *param;
            struct Param far *previous;

            param = type->more.params;
            if (param)
                for (;;) {
                    previous = param;
                    param = param->next;
                    if (!param)
                        break;
                    if (previous->default_value && !param->default_value) {
                        if (previous->name)
                            REPORT_NAME_ERROR(MSG_DEFAULT_MISSING_AFTER, previous->name);
                        else
                            REPORT_ERROR(MSG_DEFAULT_MISSING);
                        break;
                    }
                }
        }
    }
known:
    symbol->flags |= flags & SYMF_ASSIGNED;
    symbol->segment = segment;
    if (LAST_DECLARATION.name_kind)
        CHECK_OPERATOR_FUNCTION(symbol);
    return symbol;
}

/* friend ...; TYPE is what the specifiers said */
static void near pascal PARSE_FRIEND(TYPE type)
{
    DECLARATOR declarator;
    SYMBOL symbol;

    CLASS_STATE.flags |= STF_CPP;
    if (DECL_STORAGE)
        REPORT_ERROR(MSG_STORAGE_NOT_ALLOWED, (char far *) STORAGE_TEXTS[DECL_STORAGE]);
    if (CLASS_STATE.is_virtual)
        REPORT_ERROR(MSG_STORAGE_NOT_ALLOWED, "virtual");
    if (TOKEN.kind == TOK_SEMICOLON) {
        if (type->kind == TK_STRUCT && AS_CLASS(type)->tag) {
            ADD_FRIEND_CLASS(CLASS_STATE.type, type);
            NEXT_TOKEN();
            return;
        }
        REPORT_ERROR(MSG_BAD_FRIEND);
        goto end;
    }
    if (CLASS_STATE.no_type_given && TOKEN.kind == TOK_IDENT && PEEK_TOKEN() == TOK_SEMICOLON) {
        symbol = FIND_IN_SCOPE(TOKEN.value.name, SPACE_TAG, GLOBAL_SCOPE);
        if (symbol) {
            type = symbol->type;
            if (type->kind != TK_STRUCT) {
                REPORT_ERROR(MSG_BAD_FRIEND);
                NEXT_TOKEN();
                NEXT_TOKEN();
                return;
            }
        } else {
            int class_flags;

            class_flags = 0;
            if (FAR_VTABLES)
                class_flags = STF_FAR_THIS | STF_FAR_OBJECT;
            else if (MODEL_FAR_DATA || DS_IS_NOT_SS)
                class_flags = STF_FAR_THIS;
            type = NEW_STRUCT_TYPE(class_flags);
            AS_CLASS(type)->tag = DECLARE_SYMBOL(TOKEN.value.name, GLOBAL_SCOPE, SPACE_TAG, SC_TAG, type, 0, 0);
        }
        ADD_FRIEND_CLASS(CLASS_STATE.type, type);
        NEXT_TOKEN();
        NEXT_TOKEN();
        return;
    }
    PARAMETER_DEPTH = 1;
    declarator = PARSE_DECLARATOR(0, 2);
    PARAMETER_DEPTH = 0;
    if (!declarator)
        goto end;
    type = BIND_DECLARATOR(declarator, type);
    if (type->kind == TK_FUNCTION) {
        unsigned flags;

        flags = type->attributes & FF_FAR ? SYMF_FAR : SYMF_IN_NEAR_SEGMENT;
        if (type->mode == CONV_PASCAL)
            flags |= SYMF_PASCAL;
        else if (type->mode == CONV_FASTCALL)
            flags |= SYMF_FASTCALL;
        flags |= LAST_DECLARATION.this_qualifiers & (TA_CONST | TA_VOLATILE);
        if (!LAST_DECLARATION.qualifier) {
            int is_member;

            TEMPLATE_MAY_MATCH = 0;
            symbol = DECLARE_CPP_FUNCTION(GLOBAL_SCOPE, SC_EXTERN, type, 0, flags, &is_member);
            if (TEMPLATE_MAY_MATCH)
                MATCH_TEMPLATES(symbol);
        } else {
            if (LAST_DECLARATION.name_kind == NAME_CONVERSION) {
                if (!NO_TYPE_GIVEN)
                    REPORT_ERROR(MSG_CONVERSION_WITH_RESULT);
                type->target = LAST_DECLARATION.conversion_type;
            }
            symbol = FIND_MEMBER(LAST_DECLARATION.name, LAST_DECLARATION.qualifier);
            if (symbol)
                symbol = FIND_SAME_FUNCTION(symbol, type, flags, 0);
            if (!symbol) {
                struct AnySymbol other;

                ((SYMBOL) &other)->name = LAST_DECLARATION.name;
                ((SYMBOL) &other)->storage = SC_MEMBER;
                SYMBOL_SPACE((SYMBOL) &other) = 0;
                ((SYMBOL) &other)->type = type;
                ((SYMBOL) &other)->flags = flags;
                AS_MEMBER(&other)->flags = FNF_MEMBER_FUNCTION;
                AS_MEMBER(&other)->owner = LAST_DECLARATION.qualifier;
                AS_MEMBER(&other)->kind = LAST_DECLARATION.name_kind;
                REPORT_ERROR(MSG_NOT_A_MEMBER, (char far *) SPELL_SYMBOL((SYMBOL) &other),
                             (char far *) SPELL_STRUCT(LAST_DECLARATION.qualifier));
                goto end;
            }
        }
        ADD_FRIEND_FUNCTION(CLASS_STATE.type, symbol);
        if (TOKEN.kind == TOK_LBRACE) {
            if (symbol->flags & SYMF_ASSIGNED)
                REPORT_ERROR(MSG_BODY_ALREADY_DEFINED, (char far *) SPELL_SYMBOL(symbol));
            else {
                struct SymbolList far *entry;

                entry = HEAP_ALLOC(sizeof(struct SymbolList));
                entry->symbol = symbol;
                entry->next = CLASS_STATE.friend_bodies;
                CLASS_STATE.friend_bodies = entry;
            }
            KEEP_INLINE_BODY(symbol);
            if (TOKEN.kind == TOK_RBRACE)
                NEXT_TOKEN();
        }
    } else
        REPORT_ERROR(MSG_BAD_FRIEND);
end:
    if (TOKEN.kind == TOK_SEMICOLON)
        NEXT_TOKEN();
}

/* the constructor X(X&) or X(const X&) of TYPE that can be used, or 0; ONLY_CHANGING: 0 as well when there is one for a const X */
SYMBOL far pascal FIND_COPY_FUNCTION(TYPE type, int only_changing)
{
    SYMBOL function;
    SYMBOL found;
    struct Param far *param;
    struct Param far *next;
    TYPE param_type;

    found = 0;
    for (function = FIND_MEMBER(CONSTRUCTOR_NAME, type); function; function = AS_MEMBER(function)->overloaded) {
        param = function->type->more.params;
        SKIP_HIDDEN(param);
        if (!param)
            continue;
        next = param->next;
        if (next && !next->default_value)
            continue;
        param_type = param->type;
        if (IS_REFERENCE(param_type) && param_type->target == type) {
            if (only_changing) {
                if (param_type->attributes & TA_CONST)
                    return 0;
                if (found)
                    return 0;
                found = function;
            } else if (ACCESS_OF(function) != ACCESS_PRIVATE)
                return function;
        }
    }
    return found;
}

/* the constructor of TYPE that can be used without arguments, or 0 */
SYMBOL far pascal FIND_PLAIN_CONSTRUCTOR(TYPE type)
{
    SYMBOL function;
    struct Param far *param;

    for (function = FIND_MEMBER(CONSTRUCTOR_NAME, type); function; function = AS_MEMBER(function)->overloaded) {
        param = function->type->more.params;
        SKIP_HIDDEN(param);
        if ((!param || param->default_value) && ACCESS_OF(function) != ACCESS_PRIVATE)
            return function;
    }
    return function;
}

/* declares a member function that the compiler makes when it is used; POSSIBLE: 0 when a base or a member does not allow it */
static void near pascal ADD_MADE_FUNCTION(NAME name, TYPE type, byte kind, byte made, int possible)
{
    int flags;
    SYMBOL member;

    if (!possible)
        made |= MADE_IMPOSSIBLE;
    LAST_DECLARATION.name_kind = kind;
    flags = MODEL_FAR_CODE ? SYMF_ASSIGNED | SYMF_FAR : SYMF_ASSIGNED;
    member = ADD_MEMBER(name, 0, SC_MEMBER, type, FNF_MEMBER_FUNCTION | FNF_EXPANDS | FNF_INLINE | FNF_HIDDEN, flags);
    AS_MEMBER(member)->more.made = made;
    member->segment = -1;
    if (kind == FK_DESTRUCTOR)
        AS_MEMBER(member)->virtual_index = MAKE_VIRTUAL(member);
}

/* FUNCTION is that of a base or member. *POSSIBLE becomes 0 when it cannot be used. Gives 1 when its parameter is a const X&. */
static int near pascal CHECK_PART(SYMBOL function, int _ss *possible)
{
    struct Param far *param;
    TYPE type;

    if (!function || ACCESS_OF(function) == ACCESS_PRIVATE) {
        *possible = 0;
        return 0;
    }
    param = function->type->more.params;
    SKIP_HIDDEN(param);
    if (param) {
        type = param->type;
        if (IS_REFERENCE(type))
            return type->attributes & TA_CONST;
    }
    return 0;
}

static TYPE near pascal REFERENCE_TO_CLASS(int qualifiers)
{
    return MAKE_POINTER_TYPE(CLASS_STATE.type, qualifiers | TA_REFERENCE, 0,
                             CLASS_STATE.flags & STF_FAR_THIS ? DIST_FAR : DIST_NEAR);
}

/* whether one of the bases has hidden bytes before a virtual base; nothing calls this */
static int near pascal BASES_HAVE_HIDDEN_MEMBERS(struct Base far *bases)
{
    TYPE type;
    struct VirtualBase far *virtual_base;

    for (; bases; bases = bases->next) {
        type = bases->type;
        for (virtual_base = AS_CLASS(type)->virtual_bases; virtual_base; virtual_base = virtual_base->next)
            if (virtual_base->flags & VBF_HIDDEN)
                return 1;
        if (BASES_HAVE_HIDDEN_MEMBERS(AS_CLASS(type)->bases))
            return 1;
    }
    return 0;
}

/* pure functions of the bases that the class does not define become pure functions of the class; whether there are any */
static int near pascal ADD_PURE_FUNCTIONS(TYPE type)
{
    struct Base far *base;
    SYMBOL member;
    SYMBOL function;
    SYMBOL own;
    int count;

    count = 0;
    for (base = AS_CLASS(type)->bases; base; base = base->next)
        for (member = AS_CLASS(base->type)->members; member; member = member->next) {
            if (member->storage != SC_MEMBER)
                continue;
            if (member->type->kind != TK_FUNCTION)
                continue;
            for (function = member; function; function = AS_MEMBER(function)->overloaded) {
                if (!(AS_MEMBER(function)->flags & FNF_PURE))
                    continue;
                own = FIND_MEMBER(function->name, type);
                if (own) {
                    own = FIND_SAME_FUNCTION(own, function->type, function->flags, 0);
                    if (own)
                        continue;
                }
                count = 1;
                own = ADD_MEMBER(function->name, 0, SC_MEMBER, function->type, AS_MEMBER(function)->flags, function->flags);
                AS_MEMBER(own)->kind = AS_MEMBER(function)->kind;
                AS_MEMBER(own)->virtual_index = AS_MEMBER(function)->virtual_index;
            }
        }
    return count;
}

/* after the last member: declares the functions that the compiler makes, and decides how large an object is */
static void near pascal FINISH_CLASS(void)
{
    TYPE type;
    unsigned long size;
    unsigned own_size;
    struct Base far *base;
    int copy_of_const, assign_const;
    int check_members;
    int make_assignment, can_assign;
    int make_copy, can_copy;
    int make_constructor, can_construct;
    int make_destructor, can_destroy;
    unsigned flags;

    type = CLASS_STATE.type;
    flags = AS_CLASS(type)->flags | CLASS_STATE.flags;
    if (CLASS_STATE.vtable_size || CLASS_STATE.flags & (STF_DISPATCHED | STF_VIRTUAL))
        flags |= STF_VIRTUAL | STF_CPP | STF_ASSIGNMENT | STF_NOT_PUBLIC | STF_CONSTRUCTOR;
    copy_of_const = assign_const = 1;
    if (CLASS_STATE.bits) {
        if (OPTION_ALIGN)
            CLASS_STATE.size += KIND_SIZES[TK_SHORT].size;
        else
            CLASS_STATE.size += 1;
    }
    base = AS_CLASS(type)->bases;
    if (base) {
        flags |= STF_CPP | STF_NOT_PUBLIC;
        if (!(base->flags & BASE_TABLE))
            flags |= STF_CONSTRUCTOR_RUNS;
        do {
            TYPE base_type;
            unsigned base_flags;

            base_type = base->type;
            base_flags = AS_CLASS(base_type)->flags;
            flags |= base_flags & (STF_CONSTRUCTOR_RUNS | STF_DISPATCHED | STF_ASSIGNMENT | STF_DESTRUCTOR |
                                   STF_CONSTRUCTOR | STF_FAR_OBJECT | STF_FAR_THIS);
            base = base->next;
        } while (base);
        if (flags & STF_VIRTUAL_BASES)
            flags |= STF_CONSTRUCTOR_RUNS | STF_ASSIGNMENT | STF_CONSTRUCTOR;
    }
    check_members = make_destructor = can_destroy = make_assignment = can_assign =
        make_constructor = can_construct = make_copy = can_copy = 0;
    if (CLASS_STATE.has_fixed_member && !CLASS_STATE.has_constructor)
        check_members = 1;
    if (flags & STF_ASSIGNMENT && !CLASS_STATE.has_assignment) {
        make_assignment = 1;
        if (CLASS_STATE.has_fixed_member)
            can_assign = 0;
        else {
            if (CLASS_STATE.member_flags & STF_ASSIGNMENT)
                check_members = 1;
            can_assign = 1;
        }
    }
    if (flags & STF_CONSTRUCTOR && !CLASS_STATE.has_constructor) {
        make_constructor = can_construct = 1;
        if (CLASS_STATE.member_flags & STF_CONSTRUCTOR)
            check_members = 1;
    }
    if (flags & STF_CONSTRUCTOR && !CLASS_STATE.has_copy_constructor) {
        make_copy = can_copy = 1;
        if (CLASS_STATE.member_flags & STF_CONSTRUCTOR)
            check_members = 1;
    }
    if (flags & STF_DESTRUCTOR && !CLASS_STATE.has_destructor) {
        make_destructor = can_destroy = 1;
        if (CLASS_STATE.member_flags & STF_DESTRUCTOR)
            check_members = 1;
    }
    if (CLASS_STATE.has_abstract_base && ADD_PURE_FUNCTIONS(type) && !(flags & STF_ABSTRACT)) {
        if (CLASS_STATE.in_its_functions) {
            REPORT_NAME_ERROR(MSG_PURE_IN_USED_CLASS, CLASS_STATE.name);
            CLASS_STATE.in_its_functions = 0;
        }
        flags |= STF_ABSTRACT;
    }
    if (check_members) {
        SYMBOL member;
        TYPE member_type;
        SYMBOL function;
        unsigned member_flags;

        for (member = CLASS_STATE.members; member; member = member->next) {
            if (member->storage != SC_MEMBER || member->type->kind == TK_FUNCTION || AS_MEMBER(member)->flags & FNF_STATIC)
                continue;
            for (member_type = member->type; member_type->kind == TK_ARRAY; member_type = member_type->target)
                ;
            if (!CLASS_STATE.has_constructor) {
                if (IS_REFERENCE(member_type))
                    REPORT_ERROR(MSG_NEEDS_CONSTRUCTOR, GET_TEXT(TEXT_NUMBER(TEXT_REFERENCE)), (char far *) SPELL_SYMBOL(member));
                if (member->flags & TA_CONST)
                    REPORT_ERROR(MSG_NEEDS_CONSTRUCTOR, GET_TEXT(TEXT_NUMBER(TEXT_CONSTANT)), (char far *) SPELL_SYMBOL(member));
            }
            if (member_type->kind != TK_STRUCT)
                continue;
            member_flags = AS_CLASS(member_type)->flags;
            if (can_assign && member_flags & STF_ASSIGNMENT) {
                function = FIND_MEMBER(KEYWORDS[TOK_ASSIGN], member_type);
                assign_const &= CHECK_PART(function, &can_assign);
            }
            if (can_copy && member_flags & STF_CONSTRUCTOR) {
                function = FIND_COPY_FUNCTION(member_type, 0);
                copy_of_const &= CHECK_PART(function, &can_copy);
            }
            if (can_construct && member_flags & STF_CONSTRUCTOR) {
                function = FIND_PLAIN_CONSTRUCTOR(member_type);
                CHECK_PART(function, &can_construct);
            }
            if (can_destroy && member_flags & STF_DESTRUCTOR) {
                function = FIND_MEMBER(DESTRUCTOR_NAME, member_type);
                CHECK_PART(function, &can_destroy);
            }
        }
    }
    if (can_destroy | can_assign | can_construct | can_copy)
        for (base = AS_CLASS(type)->bases; base; base = base->next) {
            TYPE base_type;
            SYMBOL function;

            base_type = base->type;
            if (AS_CLASS(base_type)->flags & STF_CONSTRUCTOR) {
                if (can_construct) {
                    function = FIND_PLAIN_CONSTRUCTOR(base_type);
                    CHECK_PART(function, &can_construct);
                }
                if (can_copy) {
                    function = FIND_COPY_FUNCTION(base_type, 0);
                    copy_of_const &= CHECK_PART(function, &can_copy);
                }
            }
            if (AS_CLASS(base_type)->flags & STF_ASSIGNMENT && can_assign) {
                function = FIND_MEMBER(KEYWORDS[TOK_ASSIGN], base_type);
                assign_const &= CHECK_PART(function, &can_assign);
            }
            if (AS_CLASS(base_type)->flags & STF_DESTRUCTOR && can_destroy) {
                function = FIND_MEMBER(DESTRUCTOR_NAME, base_type);
                CHECK_PART(function, &can_destroy);
            }
        }
    {
        TYPE made;
        SYMBOL inherited;

        CLASS_STATE.access = ACCESS_PUBLIC;
        if (make_constructor) {
            made = MAKE_BUILTIN_TYPE(0, CLASS_STATE.this_types[0], (TYPE) 0);
            if (flags & STF_VIRTUAL_BASES)
                ADD_FIRST_PARAMETER(made, MAKE_VIRTUAL_NAME, BASIC_TYPES[TK_SHORT]);
            ADD_FIRST_PARAMETER(made, KEYWORDS[TOK_THIS], CLASS_STATE.this_types[0]);
            ADD_MADE_FUNCTION(CONSTRUCTOR_NAME, made, FK_CONSTRUCTOR, MADE_CONSTRUCTOR, can_construct);
        }
        if (make_copy) {
            made = MAKE_BUILTIN_TYPE(0, CLASS_STATE.this_types[0], REFERENCE_TO_CLASS(copy_of_const), (TYPE) 0);
            if (flags & STF_VIRTUAL_BASES)
                ADD_FIRST_PARAMETER(made, MAKE_VIRTUAL_NAME, BASIC_TYPES[TK_SHORT]);
            ADD_FIRST_PARAMETER(made, KEYWORDS[TOK_THIS], CLASS_STATE.this_types[0]);
            ADD_MADE_FUNCTION(CONSTRUCTOR_NAME, made, FK_CONSTRUCTOR, MADE_COPY_CONSTRUCTOR, can_copy);
        }
        if (make_assignment) {
            made = MAKE_BUILTIN_TYPE(0, REFERENCE_TO_CLASS(0), REFERENCE_TO_CLASS(assign_const), (TYPE) 0);
            ADD_FIRST_PARAMETER(made, KEYWORDS[TOK_THIS], CLASS_STATE.this_types[0]);
            ADD_MADE_FUNCTION(KEYWORDS[TOK_ASSIGN], made, FK_OPERATOR, MADE_ASSIGNMENT, can_assign);
        }
        if (make_destructor) {
            made = MAKE_BUILTIN_TYPE(0, VOID_TYPE, (TYPE) 0);
            inherited = FIND_CLASS_MEMBER(DESTRUCTOR_NAME, 0, type, 0);
            if (inherited && AS_MEMBER(inherited)->virtual_index)
                made->mode = inherited->type->mode;
            ADD_FIRST_PARAMETER(made, DESTRUCTOR_FLAGS_NAME, BASIC_TYPES[TK_SHORT]);
            ADD_FIRST_PARAMETER(made, KEYWORDS[TOK_THIS], CLASS_STATE.this_types[0]);
            ADD_MADE_FUNCTION(DESTRUCTOR_NAME, made, FK_DESTRUCTOR, MADE_DESTRUCTOR, can_destroy);
        }
    }
    if (flags & STF_VIRTUAL) {
        struct Base far *first;
        TYPE pointer;

        first = AS_CLASS(type)->bases;
        if (!first || !(first->flags & BASE_TABLE)) {
            pointer = CLASS_STATE.flags & STF_FAR_OBJECT ? VOID_FAR_POINTER : VOID_NEAR_POINTER;
            CLASS_STATE.qualifiers = 0;
            if (CLASS_STATE.options & STO_VTABLE_POINTER_LAST)
                ADD_DATA_MEMBER(KEYWORDS[TOK_VIRTUAL], pointer, FNF_HIDDEN, 0);
            else
                INSERT_MEMBER(KEYWORDS[TOK_VIRTUAL], pointer, FNF_HIDDEN);
        }
        if (VTABLE_MODE == 2)
            DECLARE_VTABLE(type);
    }
    size = CLASS_STATE.size;
    own_size = size;
    if (flags & STF_VIRTUAL_BASES) {
        struct VirtualBase far *virtual_base;
        int no_hidden;

        no_hidden = 0;
        if (!HAS_HIDDEN_MEMBERS(type) && !CLASS_STATE.has_constructor)
            no_hidden = 1;
        virtual_base = AS_CLASS(type)->virtual_bases;
        do {
            if (no_hidden)
                virtual_base->flags &= ~VBF_HIDDEN;
            else if (virtual_base->flags & VBF_HIDDEN) {
                AS_CLASS(type)->bases->flags |= BASE_HIDDEN_MEMBERS;
                size += 2;
            }
            virtual_base->offset = size;
            size += AS_CLASS(virtual_base->type)->own_size;
            virtual_base = virtual_base->next;
        } while (virtual_base);
    }
    if (!size) {
        size = 1;
        own_size = OPTION_ALIGN + 1;
    }
    if (OPTION_ALIGN) {
        size += 1;
        size &= ~1L;
    }
    if (size > 0xFFFF) {
        REPORT_ERROR(MSG_STRUCT_TOO_LARGE);
        size = 1;
    }
    AS_CLASS(type)->flags = flags;
    AS_CLASS(type)->vtable_size = CLASS_STATE.vtable_size;
    AS_CLASS(type)->members = CLASS_STATE.members;
    AS_CLASS(type)->published = CLASS_STATE.published;
    AS_CLASS(type)->size = size;
    AS_CLASS(type)->own_size = own_size;
}

/* a union without a name: its members become members of the class, all at the same place */
static void near pascal ADD_ANONYMOUS_UNION(TYPE type)
{
    SYMBOL member;
    unsigned offset;

    if (CLASS_STATE.bits && !(CLASS_STATE.flags & STF_UNION)) {
        CLASS_STATE.size += 1;
        if (CLASS_STATE.bits > 8)
            CLASS_STATE.size += 1;
        CLASS_STATE.bits = 0;
    }
    offset = CLASS_STATE.size;
    CLASS_STATE.qualifiers |= SYMF_NAMELESS;
    ADD_DATA_MEMBER(BLANK_NAME, type, FNF_HIDDEN, 0);
    CLASS_STATE.qualifiers &= ~SYMF_NAMELESS;
    for (member = AS_CLASS(type)->members; member; member = member->next) {
        TYPE member_type;
        NAME name;

        member_type = member->type;
        name = member->name;
        if (name == BLANK_NAME)
            continue;
        if (name == CLASS_STATE.name) {
            REPORT_NAME_ERROR(MSG_MEMBER_NAMED_AS_CLASS, name);
            continue;
        }
        if (member->storage == SC_MEMBER && member_type->kind != TK_FUNCTION && ACCESS_OF(member) == ACCESS_PUBLIC) {
            unsigned long size;
            SYMBOL own;

            size = CLASS_STATE.size;
            own = ADD_DATA_MEMBER(name, member_type, 0, 0);
            AS_MEMBER(own)->flags |= FNF_OF_ANONYMOUS_UNION;
            own->value = offset;
            CLASS_STATE.size = size;
        } else if (member->storage == SC_TAG || member->storage == SC_TYPEDEF)
            DECLARE_MEMBER(name, SYMBOL_SPACE(member), member->storage, member_type, member->flags);
        else
            REPORT_SYMBOL_ERROR(MSG_NOT_IN_ANONYMOUS_UNION, member);
    }
}
