/* EXPRPOOL.INC: the part of EXPRPOOL.C that only the compiler needs: the smallest type for a whole number, side effects, and op=, ++
   and -- written as plain operators. */

/* the smallest kind of whole number that holds the value: a number counts as it is, and a cast to something longer is ignored */
static int near pascal NARROWEST_KIND(EXPR value)
{
    int how, kind;

    if (!value)
        return 0;
again:
    how = KIND_NEEDED[value->op];
    kind = value->kind;
    if (kind == TK_ENUM)
        kind = AS_ENUM(value->type)->base->kind;
    switch (how) {
    case NARROW_CAST:
        return kind;
    case NARROW_CONST: {
        long number;
        int narrowest;

        number = value->left.number;
        if (number >= KIND_RANGE(TK_CHAR).minimum && number <= KIND_RANGE(TK_CHAR).maximum)
            narrowest = TK_CHAR;
        else if (number >= 0 && number <= KIND_RANGE(TK_UCHAR).maximum)
            narrowest = TK_UCHAR;
        else if (number >= KIND_RANGE(TK_SHORT).minimum && number <= KIND_RANGE(TK_SHORT).maximum)
            narrowest = TK_SHORT;
        else if (number >= 0 && number <= KIND_RANGE(TK_USHORT).maximum)
            narrowest = TK_USHORT;
        else if (number >= KIND_RANGE(TK_INT).minimum && number <= KIND_RANGE(TK_INT).maximum)
            narrowest = TK_INT;
        else if (number >= 0 && number <= KIND_RANGE(TK_UINT).maximum)
            narrowest = TK_UINT;
        else
            return kind;
        if (narrowest < kind)
            return narrowest;
        return kind;
    }
    case NARROW_INNER: {
        int narrowest;

        narrowest = value->left.expr->kind;
        if (narrowest > TK_ULONG || KIND_SIZES[kind].like <= KIND_SIZES[narrowest].like)
            return kind;
        value = value->left.expr;
        goto again;
    }
    default: {
        int left, right;

        left = 0;
        if ((byte) (how & NEEDED_LEFT))
            left = NARROWEST_KIND(value->left.expr);
        if ((byte) (how & NEEDED_RIGHT) == 0)
            return left;
        right = NARROWEST_KIND(value->right.expr);
        if (right > left)
            return right;
        return left;
    }
    }
}

/* a whole number in the smallest type that holds it, if it is computed only to be compared with 0 */
EXPR far pascal NARROW_INTEGER(EXPR value)
{
    register int kind;
    int narrowest;

    if (!value)
        return value;
    kind = value->kind;
    if (kind <= TK_UCHAR || kind > TK_ULONG)
        return value;
    if (KIND_NEEDED[value->op] == NARROW_CAST)
        return value;
    narrowest = NARROWEST_KIND(value);
    if (narrowest != kind)
        value = NARROW_EXPR(value, narrowest);
    return value;
}

static int near pascal CONTAINS_CALL(EXPR node)
{
    int op;

    for (;;) {
        if (!node)
            return 0;
        op = node->op;
        if (op <= EOP_ELLIPSIS)
            return 0;
        if (op >= 0x3E) {
            switch (op) {
            case 0x3E:
                return 1;
            case EOP_BITFIELD:
                node = node->left.expr;
                continue;
            case 0x40:
                node = node->left.expr;
                continue;
            case 0x43:
                break;
            case 0x44:
                node = node->left.expr;
                continue;
            case EOP_KEEP:
                node = node->left.expr;
                continue;
            default:
                return 0;
            }
        } else if (op == EOP_CALL || op == 0x3D)
            return 1;
        if (CONTAINS_CALL(node->right.expr))
            return 1;
        node = node->left.expr;
        continue;
    }
}

/* whether computing it does more than give a value */
int far pascal HAS_SIDE_EFFECTS(EXPR node)
{
    int op;

    for (;;) {
        if (!node)
            return 0;
        op = node->op;
        if (op <= EOP_ELLIPSIS)
            return 0;
        if (op >= 0x3E) {
            switch (op) {
            case 0x3E:
                return 1;
            case EOP_BITFIELD:
                node = node->left.expr;
                continue;
            case 0x40:
                node = node->left.expr;
                continue;
            case 0x43:
                break;
            case 0x44:
                node = node->left.expr;
                continue;
            case EOP_KEEP:
                node = node->left.expr;
                continue;
            default:
                return 0;
            }
        } else if (op >= EOP_ASSIGN && op <= EOP_XOR_ASSIGN || op == EOP_POSTINC || op == EOP_POSTDEC || op == 0x3A || op == EOP_CALL ||
            op == 0x3D)
            return 1;
        if (HAS_SIDE_EFFECTS(node->right.expr))
            return 1;
        node = node->left.expr;
        continue;
    }
}

static EXPR near pascal DUPLICATE_NODE(EXPR node)
{
    EXPR copy = ALLOC_EXPR_NODE();

    *copy = *node;
    return copy;
}

/* a copy of an expression in which x++ and x-- are only x */
static EXPR near pascal COPY_WITHOUT_POSTINC(EXPR node)
{
    int op;

    if (!node)
        return 0;
    node = DUPLICATE_NODE(node);
    op = node->op;
    if (op <= EOP_ELLIPSIS)
        return node;
    if (op >= 0x3E) {
        switch (op) {
        case 0x3E:
            break;
        case EOP_BITFIELD:
            node->left.expr = COPY_WITHOUT_POSTINC(node->left.expr);
            return node;
        case 0x40:
            node->left.expr = COPY_WITHOUT_POSTINC(node->left.expr);
            return node;
        case 0x43:
            break;
        case 0x44:
            node->left.expr = COPY_WITHOUT_POSTINC(node->left.expr);
            return node;
        case EOP_KEEP:
            break;
        default:
            return node;
        }
    } else if (op == EOP_POSTINC || op == EOP_POSTDEC)
        return COPY_WITHOUT_POSTINC(node->left.expr);
    node->right.expr = COPY_WITHOUT_POSTINC(node->right.expr);
    node->left.expr = COPY_WITHOUT_POSTINC(node->left.expr);
    return node;
}

/* a copy of an expression in which an assignment is only its left side */
static EXPR near pascal COPY_WITHOUT_ASSIGNS(EXPR node)
{
    int op;

    if (!node)
        return 0;
    node = DUPLICATE_NODE(node);
    op = node->op;
    if (op <= EOP_ELLIPSIS)
        return node;
    if (op >= 0x3E) {
        switch (op) {
        case 0x3E:
            break;
        case EOP_BITFIELD:
            node->left.expr = COPY_WITHOUT_ASSIGNS(node->left.expr);
            return node;
        case 0x40:
            node->left.expr = COPY_WITHOUT_ASSIGNS(node->left.expr);
            return node;
        case 0x43:
            break;
        case 0x44:
            node->left.expr = COPY_WITHOUT_ASSIGNS(node->left.expr);
            return node;
        case EOP_KEEP:
            break;
        default:
            return node;
        }
    } else if (op >= EOP_ASSIGN && op <= EOP_XOR_ASSIGN)
        return COPY_WITHOUT_ASSIGNS(node->left.expr);
    node->right.expr = COPY_WITHOUT_ASSIGNS(node->right.expr);
    node->left.expr = COPY_WITHOUT_ASSIGNS(node->left.expr);
    return node;
}

/* node is *p, or a bit field of it. Makes node *t with a new variable t, and returns *(t = p): with the one and then the other, p is
   computed only once. */
static EXPR near pascal KEEP_ADDRESS(EXPR node)
{
    register int op = node->op;
    EXPR object, variable, address;
    TYPE type;
    EXPR assignment, result;
    SYMBOL temporary;

    object = node;
    if (op == EOP_BITFIELD)
        object = object->left.expr;
    address = object->left.expr;
    type = address->type;
    temporary = NEW_TEMPORARY(type);
    variable = MAKE_NAME_NODE(EOP_PARAM, temporary);
    object->left.expr = MAKE_NAME_NODE(EOP_PARAM, temporary);
    assignment = MAKE_NODE(EOP_ASSIGN, type, variable, address);
    result = MAKE_NODE(EOP_DEREF, object->type, assignment, 0);
    if (op == EOP_BITFIELD)
        result = MAKE_BITFIELD_NODE(result, node->type, node->right.field.width, node->right.field.shift);
    return result;
}

/* x op= y as x = x op y; what x does besides giving a value is done only once */
EXPR far pascal EXPAND_COMPOUND_ASSIGN(EXPR node)
{
    EXPR target;

    node->op += EOP_ADD - EOP_ADD_ASSIGN;
    target = node->left.expr;
    if (CONTAINS_CALL(target))
        node->left.expr = KEEP_ADDRESS(target);
    else {
        node->left.expr = COPY_WITHOUT_POSTINC(target);
        target = COPY_WITHOUT_ASSIGNS(target);
    }
    return MAKE_NODE(EOP_ASSIGN, node->type, COPY_WITHOUT_ASSIGNS(target), node);
}

/* x++ as x, and after it x += 1 */
EXPR far pascal EXPAND_POSTINC(EXPR node)
{
    EXPR value, target;

    target = node->left.expr;
    node->op += EOP_ADD_ASSIGN - EOP_POSTINC;
    if (CONTAINS_CALL(target))
        value = KEEP_ADDRESS(target);
    else {
        value = COPY_WITHOUT_POSTINC(target);
        node->left.expr = COPY_WITHOUT_ASSIGNS(target);
    }
    return MAKE_NODE(EOP_POST_UPDATE, node->type, value, node);
}
