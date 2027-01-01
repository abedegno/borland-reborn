/* in BCC: 29 at 0ECD */
/* in the IDE: 156 at 0EF1 */
/* opts: -b- -zCCPPCALL_TEXT */
/* CPPEXPR.C: expressions with classes: calls, names, members, operators of classes, new and delete, conversions between classes,
   references and temporaries; and at the end their translation into nodes that C has as well. */
#define CPPEXPR_C
#include "TREES.H"
#include "CPP.H"
#include "TYPES.H"
#include "TOKEN.H"
#include "DIAG.H"
#include "DECL.H"
#include "MEMORY.H"
#include "EXPRPARS.H"
#include "OPTIONS.H"
#include "CPPFILE.H"
#include "CLASSES.H"
#include "DEBUGEXP.H"

#define VOID_TYPE       BASIC_TYPES[TK_VOID]
#define SHORT_TYPE      BASIC_TYPES[TK_SHORT]
#define INT_TYPE        BASIC_TYPES[TK_INT]
#define UINT_TYPE       BASIC_TYPES[TK_UINT]
#define ULONG_TYPE      BASIC_TYPES[TK_ULONG]
#define IS_FAR_CLASS(type) (AS_CLASS(type)->flags & (STF_FAR_THIS | STF_FAR_OBJECT))
#define HAS_DESTRUCTOR(type) ((type)->kind == TK_STRUCT && (AS_CLASS(type)->flags & STF_DESTRUCTOR))
#define HAS_CONSTRUCTOR(type) ((type)->kind == TK_STRUCT && (AS_CLASS(type)->flags & STF_CONSTRUCTOR))
#define DISTANCE_IF(is_far) ((byte) ((is_far) ? DIST_FAR : DIST_NEAR))

/* messages */
#define MSG_AMBIGUOUS_FUNCTIONS 0x15
#define MSG_CANNOT_INITIALIZE 0x3B
#define MSG_CANNOT_GENERATE 0x60
#define MSG_DEFAULT_MISMATCH 0x77                       /* the next one has the name of the parameter */
#define MSG_DELETE_NEEDS_POINTER 0x7D
#define MSG_CLASS_NOT_CONVERTIBLE 0xA3
#define MSG_MEMBER_WITHOUT_OBJECT 0xBA
#define MSG_NO_DEFAULT_CONSTRUCTOR 0xC0
#define MSG_NEW_ARRAY_INITIALIZED 0xC1
#define MSG_NEW_REFERENCE 0xC2
#define MSG_NAME_NEEDS_OBJECT 0xDE
#define MSG_NO_SUCH_OVERLOADED 0x101
#define MSG_REFERENCE_NEEDS_LVALUE 0x10D
#define MSG_REFERENCE_MEMBER_TEMPORARY 0x10E
#define MSG_REFERENCE_TO_LOCAL 0x111
#define MSG_REFERENCE_TO_LOCAL_OBJECT 0x112
#define MSG_DELETE_SIZE_IGNORED 0x14D
#define MSG_ENUM_INITIALIZED 0x150
#define MSG_TEMPORARY_INITIALIZES 0x169
#define TEXT_DELETE     TEXT_NUMBER(0x0D)
#ifdef IDE
#define TEXTS_MADE      0x15                            /* for GET_LISTED_TEXT, by MADE_... */
#else
#define TEXTS_MADE      0x1F
#endif

extern EXPR NEW_ARRAY_COUNT;                            /* CDECLR.C: after new, how many elements */
extern TYPE VOID_NEAR_POINTER, VOID_FAR_POINTER, CHAR_NEAR_POINTER, CHAR_FAR_POINTER;
extern TYPE FAR_TO_NEAR_POINTER, FAR_TO_FAR_POINTER;    /* char **, outer first; behind each of them stands the one with an outer near pointer */

enum MemberBases { BASES_LOWEST = 0, BASES_HIGHEST = BASES_VIRTUAL };  /* BASES_...: see TYPES.H */

/* by operator: the word after operator, and the KF_... of the operands that the operator has without a class */
static byte OPERATOR_TOKENS[] = {
    0, 0, 0, 0, 0, 0, 0, 0, 0,
    TOK_PLUS, TOK_MINUS, TOK_STAR, TOK_DIVIDE, TOK_MODULO, TOK_SHL, TOK_SHR, TOK_AMPERSAND, TOK_OR, TOK_XOR,
    TOK_ASSIGN, TOK_ADD_ASSIGN, TOK_SUB_ASSIGN, TOK_MUL_ASSIGN, TOK_DIV_ASSIGN, TOK_MOD_ASSIGN,
    TOK_SHL_ASSIGN, TOK_SHR_ASSIGN, TOK_AND_ASSIGN, TOK_OR_ASSIGN, TOK_XOR_ASSIGN,
    TOK_EQ, TOK_NE, TOK_GT, TOK_LT, TOK_GE, TOK_LE,
    TOK_INC, TOK_DEC, TOK_QUESTION, TOK_COLON, TOK_ANDAND, TOK_OROR,
    0, TOK_COMMA, 0, 0, 0, TOK_DOT_STAR, TOK_ARROW_STAR,
    TOK_PLUS, TOK_MINUS, TOK_TILDE, TOK_NOT, TOK_STAR, TOK_AMPERSAND, 0, TOK_ARROW, TOK_LBRACKET
};
#define INTEGERS        KF_INTEGER
#define NUMBERS         (KF_INTEGER | KF_REAL)
#define SCALARS         (KF_INTEGER | KF_REAL | 4)      /* numbers and pointers */
static byte LEFT_KIND_VALUES[] = {
    SCALARS, SCALARS, NUMBERS, NUMBERS, INTEGERS, INTEGERS, INTEGERS, INTEGERS, INTEGERS, INTEGERS,
    0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
    SCALARS, SCALARS, SCALARS, SCALARS, SCALARS, SCALARS,
    0, 0, 0, 0, SCALARS, SCALARS, 0, 0, 0, 0, 0, 0, 0,
    NUMBERS, NUMBERS, INTEGERS, SCALARS, 0, 0, 0, 0, 0
};
static byte RIGHT_KIND_VALUES[] = {
    SCALARS, SCALARS, NUMBERS, NUMBERS, INTEGERS, INTEGERS, INTEGERS, INTEGERS, INTEGERS, INTEGERS,
    0, NUMBERS, NUMBERS, NUMBERS, NUMBERS, INTEGERS, INTEGERS, INTEGERS, INTEGERS, INTEGERS, INTEGERS,
    SCALARS, SCALARS, SCALARS, SCALARS, SCALARS, SCALARS,
    NUMBERS, NUMBERS, 0, 0, SCALARS, SCALARS, 0, 0, 0, 0, 0, KF_MEMBER_PTR, KF_MEMBER_PTR,
    0, 0, 0, 0, 0, 0, 0, 0, 0
};
#define LEFT_KINDS      (LEFT_KIND_VALUES - EOP_ADD)
#define RIGHT_KINDS     (RIGHT_KIND_VALUES - EOP_ADD)

static EXPR near pascal PARSE_NEW(int global);
static EXPR near pascal PARSE_DELETE(int global);
EXPR far pascal ADD_DEFAULT_ARGUMENTS(EXPR arguments, struct Param far *param);

EXPR far pascal APPEND_ARGUMENT(EXPR arguments, EXPR last)
{
    EXPR rest, before;

    if (!arguments)
        return last;
    if (arguments->op != EOP_LIST)
        return MAKE_NODE(EOP_LIST, VOID_TYPE, arguments, last);
    rest = arguments;
    do {
        before = rest;
        rest = rest->right.expr;
    } while (rest->op == EOP_LIST);
    before->right.expr = MAKE_NODE(EOP_LIST, VOID_TYPE, rest, last);
    return arguments;
}

EXPR far pascal INSERT_ARGUMENT(EXPR arguments, EXPR second)
{
    if (arguments->op != EOP_LIST)
        return MAKE_NODE(EOP_LIST, INT_TYPE, arguments, second);
    arguments->right.expr = MAKE_NODE(EOP_LIST, INT_TYPE, second, arguments->right.expr);
    return arguments;
}

/* after the name of a type: a value in parentheses, or the arguments of a constructor; TOKEN is the first parenthesis */
static EXPR far pascal PARSE_TYPE_CALL(TYPE type)
{
    EXPR value;

    (*NEXT_TOKEN)();
    if (HAS_CONSTRUCTOR(type)) {
        value = TOKEN.kind == TOK_RPAREN ? 0 : PARSE_EXPRESSION(EXPR_ARGUMENTS);
        if (value && value->op != EOP_LIST)
            value = CONVERT_FOR_ASSIGNMENT(value, type, 1);
        else {
            SYMBOL object = NEW_TEMPORARY(type);
            EXPR address = ADDRESS_OF(MAKE_SYMBOL_NODE(object));

            value = MAKE_CONSTRUCTOR_CALL(address, type, value, 1);
            if (value->op != EOP_ERROR) {
                value->flags |= EF_RESULT_OBJECT | 0x80;
                TEMPORARY_OF(value) = object;
            }
            if (HAS_DESTRUCTOR(type))
                DESTROY_LATER(object, type);
        }
    } else
        value = CONVERT_FOR_ASSIGNMENT(PARSE_EXPRESSION(EXPR_ANY), type, 1);
    if (TOKEN.kind == TOK_RPAREN)
        (*NEXT_TOKEN)();
    else
        REPORT_AND_SKIP(MSG_PARENTHESIS_EXPECTED);
    return value;
}

EXPR far pascal PARSE_CPP_PRIMARY(void)
{
    TYPE owner;
    NAME name;
    SYMBOL symbol;
    EXPR node;
    int failed;
    register int global;

    owner = 0;
    global = 0;
    if (TOKEN.kind == TOK_SCOPE) {
        global = 1;
        (*NEXT_TOKEN)();
        if (TOKEN.kind == TOK_NEW)
            return PARSE_NEW(1);
        if (TOKEN.kind == TOK_DELETE)
            return PARSE_DELETE(1);
    }
    if (TOKEN.kind == TOK_IDENT) {
        int next = PEEK_TOKEN();

        if (next == TOK_SCOPE || next == TOK_LT) {
#ifdef IDE
            if (COMPILER_USE == USE_EXPRESSION)
                PARSE_DEBUG_QUALIFIED_NAME(global);
            else
#endif
            PARSE_QUALIFIED_NAME(global);
        }
    }
    if (TOKEN.kind == TOK_QUALIFIED_IDENT) {
        if (!TOKEN.value.qualified.name || TOKEN.value.qualified.kind == TOK_NONE) {
            (*NEXT_TOKEN)();
            return MAKE_ERROR_NODE();
        }
        global = TOKEN.value.qualified.global;
        owner = TOKEN.value.qualified.owner;
        TOKEN.kind = TOKEN.value.qualified.kind;
        symbol = TOKEN.value.qualified.symbol;
#ifdef IDE
        if (TOKEN.kind == TOK_IDENT && symbol && COMPILER_USE != USE_EXPRESSION) {
#else
        if (TOKEN.kind == TOK_IDENT && symbol) {
#endif
            (*NEXT_TOKEN)();
            goto found;
        }
    }
    if (TOKEN.kind == TOK_NEW) {
        if (owner) {
            REPORT_AND_SKIP(MSG_EXPRESSION_SYNTAX);
            return 0;
        }
        return PARSE_NEW(0);
    }
    if (TOKEN.kind == TOK_DELETE) {
        if (owner) {
            REPORT_AND_SKIP(MSG_EXPRESSION_SYNTAX);
            return 0;
        }
        return PARSE_DELETE(0);
    }
    switch (TOKEN.kind) {
    case TOK_IDENT:
        name = TOKEN.value.name;
        (*NEXT_TOKEN)();
        break;
    case TOK_OPERATOR:
        if (!READ_OPERATOR_NAME())
            return MAKE_ERROR_NODE();
        name = LAST_DECLARATION.name;
        break;
    default:
        return REPORT_EXPR_ERROR(MSG_IDENTIFIER_EXPECTED);
    }
#ifdef IDE
    if (COMPILER_USE == USE_EXPRESSION)
        return DECAY_TO_POINTER(MAKE_DEBUG_NAME_NODE(name, owner, global));
#endif
    LOOKUP_FAILED = 0;
    if (owner)
        symbol = FIND_CLASS_MEMBER(name, 0, owner, 1);
    else
        symbol = global ? FIND_IN_SCOPE(name, 0, GLOBAL_SCOPE) : FIND_SYMBOL(name, 0);
    if (symbol) {
        if (LOOKUP_FAILED)
            return MAKE_ERROR_NODE();
    found:
        if (symbol->storage == SC_TAG || symbol->storage == SC_TYPEDEF) {
            if (TOKEN.kind == TOK_LPAREN)
                return PARSE_TYPE_CALL(symbol->type);
            REPORT_SYMBOL_ERROR(MSG_TYPEDEF_MISUSED, symbol);
            return MAKE_ERROR_NODE();
        }
        if (symbol->storage != SC_MEMBER) {
            node = MAKE_SYMBOL_NODE(symbol);
            if (symbol->type->kind != TK_FUNCTION || symbol->storage == SC_INTRINSIC ||
                !AS_FUNCTION(symbol)->overloaded && !AS_FUNCTION(symbol)->template_params) {
                if (IS_REFERENCE(node->type))
                    node = FOLLOW_REFERENCE(node);
                node = DECAY_TO_POINTER(node);
            } else
                node->op = EOP_OVERLOADED;
            return node;
        }
        if (name == CONVERSION_NAME) {
            owner = AS_MEMBER(symbol)->owner;
            symbol = CHOOSE_CONVERSION(LAST_DECLARATION.conversion_type, 0, owner, 1, (int _ss *) &failed, 1);
            if (failed)
                return MAKE_ERROR_NODE();
            if (!symbol) {
                REPORT_ERROR(MSG_NOT_A_MEMBER, (char far *) SPELL_CONVERSION(LAST_DECLARATION.conversion_type),
                             (char far *) SPELL_STRUCT(owner));
                return MAKE_ERROR_NODE();
            }
        }
        node = MAKE_SYMBOL_NODE(symbol);
        AS_MEMBER_NAME(node)->qualifier = owner;
        if (symbol->type->kind == TK_FUNCTION && AS_MEMBER(symbol)->overloaded && name != CONVERSION_NAME)
            node->op = EOP_OVERLOADED_MEMBER;
        return node;
    }
    if (IN_DIRECTIVE)
        return MAKE_INT_CONSTANT(INT_TYPE, 0);
    if (!owner) {
        symbol = DECLARE_UNKNOWN_FUNCTION(name);
        if (symbol)
            return DECAY_TO_POINTER(MAKE_SYMBOL_NODE(symbol));
    }
    REPORT_NAME_ERROR(MSG_UNDEFINED_SYMBOL, name);
    if (!owner && !global && CURRENT_SCOPE->kind != 1)
        DECLARE_SYMBOL(name, CURRENT_SCOPE, 0, SC_GLOBAL, ERROR_TYPE, 0, SYMF_USED | SYMF_WARNED | SYMF_ASSIGNED);  /* one message is enough */
    return MAKE_ERROR_NODE();
}

EXPR far pascal MAKE_FUNCTION_NAME(SYMBOL function)
{
    return DECAY_TO_POINTER(MAKE_NAME_NODE(EOP_SYMBOL, function));
}

EXPR far pascal RESOLVE_MEMBER_NAME(EXPR name)
{
    SYMBOL member;

    if (name->op == EOP_OVERLOADED_MEMBER)
        return REPORT_OVERLOADED_USE(name);
    member = AS_MEMBER_NAME(name)->member;
    if (AS_MEMBER(member)->flags & FNF_STATIC) {
        CHECK_ACCESS(member, LOOKUP_CLASS);
        name = DECAY_TO_POINTER(MAKE_NAME_NODE(EOP_SYMBOL, member));
        if (IS_REFERENCE(name->type))
            name = FOLLOW_REFERENCE(name);
        return name;
    }
    if (!FUNCTION_STATE.this_symbol) {
        if (member->type->kind == TK_FUNCTION)
            REPORT_ERROR(MSG_NAME_NEEDS_OBJECT, (char far *) SPELL_SYMBOL(member));
        else
            REPORT_SYMBOL_ERROR(MSG_MEMBER_WITHOUT_OBJECT, member);
        return MAKE_ERROR_NODE();
    }
    if (!CHECK_ACCESS(member, LOOKUP_CLASS))
        return MAKE_ERROR_NODE();
    return BUILD_MEMBER_ACCESS(MAKE_SYMBOL_NODE(FUNCTION_STATE.this_symbol), AS_MEMBER_NAME(name)->name,
                               AS_MEMBER_NAME(name)->qualifier, 0);
}

/* a part of a variable */
static EXPR near pascal MAKE_PART(SYMBOL variable, int offset, TYPE type)
{
    EXPR node = MAKE_SYMBOL_NODE(variable);

    node->right.offset = offset;
    node->type = type;
    node->kind = type->kind;
    return node;
}

/* OBJECT moved as a member pointer with virtual bases says: to its virtual base when there is one, and then by an offset. The pointer
   has the offset at OFFSET and the place of the pointer to the virtual base behind it. PLUS_ONE: the offset is one too large, as in
   pointers to data. */
static EXPR near pascal MOVE_TO_MEMBER(SYMBOL pointer, SYMBOL object, TYPE type, register int offset, int plus_one)
{
    EXPR value, part, unmoved;

    value = MAKE_PART(pointer, offset + 2, UINT_TYPE);
    value = MAKE_CHECKED_NODE(EOP_SUB, value, MAKE_INT_CONSTANT(UINT_TYPE, 1));
    part = MAKE_SYMBOL_NODE(object);
    value = MAKE_NODE(EOP_ADD, part->type, part, value);
    value = FOLLOW_VIRTUAL_BASE(value, AS_MEMBER_PTR(pointer->type)->owner);
    value = CONVERT_EXPR_TO_TYPE(value, type);
    unmoved = MAKE_SYMBOL_NODE(object);
    value = MAKE_NODE(EOP_COLON, type, value, unmoved);
    part = MAKE_PART(pointer, offset + 2, UINT_TYPE);
    value = MAKE_NODE(EOP_QUESTION, type, part, value);
    part = MAKE_PART(pointer, offset, UINT_TYPE);
    if (plus_one)
        part = MAKE_NODE(EOP_SUB, UINT_TYPE, part, MAKE_INT_CONSTANT(UINT_TYPE, 1));
    value = MAKE_NODE(EOP_ADD, type, value, part);
    return value;
}

EXPR far pascal BUILD_MEMBER_PTR_ACCESS(EXPR pointer, EXPR member)
{
    TYPE target, member_type, type;
    EXPR before;

    member_type = member->type;
    target = AS_MEMBER_PTR(member_type)->target;
    type = pointer->type;
    type = NEW_POINTER_TYPE(target, pointer->kind, type->attributes, type->more.base, type->mode);
    pointer = CONVERT_EXPR_TO_TYPE(pointer, type);
    before = 0;
    if (AS_MEMBER_PTR(member_type)->bases == BASES_VIRTUAL && (AS_CLASS(AS_MEMBER_PTR(member_type)->owner)->flags & STF_VIRTUAL_BASES)) {
        SYMBOL member_variable, object;

#ifdef IDE
        if (COMPILER_USE == USE_EXPRESSION)
            return SELECT_MEMBER_BY_POINTER(pointer, member);
#endif
        if ((member->op == EOP_SYMBOL || member->op == EOP_PARAM || member->op == EOP_AUTO) && member->right.offset == 0) {
            member_variable = member->left.symbol;
            before = 0;
        } else {
            member_variable = NEW_TEMPORARY(member->type);
            before = MAKE_NODE(EOP_ASSIGN, member->type, MAKE_SYMBOL_NODE(member_variable), member);
        }
        if ((pointer->op == EOP_SYMBOL || pointer->op == EOP_PARAM || pointer->op == EOP_AUTO) && pointer->right.offset == 0)
            object = pointer->left.symbol;
        else {
            EXPR store;

            object = NEW_TEMPORARY(pointer->type);
            store = MAKE_NODE(EOP_ASSIGN, pointer->type, MAKE_SYMBOL_NODE(object), pointer);
            before = before ? MAKE_NODE(EOP_COMMA, VOID_TYPE, before, store) : store;
        }
        pointer = MOVE_TO_MEMBER(member_variable, object, type, 0, 1);
    } else {
        member = CONVERT_EXPR_TO_TYPE(member, UINT_TYPE);
        member = MAKE_NODE(EOP_SUB, UINT_TYPE, member, MAKE_INT_CONSTANT(UINT_TYPE, 1));
        pointer = MAKE_NODE(EOP_ADD, type, pointer, member);
    }
    pointer = SIMPLIFY_EXPRESSION(pointer);
    pointer = MAKE_CHECKED_NODE(EOP_DEREF, pointer, 0);
    if (IS_REFERENCE(pointer->type))
        pointer = FOLLOW_REFERENCE(pointer);
    if (before)
        pointer = MAKE_NODE(EOP_COMMA, pointer->type, before, pointer);
    return pointer;
}

EXPR far pascal TRY_UNARY_OPERATOR(register int op, EXPR operand)
{
    NAME name;
    SYMBOL functions, members;
    int kinds;

    kinds = op > EOP_INDEX ? 0 : LEFT_KINDS[op];
    name = KEYWORDS[OPERATOR_TOKENS[op]];
    functions = FIND_SYMBOL(name, 0);
    if (LOOKUP_FAILED)
        return MAKE_ERROR_NODE();
    members = 0;
    if (operand->kind == TK_STRUCT) {
        members = FIND_CLASS_MEMBER(name, 0, operand->type, 1);
        if (LOOKUP_FAILED)
            return MAKE_ERROR_NODE();
        if (members == functions)
            members = 0;
    }
    if (!functions && !members && !kinds)
        return 0;
    return CALL_OPERATOR(op, functions, members, operand, 0, kinds, 0);
}

EXPR far pascal TRY_BINARY_OPERATOR(register int op, EXPR left, EXPR right)
{
    NAME name;
    SCOPE scope;
    TYPE its_class;
    SYMBOL functions, members;
    unsigned left_kinds, right_kinds;

    left_kinds = LEFT_KINDS[op];
    right_kinds = RIGHT_KINDS[op];
    name = KEYWORDS[OPERATOR_TOKENS[op]];
    scope = LOOKUP_SCOPE;               /* only functions that are not members are looked for first */
    its_class = LOOKUP_CLASS;
    LOOKUP_CLASS = 0;
    LOOKUP_SCOPE = 0;
    functions = FIND_SYMBOL(name, 0);
    if (LOOKUP_FAILED)                  /* bug, only read in the code: the class stays 0 */
        return MAKE_ERROR_NODE();
    members = 0;
    LOOKUP_CLASS = its_class;
    LOOKUP_SCOPE = scope;
    if (left->kind == TK_STRUCT) {
        members = FIND_CLASS_MEMBER(name, 0, left->type, 1);
        if (LOOKUP_FAILED)
            return MAKE_ERROR_NODE();
        if (members == functions)
            members = 0;
    }
    if (!functions && !members && !(left_kinds | right_kinds))
        return 0;
    return CALL_OPERATOR(op, functions, members, left, right, left_kinds, right_kinds);
}

/* a member of the object that POINTER points to */
EXPR far pascal ACCESS_MEMBER(EXPR pointer, TYPE qualifier, SYMBOL member)
{
    TYPE its_class, given, type;
    union { long value; struct { int offset; byte shift, width; } bits; } place;        /* width: of a bit field, or 0 */
    TYPE pointer_type;
    EXPR offset;
    register int unchecked;

    unchecked = 0;
    its_class = pointer->type->target;
    given = qualifier;
    if (!qualifier)
        qualifier = its_class;
    else if (qualifier != its_class) {
        if (qualifier == UNCHECKED_CLASS) {
            unchecked = 1;
            qualifier = its_class;
        }
        if (!IS_ACCESSIBLE_BASE(its_class, qualifier)) {
            REPORT_ERROR(MSG_CLASS_NOT_CONVERTIBLE, (char far *) SPELL_STRUCT(its_class), (char far *) SPELL_STRUCT(qualifier));
            return MAKE_ERROR_NODE();
        }
    }
    type = member->type;
    if (type->kind == TK_FUNCTION) {
        if (!AS_MEMBER(member)->overloaded) {
            if (!unchecked && !CHECK_ACCESS(member, its_class))
                return MAKE_ERROR_NODE();
            if (AS_MEMBER(member)->flags & FNF_STATIC)
                goto is_static;
        }
        pointer = CONVERT_TO_BASE(pointer, qualifier, AS_MEMBER(member)->owner, pointer->type->attributes, 0);
        return MAKE_BOUND_MEMBER(EOP_ARROW, pointer, given, its_class, member, 1);
    }
    if (!CHECK_ACCESS(member, its_class))
        return MAKE_ERROR_NODE();
    if (AS_MEMBER(member)->flags & FNF_STATIC) {
    is_static:
        MARK_USES(pointer);
        return MAKE_FUNCTION_NAME(member);
    }
    if (member->storage == SC_ENUM_CONST) {
        MARK_USES(pointer);
        return MAKE_SYMBOL_NODE(member);
    }
    pointer = CONVERT_TO_BASE(pointer, qualifier, AS_MEMBER(member)->owner,
                              pointer->type->attributes | member->flags & (TA_CONST | TA_VOLATILE), 0);
    pointer_type = pointer->type;
    {
        register int kind = pointer->kind;

        if (kind == TK_HUGE_PTR)
            kind = TK_FAR_PTR;
        pointer_type = NEW_POINTER_TYPE(type, kind, pointer_type->attributes & ~TA_REFERENCE, pointer_type->more.base, pointer_type->mode);
        pointer = CONVERT_EXPR_TO_TYPE(pointer, pointer_type);
        place.value = *(long far *) &member->value;         /* the word after the offset is for bit fields */
        if (place.bits.offset) {
            offset = MAKE_INT_CONSTANT(UINT_TYPE, (unsigned) place.bits.offset);
            if (kind == TK_SEG_PTR) {
                pointer_type = NEW_POINTER_TYPE(type, TK_FAR_PTR, pointer_type->attributes, 0, 0);
                pointer = MAKE_NODE(EOP_FAR_ADDR, pointer_type, pointer, offset);
            } else
                pointer = MAKE_NODE(EOP_ADD, pointer_type, pointer, offset);
            pointer = SIMPLIFY_EXPRESSION(pointer);
        }
    }
    pointer = MAKE_CHECKED_NODE(EOP_DEREF, pointer, 0);
    if (place.bits.width)
        pointer = MAKE_BITFIELD_NODE(pointer, type, place.bits.width, place.bits.shift);
    if (IS_REFERENCE(pointer->type))
        pointer = FOLLOW_REFERENCE(pointer);
    return pointer;
}

EXPR far pascal BUILD_MEMBER_ACCESS(EXPR pointer, NAME name, TYPE qualifier, register int unchecked)
{
    TYPE given, its_class;
    SYMBOL member;

#ifdef IDE
    if (COMPILER_USE == USE_EXPRESSION)
        return SELECT_DEBUG_CLASS_MEMBER(pointer, name, qualifier, unchecked);
#endif
    its_class = pointer->type->target;
    given = qualifier;
    if (qualifier) {
        if (!unchecked && !IS_ACCESSIBLE_BASE(its_class, qualifier)) {
            REPORT_ERROR(MSG_NOT_A_PUBLIC_BASE, (char far *) SPELL_STRUCT(qualifier), (char far *) SPELL_STRUCT(its_class));
            return MAKE_ERROR_NODE();
        }
    } else
        qualifier = its_class;
    member = FIND_CLASS_MEMBER(name, 0, qualifier, 1);
    if (!member || member->storage == SC_TAG || member->storage == SC_TYPEDEF) {
        REPORT_ERROR(MSG_NOT_A_MEMBER, SPELL_MEMBER_NAME(name, qualifier, LAST_DECLARATION.conversion_type),
                     (char far *) SPELL_STRUCT(qualifier));
        return MAKE_ERROR_NODE();
    }
    if (LOOKUP_FAILED)
        return MAKE_ERROR_NODE();
    if (name == CONVERSION_NAME) {
        member = FIND_SAME_FUNCTION(member, LAST_DECLARATION.conversion_type, LAST_DECLARATION.this_qualifiers & (TA_CONST | TA_VOLATILE), 1);
        if (!member) {
            REPORT_ERROR(MSG_NOT_A_MEMBER, (char far *) SPELL_CONVERSION(LAST_DECLARATION.conversion_type),
                         (char far *) SPELL_STRUCT(qualifier));
            return MAKE_ERROR_NODE();
        }
    }
    return ACCESS_MEMBER(pointer, given, member);
}

/* the function of an operator; of a member the first argument is the object */
EXPR far pascal CALL_OPERATOR_FUNCTION(SYMBOL function, EXPR arguments)
{
    EXPR first, name, object;

    first = arguments->op == EOP_LIST ? arguments->left.expr : arguments;
    if (function->storage == SC_MEMBER) {
        if ((AS_MEMBER(function)->flags & FNF_HIDDEN) && (AS_MEMBER(function)->more.made & MADE_IMPOSSIBLE))
            return REPORT_IMPOSSIBLE(function);
        if (!CHECK_ACCESS(function, first->type))
            return MAKE_ERROR_NODE();
    }
    if (function->storage != SC_MEMBER || (AS_MEMBER(function)->flags & FNF_STATIC))
        name = DECAY_TO_POINTER(MAKE_SYMBOL_NODE(function));
    else {
        if (arguments->op == EOP_LIST) {
            object = arguments->left.expr;
            arguments = arguments->right.expr;
        } else {
            object = arguments;
            arguments = 0;
        }
        name = MAKE_BOUND_MEMBER(EOP_ARROW, ADDRESS_OF_VALUE(object), 0, first->type, function, 0);
    }
    return BUILD_CPP_CALL(name, arguments);
}

/* something that has an address already; also ?: of two such objects */
static int near pascal IS_IN_MEMORY(EXPR value)
{
    switch (value->op) {
    case EOP_QUESTION:
        if (value->kind != TK_STRUCT)
            return 0;
        value = value->right.expr;
        return IS_IN_MEMORY(value->left.expr) && IS_IN_MEMORY(value->right.expr);
    case EOP_SYMBOL:
    case EOP_REGISTER:
    case EOP_PARAM:
    case EOP_AUTO:
    case EOP_ELLIPSIS:
    case EOP_ARROW_STAR:
    case EOP_DEREF:
    case EOP_BITFIELD:
        if (value->kind != TK_ARRAY)
            return 1;
    }
    return 0;
}

EXPR far pascal CONVERT_ASSIGNED_OBJECT(EXPR to, EXPR value)
{
    if (IS_IN_MEMORY(value)) {
        value = MAKE_CPP_LVALUE(value);
        value = ADDRESS_OF(value);
    } else
        value = MAKE_ADDRESS_NODE(value->type, value, 0);
    value = CONVERT_TO_BASE(value, to->type, to->type, 0, 0);
    return MAKE_CHECKED_NODE(EOP_DEREF, value, 0);
}

static SYMBOL REPLACED_TEMPORARY, REPLACING_OBJECT;

/* puts REPLACING_OBJECT in the place of REPLACED_TEMPORARY */
static void near pascal REPLACE_TEMPORARY(EXPR value)
{
    while (value) {
        register int op = value->op;

        if (op <= EOP_ELLIPSIS) {
            if (op == EOP_SYMBOL || op == EOP_PARAM) {
                if (value->left.symbol == REPLACED_TEMPORARY)
                    value->left.symbol = REPLACING_OBJECT;
            }
            return;
        }
        if ((value->flags & EF_RESULT_OBJECT) && TEMPORARY_OF(value) == REPLACED_TEMPORARY)
            TEMPORARY_OF(value) = REPLACING_OBJECT;
        if (op >= EOP_VIRTUAL_CALL)
            switch (op) {
            case EOP_BITFIELD:
                value = value->left.expr;
                continue;
            case EOP_ARGUMENT_OBJECT:
                value = value->left.expr;
                continue;
            case EOP_VIRTUAL_CALL:
                REPLACE_TEMPORARY(value->right.expr);
                value = value->left.expr;
                continue;
            case EOP_BOUND_MEMBER:
                value = AS_BOUND_MEMBER(value)->object;
                continue;
            case EOP_IF_NOT_NULL:
                break;
            case EOP_MEMBER_PTR_CONVERT:
                value = value->left.expr;
                continue;
            case EOP_KEEP:
                break;
            }
        REPLACE_TEMPORARY(value->right.expr);
        value = value->left.expr;
    }
}

/* VALUE has made a temporary object: now it makes OBJECT instead. USE is what CONVERT_FOR_INITIALIZATION gets */
static EXPR near pascal MAKE_IN_PLACE(EXPR value, byte use, SYMBOL object)
{
    EXPR call, arguments, place;
    TYPE type;

    call = value->left.expr;
    if (use == FOR_ARGUMENT) {
        object = NEW_TEMPORARY(value->type);
        value = MAKE_ARGUMENT_OBJECT(object, call);
    }
    if (call->op != EOP_VIRTUAL_CALL && call->op != EOP_CALL) {
        FORGET_TEMPORARY(TEMPORARY_OF(value));
        REPLACED_TEMPORARY = TEMPORARY_OF(value);
        REPLACING_OBJECT = object;
        REPLACE_TEMPORARY(value);
        return value;
    }
    TEMPORARY_OF(value) = object;
    if (object->storage == SC_MEMBER)
        place = MAKE_NAME_NODE(EOP_SYMBOL, object);
    else
        place = MAKE_SYMBOL_NODE(object);
    arguments = call->op == EOP_VIRTUAL_CALL ? call->left.expr : call->right.expr;
    if (use == FOR_RETURN) {            /* OBJECT is a pointer to the place for the result */
        if (arguments->op == EOP_LIST) {
            type = arguments->left.expr->type;
            FORGET_TEMPORARY(arguments->left.expr->left.expr->left.symbol);
            arguments->left.expr = place;
        } else {
            type = arguments->type;
            FORGET_TEMPORARY(arguments->left.expr->left.symbol);
            if (call->op == EOP_VIRTUAL_CALL)
                call->left.expr = place;
            else
                call->right.expr = place;
        }
        place->type = type;
        place->kind = type->kind;
        if (value->op == EOP_COMMA)
            value->right.expr = CONVERT_EXPR_TO_TYPE(MAKE_NAME_NODE(EOP_PARAM, object), type);
        return value;
    }
    if (arguments->op == EOP_LIST) {
        FORGET_TEMPORARY(arguments->left.expr->left.expr->left.symbol);
        arguments->left.expr->left.expr = place;
    } else {
        FORGET_TEMPORARY(arguments->left.expr->left.symbol);
        arguments->left.expr = place;
    }
    return value;
}

/* VALUE as it is needed to make an object or a reference of TYPE. USE says what it is for, and OBJECT is the variable, the member, or
   the hidden parameter for the result. IS_COMPLETE: the expression fills OBJECT itself, and no assignment is needed */
EXPR far pascal CONVERT_FOR_INITIALIZATION(byte use, EXPR value, SYMBOL object, TYPE type, int qualifiers, int _ss *is_complete)
{
    *is_complete = 0;
    if (value->op == EOP_OVERLOADED || value->op == EOP_OVERLOADED_MEMBER)
        value = RESOLVE_OVERLOADED(type, value);
    if (value->op == EOP_BOUND_MEMBER)
        return REPORT_EXPR_ERROR(MSG_MEMBER_FUNCTION_NOT_CALLED);
    if (value->op == EOP_ERROR)
        return value;
    if (type->kind == TK_STRUCT) {
        if (AS_CLASS(type)->flags & STF_CONSTRUCTOR) {
            EXPR address;
            SYMBOL temporary;

            if (value->type != type) {
                value = CONVERT_FOR_ASSIGNMENT(value, type, 0);
                if (value->op == EOP_ERROR)
                    return value;
            }
            if (!(value->flags & EF_RESULT_OBJECT)) {
                if (use == FOR_RETURN) {
                    address = MAKE_SYMBOL_NODE(object);
                    if (HAS_CONSTRUCTOR(FUNCTION_STATE.result) && !IS_FAR_CLASS(FUNCTION_STATE.result)) {
                        address->kind = TK_NEAR_PTR;
                        address->type = NEW_POINTER_TYPE(FUNCTION_STATE.result, TK_NEAR_PTR, 0, 0, 0);
                    }
                } else {
                    temporary = NEW_TEMPORARY(type);
                    if (HAS_DESTRUCTOR(type))
                        DESTROY_LATER(temporary, type);
                    address = MAKE_SYMBOL_NODE(temporary);
                    address = ADDRESS_OF(address);
                }
                value = MAKE_CONSTRUCTOR_CALL(address, type, value, 1);
                if (value->op == EOP_ERROR)
                    return value;
                if (use == FOR_RETURN) {
                    value = MAKE_NODE(EOP_COMMA, object->type, value, MAKE_SYMBOL_NODE(object));
                    *is_complete = 1;
                    return value;
                }
                if (value->op == EOP_ERROR)
                    return value;
                value->flags |= EF_RESULT_OBJECT | 0x80;
                TEMPORARY_OF(value) = temporary;
            }
            value = MAKE_IN_PLACE(value, use, object);
            *is_complete = 1;
        } else {
            value = CONVERT_FOR_ASSIGNMENT(value, type, 0);
            if (value->flags & EF_RESULT_OBJECT) {
                value = MAKE_IN_PLACE(value, use, object);
                *is_complete = 1;
            }
        }
        return value;
    }
    if (IS_REFERENCE(type)) {
        TYPE target;
        SYMBOL temporary;
        EXPR address;
        int is_made;

        target = type->target;
        if (target->kind == TK_FUNCTION) {
            type = NEW_POINTER_TYPE(target, type->kind, type->attributes & ~TA_REFERENCE, type->more.base, type->mode);
            goto convert;
        }
        if (IS_REFERENCE(value->type))
            value = FOLLOW_REFERENCE(value);
    again:
        if (value->flags & ~type->attributes & (TA_CONST | TA_VOLATILE))
            goto other_object;
        {
            EXPR operand;

            if (!IS_IN_MEMORY(value)) {
                if (!IS_CPP_LVALUE(value))
                    goto no_object;
                value = MAKE_CPP_LVALUE(value);
            }
            if (TYPES_COMPATIBLE(value->type, target, COMPARE_EXACTLY)) {
            same_type:
                if (use == FOR_RETURN) {
                    if (value->flags & EF_RESULT_OBJECT)
                        return REPORT_EXPR_ERROR(MSG_REFERENCE_TO_LOCAL_OBJECT);
                    if (value->op == EOP_AUTO || value->op == EOP_PARAM) {
                        REPORT_SYMBOL_ERROR(MSG_REFERENCE_TO_LOCAL, value->left.symbol);
                        return MAKE_ERROR_NODE();
                    }
                }
                operand = ADDRESS_OF_VALUE(value);
                if (type->kind != TK_NEAR_PTR || operand->kind < TK_FAR_PTR)
                    return CONVERT_EXPR_TO_TYPE(operand, type);
            }
            if (IS_ACCESSIBLE_BASE(value->type, target)) {
                value = ADDRESS_OF(value);
                return CONVERT_FOR_ASSIGNMENT(value, type, 0);
            }
        no_object:
            if (value->flags & EF_IMPLICIT) {
                operand = value->left.expr;
                if (operand->kind == TK_FUNCTION) {
                    value = operand;
                    goto again;
                }
                if (operand->op == EOP_DEREF) {
                    EXPR pointer = operand->left.expr;

                    if (TYPES_COMPATIBLE(pointer->type, type, COMPARE_EXACTLY))
                        return pointer;
                }
                if (operand->kind == TK_ARRAY && TYPES_COMPATIBLE(operand->type, target, COMPARE_EXACTLY)) {
                    int op = operand->op;

                    if (op == EOP_SYMBOL || op == EOP_PARAM || op == EOP_AUTO || op == EOP_DEREF) {
                        value = operand;
                        goto same_type;
                    }
                }
            }
        }
    other_object:
        if (value->kind == TK_STRUCT) {
            SYMBOL conversion = FIND_USER_CONVERSION(type, 0, value->type, value->flags, 0, 1);

            if (CONVERSION_FAILED)
                return MAKE_ERROR_NODE();
            if (conversion) {
                value = CALL_CONVERSION(value, conversion);
                if (value->op == EOP_ERROR)
                    return value;
                goto again;
            }
        }
        if (use == FOR_MEMBER) {
            REPORT_SYMBOL_ERROR(MSG_REFERENCE_MEMBER_TEMPORARY, object);
            return MAKE_ERROR_NODE();
        }
        if (use == FOR_VARIABLE && (object->storage == SC_AUTO || IS_IN_MEMORY(value)))
            REPORT_WARNING(MSG_TEMPORARY_INITIALIZES, (char far *) SPELL_SYMBOL(object));
        else {
            if (!(type->attributes & TA_CONST) || (value->flags & ~type->attributes & TA_VOLATILE)) {
                if (use == FOR_ARGUMENT)
                    WARN_TEMPORARY();
                else {
                    REPORT_ERROR(MSG_REFERENCE_NEEDS_LVALUE, (char far *) SPELL_EXPR_TYPE(value),
                                 (char far *) SPELL_TYPE(type->target, qualifiers));
                    return MAKE_ERROR_NODE();
                }
            }
        }
        if (use == FOR_RETURN)
            return REPORT_EXPR_ERROR(MSG_REFERENCE_TO_LOCAL_OBJECT);
        if (value->kind == TK_STRUCT && (value->flags & TA_CONST)) {
            if (value->type != type->target) {
                if (!FIND_USER_CONVERSION(type->target, 0, value->type, value->flags, 1, 0)) {
                    REPORT_ERROR(MSG_CANNOT_INITIALIZE, (char far *) SPELL_TYPE(type, qualifiers), (char far *) SPELL_EXPR_TYPE(value));
                    return MAKE_ERROR_NODE();
                }
            } else if (use == FOR_ARGUMENT && (value->flags & EF_COPY_ARGUMENT) && IS_IN_MEMORY(value))
                return CONVERT_EXPR_TO_TYPE(ADDRESS_OF(value), type);
        }
        if (use == FOR_VARIABLE && CURRENT_SCOPE == GLOBAL_SCOPE)
            temporary = DECLARE_SYMBOL(NEW_HIDDEN_NAME(), CURRENT_SCOPE, 0, SC_STATIC, target, 0, SYMF_NAMELESS);
        else
            temporary = NEW_TEMPORARY(target);
        temporary->flags |= SYMF_USED | SYMF_ADDRESSED;
        if (HAS_DESTRUCTOR(target))
            DESTROY_LATER(temporary, target);
        value = CONVERT_FOR_INITIALIZATION(FOR_VARIABLE, value, temporary, target, 0, (int _ss *) &is_made);
        if (value->op == EOP_ERROR)
            return value;
        address = ADDRESS_OF_VALUE(MAKE_SYMBOL_NODE(temporary));
        if (!is_made) {
            if (temporary->storage <= SC_BLOCK_STATIC && IS_LINK_TIME_CONSTANT(value)) {
                temporary->segment = DATA_SEGMENT;
                temporary->flags |= SYMF_ASSIGNED | SYMF_WARNED;
                (*SELECT_SEGMENT)(DATA_SEGMENT);
                if (OPTION_ALIGN)
                    (*ALIGN_SEGMENT)(TYPE_ALIGNMENT(target));
                (*PLACE_SYMBOL)(temporary);
                EMIT_INITIALIZER_VALUE(value, 0);
                return address;
            }
            value = MAKE_NODE(EOP_ASSIGN, target, MAKE_SYMBOL_NODE(temporary), value);
        }
        if (temporary->storage <= SC_BLOCK_STATIC) {
            temporary->segment = BSS_SEGMENT;
            RESERVE_VARIABLE(temporary);
        }
        return MAKE_NODE(EOP_COMMA, type, value, address);
    }
    if (type->kind == TK_ENUM && value->type != type)
        REPORT_WARNING(MSG_ENUM_INITIALIZED, (char far *) SPELL_TYPE(type, qualifiers), (char far *) SPELL_EXPR_TYPE(value));
convert:
    if (value->op >= EOP_OVERLOADED)
        value = RESOLVE_OVERLOADED(type, value);
    value = CONVERT_FOR_ASSIGNMENT(PROMOTE(value), type, 0);
    return value;
}

/* the value is a pointer to the object, as constructors return it, or with DEREFERENCE the object */
EXPR far pascal MAKE_CONSTRUCTOR_CALL(EXPR address, TYPE type, EXPR arguments, int dereference)
{
    EXPR result;

    result = BUILD_MEMBER_ACCESS(address, CONSTRUCTOR_NAME, 0, 0);
    if (arguments && arguments->type == type && arguments->op != EOP_LIST && (arguments->flags & TA_CONST)) {
        SYMBOL copy = FIND_COPY_FUNCTION(type, 1);

        if (copy)
            arguments->flags |= EF_COPY_ARGUMENT;
    }
    result = BUILD_CPP_CALL(result, arguments);
    if (result->op == EOP_ERROR)
        return result;
    if (AS_CLASS(type)->flags & STF_VIRTUAL_BASES) {    /* the hidden parameter: the constructor makes the virtual bases, too */
        EXPR all_bases, rest;

        all_bases = MAKE_INT_CONSTANT(SHORT_TYPE, 0);
        if (result->op == EOP_CALL)
            result->right.expr = INSERT_ARGUMENT(result->right.expr, all_bases);
        else {
            rest = result->left.expr;
            result->left.expr = rest ? MAKE_NODE(EOP_LIST, INT_TYPE, all_bases, rest) : all_bases;
        }
    }
    if (dereference)
        result = MAKE_CHECKED_NODE(EOP_DEREF, result, 0);
    return result;
}

/* how the library's functions for arrays call the constructor or destructor, and what else they do */
#define VECTOR_FAR_FUNCTION 1
#define VECTOR_PASCAL   2
#define VECTOR_FAR_THIS 4
#define VECTOR_FREE     8               /* gives the memory back, too */
#define VECTOR_COUNTED  0x10            /* the number of objects stands in front of the array */
#define VECTOR_MOVED    0x40            /* huge: no object goes over the end of a segment */

int far pascal VECTOR_FLAGS(SYMBOL function)
{
    register int flags = 0;

    if (function->type->attributes & FF_FAR)
        flags++;
    if (function->type->mode == CONV_PASCAL)
        flags |= VECTOR_PASCAL;
    if (IS_FAR_CLASS(AS_MEMBER(function)->owner))
        flags |= VECTOR_FAR_THIS;
    return flags;
}

/* FLAGS are the destructor's hidden argument: 1 to give the memory back, 2 to destroy the virtual bases, too. DISPATCH: as a virtual
   function. KEEP_POINTER: the global operator delete is called after it, so the pointer is needed twice. */
EXPR far pascal CALL_DESTRUCTOR(EXPR pointer, SYMBOL destructor, int flags, int dispatch, int keep_pointer)
{
    EXPR before, once, number;
    register int has_test;

    before = once = 0;
    has_test = 0;
    if (dispatch && AS_MEMBER(destructor)->virtual_index && !IS_NEVER_NULL(pointer)) {
        once = EVALUATE_ONCE(pointer, (EXPR _ss *) &before);
        pointer = MAKE_NODE(EOP_KEEP, once->type, DUPLICATE_EXPR(once), 0);
        has_test = 1;
    } else if (keep_pointer) {
        once = EVALUATE_ONCE(pointer, (EXPR _ss *) &before);
        pointer = DUPLICATE_EXPR(once);
    }
    pointer = MAKE_BOUND_MEMBER(EOP_ARROW, pointer, dispatch ? 0 : AS_MEMBER(destructor)->owner, pointer->type->target, destructor, 1);
    pointer = BUILD_CPP_CALL(pointer, 0);
    if (pointer->op == EOP_ERROR)
        return pointer;
    number = MAKE_INT_CONSTANT(INT_TYPE, flags);
    if (pointer->op == EOP_CALL)
        pointer->right.expr = MAKE_NODE(EOP_LIST, VOID_TYPE, pointer->right.expr, number);
    else
        pointer->left.expr = number;
    if (has_test || keep_pointer) {
        if (keep_pointer) {
            SYMBOL operator_delete = OPERATOR_DELETE;
            EXPR call;

            if ((AS_CLASS(AS_MEMBER(destructor)->owner)->flags & STF_FAR_THIS) && !MODEL_FAR_DATA)
                operator_delete = FAR_OPERATOR_DELETE;
            call = has_test ? DUPLICATE_EXPR(once) : once;
            call = CALL_LIBRARY(operator_delete, call, (EXPR) 0);
            pointer = MAKE_NODE(EOP_COMMA, call->type, pointer, call);
        }
        if (has_test)
            pointer = MAKE_IF(MAKE_CONDITION(once), pointer, 1);
        if (before)
            pointer = MAKE_NODE(EOP_COMMA, pointer->type, before, pointer);
    }
    return pointer;
}

EXPR far cdecl CALL_LIBRARY(SYMBOL function, EXPR last_argument, ...)
{
    EXPR arguments, last, next;
    register EXPR _ss *parameter;

    parameter = &last_argument;
    arguments = 0;
    for (;;) {
        next = *parameter++;
        if (!next)
            break;
        if (!arguments)
            arguments = next;
        else if (arguments->op == EOP_LIST)
            last = last->right.expr = MAKE_NODE(EOP_LIST, INT_TYPE, last->right.expr, next);
        else
            last = arguments = MAKE_NODE(EOP_LIST, INT_TYPE, arguments, next);
    }
    return BUILD_CPP_CALL(MAKE_FUNCTION_NAME(function), arguments);
}

/* DESTRUCTOR may be 0. FLAGS: VECTOR_... */
EXPR far pascal DESTROY_ARRAY(EXPR pointer, EXPR count, int size, SYMBOL destructor, register int flags)
{
    EXPR flag_value, function;
    SYMBOL vector_delete;

    if (destructor) {
        flags |= VECTOR_FLAGS(destructor);
        function = MAKE_FUNCTION_NAME(destructor);
    } else
        function = MAKE_INT_CONSTANT(INT_TYPE, 0);
    flag_value = MAKE_INT_CONSTANT(UINT_TYPE, (unsigned) flags);
    vector_delete = VECTOR_DELETE;
    if (count->kind >= TK_LONG || pointer->kind >= TK_FAR_PTR)
        vector_delete = FAR_VECTOR_DELETE;
    return CALL_LIBRARY(vector_delete, pointer, MAKE_INT_CONSTANT(UINT_TYPE, (unsigned) size), count, flag_value, function, (EXPR) 0);
}

/* delete, with TOKEN on it. GLOBAL: :: stands before it, and a function of the class is not used */
static EXPR near pascal PARSE_DELETE(int global)
{
    EXPR pointer;
    TYPE type;
    SYMBOL operator_delete;
    EXPR function;
    register int distance, is_array;

#ifdef IDE
    if (COMPILER_USE == USE_EXPRESSION)
        REPORT_ERROR(MSG_NO_NEW_AND_DELETE);
#endif
    (*NEXT_TOKEN)();
    distance = TOKEN.kind;
    switch (distance) {
    default:
        distance = 0;
        break;
    case TOK_NEAR:
        if (MODEL_FAR_DATA) {
            REPORT_ERROR(MSG_CONFLICTING_MODIFIERS);
            distance = 0;
        }
        (*NEXT_TOKEN)();
        break;
    case TOK_FAR:
    case TOK_HUGE:
        (*NEXT_TOKEN)();
        break;
    }
    is_array = 0;
    if (TOKEN.kind == TOK_LBRACKET) {
        if ((*NEXT_TOKEN)() != TOK_RBRACKET) {
            REPORT_WARNING(MSG_DELETE_SIZE_IGNORED);
            PARSE_EXPRESSION(EXPR_ANY);
            if (TOKEN.kind != TOK_RBRACKET) {
                REPORT_ERROR(MSG_MISSING_BRACKET, GET_TEXT(TEXT_DELETE));
                return MAKE_ERROR_NODE();
            }
        }
        (*NEXT_TOKEN)();
        is_array = 1;
    }
    pointer = PARSE_UNARY(0);
    if (!pointer)
        return pointer;
    if (pointer->op == EOP_MEMBER_NAME || pointer->op == EOP_OVERLOADED_MEMBER)
        pointer = RESOLVE_MEMBER_NAME(pointer);
    if (pointer->op == EOP_ERROR)
        return pointer;
    type = pointer->type;
    if (!(KIND_FLAGS[type->kind] & KF_POINTER) || LANGUAGE == LANG_ANSI && (type->attributes & TA_CONST))
        return REPORT_EXPR_ERROR(MSG_DELETE_NEEDS_POINTER);
    if (type->kind == TK_FAR_PTR || type->kind == TK_HUGE_PTR) {
        if (distance == TOK_NEAR) {
            type = NEW_POINTER_TYPE(type->target, TK_NEAR_PTR, type->attributes, 0, type->mode);
            pointer = CONVERT_FOR_ASSIGNMENT(pointer, type, 1);
        }
    } else if (MODEL_FAR_DATA || distance == TOK_FAR || distance == TOK_HUGE) {
        REPORT_ERROR(MSG_CONFLICTING_MODIFIERS);
        distance = 0;
    }
    operator_delete = 0;
    type = type->target;
    if (type->kind == TK_STRUCT) {
        if (!AS_CLASS(type)->size)
            return REPORT_EXPR_ERROR(MSG_SIZE_UNKNOWN);
        if (AS_CLASS(type)->flags & STF_DESTRUCTOR) {
            SYMBOL destructor = FIND_CLASS_MEMBER(DESTRUCTOR_NAME, 0, type, 1);

            if (!CHECK_ACCESS(destructor, type))
                return MAKE_ERROR_NODE();
            if (is_array) {
                EXPR count = MAKE_INT_CONSTANT(UINT_TYPE, 0);
                int size = OBJECT_SIZE(type);

                return DESTROY_ARRAY(pointer, count, size, destructor, VECTOR_FREE | VECTOR_COUNTED);
            }
            {
                register int keep_pointer = global && FIND_MEMBER(KEYWORDS[TOK_DELETE], type) ? 1 : 0;

                return CALL_DESTRUCTOR(pointer, destructor, 3 - keep_pointer, 1, keep_pointer);
            }
        }
        if (!global && !is_array) {
            operator_delete = FIND_CLASS_MEMBER(KEYWORDS[TOK_DELETE], 0, type, 1);
            if (LOOKUP_FAILED)
                return MAKE_ERROR_NODE();
            if (operator_delete && !CHECK_ACCESS(operator_delete, type))
                return MAKE_ERROR_NODE();
        }
    }
    if (!operator_delete)
        operator_delete = OPERATOR_DELETE;
    pointer = CONVERT_FOR_ASSIGNMENT(pointer, pointer->kind == TK_NEAR_PTR ? VOID_NEAR_POINTER : VOID_FAR_POINTER, 0);
    if (operator_delete->storage == SC_MEMBER) {
        SYMBOL chosen;
        EXPR with_size = MAKE_NODE(EOP_LIST, VOID_TYPE, pointer, MAKE_INT_CONSTANT(UINT_TYPE, (unsigned) OBJECT_SIZE(type)));

        chosen = TRY_CHOOSE_FUNCTION(operator_delete, with_size, 0);

        if (chosen) {
            operator_delete = chosen;
            pointer = with_size;
        }
        if (AS_MEMBER(operator_delete)->overloaded)
            function = MAKE_SYMBOL_NODE(operator_delete);
        else
            function = MAKE_FUNCTION_NAME(operator_delete);
    } else if (AS_FUNCTION(operator_delete)->overloaded) {
        function = MAKE_SYMBOL_NODE(operator_delete);
        function->op = EOP_OVERLOADED;
    } else
        function = MAKE_FUNCTION_NAME(operator_delete);
    return BUILD_CPP_CALL(function, pointer);
}

/* the constructor without arguments, or whose arguments all have a default value; otherwise 0. LOOKUP_FAILED says that an error has
   been reported. */
SYMBOL far pascal FIND_DEFAULT_CONSTRUCTOR(TYPE type)
{
    SYMBOL constructor, found;
    struct Param far *param;

    constructor = FIND_MEMBER(CONSTRUCTOR_NAME, type);
    found = 0;
    do {
        for (param = constructor->type->more.params->next; param && (param->qualifiers & PARAM_HIDDEN); param = param->next)
            ;
        if (!param || PARAM_DEFAULT(param)) {
            if (found) {
                REPORT_ERROR(MSG_AMBIGUOUS_FUNCTIONS, (char far *) SPELL_SYMBOL(found), (char far *) SPELL_SYMBOL(constructor));
                LOOKUP_FAILED = 1;
                return 0;
            }
            found = constructor;
        }
        constructor = AS_MEMBER(constructor)->overloaded;
    } while (constructor);
    if (found && !CHECK_ACCESS(found, LOOKUP_CLASS)) {
        LOOKUP_FAILED = 1;
        return 0;
    }
    LOOKUP_FAILED = 0;
    return found;
}

/* calls operator new. PLACEMENT: its other arguments, or 0; ITS_CLASS: the class that may have one of its own, or 0. The result
   becomes a pointer to TYPE. */
static EXPR near pascal CALL_NEW(EXPR size, EXPR placement, TYPE its_class, TYPE type, int distance)
{
    SYMBOL functions, chosen;
    register int kind;

    if (placement)
        size = MAKE_NODE(EOP_LIST, INT_TYPE, size, placement);
    if (its_class) {
        functions = FIND_CLASS_MEMBER(KEYWORDS[TOK_NEW], 0, its_class, 1);
        if (LOOKUP_FAILED)
            return MAKE_ERROR_NODE();
        if (!functions)
            goto library;
    } else {
    library:
        functions = FIND_IN_SCOPE(KEYWORDS[TOK_NEW], 0, GLOBAL_SCOPE);
    }
    chosen = CHOOSE_FUNCTION(functions, size, 0);
    if (!chosen)
        return MAKE_ERROR_NODE();
    if (chosen->storage == SC_MEMBER && !CHECK_ACCESS(chosen, its_class))
        return MAKE_ERROR_NODE();
    size = BUILD_CPP_CALL(MAKE_FUNCTION_NAME(chosen), size);
    if (size->kind != TK_UNDEFINED) {
        kind = size->kind;
        if (distance == DIST_HUGE)
            kind = TK_HUGE_PTR;
        else
            distance = size->type->mode;
        type = NEW_POINTER_TYPE(type, kind, 0, 0, distance);
        size = CONVERT_FOR_ASSIGNMENT(size, type, 1);
    }
    size->flags |= EF_NEW_POINTER;
    return size;
}

/* calls the default constructor of all objects of an array; POINTER may be 0, and then the library gets the memory, too */
EXPR far pascal CONSTRUCT_ARRAY(EXPR pointer, EXPR count, register int flags)
{
    TYPE type;
    SYMBOL constructor;
    EXPR function;
    struct Param far *param;
    SYMBOL vector_new;
    register int is_far;

    for (type = pointer->type->target; type->kind == TK_ARRAY; type = type->target)
        ;
    if (!(AS_CLASS(type)->flags & STF_CONSTRUCTOR))
        function = MAKE_INT_CONSTANT(VOID_FAR_POINTER, 0);
    else {
        constructor = FIND_DEFAULT_CONSTRUCTOR(type);
        if (LOOKUP_FAILED)
            return MAKE_ERROR_NODE();
        if (!constructor) {
            REPORT_ERROR(MSG_NO_DEFAULT_CONSTRUCTOR, (char far *) SPELL_STRUCT(type));
            return MAKE_ERROR_NODE();
        }
        for (param = constructor->type->more.params->next; param; param = param->next)
            if (!(param->qualifiers & PARAM_HIDDEN)) {
                if (!READING_INLINE_BODY)
                    constructor = MAKE_DEFAULT_CONSTRUCTOR(constructor);
                break;
            }
        flags |= VECTOR_FLAGS(constructor);
        function = MAKE_FUNCTION_NAME(constructor);
    }
    is_far = 0;
    if (pointer->kind >= TK_FAR_PTR) {
        if (pointer->kind == TK_HUGE_PTR) {
            pointer = CONVERT_FOR_ASSIGNMENT(pointer, VOID_FAR_POINTER, 1);
            is_far = 1;
        } else if (!MODEL_FAR_DATA)
            is_far = 1;
    }
    if (count->kind >= TK_LONG)
        is_far = 1;
    if (AS_CLASS(type)->flags & STF_VIRTUAL_BASES)
        vector_new = is_far ? FAR_VECTOR_VNEW : VECTOR_VNEW;
    else
        vector_new = is_far ? FAR_VECTOR_NEW : VECTOR_NEW;
    return CALL_LIBRARY(vector_new, pointer, MAKE_INT_CONSTANT(UINT_TYPE, (unsigned) OBJECT_SIZE(type)), count,
                        MAKE_INT_CONSTANT(UINT_TYPE, (unsigned) flags), function, (EXPR) 0);
}

/* new, with TOKEN on it */
static EXPR near pascal PARSE_NEW(register int global)
{
    int distance;
    TYPE size_type;
    EXPR result;
    TYPE type, pointer_type;
    EXPR initializer, size, placement;
    TYPE its_class;
    register int modifier;

#ifdef IDE
    if (COMPILER_USE == USE_EXPRESSION)
        REPORT_ERROR(MSG_NO_NEW_AND_DELETE);
#endif
    (*NEXT_TOKEN)();
    modifier = TOKEN.kind;
    switch (modifier) {
    default:
        modifier = 0;
        distance = DISTANCE_IF(MODEL_FAR_DATA);
        size_type = UINT_TYPE;
        break;
    case TOK_NEAR:
        if (MODEL_FAR_DATA) {
            REPORT_ERROR(MSG_CONFLICTING_MODIFIERS);
            modifier = 0;
        }
        size_type = UINT_TYPE;
        distance = DIST_NEAR;
        (*NEXT_TOKEN)();
        break;
    case TOK_FAR:
        size_type = MODEL_FAR_DATA ? UINT_TYPE : ULONG_TYPE;
        distance = DIST_FAR;
        (*NEXT_TOKEN)();
        break;
    case TOK_HUGE:
        size_type = ULONG_TYPE;
        distance = DIST_HUGE;
        (*NEXT_TOKEN)();
        break;
    }
    initializer = placement = 0;
    if (TOKEN.kind == TOK_LPAREN) {     /* arguments for operator new, or already the type */
        (*NEXT_TOKEN)();
        if (TOKEN_IS_TYPE_START(TOKEN.kind) && IS_TYPE_IN_PARENTHESES())
            goto type_in_parentheses;
        placement = PARSE_EXPRESSION(EXPR_ARGUMENTS);
        if (TOKEN.kind == TOK_RPAREN)
            (*NEXT_TOKEN)();
        else
            REPORT_AND_SKIP(MSG_PARENTHESIS_EXPECTED);
    }
    NEW_ARRAY_COUNT = 0;
    if (TOKEN.kind == TOK_LPAREN) {
        DECLARATOR declarator;

        (*NEXT_TOKEN)();
    type_in_parentheses:
        type = PARSE_DECL_SPECIFIERS();
        if (!type)
            return MAKE_ERROR_NODE();
        if (DECL_STORAGE)
            REPORT_ERROR(MSG_STORAGE_NOT_ALLOWED, (char far *) STORAGE_TEXTS[DECL_STORAGE]);
        declarator = PARSE_ABSTRACT_DECLARATOR(IN_NEW);
        if (!declarator)
            return MAKE_ERROR_NODE();
        type = BIND_DECLARATOR(declarator, type);
        if (TOKEN.kind == TOK_RPAREN)
            (*NEXT_TOKEN)();
        else
            REPORT_AND_SKIP(MSG_PARENTHESIS_EXPECTED);
    } else {
        DECLARATOR declarator;

        type = PARSE_DECL_SPECIFIERS();
        if (!type)
            return MAKE_ERROR_NODE();
        if (DECL_STORAGE)
            REPORT_ERROR(MSG_STORAGE_NOT_ALLOWED, (char far *) STORAGE_TEXTS[DECL_STORAGE]);
        declarator = PARSE_ABSTRACT_DECLARATOR(IN_NEW_BARE);
        if (!declarator)
            return MAKE_ERROR_NODE();
        type = BIND_DECLARATOR(declarator, type);
    }
    if (type->kind == TK_VOID)
        REPORT_ERROR(MSG_SIZE_UNKNOWN);
    if (type->kind == TK_ARRAY) {
        TYPE element;
        EXPR count;
        unsigned long inner;            /* how many elements each element of the outer array has */
        int element_size;

        if (TOKEN.kind == TOK_LPAREN) {
            REPORT_AND_SKIP(MSG_NEW_ARRAY_INITIALIZED);
            return MAKE_ERROR_NODE();
        }
        if (!NEW_ARRAY_COUNT) {
            if (!type->more.count) {
                REPORT_AND_SKIP(MSG_SIZE_UNKNOWN);
                return MAKE_ERROR_NODE();
            }
            NEW_ARRAY_COUNT = MAKE_INT_CONSTANT(UINT_TYPE, type->more.count);
        }
        element = type;
        inner = 1;
        do {                            /* the outer array still has the count 1 */
            inner *= element->more.count;
            element = element->target;
        } while (element->kind == TK_ARRAY);
        element_size = OBJECT_SIZE(element);
        if (!element_size)
            return REPORT_EXPR_ERROR(MSG_SIZE_UNKNOWN);
        if (type->attributes & TA_HUGE_ARRAY) {
            if (modifier == TOK_NEAR)
                return REPORT_EXPR_ERROR(MSG_CONFLICTING_MODIFIERS);
            modifier = TOK_HUGE;
            distance = DIST_HUGE;
            size_type = ULONG_TYPE;
        } else if (element->kind == TK_STRUCT) {
            if (AS_CLASS(element)->flags & STF_FAR_THIS) {
                if (modifier == TOK_NEAR)
                    return REPORT_EXPR_ERROR(MSG_CONFLICTING_MODIFIERS);
                if (modifier != TOK_HUGE) {
                    modifier = TOK_FAR;
                    distance = DIST_FAR;
                    size_type = MODEL_FAR_DATA ? UINT_TYPE : ULONG_TYPE;
                }
            } else if (modifier == TOK_FAR || modifier == TOK_HUGE || !modifier && MODEL_FAR_DATA)
                return REPORT_EXPR_ERROR(MSG_CONFLICTING_MODIFIERS);
        }
        count = CONVERT_FOR_ASSIGNMENT(NEW_ARRAY_COUNT, size_type, 0);
        if (inner > 1)
            count = MAKE_CHECKED_NODE(EOP_MUL, MAKE_INT_CONSTANT(size_type, inner), NEW_ARRAY_COUNT);
        type = type->target;
        pointer_type = MAKE_POINTER_TYPE(type, 0, 0, distance);
        if (element->kind == TK_STRUCT) {
            if (AS_CLASS(element)->flags & STF_ABSTRACT) {
                REPORT_ERROR(MSG_ABSTRACT_CLASS, (char far *) SPELL_STRUCT(element));
                return MAKE_ERROR_NODE();
            }
            if (!(AS_CLASS(element)->flags & STF_FAR_THIS) &&
                (modifier == TOK_FAR || modifier == TOK_HUGE || !modifier && MODEL_FAR_DATA))
                return REPORT_EXPR_ERROR(MSG_CONFLICTING_MODIFIERS);
            if (AS_CLASS(element)->flags & (STF_CONSTRUCTOR | STF_DESTRUCTOR)) {
                EXPR before, memory;
                int flags;

                before = 0;
                if (placement) {
                    if (HAS_SIDE_EFFECTS(count)) {
                        SYMBOL variable = NEW_TEMPORARY(UINT_TYPE);

                        before = MAKE_CHECKED_NODE(EOP_ASSIGN, MAKE_SYMBOL_NODE(variable), count);
                        count = MAKE_SYMBOL_NODE(variable);
                    }
                    size = MAKE_CHECKED_NODE(EOP_MUL, count, MAKE_INT_CONSTANT(UINT_TYPE, (unsigned) element_size));
                    memory = CALL_NEW(size, placement, 0, type, distance);
                    if (memory->op == EOP_ERROR)
                        return memory;
                    pointer_type = memory->type;
                } else {
                    TYPE null_type = pointer_type;

                    if (null_type->kind == TK_NEAR_PTR && modifier != TOK_NEAR && (modifier || MODEL_FAR_DATA))
                        null_type = MAKE_POINTER_TYPE(null_type->target, 0, 0, DIST_FAR);
                    memory = MAKE_INT_CONSTANT(null_type, 0);
                }
                flags = 0;
                if (modifier == TOK_HUGE)
                    flags |= VECTOR_MOVED;
                if (AS_CLASS(element)->flags & STF_DESTRUCTOR)
                    flags = VECTOR_COUNTED;       /* bug, only read in the code: VECTOR_MOVED is lost */
                result = CONSTRUCT_ARRAY(memory, count, flags);
                result = CONVERT_FOR_ASSIGNMENT(result, pointer_type, 1);
                if (before)
                    result = MAKE_NODE(EOP_COMMA, result->type, before, result);
                return result;
            }
        }
        count = MAKE_CHECKED_NODE(EOP_MUL, count, MAKE_INT_CONSTANT(size_type, (unsigned) element_size));
        return CALL_NEW(count, placement, 0, type, distance);
    }
    if (TOKEN.kind == TOK_LPAREN) {
        if ((*NEXT_TOKEN)() != TOK_RPAREN) {
            if (HAS_CONSTRUCTOR(type))
                initializer = PARSE_EXPRESSION(EXPR_ARGUMENTS);
            else
                initializer = PARSE_EXPRESSION(EXPR_ANY);
        }
        if (TOKEN.kind == TOK_RPAREN)
            (*NEXT_TOKEN)();
        else
            REPORT_AND_SKIP(MSG_PARENTHESIS_EXPECTED);
    }
    if (IS_REFERENCE(type))
        return REPORT_EXPR_ERROR(MSG_NEW_REFERENCE);
    size = MAKE_INT_CONSTANT(size_type, TYPE_SIZE(type));
    its_class = 0;
    if (type->kind == TK_STRUCT) {
        if (AS_CLASS(type)->flags & STF_ABSTRACT) {
            REPORT_ERROR(MSG_ABSTRACT_CLASS, (char far *) SPELL_STRUCT(type));
            return MAKE_ERROR_NODE();
        }
        if (AS_CLASS(type)->flags & STF_FAR_THIS) {
            if (modifier == TOK_NEAR)
                return REPORT_EXPR_ERROR(MSG_CONFLICTING_MODIFIERS);
            if (!modifier) {
                size_type = MODEL_FAR_DATA ? UINT_TYPE : ULONG_TYPE;
                distance = DIST_FAR;
            }
        } else if (modifier == TOK_FAR || modifier == TOK_HUGE || !modifier && MODEL_FAR_DATA)
            return REPORT_EXPR_ERROR(MSG_CONFLICTING_MODIFIERS);
        if (AS_CLASS(type)->flags & STF_CONSTRUCTOR) {
            if (global && !FIND_CLASS_MEMBER(KEYWORDS[TOK_NEW], 0, type, 0))
                global = 0;
            pointer_type = MAKE_POINTER_TYPE(type, 0, 0, distance);
            if (placement || global) {
                result = CALL_NEW(size, placement, global ? 0 : type, type, distance);
                if (result->op == EOP_ERROR)
                    return MAKE_ERROR_NODE();
            } else {                    /* the constructor gets a null pointer, and calls operator new itself */
                SYMBOL operator_new = FIND_MEMBER(KEYWORDS[TOK_NEW], type);

                if (operator_new) {
                    operator_new = CHOOSE_FUNCTION(operator_new, MAKE_INT_CONSTANT(UINT_TYPE, 0), 0);
                    if (!operator_new)
                        return MAKE_ERROR_NODE();
                    if (!CHECK_ACCESS(operator_new, type))
                        return MAKE_ERROR_NODE();
                }
                result = MAKE_INT_CONSTANT(pointer_type, 0);
            }
            result = MAKE_CONSTRUCTOR_CALL(result, type, initializer, 0);
            result = CONVERT_FOR_ASSIGNMENT(result, pointer_type, 1);
            return result;
        }
        if (!global)
            its_class = type;
    }
    result = CALL_NEW(size, placement, its_class, type, distance);
    if (initializer) {
        SYMBOL variable = NEW_TEMPORARY(result->type);
        EXPR value;

        result = MAKE_CHECKED_NODE(EOP_ASSIGN, MAKE_SYMBOL_NODE(variable), result);
        value = MAKE_CHECKED_NODE(EOP_DEREF, MAKE_SYMBOL_NODE(variable), 0);
        value = MAKE_CHECKED_NODE(EOP_ASSIGN, value, initializer);
        result = MAKE_NODE(EOP_COMMA, value->type, result, value);
        value = MAKE_SYMBOL_NODE(variable);
        result = MAKE_NODE(EOP_COMMA, value->type, result, value);
    }
    return result;
}

/* calls the function NAME of a class, or LIBRARY_FUNCTION when it has none */
static EXPR near pascal CALL_CLASS_FUNCTION(TYPE type, NAME name, SYMBOL library_function, EXPR arguments)
{
    SYMBOL function;

    function = FIND_CLASS_MEMBER(name, 0, type, 1);
    if (LOOKUP_FAILED)
        return MAKE_ERROR_NODE();
    if (function) {
        if (function->name == KEYWORDS[TOK_DELETE]) {
            SYMBOL chosen;
            EXPR with_size = MAKE_NODE(EOP_LIST, VOID_TYPE, arguments, MAKE_INT_CONSTANT(UINT_TYPE, (unsigned) OBJECT_SIZE(type)));

            chosen = TRY_CHOOSE_FUNCTION(function, with_size, 0);
            if (chosen) {
                function = chosen;
                arguments = with_size;
            }
        }
        if (AS_FUNCTION(function)->overloaded) {        /* bug, only read in the code: of a member they are in another place */
            function = CHOOSE_FUNCTION(function, arguments, 0);
            if (!function)
                return MAKE_ERROR_NODE();
        }
    } else
        function = library_function;
    return BUILD_CPP_CALL(MAKE_FUNCTION_NAME(function), arguments);
}

/* for a constructor that got a null pointer; 0 when the class has an operator new that cannot be called with a size only */
EXPR far pascal CALL_OPERATOR_NEW(TYPE type)
{
    EXPR size;
    SYMBOL own;
    TYPE size_type;
    SYMBOL operator_new;

    own = FIND_CLASS_MEMBER(KEYWORDS[TOK_NEW], 0, type, 0);
    if (LOOKUP_FAILED)
        return 0;
    size_type = UINT_TYPE;
    operator_new = OPERATOR_NEW;
    if (!own && (AS_CLASS(type)->flags & STF_FAR_THIS) && !MODEL_FAR_DATA) {
        size_type = ULONG_TYPE;
        operator_new = FAR_OPERATOR_NEW;
    }
    size = MAKE_INT_CONSTANT(size_type, (unsigned) OBJECT_SIZE(type));
    if (own) {
        own = TRY_CHOOSE_FUNCTION(own, size, 0);
        if (!own)
            return 0;
    }
    return CALL_CLASS_FUNCTION(type, KEYWORDS[TOK_NEW], operator_new, size);
}

EXPR far pascal CALL_OPERATOR_DELETE(TYPE type)
{
    EXPR pointer;
    SYMBOL operator_delete;

    pointer = MAKE_SYMBOL_NODE(FUNCTION_STATE.this_symbol);
    operator_delete = OPERATOR_DELETE;
    if ((AS_CLASS(type)->flags & STF_FAR_THIS) && !MODEL_FAR_DATA)
        operator_delete = FAR_OPERATOR_DELETE;
    return CALL_CLASS_FUNCTION(type, KEYWORDS[TOK_DELETE], operator_delete, pointer);
}

/* what a reference refers to */
EXPR far pascal FOLLOW_REFERENCE(EXPR reference)
{
    TYPE type = reference->type;

    reference = MAKE_NODE(EOP_DEREF, type->target, reference, 0);
    reference->flags = type->attributes;
    if (reference->kind == TK_ARRAY) {
        reference = MAKE_ADDRESS_NODE(reference->type->target, reference, 0);
        reference->flags |= EF_IMPLICIT;
    }
    return reference;
}

/* the way from a derived class to a base: an offset, and then pointers to virtual bases to follow. STEPS has each offset after such a
   pointer. */
struct Step { struct Step far *next; int offset; };
static struct Step far *FREE_STEPS;
static struct Step far *STEPS;
static int STEP_OFFSET;

static int near pascal FIND_STEPS(TYPE derived, TYPE base)
{
    struct Base far *entry;
    struct Step far *step;

    if (derived == base)
        return 1;
    for (entry = AS_CLASS(derived)->bases; entry; entry = entry->next)
        if (entry->type == base)
            goto found;
    for (entry = AS_CLASS(derived)->bases; entry; entry = entry->next)
        if (FIND_STEPS(entry->type, base)) {
        found:
            if (entry->flags & BASE_VIRTUAL) {
                if (FREE_STEPS) {
                    step = FREE_STEPS;
                    FREE_STEPS = step->next;
                } else
                    step = HEAP_ALLOC(sizeof(struct Step));
                step->offset = STEP_OFFSET;
                STEP_OFFSET = 0;
                step->next = STEPS;
                STEPS = step;
            }
            STEP_OFFSET += entry->offset;
            return 1;
        }
    return 0;
}

/* a pointer to a base class becomes one to a derived class */
EXPR far pascal CONVERT_TO_DERIVED(EXPR value, TYPE type, int check_null)
{
    TYPE from;
    EXPR moved;

    from = value->type;
    if (IS_NEVER_NULL(value) || value->op == EOP_ADD)
        check_null = 0;
    STEPS = 0;
    STEP_OFFSET = 0;
    FIND_STEPS(type->target, from->target);
    if (STEP_OFFSET) {
        moved = check_null ? MAKE_OFFSET_NODE(EOP_PLACEHOLDER, from, 0) : value;
        moved = MAKE_NODE(EOP_SUB, from, moved, MAKE_INT_CONSTANT(UINT_TYPE, (unsigned) STEP_OFFSET));
        if (check_null)
            value = MAKE_NODE(EOP_IF_NOT_NULL, from, value, moved);
        else
            value = SIMPLIFY_EXPRESSION(moved);
    }
    value = CONVERT_EXPR_TO_TYPE(value, type);
    if (type->attributes & TA_REFERENCE)
        value = FOLLOW_REFERENCE(value);
    return value;
}

/* a pointer to a class becomes one to its base OVER, and then to BASE, which is OVER or a base of it. QUALIFIERS: of the new type */
EXPR far pascal CONVERT_TO_BASE(EXPR value, TYPE over, TYPE base, int qualifiers, register int check_null)
{
    TYPE type;
    EXPR pointer;
    int not_null;

    not_null = 0;
    if (IS_NEVER_NULL(value)) {
        not_null = 1;
        check_null = 0;
    } else if (value->op == EOP_AUTO && value->left.symbol == FUNCTION_STATE.this_symbol &&
               (!FUNCTION_STATE.in_constructor && !FUNCTION_STATE.in_destructor || FUNCTION_STATE.has_this)) {
        not_null = 1;
        check_null = 0;
    }
    type = value->type->target;
    STEPS = 0;
    STEP_OFFSET = 0;
    if (over != base)
        FIND_STEPS(over, base);
    FIND_STEPS(type, over);
    if (check_null) {
        if (!STEP_OFFSET && !STEPS)
            check_null = 0;
        else {
            pointer = value;
            value = MAKE_OFFSET_NODE(EOP_PLACEHOLDER, value->type, 0);
        }
    }
    for (;;) {
        if (STEP_OFFSET) {
            value = MAKE_NODE(EOP_ADD, value->type, value, MAKE_INT_CONSTANT(UINT_TYPE, (unsigned) STEP_OFFSET));
            value = SIMPLIFY_EXPRESSION(value);
        }
        if (!STEPS)
            break;
        value = FOLLOW_VIRTUAL_BASE(value, base);
        STEP_OFFSET = STEPS->offset;
        STEPS = STEPS->next;
    }
    if (check_null)
        value = MAKE_NODE(EOP_IF_NOT_NULL, pointer->type, pointer, value);
    type = value->type;
    base = NEW_POINTER_TYPE(base, type->kind, qualifiers, 0, type->mode);
    value = CONVERT_EXPR_TO_TYPE(value, base);
    if (not_null && !IS_NEVER_NULL(value))
        value = MAKE_NODE(EOP_KEEP, value->type, value, 0);
    return value;
}

EXPR far pascal CALL_CONVERSION(EXPR value, SYMBOL function)
{
    value = ADDRESS_OF_VALUE(value);
    value = ACCESS_MEMBER(value, 0, function);
    value = BUILD_CPP_CALL(value, 0);
    return value;
}

EXPR far pascal MAKE_VARIABLE_OF_CONSTANT(EXPR constant)
{
    SYMBOL symbol, variable;

    symbol = constant->left.symbol;
    symbol->flags |= SYMF_USED;
    variable = symbol->next_of_name;
    variable->flags |= SYMF_USED;
    return MAKE_SYMBOL_NODE(variable);
}

int far pascal IS_CPP_LVALUE(EXPR value)
{
    for (;;) {
        switch (value->op) {
        case EOP_ASSIGN:
        case EOP_ADD_ASSIGN:
        case EOP_SUB_ASSIGN:
        case EOP_MUL_ASSIGN:
        case EOP_DIV_ASSIGN:
        case EOP_MOD_ASSIGN:
        case EOP_SHL_ASSIGN:
        case EOP_SHR_ASSIGN:
        case EOP_AND_ASSIGN:
        case EOP_OR_ASSIGN:
        case EOP_XOR_ASSIGN:
            return 1;
        case EOP_QUESTION:
            value = value->right.expr;
            if (!IS_LVALUE(value->left.expr) && !IS_CPP_LVALUE(value->left.expr))
                return 0;
        case EOP_COMMA:
            value = value->right.expr;
            if (IS_LVALUE(value))
                return 1;
            break;
        default:
            return 0;
        }
    }
}

/* an assignment, a comma or ?: that is used as an object, in terms of pointers */
EXPR far pascal MAKE_CPP_LVALUE(EXPR value)
{
    EXPR left, right;

    if (IS_LVALUE(value))
        return value;
    left = value->left.expr;
    right = value->right.expr;
    switch (value->op) {
    case EOP_ASSIGN:
    case EOP_ADD_ASSIGN:
    case EOP_SUB_ASSIGN:
    case EOP_MUL_ASSIGN:
    case EOP_DIV_ASSIGN:
    case EOP_MOD_ASSIGN:
    case EOP_SHL_ASSIGN:
    case EOP_SHR_ASSIGN:
    case EOP_AND_ASSIGN:
    case EOP_OR_ASSIGN:
    case EOP_XOR_ASSIGN: {
        EXPR before;

        value->left.expr = EVALUATE_ONCE(left, (EXPR _ss *) &before);
        left = before ? MAKE_NODE(EOP_COMMA, VOID_TYPE, before, value) : value;
        right = ADDRESS_OF(DUPLICATE_EXPR(value->left.expr));
        value = MAKE_NODE(EOP_COMMA, right->type, left, right);
        break;
    }
    case EOP_QUESTION:
        right->left.expr = ADDRESS_OF(MAKE_CPP_LVALUE(right->left.expr));
        right->right.expr = ADDRESS_OF(MAKE_CPP_LVALUE(right->right.expr));
        right->type = right->left.expr->type;
        right->kind = right->type->kind;
        break;
    case EOP_COMMA:
        value->right.expr = ADDRESS_OF(MAKE_CPP_LVALUE(right));
        break;
    }
    value->type = value->right.expr->type;
    value->kind = value->type->kind;
    return MAKE_CHECKED_NODE(EOP_DEREF, value, 0);
}

EXPR far pascal REPORT_IMPOSSIBLE(SYMBOL function)
{
    TYPE type;
    char far *what;

    AS_MEMBER(function)->more.made &= ~MADE_IMPOSSIBLE;
    type = AS_MEMBER(function)->owner;
    what = GET_LISTED_TEXT(TEXTS_MADE, AS_MEMBER(function)->more.made);
    REPORT_ERROR(MSG_CANNOT_GENERATE, what, (char far *) SPELL_STRUCT(type));
    return MAKE_ERROR_NODE();
}

/* the overloaded function that has the type WANTED, a pointer or a member pointer; 0 when there is none */
SYMBOL far pascal MATCH_OVERLOADED(EXPR name, TYPE wanted)
{
    TYPE type;
    SYMBOL function;

    if (name->op == EOP_OVERLOADED) {
        function = name->left.symbol;
    ordinary:
        if (!(KIND_FLAGS[wanted->kind] & KF_POINTER))
            return 0;
        type = wanted->target;
        if (type->kind != TK_FUNCTION)
            return 0;
        do {
            if (function->storage != SC_MEMBER || (AS_MEMBER(function)->flags & FNF_STATIC)) {
                if (!(function->flags & SYMF_CLASS_MEMBER) && AS_FUNCTION(function)->template_params) {
                    SYMBOL made = MATCH_FUNCTION_TEMPLATE(function, 0, type);

                    if (made)
                        return made;
                } else if (TYPES_COMPATIBLE(type, function->type, COMPARE_EXACTLY))
                    return function;
            }
            if (function->storage == SC_MEMBER)
                function = AS_MEMBER(function)->overloaded;
            else
                function = AS_FUNCTION(function)->overloaded;
        } while (function);
    } else {
        function = AS_MEMBER_NAME(name)->member;
        if (wanted->kind != TK_MEMBER_PTR)
            goto ordinary;
        if (!IS_ACCESSIBLE_BASE(AS_MEMBER_PTR(wanted)->owner, AS_MEMBER(function)->owner))
            return 0;
        type = AS_MEMBER_PTR(wanted)->target;
        if (type->kind != TK_FUNCTION)
            return 0;
        do {
            if (!(AS_MEMBER(function)->flags & FNF_STATIC) && SAME_MEMBER_FUNCTION(function->type, type))
                return function;
            function = AS_MEMBER(function)->overloaded;
        } while (function);
    }
    return function;
}

EXPR far pascal RESOLVE_OVERLOADED(TYPE wanted, EXPR name)
{
    SYMBOL function;

    if (name->op == EOP_OVERLOADED_MEMBER && !HAS_ADDRESS_SIGN(name) && wanted->kind == TK_MEMBER_PTR) {
        REPORT_ERROR(MSG_NAME_NEEDS_OBJECT, (char far *) SPELL_SYMBOL(AS_MEMBER_NAME(name)->member));
        return MAKE_ERROR_NODE();
    }
    function = MATCH_OVERLOADED(name, wanted);
    if (function) {
        if (function->storage != SC_MEMBER || (AS_MEMBER(function)->flags & FNF_STATIC))
            return MAKE_FUNCTION_NAME(function);
        name->op = EOP_MEMBER_NAME;
        AS_MEMBER_NAME(name)->member = function;
        return MEMBER_ADDRESS(name);
    }
    switch (name->op) {
    case EOP_OVERLOADED:
        function = name->left.symbol;
        break;
    case EOP_OVERLOADED_MEMBER:
        function = AS_MEMBER_NAME(name)->member;
        break;
    }
    REPORT_ERROR(MSG_NO_SUCH_OVERLOADED, (char far *) SPELL_SYMBOL_NAME(function), (char far *) SPELL_TYPE(wanted, 0));
    return MAKE_ERROR_NODE();
}

/* &class::member, where NAME is class::member */
EXPR far pascal MEMBER_ADDRESS(EXPR name)
{
    SYMBOL member;
    TYPE type, owner, qualifier;
    register int flags;

    qualifier = AS_MEMBER_NAME(name)->qualifier;
    if (!qualifier)
        return name;
    member = AS_MEMBER_NAME(name)->member;
    type = member->type;
    CHECK_ACCESS(member, LOOKUP_CLASS);
    if (AS_MEMBER(member)->flags & FNF_STATIC)
        return MAKE_NAME_NODE(EOP_SYMBOL, member);
    owner = AS_MEMBER(member)->owner;
    flags = member->flags & (TA_CONST | TA_VOLATILE);
    if (type->kind == TK_FUNCTION && (member->flags & SYMF_FAR))
        flags |= MPF_FAR;
    name->type = NEW_MEMBER_PTR_TYPE(type, owner, BASES_SINGLE, flags);
    name->kind = TK_MEMBER_PTR;
    name->op = EOP_MEMBER_PTR_CONST;
    AS_MEMBER_CONST(name)->member = member;
    AS_MEMBER_CONST(name)->offset = 0;
    AS_MEMBER_CONST(name)->base = 0;
    if (type->kind == TK_FUNCTION) {
        if (AS_MEMBER(member)->virtual_index) {
            SYMBOL table_pointer = FIND_VTABLE_POINTER(owner);

            AS_MEMBER_CONST(name)->table_pointer = table_pointer->value;
            AS_MEMBER_CONST(name)->virtual_index = AS_MEMBER(member)->virtual_index;
        } else
            AS_MEMBER_CONST(name)->table_pointer = AS_MEMBER_CONST(name)->virtual_index = 0;
    } else
        AS_MEMBER_CONST(name)->offset = member->value + 1;
    return name;
}

/* the value after = in a list of parameters */
void far pascal PARSE_DEFAULT_ARGUMENT(struct Param far *param)
{
    struct Destruction far *before;
    int state;
    EXPR value;
    int is_complete, errors;

    TEMPORARY_COUNT = 0;
    before = *TEMPORARIES;
    state = PARSE_STATE;
    PARSE_STATE = 1;
    value = PARSE_EXPRESSION(EXPR_NO_COMMA);
    errors = ERROR_COUNT;
    value = CONVERT_FOR_INITIALIZATION(FOR_ARGUMENT, value, 0, param->type, param->qualifiers & (TA_CONST | TA_VOLATILE),
                                  (int _ss *) &is_complete);
    PARSE_STATE = state;
    if (errors != ERROR_COUNT && value->op == EOP_ERROR) {
        REPORT_NAME_ERROR(param->name ? MSG_DEFAULT_MISMATCH + 1 : MSG_DEFAULT_MISMATCH, param->name);
        value = MAKE_ERROR_NODE();
    }
    PARAM_DEFAULT(param) = PACK_EXPR(value, before);
}

/* the arguments that the call does not have, from PARAM on */
EXPR far pascal ADD_DEFAULT_ARGUMENTS(EXPR arguments, struct Param far *param)
{
    EXPR last, value;

    last = arguments;
    if (last && last->op == EOP_LIST)
        for (;;) {
            value = last->right.expr;
            if (value->op != EOP_LIST)
                break;
            last = value;
        }
    do {
        if (!PARAM_DEFAULT(param))
            return MAKE_ERROR_NODE();
        value = UNPACK_EXPR(PARAM_DEFAULT(param));
        if (!arguments)
            arguments = value;
        else if (arguments->op == EOP_LIST)
            last = last->right.expr = MAKE_NODE(EOP_LIST, INT_TYPE, last->right.expr, value);
        else
            last = arguments = MAKE_NODE(EOP_LIST, INT_TYPE, arguments, value);
        param = param->next;
    } while (param);
    return arguments;
}

/* the object of a temporary is not made, so nothing has to destroy it */
void far pascal FORGET_TEMPORARY(SYMBOL symbol)
{
    TYPE type = symbol->type;

    if (HAS_DESTRUCTOR(type))
        FORGET_DESTRUCTION(symbol);
}

EXPR far pascal DROP_UNUSED_VALUE(EXPR value)
{
    EXPR left, right, second;

    for (;;) {
        int op = value->op;

        if (op == EOP_DEREF) {
            value = value->left.expr;
            if (value->op == EOP_COMMA) {
                value->type = VOID_TYPE;
                value->kind = TK_VOID;
                value = SIMPLIFY_EXPRESSION(value);
            }
            continue;
        }
        if (value->flags & EF_RESULT_OBJECT) {
            value = value->left.expr;
            continue;
        }
        if (op == EOP_QUESTION) {
            left = value->right.expr;
            right = left->left.expr;
            second = left->right.expr;
            if (!HAS_SIDE_EFFECTS(second)) {
                left->right.expr = MAKE_NODE(EOP_CAST, VOID_TYPE, MAKE_INT_CONSTANT(INT_TYPE, 0), 0);
                left->type = value->type = VOID_TYPE;
                left->kind = value->kind = TK_VOID;
                if (right->kind != TK_VOID)
                    left->left.expr = MAKE_NODE(EOP_CAST, VOID_TYPE, right, 0);
            } else if (!HAS_SIDE_EFFECTS(right)) {
                left->left.expr = MAKE_NODE(EOP_CAST, VOID_TYPE, MAKE_INT_CONSTANT(INT_TYPE, 0), 0);
                left->type = value->type = VOID_TYPE;
                left->kind = value->kind = TK_VOID;
                if (second->kind != TK_VOID)
                    left->right.expr = MAKE_NODE(EOP_CAST, VOID_TYPE, second, 0);
            }
            return value;
        }
        if (op == EOP_COMMA) {
            left = value->left.expr;
            right = value->right.expr;
            if (!HAS_SIDE_EFFECTS(left)) {
                value = right;
                continue;
            }
            if (!HAS_SIDE_EFFECTS(right)) {
                value = left;
                continue;
            }
            left = DROP_UNUSED_VALUE(left);
            if (!left) {
                value = right;
                continue;
            }
            right = DROP_UNUSED_VALUE(right);
            if (!right) {
                value = left;
                continue;
            }
            value->left.expr = left;
            value->right.expr = right;
            return value;
        }
        return value;
    }
}

TYPE far pascal VIRTUAL_BASE_PLACE_TYPE(TYPE base)
{
    int distance;
    TYPE type;

    if (!(AS_CLASS(base)->options & STO_THIS_SIZED_BASES))
        return VOID_NEAR_POINTER;
    distance = DISTANCE_IF(IS_FAR_CLASS(base));
    type = MAKE_POINTER_TYPE(base, 0, 0, distance);
    type = MAKE_POINTER_TYPE(type, 0, 0, distance);
    return type;
}

/* the address of a virtual base, which stands at PLACE */
EXPR far pascal FOLLOW_VIRTUAL_BASE(EXPR place, TYPE base)
{
    if (!(AS_CLASS(base)->options & STO_THIS_SIZED_BASES)) {
        register int op;
        TYPE type;
        int distance;

        if (place->kind == TK_NEAR_PTR) {
            int mode = place->type->mode;

            if (mode == PM_DATA || mode == PM_STACK && !MODEL_FAR_DATA && !DS_IS_NOT_SS) {
                distance = DIST_NEAR;
                op = EOP_DEREF;
            } else {
                distance = DIST_FAR;
                op = EOP_BASED_DEREF;
            }
        } else {
            distance = DIST_FAR;
            op = EOP_BASED_DEREF;
        }
        type = MAKE_POINTER_TYPE(base, 0, 0, distance);
        return MAKE_NODE(op, type, place, 0);
    }
    return MAKE_CHECKED_NODE(EOP_DEREF, CONVERT_EXPR_TO_TYPE(place, VIRTUAL_BASE_PLACE_TYPE(base)), 0);
}

/* an object where a number or a pointer is needed */
EXPR far pascal CLASS_TO_VALUE(EXPR value)
{
    SYMBOL conversion;

    if (value->kind == TK_STRUCT) {
        conversion = FIND_USER_CONVERSION(0, KF_INTEGER | KF_REAL | KF_POINTER | KF_MEMBER_PTR, value->type, value->flags, 0, 1);
        if (CONVERSION_FAILED)
            value = MAKE_ERROR_NODE();
        else
            value = conversion ? CALL_CONVERSION(value, conversion) : REPORT_EXPR_ERROR(MSG_STRUCT_MISUSED);
    }
    return value;
}

/* a member function that is pascal gets its object last, behind the other arguments; the hidden pointer to a
   result stays the first one */
static EXPR near pascal MOVE_THIS_LAST(EXPR arguments, TYPE function_type)
{
    register int has_result_pointer;
    EXPR object;

    if (!arguments || arguments->op != EOP_LIST)
        return arguments;
    has_result_pointer = 0;
    function_type = function_type->target;
    if ((function_type->kind == TK_MEMBER_PTR || function_type->kind == TK_STRUCT) && RETURNED_IN_MEMORY(function_type))
        has_result_pointer = 1;
    if (arguments->right.expr->op != EOP_LIST) {
        if (!has_result_pointer) {
            object = arguments->left.expr;
            arguments->left.expr = arguments->right.expr;
            arguments->right.expr = object;
        }
        return arguments;
    }
    if (has_result_pointer) {
        object = arguments->right.expr->left.expr;
        arguments->right.expr = arguments->right.expr->right.expr;
    } else {
        object = arguments->left.expr;
        arguments = arguments->right.expr;
    }
    return APPEND_ARGUMENT(arguments, object);
}

static EXPR near pascal LOWER_VIRTUAL_CALL(EXPR call);
static EXPR near pascal LOWER_MEMBER_PTR_CALL(EXPR call);
static EXPR near pascal LOWER_IF_NOT_NULL(EXPR node);

EXPR far pascal LOWER_CPP_EXPR(EXPR value)
{
    register int op;

again:
    if (!value)
        return value;
    op = value->op;
    if (value->kind == TK_MEMBER_PTR) {
        if (op == EOP_MEMBER_PTR_CONST)
            return MEMBER_PTR_CONSTANT_IN_MEMORY(value);
        if (op == EOP_ASSIGN && value->right.expr->op == EOP_MEMBER_PTR_CONVERT) {
            int left_op = value->left.expr->op;

            if ((left_op == EOP_SYMBOL || left_op == EOP_PARAM || left_op == EOP_AUTO) && value->left.expr->right.offset == 0) {
                TYPE to = value->type, from = value->right.expr->left.expr->type;
                enum MemberBases from_bases, to_bases;

                if (AS_MEMBER_PTR(from)->target->kind == TK_FUNCTION) {
                    value = LOWER_MEMBER_PTR_ASSIGNMENT(value);
                    goto again;
                }
                from_bases = AS_MEMBER_PTR(from)->bases;
                to_bases = AS_MEMBER_PTR(to)->bases;
                if (from_bases == BASES_VIRTUAL && to_bases == BASES_VIRTUAL &&
                    (AS_CLASS(AS_MEMBER_PTR(from)->owner)->flags & STF_VIRTUAL_BASES)) {
                    value = LOWER_MEMBER_PTR_ASSIGNMENT(value);
                    goto again;
                }
            }
        }
        if (op != EOP_MEMBER_PTR_CONVERT)
            SIMPLIFY_MEMBER_PTR_TYPE(value);
    } else if (value->kind == TK_ENUM) {
        value->type = AS_ENUM(value->type)->base;
        value->kind = value->type->kind;
    }
    if (op <= EOP_ELLIPSIS) {
        if (op == EOP_SYMBOL) {
            SYMBOL symbol = value->left.symbol;

            if (symbol->storage == SC_BLOCK_STATIC && !symbol->segment) {
                symbol->segment = BSS_SEGMENT;
                symbol->flags |= SYMF_ASSIGNED;
                RESERVE_VARIABLE(symbol);
            }
        }
        return value;
    }
    if (op >= EOP_VIRTUAL_CALL)
        switch (op) {
        case EOP_BITFIELD:
            value->left.expr = LOWER_CPP_EXPR(value->left.expr);
            return value;
        case EOP_ARGUMENT_OBJECT:
            value->left.expr = LOWER_CPP_EXPR(value->left.expr);
            return value;
        case EOP_VIRTUAL_CALL:
            value = SIMPLIFY_EXPRESSION(LOWER_VIRTUAL_CALL(value));
            goto again;
        case EOP_IF_NOT_NULL:
            value = SIMPLIFY_EXPRESSION(LOWER_IF_NOT_NULL(value));
            goto again;
        case EOP_MEMBER_PTR_CONVERT:
            value = SIMPLIFY_EXPRESSION(LOWER_MEMBER_PTR_CONVERSION(value));
            goto again;
        case EOP_KEEP:
            value = value->left.expr;
            goto again;
        }
    else if (op == EOP_MEMBER_PTR_CALL) {
        value = SIMPLIFY_EXPRESSION(LOWER_MEMBER_PTR_CALL(value));
        goto again;
    } else if (op == EOP_EQ || op == EOP_NE) {
        if (value->left.expr->kind == TK_MEMBER_PTR) {
            value = LOWER_MEMBER_PTR_COMPARISON(value);
            goto again;
        }
    } else if (op == EOP_CALL) {
        EXPR name = value->left.expr;

        if (name->op == EOP_SYMBOL) {
            SYMBOL function = name->left.symbol;

            if (function->storage == SC_MEMBER && !(AS_MEMBER(function)->flags & FNF_STATIC) && function->type->mode == CONV_PASCAL &&
                !(AS_CLASS(AS_MEMBER(function)->owner)->options & STO_PASCAL_THIS_FIRST))
                value->right.expr = MOVE_THIS_LAST(value->right.expr, function->type);
        }
    }
    value->right.expr = LOWER_CPP_EXPR(value->right.expr);
    value->left.expr = LOWER_CPP_EXPR(value->left.expr);
    return value;
}

EXPR far pascal RETURN_ERROR_NODE(EXPR value)
{
    return MAKE_ERROR_NODE();
}

EXPR far pascal EVALUATE_ONCE(EXPR value, register EXPR _ss *first)
{
    EXPR store;
    TYPE type;
    SYMBOL variable;
    int is_object;

    store = 0;
    if (HAS_SIDE_EFFECTS(value)) {
        if (value->op == EOP_COMMA) {
            EXPR right = value->right.expr;

            int op = right->op;

            if (op == EOP_SYMBOL || op == EOP_PARAM || op == EOP_AUTO) {
                *first = value->left.expr;
                return right;
            }
        }
        is_object = 0;
        if (IS_LVALUE(value)) {
            value = ADDRESS_OF(value);
            is_object = 1;
        }
        type = value->type;
        variable = NEW_TEMPORARY(type);
        variable->flags |= SYMF_WARNED | SYMF_USED;
        store = MAKE_NODE(EOP_ASSIGN, type, MAKE_SYMBOL_NODE(variable), value);
        value = MAKE_SYMBOL_NODE(variable);
        if (is_object)
            value = MAKE_CHECKED_NODE(EOP_DEREF, value, 0);
    }
    *first = store;
    return value;
}

/* object->table[index](arguments) */
static EXPR near pascal LOWER_VIRTUAL_CALL(EXPR call)
{
    SYMBOL function;
    EXPR value, arguments;
    TYPE type, char_pointer;
    EXPR object, before;
    TYPE table_type, slot_type;
    int distance;
    TYPE owner;
    register int place, is_near;

    function = AS_VIRTUAL_CALL(call)->function;
    type = function->type;
    owner = AS_MEMBER(function)->owner;
    object = EVALUATE_ONCE(AS_VIRTUAL_CALL(call)->object, (EXPR _ss *) &before);
    object = CONVERT_FOR_ASSIGNMENT(object, type->more.params->type, 1);
    is_near = object->kind == TK_NEAR_PTR ? 1 : 0;
    if (object->op == EOP_ERROR)
        return object;
    char_pointer = is_near ? CHAR_NEAR_POINTER : CHAR_FAR_POINTER;
    value = DUPLICATE_EXPR(object);
    place = AS_VIRTUAL_CALL(call)->table_pointer;
    if (place)
        value = MAKE_CHECKED_NODE(EOP_ADD, CONVERT_EXPR_TO_TYPE(value, char_pointer), MAKE_INT_CONSTANT(UINT_TYPE, (unsigned) place));
    table_type = AS_CLASS(owner)->flags & STF_FAR_OBJECT ? (&FAR_TO_FAR_POINTER)[is_near] : (&FAR_TO_NEAR_POINTER)[is_near];
    value = MAKE_CHECKED_NODE(EOP_DEREF, CONVERT_FOR_ASSIGNMENT(value, table_type, 1), 0);
    distance = DISTANCE_IF(function->flags & SYMF_FAR);
    slot_type = MAKE_POINTER_TYPE(type, 0, 0, distance);
    if (AS_MEMBER(function)->flags & FNF_DISPATCHED) {
        SYMBOL dispatch = AS_CLASS(owner)->flags & STF_FAR_OBJECT ? DISPATCH_FAR : DISPATCH_NEAR;
        TYPE result_type;

        value = CALL_LIBRARY(dispatch, value, MAKE_INT_CONSTANT(INT_TYPE, AS_MEMBER(function)->virtual_index), (EXPR) 0);
        dispatch->flags |= SYMF_USED;
        result_type = MAKE_POINTER_TYPE(slot_type, 0, 0, DIST_FAR);
        value = CONVERT_EXPR_TO_TYPE(value, result_type);
    } else {
        place = AS_MEMBER(function)->virtual_index - 1;
        if (place)
            value = MAKE_CHECKED_NODE(EOP_ADD, value, MAKE_INT_CONSTANT(UINT_TYPE, (unsigned) place));
    }
    value = MAKE_NODE(EOP_DEREF, slot_type, value, 0);
    value = MAKE_NODE(EOP_DEREF, type, value, 0);
    arguments = AS_VIRTUAL_CALL(call)->arguments;
    type = type->target;
    if (function->type->mode == CONV_PASCAL && !(AS_CLASS(AS_MEMBER(function)->owner)->options & STO_PASCAL_THIS_FIRST))
        arguments = APPEND_ARGUMENT(arguments, object);
    else if ((type->kind == TK_MEMBER_PTR || type->kind == TK_STRUCT) && RETURNED_IN_MEMORY(type)) {
        if (arguments->op == EOP_LIST)
            arguments->right.expr = MAKE_NODE(EOP_LIST, VOID_TYPE, object, arguments->right.expr);
        else
            arguments = MAKE_NODE(EOP_LIST, VOID_TYPE, arguments, object);
    } else
        arguments = arguments ? MAKE_NODE(EOP_LIST, VOID_TYPE, object, arguments) : object;
    value = MAKE_NODE(EOP_CALL, type, value, arguments);
    if (before)
        value = MAKE_NODE(EOP_COMMA, type, before, value);
    value->type = call->type;
    value->kind = call->kind;
    return value;
}

/* (object->*member)(arguments): the member pointer in memory has the function first, and then what moves the object */
static EXPR near pascal LOWER_MEMBER_PTR_CALL(EXPR call)
{
    SYMBOL member_variable;
    EXPR member;
    TYPE member_type;
    enum MemberBases bases;
    EXPR before;
    TYPE owner, function_type;
    EXPR value, arguments, part, object;
    TYPE this_type;
    SYMBOL object_variable;
    TYPE pointer_type;
    int distance;

    member = call->left.expr->right.expr;
    member_type = member->type;
    bases = AS_MEMBER_PTR(member_type)->bases;
    owner = AS_MEMBER_PTR(member_type)->owner;
    if (AS_CLASS(owner)->size && bases != BASES_SINGLE && !EXACT_MEMBER_POINTERS) {
        if (!HAS_SEVERAL_BASES(owner))
            bases = BASES_SINGLE;
        else if (bases == BASES_VIRTUAL && !(AS_CLASS(owner)->flags & STF_VIRTUAL_BASES))
            bases = BASES_MULTIPLE;
    }
    function_type = AS_MEMBER_PTR(member_type)->target;
    this_type = function_type->more.params->type;
    before = 0;
    object = call->left.expr->left.expr;
    if (bases != BASES_SINGLE) {
        register int offset = KIND_SIZES[function_type->attributes & FF_FAR ? TK_FAR_PTR : TK_NEAR_PTR].size;

        switch (member->op) {
        case EOP_SYMBOL:
        case EOP_PARAM:
        case EOP_AUTO:
            before = 0;
            member_variable = member->left.symbol;
            member = MAKE_SYMBOL_NODE(member_variable);
            goto known;                 /* match: the break itself leaves one jump fewer */
        default:
            member_variable = NEW_TEMPORARY(member_type);
            member_variable->flags |= SYMF_WARNED | SYMF_USED;
            before = MAKE_NODE(EOP_ASSIGN, member_type, MAKE_SYMBOL_NODE(member_variable), member);
            if (member->right.expr && member->right.expr->op == EOP_MEMBER_PTR_CONVERT)
                before = LOWER_MEMBER_PTR_ASSIGNMENT(before);
            member = MAKE_SYMBOL_NODE(member_variable);
        known:
            break;
        }
        if (bases == BASES_MULTIPLE) {
            part = MAKE_PART(member_variable, offset, UINT_TYPE);
            object = MAKE_NODE(EOP_ADD, object->type, object, part);
        } else {
            if ((object->op == EOP_SYMBOL || object->op == EOP_PARAM || object->op == EOP_AUTO) && object->right.offset == 0)
                object_variable = object->left.symbol;
            else {
                object_variable = NEW_TEMPORARY(object->type);
                object_variable->flags |= SYMF_WARNED | SYMF_USED;
                part = MAKE_SYMBOL_NODE(object_variable);
                part = MAKE_NODE(EOP_ASSIGN, part->type, part, object);
                before = before ? MAKE_NODE(EOP_COMMA, VOID_TYPE, before, part) : part;
            }
            object = MOVE_TO_MEMBER(member_variable, object_variable, object_variable->type, offset, 0);
        }
    }
    distance = DISTANCE_IF(function_type->attributes & FF_FAR);
    pointer_type = MAKE_POINTER_TYPE(function_type, 0, 0, distance);
    member = LOWER_CPP_EXPR(member);
    member->type = pointer_type;
    member->kind = pointer_type->kind;
    value = MAKE_NODE(EOP_DEREF, function_type, member, 0);
    object = CONVERT_FOR_ASSIGNMENT(object, this_type, 0);
    arguments = call->right.expr;
    if (function_type->mode == CONV_PASCAL && !(AS_CLASS(owner)->options & STO_PASCAL_THIS_FIRST))
        arguments = APPEND_ARGUMENT(arguments, object);
    else if (RETURNED_IN_MEMORY(function_type->target)) {
        if (arguments->op == EOP_LIST)
            arguments->right.expr = MAKE_NODE(EOP_LIST, INT_TYPE, object, arguments->right.expr);
        else
            arguments = MAKE_NODE(EOP_LIST, INT_TYPE, arguments, object);
    } else
        arguments = arguments ? MAKE_NODE(EOP_LIST, INT_TYPE, object, arguments) : object;
    value = MAKE_NODE(EOP_CALL, call->type, value, arguments);
    if (before)
        value = MAKE_NODE(EOP_COMMA, value->type, before, value);
    return value;
}

/* pointer ? moved pointer : pointer */
static EXPR near pascal LOWER_IF_NOT_NULL(EXPR node)
{
    EXPR before, pointer, moved, rest, holder;
    register int not_null;

    pointer = node->left.expr;
    moved = node->right.expr;
    if (IS_NEVER_NULL(pointer))
        not_null = 1;
    else {
        not_null = 0;
        pointer = EVALUATE_ONCE(pointer, (EXPR _ss *) &before);
    }
    rest = moved;
    for (;;) {
        holder = rest;
        switch (rest->op) {
        case EOP_ADD:
        case EOP_SUB:
        case EOP_DEREF:
        case EOP_BASED_DEREF:
        case EOP_CAST:
            rest = rest->left.expr;
            if (rest->op != EOP_PLACEHOLDER)
                continue;
            holder->left.expr = DUPLICATE_EXPR(pointer);
        }
        break;
    }
    if (not_null)
        return moved;
    node = MAKE_NODE(EOP_COLON, node->type, moved, DUPLICATE_EXPR(pointer));
    node = MAKE_NODE(EOP_QUESTION, node->type, MAKE_CONDITION(pointer), node);
    if (before)
        node = MAKE_NODE(EOP_COMMA, node->type, before, node);
    return node;
}

EXPR far pascal DESTROY_TEMPORARIES(EXPR value, struct Destruction far *older)
{
    EXPR first, destroy;

    destroy = DESTROY_OBJECTS(*TEMPORARIES, older, 1);
    if (!value)
        return destroy;
    if (value->kind == TK_VOID)
        return MAKE_NODE(EOP_COMMA, VOID_TYPE, value, destroy);
    value = EVALUATE_ONCE(value, (EXPR _ss *) &first);
    if (CURRENT_SCOPE->kind <= 1)
        FILE_DESTRUCTORS = older;
    else
        FUNCTION_STATE.destructions = FORGET_DESTRUCTIONS(FUNCTION_STATE.destructions, older);
    first = MAKE_NODE(EOP_COMMA, VOID_TYPE, first, destroy);
    return MAKE_NODE(EOP_COMMA, value->type, first, value);
}

void far pascal INIT_CPP_EXPR(void)
{
    FREE_STEPS = 0;
}
