/* in BCC: 32 at 0000 */
/* EXPRNOD2.C: making the nodes that only C++ has, copying an expression, and what is known of a pointer without the program running. */
#include "TREES.H"
#include "CPP.H"
#include "MEMORY.H"
#include "RTL.H"
#include "EXPRPARS.H"
#include "CLASSES.H"

#define INT_TYPE        BASIC_TYPES[TK_INT]
#define VOID_TYPE       BASIC_TYPES[TK_VOID]
#define MEMBER_OF(node) (*(SYMBOL far *) (node)->w14)

/* the node EOP_BOUND_MEMBER: nothing in it stands where other nodes have it */
struct BoundMember {
    int op, kind, flags, w6;
    TYPE type;
    int access;                         /* Ch: the operator that was written: EOP_ARROW, EOP_ARROW_STAR, ... */
    EXPR object;                        /* Eh */
    TYPE qualifier;                     /* 12h: the class that was named, or the class of this; 0: a virtual function is called by the table (probably) */
    SYMBOL member;                      /* 16h */
    TYPE object_class;                  /* 1Ah */
    int w1E;
};

/* node 41h: NAME as a member; OBJECT is *this, or 0 */
EXPR far pascal MAKE_MEMBER_NAME(NAME name, SYMBOL member, EXPR object)
{
    EXPR node;
    node = ALLOC_EXPR_NODE();
    node->op = EOP_MEMBER_NAME;
    node->type = INT_TYPE;
    node->kind = TK_INT;
    *(NAME far *) &node->right = name;
    MEMBER_OF(node) = member;
    node->left.expr = object;
    return node;
}

EXPR far pascal MAKE_BOUND_MEMBER(int op, EXPR object, TYPE qualifier, TYPE object_class, SYMBOL member, int w1E)
{
    struct BoundMember far *node;
    node = (struct BoundMember far *) ALLOC_EXPR_NODE();
    node->op = EOP_BOUND_MEMBER;
    node->type = VOID_TYPE;
    node->kind = TK_VOID;
    node->access = op;
    node->object = object;
    node->member = member;
    node->w1E = w1E;
    node->qualifier = qualifier;
    node->object_class = object_class;
    return (EXPR) node;
}

EXPR far pascal MAKE_VIRTUAL_CALL(EXPR object, EXPR arguments, SYMBOL function)
{
    EXPR node;
    node = ALLOC_EXPR_NODE();
    node->op = EOP_VIRTUAL_CALL;
    node->type = function->type->target;
    node->kind = function->type->target->kind;
    node->left.expr = object;
    node->right.expr = arguments;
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

/* node 40h: the object SYMBOL, which VALUE fills first */
EXPR far pascal sub_32_01C8(SYMBOL symbol, EXPR value)
{
    EXPR node;
    node = ALLOC_EXPR_NODE();
    node->op = 0x40;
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
    if (op < EOP_VIRTUAL_CALL || op == EOP_KEEP || op == EOP_MEMBER_PTR_ACCESS) {
        copy->right.expr = DUPLICATE_EXPR(copy->right.expr);
        copy->left.expr = DUPLICATE_EXPR(copy->left.expr);
        return copy;
    }
    switch (op) {
    case EOP_BITFIELD:
        copy->left.expr = DUPLICATE_EXPR(copy->left.expr);
        return copy;
    case 0x40:
        copy->left.expr = DUPLICATE_EXPR(copy->left.expr);
        return copy;
    case EOP_VIRTUAL_CALL:
        copy->right.expr = DUPLICATE_EXPR(copy->right.expr);
        copy->left.expr = DUPLICATE_EXPR(copy->left.expr);
        return copy;
    case EOP_BOUND_MEMBER:
        ((struct BoundMember far *) copy)->object = DUPLICATE_EXPR(((struct BoundMember far *) copy)->object);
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
again:
    if (node->op == EOP_CONST)
        return node->left.number == 0;
    if (node->op == EOP_CAST && (KIND_FLAGS[node->kind] & KF_POINTER)) {
        node = node->left.expr;
        goto again;
    }
    return 0;
}
