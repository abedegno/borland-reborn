/* segment: 5 at 0000 */
/* in BCC: 27 at 0000 */
/* EXPRPARS.C: the expression parser, and the checks of operands. An operator is checked as soon as it has been read:
   CHECK_OPERATOR converts the operands and makes the node. In #if a name that is no macro counts as 0. The compiler does the
   same work on types and operands, and CPP.EXE has all of it. */
#include "TREES.H"
#include "CPP.H"
#include "TYPES.H"
#include "TOKEN.H"
#include "INPUT.H"
#include "DIAG.H"
#include "DECL.H"
#include "MEMORY.H"
#include "EXPRPARS.H"

#define NEXT()          (*NEXT_TOKEN)()
#define INT_TYPE        BASIC_TYPES[TK_INT]
#define UINT_TYPE       BASIC_TYPES[TK_UINT]
#define BYTE_TYPE       BASIC_TYPES[TK_UCHAR]
#define IS_POINTER(node) (KIND_FLAGS[(node)->kind] & KF_POINTER)
#define QUALIFIERS      (TA_CONST | TA_VOLATILE)

extern int SCRATCH_COUNT;
extern int PROMOTED_KINDS[];            /* by kind: the one that it becomes in an expression, or 0 */
extern SYMBOL STRING_SYMBOL;            /* the strings of the program */
int CONSTANT_KIND;                      /* the kind of type of the last constant expression */
EXPR SAVED_EXPRESSION;                  /* what TOK_NONE stands for: an expression that has been read already */

/* how tightly an operator binds. LEVELS has the level of each binary operator, by token; 0 is no operator. */
#define LEVEL_OR        7               /* | ^ & == < << + * are 7 to 14 */
#define LEVEL_SHIFT     12
#define LEVEL_ADD       13

static byte LEVELS[] = {
    0, 0, 0, 0, 0, 0, 0, 0, 1, 0,                       /* , */
    0, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2,                 /* = += and the others */
    13, 13, 14, 14, 14,                                 /* + - * / % */
    9, 7, 8, 12, 12,                                    /* & | ^ << >> */
    3, 0, 5, 6,                                         /* ? : || && */
    15, 15,                                             /* .* ->* */
    10, 10, 11, 11, 11, 11                              /* == != < > <= >= */
};

static byte OPERATORS[] = {
    0, 0, 0, 0, 0, 0, 0, 0, EOP_COMMA, 0, 0,
    EOP_ASSIGN, EOP_ADD_ASSIGN, EOP_SUB_ASSIGN, EOP_MUL_ASSIGN, EOP_DIV_ASSIGN, EOP_MOD_ASSIGN,
    EOP_AND_ASSIGN, EOP_OR_ASSIGN, EOP_XOR_ASSIGN, EOP_SHL_ASSIGN, EOP_SHR_ASSIGN,
    EOP_ADD, EOP_SUB, EOP_MUL, EOP_DIV, EOP_MOD, EOP_AND, EOP_OR, EOP_XOR, EOP_SHL, EOP_SHR,
    EOP_QUESTION, EOP_COLON, EOP_OROR, EOP_ANDAND, EOP_DOT_STAR, EOP_ARROW_STAR,
    EOP_EQ, EOP_NE, EOP_LT, EOP_GT, EOP_LE, EOP_GE
};

/* by level: 1 when a - b - c is (a - b) - c. bug: level 15 is missing, so .* takes the first byte of OPERAND_RULES. */
#define FROM_THE_LEFT   1
static byte ASSOCIATIVITY[] = { 0, 1, 2, 2, 2, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1 };

/* by operator, from EOP_ADD on: which operands it may have, and what becomes of them */
#define OPND_REAL       0x01            /* other operands than integers and enums need one of these */
#define OPND_POINTER    0x02
#define OPND_VOID       0x04
#define OPND_SEG        0x08
#define OPND_STRUCT     0x10
#define OPND_MEMBER_PTR 0x20
#define OPND_ANY        0x3F
#define RULE_KEEP_LEFT  0x40            /* the left operand is not converted to the type of the right one */
#define RULE_TO_LEFT    0x100           /* the right one gets the type of the left one */
#define RULE_TO_BYTE    0x200           /* the right one becomes an unsigned char */
#define RULE_COUNT      0x300           /* the same, without a warning */
#define RULE_RIGHT      0x300
#define RULE_INT        0x400           /* the result is an int */
#define RULE_PROMOTE    0x800
#define RULE_LVALUE     0x1000
#define RULE_2000       0x2000          /* not used */

#define RULE_COMPARE    (RULE_INT | OPND_SEG | OPND_POINTER | OPND_REAL)
#define RULE_LOGICAL    (OPND_MEMBER_PTR | OPND_SEG | OPND_POINTER | OPND_REAL)

static int OPERAND_RULES[] = {
    RULE_PROMOTE | OPND_SEG | OPND_POINTER | OPND_REAL,         /* + */
    RULE_PROMOTE | OPND_POINTER | OPND_REAL,                    /* - */
    RULE_PROMOTE | OPND_REAL,                                   /* * */
    RULE_PROMOTE | OPND_REAL,                                   /* / */
    RULE_PROMOTE,                                               /* % */
    RULE_PROMOTE | RULE_TO_BYTE | RULE_KEEP_LEFT,               /* << */
    RULE_PROMOTE | RULE_TO_BYTE | RULE_KEEP_LEFT,               /* >> */
    0, 0, 0,                                                    /* & | ^ */
    RULE_2000 | RULE_LVALUE | RULE_TO_LEFT | OPND_ANY & ~OPND_VOID,     /* = */
    RULE_LVALUE | RULE_TO_LEFT | OPND_POINTER | OPND_REAL,      /* += */
    RULE_LVALUE | RULE_TO_LEFT | OPND_POINTER | OPND_REAL,      /* -= */
    RULE_LVALUE | RULE_TO_LEFT | OPND_REAL,                     /* *= */
    RULE_LVALUE | RULE_TO_LEFT | OPND_REAL,                     /* /= */
    RULE_LVALUE | RULE_TO_LEFT,                                 /* %= */
    RULE_LVALUE | RULE_COUNT,                                   /* <<= */
    RULE_LVALUE | RULE_COUNT,                                   /* >>= */
    RULE_LVALUE | RULE_TO_LEFT,                                 /* &= */
    RULE_LVALUE | RULE_TO_LEFT,                                 /* |= */
    RULE_LVALUE | RULE_TO_LEFT,                                 /* ^= */
    RULE_COMPARE | OPND_MEMBER_PTR,                             /* == */
    RULE_COMPARE | OPND_MEMBER_PTR,                             /* != */
    RULE_COMPARE, RULE_COMPARE, RULE_COMPARE, RULE_COMPARE,     /* > < >= <= */
    RULE_LVALUE | OPND_POINTER | OPND_REAL,                     /* x++ */
    RULE_LVALUE | OPND_POINTER | OPND_REAL,                     /* x-- */
    OPND_ANY, OPND_ANY,                                         /* ? : */
    RULE_LOGICAL, RULE_LOGICAL,                                 /* && || */
    OPND_ANY, OPND_ANY, OPND_ANY,                               /* 2Ah, the comma, 2Ch */
    0, 0,
    OPND_MEMBER_PTR | OPND_STRUCT,                              /* .* */
    OPND_MEMBER_PTR | OPND_STRUCT | OPND_POINTER,               /* ->* */
    RULE_PROMOTE | OPND_REAL, RULE_PROMOTE | OPND_REAL, RULE_PROMOTE,   /* + - ~ with one operand */
    RULE_LOGICAL,                                               /* ! */
    OPND_SEG | OPND_POINTER,                                    /* * with one operand */
    RULE_2000 | OPND_ANY & ~OPND_VOID,                          /* & with one operand */
    0, 0, 0, 0, 0, 0, 0, 0, 0
};

/* by EXPR_...: the token that ends the expression. TOK_NONE is none. */
static byte END_TOKENS[] = { TOK_NONE, TOK_NONE, TOK_COMMA, TOK_COLON, TOK_END_OF_LINE, TOK_COMMA };

/* by kind, from float on */
#define FIRST_CHECKED   TK_FLOAT
static byte OPERAND_CLASSES[] = {
    OPND_REAL, OPND_REAL, OPND_REAL, OPND_VOID,
    OPND_POINTER, OPND_SEG, OPND_POINTER, OPND_POINTER,         /* near _seg far huge */
    OPND_POINTER, OPND_POINTER,                                 /* arrays and functions */
    OPND_STRUCT, 0, OPND_MEMBER_PTR
};
static int OPERAND_MESSAGES[] = {
    MSG_REAL_MISUSED, MSG_REAL_MISUSED, MSG_REAL_MISUSED, MSG_TYPE_NOT_ALLOWED,
    MSG_POINTER_MISUSED, MSG_POINTER_MISUSED, MSG_POINTER_MISUSED, MSG_POINTER_MISUSED,
    MSG_POINTER_MISUSED, MSG_POINTER_MISUSED,
    MSG_STRUCT_MISUSED, 0, MSG_MEMBER_POINTER_MISUSED
};

static EXPR near pascal READ_UNARY(int context);
static EXPR near pascal CHECK_OPERATOR(int op, EXPR left, EXPR right);
static int near pascal HAS_WRONG_KIND(int kind, byte allowed);
static int near pascal IS_IN_REGISTER(EXPR node);
static EXPR near pascal MAKE_TARGET_SIZE(EXPR pointer);
static EXPR near pascal SCALE_INDEX(EXPR index, EXPR pointer);
static int near pascal CHECK_RANGE(int op, EXPR constant, int kind);
static EXPR near pascal CONVERT_COMPARED_POINTER(EXPR value, EXPR _ss *other, int ordered);

/* reads an expression, up to an operator that binds less tightly than the level; previous is the operator before it, 0 for none */
static EXPR near pascal READ_EXPRESSION(unsigned level, byte mode, int previous, int context)
{
    EXPR left;
    int associativity;
    EXPR right;
    int line;
    int op;
    EXPR other;
    int next_level;

    if (_SP < STACK_LIMIT)
        REPORT_FATAL(MSG_OUT_OF_MEMORY);
    left = READ_UNARY(context);
    if (left == 0)
        return left;
    associativity = ASSOCIATIVITY[level];
    for (;;) {
        if (TOKEN.kind > TOK_GE)
            break;
        if (END_TOKENS[mode] == TOKEN.kind)
            break;
        if (mode == EXPR_TEMPLATE && TOKEN.kind == TOK_GT)
            break;
        next_level = LEVELS[TOKEN.kind];
        if (next_level == 0)
            break;
        op = OPERATORS[TOKEN.kind];
        line = MESSAGE_LINE = TOKEN.line;
        if (previous && op != previous && level >= LEVEL_OR && next_level >= LEVEL_OR
            && (level <= LEVEL_SHIFT && next_level <= LEVEL_SHIFT
                || level == LEVEL_ADD && next_level == LEVEL_SHIFT
                || level == LEVEL_SHIFT && next_level == LEVEL_ADD))
            REPORT_WARNING(MSG_AMBIGUOUS_OPERATORS);
        if (level > next_level)
            break;
        if (level == next_level && associativity == FROM_THE_LEFT)
            break;
        if (op == EOP_QUESTION) {
            if (left->op != EOP_CONST)
                left = MAKE_CONDITION(left);
            NEXT();
            right = READ_EXPRESSION(0, EXPR_TO_COLON, 0, context);
            if (right == 0)
                return right;
            if (TOKEN.kind != TOK_COLON) {
                REPORT_AND_SKIP(MSG_COLON_EXPECTED);
                return 0;
            }
            NEXT();
            other = READ_EXPRESSION(LEVELS[TOK_QUESTION], mode, 0, context);
            if (other == 0)
                return other;
            MESSAGE_LINE = line;
            right = CHECK_OPERATOR(EOP_COLON, right, other);
            left = CHECK_OPERATOR(EOP_QUESTION, left, right);
        } else {
            NEXT();
            right = READ_EXPRESSION(next_level, mode, op, context);
            if (right == 0)
                return 0;
            MESSAGE_LINE = line;
            left = CHECK_OPERATOR(op, left, right);
        }
    }
    return left;
}

/* an operator with one operand, a cast, a name, a constant, or an expression in parentheses */
static EXPR near pascal READ_UNARY(int context)
{
    EXPR node, operand;
    int offset;
    TYPE type;
    unsigned length;

    MESSAGE_LINE = TOKEN.line;
    switch (TOKEN.kind) {
    case TOK_PLUS:
        NEXT();
        node = READ_UNARY(context);
        if (node == 0)
            return 0;
        node = CHECK_OPERATOR(EOP_PLUS, node, 0);
        break;
    case TOK_MINUS:
        NEXT();
        node = READ_UNARY(context);
        if (node == 0)
            return 0;
        node = CHECK_OPERATOR(EOP_NEG, node, 0);
        break;
    case TOK_NOT:
        NEXT();
        node = READ_UNARY(context);
        if (node == 0)
            return 0;
        node = CHECK_OPERATOR(EOP_NOT, node, 0);
        break;
    case TOK_TILDE:
        NEXT();
        node = READ_UNARY(context);
        if (node == 0)
            return 0;
        node = CHECK_OPERATOR(EOP_COMPL, node, 0);
        break;
    case TOK_SIZEOF:
        if (NEXT() == TOK_LPAREN) {
            if (TOKEN_IS_TYPE_START(NEXT())) {
                type = PARSE_TYPE_NAME();
                if (type == 0)
                    return 0;
                TOKEN.value.number = TYPE_SIZE(type);
                if (TOKEN.value.number == 0)
                    REPORT_ERROR(MSG_TYPE_NOT_ALLOWED);
                type = type->kind == TK_ARRAY && (type->attributes & TA_HUGE_ARRAY) ? BASIC_TYPES[TK_ULONG] : UINT_TYPE;
                node = MAKE_INT_CONSTANT(type, TOKEN.value.number);
                break;
            }
            operand = READ_EXPRESSION(0, EXPR_ANY, 0, 0);
            if (operand == 0)
                return 0;
            if (TOKEN.kind != TOK_RPAREN) {
                REPORT_AND_SKIP(MSG_EXPRESSION_SYNTAX);
                return 0;
            }
            TOKEN.kind = TOK_NONE;      /* in sizeof (a)[1] the operand goes on */
            SAVED_EXPRESSION = operand;
            operand = READ_UNARY(0);
        } else {
            operand = READ_UNARY(context);
            if (operand == 0)
                return 0;
        }
        type = operand->type;
        if (operand->op == EOP_ADDR && (operand->flags & EF_IMPLICIT))
            type = operand->left.expr->type;
        else if (operand->op == EOP_BITFIELD)
            REPORT_ERROR(MSG_SIZEOF_BITFIELD);
        if (type->kind == TK_FUNCTION) {
            REPORT_ERROR(MSG_SIZEOF_FUNCTION);
            TOKEN.value.number = 1;
        } else {
            TOKEN.value.number = TYPE_SIZE(type);
            if (TOKEN.value.number == 0)
                REPORT_ERROR(MSG_TYPE_NOT_ALLOWED);
        }
        type = type->kind == TK_ARRAY && (type->attributes & TA_HUGE_ARRAY) ? BASIC_TYPES[TK_ULONG] : UINT_TYPE;
        node = MAKE_INT_CONSTANT(type, TOKEN.value.number);
        break;
    case TOK_LPAREN:
        if (TOKEN_IS_TYPE_START(NEXT())) {
            type = PARSE_TYPE_NAME();
            if (type == 0)
                return 0;
            node = READ_UNARY(context);
            if (node == 0 || node->op == EOP_ERROR)
                return node;
            operand = CONVERT_FOR_ASSIGNMENT(node, type, 1);
            if (operand == 0)
                REPORT_ERROR(type->kind == TK_VOID ? MSG_TYPE_NOT_ALLOWED : MSG_INCOMPATIBLE_TYPES);
            else
                node = operand;
        } else {
            node = READ_EXPRESSION(0, EXPR_ANY, 0, context);
            if (node == 0)
                return 0;
            if (TOKEN.kind != TOK_RPAREN) {
                REPORT_AND_SKIP(MSG_PARENTHESIS_EXPECTED);
                return 0;
            }
            NEXT();
        }
        break;
    case TOK_IDENT:
        node = MAKE_INT_CONSTANT(INT_TYPE, 0);
        NEXT();
        break;
    case TOK_CHAR_CONST:
    case TOK_INT_CONST:
        node = MAKE_INT_CONSTANT(BASIC_TYPES[TOKEN.type], TOKEN.value.number);
        NEXT();
        break;
    case TOK_FLOAT_CONST:
        if (IN_DIRECTIVE && LANGUAGE == LANG_ANSI) {
            REPORT_AND_SKIP(MSG_REAL_MISUSED);
            return 0;
        }
        node = MAKE_REAL_CONSTANT(BASIC_TYPES[TOKEN.type], TOKEN.value.real);
        NEXT();
        break;
    case TOK_STRING:
        length = 0;
        do
            length += TOKEN.value.length;
        while (NEXT() == TOK_STRING);
        offset = 0;
        type = NEW_ARRAY_TYPE(length + 1, CHAR_TYPE, 0);
        node = MAKE_STORAGE_NODE(EOP_SYMBOL, type, STRING_SYMBOL, offset, 4);
        node = MAKE_ADDRESS_NODE(type->target, node, 0);
        node->flags |= EF_IMPLICIT;
        break;
    case TOK_NONE:
        node = SAVED_EXPRESSION;
        NEXT();
        break;
    default:
        REPORT_AND_SKIP(MSG_EXPRESSION_SYNTAX);
        return 0;
    }
    return node;
}

EXPR far pascal PARSE_UNARY(int context)
{
    return READ_UNARY(context);
}

EXPR far pascal ADDRESS_OF(EXPR node)
{
    TYPE type, target;

    if (node->op == EOP_ADDR) {
        if (!(node->flags & EF_IMPLICIT))
            return REPORT_EXPR_ERROR(MSG_LVALUE_REQUIRED);
        type = node->type;
        target = node->left.expr->type;
        if (target->kind == TK_FUNCTION) {
            REPORT_WARNING(MSG_SUPERFLUOUS_ADDRESS);
            node->flags &= ~EF_IMPLICIT;
            return node;
        }
        node->type = NEW_POINTER_TYPE(target, node->kind, type->attributes, type->more.base, type->mode);
        return node;
    }
    if (CPLUSPLUS && node->op == EOP_MEMBER_PTR) {
        REPORT_WARNING(MSG_SUPERFLUOUS_ADDRESS);
        return node;
    }
    if (node->op == EOP_BITFIELD)
        return REPORT_EXPR_ERROR(MSG_BITFIELD_ADDRESS);
    if (IS_IN_REGISTER(node) || !IS_LVALUE(node))
        return REPORT_EXPR_ERROR(MSG_NOT_IN_MEMORY);
    if (node->op == EOP_DEREF) {
        EXPR operand;

        operand = node->left.expr;
        type = operand->type;
        type = NEW_POINTER_TYPE(node->type, operand->kind, type->attributes & ~TA_REFERENCE, type->more.base, type->mode);
        operand->type = type;
        operand->kind = type->kind;
        if (operand->op == EOP_ADDR && operand->left.expr->op == EOP_CALL)
            return REPORT_EXPR_ERROR(MSG_NOT_IN_MEMORY);        /* a struct that a function returns */
        return operand;
    }
    if (node->op == EOP_QUESTION) {
        EXPR operand, first;

        operand = node->right.expr;
        first = operand->left.expr = ADDRESS_OF(operand->left.expr);
        operand->right.expr = ADDRESS_OF(operand->right.expr);
        node->kind = operand->kind = first->kind;
        node->type = operand->type = first->type;
        return node;
    }
    if (node->op == EOP_SYMBOL || node->op == EOP_PARAM || node->op == EOP_AUTO) {
        SYMBOL symbol = node->left.symbol;

        symbol->flags |= SYMF_ADDRESSED;
    }
    return MAKE_ADDRESS_NODE(node->type, node, 0);
}

EXPR far pascal ADDRESS_OF_VALUE(EXPR node)
{
    TYPE type;

    if (IS_LVALUE(node))
        return ADDRESS_OF(node);
    type = node->type;
    if (node->op == EOP_COMMA) {
        type = MAKE_POINTER_TYPE(type, 0, 0, 0);
        node->right.expr = MAKE_NODE(EOP_ADDR, type, node->right.expr, 0);
        node->kind = node->right.expr->kind;
        node->type = node->right.expr->type;
    } else {
        type = MAKE_POINTER_TYPE(type, 0, 0, 0);
        node = MAKE_NODE(EOP_ADDR, type, node, 0);
    }
    return node;
}

EXPR far pascal PARSE_EXPRESSION(int mode)
{
    if (CPLUSPLUS) {
        EXPR node = READ_EXPRESSION(0, mode, 0, 2);

        if (node == 0)
            return MAKE_ERROR_NODE();
        return node;
    }
    return READ_EXPRESSION(0, mode, 0, 2);
}

/* gives the value of a constant expression, 1 after a mistake in it. The result of the function is 0 when it has to stop. */
int far pascal PARSE_CONSTANT_EXPR(byte mode, long _ss *result)
{
    int scratch_used;
    EXPR node;

    scratch_used = SCRATCH_COUNT;
    switch (mode) {
    case CONST_ARRAY_SIZE:
        node = READ_EXPRESSION(0, EXPR_ANY, 0, 2);
        break;
    case CONST_BITFIELD:
        node = READ_EXPRESSION(0, EXPR_NO_COMMA, 0, 2);
        break;
    case CONST_ENUM:
        node = READ_EXPRESSION(0, EXPR_NO_COMMA, 0, 2);
        break;
    case CONST_DIRECTIVE:
        IN_DIRECTIVE = 1;
        NEXT();
        node = READ_EXPRESSION(0, EXPR_DIRECTIVE, 0, 2);
        IN_DIRECTIVE = 0;
        if (TOKEN.kind != TOK_END_OF_LINE) {
            REPORT_ERROR(MSG_EXPRESSION_SYNTAX);
            *result = 0;
            return 0;
        }
        break;
    case CONST_CASE:
        node = READ_EXPRESSION(0, EXPR_TO_COLON, 0, 2);
        break;
    }
    if (node == 0)
        goto wrong;
    node = SIMPLIFY_EXPRESSION(node);
    CONSTANT_KIND = node->kind;
    if (node == 0 || node->kind == TK_UNDEFINED) {
    wrong:
        *result = 1;
    } else if (node->op == EOP_CONST)
        *result = node->left.number;
    else {
        REPORT_ERROR(MSG_CONSTANT_REQUIRED);
        *result = 1;
    }
    if (scratch_used == 0 && SCRATCH_COUNT)
        RESET_SCRATCH();
    else
        (void) 0;                       /* match: a jump over this is left */
    return 1;
}

static int near pascal HAS_WRONG_KIND(int kind, byte allowed)
{
    if (kind < FIRST_CHECKED || kind == TK_ENUM)
        return 0;
    if ((allowed & OPERAND_CLASSES[kind - FIRST_CHECKED]) == 0) {
        REPORT_ERROR(OPERAND_MESSAGES[kind - FIRST_CHECKED]);
        return 1;
    }
    return 0;
}

EXPR far pascal PROMOTE(EXPR node)
{
    TYPE base;
    int kind = node->kind;

    if (PROMOTED_KINDS[kind])
        node = CONVERT_EXPR_TO_TYPE(node, BASIC_TYPES[PROMOTED_KINDS[kind]]);
    else if (kind == TK_ENUM) {
        node->type = base = AS_ENUM(node->type)->base;
        node->kind = base->kind;
        node = CONVERT_EXPR_TO_TYPE(node, INT_TYPE);
    }
    return node;
}

TYPE far pascal PARSE_TYPE_NAME(void)
{
    TYPE type;
    DECLARATOR declarator;

    type = PARSE_DECL_SPECIFIERS();
    if (type == 0)
        return 0;
    if (DECL_STORAGE)
        REPORT_ERROR(MSG_STORAGE_NOT_ALLOWED, (char far *) STORAGE_TEXTS[DECL_STORAGE]);
    declarator = PARSE_TYPE_NAME_DECLARATOR();
    if (declarator == 0)
        return 0;
    if (TOKEN.kind != TOK_RPAREN) {
        REPORT_AND_SKIP(MSG_PARENTHESIS_EXPECTED);
        return 0;
    }
    NEXT();
    return BIND_DECLARATOR(declarator, type);
}

/* the address of the node, as a pointer to the target: for an array that is its element. What the pointer needs follows from
   where the node is stored. */
EXPR far pascal MAKE_ADDRESS_NODE(TYPE target, EXPR node, int huge_pointer)
{
    int distance = 0;
    int op = node->op;

    if (huge_pointer)
        distance = DIST_HUGE;
    else if (op == EOP_SYMBOL) {
        SYMBOL symbol = node->left.symbol;

        if (symbol->flags & SYMF_FAR)
            distance = DIST_FAR;
        else if (symbol->type->kind == TK_FUNCTION && (symbol->type->attributes & FF_NEAR))
            distance = DIST_NEAR;
    } else if (op == EOP_PARAM || op == EOP_AUTO || op == EOP_ELLIPSIS) {
        if (MODEL_FAR_DATA == 0) {
            if (DS_IS_NOT_SS)
                distance = DIST_SS;
            else if (SS_EQUALS_DS)
                distance = DIST_DS;
        }
    }
    target = MAKE_POINTER_TYPE(target, (byte) node->flags & QUALIFIERS, 0, distance);
    return MAKE_NODE(EOP_ADDR, target, node, 0);
}

int far pascal IS_LVALUE(EXPR node)
{
    switch (node->op) {
    case EOP_QUESTION:
        if (node->kind != TK_STRUCT)
            return 0;
        node = node->right.expr;
        return IS_LVALUE(node->left.expr) && IS_LVALUE(node->right.expr);
    case EOP_SYMBOL:
    case EOP_REGISTER:
    case EOP_PARAM:
    case EOP_AUTO:
    case EOP_ELLIPSIS:
    case EOP_ARROW_STAR:
    case EOP_DEREF:
    case EOP_BITFIELD:
        if (node->kind != TK_ARRAY)
            return 1;
    }
    return 0;
}

/* makes the node of an operator, after the checks and conversions that it needs; right is 0 for one with one operand */
static EXPR near pascal CHECK_OPERATOR(int op, EXPR left, EXPR right)
{
    EXPR node;
    TYPE type, pointer;
    int rules;

    if (left->kind == TK_UNDEFINED)
        return left;
    if (right && right->kind == TK_UNDEFINED)
        return right;
    rules = OPERAND_RULES[op - EOP_ADD];
    if (right == 0)
        right = left;
    if (IS_POINTER(left) || IS_POINTER(right))
        rules &= ~OPND_REAL;
    if (HAS_WRONG_KIND(left->kind, rules) || HAS_WRONG_KIND(right->kind, rules))
        return MAKE_ERROR_NODE();
    if (rules & RULE_LVALUE) {
        if (!IS_LVALUE(left))
            return REPORT_EXPR_ERROR(MSG_LVALUE_REQUIRED);
        if (left->flags & TA_CONST) {
            if (CPLUSPLUS && left->op == EOP_AUTO && left->left.symbol->name == KEYWORDS[TOK_THIS])
                return REPORT_EXPR_ERROR(MSG_ASSIGNMENT_TO_THIS);
            return REPORT_EXPR_ERROR(MSG_CONST_MODIFIED);
        }
        if (left->kind == TK_STRUCT && HAS_MEMBER_WITH(left->type, TA_CONST))
            return REPORT_EXPR_ERROR(MSG_CONST_MODIFIED);
    }
    switch (op) {
    case EOP_DEREF: {
        int kind;

        if (!IS_POINTER(left))
            return REPORT_EXPR_ERROR(MSG_INVALID_INDIRECTION);
        pointer = left->type;
        if (pointer->more.base) {
            left = APPLY_BASED_POINTER(left);
            if (left->op == EOP_ERROR)
                return left;
            pointer = left->type;
        }
        type = pointer->target;
        kind = type->kind;
        if (kind == TK_VOID)
            return REPORT_EXPR_ERROR(MSG_TYPE_NOT_ALLOWED);
        if (kind == TK_ARRAY) {
            left = MAKE_NODE(EOP_DEREF, type, left, 0);
            left->flags = pointer->attributes;
            type = NEW_POINTER_TYPE(type->target, pointer->kind, pointer->attributes, pointer->more.base, pointer->mode);
            left = MAKE_NODE(EOP_ADDR, type, left, 0);
            left->flags |= EF_IMPLICIT;
            return left;
        }
        if (kind == TK_FUNCTION) {
            left = MAKE_NODE(EOP_DEREF, type, left, 0);
            left->flags = pointer->attributes;
            left = MAKE_NODE(EOP_ADDR, pointer, left, 0);
            left->flags |= EF_IMPLICIT;
            return left;
        }
        if (left->op == EOP_ADDR && IS_MEMORY_REFERENCE(left->left.expr)) {
            left = left->left.expr;             /* *&x is x */
            left->type = type;
            left->kind = type->kind;
            left->flags &= ~QUALIFIERS;
            left->flags |= pointer->attributes;
            return left;
        }
        node = MAKE_NODE(op, type, left, 0);
        node->flags = pointer->attributes;
        return node;
    }
    case EOP_ADDR:
        return ADDRESS_OF(left);
    case EOP_NOT:
        left = PROMOTE(left);
        if (left->kind == TK_MEMBER_PTR)
            left = MAKE_CONDITION(left);
        return MAKE_NODE(op, INT_TYPE, left, 0);
    case EOP_PLUS:
        return PROMOTE(left);
    case EOP_NEG:
    case EOP_COMPL:
        left = PROMOTE(left);
        return MAKE_NODE(op, left->type, left, 0);
    case EOP_ADD:
        if (IS_POINTER(left)) {
            TYPE target, other_target;

            type = left->type;
            target = type->target;
            if (left->kind == TK_SEG_PTR) {
                if (right->kind == TK_SEG_PTR || right->kind == TK_FAR_PTR)
                    return REPORT_EXPR_ERROR(MSG_POINTER_ADDITION);
                if (right->kind != TK_NEAR_PTR)
                    right = SCALE_INDEX(right, left);
                else {
                    other_target = right->type->target;
                    if (target->kind != TK_VOID && other_target->kind != TK_VOID
                        && !TYPES_COMPATIBLE(target, other_target, COMPARE_EXACTLY))
                        return REPORT_EXPR_ERROR(MSG_POINTER_MISUSED);
                }
                if (target->kind == TK_VOID)
                    target = other_target;      /* bug: not set when a number is added */
                return MAKE_NODE(EOP_FAR_ADDR, NEW_POINTER_TYPE(target, TK_FAR_PTR, 0, 0, 0), left, right);
            }
            if (right->kind == TK_SEG_PTR) {
                if (left->kind != TK_NEAR_PTR)
                    return REPORT_EXPR_ERROR(MSG_POINTER_ADDITION);
                other_target = right->type->target;
                if (target->kind != TK_VOID && other_target->kind != TK_VOID
                    && !TYPES_COMPATIBLE(target, other_target, COMPARE_EXACTLY))
                    return REPORT_EXPR_ERROR(MSG_POINTER_MISUSED);
                if (target->kind == TK_VOID)
                    target = other_target;
                return MAKE_NODE(EOP_FAR_ADDR, NEW_POINTER_TYPE(target, TK_FAR_PTR, 0, 0, 0), right, left);
            }
            if (IS_POINTER(right))
                return REPORT_EXPR_ERROR(MSG_POINTER_ADDITION);
            return MAKE_NODE(EOP_ADD, type, left, SCALE_INDEX(right, left));
        }
        if (IS_POINTER(right)) {
            if (right->kind == TK_SEG_PTR) {
                TYPE target = right->type->target;

                return MAKE_NODE(EOP_FAR_ADDR, NEW_POINTER_TYPE(target, TK_FAR_PTR, 0, 0, 0), right, SCALE_INDEX(left, right));
            }
            return MAKE_NODE(EOP_ADD, right->type, right, SCALE_INDEX(left, right));
        }
        break;
    case EOP_ADD_ASSIGN:
        if (IS_POINTER(left)) {
            if (IS_POINTER(right))
                return REPORT_EXPR_ERROR(MSG_POINTER_ADDITION);
            return MAKE_NODE(op, left->type, left, SCALE_INDEX(right, left));
        }
        if (IS_POINTER(right))
            return REPORT_EXPR_ERROR(MSG_POINTER_MISUSED);
        break;
    case EOP_SUB:
    case EOP_SUB_ASSIGN:
        if (IS_POINTER(left)) {
            if (IS_POINTER(right)) {
                EXPR size;

                if (op == EOP_SUB_ASSIGN)
                    return REPORT_EXPR_ERROR(MSG_POINTER_SUBTRACTION);
                right = CONVERT_FOR_ASSIGNMENT(right, left->type, 0);
                size = MAKE_TARGET_SIZE(left);
                type = INT_TYPE;
                if (right->kind == TK_FAR_PTR || right->kind == TK_HUGE_PTR) {
                    type = BASIC_TYPES[TK_LONG];
                    if (right->kind == TK_FAR_PTR) {    /* only the offsets count */
                        left = CONVERT_EXPR_TO_TYPE(left, UINT_TYPE);
                        right = CONVERT_EXPR_TO_TYPE(right, UINT_TYPE);
                    }
                }
                size = CONVERT_EXPR_TO_TYPE(size, type);
                node = MAKE_NODE(EOP_PTR_DIFF, type, left, right);
                return MAKE_NODE(EOP_DIV, node->type, node, size);
            }
            return MAKE_NODE(op, left->type, left, SCALE_INDEX(right, left));
        }
        if (IS_POINTER(right))
            return REPORT_EXPR_ERROR(MSG_POINTER_SUBTRACTION);
        break;
    case EOP_QUESTION:                          /* right is the node of the : */
        return MAKE_NODE(EOP_QUESTION, right->type, left, right);
    case EOP_EQ:
    case EOP_NE:
    case EOP_GT:
    case EOP_LT:
    case EOP_GE:
    case EOP_LE:
        if (!IS_POINTER(left) && !IS_POINTER(right)) {
            left = SIMPLIFY_EXPRESSION(left);
            right = SIMPLIFY_EXPRESSION(right);
            if (right->op == EOP_CONST) {
                if (left->op != EOP_CONST)
                    CHECK_RANGE(op, right, left->kind);
            } else if (left->op == EOP_CONST)
                CHECK_RANGE(SWAP_COMPARISON(op), left, right->kind);
        } else if (IS_POINTER(left) && IS_POINTER(right)) {
            if (right->kind == TK_FAR_PTR && left->kind != TK_FAR_PTR)
                left = CONVERT_COMPARED_POINTER(left, &right, 1);
            else
                right = CONVERT_COMPARED_POINTER(right, &left, 1);
        }
        break;
    case EOP_ANDAND:
    case EOP_OROR:
        if (CPLUSPLUS) {
            right = right;              /* match: the original stores it, too */
            right = MAKE_CONDITION(right);
        }
        right = MAKE_CONDITION(right);
        left = MAKE_CONDITION(left);
        return MAKE_NODE(op, INT_TYPE, left, right);
    case EOP_COLON: {
        int left_kind, right_kind;
        TYPE left_type, right_type;
        int qualifiers;

        if (left->type == right->type)
            break;
        left_kind = left->kind;
        right_kind = right->kind;
        if (KIND_FLAGS[left_kind] & KF_POINTER) {
            if (KIND_FLAGS[right_kind] & KF_POINTER) {
                left_type = left->type;
                right_type = right->type;
                if (right->kind == TK_FAR_PTR && left->kind != TK_FAR_PTR) {
                    left = CONVERT_COMPARED_POINTER(left, &right, 0);
                    type = right->type;
                } else {
                    right = CONVERT_COMPARED_POINTER(right, &left, 0);
                    type = left->type;
                }
                qualifiers = (left_type->attributes | right_type->attributes) & QUALIFIERS;
                if ((type->attributes & QUALIFIERS) != qualifiers)
                    type = NEW_POINTER_TYPE(type->target, type->kind, type->attributes | qualifiers, type->more.base, type->mode);
                return MAKE_NODE(op, type, left, right);
            }
            right = CONVERT_FOR_ASSIGNMENT(right, left->type, 0);
            break;
        }
        if (KIND_FLAGS[right_kind] & KF_POINTER) {
            left = CONVERT_FOR_ASSIGNMENT(left, right->type, 0);
            break;
        }
        if (KIND_FLAGS[left_kind] & (KF_INTEGER | KF_REAL)) {
            if (KIND_FLAGS[right_kind] & (KF_INTEGER | KF_REAL))
                break;
            right = CONVERT_FOR_ASSIGNMENT(right, left->type, 0);
            break;
        }
        if (KIND_FLAGS[right_kind] & (KF_INTEGER | KF_REAL)) {
            left = CONVERT_FOR_ASSIGNMENT(left, right->type, 0);
            break;
        }
        if ((left_kind == TK_STRUCT || left_kind == TK_VOID || left_kind == TK_MEMBER_PTR
             || right_kind == TK_STRUCT || right_kind == TK_VOID || right_kind == TK_MEMBER_PTR)
            && TYPES_COMPATIBLE(left->type, right->type, COMPARE_EXACTLY))
            break;
        return REPORT_EXPR_ERROR(MSG_DIFFERENT_TYPES);
    }
    case EOP_COMMA:
        return MAKE_NODE(op, right->type, left, right);
    }
    if (rules & RULE_PROMOTE) {
        right = PROMOTE(right);
        left = PROMOTE(left);
    }
    {
        int conversion = rules & RULE_RIGHT;

        if (conversion == RULE_COUNT)
            right = CONVERT_EXPR_TO_TYPE(right, BYTE_TYPE);
        else {
            if (conversion == RULE_TO_LEFT)
                right = CONVERT_FOR_ASSIGNMENT(right, left->type, 0);
            else if (conversion == RULE_TO_BYTE)
                right = CONVERT_FOR_ASSIGNMENT(right, BYTE_TYPE, 0);
            else if (IS_POINTER(left) && right->op == EOP_CONST && right->left.number == 0)
                right = CONVERT_EXPR_TO_TYPE(right, left->type);
            else if (IS_POINTER(right) && left->op == EOP_CONST && left->left.number == 0)
                left = CONVERT_EXPR_TO_TYPE(left, right->type);
            else if (KIND_SIZES[right->kind].code < KIND_SIZES[left->kind].code)
                right = CONVERT_FOR_ASSIGNMENT(right, left->type, 0);
            if (!(rules & RULE_KEEP_LEFT) && KIND_SIZES[left->kind].code < KIND_SIZES[right->kind].code)
                left = CONVERT_FOR_ASSIGNMENT(left, right->type, 0);
        }
    }
    type = rules & RULE_INT ? INT_TYPE : left->type;
    return MAKE_NODE(op, type, left, right);
}

EXPR far pascal MAKE_CHECKED_NODE(int op, EXPR left, EXPR right)
{
    return CHECK_OPERATOR(op, left, right);
}

/* a name that is no macro */
static EXPR near pascal READ_UNKNOWN_NAME(void)
{
    NEXT();
    return MAKE_INT_CONSTANT(INT_TYPE, 0);
}

int far pascal IS_MEMORY_REFERENCE(EXPR value)
{
    int op = value->op;

    return op == EOP_REGISTER || op == EOP_AUTO || op == EOP_PARAM || op == EOP_SYMBOL || op == EOP_DEREF;
}

static int near pascal IS_IN_REGISTER(EXPR node)
{
    int op = node->op;

    if (op == EOP_PARAM) {
        if (node->left.symbol->flags & SYMF_REGISTER) {
            if (CPLUSPLUS) {
                node->left.symbol->flags &= ~SYMF_REGISTER;
                return 0;
            }
            return 1;
        }
        return 0;
    }
    if (op == EOP_REGISTER)
        return 1;
    return 0;
}

/* the size of what a pointer points to, as a constant */
static EXPR near pascal MAKE_TARGET_SIZE(EXPR pointer)
{
    long size;
    TYPE type;

    type = pointer->type;
    if (KIND_FLAGS[pointer->kind] & KF_POINTER)
        type = type->target;
    size = TYPE_SIZE(type);
    if (size == 0) {
        REPORT_ERROR(MSG_SIZE_UNKNOWN);
        size = 1;
    }
    return MAKE_INT_CONSTANT(DIFFERENCE_TYPE(pointer), size);
}

static EXPR near pascal SCALE_INDEX(EXPR index, EXPR pointer)
{
    TYPE type = BASIC_TYPES[pointer->kind == TK_HUGE_PTR ? TK_LONG : TK_INT];

    index = CONVERT_FOR_ASSIGNMENT(index, type, 0);
    if (index->op == EOP_ERROR)
        return index;
    pointer = MAKE_TARGET_SIZE(pointer);
    if (pointer->left.number > 1)
        index = MAKE_NODE(EOP_MUL, type, index, pointer);
    return index;
}

/* what an if, a loop, ! or ?: tests: a comparison as it is, anything else compared with 0 */
EXPR far pascal MAKE_CONDITION(EXPR node)
{
    int op = node->op;

    if (op == EOP_ASSIGN)
        REPORT_WARNING(MSG_POSSIBLY_ASSIGNMENT);
    if (op >= EOP_EQ && op <= EOP_LE || op == EOP_ANDAND || op == EOP_OROR || op == EOP_NOT)
        return node;
    return CHECK_OPERATOR(EOP_NE, node, MAKE_INT_CONSTANT(INT_TYPE, 0));
}

/* warns of a comparison with a constant that a value of this kind cannot reach. Gives the result of a comparison that is always
   true or false, otherwise -1. */
#define TEXT_TRUE       0
#define TEXT_FALSE      1
#define RESULT_OPEN     (-1)
static int near pascal CHECK_RANGE(int op, EXPR constant, int kind)
{
    long number;
    long minimum;
    long maximum;

    if (kind == TK_LONG || kind > TK_ULONG)
        return RESULT_OPEN;
    /* match: this is KIND_RANGE(kind).maximum, whose address the original adds up at run time */
    maximum = *(long near *) ((char near *) (kind * sizeof(KIND_LIMITS[0])) + ((unsigned) &KIND_LIMITS[-TK_CHAR].maximum));
    number = constant->left.number;
    if (KIND_FLAGS[kind] & KF_UNSIGNED) {
        if (number == 0) {
            if (op == EOP_GE) {
                REPORT_WARNING(MSG_CONDITION_IS_ALWAYS, GET_TEXT(TEXT_TRUE));
                return 1;
            }
            if (op == EOP_LT) {
                REPORT_WARNING(MSG_CONDITION_IS_ALWAYS, GET_TEXT(TEXT_FALSE));
                return 0;
            }
        } else {
            if (kind == TK_ULONG)
                return RESULT_OPEN;
            if (number == maximum) {
                if (op == EOP_LE) {
                    REPORT_WARNING(MSG_CONDITION_IS_ALWAYS, GET_TEXT(TEXT_TRUE));
                    return 1;
                }
                if (op == EOP_GT) {
                    REPORT_WARNING(MSG_CONDITION_IS_ALWAYS, GET_TEXT(TEXT_FALSE));
                    return 0;
                }
            }
            if ((unsigned long) number > (unsigned long) maximum) {
                REPORT_WARNING(MSG_COMPARED_OUT_OF_RANGE);
                return RESULT_OPEN;
            }
        }
    } else {
        minimum = KIND_RANGE(kind).minimum;
        if (number < minimum) {
            REPORT_WARNING(MSG_COMPARED_OUT_OF_RANGE);
            return RESULT_OPEN;
        }
        if (number > maximum) {
            REPORT_WARNING(MSG_COMPARED_OUT_OF_RANGE);
            return RESULT_OPEN;
        }
        if (number == minimum) {
            if (op == EOP_GE) {
                REPORT_WARNING(MSG_COMPARED_OUT_OF_RANGE);
                return RESULT_OPEN;
            }
            if (op == EOP_LT) {
                REPORT_WARNING(MSG_COMPARED_OUT_OF_RANGE);
                return RESULT_OPEN;
            }
        } else if (number == maximum) {
            if (op == EOP_LE) {
                REPORT_WARNING(MSG_COMPARED_OUT_OF_RANGE);
                return RESULT_OPEN;
            }
            if (op == EOP_GT) {
                REPORT_WARNING(MSG_COMPARED_OUT_OF_RANGE);
                return RESULT_OPEN;
            }
        }
    }
    constant->kind = kind;
    constant->left.number = TRUNCATE_CONSTANT(number, kind);
    return RESULT_OPEN;
}

/* gives the pointer the type of the other one. Different types are a warning in a comparison, and a mistake in ?:, where the
   other one becomes an error node, too. */
static EXPR near pascal CONVERT_COMPARED_POINTER(EXPR value, EXPR _ss *other, int comparison)
{
    TYPE type, other_type, target, other_target;

    other_type = (*other)->type;
    if (!POINTERS_COMPATIBLE(value, other_type, COMPARE_LOOSELY)) {
        type = value->type;
        target = type->target;
        other_target = other_type->target;
        if (target->kind <= TK_UCHAR && other_target->kind <= TK_UCHAR && POINTER_KINDS_COMPATIBLE(type, other_type))
            REPORT_WARNING(MSG_CHAR_SIGNS_MIXED);
        else if (comparison)
            REPORT_WARNING(MSG_NONPORTABLE_COMPARISON);
        else
            return *other = REPORT_EXPR_ERROR(MSG_DIFFERENT_TYPES);
    }
    return CONVERT_EXPR_TO_TYPE(value, other_type);
}

EXPR far pascal DECAY_TO_POINTER(EXPR node)
{
    if (node->kind == TK_ARRAY) {
        TYPE type;

        node->left.symbol->flags |= SYMF_ADDRESSED;     /* bug: the array need not be a symbol */
        type = node->type;
        node = MAKE_ADDRESS_NODE(type->target, node, type->attributes & TA_HUGE_ARRAY);
        node->flags |= EF_IMPLICIT;
    }
    if (node->kind == TK_FUNCTION) {
        node = MAKE_ADDRESS_NODE(node->type, node, 0);
        node->flags |= EF_IMPLICIT;
    }
    return node;
}

/* adds the base of a pointer that is declared with _based. The base is a text, which is read as an expression now. */
EXPR far pascal APPLY_BASED_POINTER(EXPR node)
{
    EXPR base;
    struct Token token;

    token = TOKEN;
    READ_TEXT(node->type->more.base);
    NEXT();
    base = PARSE_EXPRESSION(EXPR_ANY);
    if (base == 0)
        return node;
    if (TOKEN.kind != TOK_SEMICOLON) {
        REPORT_AND_SKIP(MSG_EXPRESSION_SYNTAX);
        return node;
    }
    POP_INPUT(1);
    TOKEN = token;
    return CHECK_OPERATOR(EOP_ADD, base, node);
}
