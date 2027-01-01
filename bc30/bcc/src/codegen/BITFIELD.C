/* in BCC: 55 at 0000 */
/* in the IDE: 136 at 0000 */
/* opts in the IDE: -K -b- */
/* BITFIELD.C: the code of bit-fields. The left operand of EOP_BITFIELD is the byte or word with the field. */
#include "CODE.H"

unsigned far pascal GENERATE_SHIFT(unsigned operand, int op, int count);

/* the value of a bit-field */
struct Value far pascal GENERATE_BITFIELD_LOAD(EXPR node)
{
    int mask;
    struct Value value;
    unsigned constant;
    int width;
    EXPR unit;
    register int shift;
    register int amount;

    shift = (signed char) node->right.field.shift;
    width = (signed char) node->right.field.width;
    unit = node->left.expr;
    if (shift + width <= 8) {
        unit->kind = TK_CHAR;
        mask = 0xFF;
    } else {
        unit->kind = TK_INT;
        mask = -1;
    }
    value = GENERATE_EXPRESSION(unit, 1);
    if (!(KIND_FLAGS[node->kind] & KF_UNSIGNED)) {
        amount = 16 - (shift + width);
        if (amount)
            value.low = GENERATE_SHIFT(value.low, OP_SHL_W, amount);
        amount = 16 - width;
        if (amount)
            value.low = GENERATE_SHIFT(value.low, OP_SAR_W, amount);
    } else {
        amount = (1 << width) - 1;
        if (shift)
            value.low = GENERATE_SHIFT(value.low, OP_SHR_W, shift);
        constant = NEW_CONSTANT_OPERATION(OP_CONST_W, amount & mask);
        value.low = NEW_OPERATION(OP_AND_W, 0, value.low, constant);
    }
    return value;
}

/* field = source. When the value is wanted it is the source without the bits that the field cannot hold; the sign is lost. */
struct Value far pascal GENERATE_BITFIELD_STORE(EXPR field, EXPR source, int want_value)
{
    struct Value value, unit, result;
    unsigned or_op, and_op;
    int shift, clear;
    register int constant_op;
    register int mask;
    int width;
    unsigned constant;

    shift = (signed char) field->right.field.shift;
    width = (signed char) field->right.field.width;
    mask = (1 << width) - 1;
    clear = ~(mask << shift);
    if (shift + width <= 8) {
        field->left.expr->kind = TK_CHAR;
        constant_op = OP_CONST_B;
        or_op = OP_OR_B;
        and_op = OP_AND_B;
        clear &= 0xFF;
        mask &= 0xFF;
    } else {
        constant_op = OP_CONST_W;
        or_op = OP_OR_W;
        and_op = OP_AND_W;
    }
    if (width == 1 && source->op == EOP_CONST) {
        unit = GENERATE_EXPRESSION(field->left.expr, 1);
        source->left.number &= 1;
        if (source->left.number) {
            constant = NEW_CONSTANT_OPERATION(constant_op, 1 << shift);
            NEW_OPERATION(or_op, COPF_ASSIGN, unit.low, constant);
        } else {
            constant = NEW_CONSTANT_OPERATION(constant_op, clear);
            NEW_OPERATION(and_op, COPF_ASSIGN, unit.low, constant);
        }
        result.low = NEW_CONSTANT_OPERATION(OP_CONST_W, source->left.number);
        result.high = 0;
        return result;
    }
    if (source->op != EOP_CONST) {
        value = GENERATE_EXPRESSION(source, 1);
        value.low = NEW_OPERATION(OP_AND_W, 0, value.low, NEW_CONSTANT_OPERATION(OP_CONST_W, mask));
    }
    unit = GENERATE_EXPRESSION(field->left.expr, 1);
    constant = NEW_CONSTANT_OPERATION(constant_op, clear);
    NEW_OPERATION(and_op, COPF_ASSIGN, unit.low, constant);
    clear = shift;
    if (source->op == EOP_CONST) {
        source->left.number &= mask;
        clear = (int) source->left.number << clear;
        if (clear) {
            value.low = NEW_CONSTANT_OPERATION(constant_op, clear);
            NEW_OPERATION(or_op, COPF_ASSIGN, unit.low, value.low);
        }
        if (want_value)
            result.low = NEW_CONSTANT_OPERATION(OP_CONST_W, source->left.number);
    } else {
        if (want_value) {
            result.low = NEW_OPERATION(OP_COPY_W, 0, value.low, 0);
            OP_FLAGS(value.low * 2) |= COPF_COPIED;
        }
        value.low = GENERATE_SHIFT(value.low, OP_SHL_W, clear);
        NEW_OPERATION(or_op, COPF_ASSIGN, unit.low, value.low);
    }
    result.high = 0;
    return result;
}

/* field op= value */
struct Value far pascal GENERATE_BITFIELD_OP_ASSIGN(EXPR node, int want_value)
{
    return GENERATE_EXPRESSION(EXPAND_COMPOUND_ASSIGN(node), want_value);
}

/* field++, field--. The code takes += and -= as ++ and --, too, but GENERATE_EXPRESSION does not send them here. */
struct Value far pascal GENERATE_BITFIELD_INC_DEC(EXPR node, int want_value)
{
    struct Value unit, result, updated;
    unsigned mask;
    EXPR field;
    EXPR unit_node;
    register int value;
    int op;

    field = node->left.expr;
    unit_node = field->left.expr;
    if (HAS_SIDE_EFFECTS(unit_node)) {
        if (node->op == EOP_ADD_ASSIGN || node->op == EOP_SUB_ASSIGN)
            return GENERATE_EXPRESSION(EXPAND_COMPOUND_ASSIGN(node), want_value);
        else
            return GENERATE_EXPRESSION(EXPAND_POSTINC(node), want_value);
    }
    value = 1 << (signed char) field->right.field.shift;
    unit = GENERATE_EXPRESSION(unit_node, 1);
    mask = ((1 << (signed char) field->right.field.width) - 1) << (signed char) field->right.field.shift;
    updated.high = result.high = 0;
    updated.low = NEW_OPERATION(OP_COPY_W, 0, unit.low, 0);
    if (want_value && node->op > EOP_SUB_ASSIGN)
        result.low = NEW_OPERATION(OP_COPY_W, 0, updated.low, 0);
    if (node->op == EOP_POSTINC || node->op == EOP_ADD_ASSIGN)
        op = OP_ADD_W;
    else
        op = OP_SUB_W;
    updated.low = NEW_OPERATION(op, 0, updated.low, NEW_CONSTANT_OPERATION(OP_CONST_W, value));
    updated.low = NEW_OPERATION(OP_AND_W, 0, updated.low, NEW_CONSTANT_OPERATION(OP_CONST_W, mask));
    unit = GENERATE_EXPRESSION(unit_node, 1);
    NEW_OPERATION(OP_AND_W, COPF_ASSIGN, unit.low, NEW_CONSTANT_OPERATION(OP_CONST_W, ~mask));
    unit = GENERATE_EXPRESSION(unit_node, 1);
    NEW_OPERATION(OP_OR_W, COPF_ASSIGN, unit.low, updated.low);
    if (want_value) {
        if (node->op <= EOP_SUB_ASSIGN)
            result.low = updated.low;
        if (KIND_FLAGS[field->kind] & KF_UNSIGNED) {
            value = (1 << (signed char) field->right.field.width) - 1;
            result.low = GENERATE_SHIFT(result.low, OP_SHR_W, (signed char) field->right.field.shift);
            result.low = NEW_OPERATION(OP_AND_W, 0, result.low, NEW_CONSTANT_OPERATION(OP_CONST_W, value));
        } else {
            value = 16 - ((signed char) field->right.field.shift + (signed char) field->right.field.width);
            result.low = GENERATE_SHIFT(result.low, OP_SHL_W, value);
            value = 16 - (signed char) field->right.field.width;
            result.low = GENERATE_SHIFT(result.low, OP_SAR_W, value);
        }
    }
    return result;
}

unsigned far pascal GENERATE_SHIFT(unsigned operand, int op, int count)
{
    if (!count)
        return operand;
    return NEW_OPERATION(op, 0, operand, NEW_CONSTANT_OPERATION(OP_CONST_B, count));
}
