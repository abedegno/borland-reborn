/* segment: 5 at 0000 */
/* in BCC: 27 at 0000 */
/* in the IDE: 154 at 0000 */
/* opts: -b- */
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
#include "DEBUGEXP.H"
#ifdef BCC
#include "OPTIONS.H"
#include "COMPILER.H"
#include "CPPEXPR.H"

enum Bases { LAST_BASES = BASES_VIRTUAL };      /* BASES_...; with -b- it is a byte */
#endif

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
#ifdef BCC
struct Destruction far *TEMPORARIES_BEFORE;       /* the objects that were made before the right operand, for && and || */
#endif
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
#define RULE_OVERLOADED 0x2000          /* an overloaded function may stand there; CPP does not ask for it */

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
    RULE_OVERLOADED | RULE_LVALUE | RULE_TO_LEFT | OPND_ANY & ~OPND_VOID,     /* = */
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
    RULE_OVERLOADED | OPND_ANY & ~OPND_VOID,                          /* & with one operand */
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
#ifdef BCC
static EXPR near pascal READ_NAME(void);
EXPR far pascal REMOVE_COPY(EXPR value);
static EXPR near pascal BUILD_C_MEMBER_ACCESS(EXPR pointer, NAME name);
static EXPR near pascal BUILD_SUBSCRIPT(EXPR left, EXPR right);
#endif

/* reads an expression, up to an operator that binds less tightly than the level; previous is the operator before it, 0 for none */
static EXPR near pascal READ_EXPRESSION(unsigned level, byte mode, int previous, int context)
{
    EXPR left;
#ifdef BCC
    EXPR list;                          /* of the arguments, where the next one goes */
#endif
    int associativity;
    EXPR right;
    int line;
#ifdef IDE
    int column;
#endif
#ifdef BCC
    struct Destruction far *before;
#endif
    int op;
#ifdef BCC
    struct Destruction far *before_choice;
#endif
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
#ifdef IDE
        SET_MESSAGE_COLUMN();
        column = MESSAGE_COLUMN;
#endif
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
#ifdef BCC
            before_choice = *TEMPORARIES;
#endif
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
#ifdef IDE
            MESSAGE_COLUMN = column;
#endif
            right = CHECK_OPERATOR(EOP_COLON, right, other);
            left = CHECK_OPERATOR(EOP_QUESTION, left, right);
#ifdef BCC
            if (*TEMPORARIES != before_choice) {
                REPORT_ERROR(MSG_DESTRUCTOR_IN_CONDITION, (char far *) SPELL_STRUCT((*TEMPORARIES)->type));
                left = MAKE_ERROR_NODE();
            }
#endif
        } else {
            NEXT();
#ifdef BCC
            before = *TEMPORARIES;
#endif
            right = READ_EXPRESSION(next_level, mode, op, context);
            if (right == 0)
                return 0;
#ifdef BCC
            TEMPORARIES_BEFORE = before;
#endif
            MESSAGE_LINE = line;
#ifdef IDE
            MESSAGE_COLUMN = column;
#endif
#ifdef BCC
            if (op == EOP_COMMA) {
                if (mode == EXPR_ARGUMENTS) {
                    if (right->op == EOP_MEMBER_NAME)
                        right = RESOLVE_MEMBER_NAME(right);
                    if (left->op == EOP_LIST)
                        list = list->right.expr = MAKE_NODE(EOP_LIST, INT_TYPE, list->right.expr, right);
                    else {
                        if (left->op == EOP_MEMBER_NAME)
                            left = RESOLVE_MEMBER_NAME(left);
                        list = left = MAKE_NODE(EOP_LIST, INT_TYPE, left, right);
                    }
                } else
                    left = CPLUSPLUS ? CHECK_OPERATOR(op, left, right) : MAKE_NODE(EOP_COMMA, right->type, left, right);
            } else
#endif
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
    unsigned length;
    TYPE type;

    MESSAGE_LINE = TOKEN.line;
    SET_MESSAGE_COLUMN();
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
#ifdef BCC
    case TOK_STAR:
        if (_SP < STACK_LIMIT)
            REPORT_FATAL(MSG_OUT_OF_MEMORY);
        NEXT();
        node = READ_UNARY(context);
        if (node == 0)
            return 0;
        node = CHECK_OPERATOR(EOP_DEREF, node, 0);
        break;
    case TOK_AMPERSAND:
        NEXT();
        node = READ_UNARY(context);
        if (node == 0)
            return 0;
        if (CPLUSPLUS) {
            if (node->op == EOP_MEMBER_NAME) {
                node = MEMBER_ADDRESS(node);
                if (node->op == EOP_MEMBER_PTR_CONST)
                    break;
            } else if (node->op == EOP_OVERLOADED_MEMBER && HAS_ADDRESS_SIGN(node) == 0) {
                HAS_ADDRESS_SIGN(node) = 1;
                break;
            }
        }
        node = CHECK_OPERATOR(EOP_ADDR, node, 0);
        break;
#endif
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
#ifdef BCC
    case TOK_INC:
        NEXT();
        node = READ_UNARY(context);
        if (node == 0)
            return 0;
        if (CPLUSPLUS) {
            if (node->op == EOP_MEMBER_NAME) {
                node = RESOLVE_MEMBER_NAME(node);
                if (node->kind == TK_UNDEFINED)
                    return node;
            }
            if (IS_REFERENCE(node->type))
                node = FOLLOW_REFERENCE(node);
            if (node->kind == TK_STRUCT) {
                node = TRY_UNARY_OPERATOR(EOP_POSTINC, node);
                if (node == 0)
                    node = REPORT_EXPR_ERROR(MSG_STRUCT_MISUSED);
                break;
            }
        }
        operand = MAKE_INT_CONSTANT(INT_TYPE, 1);
        node = CHECK_OPERATOR(EOP_ADD_ASSIGN, node, operand);
        break;
    case TOK_DEC:
        NEXT();
        node = READ_UNARY(context);
        if (node == 0)
            return 0;
        if (CPLUSPLUS) {
            if (node->op == EOP_MEMBER_NAME) {
                node = RESOLVE_MEMBER_NAME(node);
                if (node->kind == TK_UNDEFINED)
                    return node;
            }
            if (IS_REFERENCE(node->type))
                node = FOLLOW_REFERENCE(node);
            if (node->kind == TK_STRUCT) {
                node = TRY_UNARY_OPERATOR(EOP_POSTDEC, node);
                if (node == 0)
                    node = REPORT_EXPR_ERROR(MSG_STRUCT_MISUSED);
                break;
            }
        }
        operand = MAKE_INT_CONSTANT(INT_TYPE, 1);
        node = CHECK_OPERATOR(EOP_SUB_ASSIGN, node, operand);
        break;
#endif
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
#ifdef BCC
            if (operand->op == EOP_MEMBER_NAME || operand->op == EOP_OVERLOADED_MEMBER)
                operand = RESOLVE_MEMBER_NAME(operand);
#endif
        } else {
            operand = READ_UNARY(context);
            if (operand == 0)
                return 0;
        }
#ifdef BCC
        if (operand->op == EOP_MEMBER_NAME || operand->op == EOP_OVERLOADED_MEMBER)
            operand = RESOLVE_MEMBER_NAME(operand);
#endif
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
#ifdef BCC
        if (TOKEN_IS_TYPE_START(NEXT()) && (CPLUSPLUS == 0 || IS_TYPE_IN_PARENTHESES())) {
#else
        if (TOKEN_IS_TYPE_START(NEXT())) {
#endif
            type = PARSE_TYPE_NAME();
            if (type == 0)
                return 0;
#ifdef IDE
            if (COMPILER_USE == USE_EXPRESSION && TOKEN.kind == TOK_IDENT && (node = FIND_DEBUG_STATIC(TOKEN.value.name, type)) != 0)
                NEXT();
            else
#endif
            node = READ_UNARY(context);
            if (node == 0 || node->op == EOP_ERROR)
                return node;
            operand = CONVERT_FOR_ASSIGNMENT(node, type, 1);
            if (operand == 0)
                REPORT_ERROR(type->kind == TK_VOID ? MSG_TYPE_NOT_ALLOWED : MSG_INCOMPATIBLE_TYPES);
            else {
                node = operand;
#ifdef BCC
                if (CPLUSPLUS && IS_REFERENCE(node->type))
                    node = FOLLOW_REFERENCE(node);
#endif
            }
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
#ifdef BCC
    case TOK_IDENT:
        if (!CPLUSPLUS) {
            node = READ_NAME();
            break;
        }                               /* and on */
    case TOK_QUALIFIED_IDENT:
    case TOK_SCOPE:
    case TOK_NEW:
    case TOK_DELETE:
    case TOK_OPERATOR:
        node = PARSE_CPP_PRIMARY();
        break;
    case TOK_THIS:
#ifdef IDE
        if (COMPILER_USE == USE_EXPRESSION)
            node = MAKE_DEBUG_NAME_NODE(KEYWORDS[TOK_THIS], 0, 0);
        else
#endif
        if (FUNCTION_STATE.this_symbol)
            node = MAKE_SYMBOL_NODE(FUNCTION_STATE.this_symbol);
        else
            node = REPORT_EXPR_ERROR(MSG_THIS_OUTSIDE_MEMBER);
        NEXT();
        break;
    case TOK_ELLIPSIS:                  /* where the arguments without a name start */
        if (LANGUAGE == LANG_ANSI || CURRENT_SCOPE == GLOBAL_SCOPE || (FUNCTION_STATE.symbol->type->attributes & FF_ELLIPSIS) == 0)
            REPORT_ERROR(MSG_EXPRESSION_SYNTAX);
        node = MAKE_OFFSET_NODE(EOP_ELLIPSIS, INT_TYPE, 0);
        node = CHECK_OPERATOR(EOP_ADDR, node, 0);
        NEXT();
        break;
    case TOK_CHAR:                      /* int(x) is a cast in C++ */
    case TOK_SHORT:
    case TOK_INT:
    case TOK_UNSIGNED:
    case TOK_SIGNED:
    case TOK_LONG:
    case TOK_FLOAT:
    case TOK_DOUBLE:
    case TOK_VOID:
        if (!CPLUSPLUS || PEEK_KIND() != TOK_LPAREN) {
            REPORT_AND_SKIP(MSG_EXPRESSION_SYNTAX);
            return 0;
        }
        type = PARSE_DECL_SPECIFIERS();
        if (type == 0)
            return 0;
        NEXT();
        node = READ_EXPRESSION(0, EXPR_ANY, 0, context);
        if (node == 0)
            return 0;
        operand = CONVERT_FOR_ASSIGNMENT(node, type, 1);
        if (operand == 0) {
            REPORT_ERROR(type->kind == TK_VOID ? MSG_TYPE_NOT_ALLOWED : MSG_INCOMPATIBLE_TYPES);
            operand = MAKE_ERROR_NODE();
        }
        if (CPLUSPLUS && IS_REFERENCE(operand->type))
            operand = FOLLOW_REFERENCE(operand);
        if (TOKEN.kind != TOK_RPAREN) {
            REPORT_AND_SKIP(MSG_PARENTHESIS_EXPECTED);
            return 0;
        }
        NEXT();
        node = operand;
        break;
#else
    case TOK_IDENT:
        node = MAKE_INT_CONSTANT(INT_TYPE, 0);
        NEXT();
        break;
#endif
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
    case TOK_STRING: {
#ifdef BCC
        int output;                     /* where the text goes, as WRITE_STRING has it */

#ifdef IDE
        if (COMPILER_USE == USE_EXPRESSION)
            REPORT_ERROR(MSG_EXPRESSION_SYNTAX);
#endif
        output = context;
        if (READING_INLINE_BODY)
            output = 0;
        else
            offset = STRING_POOL_LENGTH();
        length = 0;
        do {
            WRITE_STRING(output);
            length += TOKEN.value.length;
        } while (NEXT() == TOK_STRING);
        if (output) {
            KEEP_STRING_BYTE(0);
            if (MERGE_STRINGS)
                offset = MERGE_DUPLICATE_STRING(offset);
        }
#else
        length = 0;
        do
            length += TOKEN.value.length;
        while (NEXT() == TOK_STRING);
        offset = 0;
#endif
        type = NEW_ARRAY_TYPE(length + 1, CHAR_TYPE, 0);
        node = MAKE_STORAGE_NODE(EOP_SYMBOL, type, STRING_SYMBOL, offset, 4);
        node = MAKE_ADDRESS_NODE(type->target, node, 0);
        node->flags |= EF_IMPLICIT;
        break;
    }
#ifdef IDE
    case TOK_DOT:                       /* .module.name */
        if (COMPILER_USE == USE_EXPRESSION) {
            char far *module;

            if (NEXT() != TOK_IDENT)
                REPORT_ERROR(MSG_EXPRESSION_SYNTAX);
            module = EXPRESSION_ALLOC(STRING_LENGTH(TOKEN.value.name->text) + 1);
            STRING_COPY(module, TOKEN.value.name->text);
            if (NEXT() != TOK_DOT)
                REPORT_ERROR(MSG_EXPRESSION_SYNTAX);
            if (NEXT() != TOK_IDENT)
                REPORT_ERROR(MSG_EXPRESSION_SYNTAX);
            node = MAKE_MODULE_NAME_NODE(module, TOKEN.value.name);
            if (node) {
                NEXT();
                break;
            }
        }                               /* bug: and on */
#endif
    case TOK_NONE:
        node = SAVED_EXPRESSION;
        NEXT();
        break;
    default:
        REPORT_AND_SKIP(MSG_EXPRESSION_SYNTAX);
        return 0;
    }
#ifdef BCC
    for (;;) {                          /* what can follow it */
        TYPE qualifier;
        int kind;

        switch (TOKEN.kind) {
        case TOK_INC:
            if (CPLUSPLUS) {
                if (node->op == EOP_MEMBER_NAME) {
                    node = RESOLVE_MEMBER_NAME(node);
                    if (node->kind == TK_UNDEFINED)
                        return node;
                }
                if (IS_REFERENCE(node->type))
                    node = FOLLOW_REFERENCE(node);
                if (node->kind == TK_STRUCT) {
                    operand = node;
                    node = TRY_BINARY_OPERATOR(EOP_POSTINC, node, MAKE_INT_CONSTANT(INT_TYPE, 0));
                    if (node)
                        break;
                    node = TRY_UNARY_OPERATOR(EOP_POSTINC, operand);
                    if (node) {
                        REPORT_WARNING(MSG_PREFIX_OPERATOR_USED, (char far *) "++");
                        break;
                    } else
                        node = REPORT_EXPR_ERROR(MSG_STRUCT_MISUSED);
                    break;
                }
            }
            node = CHECK_OPERATOR(EOP_POSTINC, node, 0);
            break;
        case TOK_DEC:
            if (CPLUSPLUS) {
                if (node->op == EOP_MEMBER_NAME) {
                    node = RESOLVE_MEMBER_NAME(node);
                    if (node->kind == TK_UNDEFINED)
                        return node;
                }
                if (IS_REFERENCE(node->type))
                    node = FOLLOW_REFERENCE(node);
                if (node->kind == TK_STRUCT) {
                    operand = node;
                    node = TRY_BINARY_OPERATOR(EOP_POSTDEC, node, MAKE_INT_CONSTANT(INT_TYPE, 0));
                    if (node)
                        break;
                    node = TRY_UNARY_OPERATOR(EOP_POSTDEC, operand);
                    if (node) {
                        REPORT_WARNING(MSG_PREFIX_OPERATOR_USED, (char far *) "--");
                        break;
                    } else
                        node = REPORT_EXPR_ERROR(MSG_STRUCT_MISUSED);
                    break;
                }
            }
            node = CHECK_OPERATOR(EOP_POSTDEC, node, 0);
            break;
        case TOK_LBRACKET:
            NEXT();
            operand = READ_EXPRESSION(0, EXPR_ANY, 0, context);
            if (operand == 0)
                return 0;
            if (TOKEN.kind != TOK_RBRACKET) {
                REPORT_TEXT_AND_SKIP(MSG_MISSING_BRACKET, GET_TEXT(TEXT_SUBSCRIPT));
                return 0;
            }
            node = BUILD_SUBSCRIPT(node, operand);
            break;
        case TOK_LPAREN:
            if (NEXT() == TOK_RPAREN)
                operand = 0;
            else {
                operand = READ_EXPRESSION(0, EXPR_ARGUMENTS, 0, context);
                if (operand == 0)
                    return 0;
                if (TOKEN.kind != TOK_RPAREN) {
                    REPORT_AND_SKIP(MSG_CALL_NEEDS_PARENTHESIS);
                    return 0;
                }
            }
            MESSAGE_LINE = TOKEN.line;
            SET_MESSAGE_COLUMN();
            if (CPLUSPLUS) {
                SYMBOL symbol;

                node = BUILD_CPP_CALL(node, operand);
                if (operand == 0 && node->right.expr && node->op == EOP_CALL && node->left.expr->op == EOP_SYMBOL) {
                    symbol = node->left.expr->left.symbol;
                    if (symbol->name == NAME_DESTRUCTOR) {      /* the object, and that it is not to be deleted (probably) */
                        operand = node->right.expr;
                        node->right.expr = MAKE_NODE(EOP_LIST, BASIC_TYPES[TK_VOID], operand,
                                                     MAKE_INT_CONSTANT(BASIC_TYPES[TK_SHORT], 2));
                    }
                }
                break;
            } else
                node = MAKE_CALL(node, operand);
            break;
        case TOK_DOT:
#ifdef IDE
            if (COMPILER_USE == USE_EXPRESSION && node->op == EOP_ADDR && node->left.expr->kind == TK_FUNCTION) {
                if (NEXT() != TOK_IDENT)
                    REPORT_ERROR(MSG_EXPRESSION_SYNTAX);
                node = MAKE_FUNCTION_LOCAL_NODE(node, TOKEN.value.name);
                break;
            }
#endif
            if (CPLUSPLUS) {
                if (node->op == EOP_MEMBER_NAME || node->op == EOP_OVERLOADED_MEMBER)
                    node = RESOLVE_MEMBER_NAME(node);
                if (IS_REFERENCE(node->type))
                    node = FOLLOW_REFERENCE(node);
            }
            kind = node->kind;
            if (kind == TK_UNDEFINED) {
                NEXT();
                break;
            }
            if (kind != TK_STRUCT) {
                node = REPORT_EXPR_ERROR(MSG_DOT_NEEDS_STRUCT);
                NEXT();
                break;
            }
            node = ADDRESS_OF_VALUE(node);
            goto member;
        case TOK_ARROW:
            if (CPLUSPLUS) {
                if (node->op == EOP_MEMBER_NAME || node->op == EOP_OVERLOADED_MEMBER)
                    node = RESOLVE_MEMBER_NAME(node);
                if (node->op != EOP_ERROR && IS_REFERENCE(node->type))
                    node = FOLLOW_REFERENCE(node);
            }
            kind = node->kind;
            while (kind == TK_STRUCT && CPLUSPLUS) {
                operand = TRY_UNARY_OPERATOR(EOP_ARROW, node);
                if (operand == 0)
                    break;
                node = operand;
                kind = node->kind;
            }
            if (kind == TK_UNDEFINED) {
                NEXT();
                break;
            }
            if (!(KIND_FLAGS[kind] & KF_POINTER)) {
                node = REPORT_EXPR_ERROR(MSG_ARROW_NEEDS_POINTER);
                NEXT();
                break;
            }
            kind = node->type->target->kind;
            if (kind != TK_STRUCT) {
                node = REPORT_EXPR_ERROR(MSG_ARROW_NEEDS_POINTER);
                NEXT();
                break;
            }
        member:                         /* node is a pointer to the object now */
            NEXT();
            MESSAGE_LINE = TOKEN.line;
            SET_MESSAGE_COLUMN();
            if (CPLUSPLUS) {
                int next;

                qualifier = 0;
                next = PEEK_TOKEN();
                if (TOKEN.kind == TOK_QUALIFIED_IDENT || TOKEN.kind == TOK_IDENT && (next == TOK_SCOPE || next == TOK_LT)) {
                    PARSE_QUALIFIED_NAME(0);
                    if (TOKEN.value.qualified.kind == 0) {
                        REPORT_AND_SKIP(0);
                        return 0;
                    }
                    qualifier = TOKEN.value.qualified.owner;
                    if (TOKEN.value.qualified.kind == TOK_OPERATOR) {
                        TOKEN.kind = TOK_OPERATOR;
                        goto operator_name;
                    }
                } else if (TOKEN.kind == TOK_OPERATOR) {
                operator_name:
                    if (!READ_OPERATOR_NAME()) {
                        node = MAKE_ERROR_NODE();
                        continue;
                    }
                    node = BUILD_MEMBER_ACCESS(node, LAST_DECLARATION.name, qualifier, 0);
                    continue;
                } else if (TOKEN.kind != TOK_IDENT) {
                    REPORT_AND_SKIP(MSG_MEMBER_EXPECTED);
                    return 0;
                }
                node = BUILD_MEMBER_ACCESS(node, TOKEN.value.name, qualifier, 0);
            } else {
                if (TOKEN.kind != TOK_IDENT) {
                    REPORT_AND_SKIP(MSG_MEMBER_EXPECTED);
                    return 0;
                }
                node = BUILD_C_MEMBER_ACCESS(node, TOKEN.value.name);
            }
            break;
        default:
            return node;
        }
        NEXT();
    }
#else
    return node;
#endif
}

EXPR far pascal PARSE_UNARY(int context)
{
    return READ_UNARY(context);
}

EXPR far pascal ADDRESS_OF(EXPR node)
{
    TYPE type, target;

#ifdef BCC
    if (node->op == EOP_SYMBOL && CPLUSPLUS && node->left.symbol->storage == SC_KNOWN_CONST)
        node = MAKE_VARIABLE_OF_CONSTANT(node);
#endif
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
    if (CPLUSPLUS && node->op == EOP_OVERLOADED) {
        REPORT_WARNING(MSG_SUPERFLUOUS_ADDRESS);
        return node;
    }
    if (node->op == EOP_BITFIELD)
        return REPORT_EXPR_ERROR(MSG_BITFIELD_ADDRESS);
#ifdef BCC
    if (IS_IN_REGISTER(node) || !IS_LVALUE(node)) {
        if (CPLUSPLUS && IS_CPP_LVALUE(node))
            node = MAKE_CPP_LVALUE(node);
        else
            return REPORT_EXPR_ERROR(MSG_NOT_IN_MEMORY);
    }
#else
    if (IS_IN_REGISTER(node) || !IS_LVALUE(node))
        return REPORT_EXPR_ERROR(MSG_NOT_IN_MEMORY);
#endif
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

#ifdef BCC
        if (symbol->type->kind == TK_FUNCTION && CPLUSPLUS)
            NEED_FUNCTION(symbol);
#endif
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
#ifdef BCC
    } else if (CPLUSPLUS && IS_CPP_LVALUE(node)) {
        node = CHECK_OPERATOR(EOP_ADDR, node, 0);
#endif
    } else {
        type = MAKE_POINTER_TYPE(type, 0, 0, 0);
        node = MAKE_NODE(EOP_ADDR, type, node, 0);
    }
    return node;
}

EXPR far pascal PARSE_EXPRESSION(enum ExprMode mode)
{
    if (CPLUSPLUS) {
        EXPR node = READ_EXPRESSION(0, mode, 0, 2);

        if (node == 0)
            return MAKE_ERROR_NODE();
#ifdef BCC
        if (node->op >= EOP_OVERLOADED)
            return REPORT_OVERLOADED_USE(node);
        if (node->op == EOP_MEMBER_NAME || node->op == EOP_OVERLOADED_MEMBER)
            node = RESOLVE_MEMBER_NAME(node);
        if (node->op == EOP_BOUND_MEMBER)
            return REPORT_EXPR_ERROR(MSG_MEMBER_FUNCTION_NOT_CALLED);
#endif
        return node;
    }
    return READ_EXPRESSION(0, mode, 0, 2);
}

#ifdef BCC
EXPR far pascal PARSE_EXPRESSION_FOR(byte mode, TYPE wanted)
{
    EXPR node;

    node = READ_EXPRESSION(0, mode, 0, 2);
    if (node == 0)
        return MAKE_ERROR_NODE();
    if (node->op == EOP_MEMBER_NAME)
        node = RESOLVE_MEMBER_NAME(node);
    if (node->op >= EOP_OVERLOADED)
        node = RESOLVE_OVERLOADED(wanted, node);
    if (node->op == EOP_BOUND_MEMBER)
        node = REPORT_EXPR_ERROR(MSG_MEMBER_FUNCTION_NOT_CALLED);
    return node;
}
#endif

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

#ifdef BCC
/* a name that is called and was never declared: in C it becomes a function with the result int */
SYMBOL far pascal DECLARE_UNKNOWN_FUNCTION(NAME name)
{
    unsigned flags;

    if (TOKEN.kind != TOK_LPAREN)
        return 0;
    if (CPLUSPLUS)
        REPORT_NAME_ERROR(MSG_PROTOTYPE_NEEDED, name);
    else if (WARNING_ENABLED[WARN_PRO] == 0)            /* otherwise the call itself is reported */
        REPORT_NAME_WARNING(MSG_NO_DECLARATION, name);
    flags = 0;
    if (CALLING_CONVENTION == CALL_PASCAL)
        flags = SYMF_PASCAL;
    else if (CALLING_CONVENTION == CALL_FASTCALL)
        flags = SYMF_FASTCALL;
    if (MODEL_FAR_CODE)
        flags |= SYMF_FAR;
    return DECLARE_SYMBOL(name, CURRENT_SCOPE, 0, SC_EXTERN, IMPLICIT_FUNCTION_TYPE, MODEL_FAR_CODE ? -1 : CODE_SEGMENT, flags);
}
#endif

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
#ifdef BCC
    else if (KIND_FLAGS[kind] & KF_POINTER && node->type->attributes & TA_REFERENCE)
        node = FOLLOW_REFERENCE(node);
#endif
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
    int kind;
    int rules;
    int conversion;

    if (left->kind == TK_UNDEFINED)
        return left;
    if (right && right->kind == TK_UNDEFINED)
        return right;
    rules = OPERAND_RULES[op - EOP_ADD];
#ifdef BCC
    if (CPLUSPLUS) {
        if (right && right->op == EOP_MEMBER_NAME) {
            right = RESOLVE_MEMBER_NAME(right);
            if (right->kind == TK_UNDEFINED)
                return right;
        }
        if (left) {
            if (left->op == EOP_MEMBER_NAME) {
                left = RESOLVE_MEMBER_NAME(left);
                if (left->kind == TK_UNDEFINED)
                    return left;
            }
            if (left->op == EOP_BOUND_MEMBER)
                return REPORT_EXPR_ERROR(op == EOP_ADDR ? MSG_MEMBER_ADDRESS_NEEDS_SCOPE : MSG_MEMBER_FUNCTION_NOT_CALLED);
            if (left->op >= EOP_OVERLOADED && (!(rules & RULE_OVERLOADED) || op < EOP_PLUS || op > EOP_ADDR))
                return REPORT_OVERLOADED_USE(left);
            if (IS_REFERENCE(left->type))
                left = FOLLOW_REFERENCE(left);
            if (left->kind == TK_STRUCT) {
                if (op >= EOP_PLUS && op <= EOP_ADDR)
                    node = TRY_UNARY_OPERATOR(op, left);
                else
                    node = TRY_BINARY_OPERATOR(op, left, right);
                if (node)
                    return node;
                if (op == EOP_DEREF) {
                    SYMBOL conversion;

                    conversion = FIND_USER_CONVERSION(0, KF_POINTER, left->type, left->flags, 0, 1);
                    if (CONVERSION_FAILED)
                        return MAKE_ERROR_NODE();
                    if (conversion)
                        left = CALL_CONVERSION(left, conversion);
                }
            } else if (right && right->kind == TK_STRUCT) {
                node = TRY_BINARY_OPERATOR(op, left, right);
                if (node)
                    return node;
            }
        }
        if (right) {
            if (right->op == EOP_BOUND_MEMBER)
                return REPORT_EXPR_ERROR(MSG_MEMBER_FUNCTION_NOT_CALLED);
            if (IS_REFERENCE(right->type))
                right = FOLLOW_REFERENCE(right);
            if (right->op >= EOP_OVERLOADED) {
                if (!(rules & RULE_OVERLOADED))
                    return REPORT_OVERLOADED_USE(right);
                right = RESOLVE_OVERLOADED(left->type, right);
                if (right->kind == TK_UNDEFINED)
                    return right;
            }
        }
    }
#endif
    if (right == 0)
        right = left;
    if (IS_POINTER(left) || IS_POINTER(right))
        rules &= ~OPND_REAL;
    if (HAS_WRONG_KIND(left->kind, rules) || HAS_WRONG_KIND(right->kind, rules))
        return MAKE_ERROR_NODE();
    if (rules & RULE_LVALUE) {
#ifdef BCC
        if (!IS_LVALUE(left)) {
            if (CPLUSPLUS) {
                if (IS_CPP_LVALUE(left))
                    left = MAKE_CPP_LVALUE(left);
                else
                    return REPORT_EXPR_ERROR(MSG_LVALUE_REQUIRED);
            } else
                return REPORT_EXPR_ERROR(MSG_LVALUE_REQUIRED);
        }
#else
        if (!IS_LVALUE(left))
            return REPORT_EXPR_ERROR(MSG_LVALUE_REQUIRED);
#endif
        if (left->flags & TA_CONST) {
            if (CPLUSPLUS && left->op == EOP_AUTO && left->left.symbol->name == KEYWORDS[TOK_THIS])
                return REPORT_EXPR_ERROR(MSG_ASSIGNMENT_TO_THIS);
            return REPORT_EXPR_ERROR(MSG_CONST_MODIFIED);
        }
        if (left->kind == TK_STRUCT && HAS_MEMBER_WITH(left->type, TA_CONST))
            return REPORT_EXPR_ERROR(MSG_CONST_MODIFIED);
    }
    switch (op) {
#ifdef BCC
        int left_kind, right_kind;              /* in some of the cases */

#endif
    case EOP_DEREF:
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
#ifdef BCC
    case EOP_POSTINC:
    case EOP_POSTDEC:                           /* the right operand is what is added */
        if (IS_POINTER(left))
            node = MAKE_TARGET_SIZE(left);
        else {
            if (left->kind == TK_ENUM && CPLUSPLUS)
                REPORT_WARNING(MSG_ENUM_ASSIGNED, (char far *) SPELL_TYPE(INT_TYPE, 0), (char far *) SPELL_EXPR_TYPE(left));
            node = CONVERT_FOR_ASSIGNMENT(MAKE_INT_CONSTANT(INT_TYPE, 1), left->type, 0);
        }
        return MAKE_NODE(op, left->type, left, node);
#endif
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
#ifdef BCC
    case EOP_ASSIGN:
        left_kind = left->kind;
        right_kind = right->kind;
        if (left_kind == TK_STRUCT || right_kind == TK_STRUCT) {
            if (!TYPES_COMPATIBLE(left->type, right->type, COMPARE_ASSIGN)) {
                if (!CPLUSPLUS)
                    return REPORT_EXPR_ERROR(MSG_STRUCT_MISUSED);
                if (left_kind != right_kind)
                    break;
                if (!IS_ACCESSIBLE_BASE(right->type, left->type))
                    break;
                right = CONVERT_ASSIGNED_OBJECT(left, right);
            }
            return REMOVE_COPY(MAKE_NODE(EOP_ASSIGN, left->type, left, right));
        }
        break;
#endif
    case EOP_EQ:
    case EOP_NE:
    case EOP_GT:
    case EOP_LT:
    case EOP_GE:
    case EOP_LE:
        if (!IS_POINTER(left) && !IS_POINTER(right)) {
            left = SIMPLIFY_EXPRESSION(left);
            right = SIMPLIFY_EXPRESSION(right);
#ifdef BCC
            if (right->op == EOP_CONST) {
                if (left->op != EOP_CONST) {
                    int result = CHECK_RANGE(op, right, left->kind);

                    if (result >= 0 && !HAS_SIDE_EFFECTS(left))
                        return MAKE_INT_CONSTANT(INT_TYPE, result);
                }
            } else if (left->op == EOP_CONST) {
                int result = CHECK_RANGE(SWAP_COMPARISON(op), left, right->kind);

                if (result >= 0 && !HAS_SIDE_EFFECTS(right))
                    return MAKE_INT_CONSTANT(INT_TYPE, result);
            }
            if (left->kind == TK_MEMBER_PTR && right->kind == TK_MEMBER_PTR) {
                TYPE left_type, right_type;
                TYPE left_owner, right_owner;
                enum Bases left_bases, right_bases;

                left_type = left->type;
                right_type = right->type;
                if (left_type != right_type) {
                    left_owner = AS_MEMBER_PTR(left_type)->owner;
                    right_owner = AS_MEMBER_PTR(right_type)->owner;
                    if (left_owner != right_owner) {
                        if (IS_DERIVED_FROM(left_owner, right_owner, 0))
                            goto right_to_left;
                        if (IS_DERIVED_FROM(right_owner, left_owner, 0))
                            goto left_to_right;
                    }
                    left_bases = AS_MEMBER_PTR(left_type)->bases;
                    right_bases = AS_MEMBER_PTR(right_type)->bases;
                    if (left_bases < right_bases) {
                    left_to_right:
                        left = CONVERT_FOR_ASSIGNMENT(left, right_type, 0);
                    } else {
                    right_to_left:
                        right = CONVERT_FOR_ASSIGNMENT(right, left_type, 0);
                    }
                }
            }
#else
            if (right->op == EOP_CONST) {
                if (left->op != EOP_CONST)
                    CHECK_RANGE(op, right, left->kind);
            } else if (left->op == EOP_CONST)
                CHECK_RANGE(SWAP_COMPARISON(op), left, right->kind);
#endif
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
#ifdef BCC
            right = COMPLETE_HOOK(right);
#else
            right = right;              /* match: the original stores it, too */
#endif
            right = MAKE_CONDITION(right);
#ifdef BCC
            if (*TEMPORARIES != TEMPORARIES_BEFORE)     /* it may be skipped, and then there is nothing to destroy */
                right = DESTROY_TEMPORARIES(right, TEMPORARIES_BEFORE);
#endif
        }
        right = MAKE_CONDITION(right);
        left = MAKE_CONDITION(left);
        return MAKE_NODE(op, INT_TYPE, left, right);
    case EOP_COLON: {
#ifndef BCC
        int left_kind, right_kind;
#endif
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
#ifdef BCC
    case EOP_DOT_STAR: {
        TYPE pointer_type;

        left_kind = left->kind;
        if (left_kind == TK_UNDEFINED)
            return left;
        if (left_kind != TK_STRUCT)
            return REPORT_EXPR_ERROR(MSG_DOT_NEEDS_STRUCT);
        left = ADDRESS_OF_VALUE(left);
        goto member;
    case EOP_ARROW_STAR:
        left_kind = left->kind;
        if (left_kind == TK_UNDEFINED)
            return left;
        if (!(KIND_FLAGS[left_kind] & KF_POINTER))
            return REPORT_EXPR_ERROR(MSG_ARROW_NEEDS_POINTER);
        left_kind = left->type->target->kind;
        if (left_kind != TK_STRUCT)
            return REPORT_EXPR_ERROR(MSG_ARROW_NEEDS_POINTER);
    member:                                     /* left is a pointer to the object now */
        right_kind = right->kind;
        if (right_kind == TK_UNDEFINED)
            return right;
        if (right_kind != TK_MEMBER_PTR)
            return REPORT_EXPR_ERROR(MSG_MEMBER_POINTER_REQUIRED);
        type = left->type->target;
        pointer = AS_MEMBER_PTR(right->type)->owner;
        if (type != pointer) {
            if (!IS_ACCESSIBLE_BASE(type, pointer)) {
                REPORT_ERROR(MSG_NOT_A_PUBLIC_BASE, (char far *) SPELL_STRUCT(pointer), (char far *) SPELL_STRUCT(type));
                return MAKE_ERROR_NODE();
            }
            left = CONVERT_TO_BASE(left, pointer, pointer, 0, 0);
        }
        type = AS_MEMBER_PTR(right->type)->target;
        if (type->kind == TK_FUNCTION) {
            if (AS_STRUCT(AS_MEMBER_PTR(right->type)->owner)->flags & (STF_FAR_THIS | STF_FAR_OBJECT)) {
                if (left->kind < TK_FAR_PTR) {
                    pointer_type = left->type;
                    pointer_type = NEW_POINTER_TYPE(pointer_type->target, TK_FAR_PTR, pointer_type->attributes,
                                                    pointer_type->more.base, pointer_type->mode);
                    left = CONVERT_FOR_ASSIGNMENT(left, pointer_type, 0);
                }
            } else if (left->kind != TK_NEAR_PTR)
                REPORT_ERROR(MSG_NEAR_MEMBER_FAR_POINTER, (char far *) SPELL_TYPE(left->type, 0));
#ifdef IDE
            if (COMPILER_USE == USE_EXPRESSION)
                return FIND_MEMBER_POINTER_FUNCTION(left, right);
#endif
            node = MAKE_NODE(EOP_ARROW_STAR, type, left, right);
            node = MAKE_BOUND_MEMBER(EOP_ARROW_STAR, node, 0, 0, 0, 1);
            node->type = type;
            node->kind = TK_FUNCTION;
        } else
            node = BUILD_MEMBER_PTR_ACCESS(left, right);
        return node;
    }
#endif
    case EOP_COMMA:
        return MAKE_NODE(op, right->type, left, right);
    }
    if (rules & RULE_PROMOTE) {
        right = PROMOTE(right);
        left = PROMOTE(left);
    }
    {
        conversion = rules & RULE_RIGHT;
        if (conversion == RULE_COUNT)
            right = CONVERT_EXPR_TO_TYPE(right, BYTE_TYPE);
        else {
#ifdef BCC
            if (conversion == RULE_TO_LEFT) {
                if (left->kind == TK_ENUM && CPLUSPLUS) {
                    if (op != EOP_ASSIGN)
                        right = PROMOTE(right);
                    if (left->type != right->type)
                        REPORT_WARNING(MSG_ENUM_ASSIGNED, (char far *) SPELL_EXPR_TYPE(right), (char far *) SPELL_EXPR_TYPE(left));
                }
                if (op >= EOP_ADD_ASSIGN && op <= EOP_MOD_ASSIGN && KIND_SIZES[right->kind].code > KIND_SIZES[left->kind].code) {
                    EXPR value;                 /* the operator works with the larger type */

                    node = EXPAND_COMPOUND_ASSIGN(MAKE_NODE(op, right->type, left, right));
                    value = node->right.expr;
                    value->left.expr = CONVERT_FOR_ASSIGNMENT(value->left.expr, right->type, 0);
                    node->right.expr = CONVERT_FOR_ASSIGNMENT(value, left->type, 0);
                    node->kind = left->kind;
                    node->type = left->type;
                    return node;
                }
                right = CONVERT_FOR_ASSIGNMENT(right, left->type, 0);
            }
#else
            if (conversion == RULE_TO_LEFT)
                right = CONVERT_FOR_ASSIGNMENT(right, left->type, 0);
#endif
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

#ifdef BCC
/* a name in C */
static EXPR near pascal READ_NAME(void)
{
    NAME name;
    SYMBOL symbol;

    name = TOKEN.value.name;
    NEXT();
#ifdef IDE
    if (COMPILER_USE == USE_EXPRESSION) {
        EXPR node;

        if (TOKEN.kind == TOK_QUALIFIED_IDENT)
            node = MAKE_DEBUG_NAME_NODE(name, TOKEN.value.qualified.owner, TOKEN.value.qualified.global);
        else
            node = MAKE_DEBUG_NAME_NODE(name, 0, 0);
        return DECAY_TO_POINTER(node);
    }
#endif
    symbol = FIND_SYMBOL(name, 0);
    if (symbol)
        return DECAY_TO_POINTER(MAKE_SYMBOL_NODE(symbol));
    if (LOOKUP_FAILED)
        return MAKE_ERROR_NODE();
    if (IN_DIRECTIVE)
        return MAKE_INT_CONSTANT(INT_TYPE, 0);
    symbol = DECLARE_UNKNOWN_FUNCTION(name);
    if (symbol)
        return DECAY_TO_POINTER(MAKE_SYMBOL_NODE(symbol));
    REPORT_NAME_ERROR(MSG_UNDEFINED_SYMBOL, name);
    DECLARE_SYMBOL(name, CURRENT_SCOPE, 0, SC_GLOBAL, ERROR_TYPE, -1,
                   SYMF_USED | SYMF_WARNED | SYMF_ASSIGNED);            /* one message is enough */
    return MAKE_ERROR_NODE();
}
#else
/* a name that is no macro */
static EXPR near pascal READ_UNKNOWN_NAME(void)
{
    NEXT();
    return MAKE_INT_CONSTANT(INT_TYPE, 0);
}
#endif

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
#ifdef IDE
    if (op == EOP_DEREF && node->right.expr)            /* a register of the program that is being debugged (probably) */
        return 1;
#endif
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
#ifdef BCC
        if (CPLUSPLUS && target->kind == TK_STRUCT && other_target->kind == TK_STRUCT) {        /* to the base class of the two */
            if (IS_DERIVED_FROM(target, other_target, 0))
                return CONVERT_FOR_ASSIGNMENT(value, other_type, 0);
            if (IS_DERIVED_FROM(other_target, target, 0)) {
                *other = CONVERT_FOR_ASSIGNMENT(*other, type, 0);
                if (type->kind == other_type->kind)
                    return value;
                return CONVERT_FOR_ASSIGNMENT(value, other_type, 0);
            }
        }
#endif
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

#ifdef IDE
        if (COMPILER_USE != USE_EXPRESSION)
#endif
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

#ifdef BCC
/* x = f() when f returns its struct in a temporary object, as in x = (f(&t), t): f can write into x itself */
EXPR far pascal REMOVE_COPY(EXPR value)
{
    EXPR to, from;
    EXPR call, result;
    EXPR argument, object;
    NAME name;

    to = value->left.expr;
    from = value->right.expr;
    if (CPLUSPLUS && value->type->kind == TK_STRUCT && (AS_STRUCT(value->type)->flags & STF_CONSTRUCTOR))
        return value;
    if (from->op != EOP_COMMA)
        return value;
    if (!(from->flags & EF_RESULT_OBJECT))
        return value;
    call = from->left.expr;
    result = from->right.expr;
    if (result->op > EOP_ELLIPSIS)
        return value;
    if (call->op != EOP_CALL)
        return value;
    if (HAS_SIDE_EFFECTS(to))
        return value;
    argument = call->right.expr;
    if (argument->op == EOP_LIST)
        argument = argument->left.expr;
    if (argument->op != EOP_ADDR)
        return value;
    object = argument->left.expr;
    if (object->op != result->op)
        return value;
    if (object->left.symbol != result->left.symbol)
        return value;
    if (object->right.offset || result->right.offset)
        return value;
    name = object->left.symbol->name;
    if (name != BLANK_NAME && name != TEMPORARY_NAME)
        return value;
    FORGET_TEMPORARY(object->left.symbol);
    argument->left.expr = DUPLICATE_EXPR(to);
    from->right.expr = to;
    value = from;
    value->flags &= ~EF_RESULT_OBJECT;
    return value;
}

/* p->name in C: *(type *) (p + offset) */
static EXPR near pascal BUILD_C_MEMBER_ACCESS(EXPR pointer, NAME name)
{
    SYMBOL member;
    TYPE member_type;
    union { unsigned long all; struct { unsigned offset; byte shift, width; } is; } place;
    TYPE type;
    EXPR offset;
    int kind;

#ifdef IDE
    if (COMPILER_USE == USE_EXPRESSION)
        return SELECT_DEBUG_MEMBER(pointer, name);
#endif
    member = FIND_MEMBER(name, pointer->type->target);
    if (member == 0) {
        REPORT_TOKEN_ERROR(MSG_UNDEFINED_SYMBOL);
        return MAKE_ERROR_NODE();
    }
    member_type = member->type;
    type = pointer->type;
    kind = pointer->kind;
    if (kind == TK_HUGE_PTR)
        kind = TK_FAR_PTR;
    type = NEW_POINTER_TYPE(member_type, kind, type->attributes, type->more.base, type->mode);
    pointer = CONVERT_EXPR_TO_TYPE(pointer, type);
    place.all = *(unsigned long far *) &member->value;
    if (place.is.offset) {
        offset = MAKE_INT_CONSTANT(INT_TYPE, place.is.offset);
        if (kind == TK_SEG_PTR) {
            type = NEW_POINTER_TYPE(member_type, TK_FAR_PTR, type->attributes, 0, 0);
            pointer = MAKE_NODE(EOP_FAR_ADDR, type, pointer, offset);
        } else
            pointer = MAKE_NODE(EOP_ADD, type, pointer, offset);
        pointer = SIMPLIFY_EXPRESSION(pointer);
    }
    pointer = CHECK_OPERATOR(EOP_DEREF, pointer, 0);
    if (place.is.width)
        pointer = MAKE_BITFIELD_NODE(pointer, member_type, place.is.width, place.is.shift);
    return pointer;
}

/* a[i], where either one can be the pointer */
static EXPR near pascal BUILD_SUBSCRIPT(EXPR left, EXPR right)
{
    TYPE left_type, right_type;
    int left_kind, right_kind;
    EXPR node;

    if (CPLUSPLUS) {
        if (left->op == EOP_MEMBER_NAME || left->op == EOP_OVERLOADED_MEMBER)
            left = RESOLVE_MEMBER_NAME(left);
        if (right->op == EOP_MEMBER_NAME || right->op == EOP_OVERLOADED_MEMBER)
            right = RESOLVE_MEMBER_NAME(right);
    }
    left_type = left->type;
    if (left_type == 0)
        return left;
    left_kind = left->kind;
    if (left_kind == TK_UNDEFINED)
        return left;
    right_type = right->type;
    if (right_type == 0)
        return right;
    right_kind = right->kind;
    if (right_kind == TK_UNDEFINED)
        return right;
    if (left_kind == TK_STRUCT && CPLUSPLUS) {
        node = TRY_BINARY_OPERATOR(EOP_INDEX, left, right);
        if (node)
            return node;
    }
    if (left_kind == TK_SEG_PTR || right_kind == TK_SEG_PTR)
        right = CHECK_OPERATOR(EOP_ADD, left, right);
    else if (KIND_FLAGS[left_kind] & KF_POINTER) {
        right = SCALE_INDEX(right, left);
        right = MAKE_NODE(EOP_ADD, left_type, left, right);
    } else {
        left = SCALE_INDEX(left, right);
        right = MAKE_NODE(EOP_ADD, right_type, right, left);
    }
    right = CHECK_OPERATOR(EOP_DEREF, right, 0);
    return right;
}

/* for the hooks, where nothing is left to do with an expression */
EXPR far pascal KEEP_EXPRESSION(EXPR value)
{
    return value;
}

EXPR far pascal KEEP_VALUE(EXPR value)
{
    return value;
}
#endif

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
