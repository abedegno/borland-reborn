/* segment: 8 at 0000 */
/* in BCC: 33 at 0000 */
/* in the IDE: 160 at 0000 */
/* SIMPLIFY.C: makes the tree of an expression simpler, and computes what is constant. In CPP.EXE only #if needs it, but most of
   what the compiler has is there. */
#include "TREES.H"
#include "CPP.H"
#include "DECL.H"
#include "DIAG.H"
#include "OPTIONS.H"
#include "TYPES.H"
#include "DEBUGEXP.H"
#ifdef BCC
#include "COMPILER.H"
#endif

#define LDOUBLE_SIZE    10
#define HIGH_WORD(number) (*((unsigned *) &number + 1))

extern int DATA_IS_FAR;                 /* data and the variables without a value are not in one group: far pointers are not made near */
extern int UNEVALUATED;                 /* in an operand that is not computed (probably) */

int far pascal RTL_LDOUBLE_COMPARE(void far *a, void far *b);
void far pascal RTL_LDOUBLE_ADD(void far *a, void far *b);
void far pascal RTL_LDOUBLE_SUB(void far *a, void far *b);
void far pascal RTL_LDOUBLE_MUL(void far *a, void far *b);
void far pascal RTL_LDOUBLE_DIV(void far *a, void far *b);
int far pascal NEGATE_COMPARISON(int op);
EXPR far pascal MAKE_POINTER_NEAR(EXPR pointer);
int far pascal POWER_OF_TWO(unsigned long number);

static void near pascal REPORT_OVERFLOW(void)
{
    REPORT_ERROR(MSG_CONSTANT_TOO_LARGE);
}

/* address is the address of a variable, index what is added to it. A constant that is part of the index, as the 1 in a[i + 1], goes
   into the address. */
static void near pascal MOVE_OFFSET(EXPR address, EXPR index)
{
    register int op;
    EXPR left, right, added;
    int number;

again:
    if (address->op != EOP_ADDR)
        return;
    if (address->left.expr->op != EOP_SYMBOL && address->left.expr->op != EOP_PARAM)
        return;
    op = index->op;
    if (op == EOP_ADD) {
        MOVE_OFFSET(address, index->left.expr);
        index = index->right.expr;
        goto again;
    }
    if (op != EOP_MUL && op != EOP_SHL)
        return;
    left = index->left.expr;
    right = index->right.expr;
    if (right->op != EOP_CONST)
        return;
    if (left->op != EOP_ADD)
        return;
    added = left->right.expr;
    if (added->op != EOP_CONST)
        return;
    number = right->left.number;
    if (op == EOP_SHL)
        number = 1 << number;
    address->left.expr->right.offset += number * (int) added->left.number;
    index->left.expr = left->left.expr;
}

#ifdef BCC
#include "SIMPLIFY.INC"
#endif

/* computes an operator of which all operands are constants. Returns the left operand with the result in it, or the node as it is. */
EXPR far pascal FOLD_CONSTANTS(EXPR node)
{
    EXPR left, right;
    long number, other;

    if (node->op >= EOP_CALL)
        return node;
    left = node->left.expr;
    right = node->right.expr;
    if (left->op == EOP_REAL_CONST && (!right || right->op == EOP_REAL_CONST)) {
        char real[LDOUBLE_SIZE], other_real[LDOUBLE_SIZE];
        register int result;

        RTL_MEMMOVE(real, &left->left, LDOUBLE_SIZE);
        if (right)
            RTL_MEMMOVE(other_real, &right->left, LDOUBLE_SIZE);
        switch (node->op) {
        case EOP_EQ:
        case EOP_NE:
        case EOP_GT:
        case EOP_LT:
        case EOP_GE:
        case EOP_LE:
            result = RTL_LDOUBLE_COMPARE(real, other_real);
            switch (node->op) {
            case EOP_EQ:
                result = result == 0;
                break;
            case EOP_NE:
                result = result != 0;
                break;
            case EOP_GT:
                result = result > 0;
                break;
            case EOP_LT:
                result = result < 0;
                break;
            case EOP_GE:
                result = result >= 0;
                break;
            case EOP_LE:
                result = result <= 0;
                break;
            }
            return MAKE_INT_CONSTANT(BASIC_TYPES[TK_INT], result);
        case EOP_ADD:
            RTL_LDOUBLE_ADD(real, other_real);
            break;
        case EOP_SUB:
            RTL_LDOUBLE_SUB(real, other_real);
            break;
        case EOP_MUL:
            RTL_LDOUBLE_MUL(real, other_real);
            break;
        case EOP_DIV:
            RTL_LDOUBLE_DIV(real, other_real);
            break;
        case EOP_NEG:
            *(unsigned *) &real[8] ^= 0x8000;
            break;
        default:
            return node;
        }
        RTL_MEMMOVE(&left->left, real, LDOUBLE_SIZE);
        return left;
    }
    if (left->op != EOP_CONST || (right && right->op != EOP_CONST))
        return node;
    number = left->left.number;
    if (right)
        other = right->left.number;
    switch (node->op) {
    case EOP_ADD:
        number += other;
        asm jo sum_overflow;
        break;
    sum_overflow:
        if (!(KIND_FLAGS[node->kind] & KF_UNSIGNED)) {
            REPORT_OVERFLOW();
            number = 1;
        }
        break;
    case EOP_FAR_ADDR:
        if (left->kind == TK_SEG_PTR)
            number = (number << 16) + other;
        else
            number = (other << 16) + number;
        break;
    case EOP_SUB:
        number -= other;
        asm jo difference_overflow;
        break;
    difference_overflow:
        if (!(KIND_FLAGS[node->kind] & KF_UNSIGNED)) {
            REPORT_OVERFLOW();
            number = 1;
        }
        break;
    case EOP_MUL:
        if (!(KIND_FLAGS[node->kind] & KF_UNSIGNED)) {
            number = MULTIPLY_CHECKED(number, other);
            asm jo product_overflow;
            goto product_done;                  /* match: a jump in the IDE that no else or break gives */
        product_overflow:
            REPORT_OVERFLOW();
            number = 1;
            break;
        product_done:
            ;
        } else
            number *= other;
        break;
    case EOP_DIV:
        if (other == 0)
            REPORT_WARNING(MSG_DIVISION_BY_ZERO);
        else if (KIND_FLAGS[node->kind] & KF_UNSIGNED)
            number = (unsigned long) number / (unsigned long) other;
        else
            number /= other;
        break;
    case EOP_MOD:
        if (other == 0)
            REPORT_WARNING(MSG_DIVISION_BY_ZERO);
        else if (KIND_FLAGS[node->kind] & KF_UNSIGNED)
            number = (unsigned long) number % (unsigned long) other;
        else
            number %= other;
        break;
    case EOP_SHL:
        number <<= other;
        break;
    case EOP_SHR:
        if (KIND_FLAGS[node->kind] & KF_UNSIGNED)
            number = (unsigned long) number >> other;
        else
            number = number >> other;
        break;
    case EOP_AND:
        number &= other;
        break;
    case EOP_OR:
        number |= other;
        break;
    case EOP_XOR:
        number ^= other;
        break;
    case EOP_NOT:
        number = !(int) number;         /* bug: only the low word, so that !0x10000 is 1 */
        break;
    case EOP_NEG:
        number = -number;
        break;
    case EOP_COMPL:
        number = ~number;
        break;
    case EOP_EQ:
        number = number == other;
        break;
    case EOP_NE:
        number = number != other;
        break;
    case EOP_LT:
        if (KIND_FLAGS[left->kind] & KF_UNSIGNED)
            number = (unsigned long) number < (unsigned long) other;
        else
            number = number < other;
        break;
    case EOP_GT:
        if (KIND_FLAGS[left->kind] & KF_UNSIGNED)
            number = (unsigned long) number > (unsigned long) other;
        else
            number = number > other;
        break;
    case EOP_LE:
        if (KIND_FLAGS[left->kind] & KF_UNSIGNED)
            number = (unsigned long) number <= (unsigned long) other;
        else
            number = number <= other;
        break;
    case EOP_GE:
        if (KIND_FLAGS[left->kind] & KF_UNSIGNED)
            number = (unsigned long) number >= (unsigned long) other;
        else
            number = number >= other;
        break;
    case EOP_ANDAND:
        number = number && other;
        break;
    case EOP_OROR:
        number = number || other;
        break;
    case EOP_PTR_DIFF:
        if (node->kind == TK_NEAR_PTR)
            number = (int) number - (int) other;
        else if (node->kind == TK_HUGE_PTR) {
            /* bug: the linear address has 20 bits, and only 16 are kept */
            number = (HIGH_WORD(number) << 12) + (unsigned) number;
            other = (HIGH_WORD(other) << 12) + (unsigned) other;
            number -= other;
        } else
            number = (unsigned long) (unsigned) number - (unsigned) other;
        break;
    default:
        return node;
    }
    left->type = node->type;
    left->kind = node->kind;
    left->left.number = TRUNCATE_CONSTANT(number, left->kind);
    return left;
}

/* the operands first, then the node. The node that comes back can be another one. */
EXPR far pascal SIMPLIFY_EXPRESSION(EXPR node)
{
    register int op;
    EXPR left, right, inner;
    TYPE type;
    register int bits;

    if (_SP < STACK_LIMIT)
        REPORT_FATAL(MSG_OUT_OF_MEMORY);
#ifdef BCC
again:
#endif
    if (!node || node->kind == TK_UNDEFINED)
        return node;
    op = node->op;
    if (op == EOP_CAST) {
        left = node->left.expr;
        if (node->type == left->type)
            return left;
        left = node->left.expr = SIMPLIFY_EXPRESSION(left);
        if ((left->op == EOP_CONST || left->op == EOP_REAL_CONST) && node->kind != TK_VOID)
            return CONVERT_EXPR_TO_TYPE(left, node->type);
        return node;
    }
    if (node->kind == TK_ENUM) {
        node->type = type = AS_ENUM(node->type)->base;
        node->kind = type->kind;
    }
    if (op <= EOP_ELLIPSIS) {
        if (op == EOP_SYMBOL && CPLUSPLUS) {
            SYMBOL symbol = node->left.symbol;

            if (symbol->storage == SC_KNOWN_CONST && !UNEVALUATED) {
                TYPE enum_type = symbol->type;

#ifdef IDE
                if (COMPILER_USE != USE_EXPRESSION)
#endif
                {
                    symbol->flags |= SYMF_USED;
                    symbol->next_of_name->flags |= SYMF_USED;
                }
                node = MAKE_INT_CONSTANT(enum_type, *(long far *) &symbol->value);
                node->flags |= symbol->flags & (TA_CONST | TA_VOLATILE);
            }
        }
        return node;
    }
    if (op >= 0x3E) {
        switch (op) {
        case EOP_BITFIELD:
            node->left.expr = SIMPLIFY_EXPRESSION(node->left.expr);
            return node;
        case 0x40:
            node->left.expr = SIMPLIFY_EXPRESSION(node->left.expr);
            return node;
        case 0x43:
            node->left.expr = SIMPLIFY_EXPRESSION(node->left.expr);
            return node;
        case 0x44:
            node->left.expr = SIMPLIFY_EXPRESSION(node->left.expr);
            return node;
        case 0x3E:
            node->left.expr = SIMPLIFY_EXPRESSION(node->left.expr);
            node->right.expr = SIMPLIFY_EXPRESSION(node->right.expr);
            return node;
        case EOP_KEEP:
            for (;;) {
                left = node->left.expr;
                if (left->op != EOP_KEEP)
                    break;
                node->left.expr = left->left.expr;
            }
            node->left.expr = SIMPLIFY_EXPRESSION(left);
            return node;
        default:
            return node;
        }
    }
    left = node->left.expr = SIMPLIFY_EXPRESSION(node->left.expr);
    right = node->right.expr = SIMPLIFY_EXPRESSION(node->right.expr);
    switch (op) {
#ifdef BCC
    case EOP_MUL:
        if (left->op == node->op)
            node = REASSOCIATE(node, left, right);
        else if (right->op == node->op)
            node = REASSOCIATE(node, right, left);
        else if (left->op == EOP_CONST) {
            node->left.expr = right;
            node->right.expr = left;
        }
        right = node->right.expr;
        left = node->left.expr;
        if (right->op != EOP_CONST)
            break;
        if (left->op == EOP_ADD && OPTIMIZE_SPEED) {
            inner = left->right.expr;
            if (inner->op == EOP_CONST) {
                long factor = right->left.number;

                /* (a + 1) * 10 is a * 10 + 10 */
                left->op = EOP_MUL;
                node->op = EOP_ADD;
                right->left.number *= inner->left.number;
                inner->left.number = factor;
                goto again;
            }
        }
        if (right->left.number > 0) {
            bits = POWER_OF_TWO(right->left.number);
            if (bits == 0)
                return left;
            if (bits > 0) {
                right->left.number = bits;
                right->kind = TK_UCHAR;
                node->op = EOP_SHL;
            }
        } else if (right->left.number == 0 && left->op != EOP_CONST) {
            node->op = EOP_COMMA;       /* 0, but the left side is still computed */
            return node;
        }
        break;
#endif
    case EOP_DIV:
        if (right->op == EOP_CONST && right->left.number > 0) {
            bits = POWER_OF_TWO(right->left.number);
            if (bits == 0)
                return left;
            if (bits > 0 && (KIND_FLAGS[node->kind] & KF_UNSIGNED)) {
                right->left.number = bits;
                right->kind = TK_UCHAR;
                node->op = EOP_SHR;
            }
        }
        break;
    case EOP_MOD:
        if (right->op == EOP_CONST && right->left.number > 0) {
            bits = POWER_OF_TWO(right->left.number);
            if (bits == 0) {
                right->left.number = 0;
                return right;
            }
            if (bits > 0 && (KIND_FLAGS[node->kind] & KF_UNSIGNED)) {
                right->left.number--;
                node->op = EOP_AND;
            }
        }
        break;
    case EOP_DEREF:
        if (left->op == EOP_KEEP)
            left = left->left.expr;
#ifndef BCC
        left = MAKE_POINTER_NEAR(left);
#endif
        if (left->op == EOP_ADDR && IS_MEMORY_REFERENCE(left->left.expr)) {
            left = left->left.expr;
            left->type = node->type;
            left->kind = node->kind;
#ifdef BCC
            if ((left->op == EOP_SYMBOL || left->op == EOP_PARAM || left->op == EOP_AUTO) && left->left.symbol->w8)
                COUNT_VARIABLE_USE(left->left.symbol->w8);
#endif
            return left;
        }
        node->left.expr = left;
        return node;
    case EOP_ADDR:
        if (left->op == EOP_DEREF)
            return CONVERT_EXPR_TO_TYPE(left->left.expr, node->type);
        return node;
    case EOP_ADD:
        if (left->op == EOP_KEEP)
            node->left.expr = left = left->left.expr;
        type = node->type;
        if (right->op == EOP_CONST && right->left.number == 0)
            return CONVERT_EXPR_TO_TYPE(left, type);
        if (left->op == EOP_ADDR) {
            if (right->op == EOP_CONST) {
                long offset;

                inner = left->left.expr;
                if (inner->op == EOP_SYMBOL || inner->op == EOP_PARAM || inner->op == EOP_AUTO) {
                    offset = (unsigned) inner->right.offset + right->left.number;
                    if ((int) offset == offset) {
                        inner->right.offset += (int) right->left.number;
                        left->type = node->type;
                        left->kind = node->kind;
                        return left;
                    }
                }
                break;
            }
            MOVE_OFFSET(left, right);
        } else if (right->op == EOP_ADDR)
            MOVE_OFFSET(right, left);
        /* the constant on the right */
        if (left->op == EOP_CONST || left->op == EOP_ADDR) {
            inner = right;
            right = left;
            left = inner;
        }
        node->right.expr = right;
        node->left.expr = left;
#ifdef BCC
        if (left->op == node->op)
            return REASSOCIATE(node, left, right);
        if (right->op == node->op)
            return REASSOCIATE(node, right, left);
#endif
        if (right->op == EOP_CONST && right->left.number == 0) {
            if (left->kind != node->kind)
                left = CONVERT_EXPR_TO_TYPE(left, node->type);
            return left;
        }
        break;
#ifdef BCC
    case EOP_AND:
        if (left->op == node->op)
            return REASSOCIATE(node, left, right);
        if (right->op == node->op)
            return REASSOCIATE(node, right, left);
        break;
    case EOP_OR:
    case EOP_XOR:
        if (left->op == node->op)
            return REASSOCIATE(node, left, right);
        if (right->op == node->op)
            return REASSOCIATE(node, right, left);
        if (right->op == EOP_CONST && right->left.number == 0)
            return left;
        break;
#endif
    case EOP_PTR_DIFF:
        if (right->op == EOP_CONST && right->left.number == 0) {
            left->kind = node->kind;
            left->type = node->type;
            return left;
        }
        break;
    case EOP_SUB:
        if (right->op != EOP_CONST)
            break;
        if (right->left.number == 0)
            return left;
        if (left->op == EOP_ADDR && (left->left.expr->op == EOP_SYMBOL || left->left.expr->op == EOP_PARAM)) {
            node = left->left.expr;
            node->right.offset -= (int) right->left.number;
            return left;
        }
        if (KIND_FLAGS[node->kind] & KF_UNSIGNED)
            break;
        right->left.number = -right->left.number;
        node->op = EOP_ADD;
#ifdef BCC
        if (left->op == EOP_ADD)
            return REASSOCIATE(node, left, right);
#endif
        break;
    case EOP_QUESTION:
        if (left->op == EOP_CONST) {
            if (left->left.number)
                return right->left.expr;
            return right->right.expr;
        }
        return node;
    case EOP_NOT:
        switch (node->left.expr->op) {
        case EOP_EQ:
        case EOP_NE:
        case EOP_GT:
        case EOP_LT:
        case EOP_GE:
        case EOP_LE:
            node = node->left.expr;
            node->op = NEGATE_COMPARISON(node->op);
            return node;
        }
        break;
    case EOP_GT:
    case EOP_LT:
    case EOP_GE:
    case EOP_LE:
        /* of far pointers only the offsets are compared */
        if (left->kind == TK_FAR_PTR) {
            TYPE offset_type = BASIC_TYPES[TK_UINT];

            node->left.expr = CONVERT_EXPR_TO_TYPE(left, offset_type);
            node->right.expr = CONVERT_EXPR_TO_TYPE(right, offset_type);
            node->type = offset_type;
            node->kind = TK_UINT;
        }
        break;
#ifdef BCC
    case EOP_EQ:
    case EOP_NE:
        /* whether something is 0 can be seen before it is made longer */
        if (right->op == EOP_CONST && right->left.number == 0) {
            node->left.expr = left = NARROW_INTEGER(left);
            right->type = left->type;
            right->kind = left->kind;
        } else if (left->op == EOP_CONST && left->left.number == 0) {
            node->right.expr = right = NARROW_INTEGER(right);
            left->type = right->type;
            left->kind = right->kind;
        }
        break;
    case EOP_COMMA:
        if (!HAS_SIDE_EFFECTS(left)) {
            node = right;
            goto again;
        }
        if (CPLUSPLUS)
            node->left.expr = left = DROP_UNUSED_VALUE(left);
        if (node->kind == TK_VOID && !HAS_SIDE_EFFECTS(right)) {
            node = left;
            goto again;
        }
        break;
#endif
    }
    return FOLD_CONSTANTS(node);
}

/* the segment that a far pointer points to, PM_...; 0 when it is not known */
static int near pascal POINTER_SEGMENT(EXPR pointer)
{
    register int segment;

    if (!pointer || pointer->kind != TK_FAR_PTR)
        return 0;
    switch (pointer->op) {
    case EOP_SYMBOL:
    case EOP_CONST:
    case EOP_REAL_CONST:
    case EOP_REGISTER:
    case EOP_PARAM:
    case EOP_AUTO:
    case EOP_ELLIPSIS:
    case EOP_ASSIGN:
    case EOP_ADD_ASSIGN:
    case EOP_SUB_ASSIGN:
    case 0x2A:
    case EOP_DEREF:
    case EOP_CALL:
    case 0x3D:
    case 0x3E:
    case EOP_BITFIELD:
        return 0;
    case EOP_CAST:
        if (pointer->left.expr->kind == TK_NEAR_PTR)
            return pointer->left.expr->type->mode;
        return 0;
    case EOP_ADDR:
        if (pointer->left.expr->op == EOP_SYMBOL) {
            if (!(pointer->left.expr->flags & EF_IN_NEAR_SEGMENT))
                return 0;
            if (pointer->left.expr->kind == TK_FUNCTION)
                return (byte) (OPTION_OVERLAY_CODE ? 0 : PM_CODE);
            return PM_DATA;
        }
        if (pointer->left.expr->op == EOP_CALL || pointer->left.expr->op == EOP_DEREF)
            return 0;
        if (SS_EQUALS_DS)
            return PM_DATA;
        return PM_STACK;
    case EOP_COMMA:
        return POINTER_SEGMENT(pointer->right.expr);
    case EOP_COLON:
        segment = POINTER_SEGMENT(pointer->left.expr);
        if (segment == 0 || POINTER_SEGMENT(pointer->right.expr) != segment)
            return 0;
        return segment;
    default:
        segment = POINTER_SEGMENT(pointer->left.expr);
        if (segment)
            return segment;
        return POINTER_SEGMENT(pointer->right.expr);
    }
}

/* gives the near type to a far pointer, and to the pointers that it is computed from */
static void near pascal SET_NEAR_TYPE(EXPR pointer, TYPE type)
{
    if (pointer) {
        if (pointer->kind != TK_FAR_PTR)
            return;
        pointer->type = type;
        pointer->kind = type->kind;
        switch (pointer->op) {
        case EOP_SYMBOL:
        case EOP_CONST:
        case EOP_REAL_CONST:
        case EOP_REGISTER:
        case EOP_PARAM:
        case EOP_AUTO:
        case EOP_ELLIPSIS:
        case EOP_DEREF:
        case EOP_ADDR:
        case EOP_BITFIELD:
            break;
        case EOP_CAST:
            if (pointer->left.expr->kind == TK_NEAR_PTR) {
                *pointer = *pointer->left.expr;
                pointer->type = type;
            }
            break;
        default:
            SET_NEAR_TYPE(pointer->left.expr, type);
            SET_NEAR_TYPE(pointer->right.expr, type);
            break;
        case EOP_COMMA:
            SET_NEAR_TYPE(pointer->right.expr, type);
            break;
        }
    }
}

/* a far pointer into the code, the data or the stack becomes a near one */
EXPR far pascal MAKE_POINTER_NEAR(EXPR pointer)
{
    register int segment;

#ifdef IDE
    if (COMPILER_USE == USE_EXPRESSION)
        return pointer;
#endif
    if (DATA_IS_FAR)
        return pointer;
    segment = POINTER_SEGMENT(pointer);
    if (segment) {
        SET_NEAR_TYPE(pointer, NEW_POINTER_TYPE(pointer->type->target, TK_NEAR_PTR, pointer->type->attributes, 0, segment));
        pointer = SIMPLIFY_EXPRESSION(pointer);
    }
    return pointer;
}

EXPR far pascal SIMPLIFY_IF_TYPED(EXPR node)
{
    if (!node || node->kind == TK_UNDEFINED)
        return node;
#ifdef BCC
    HOIST_SIDE_EFFECTS(&node, &node, 1);
    if (CPLUSPLUS)
        node = SIMPLIFY_HOOK(DROP_UNUSED_VALUE(node));
#endif
    return SIMPLIFY_EXPRESSION(node);
}

/* which power of two the number is, or -1 */
int far pascal POWER_OF_TWO(unsigned long number)
{
    register int power;

    if (!number)
        return -1;
    for (power = 0; !(number & 1); power++)
        number >>= 1;
    if (number >> 1)
        return -1;
    return power;
}
