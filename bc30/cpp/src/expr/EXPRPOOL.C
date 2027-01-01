/* segment: 7 at 0000 */
/* in BCC: 31 at 0000 */
/* EXPRPOOL.C: making the nodes of expressions, and converting an expression to a type */
#define EXPRPOOL_C
#include "TREES.H"
#include "CPP.H"

/* by EOP_...: assignments, ++ and --, calls, and what evaluates an operand only sometimes */
byte OPERATOR_HAS_EFFECT[] = {
    1, 0, 0, 0, 0, 0, 0, 0,        /* 00 */
    0, 0, 0, 0, 0, 0, 0, 0,        /* 08 */
    0, 0, 0, 1, 1, 1, 1, 1,        /* 10 */
    1, 1, 1, 1, 1, 1, 0, 0,        /* 18 */
    0, 0, 0, 0, 1, 1, 1, 0,        /* 20 */
    1, 1, 1, 1, 0, 0, 0, 0,        /* 28 */
    0, 0, 0, 0, 0, 0, 0, 0,        /* 30 */
    0, 0, 1, 0, 1, 1, 1, 0,        /* 38 */
    0, 0, 0, 0, 0, 0, 0, 0         /* 40 */
};

int UNEVALUATED;                        /* in an operand that is not computed (probably) */
int PARSE_STATE;
struct Pool EXPR_POOL;
extern TYPE UNDECLARED_TYPE;

void far pascal INIT_EXPR_POOL(void)
{
    POOL_INIT(&EXPR_POOL, 0x1000, 0);
    RTL_MEMSET(&PARSE_STATE, 0, 4);
}

void far pascal FREE_EXPR_POOL(void)
{
    POOL_FREE(&EXPR_POOL);
}

void far pascal RESET_EXPR_POOL(void)
{
    if (EXPR_POOL.first != 0 && EXPR_POOL.first->next != 0)
        POOL_RESET(&EXPR_POOL);
}

EXPR far pascal ALLOC_EXPR_NODE(void)
{
    return POOL_ALLOC(&EXPR_POOL, sizeof(struct Expr));
}

EXPR far pascal MAKE_NODE(int op, TYPE type, EXPR left, EXPR right)
{
    EXPR node = ALLOC_EXPR_NODE();

    node->type = type;
    node->op = op;
    node->kind = type ? type->kind : 0;
    node->left.expr = left;
    node->right.expr = right;
    return node;
}

EXPR far pascal MAKE_INT_CONSTANT(TYPE type, long value)
{
    EXPR node = ALLOC_EXPR_NODE();

    node->op = EOP_CONST;
    node->type = type;
    node->kind = type ? type->kind : 0;
    node->left.number = value;
    return node;
}

EXPR far pascal MAKE_REAL_CONSTANT(TYPE type, void far *value)
{
    EXPR node = ALLOC_EXPR_NODE();

    node->op = EOP_REAL_CONST;
    node->type = type;
    node->kind = type->kind;
    RTL_MEMMOVE(REAL_VALUE(node), value, 10);
    return node;
}

EXPR far pascal MAKE_ERROR_NODE(void)
{
    return MAKE_NODE(EOP_ERROR, ERROR_TYPE, 0, 0);
}

EXPR far pascal REPORT_EXPR_ERROR(int message)
{
    if (message)
        REPORT_ERROR(message);
    return MAKE_ERROR_NODE();
}

/* the node for a name, by where it is stored */
EXPR far pascal MAKE_SYMBOL_NODE(SYMBOL symbol)
{
    TYPE type = symbol->type;
    EXPR result;                        /* bug: not set for the other kinds of storage */

    switch (symbol->storage) {
    case SC_PSEUDO_REG:
        return MAKE_STORAGE_NODE(EOP_REGISTER, type, symbol, symbol->value, symbol->flags);
    case SC_INTRINSIC:
        if (type == 0) {                /* an intrinsic function that was not declared */
            if (STRING_COMPARE(symbol->name->text, "__emit__") != 0)
                REPORT_FATAL(MSG_BAD_INTRINSIC);
            symbol->type = UNDECLARED_TYPE;
        }
        /* fall through */
    case SC_GLOBAL:
    case SC_EXTERN:
    case SC_STATIC:
    case SC_BLOCK_STATIC:
    case SC_ENUM_CONST:
        return MAKE_NAME_NODE(EOP_SYMBOL, symbol);
    case SC_PARAM:
        if (PARSE_STATE)
            return REPORT_EXPR_ERROR(MSG_DEFAULT_USES_LOCAL);
        return MAKE_NAME_NODE(EOP_AUTO, symbol);
    case SC_AUTO:
        if (PARSE_STATE)
            return REPORT_EXPR_ERROR(MSG_DEFAULT_USES_LOCAL);
        return MAKE_NAME_NODE(EOP_PARAM, symbol);
    case SC_REGISTER:
        return MAKE_INT_CONSTANT(type, symbol->value);
    case SC_TYPEDEF:
        REPORT_SYMBOL_ERROR(MSG_TYPEDEF_MISUSED, symbol);
        return MAKE_ERROR_NODE();
    }
    return result;
}

EXPR far pascal MAKE_OFFSET_NODE(int op, TYPE type, int offset)
{
    EXPR node = ALLOC_EXPR_NODE();

    node->op = op;
    node->type = type;
    node->kind = type ? type->kind : 0;
    node->left.expr = 0;
    node->right.offset = offset;
    return node;
}

EXPR far pascal MAKE_STORAGE_NODE(int op, TYPE type, SYMBOL symbol, int offset, int flags)
{
    EXPR node = ALLOC_EXPR_NODE();

    node->op = op;
    node->flags = flags & 0x7FFF;
    node->type = type;
    node->kind = type ? type->kind : 0;
    node->left.symbol = symbol;
    node->right.offset = offset;
    return node;
}

EXPR far pascal MAKE_NAME_NODE(int op, SYMBOL symbol)
{
    TYPE type;
    EXPR node;

    if (symbol->storage == SC_PARAM)
        symbol->uses++;
    type = symbol->type;
    node = ALLOC_EXPR_NODE();
    node->op = op;
    node->flags = symbol->flags & 0x7FFF;
    node->type = type;
    node->kind = type->kind;
    node->left.symbol = symbol;
    node->right.offset = 0;
    return node;
}

EXPR far pascal MAKE_BITFIELD_NODE(EXPR value, TYPE type, byte width, byte shift)
{
    EXPR node = ALLOC_EXPR_NODE();

    node->op = EOP_BITFIELD;
    node->type = type;
    node->kind = type->kind;
    node->left.expr = value;
    node->right.field.width = width;
    node->right.field.shift = shift;
    return node;
}

/* the value as one of another type: the change is made here where it can be, and is a cast otherwise */
EXPR far pascal CONVERT_EXPR_TO_TYPE(EXPR value, TYPE type)
{
    TYPE old;
    register int from, to;

    if (value->op == EOP_ERROR)
        return value;
    value = SIMPLIFY_EXPRESSION(value);
    if (type->kind == TK_ENUM && !CPLUSPLUS)
        type = AS_ENUM(type)->base;
    old = value->type;
    if (old == type)
        return value;
    from = value->kind;
    to = type->kind;
    if ((KIND_FLAGS[to] & KF_POINTER) && value->op == EOP_ADDR && from == to && TYPES_COMPATIBLE(old->target, type->target, 1)) {
        value->type = type;
        return value;
    }
    if ((KIND_FLAGS[from] & KF_POINTER) && LANGUAGE != LANG_ANSI && to == from && value->type->mode == type->mode) {
        value->type = type;
        value->flags &= ~3;
        return value;
    }
    if (LANGUAGE != LANG_ANSI && IS_MEMORY_REFERENCE(value) && !(KIND_FLAGS[from] & KF_REAL) && !(KIND_FLAGS[to] & KF_REAL) &&
        (unsigned) TYPE_SIZE(type) <= (unsigned) TYPE_SIZE(value->type)) {
        value->kind = to;
        value->type = type;
        return value;
    }
    if (value->op == EOP_ADDR && (KIND_FLAGS[to] & KF_POINTER)) {
        value->kind = to;
        value->type = type;
        return value;
    }
    if (LANGUAGE != LANG_ANSI && KIND_SIZES[from].code == KIND_SIZES[to].code) {
        value->kind = to;
        value->type = type;
        return value;
    }
    if (value->op == EOP_CONST) {
        long number = value->left.number;
        char real[10];

        switch (to) {
        case TK_FLOAT:
        case TK_DOUBLE:
        case TK_LDOUBLE:
            if (KIND_FLAGS[from] & KF_UNSIGNED)
                RTL_ULONG_TO_LDOUBLE(number, real);
            else
                RTL_LONG_TO_LDOUBLE(number, real);
            if (to == TK_FLOAT)
                RTL_LDOUBLE_ROUND_TO_FLOAT(real);
            else if (to == TK_DOUBLE)
                RTL_LDOUBLE_ROUND_TO_DOUBLE(real);
            if (LANGUAGE == LANG_ANSI && IS_INFINITE(real))
                REPORT_ERROR(MSG_CONSTANT_TOO_LARGE);
            return MAKE_REAL_CONSTANT(type, real);
        case TK_SEG_PTR:
            if (from == TK_FAR_PTR || from == TK_HUGE_PTR || from == TK_ULONG || from == TK_LONG)
                value->left.number = FP_SEG(number);
            break;
        default:
            value->left.number = TRUNCATE_CONSTANT(number, to);
        }
        value->kind = to;
        value->type = type;
        return value;
    }
    if (value->op == EOP_REAL_CONST) {
        char real[10];

        RTL_MEMMOVE(real, REAL_VALUE(value), 10);
        if (to == TK_FLOAT) {
            RTL_LDOUBLE_ROUND_TO_FLOAT(real);
            RTL_MEMMOVE(REAL_VALUE(value), real, 10);
        } else if (to == TK_DOUBLE) {
            RTL_LDOUBLE_ROUND_TO_DOUBLE(real);
            RTL_MEMMOVE(REAL_VALUE(value), real, 10);
        } else if (to != TK_LDOUBLE) {
            value->left.number = (KIND_FLAGS[to] & KF_UNSIGNED) ? RTL_LDOUBLE_TO_ULONG(real) : RTL_LDOUBLE_TO_LONG(real);
            value->op = EOP_CONST;
        }
        value->kind = to;
        value->type = type;
        return value;
    }
    if (LANGUAGE != LANG_ANSI && value->op == EOP_CAST && to == TK_FLOAT && from == TK_DOUBLE) {
        EXPR inner = value->left.expr;
        if (inner->kind == TK_FLOAT)    /* float to double to float */
            return inner;
    }
    if (from == TK_VOID && to != from)
        return REPORT_EXPR_ERROR(MSG_VOID_VALUE);
    return MAKE_NODE(EOP_CAST, type, value, 0);
}

static EXPR near pascal REJECT_INTRINSIC(EXPR node)
{
    REPORT_ERROR(MSG_NOT_IN_MEMORY);
    return node;
}

/* marks the variables in an expression as used, assigned or addressed */
void far pascal MARK_USES(EXPR node)
{
    EXPR left;
    SYMBOL symbol;

again:
    if (node) {
        if (node->kind == 0)
            return;
        switch (node->op) {
        case EOP_CONST:
        case EOP_REAL_CONST:
        case 4:
        case EOP_REGISTER:
        case 8:
        case 0x41:
            return;
        case EOP_SYMBOL:
            if (node->left.symbol->storage != SC_BLOCK_STATIC)
                goto used;
            /* fall through */
        case EOP_PARAM:
        case EOP_AUTO:
            if (!(node->left.symbol->flags & SYMF_WARNED)) {
                REPORT_SYMBOL_WARNING(MSG_USED_UNDEFINED, node->left.symbol);
                node->left.symbol->flags |= SYMF_WARNED;
            }
        used:
            node->left.symbol->flags |= SYMF_USED;
            return;
        case EOP_ASSIGN:
            if (node->right.expr)
                MARK_USES(node->right.expr);
            node = node->left.expr;
            if (node->op == EOP_BITFIELD)
                node = node->left.expr;
            if (node->op == EOP_SYMBOL) {
                node->left.symbol->flags |= SYMF_WARNED | SYMF_USED;
                return;
            }
            if (node->op == EOP_AUTO || node->op == EOP_PARAM) {
                node->left.symbol->flags |= SYMF_ASSIGNED | SYMF_WARNED;
                return;
            }
            break;
        case EOP_ADD_ASSIGN:
        case EOP_SUB_ASSIGN:
        case 0x16:
        case 0x17:
        case 0x18:
        case 0x19:
        case 0x1A:
        case 0x1B:
        case 0x1C:
        case 0x1D:
        case EOP_POSTINC:
        case EOP_POSTDEC:
            left = node->left.expr;
            MARK_USES(left);
            if (left->op == EOP_BITFIELD)
                left = left->left.expr;
            if (left->op == EOP_AUTO)
                left->left.symbol->flags |= SYMF_ASSIGNED;
            node = node->right.expr;
            break;
        case EOP_COMMA:
            CHECK_UNUSED_VALUE(node->left.expr);
            node = node->right.expr;
            break;
        case EOP_BITFIELD:
            node = node->left.expr;
            break;
        case 0x40:
            node = node->left.expr;
            break;
        case 0x3E:
            MARK_USES(node->left.expr);
            node = node->right.expr;
            break;
        case 0x42:
            node = OFFSET_EXPR(node);
            break;
        case 0x44:
            node = node->left.expr;
            break;
        case 0x46:                      /* bug: these would loop for ever */
        case 0x47:
            break;
        case 0x3C:
            if (node->left.expr)
                MARK_USES(node->left.expr);
            if (node->right.expr)
                MARK_USES(node->right.expr);
            return;
        case EOP_ADDR:
            left = node->left.expr;
            if (left->op == EOP_SYMBOL || left->op == EOP_AUTO || left->op == EOP_PARAM) {
                symbol = left->left.symbol;
                if (symbol->type->kind == TK_FUNCTION && symbol->storage == SC_INTRINSIC) {
                    node->left.expr = left = REJECT_INTRINSIC(left);
                    symbol = left->left.symbol;
                }
                symbol->flags |= SYMF_WARNED | SYMF_USED | SYMF_ADDRESSED;
            }
            if (left->kind == TK_ARRAY) {
                left->type = left->type->target;
                left->kind = left->type->kind;
            }
            /* fall through */
        default:
            if (node->left.expr)
                MARK_USES(node->left.expr);
            node = node->right.expr;
        }
        goto again;
    }
}

/* for an expression whose value is not used: warns when it has no effect */
void far pascal CHECK_UNUSED_VALUE(EXPR node)
{
    EXPR choice;
    register int op;

again:
    if (node == 0 || node->kind == 0)
        return;
    op = node->op;
    if (op == EOP_COMMA) {
        if (node->flags & 0x80)
            goto mark;
        CHECK_UNUSED_VALUE(node->left.expr);
        node = node->right.expr;
        goto again;
    } else if (op == EOP_QUESTION) {
        if (node->right.expr == 0)
            return;
        choice = node->right.expr->left.expr;
        if (choice->op == EOP_CAST && choice->kind != TK_VOID)
            choice = choice->left.expr;
        CHECK_UNUSED_VALUE(choice);
        choice = node->right.expr->right.expr;
        if (choice->op == EOP_CAST && choice->kind != TK_VOID)
            choice = choice->left.expr;
        CHECK_UNUSED_VALUE(choice);
        MARK_USES(node->left.expr);
        return;
    } else if (op == EOP_POSTINC)
        node->op = EOP_ADD_ASSIGN;
    else if (op == EOP_POSTDEC)
        node->op = EOP_SUB_ASSIGN;
    else if (node->kind != TK_VOID && !OPERATOR_HAS_EFFECT[op]) {
        if (CPLUSPLUS == 0 || op >= EOP_EQ && op <= EOP_LE)
            REPORT_WARNING(MSG_NO_EFFECT);
    }
mark:
    MARK_USES(node);
}

int far pascal IS_NULL_POINTER(EXPR node)
{
again:
    if (node->op == EOP_CONST)
        return node->left.number == 0;
    if (node->op == EOP_CAST && (KIND_FLAGS[node->kind] & KF_POINTER)) {
        node = node->left.expr;
        goto again;
    }
    return 0;
}
