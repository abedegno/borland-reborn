/* in BCC: 54 at 0000 */
/* in the IDE: 135 at 0000 */
/* opts in the IDE: -K -b- -d */
/* opts: -d */
/* CGEXPR.C: the code of expressions. GENERATE_EXPRESSION turns an expression into operations of the block in work and returns the
   operations with its value. Here are the forms that need something special: assignments of structures, bit-fields, ++ and --,
   long division and shifts, ?: and comparisons as values; GENERATE_OPERATOR makes the others. Then the comparisons that end a
   block with a jump, the check of the stack at the start of a function, and calls of the helpers of the library. */
#include "OUTPUT.H"
#include "RTL.H"
#include "OPTIONS.H"
#include "MSG.H"
#include "SYMCLASS.H"
#include "EXPRPARS.H"

#define MSG_IRREDUCIBLE_EXPRESSION 5
#define PM_EXTRA        1               /* Type.mode of a near pointer: _es */

/* the helpers for operators with longs: for long and for unsigned long, from EOP_MUL on */
static char near *OPERATOR_HELPERS[][2] = {
    { "lxmul@", "lxmul@" }, { "ldiv@", "ludiv@" }, { "lmod@", "lumod@" }, { "lxlsh@", "lxlsh@" }, { "lxrsh@", "lxursh@" }
};
/* the jumps for EOP_EQ to EOP_LE */
static char UNSIGNED_JUMPS[] = { JUMP_JE, JUMP_JNE, JUMP_JA, JUMP_JB, JUMP_JAE, JUMP_JBE };
static char SIGNED_JUMPS[] = { JUMP_JE, JUMP_JNE, JUMP_JG, JUMP_JL, JUMP_JGE, JUMP_JLE };

void far pascal RTL_LDOUBLE_TO_FLOAT(void far *from, void far *to);     /* 2:346D */

static unsigned near pascal SET_BLOCK_JUMP(unsigned jump, unsigned target);
static unsigned near pascal FLAG_TEST_JUMP(unsigned jump, EXPR node);
static int near pascal RESULT_SETS_FLAGS(EXPR node);
static int near pascal IS_IMMEDIATE(EXPR node);
static int near pascal COMPARISON_JUMP(int op, int kind);
struct Value far pascal GENERATE_STRUCT_ASSIGN(EXPR node, int want_value);
static void near pascal STRUCT_TO_INTEGER(EXPR node);
static struct Value near pascal LOAD_OF_ADDRESS(EXPR node, EXPR object, unsigned offset);
static struct Value near pascal GENERATE_POSTDEC(EXPR node);
static struct Value near pascal GENERATE_POSTINC(EXPR node);
static struct Value near pascal GENERATE_ADDRESS(EXPR object, int kind);
unsigned far pascal DEFAULT_SEGMENT(EXPR node);
static struct Value near pascal LOAD_INDIRECT(EXPR node, struct Value address);
static struct Value near pascal GENERATE_OPERATOR_37(EXPR node);
static struct Value near pascal GENERATE_MOVED_POINTER(EXPR node);
static void near pascal JOIN_EQUAL_FACTORS(EXPR node);

struct Value far pascal GENERATE_EXPRESSION(EXPR node, enum Flag want_value)
{
    unsigned number;                    /* of an operation or an operator */
    struct Value result;
    struct Value address;

    if (_SP < STACK_LIMIT)
        REPORT_FATAL(MSG_OUT_OF_MEMORY);
    result.low = result.high = 0;
    if (node->kind == TK_UNDEFINED)
        return result;
    if ((node->kind == TK_STRUCT || node->kind == TK_ARRAY) && (unsigned) TYPE_SIZE(node->type) <= 4)
        STRUCT_TO_INTEGER(node);
    else if (node->kind == TK_ENUM)
        node->kind = TK_INT;
    if (node->op >= EOP_ADD_ASSIGN && node->op <= EOP_XOR_ASSIGN) {
        if (node->left.expr->op == EOP_REGISTER) {
            unsigned number = SYMBOL_OFFSET(node->left.expr->left.symbol);

            if (number >= REG_ES && number <= REG_SS || number == 0xFFFF)
                node = EXPAND_COMPOUND_ASSIGN(node);
        } else if (node->left.expr->op == EOP_BITFIELD)
            return GENERATE_BITFIELD_OP_ASSIGN(node, want_value);
    }
    switch (node->op) {
    case EOP_CAST:
        if (node->kind == TK_VOID)
            return GENERATE_EXPRESSION(node->left.expr, want_value);
        break;
    case EOP_BITFIELD:
        return GENERATE_BITFIELD_LOAD(node);
    case EOP_POST_UPDATE:
        NEEDED_REGISTERS(node) = -1;
        break;
    /* a, b, c is a tree that leans to the left. It is turned round, so that the first one comes first without a call inside a
       call, and back again. */
    case EOP_COMMA:
        NEEDED_REGISTERS(node) = -1;
        if (node->left.expr->op == EOP_COMMA) {
            EXPR item = node->left.expr;
            EXPR top = node;
            EXPR before = node;
            EXPR next;
            EXPR other;

            for (;;) {
                next = item->left.expr;
                other = item->right.expr;
                item->right.expr = before;
                item->left.expr = other;
                before = item;
                if (next && next->op == EOP_COMMA)
                    item = next;
                else
                    break;
            }
            GENERATE_EXPRESSION(next, 1);
            node = before;
            do {
                NEEDED_REGISTERS(node) = -1;
                GENERATE_EXPRESSION(node->left.expr, 1);
                other = node->right.expr;
                node->right.expr = node->left.expr;
                node->left.expr = next;
                next = node;
                node = other;
            } while (node != top);
            NEEDED_REGISTERS(node) = -1;
            return GENERATE_EXPRESSION(node->right.expr, 1);
        }
        break;
    case 0x37:
        return GENERATE_OPERATOR_37(node);
    case EOP_DEREF: {
        EXPR pointer = node->left.expr;

        if (pointer->kind == TK_SEG_PTR) {
            address = GENERATE_EXPRESSION(pointer, 1);
            address.high = address.low;
            address.low = NEW_CONSTANT_OPERATION(OP_CONST_W, 0L);
            return LOAD_INDIRECT(node, address);
        }
        if (pointer->op == EOP_ADDR)
            return LOAD_OF_ADDRESS(node, pointer->left.expr, 0);
        if (pointer->op == EOP_ADD && pointer->kind != TK_HUGE_PTR && pointer->left.expr->op == EOP_ADDR &&
            pointer->right.expr->op == EOP_CONST && pointer->right.expr->left.number > 0)
            return LOAD_OF_ADDRESS(node, pointer->left.expr->left.expr, pointer->right.expr->left.number);
        address = GENERATE_MOVED_POINTER(pointer);
        if (!address.low)
            if (pointer->op == EOP_ADD && pointer->right.expr->op == EOP_CONST && pointer->kind == node->kind &&
                pointer->kind != TK_NEAR_PTR) {
                address = GENERATE_EXPRESSION(pointer->left.expr, 1);
                number = NEW_CONSTANT_OPERATION(OP_CONST_W, (unsigned) pointer->right.expr->left.number);
                OP_FLAGS(number * 2) |= COPF_DEAD;
            } else
                address = GENERATE_EXPRESSION(pointer, 1);
        return LOAD_INDIRECT(node, address);
    }
    case EOP_ASSIGN: {
        EXPR target = node->left.expr;

        if (node->kind == TK_STRUCT || node->kind == TK_ARRAY)
            return GENERATE_STRUCT_ASSIGN(node, want_value);
        if (target->op == EOP_BITFIELD)
            return GENERATE_BITFIELD_STORE(target, node->right.expr, want_value);
        if (KIND_FLAGS[node->kind] & KF_REAL) {
            EXPR source = node->right.expr;

            if (source->op == EOP_CAST) {
                EXPR inner = source->left.expr;

                if (KIND_FLAGS[inner->kind] & KF_REAL)
                    node->right.expr = inner;
            } else if ((source->op == EOP_REAL_CONST || source->op == EOP_PARAM || source->op == EOP_AUTO ||
                        source->op == EOP_SYMBOL) && node->kind == TK_FLOAT && want_value == FLAG_OFF) {
                /* a float is copied as a long */
                node->kind = node->left.expr->kind = source->kind = TK_LONG;
                if (source->op == EOP_REAL_CONST) {
                    byte value[10];

                    source->op = EOP_CONST;
                    RTL_MEMMOVE(value, REAL_VALUE(source), 10);
                    RTL_LDOUBLE_TO_FLOAT(value, REAL_VALUE(source));
                }
            }
        } else if (target->op == EOP_REGISTER && SYMBOL_OFFSET(target->left.symbol) == -1) {     /* _FLAGS */
            result = GENERATE_EXPRESSION(node->right.expr, 1);
            NEW_OPERATION(OP_PUSH_W, 0, result.low, 0);
            NEW_OPERATION(OP_POPF, 0, 0, 0);
            return result;
        }
        break;
    }
    case EOP_ADDR:
        if (KIND_FLAGS[node->left.expr->kind] & KF_REAL)
            CODE_OUTPUT_FLAGS |= CODEF_FLOAT_USED;
        return GENERATE_ADDRESS(node->left.expr, node->kind);
    case EOP_POSTINC:
        if (KIND_FLAGS[node->kind] & KF_REAL) {
            result.low = GEN_FLOAT_POSTINC_DEC(node, want_value);
            result.high = 0;
            return result;
        }
        if (node->left.expr->op == EOP_BITFIELD)
            return GENERATE_BITFIELD_INC_DEC(node, want_value);
        return GENERATE_POSTINC(node);
    case EOP_DIV:
    case EOP_MOD:
        if (node->kind != TK_LONG && node->kind != TK_ULONG)
            break;
        NEW_CONSTANT_OPERATION(OP_SPILL_REGS, (long) REGS_GENERAL);
        result = GENERATE_EXPRESSION(node->right.expr, 1);
        NEW_OPERATION(OP_PUSH_W, 0, result.high, 0);
        NEW_OPERATION(OP_PUSH_W, 0, result.low, 0);
        result = GENERATE_EXPRESSION(node->left.expr, 1);
        NEW_OPERATION(OP_PUSH_W, 0, result.high, 0);
        NEW_OPERATION(OP_PUSH_W, 0, result.low, 0);
        EMIT_OPERATOR_HELPER(node);
        NEW_CONSTANT_OPERATION(OP_ARGS_DROPPED, 8L);
        result.low = NEW_CONSTANT_OPERATION(OP_FROM_AX, 0L);
        result.high = NEW_CONSTANT_OPERATION(OP_FROM_DX, 0L);
        return result;
    case EOP_MUL:
        if (!(KIND_FLAGS[node->kind] & KF_REAL) && node->kind != TK_LONG && node->kind != TK_ULONG && node->kind != TK_CHAR &&
            node->kind != TK_UCHAR) {
            if (node->left.expr->op == EOP_MUL && node->left.expr->left.expr->op == EOP_MUL)
                JOIN_EQUAL_FACTORS(node);
            if (node->right.expr->op == EOP_CONST) {
                struct Value value;
                long factor = node->right.expr->left.number;

                if (OPTIMIZE_SPEED && factor == 3) {
                    EXPR left = node->left.expr;

                    value = GENERATE_EXPRESSION(left, 1);
                    if (left->op == EOP_SYMBOL || left->op == EOP_PARAM || left->op == EOP_AUTO || left->op == EOP_REGISTER) {
                        result.low = NEW_OPERATION(OP_SHL_W, 0, value.low, NEW_CONSTANT_OPERATION(OP_CONST_B, 1L));
                        value = GENERATE_EXPRESSION(left, 1);
                        result.low = NEW_OPERATION(OP_ADD_W, 0, result.low, value.low);
                    } else {
                        result.low = NEW_OPERATION(OP_COPY_W, 0, value.low, 0);
                        result.low = NEW_OPERATION(OP_SHL_W, 0, result.low, NEW_CONSTANT_OPERATION(OP_CONST_B, 1L));
                        result.low = NEW_OPERATION(OP_ADD_W, 0, result.low, value.low);
                        OP_FLAGS(value.low * 2) |= COPF_COPIED;
                    }
                    result.high = 0;
                    return result;
                }
                if (TARGET_CPU && !OPTIMIZE_SPEED && factor >= -0x10000L && factor < 0x10000L) {
                    value = GENERATE_EXPRESSION(node->left.expr, 1);
                    result.low = NEW_OPERATION(OP_IMUL_W_CONST, 0, value.low, NEW_CONSTANT_OPERATION(OP_CONST_W, factor));
                    result.high = 0;
                    return result;
                }
            }
        }
        break;
    case EOP_POSTDEC:
        if (KIND_FLAGS[node->kind] & KF_REAL) {
            result.low = GEN_FLOAT_POSTINC_DEC(node, want_value);
            result.high = 0;
            return result;
        }
        if (node->left.expr->op == EOP_BITFIELD)
            return GENERATE_BITFIELD_INC_DEC(node, want_value);
        return GENERATE_POSTDEC(node);
    case EOP_DIV_ASSIGN:
    case EOP_MOD_ASSIGN:
        if (node->kind >= TK_SHORT && node->kind <= TK_UINT) {
            node = EXPAND_COMPOUND_ASSIGN(node);
            break;
        }
        /* fall through */
    case EOP_MUL_ASSIGN:
    case EOP_SHL_ASSIGN:
    case EOP_SHR_ASSIGN:
        if (KIND_FLAGS[node->kind] & KF_REAL && (node->left.expr->op > EOP_ELLIPSIS || want_value))
            node = EXPAND_COMPOUND_ASSIGN(node);
        else if (node->kind == TK_LONG || node->kind == TK_ULONG)
            node = EXPAND_COMPOUND_ASSIGN(node);
        break;
    case EOP_ADD_ASSIGN:
    case EOP_SUB_ASSIGN:
        if (KIND_FLAGS[node->kind] & KF_REAL && (node->left.expr->op > EOP_ELLIPSIS || want_value))
            node = EXPAND_COMPOUND_ASSIGN(node);
        else if (!HUGE_POINTER_CALLS && node->kind == TK_HUGE_PTR)
            node->left.expr = MAKE_ADDRESS_NODE(node->left.expr->type, node->left.expr, 1);
        break;
    case EOP_SHL:
    case EOP_SHR:
        if (node->kind != TK_LONG && node->kind != TK_ULONG)
            break;
        if (node->right.expr->op != EOP_CONST)
            break;
        if (node->right.expr->left.number > 0xFFFFL)
            break;
        {
            struct Value value;
            register unsigned shift;
            unsigned count = node->right.expr->left.number;

            if (count != 16 && count != 1)
                break;
            value = GENERATE_EXPRESSION(node->left.expr, 1);
            if (count == 16) {
                if (node->op == EOP_SHL) {
                    result.high = value.low;
                    result.low = NEW_CONSTANT_OPERATION(OP_CONST_W, 0L);
                } else if (node->kind == TK_ULONG) {
                    result.low = value.high;
                    result.high = NEW_CONSTANT_OPERATION(OP_CONST_W, 0L);
                } else {
                    result.low = NEW_OPERATION(OP_CWD, 0, value.high, 0);
                    result.high = NEW_CONSTANT_OPERATION(OP_FROM_DX, 0L);
                }
            } else {
                shift = NEW_CONSTANT_OPERATION(OP_CONST_B, count);
                if (node->op == EOP_SHL) {
                    result.low = NEW_OPERATION(OP_SHL_W, COPF_PAIR_FIRST, value.low, shift);
                    result.high = NEW_OPERATION(OP_RCL_W, COPF_PAIR_SECOND, value.high, shift);
                } else {
                    result.high = NEW_OPERATION(node->kind == TK_ULONG ? OP_SHR_W : OP_SAR_W, 0, value.high, shift);
                    result.low = NEW_OPERATION(OP_RCR_W, 0, value.low, shift);
                }
            }
            return result;
        }
    case EOP_CALL:
        return GENERATE_CALL(node, want_value);
    case EOP_NOT:
        number = node->left.expr->op;
        if (number != EOP_OROR && number != EOP_ANDAND && node->left.expr->kind <= TK_UINT)
            break;
        /* fall through */
    case EOP_EQ:
    case EOP_NE:
    case EOP_GT:
    case EOP_LT:
    case EOP_GE:
    case EOP_LE:
    case EOP_ANDAND:
    case EOP_OROR: {                    /* as condition ? 1 : 0 */
        EXPR one = MAKE_INT_CONSTANT(TYPE_OF_KIND(TK_INT), 1L);
        EXPR other = MAKE_INT_CONSTANT(TYPE_OF_KIND(TK_INT), 0L);

        other = MAKE_NODE(EOP_COLON, one->type, one, other);
        node = MAKE_NODE(EOP_QUESTION, one->type, node, other);
    }
        /* fall through */
    case EOP_QUESTION: {
        struct Value first_value, second_value;
        EXPR first = node->right.expr->left.expr;
        int kind = first->kind;
        EXPR second = node->right.expr->right.expr;
        unsigned end, other;
        register unsigned chain = CURRENT_BLOCK;
        register unsigned block;

        end = NEW_LABEL();
        other = NEW_LABEL();
        NEW_CONSTANT_OPERATION(OP_SPILL_REGS, (long) REGS_CALL);
        BLOCK(chain, count) = NEXT_OPERATION - BLOCK(chain, first);
        block = NEW_BRANCH_BLOCK(0, node->left.expr, other, 0, 0, 0, 0);
        JOIN_BLOCK_CHAINS(chain, block);
        CURRENT_BLOCK = block = NEW_BLOCK();
        if (kind != TK_VOID) {
            first_value = GENERATE_EXPRESSION(first, 1);
            first_value.low = NEW_OPERATION(OP_SELECT, 0, first_value.low, 0);
            if (first_value.high)
                first_value.high = NEW_OPERATION(OP_SELECT, 0, first_value.high, 0);
        } else
            GENERATE_EXPRESSION(first, 0);
        BLOCK(CURRENT_BLOCK, count) = NEXT_OPERATION - BLOCK(CURRENT_BLOCK, first);
        JOIN_BLOCK_CHAINS(chain, block);
        if (kind != TK_VOID || second->op != EOP_CONST)
            JOIN_BLOCK_CHAINS(chain, NEW_JUMP_BLOCK(end, 0, 0, 0, 0));
        JOIN_BLOCK_CHAINS(chain, other);
        CURRENT_BLOCK = block = NEW_BLOCK();
        if (kind != TK_VOID) {
            second_value = GENERATE_EXPRESSION(second, 1);
            second_value.low = NEW_OPERATION(OP_SELECT, 0, second_value.low, first_value.low);
            if (second_value.high)
                second_value.high = NEW_OPERATION(OP_SELECT, 0, second_value.high, first_value.high);
        } else if (second->op != EOP_CONST)
            GENERATE_EXPRESSION(second, 0);
        BLOCK(CURRENT_BLOCK, count) = NEXT_OPERATION - BLOCK(CURRENT_BLOCK, first);
        JOIN_BLOCK_CHAINS(chain, block);
        JOIN_BLOCK_CHAINS(chain, end);
        CURRENT_BLOCK = block = NEW_BLOCK();
        JOIN_BLOCK_CHAINS(chain, block);
        if (kind != TK_VOID) {
            result.low = NEW_OPERATION(OP_SEQUENCE, 0, first_value.low, second_value.low);
            if (first_value.high)
                result.high = NEW_OPERATION(OP_SEQUENCE, 0, first_value.high, second_value.high);
        }
        return result;
    }
    }
    if ((node->op == EOP_DIV || node->op == EOP_MOD) && (node->kind == TK_LONG || node->kind == TK_ULONG))
        NEW_CONSTANT_OPERATION(OP_SPILL_REGS, (long) REGS_GENERAL);
    return GENERATE_OPERATOR(node);
}

/* the value of a return statement, in AX, DX:AX or on the stack of the 8087 */
void far pascal GENERATE_RETURN_VALUE(EXPR node)
{
    struct Value value;

    value = GENERATE_EXPRESSION(COUNT_NEEDED_REGISTERS(node), 1);
    switch (node->kind) {
    default:
        NEW_OPERATION(OP_TO_AX_DX, 0, value.low, 0);
        break;
    case TK_LONG:
    case TK_ULONG:
    case TK_FAR_PTR:
    case TK_HUGE_PTR:
        NEW_OPERATION(OP_TO_AX_DX, 0, value.low, value.high);
        break;
    case TK_FLOAT:
    case TK_DOUBLE:
    case TK_LDOUBLE:
        NEW_OPERATION(OP_TO_FPU_TOP, 0, value.low, 0);
        break;
    }
}

/* sets the flags as a comparison of an expression with 0 does */
void far pascal EMIT_TEST_ZERO(EXPR node)
{
    EXPR left, right;
    struct Value first, second;
    unsigned zero;
    int op;

    node = COUNT_NEEDED_REGISTERS(node);
    switch (node->kind) {
    case TK_LONG:
    case TK_ULONG:
    case TK_FAR_PTR:
    case TK_HUGE_PTR:
        first = GENERATE_EXPRESSION(node, 1);
        NEW_OPERATION(OP_OR_W, 0, first.low, first.high);
        break;
    case TK_SHORT:
    case TK_USHORT:
    case TK_INT:
    case TK_UINT:
    case TK_NEAR_PTR:
    case TK_SEG_PTR:
        op = node->op;
        if (op == EOP_AND) {
            right = node->right.expr;
            left = node->left.expr;
            if (NEEDED_REGISTERS(node) > 0) {
                first = GENERATE_EXPRESSION(right, 1);
                second = GENERATE_EXPRESSION(left, 1);
            } else {
                first = GENERATE_EXPRESSION(left, 1);
                second = GENERATE_EXPRESSION(right, 1);
            }
            NEW_OPERATION(OP_TEST_W, 0, first.low, second.low);
        } else if (!RESULT_SETS_FLAGS(node)) {
            first = GENERATE_EXPRESSION(node, 1);
            zero = NEW_CONSTANT_OPERATION(OP_CONST_W, 0L);
            NEW_OPERATION(OP_CMP_W, 0, first.low, zero);
        } else
            GENERATE_EXPRESSION(node, 1);
        break;
    case TK_CHAR:
    case TK_UCHAR:
        op = node->op;
        if (op == EOP_AND) {
            right = node->right.expr;
            left = node->left.expr;
            if (NEEDED_REGISTERS(node) > 0) {
                first = GENERATE_EXPRESSION(right, 1);
                second = GENERATE_EXPRESSION(left, 1);
            } else {
                first = GENERATE_EXPRESSION(left, 1);
                second = GENERATE_EXPRESSION(right, 1);
            }
            NEW_OPERATION(OP_TEST_B, 0, first.low, second.low);
        } else if (!RESULT_SETS_FLAGS(node)) {
            first = GENERATE_EXPRESSION(node, 1);
            zero = NEW_CONSTANT_OPERATION(OP_CONST_B, 0L);
            NEW_OPERATION(OP_CMP_B, 0, first.low, zero);
        } else
            GENERATE_EXPRESSION(node, 1);
        break;
    case TK_FLOAT:
    case TK_DOUBLE:
    case TK_LDOUBLE:
        first = GENERATE_EXPRESSION(node, 1);
        GEN_FPU_COMPARE(first.low, NEW_OPERATION(OP_FLDZ, 0, 0, 0));
        break;
    }
}

/* the register with the segment of a pointer's mode, PM_... */
signed char far pascal SEGMENT_REGISTER_CODE(int segment)
{
    switch (segment) {
    case PM_CODE:
        return REG_CS;
    case PM_DATA:
        return REG_DS;
    case PM_EXTRA:
        return REG_ES;
    case PM_STACK:
        return REG_SS;
    default:
        return REG_NONE;
    }
}

#define GENERATE_BOTH() \
    if (NEEDED_REGISTERS(node) < 0) { \
        first = GENERATE_EXPRESSION(left, 1); \
        second = GENERATE_EXPRESSION(right, 1); \
    } else { \
        second = GENERATE_EXPRESSION(right, 1); \
        first = GENERATE_EXPRESSION(left, 1); \
    }
#define IS_ZERO(node)   ((node)->op == EOP_CONST && !(node)->left.number)

/* ends the block with a jump to 'target' if the comparison is true. Longs take a block or two more. */
void far pascal EMIT_COMPARE(EXPR node, unsigned target)
{
    EXPR left, right;
    struct Value first, second;
    unsigned chain, low_part;
    int op, kind;
    register unsigned jump;             /* first the operator */
    register unsigned block;

    node = COUNT_NEEDED_REGISTERS(node);
    jump = node->op;
    left = node->left.expr;
    right = node->right.expr;
    if (!IS_IMMEDIATE(right) && (IS_IMMEDIATE(left) || NEEDED_REGISTERS(node) > 0 && left->op != EOP_REGISTER)) {
        EXPR swap = left;

        left = right;
        right = swap;
        jump = SWAP_COMPARISON(jump);
        NEEDED_REGISTERS(node) = -NEEDED_REGISTERS(node);
    }
    op = jump;
    kind = left->kind;
    jump = COMPARISON_JUMP(jump, kind);
    chain = CURRENT_BLOCK;
    switch (left->kind) {
    case TK_LONG:
    case TK_ULONG:
    case TK_FAR_PTR:
        if (right->op == EOP_CONST && (jump == JUMP_JE || jump == JUMP_JNE) && !right->left.number) {
            EMIT_TEST_ZERO(left);
            break;
        }
        GENERATE_BOTH()
        low_part = NEW_LABEL();
        NEW_OPERATION(OP_CMP_W, 0, first.high, second.high);
        BLOCK(CURRENT_BLOCK, flags) |= BLOCKF_VALUES_PENDING;
        switch (op) {
        case EOP_GT:
        case EOP_LT:
            SET_BLOCK_JUMP(jump, target);
            CURRENT_BLOCK = block = NEW_BLOCK();
            SET_BLOCK_JUMP(JUMP_JNE, low_part);
            JOIN_BLOCK_CHAINS(chain, block);
            break;
        case EOP_EQ:
            SET_BLOCK_JUMP(JUMP_JNE, low_part);
            break;
        case EOP_NE:
            SET_BLOCK_JUMP(jump, target);
            break;
        case EOP_LE:
            SET_BLOCK_JUMP(COMPARISON_JUMP(EOP_LT, kind), target);
            CURRENT_BLOCK = block = NEW_BLOCK();
            SET_BLOCK_JUMP(COMPARISON_JUMP(EOP_GT, kind), low_part);
            JOIN_BLOCK_CHAINS(chain, block);
            break;
        case EOP_GE:
            SET_BLOCK_JUMP(COMPARISON_JUMP(EOP_GT, kind), target);
            CURRENT_BLOCK = block = NEW_BLOCK();
            SET_BLOCK_JUMP(COMPARISON_JUMP(EOP_LT, kind), low_part);
            JOIN_BLOCK_CHAINS(chain, block);
            break;
        }
        CURRENT_BLOCK = block = NEW_BLOCK();
        NEW_OPERATION(OP_CMP_W, 0, first.low, second.low);
        SET_BLOCK_JUMP(COMPARISON_JUMP(op, TK_UINT), target);
        JOIN_BLOCK_CHAINS(block, low_part);
        JOIN_BLOCK_CHAINS(chain, block);
        return;
    case TK_SHORT:
    case TK_USHORT:
    case TK_INT:
    case TK_UINT:
    case TK_NEAR_PTR:
    case TK_SEG_PTR:
        if (IS_ZERO(right)) {
            if (left->op == EOP_AND && left->left.expr->op == EOP_REGISTER && left->left.expr->right.offset == -1)
                jump = FLAG_TEST_JUMP(jump, left);
            else
                EMIT_TEST_ZERO(left);
            break;
        }
        GENERATE_BOTH()
        NEW_OPERATION(OP_CMP_W, 0, first.low, second.low);
        break;
    case TK_CHAR:
    case TK_UCHAR:
        if (IS_ZERO(right)) {
            EMIT_TEST_ZERO(left);
            break;
        }
        GENERATE_BOTH()
        NEW_OPERATION(OP_CMP_B, 0, first.low, second.low);
        break;
    case TK_FLOAT:
    case TK_DOUBLE:
    case TK_LDOUBLE:
        GEN_FPU_COMPARE(GENERATE_EXPRESSION(left, 1).low, GENERATE_EXPRESSION(right, 1).low);
        break;
    case TK_HUGE_PTR:
        if (abs(NEEDED_REGISTERS(left)) > abs(NEEDED_REGISTERS(right))) {
            first = GENERATE_EXPRESSION(left, 1);
            second = GENERATE_EXPRESSION(right, 1);
            NEW_OPERATION(OP_TO_AX_DX, 0, first.low, first.high);
            NEW_OPERATION(OP_TO_BX_CX, 0, second.low, second.high);
        } else {
            second = GENERATE_EXPRESSION(right, 1);
            first = GENERATE_EXPRESSION(left, 1);
            NEW_OPERATION(OP_TO_BX_CX, 0, second.low, second.high);
            NEW_OPERATION(OP_TO_AX_DX, 0, first.low, first.high);
        }
        EMIT_HELPER_CALL("pcmp@", REGS_GENERAL);
        break;
    }
    BLOCK(CURRENT_BLOCK, count) = NEXT_OPERATION - BLOCK(CURRENT_BLOCK, first);
    BLOCK(CURRENT_BLOCK, jump) = jump;
    BLOCK(CURRENT_BLOCK, target) = target;
}

/* ends the block in work with a jump */
static unsigned near pascal SET_BLOCK_JUMP(unsigned jump, unsigned target)
{
    BLOCK(CURRENT_BLOCK, count) = NEXT_OPERATION - BLOCK(CURRENT_BLOCK, first);
    BLOCK(CURRENT_BLOCK, jump) = jump;
    BLOCK(CURRENT_BLOCK, target) = target;
    return CURRENT_BLOCK;
}

/* (_FLAGS & number) == 0 or != 0: the jump for it. When a jump tests that flag nothing else is needed. */
static unsigned near pascal FLAG_TEST_JUMP(register unsigned jump, EXPR node)
{
    EXPR mask;

    if (jump != JUMP_JE && jump != JUMP_JNE) {
        EMIT_TEST_ZERO(node);
        return jump;
    }
    mask = node->right.expr;
    if (mask->op != EOP_CONST) {
        EMIT_TEST_ZERO(node);
        return jump;
    }
    {
        int bit = POWER_OF_TWO(mask->left.number);

        if (bit < 0) {
            EMIT_TEST_ZERO(node);
            return jump;
        }
        switch (bit) {
        case 0:
            return jump == JUMP_JE ? JUMP_JNC : JUMP_JC;
        case 2:
            return jump == JUMP_JE ? JUMP_JNP : JUMP_JP;
        case 6:
            return jump == JUMP_JE ? JUMP_JNE : JUMP_JE;
        case 7:
            return jump == JUMP_JE ? JUMP_JNS : JUMP_JS;
        case 11:
            return jump == JUMP_JE ? JUMP_JNO : JUMP_JO;
        }
    }
    EMIT_TEST_ZERO(node);
    return jump;
}

/* whether the last instruction of an expression leaves the zero flag as a comparison of its value with 0 does */
static int near pascal RESULT_SETS_FLAGS(EXPR node)
{
    if (KIND_FLAGS[node->kind] & KF_UNSIGNED)
        return 0;
    switch (node->op) {
    case EOP_ADD:
    case EOP_SUB:
        if (node->right.expr->op == EOP_CONST && node->right.expr->left.number == 1)
            return 4;
        /* fall through */
    case EOP_OR:
    case EOP_XOR:
        return 2;
    case EOP_ADD_ASSIGN:
    case EOP_SUB_ASSIGN:
        if (node->right.expr->op == EOP_CONST && node->right.expr->left.number == 1)
            return 3;
        /* fall through */
    case EOP_AND_ASSIGN:
    case EOP_OR_ASSIGN:
    case EOP_XOR_ASSIGN:
        return 1;
    }
    return 0;
}

/* 1 for a constant, 3 for the address of a name, 0 for anything else */
static int near pascal IS_IMMEDIATE(EXPR node)
{
    while (node->op == EOP_CAST)
        node = node->left.expr;
    if (node->op == EOP_CONST)
        return 1;
    if (node->op != EOP_ADDR)
        return 0;
    if (node->left.expr->op == EOP_SYMBOL)
        return 3;
    return 0;
}

/* the jump when a comparison of operands of this kind is true */
static int near pascal COMPARISON_JUMP(int op, int kind)
{
    switch (kind) {
    case TK_CHAR:
    case TK_SHORT:
    case TK_INT:
    case TK_LONG:
    case TK_ENUM:
        return SIGNED_JUMPS[op - EOP_EQ];
    default:
        return UNSIGNED_JUMPS[op - EOP_EQ];
    }
}

/* the start of a function: notes whether its code segment has the usual name, and makes the check that the stack is large
   enough. 'overflow@' ends the program. */
void far pascal GENERATE_STACK_CHECK(void)
{
    unsigned segment = FIND_SEGMENT(CODE_FUNCTION.segment);
    unsigned overflow, block;
    unsigned other;
    unsigned jump;
    SYMBOL limit;
    unsigned done;
    register unsigned operation;
    register unsigned call;

    if (!STRING_COMPARE(SEGMENT(segment, name), "_TEXT"))
        CODEGEN_FLAGS |= CGF_DEFAULT_CODE;
    if (WINDOWS_MODE || OPTION_STACK_CHECK == 0 || CODE_FUNCTION.convention == CALL_KIND_INTERRUPT)
        return;
    done = NEW_LABEL();
    if (CODE_FUNCTION.locals_size > 200) {
        overflow = NEW_LABEL();
        CURRENT_BLOCK = block = NEW_BLOCK();
        operation = NEW_OPERATION(OP_REG_W, 0, REG_BP, 0);
        other = NEW_OPERATION(OP_REG_W, 0, REG_SP, 0);
        NEW_OPERATION(OP_CMP_W, 0, operation, other);
        SET_BLOCK_JUMP(JUMP_JA, overflow);
        APPEND_BLOCK_CHAIN(FUNCTION_NUMBER, block, 1);
    }
    CURRENT_BLOCK = block = NEW_BLOCK();
    if (MEMORY_MODEL == MODEL_HUGE) {
        limit = DECLARE_NAMED_GLOBAL("_stklen", 0);
        operation = NEW_VARIABLE_OPERATION(OP_VAR_ADDRESS, limit, 0, 0x10);
        other = NEW_VARIABLE_OPERATION(OP_VAR_SEGMENT, limit, 0, 0x10);
        operation = NEW_OPERATION(OP_MEM_W, 0, operation, other);
        jump = JUMP_JA;
    } else if (SS_EQUALS_DS) {
        jump = JUMP_JB;
        limit = DECLARE_NAMED_GLOBAL("__brklvl", 0);
        operation = NEW_VARIABLE_OPERATION(OP_VAR_W, limit, 0, 0);
    } else {
        if (MEMORY_MODEL == MODEL_LARGE || MEMORY_MODEL == MODEL_COMPACT) {
            jump = JUMP_JA;
            limit = DECLARE_NAMED_GLOBAL("_stklen", 0);
        } else {
            jump = JUMP_JB;
            limit = DECLARE_NAMED_GLOBAL("__brklvl", 0);
        }
        operation = NEW_VARIABLE_OPERATION(OP_VAR_W, limit, 0, 0);
    }
    other = NEW_OPERATION(OP_REG_W, 0, REG_SP, 0);
    NEW_OPERATION(OP_CMP_W, 0, operation, other);
    SET_BLOCK_JUMP(jump, done);
    APPEND_BLOCK_CHAIN(FUNCTION_NUMBER, block, 1);
    if (CODE_FUNCTION.locals_size > 200)
        APPEND_BLOCK_CHAIN(FUNCTION_NUMBER, overflow, 1);
    call = NEW_BLOCK();
    EMIT_HELPER_CALL("overflow@", 0);
    BLOCK(call, count) = NEXT_OPERATION - BLOCK(call, first);
    APPEND_BLOCK_CHAIN(FUNCTION_NUMBER, call, 1);
    APPEND_BLOCK_CHAIN(FUNCTION_NUMBER, done, 1);
}

/* a structure as an argument. One of 1, 2 or 4 bytes becomes an integer, and the caller must push it: then the result is 1. */
int far pascal PUSH_STRUCT_VALUE(EXPR node)
{
    register unsigned size;
    struct Value address;

    size = TYPE_SIZE(node->type);
    if (size == 4 || size == 2 || size == 1) {
        STRUCT_TO_INTEGER(node);
        return 1;
    }
    address = GENERATE_EXPRESSION(node, 1);
    NEW_OPERATION(OP_TO_AX_DX, 0, address.low, address.high);
    if (size & 1)
        size++;
    NEW_OPERATION(OP_TO_BX_CX, 0, 0, NEW_CONSTANT_OPERATION(OP_CONST_W, size));
    EMIT_HELPER_CALL("spush@", REGS_BX_CX_ES);
    NEW_CONSTANT_OPERATION(OP_ARGS_DROPPED, -size);
    return 0;
}

/* an address that can be computed again without harm: a name with constants around it. The length of a
   string constant is one, too: that is a constant. */
int far pascal IS_SIMPLE_ADDRESS(EXPR node)
{
    int simple;

    switch (node->op) {
    case EOP_SYMBOL:
    case EOP_CONST:
    case EOP_PARAM:
    case EOP_AUTO:
        return 1;
    case EOP_DEREF:
    case EOP_CAST:
        return IS_SIMPLE_ADDRESS(node->left.expr);
    case EOP_ADD:
        simple = IS_SIMPLE_ADDRESS(node->left.expr);
        if (simple)
            return IS_SIMPLE_ADDRESS(node->right.expr);
        /* fall through */
    case EOP_CALL:
        if (SYMBOL_CLASS(node->left.expr->left.symbol) == SC_INTRINSIC)
            return SYMBOL_OFFSET(node->left.expr->left.symbol) == INTRINSIC_STRLEN && IS_STRING_CONSTANT(node->right.expr);
        return 0;
    }
    return 0;
}

/* whether the code of an expression loads a segment register (or calls a function) */
int far pascal NEEDS_OTHER_SEGMENT(EXPR node)
{
    int needed;

    if (node->op == EOP_CALL)
        return 1;
    if (node->op > EOP_ELLIPSIS && node->op <= EOP_FAR_ADDR) {
        needed = NEEDS_OTHER_SEGMENT(node->left.expr);
        if (needed)
            return 1;
        else
            return NEEDS_OTHER_SEGMENT(node->right.expr);
    } else if (node->op == EOP_CAST)
        return NEEDS_OTHER_SEGMENT(node->left.expr);
    else if (node->op > EOP_FAR_ADDR && node->op <= EOP_ADDR) {
        if (node->op == EOP_DEREF) {
            if (node->kind == TK_FAR_PTR && (node->left.expr->kind == TK_FAR_PTR || node->left.expr->op == TK_HUGE_PTR ||
                                             node->left.expr->op == TK_SEG_PTR))
                return 1;
            if (node->left.expr->kind == TK_FAR_PTR || node->left.expr->op == TK_HUGE_PTR || node->left.expr->op == TK_SEG_PTR)
                return node->left.expr->op != EOP_SYMBOL;
        }
        return NEEDS_OTHER_SEGMENT(node->left.expr);
    }
    needed = node->kind == TK_FAR_PTR || node->kind == TK_HUGE_PTR || node->kind == TK_SEG_PTR;
    return needed && (node->op == EOP_AUTO || node->op == EOP_PARAM);
}

/* copies a structure: with the helper, or for speed with MOVSW or word by word */
struct Value far pascal GENERATE_STRUCT_ASSIGN(EXPR node, int want_value)
{
    EXPR target = node->left.expr;
    EXPR source = node->right.expr;
    unsigned size;
    struct Value to, from;
    int is_array;
    int simple, call_first;

    size = TYPE_SIZE(target->type);
    is_array = source->kind == TK_ARRAY;
    simple = IS_SIMPLE_ADDRESS(target);
    call_first = want_value && !simple;
    target->kind = TK_STRUCT;
    source->kind = TK_STRUCT;
    if (!OPTIMIZE_SPEED || size > 128 || NEEDS_OTHER_SEGMENT(source) || call_first) {
        NEW_CONSTANT_OPERATION(OP_SPILL_REGS, (long) REGS_CALL);
        to = GENERATE_EXPRESSION(target, 1);
        if (call_first) {
            NEW_OPERATION(OP_TO_DX, 0, to.high, 0);
            NEW_OPERATION(OP_TO_AX, 0, to.low, 0);
            if (IS_SIMPLE_ADDRESS(source)) {
                to.high = NEW_OPERATION(OP_REG_W, 0, REG_DX, 0);
                to.low = NEW_OPERATION(OP_REG_W, 0, REG_AX, 0);
            } else {
                NEW_OPERATION(OP_PUSH_W, 0, to.high, 0);
                NEW_OPERATION(OP_PUSH_W, 0, to.low, 0);
            }
        }
        NEW_OPERATION(OP_PUSH_W, 0, to.high, 0);
        NEW_OPERATION(OP_PUSH_W, 0, to.low, 0);
        from = GENERATE_EXPRESSION(source, 1);
        NEW_OPERATION(OP_PUSH_W, 0, from.high, 0);
        NEW_OPERATION(OP_PUSH_W, 0, from.low, 0);
        NEW_OPERATION(OP_TO_BX_CX, 0, 0, NEW_CONSTANT_OPERATION(OP_CONST_W, size));
        EMIT_HELPER_CALL("scopy@", REGS_CX_ES);
        NEW_CONSTANT_OPERATION(OP_ARGS_DROPPED, 8L);
        if (want_value) {
            if (simple)
                to = GENERATE_EXPRESSION(target, 1);
            else if (IS_SIMPLE_ADDRESS(source)) {
                to.high = NEW_OPERATION(OP_REG_W, 0, REG_DX, 0);
                to.low = NEW_OPERATION(OP_REG_W, 0, REG_AX, 0);
            } else {
                to.low = NEW_OPERATION(OP_POP, 0, NEW_OPERATION(OP_REG_W, 0, REG_AX, 0), 0);
                to.high = NEW_OPERATION(OP_POP, 0, NEW_OPERATION(OP_REG_W, 0, REG_DX, 0), 0);
            }
        } else
            to.high = 0, to.low = 0;
        return to;
    } else {
        unsigned words = size & 1 ? size - 1 : size;
        register unsigned offset = 0;
        struct Value moved;             /* high: what is read, low: where it goes */

        if (words <= 8 && IS_SIMPLE_ADDRESS(target) && IS_SIMPLE_ADDRESS(source)) {
            while (offset < words) {
                register unsigned address;

                to = GENERATE_EXPRESSION(target, 1);
                from = GENERATE_EXPRESSION(source, 1);
                address = NEW_OPERATION(OP_ADD_W, 0, from.low, NEW_CONSTANT_OPERATION(OP_CONST_W, offset));
                moved.high = NEW_OPERATION(OP_MEM_W, 0, address, from.high);
                address = NEW_OPERATION(OP_ADD_W, 0, to.low, NEW_CONSTANT_OPERATION(OP_CONST_W, offset));
                moved.low = NEW_OPERATION(OP_MEM_W, 0, address, to.high);
                NEW_OPERATION(OP_MOV_W, COPF_ASSIGN, moved.low, moved.high);
                offset += 2;
            }
            if (size & 1) {
                register unsigned address;

                address = NEW_OPERATION(OP_ADD_W, 0, from.low, NEW_CONSTANT_OPERATION(OP_CONST_W, size - 1));
                moved.high = NEW_OPERATION(OP_MEM_B, 0, address, from.high);
                address = NEW_OPERATION(OP_ADD_W, 0, to.low, NEW_CONSTANT_OPERATION(OP_CONST_W, size - 1));
                moved.low = NEW_OPERATION(OP_MEM_B, 0, address, to.high);
                NEW_OPERATION(OP_MOV_B, COPF_ASSIGN, moved.low, moved.high);
            }
        } else {
            int pushed;

            from = GENERATE_EXPRESSION(source, 1);
            to = GENERATE_EXPRESSION(target, 1);
            LOAD_DESTINATION(to);
            pushed = LOAD_SOURCE(from);
            EMIT_STRING_MOVE(OP_MOVSB, LOAD_COUNT(NEW_CONSTANT_OPERATION(OP_CONST_W, size)));
            if (pushed)
                NEW_OPERATION(OP_POP, 0, NEW_OPERATION(OP_REG_W, 0, REG_DS, 0), 0);
        }
        if (want_value)
            to = GENERATE_EXPRESSION(target, 1);
        else
            to.high = 0, to.low = 0;
        if (is_array) {
            target->kind = TK_ARRAY;
            source->kind = TK_ARRAY;
        }
        return to;
    }
}

/* makes an integer of a structure of 1, 2 or 4 bytes, also on both sides of an assignment */
static void near pascal STRUCT_TO_INTEGER(EXPR node)
{
    register int kind;
    unsigned size;

    size = TYPE_SIZE(node->type);
    if (size == 1)
        kind = TK_UCHAR;
    else if (size == 2)
        kind = TK_UINT;
    else if (size == 4)
        kind = TK_ULONG;
    else
        return;
    node->type = TYPE_OF_KIND(kind);
    node->kind = kind;
    if (node->op == 0x3A)
        node->op = EOP_ASSIGN;
    if (node->op == EOP_ASSIGN) {
        STRUCT_TO_INTEGER(node->left.expr);
        STRUCT_TO_INTEGER(node->right.expr);
    }
}

/* a call of a helper in the library: near when the code has the usual segment, otherwise far. 'registers' is the set of those
   that it changes. */
void far pascal EMIT_HELPER_CALL(char near *name, register unsigned registers)
{
    SYMBOL helper;
    char full_name[32];

    if (MEMORY_MODEL == MODEL_TINY || CODEGEN_FLAGS & CGF_DEFAULT_CODE)
        STRING_COPY(full_name, "N_");
    else
        STRING_COPY(full_name, "F_");
    STRING_APPEND(full_name, name);
    helper = DECLARE_NAMED_GLOBAL((char near *) full_name, 1);
    if (CODEGEN_FLAGS & CGF_DEFAULT_CODE)
        NEW_VARIABLE_OPERATION(OP_CALL_NEAR, helper, registers, 0x10);
    else
        NEW_VARIABLE_OPERATION(OP_CALL_FAR, helper, registers, 0x10);
}

/* the helper for an operator with longs */
void far pascal EMIT_OPERATOR_HELPER(EXPR node)
{
    EMIT_HELPER_CALL(OPERATOR_HELPERS[node->op - EOP_MUL][node->kind - TK_LONG], REGS_GENERAL);
}

/* *(type *) (&object + offset). An object of 1, 2 or 4 bytes is the value of a function in DX:AX, and the part is taken from the
   registers (probably). */
static struct Value near pascal LOAD_OF_ADDRESS(EXPR node, EXPR object, unsigned offset)
{
    struct Value value;
    unsigned size;

    size = TYPE_SIZE(object->type);
    if (node->left.expr->kind == TK_HUGE_PTR)
        value = GENERATE_EXPRESSION(node->left.expr, 1);
    else
        value = GENERATE_EXPRESSION(object, 1);
    if (size == 3 || size > 4) {
        if (offset)
            value.low = NEW_OPERATION(OP_ADD_W, 0, value.low, NEW_CONSTANT_OPERATION(OP_CONST_W, offset));
        return LOAD_INDIRECT(node, value);
    }
    switch (node->kind) {
    case TK_FLOAT:
        NEW_OPERATION(OP_MOV_W, COPF_ASSIGN, FLOAT_TEMP_NODE(TK_SHORT, 0), NEW_OPERATION(OP_REG_W, 0, REG_AX, 0));
        NEW_OPERATION(OP_MOV_W, COPF_ASSIGN, FLOAT_TEMP_NODE(TK_SHORT, 2), NEW_OPERATION(OP_REG_W, 0, REG_DX, 0));
        value.low = NEW_OPERATION(OP_FLD_FLT, 0, 0, FLOAT_TEMP_NODE(TK_LONG, 0));
        value.high = 0;
        break;
    case TK_SHORT:
    case TK_USHORT:
    case TK_INT:
    case TK_UINT:
    case TK_NEAR_PTR:
    case TK_SEG_PTR:
        switch (offset) {
        case 1:
            NEW_OPERATION(OP_MOV_B, COPF_ASSIGN, NEW_OPERATION(OP_REG_W, 0, REG_AX, 0), NEW_OPERATION(OP_REG_W, 0, REG_AX + 1, 0));
            NEW_OPERATION(OP_MOV_B, COPF_ASSIGN, NEW_OPERATION(OP_REG_W, 0, REG_AX + 1, 0), NEW_OPERATION(OP_REG_W, 0, REG_DX, 0));
            value.low = NEW_CONSTANT_OPERATION(OP_FROM_AX, 0L);
            break;
        case 2:
            value.low = value.high;
            break;
        }
        value.high = 0;
        break;
    case TK_CHAR:
    case TK_UCHAR:
        switch (offset) {
        case 0:
            value.low = NEW_OPERATION(OP_REG_B, 0, REG_AX, 0);
            break;
        case 1:
            value.low = NEW_OPERATION(OP_REG_B, 0, REG_AX + 1, 0);
            break;
        case 2:
            value.low = NEW_OPERATION(OP_REG_B, 0, REG_DX, 0);
            break;
        case 3:
            value.low = NEW_OPERATION(OP_REG_B, 0, REG_DX + 1, 0);
            break;
        }
        value.high = 0;
        break;
    }
    return value;
}

/* ++ and -- behind a variable: a copy of the old value is the result, then the variable changes in place. 'op' is the operation for
   the segment of a huge pointer. */
#define POST_UPDATE_HUGE(segment_op) \
        if (HUGE_POINTER_CALLS) { \
            value.low = NEW_OPERATION(OP_COPY_W_SAME, 0, left.low, 0); \
            value.high = NEW_OPERATION(OP_COPY_W_SAME, 0, left.high, 0); \
            zero = NEW_CONSTANT_OPERATION(OP_CONST_W, 0L); \
            shift = NEW_VARIABLE_OPERATION(OP_VAR_ADDRESS, DECLARE_NAMED_GLOBAL("__AHSHIFT", 1), 0, 0x10); \
            if (node->op == EOP_POSTINC) { \
                NEW_OPERATION(OP_ADD_W_CARRY, COPF_ASSIGN | COPF_PAIR_FIRST, left.low, right.low); \
                carry = NEW_OPERATION(OP_ADC_W, COPF_PAIR_SECOND, zero, right.high); \
            } else { \
                NEW_OPERATION(OP_SUB_W_CARRY, COPF_ASSIGN | COPF_PAIR_FIRST, left.low, right.low); \
                carry = NEW_OPERATION(OP_ADC_W, COPF_PAIR_SECOND, zero, right.high); \
            } \
            carry = NEW_OPERATION(OP_SHL_W, 0, carry, shift); \
            NEW_OPERATION(segment_op, COPF_ASSIGN, left.high, carry); \
            OP_FLAGS(left.low * 2) |= COPF_COPIED; \
            OP_FLAGS(left.high * 2) |= COPF_COPIED; \
        } else { \
            left = GENERATE_ADDRESS(node->left.expr, TK_FAR_PTR); \
            NEW_CONSTANT_OPERATION(OP_SPILL_REGS, (long) REGS_CX); \
            NEW_OPERATION(OP_TO_BX_ES, 0, left.low, left.high); \
            NEW_OPERATION(OP_TO_AX_DX, 0, right.low, right.high); \
            if (node->op == EOP_POSTDEC) \
                EMIT_HELPER_CALL("pdea@", REGS_CALL); \
            else \
                EMIT_HELPER_CALL("pina@", REGS_CALL); \
            value.low = NEW_CONSTANT_OPERATION(OP_FROM_AX, 0L); \
            value.high = NEW_CONSTANT_OPERATION(OP_FROM_DX, 0L); \
        }

static struct Value near pascal GENERATE_POSTDEC(EXPR node)
{
    struct Value value, left, right;
    unsigned zero, shift, carry;

    left = GENERATE_EXPRESSION(node->left.expr, 1);
    right = GENERATE_EXPRESSION(node->right.expr, 1);
    switch (node->kind) {
    default:
        REPORT_FATAL(MSG_IRREDUCIBLE_EXPRESSION);
    case TK_CHAR:
    case TK_UCHAR:
    case TK_SHORT:
    case TK_USHORT:
    case TK_INT:
    case TK_UINT:
    case TK_NEAR_PTR:
        value.high = 0;
        value.low = NEW_OPERATION(OPER_OPCODE_KIND_OFFSET[node->kind] + OP_COPY_B, 0, left.low, 0);
        NEW_OPERATION(CODE_OP_FOR_NODE(node), COPF_ASSIGN, left.low, right.low);
        OP_FLAGS(left.low * 2) |= COPF_COPIED;
        break;
    case TK_LONG:
    case TK_ULONG:
        value.low = NEW_OPERATION(OP_COPY_W, 0, left.low, 0);
        value.high = NEW_OPERATION(OP_COPY_W_SAME, 0, left.high, 0);
        NEW_OPERATION(OP_SUB_W_CARRY, COPF_ASSIGN | COPF_PAIR_FIRST, left.low, right.low);
        NEW_OPERATION(OP_SBB_W, COPF_ASSIGN | COPF_PAIR_SECOND, left.high, right.high);
        OP_FLAGS(left.low * 2) |= COPF_COPIED;
        OP_FLAGS(left.high * 2) |= COPF_COPIED;
        break;
    case TK_FAR_PTR:
        value.high = left.high;
        value.low = NEW_OPERATION(OP_COPY_W, 0, left.low, 0);
        NEW_OPERATION(CODE_OP_FOR_NODE(node), COPF_ASSIGN, left.low, right.low);
        OP_FLAGS(left.low * 2) |= COPF_COPIED;
        break;
    case TK_HUGE_PTR:
        POST_UPDATE_HUGE(OP_SUB_W)
    }
    return value;
}

static struct Value near pascal GENERATE_POSTINC(EXPR node)
{
    struct Value value, left, right;
    unsigned zero, shift, carry;

    left = GENERATE_EXPRESSION(node->left.expr, 1);
    right = GENERATE_EXPRESSION(node->right.expr, 1);
    switch (node->kind) {
    default:
        REPORT_FATAL(MSG_IRREDUCIBLE_EXPRESSION);
    case TK_CHAR:
    case TK_UCHAR:
    case TK_SHORT:
    case TK_USHORT:
    case TK_INT:
    case TK_UINT:
    case TK_NEAR_PTR:
        value.low = NEW_OPERATION(OPER_OPCODE_KIND_OFFSET[node->kind] + OP_COPY_B, 0, left.low, 0);
        value.high = 0;
        NEW_OPERATION(CODE_OP_FOR_NODE(node), COPF_ASSIGN, left.low, right.low);
        OP_FLAGS(left.low * 2) |= COPF_COPIED;
        break;
    case TK_LONG:
    case TK_ULONG:
        value.low = NEW_OPERATION(OP_COPY_W, 0, left.low, 0);
        value.high = NEW_OPERATION(OP_COPY_W_SAME, 0, left.high, 0);
        NEW_OPERATION(OP_ADD_W_CARRY, COPF_ASSIGN | COPF_PAIR_FIRST, left.low, right.low);
        NEW_OPERATION(OP_ADC_W, COPF_ASSIGN | COPF_PAIR_SECOND, left.high, right.high);
        OP_FLAGS(left.low * 2) |= COPF_COPIED;
        OP_FLAGS(left.high * 2) |= COPF_COPIED;
        break;
    case TK_FAR_PTR:
        value.high = left.high;
        value.low = NEW_OPERATION(OP_COPY_W, 0, left.low, 0);
        NEW_OPERATION(CODE_OP_FOR_NODE(node), COPF_ASSIGN, left.low, right.low);
        OP_FLAGS(left.low * 2) |= COPF_COPIED;
        break;
    case TK_HUGE_PTR:
        POST_UPDATE_HUGE(OP_ADD_W)
    }
    return value;
}

/* &object as a pointer of this kind */
static struct Value near pascal GENERATE_ADDRESS(EXPR object, register int kind)
{
    unsigned offset;
    struct Value address;
    register unsigned segment;

    if (object->op == EOP_DEREF)
        return GENERATE_EXPRESSION(object->left.expr, 1);
    if (kind != TK_NEAR_PTR) {
        if (object->op != EOP_ELLIPSIS && KIND_FLAGS[ELEMENT_KIND(object->left.symbol)] & KF_REAL)
            CODE_OUTPUT_FLAGS |= CODEF_FLOAT_USED;
        if (object->op == EOP_SYMBOL)
            segment = NEW_VARIABLE_OPERATION(OP_VAR_SEGMENT, object->left.symbol, object->right.offset, object->flags);
        else
            segment = NEW_OPERATION(OP_REG_W, 0, REG_SS, 0);
    }
    if (object->op == EOP_ELLIPSIS) {
        address.low = NEW_CONSTANT_OPERATION(OP_VARARGS, 0L);
        address.high = segment;
        return address;
    }
    if (kind != TK_SEG_PTR) {
        if (KIND_FLAGS[ELEMENT_KIND(object->left.symbol)] & KF_REAL)
            CODE_OUTPUT_FLAGS |= CODEF_FLOAT_USED;
        /* match: both cases do the same */
        if (object->op == EOP_SYMBOL)
            offset = NEW_VARIABLE_OPERATION(OP_VAR_ADDRESS, object->left.symbol, object->right.offset, object->flags);
        else
            offset = NEW_VARIABLE_OPERATION(OP_VAR_ADDRESS, object->left.symbol, object->right.offset, object->flags);
    }
    switch (kind) {
    case TK_SEG_PTR:
        address.low = segment;
        address.high = 0;
        break;
    case TK_FAR_PTR:
    case TK_HUGE_PTR:
        address.low = offset;
        address.high = segment;
        break;
    case TK_NEAR_PTR:
        address.low = offset;
        address.high = 0;
        break;
    }
    return address;
}

/* the segment register for what a near pointer points to; 0 for DS */
unsigned far pascal DEFAULT_SEGMENT(EXPR node)
{
    int segment;

    if (node->left.expr->kind == TK_NEAR_PTR) {
        segment = POINTER_SEGMENT(node->left.expr->type);
        switch (segment) {
        case PM_CODE:
            return NEW_OPERATION(OP_REG_W, 0, REG_CS, 0);
        case PM_STACK:
            return NEW_OPERATION(OP_REG_W, 0, REG_SS, 0);
        case PM_EXTRA:
            return NEW_OPERATION(OP_REG_W, 0, REG_ES, 0);
        }
    }
    return 0;
}

/* what is at an address. Of a structure the value is its address. */
static struct Value near pascal LOAD_INDIRECT(EXPR node, struct Value address)
{
    struct Value value;

    switch (node->kind) {
    default:
        value.high = 0;
        if (!address.high)
            address.high = DEFAULT_SEGMENT(node);
        value.low = NEW_OPERATION(CODE_OP_FOR_NODE(node), 0, address.low, address.high);
        break;
    case TK_LONG:
    case TK_ULONG:
    case TK_FAR_PTR:
    case TK_HUGE_PTR:
        if (!address.high)
            address.high = DEFAULT_SEGMENT(node);
        value.high = NEW_OPERATION(OP_MEM_HIGH, 0, address.low, address.high);
        value.low = NEW_OPERATION(OP_MEM_LOW, 0, address.low, address.high);
        break;
    case TK_STRUCT:
        node = node->left.expr;
        if (node->kind == TK_NEAR_PTR) {
            value.low = address.low;
            value.high = NEW_OPERATION(OP_REG_W, 0, SEGMENT_REGISTER_CODE(POINTER_SEGMENT(node->type)), 0);
        } else if (node->kind == TK_SEG_PTR) {
            value.high = address.low;
            value.low = NEW_CONSTANT_OPERATION(OP_CONST_W, 0L);
        } else
            value = address;
    }
    return value;
}

/* operator 37h: like a dereference of something of two words, with operations of its own when the pointer is the address of a
   name */
static struct Value near pascal GENERATE_OPERATOR_37(EXPR node)
{
    struct Value value, address;
    EXPR pointer = node->left.expr;

    address = GENERATE_EXPRESSION(pointer, 1);
    if (!address.high)
        address.high = DEFAULT_SEGMENT(node);
    if (pointer->op == EOP_ADDR && (pointer->left.expr->op == EOP_PARAM || pointer->left.expr->op == EOP_SYMBOL ||
                                    pointer->left.expr->op == EOP_AUTO)) {
        value.high = NEW_OPERATION(OP_MEM_HIGH_DS, 0x80, address.low, address.high);
        value.low = NEW_OPERATION(OP_MEM_LOW_DS, 0, address.low, address.high);
    } else {
        value.high = NEW_OPERATION(OP_MEM_HIGH, 0x80, address.low, address.high);
        value.low = NEW_OPERATION(OP_MEM_LOW, 0, address.low, address.high);
    }
    return value;
}

/* the address for *(p += n) and *(p -= n) with a far pointer p; 0 in the low word when the expression is not such a one */
static struct Value near pascal GENERATE_MOVED_POINTER(EXPR node)
{
    struct Value address, left, right;

    address.low = 0;
    if (node->kind != TK_FAR_PTR)
        return address;
    if (node->op != EOP_ADD_ASSIGN && node->op != EOP_SUB_ASSIGN)
        return address;
    right = GENERATE_EXPRESSION(node->right.expr, 1);
    left = GENERATE_EXPRESSION(node->left.expr, 1);
    NEW_OPERATION(CODE_OP_FOR_NODE(node), COPF_ASSIGN, left.low, right.low);
    address.high = NEW_OPERATION(OP_COPY_W, 0, left.high, 0);
    address.low = NEW_OPERATION(OP_COPY_W_SAME, 0, left.low, 0);
    OP_FLAGS(left.low * 2) |= COPF_COPIED;
    OP_FLAGS(left.high * 2) |= COPF_COPIED;
    return address;
}

/* the largest power of 2 that is not above a number, and which one */
static unsigned near pascal LARGEST_POWER(unsigned number, int _ss *exponent)
{
    unsigned power;

    power = 1;
    *exponent = 0;
    while (power <= number) {
        ++*exponent;
        power = power << 1;
    }
    --*exponent;
    return power >> 1;
}

/* (a * b) * c becomes c' * (...): moves the right operand of the product on the left under the top */
static void near pascal ROTATE_PRODUCT(EXPR node)
{
    EXPR right = node->right.expr;
    EXPR left = node->left.expr;

    node->left.expr = left->left.expr;
    node->right.expr = left;
    left->left.expr = right;
}

/* turns a chain of 'count' equal factors into a tree with equal halves, so that each half is computed once */
static void near pascal BALANCE_PRODUCT(EXPR node, unsigned count, int halves)
{
    unsigned steps;

    if (halves) {
        unsigned half;

        half = steps = (count >> 1) + (count & 1);
        while (steps-- >= 2)
            ROTATE_PRODUCT(node);
        if (count - half >= 4)
            BALANCE_PRODUCT(node->left.expr, count - half, 1);
        if (half >= 4)
            BALANCE_PRODUCT(node->right.expr, half, 1);
    } else {
        steps = count;
        while (steps-- >= 2)
            ROTATE_PRODUCT(node);
        if (count >= 4)
            BALANCE_PRODUCT(node->right.expr, count - 1, 1);
    }
}

#define IS_NAME(node)   ((node)->op == EOP_PARAM || (node)->op == EOP_AUTO || (node)->op == EOP_SYMBOL)

/* x * x * x * x: with the squares first the product takes fewer multiplications */
static void near pascal JOIN_EQUAL_FACTORS(EXPR node)
{
    EXPR left = node->left.expr;
    EXPR right = node->right.expr;
    SYMBOL symbol;
    int halves, exponent;
    register unsigned count;
    register unsigned part;
    int steps;

    count = 2;
    halves = 1;
    if (IS_NAME(right))
        symbol = right->left.symbol;
    else
        return;
    right = left->right.expr;
    while (left->op == EOP_MUL && IS_NAME(right) && right->left.symbol == symbol) {
        left = left->left.expr;
        right = left->right.expr;
        count++;
    }
    if (!IS_NAME(left) || left->left.symbol != symbol)
        return;
    for (;;) {
        part = LARGEST_POWER(count, &exponent);
        if (part <= 1)
            return;
        left = node;
        steps = count - part;
        while (steps--)
            left = left->left.expr;
        BALANCE_PRODUCT(left, part, halves);
        count = count - part;
        if (halves)
            halves = 0;
    }
}
