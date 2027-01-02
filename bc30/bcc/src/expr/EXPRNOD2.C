/* in BCC: 32 at 0000 */
/* in the IDE: 159 at 0000 */
/* EXPRNOD2.C: making the nodes that only C++ has, copying an expression, and what is known of a pointer without the program running. */
#include "TREES.H"
#include "CPP.H"
#include "MEMORY.H"
#include "RTL.H"
#include "EXPRPARS.H"
#include "CLASSES.H"

#define INT_TYPE        BASIC_TYPES[TK_INT]
#define VOID_TYPE       BASIC_TYPES[TK_VOID]
#define MEMBER_OF(node) (*(SYMBOL far *) (node)->w14)   /* of the nodes that have a symbol behind two operands */

EXPR far pascal MAKE_MEMBER_NAME(NAME name, SYMBOL member, TYPE qualifier)
{
    EXPR node;
    node = ALLOC_EXPR_NODE();
    node->op = EOP_MEMBER_NAME;
    node->type = INT_TYPE;
    node->kind = TK_INT;
    AS_MEMBER_NAME(node)->name = name;
    AS_MEMBER_NAME(node)->member = member;
    AS_MEMBER_NAME(node)->qualifier = qualifier;
    return node;
}

EXPR far pascal MAKE_BOUND_MEMBER(int op, EXPR object, TYPE qualifier, TYPE used_in, SYMBOL function, int is_name)
{
    EXPR node;
    node = ALLOC_EXPR_NODE();
    node->op = EOP_BOUND_MEMBER;
    node->type = VOID_TYPE;
    node->kind = TK_VOID;
    AS_BOUND_MEMBER(node)->operator = op;
    AS_BOUND_MEMBER(node)->object = object;
    AS_BOUND_MEMBER(node)->function = function;
    AS_BOUND_MEMBER(node)->is_name = is_name;
    AS_BOUND_MEMBER(node)->qualifier = qualifier;
    AS_BOUND_MEMBER(node)->used_in = used_in;
    return node;
}

EXPR far pascal MAKE_VIRTUAL_CALL(EXPR arguments, EXPR object, SYMBOL function)
{
    EXPR node;
    node = ALLOC_EXPR_NODE();
    node->op = EOP_VIRTUAL_CALL;
    node->type = function->type->target;
    node->kind = function->type->target->kind;
    node->left.expr = arguments;
    node->right.expr = object;
    MEMBER_OF(node) = function;
    return node;
}

EXPR far pascal MAKE_MEMBER_PTR_CONSTANT(TYPE type, SYMBOL function, int offset, int base, int w14, int w16)
{
    EXPR node;
    node = ALLOC_EXPR_NODE();
    node->op = EOP_MEMBER_PTR_CONST;
    node->type = type;
    node->kind = type->kind;
    node->left.symbol = function;
    ((int far *) &node->right)[0] = offset;
    ((int far *) &node->right)[1] = base;
    ((int far *) node->w14)[0] = w14;
    ((int far *) node->w14)[1] = w16;
    return node;
}

/* the object SYMBOL, which VALUE fills first */
EXPR far pascal MAKE_ARGUMENT_OBJECT(SYMBOL symbol, EXPR value)
{
    EXPR node;
    node = ALLOC_EXPR_NODE();
    node->op = EOP_ARGUMENT_OBJECT;
    node->type = symbol->type;
    node->kind = symbol->type->kind;
    node->left.expr = value;
    MEMBER_OF(node) = symbol;
    return node;
}

EXPR far pascal MAKE_MEMBER_PTR_CONVERSION(EXPR value, int offset, int virtual_offset)
{
    EXPR node;
    node = ALLOC_EXPR_NODE();
    node->op = EOP_MEMBER_PTR_CONVERT;
    node->type = value->type;
    node->kind = value->kind;
    node->left.expr = value;
    ((int far *) &node->right)[0] = offset;
    ((int far *) &node->right)[1] = virtual_offset;
    return node;
}

/* CONDITION ? VALUE : (void) 0 */
EXPR far pascal MAKE_IF(EXPR condition, EXPR value, int is_condition)
{
    if (!value) return value;
    if (!is_condition) condition = MAKE_CHECKED_NODE(EOP_NOT, condition, 0);
    if (value->kind != TK_VOID) value = MAKE_NODE(EOP_CAST, VOID_TYPE, value, 0);
    value = MAKE_NODE(EOP_COLON, VOID_TYPE, value, MAKE_NODE(EOP_CAST, VOID_TYPE, MAKE_INT_CONSTANT(INT_TYPE, 0), 0));
    return MAKE_NODE(EOP_QUESTION, VOID_TYPE, condition, value);
}

EXPR far pascal DUPLICATE_EXPR(EXPR value)
{
    EXPR copy;
    int op;
    if (!value) return 0;
    copy = ALLOC_EXPR_NODE();
    *copy = *value;
    op = copy->op;
    if (op <= EOP_ELLIPSIS) return copy;
    if (op < EOP_VIRTUAL_CALL || op == EOP_KEEP || op == EOP_IF_NOT_NULL) {
        copy->right.expr = DUPLICATE_EXPR(copy->right.expr);
        copy->left.expr = DUPLICATE_EXPR(copy->left.expr);
        return copy;
    }
    switch (op) {
    case EOP_BITFIELD:
        copy->left.expr = DUPLICATE_EXPR(copy->left.expr);
        return copy;
    case EOP_ARGUMENT_OBJECT:
        copy->left.expr = DUPLICATE_EXPR(copy->left.expr);
        return copy;
    case EOP_VIRTUAL_CALL:
        copy->right.expr = DUPLICATE_EXPR(copy->right.expr);
        copy->left.expr = DUPLICATE_EXPR(copy->left.expr);
        return copy;
    case EOP_BOUND_MEMBER:
        AS_BOUND_MEMBER(copy)->object = DUPLICATE_EXPR(AS_BOUND_MEMBER(copy)->object);
        return copy;
    case EOP_MEMBER_NAME:
    case EOP_OVERLOADED:
    case EOP_OVERLOADED_MEMBER:
        return copy;
    }
    return copy;
}

/* never given back */
char far *far pascal KEEP_TEXT(char far *text)
{
    register unsigned size;
    char far *copy;
    size = STRING_LENGTH(text) + 1;
    copy = MALLOC(size);
    RTL_MEMMOVE(copy, text, size);
    return copy;
}

/* an address, a reference, or this: a conversion to a base class needs no test of it */
int far pascal IS_NEVER_NULL(EXPR pointer)
{
    if (pointer->op == EOP_CONST) return pointer->left.number ? 1 : 0;
    if (pointer->op == EOP_ADDR || pointer->op == EOP_KEEP) return 1;
    if (KIND_FLAGS[pointer->type->kind] & KF_POINTER && pointer->type->attributes & TA_REFERENCE) return 1;
    if (pointer->op == EOP_AUTO && pointer->left.symbol == FUNCTION_STATE.result_pointer) return 1;
    return 0;
}

int far pascal IS_NULL_POINTER(EXPR node)
{
    while (1) {
        if (node->op == EOP_CONST)
            return node->left.number == 0;
        if (node->op == EOP_CAST && (KIND_FLAGS[node->kind] & KF_POINTER)) {
            node = node->left.expr;
            continue;
        }
        return 0;
    }
}
