/* in BCC: 55 at 0599 */
/* in the IDE: 136 at 05CD */
/* opts in the IDE: -K -b- */
/* CGCALL.C: calls and their arguments. An argument list is a chain of EOP_LIST, the first argument on the left. The code works
   for four kinds of functions: cdecl pushes the last argument first and takes the arguments off the stack after the call; the
   others push the first one first and the function takes them off; those behind a "..." are always pushed as cdecl does. fastcall
   has arguments in registers as well, and an interrupt function gets the flags first. */
#include "CODE.H"
#include "OPTIONS.H"
#include "EXPRPARS.H"

static int CALL_ARG_SPLIT_COUNT;

/* fastcall: the operations that put an argument into a register, by the number of the register + 1. The next one is for the
   second word of a long. */
static byte REGISTER_ARGUMENT_OPS[] = { 0, OP_TO_AX, 0, OP_TO_DX, 0, OP_TO_BX_CX };
static int REGISTER_ORDER[] = { REG_AX, REG_DX, REG_BX };
static int POINTER_REGISTER_ORDER[] = { REG_BX, REG_AX, REG_DX };       /* near pointers */

static EXPR near pascal SPLIT_ARG_LIST_BY_COUNT(EXPR node);
static void near pascal ASSIGN_ARGUMENT_REGISTERS(EXPR arguments);
static int near pascal PUSH_ARGUMENT_LIST(EXPR node);
static EXPR near pascal NEXT_REGISTER_ARGUMENT(EXPR node);
static int near pascal PUSH_ARGUMENT_CHAIN(EXPR node);
static unsigned near pascal EMIT_CALL_INSTRUCTION(EXPR function);
static unsigned near pascal ARGUMENT_STACK_SIZE(EXPR node);
static void near pascal GENERATE_ARGUMENT_TEMPORARY(EXPR node);
static void near pascal PUSH_ARGUMENT(EXPR node);
static void near pascal GENERATE_REGISTER_ARGUMENT(EXPR node);
static void near pascal LOAD_REGISTER_ARGUMENT(EXPR node);
static void near pascal PUSH_ADDRESS_ARGUMENT(EXPR object);

/* a call; its value is in AX or DX:AX, a real one on the stack of the 8087 */
struct Value far pascal GENERATE_CALL(EXPR node, enum Flag want_value)
{
    int kind;
    EXPR pascal_arguments, c_arguments;
    struct Value result;
    EXPR argument;
    register int callee_bytes, caller_bytes;

    result = GENERATE_INTRINSIC_CALL(node, want_value);
    if (result.low)
        return result;
    kind = CALL_KIND(node->left.expr->type);
    CALL_ARG_SPLIT_COUNT = COUNT_PARAMETERS(node->left.expr->type);
    callee_bytes = caller_bytes = 0;
    c_arguments = node->right.expr;
    pascal_arguments = 0;
    /* -Oo: in a member function DS points to the object; the call spills it as well (probably) */
    if (THIS_IN_REGISTER && IS_MEMBER(CODE_FUNCTION.symbol) && !IS_STATIC_MEMBER(CODE_FUNCTION.symbol))
        NEW_CONSTANT_OPERATION(OP_SPILL_REGS, (long) (REGS_CALL | 1 << REG_DS));
    else
        NEW_CONSTANT_OPERATION(OP_SPILL_REGS, (long) REGS_CALL);
    if (node->right.expr) {
        if (kind != CALL_KIND_PASCAL) {
            pascal_arguments = SPLIT_ARG_LIST_BY_COUNT(c_arguments);
            if (CALL_ARG_SPLIT_COUNT < 0) {
                if (pascal_arguments->op == EOP_LIST) {
                    argument = pascal_arguments;
                    pascal_arguments = argument->left.expr;
                    argument->left.expr = 0;
                } else
                    pascal_arguments = 0;
            } else
                c_arguments = 0;
        }
        /* what 82h stands for is not known: FF_FAR_GIVEN without FF_FAR, or 80h */
        if (kind == CALL_KIND_FASTCALL && !(TYPE_ATTRIBUTES(node->left.expr->type) & 0x82)) {
            ASSIGN_ARGUMENT_REGISTERS(pascal_arguments);
            caller_bytes += PUSH_ARGUMENT_LIST(c_arguments);
            callee_bytes += PUSH_ARGUMENT_CHAIN(pascal_arguments);
            while (argument = NEXT_REGISTER_ARGUMENT(pascal_arguments))
                GENERATE_REGISTER_ARGUMENT(argument);
            for (argument = pascal_arguments; argument && argument->op == EOP_LIST; argument = argument->right.expr)
                ARGUMENT_REGISTER(argument->left.expr) = -ARGUMENT_REGISTER(argument->left.expr);
            if (argument)
                ARGUMENT_REGISTER(argument) = -ARGUMENT_REGISTER(argument);
            while (argument = NEXT_REGISTER_ARGUMENT(pascal_arguments))
                LOAD_REGISTER_ARGUMENT(argument);
        } else {
            caller_bytes += PUSH_ARGUMENT_LIST(c_arguments);
            callee_bytes += PUSH_ARGUMENT_CHAIN(pascal_arguments);
        }
    }
    result.low = EMIT_CALL_INSTRUCTION(node->left.expr);
    result.high = 0;
#ifndef IDE
    if (node->left.expr->op != EOP_DEREF && IS_OPERATOR_DELETE(node->left.expr->left.symbol)) {
        argument = node->right.expr;
        if (argument->op != EOP_PARAM || !IS_THIS(argument->left.symbol))
            OP_FLAGS(result.low * 2) |= COPF_DONE;
    }
#endif
    switch (node->kind) {
    default:
        break;
    case TK_LONG:
    case TK_ULONG:
    case TK_FAR_PTR:
    case TK_HUGE_PTR:
        result.high = NEW_CONSTANT_OPERATION(OP_FROM_DX, 0L);
        break;
    case TK_FLOAT:
    case TK_DOUBLE:
    case TK_LDOUBLE:
        result.low = NEW_OPERATION(OP_FPU_TOP, 0, 0, 0);
        break;
    }
    if (callee_bytes)
        NEW_CONSTANT_OPERATION(OP_ARGS_DROPPED, callee_bytes);
    if (caller_bytes)
        NEW_CONSTANT_OPERATION(OP_DROP_ARGS, caller_bytes);
    return result;
}

/* counts CALL_ARG_SPLIT_COUNT down for every argument; the part of the list where it runs out */
static EXPR near pascal SPLIT_ARG_LIST_BY_COUNT(EXPR node)
{
    EXPR result;

    if (node->op == EOP_LIST) {
        result = SPLIT_ARG_LIST_BY_COUNT(node->left.expr);
        if (CALL_ARG_SPLIT_COUNT >= 0) {
            CALL_ARG_SPLIT_COUNT--;
            return node;
        } else
            return result;
    } else {
        CALL_ARG_SPLIT_COUNT--;
        return node;
    }
}

/* 'note' says what to do with the registers that are taken: NOTE_USED, or nothing for the last argument */
#define NOTE_USED(registers)    used |= (registers);
#define NOTE_NOTHING(registers)
#define TAKE_FIRST_FREE(order, note) \
        for (i = 0; i < 3; i++) \
            if (!(used & 1 << order[i])) { \
                ARGUMENT_REGISTER(argument) = order[i] + 1; \
                note(1 << order[i]) \
                break; \
            }
#define TAKE_REGISTER(note) \
    switch (argument->kind) { \
    default: \
        TAKE_FIRST_FREE(REGISTER_ORDER, note) \
        break; \
    case TK_NEAR_PTR: \
        TAKE_FIRST_FREE(POINTER_REGISTER_ORDER, note) \
        break; \
    case TK_LONG: \
    case TK_ULONG: \
        if (used & (1 << REG_AX | 1 << REG_DX)) \
            break; \
        ARGUMENT_REGISTER(argument) = REG_AX + 1; \
        note(1 << REG_AX | 1 << REG_DX) \
        break; \
    case TK_FLOAT: \
    case TK_DOUBLE: \
    case TK_LDOUBLE: \
    case TK_FAR_PTR: \
    case TK_HUGE_PTR: \
    case TK_STRUCT: \
        break; \
    }

/* chooses registers for the arguments of a fastcall function, the first argument first */
static void near pascal ASSIGN_ARGUMENT_REGISTERS(EXPR arguments)
{
    EXPR argument;
    EXPR list;
    int used = 0;
    register int i;

    if (arguments->op == EOP_LIST) {
        list = arguments;
        argument = list->left.expr;
        for (;;) {
            TAKE_REGISTER(NOTE_USED)
            if (list->right.expr->op == EOP_LIST) {
                list = list->right.expr;
                argument = list->left.expr;
            } else {
                argument = list->right.expr;
                break;
            }
        }
    } else
        argument = arguments;
    TAKE_REGISTER(NOTE_NOTHING)
}

/* pushes arguments, the last one first; how many bytes */
static int near pascal PUSH_ARGUMENT_LIST(EXPR node)
{
    register int total;

    if (!node)
        return 0;
    if (node->op == EOP_LIST) {
        total = PUSH_ARGUMENT_LIST(node->right.expr);
        total += PUSH_ARGUMENT_LIST(node->left.expr);
    } else {
        total = ARGUMENT_STACK_SIZE(node);
        PUSH_ARGUMENT(node);
        if (total & 1)
            total++;
    }
    return total;
}

/* of the arguments for registers that are still to do, the one that needs most registers */
static EXPR near pascal NEXT_REGISTER_ARGUMENT(EXPR node)
{
    EXPR best;

    if (!node)
        return 0;
    if (node->op == EOP_LIST) {
        best = NEXT_REGISTER_ARGUMENT(node->right.expr);
        node = node->left.expr;
    } else
        best = 0;
    if (ARGUMENT_REGISTER(node) <= 0)
        return best;
    if (!best)
        return node;
    if (abs(NEEDED_REGISTERS(node)) > abs(NEEDED_REGISTERS(best)))
        return node;
    return best;
}

/* pushes the arguments that have no register, the first one first; how many bytes */
static int near pascal PUSH_ARGUMENT_CHAIN(EXPR node)
{
    register int total;

    if (!node)
        return 0;
    if (node->op == EOP_LIST) {
        total = PUSH_ARGUMENT_CHAIN(node->left.expr);
        total += PUSH_ARGUMENT_CHAIN(node->right.expr);
    } else {
        if (ARGUMENT_REGISTER(node))
            return 0;
        total = ARGUMENT_STACK_SIZE(node);
        PUSH_ARGUMENT(node);
        if (total & 1)
            total++;
    }
    return total;
}

/* the call itself. A far function that a near pointer points to gets CS first. */
static unsigned near pascal EMIT_CALL_INSTRUCTION(EXPR function)
{
    struct Value address;
    register unsigned result;
    int kind;
    unsigned is_far;

    kind = CALL_KIND(function->type);
    is_far = TYPE_ATTRIBUTES(function->type) & FF_FAR;
    if (function->op == EOP_DEREF) {
        function = function->left.expr;
        NEW_CONSTANT_OPERATION(OP_NEED_REGS, (long) REGS_CALL);
        address = GENERATE_EXPRESSION(function, 1);
        if (kind == CALL_KIND_INTERRUPT)
            NEW_OPERATION(OP_PUSHF, 0, 0, 0);
        if (function->kind == TK_NEAR_PTR) {
            if (is_far)
                NEW_OPERATION(OP_PUSH_W, 0, NEW_OPERATION(OP_REG_W, 0, REG_CS, 0), 0);
            result = NEW_OPERATION(OP_CALL_NEAR_PTR, 0, address.low, 0);
        } else if (!is_far)
            result = NEW_OPERATION(OP_CALL_NEAR_PTR, 0, address.low, 0);
        else {
            register unsigned op = address.low * 2;
            if (OPCODE(op) == OP_VAR_W || OPCODE(op) == OP_VAR_W_HIGH) {
                unsigned variable = LEFT(op);

                VARIABLE(variable, flags) |= VARF_IN_MEMORY;
            }
            result = NEW_OPERATION(OP_CALL_FAR_PTR, 0, address.low, address.high);
        }
    } else {
        if (kind == CALL_KIND_INTERRUPT)
            NEW_OPERATION(OP_PUSHF, 0, 0, 0);
        result = NEW_VARIABLE_OPERATION(is_far ? OP_CALL_FAR : OP_CALL_NEAR, function->left.symbol, REGS_CALL, function->flags);
    }
    return result;
}

static unsigned near pascal ARGUMENT_STACK_SIZE(EXPR node)
{
    return (unsigned) TYPE_SIZE(node->type) + 1 & ~1;
}

/* operator 40h: an object as an argument that is made in its place on the stack. Room for it is taken there, and then the left
   operand puts it there; the symbol of the object is behind the operands. */
static void near pascal GENERATE_ARGUMENT_TEMPORARY(EXPR node)
{
    register unsigned variable;
    register unsigned size;

    size = TYPE_SIZE(node->type);
    variable = FIND_OR_ADD_VARIABLE(*(SYMBOL far *) node->w14, node->kind, 0);
    VARIABLE(variable, flags) |= VARF_STACK_ARGUMENT;
    CODEGEN_FLAGS |= CGF_TEMPORARY_ARGUMENT;
    NEW_KNOWN_VARIABLE_OPERATION(OP_AT_SP, variable, 0);
    NEW_CONSTANT_OPERATION(OP_DROP_ARGS, (long) -(size + (size & 1)));
    GENERATE_EXPRESSION(node->left.expr, 0);
    STANDARD_FRAME = 1;
}

/* pushes one argument */
static void near pascal PUSH_ARGUMENT(EXPR node)
{
    signed char segment;
    struct Value value;

    if (node->op == EOP_ADDR)
        if (KIND_FLAGS[node->left.expr->kind] & KF_REAL)
            CODE_OUTPUT_FLAGS |= CODEF_FLOAT_USED;
again:
    switch (node->kind) {
    case TK_FAR_PTR:
    case TK_HUGE_PTR:
        if (node->op == EOP_ADDR) {
            PUSH_ADDRESS_ARGUMENT(node->left.expr);
            break;
        } else if (node->op == EOP_FAR_ADDR) {
            PUSH_ARGUMENT(node->left.expr);
            PUSH_ARGUMENT(node->right.expr);
            break;
        }
        /* fall through */
    case TK_LONG:
    case TK_ULONG:
        if (node->op == EOP_CAST && node->left.expr->kind == TK_NEAR_PTR) {
            node = node->left.expr;
            segment = SEGMENT_REGISTER_CODE(POINTER_SEGMENT(node->type));
            NEW_OPERATION(OP_PUSH_W, 0, NEW_OPERATION(OP_REG_W, 0, segment, 0), 0);
            value = GENERATE_EXPRESSION(node, 1);
            NEW_OPERATION(OP_PUSH_W, 0, value.low, 0);
            break;
        } else if (node->op == EOP_CAST && node->left.expr->kind == TK_SEG_PTR) {
            value = GENERATE_EXPRESSION(node->left.expr, 1);
            NEW_OPERATION(OP_PUSH_W, 0, value.low, 0);
            value.low = NEW_CONSTANT_OPERATION(OP_CONST_W, 0L);
            NEW_OPERATION(OP_PUSH_W, 0, value.low, 0);
            break;
        } else if (node->op == EOP_CONST && !node->left.number) {
            value = GENERATE_EXPRESSION(node, 1);
            NEW_OPERATION(OP_PUSH_W, 0, value.low, 0);
            NEW_OPERATION(OP_PUSH_W, 0, value.low, 0);
            break;
        }
        value = GENERATE_EXPRESSION(node, 1);
        NEW_OPERATION(OP_PUSH_W, 0, value.high, 0);
        NEW_OPERATION(OP_PUSH_W, 0, value.low, 0);
        break;
    case TK_SHORT:
    case TK_USHORT:
    case TK_INT:
    case TK_UINT:
    case TK_NEAR_PTR:
    case TK_SEG_PTR:
        value = GENERATE_EXPRESSION(node, 1);
        NEW_OPERATION(OP_PUSH_W, 0, value.low, 0);
        break;
    case TK_CHAR:
    case TK_UCHAR:
        value = GENERATE_EXPRESSION(node, 1);
        NEW_OPERATION(OP_PUSH_B, 0, value.low, 0);
        break;
    case TK_FLOAT:
    case TK_DOUBLE:
    case TK_LDOUBLE:
        PUSH_FLOAT_ARGUMENT(node);
        break;
    case TK_STRUCT:
        if (node->op == 0x40)
            GENERATE_ARGUMENT_TEMPORARY(node);
        else if (PUSH_STRUCT_VALUE(node))
            goto again;
        break;
    }
}

/* makes the code for an argument in a register, but leaves the value where it is: its operations take the place of the operands.
   When all are done LOAD_REGISTER_ARGUMENT moves it. */
static void near pascal GENERATE_REGISTER_ARGUMENT(EXPR node)
{
    struct Value value;

    ARGUMENT_REGISTER(node) = -ARGUMENT_REGISTER(node);
    value = GENERATE_EXPRESSION(node, 1);
    ((struct Value far *) &node->left)->low = value.low;
    ((struct Value far *) &node->left)->high = value.high;
}

static void near pascal LOAD_REGISTER_ARGUMENT(EXPR node)
{
    register int number = ARGUMENT_REGISTER(node);

    ARGUMENT_REGISTER(node) = -ARGUMENT_REGISTER(node);
    if (((struct Value far *) &node->left)->high)
        NEW_OPERATION(REGISTER_ARGUMENT_OPS[number + 2], 0, ((struct Value far *) &node->left)->high, 0);
    NEW_OPERATION(REGISTER_ARGUMENT_OPS[number], 0, ((struct Value far *) &node->left)->low, 0);
}

/* pushes a far pointer to an object */
static void near pascal PUSH_ADDRESS_ARGUMENT(EXPR object)
{
    unsigned address;

    if (object->op == EOP_SYMBOL) {
        address = NEW_VARIABLE_OPERATION(OP_VAR_SEGMENT, object->left.symbol, 0, object->flags);
        NEW_OPERATION(OP_PUSH_W, 0, address, 0);
        address = NEW_VARIABLE_OPERATION(OP_VAR_ADDRESS, object->left.symbol, object->right.offset, object->flags);
        NEW_OPERATION(OP_PUSH_W, 0, address, 0);
    } else if (object->op == EOP_ELLIPSIS) {
        NEW_OPERATION(OP_PUSH_W, 0, NEW_OPERATION(OP_REG_W, 0, REG_SS, 0), 0);
        address = NEW_CONSTANT_OPERATION(OP_VARARGS, 0L);
        NEW_OPERATION(OP_PUSH_W, 0, address, 0);
    } else {
        NEW_OPERATION(OP_PUSH_W, 0, NEW_OPERATION(OP_REG_W, 0, REG_SS, 0), 0);
        address = NEW_VARIABLE_OPERATION(OP_VAR_ADDRESS, object->left.symbol, object->right.offset, object->flags);
        NEW_OPERATION(OP_PUSH_W, 0, address, 0);
    }
}
