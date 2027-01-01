/* SIMPLIFY.INC: the part of SIMPLIFY.C that only the compiler needs: taking side effects out of an expression, and regrouping sums
   and products so that their constants come together. */

static byte ASSIGN_OPS[] = { EOP_ADD_ASSIGN, EOP_SUB_ASSIGN };     /* += for ++, -= for -- */

/* *output is a part of the expression *root. Takes x += n, x -= n, x++ and x-- of simple variables out of it: x stays where they
   were, and the change itself is done before the whole expression, when may_go_before is set, or after it. Not where it is not
   certain that the part is computed: in ?:, && and ||, and not in calls. */
static void near pascal HOIST_SIDE_EFFECTS(EXPR far *root, EXPR far *output, register int may_go_before)
{
    EXPR node;
    int op;
    EXPR left, right, whole, change;

    node = *output;
    op = node->op;
    if (op <= EOP_ELLIPSIS)
        return;
    left = node->left.expr;
    right = node->right.expr;
    switch (node->op) {
    case EOP_ADD_ASSIGN:
    case EOP_SUB_ASSIGN:
        if ((whole = *root) == node)
            break;
        if (!may_go_before)
            break;
        if (left->op > EOP_ELLIPSIS)
            break;
        change = MAKE_NODE(node->op, node->type, left, right);
        *(*output = ALLOC_EXPR_NODE()) = *left;
        *root = MAKE_NODE(EOP_COMMA, whole->type, change, whole);
        return;
    case EOP_POSTINC:
    case EOP_POSTDEC:
        if ((whole = *root) == node)
            break;
        if (left->op > EOP_ELLIPSIS)
            break;
        change = MAKE_NODE(ASSIGN_OPS[node->op - EOP_POSTINC], node->type, left, right);
        *(*output = ALLOC_EXPR_NODE()) = *left;
        *root = MAKE_NODE(EOP_POST_UPDATE, whole->type, whole, change);
        return;
    case EOP_BITFIELD:
        HOIST_SIDE_EFFECTS(root, &node->left.expr, may_go_before);
        return;
    case 0x40:
        HOIST_SIDE_EFFECTS(root, &node->left.expr, may_go_before);
        return;
    case 0x44:
        HOIST_SIDE_EFFECTS(root, &node->left.expr, may_go_before);
        return;
    case 0x43:
        HOIST_SIDE_EFFECTS(&node->left.expr, &node->left.expr, 1);
        return;
    case EOP_COMMA:
        HOIST_SIDE_EFFECTS(root, &node->right.expr, 0);
        HOIST_SIDE_EFFECTS(&node->left.expr, &node->left.expr, 1);
        return;
    case EOP_QUESTION:
    case EOP_ANDAND:
    case EOP_OROR:
    case EOP_CALL:
    case 0x3D:
    case 0x3E:
    case 0x41:
    case 0x42:
    case EOP_OVERLOADED:
    case 0x47:
        return;
    }
    if (right)
        HOIST_SIDE_EFFECTS(root, &node->right.expr, may_go_before);
    if (left)
        HOIST_SIDE_EFFECTS(root, &node->left.expr, may_go_before);
}

#define IS_POINTER(expr)        (KIND_FLAGS[(expr)->kind] & KF_POINTER)

/* node and its operand left have the same operator, one where (a + b) + c is a + (b + c). Regroups them so that the constants, and the
   addresses that take a constant into themselves, stand together and are computed. Returns the new node. */
static EXPR near pascal REASSOCIATE(EXPR node, EXPR left, EXPR right)
{
    EXPR inner, right_left, right_right;
    int op = node->op;

    node->left.expr = left;
    node->right.expr = right;
    inner = left->right.expr;
    if (inner->op != EOP_CONST && inner->op != EOP_ADDR) {
        if (right->op == op && (KIND_FLAGS[node->kind] & (KF_INTEGER | KF_POINTER | KF_MEMBER_PTR))) {
            /* (a + b) + (c + d) is ((a + b) + c) + d */
            right_left = right->left.expr;
            right_right = right->right.expr;
            if (IS_POINTER(left) || IS_POINTER(right_right)) {
                right->kind = left->kind;
                right->type = left->type;
            }
            node->right.expr = right_right;
            node->left.expr = right;
            right->right.expr = right_left;
            right->left.expr = left;
        }
        return node;
    }
    if (right->op == EOP_CONST) {
        left->kind = node->kind;
        left->type = node->type;
        if (!IS_POINTER(right)) {
            node->kind = inner->kind;
            node->type = inner->type;
        }
        node->left.expr = inner;
        node = SIMPLIFY_EXPRESSION(node);
        left->right.expr = node;
        MOVE_OFFSET(left->right.expr, left->left.expr);
        return left;
    }
    if (right->op == EOP_ADDR) {
        if (inner->op == EOP_CONST) {
            node->right.expr = inner;
            node->left.expr = right;
            left->right.expr = SIMPLIFY_EXPRESSION(node);
            left->kind = node->kind;
            left->type = node->type;
            MOVE_OFFSET(left->right.expr, left->left.expr);
            return left;
        }
        MOVE_OFFSET(node->right.expr, node->left.expr);
        return node;
    }
    if (right->op != op) {
        if (IS_POINTER(inner) || IS_POINTER(right)) {
            left->kind = right->kind;
            left->type = right->type;
        }
        left->right.expr = right;
        node->right.expr = inner;
        MOVE_OFFSET(node->right.expr, node->left.expr);
        return node;
    }
    right_left = right->left.expr;
    right_right = right->right.expr;
    if (right_right->op != EOP_CONST && right_right->op != EOP_ADDR) {
        if (IS_POINTER(inner)) {
            left->kind = right_left->kind;
            left->type = right_left->type;
        } else if (IS_POINTER(left)) {
            right->kind = left->kind;
            right->type = left->type;
        }
        right->left.expr = left;
        left->right.expr = right_left;
        right->right.expr = right_right;
        node->left.expr = right;
        node->right.expr = inner;
        MOVE_OFFSET(node->right.expr, node->left.expr);
        return node;
    }
    if (right_right->op == EOP_CONST) {
        if (!IS_POINTER(left) || IS_POINTER(inner)) {
            left->kind = right_left->kind;
            left->type = right_left->type;
        }
        if (!IS_POINTER(right) || IS_POINTER(inner)) {
            right->kind = inner->kind;
            right->type = inner->type;
        }
        right->left.expr = inner;
        node->right.expr = SIMPLIFY_EXPRESSION(right);
        left->right.expr = right_left;
        MOVE_OFFSET(node->right.expr, node->left.expr);
        return node;
    }
    if (inner->op == EOP_CONST) {
        right->left.expr = right_right;
        right->right.expr = inner;
        node->right.expr = SIMPLIFY_EXPRESSION(right);
        left->right.expr = right_left;
        MOVE_OFFSET(node->right.expr, node->left.expr);
        return node;
    }
    return node;
}
