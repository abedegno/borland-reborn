/* in BCC: 3 at 0000 */
/* in the IDE: 72 at 0000 */
/* opts: -b- */
/* MEMBPTR.C: member pointers in terms of C. A pointer to a data member is a number: 1 + the offset, and in the upper half 1 + the
   offset of the pointer to a virtual base. A pointer to a member function is the address of the function, and behind it the same two
   numbers. How many of them there are depends on what MemberPtrType.bases allows: 1 no change of the object's address, 2 several
   bases, 3 virtual ones too. What is longer than an integer is a struct for the rest of the compiler: MEMBER_PTR_LAYOUTS. */
#include "TREES.H"
#include "CPP.H"
#include "MEMORY.H"
#include "OPTIONS.H"
#include "EXPRPARS.H"
#include "DECL.H"
#include "CPPFILE.H"
#include "CLASSES.H"

#define MSG_CAST_CAN_FAIL 0x178         /* Conversion to %s will fail for members of virtual base %s */
#define MPF_FAR         0x10            /* MemberPtrType.flags: to far functions */
#define VBF_WRITTEN     0xFF            /* VirtualBase.flags, all of them: it is in the table */
#define IS_FAR(type)    (AS_MEMBER_PTR(type)->flags & MPF_FAR)
#define LAYOUT_OF(type, bases) (IS_FAR(type) ? MEMBER_PTR_LAYOUTS[1][bases - 1] : MEMBER_PTR_LAYOUTS[0][bases - 1])
/* with -b- an enumeration is a byte; a local variable of it has a word for itself, or the register CL */
enum BaseKinds { ONE_BASE = 1, SEVERAL_BASES, WITH_VIRTUAL_BASES };     /* MemberPtrType.bases */
#define MAKE_UNSIGNED(number) MAKE_INT_CONSTANT(BASIC_TYPES[TK_UINT], (unsigned) (number))
NAME far pascal NEW_HIDDEN_NAME(void);                                  /* 32:0C1E */
extern TYPE VOID_FAR_POINTER, CHAR_NEAR_POINTER, CHAR_FAR_POINTER;
extern TYPE FAR_TO_NEAR_POINTER, FAR_TO_FAR_POINTER;    /* char **, outer first; behind each of them stands the one with an outer near pointer */

EXPR far pascal MEMBER_PTR_CONSTANT_IN_MEMORY(EXPR constant)
{
    SYMBOL symbol;
    TYPE type = constant->type;
    enum BaseKinds bases = AS_MEMBER_PTR(type)->bases;

    if (AS_MEMBER_PTR(type)->target->kind != TK_FUNCTION) {
        unsigned long number = (unsigned long) (unsigned) AS_MEMBER_CONST(constant)->base << 16 | (unsigned) AS_MEMBER_CONST(constant)->offset;

        type = bases == ONE_BASE ? BASIC_TYPES[TK_UINT] : BASIC_TYPES[TK_ULONG];
        return MAKE_INT_CONSTANT(type, number);
    }
    type = LAYOUT_OF(type, bases);
    symbol = DECLARE_SYMBOL(BLANK_NAME, GLOBAL_SCOPE, 0, SC_BLOCK_STATIC, type, DATA_SEGMENT, SYMF_NAMELESS | SYMF_ASSIGNED);
    SELECT_SEGMENT(DATA_SEGMENT);
    if (OPTION_ALIGN)
        ALIGN_SEGMENT(TYPE_ALIGNMENT(type));
    PLACE_SYMBOL(symbol);
    EMIT_MEMBER_PTR(constant);
    return MAKE_NAME_NODE(EOP_SYMBOL, symbol);
}

/* VALUE gets the type that stands for a member pointer */
void far pascal SIMPLIFY_MEMBER_PTR_TYPE(EXPR value)
{
    TYPE type = value->type;
    enum BaseKinds bases;
    TYPE target = AS_MEMBER_PTR(type)->target;

    bases = AS_MEMBER_PTR(type)->bases;
    if (bases == ONE_BASE) {
        if (target->kind == TK_FUNCTION) {
            value->kind = IS_FAR(type) ? TK_FAR_PTR : TK_NEAR_PTR;
            value->type = NEW_POINTER_TYPE(target, value->kind, 0, 0, 0);
            return;
        } else {
            value->kind = TK_UINT;
            value->type = BASIC_TYPES[TK_UINT];
            return;
        }
        return;
    }
    if (target->kind == TK_FUNCTION) {
        value->kind = TK_STRUCT;
        value->type = LAYOUT_OF(type, bases);
        return;
    }
    value->kind = TK_ULONG;
    value->type = BASIC_TYPES[TK_ULONG];
}

/* a table for the function of the library that converts a pointer to members of a class with virtual bases: where FROM's class has
   the pointer to each virtual base, and where TO's class has it; 0 at the end */
static EXPR near pascal MAKE_BASE_TABLE(TYPE from, TYPE to)
{
    SYMBOL table;
    TYPE from_class;
    TYPE to_class;
    struct VirtualBase far *from_bases;
    struct VirtualBase far *to_bases;
    struct VirtualBase far *base;
    struct VirtualBase far *to_base;

    table = DECLARE_SYMBOL(NEW_HIDDEN_NAME(), GLOBAL_SCOPE, 0, SC_STATIC, BASIC_TYPES[TK_UINT], DATA_SEGMENT,
                           SYMF_USED | SYMF_WARNED | SYMF_ASSIGNED);
    from_class = AS_MEMBER_PTR(from)->owner;
    to_class = AS_MEMBER_PTR(to)->owner;
    from_bases = AS_CLASS(from_class)->virtual_bases;
    to_bases = AS_CLASS(to_class)->virtual_bases;
    SELECT_SEGMENT(DATA_SEGMENT);
    ALIGN_SEGMENT(TYPE_ALIGNMENT(BASIC_TYPES[TK_UINT]));
    PLACE_SYMBOL(table);
    for (to_base = to_bases; to_base; to_base = to_base->next) {
        TYPE type;
        int place;

        if (to_base->flags & VBF_DIRECT)
            continue;
        type = to_base->type;
        for (base = from_bases; base; base = base->next)
            if (base->type == type) {
                BASE_OFFSET(from_class, type, &place);
                EMIT_INITIALIZER_VALUE(MAKE_UNSIGNED(place), 0);
                BASE_OFFSET(to_class, type, &place);
                EMIT_INITIALIZER_VALUE(MAKE_UNSIGNED(place), 0);
                base->flags = VBF_WRITTEN;
            }
    }
    for (base = from_bases; base; base = base->next)
        if (base->flags != VBF_WRITTEN)
            REPORT_WARNING(MSG_CAST_CAN_FAIL, (char far *) SPELL_TYPE(to, 0), (char far *) SPELL_TYPE(base->type, 0));
    EMIT_INITIALIZER_VALUE(MAKE_UNSIGNED(0), 0);
    return MAKE_SYMBOL_NODE(table);
}

/* a word of OBJECT */
#define MAKE_WORD_NODE(node, object, place) \
    node = MAKE_SYMBOL_NODE(object); \
    node->type = BASIC_TYPES[TK_UINT]; \
    node->kind = TK_UINT; \
    node->right.offset = place

/* OBJECT = VALUE, converted to TYPE. OFFSET, BASE: what the conversion adds to the two numbers */
static EXPR near pascal STORE_MEMBER_PTR(EXPR value, register int offset, int base, TYPE type, SYMBOL object)
{
    TYPE from = value->type;
    TYPE to = type;
    enum BaseKinds from_bases = AS_MEMBER_PTR(from)->bases;
    enum BaseKinds to_bases = AS_MEMBER_PTR(to)->bases;
    int is_function = AS_MEMBER_PTR(from)->target->kind == TK_FUNCTION;
    EXPR word;
    EXPR result;
    int place;

    result = object->storage == SC_MEMBER ? MAKE_NAME_NODE(EOP_SYMBOL, object) : MAKE_SYMBOL_NODE(object);
    result = CONVERT_EXPR_TO_TYPE(result, type);
    if (to_bases < from_bases)
        value->type = to;
    else
        result->type = from;
    result = LOWER_CPP_EXPR(result);
    value = LOWER_CPP_EXPR(value);
    value = MAKE_NODE(EOP_ASSIGN, result->type, result, value);
    if (to_bases < from_bases || to_bases == ONE_BASE)
        return value;
    if (is_function)
        place = KIND_SIZES[IS_FAR(from) ? TK_FAR_PTR : TK_NEAR_PTR].size;
    else
        place = 0;
    if (from_bases < to_bases) {
        if (from_bases < SEVERAL_BASES || offset) {
            MAKE_WORD_NODE(word, object, place);
            word = MAKE_CHECKED_NODE(from_bases == ONE_BASE ? EOP_ASSIGN : EOP_ADD_ASSIGN, word, MAKE_UNSIGNED(offset));
            value = MAKE_NODE(EOP_COMMA, BASIC_TYPES[TK_VOID], value, word);
        }
        if (to_bases == WITH_VIRTUAL_BASES) {
            MAKE_WORD_NODE(word, object, place + 2);
            word = MAKE_CHECKED_NODE(EOP_ASSIGN, word, MAKE_UNSIGNED(base));
            value = MAKE_NODE(EOP_COMMA, BASIC_TYPES[TK_VOID], value, word);
        }
        return value;
    }
    if (from_bases == WITH_VIRTUAL_BASES && AS_CLASS(AS_MEMBER_PTR(from)->owner)->flags & STF_VIRTUAL_BASES) {
        EXPR numbers;
        EXPR table;

        MAKE_WORD_NODE(numbers, object, place);
        table = MAKE_NODE(EOP_ADDR, VOID_FAR_POINTER, MAKE_BASE_TABLE(from, to), 0);
        result = CALL_LIBRARY(CAST_MEMBER_PTR, ADDRESS_OF(numbers), table, MAKE_UNSIGNED(MEMBER_PTR_SIZE(to)), MAKE_UNSIGNED(offset),
                              MAKE_UNSIGNED(base), 0L);
        CAST_MEMBER_PTR->flags |= SYMF_USED;
    } else if (offset) {
        MAKE_WORD_NODE(word, object, place);
        word = MAKE_CHECKED_NODE(EOP_ADD_ASSIGN, word, MAKE_UNSIGNED(offset));
        result = MAKE_CONDITION(CONVERT_EXPR_TO_TYPE(MAKE_SYMBOL_NODE(object), type));
        result = MAKE_IF(result, word, 1);
    }
    return MAKE_NODE(EOP_COMMA, BASIC_TYPES[TK_VOID], value, result);
}

/* EOP_MEMBER_PTR_CONVERT */
EXPR far pascal LOWER_MEMBER_PTR_CONVERSION(EXPR value)
{
    TYPE type;
    enum BaseKinds from_bases;
    enum BaseKinds to_bases;
    register int offset;
    register int base;

    if (!AS_MEMBER_CONST(value)->offset && !AS_MEMBER_CONST(value)->base)
        return value->left.expr;
    if (value->left.expr->op == EOP_MEMBER_PTR_CONVERT) {
        EXPR inner = value->left.expr;
        TYPE inner_type = inner->type;

        value->left.expr = LOWER_MEMBER_PTR_CONVERSION(inner);
        value->left.expr->kind = TK_MEMBER_PTR;
        value->left.expr->type = inner_type;
    }
    type = value->type;
    offset = AS_MEMBER_CONST(value)->offset;
    base = AS_MEMBER_CONST(value)->base;
    value = value->left.expr;
    if (value->op == EOP_MEMBER_PTR_CONST)
        return ADJUST_MEMBER_PTR(value, offset, base, type);
    from_bases = AS_MEMBER_PTR(value->type)->bases;
    to_bases = AS_MEMBER_PTR(type)->bases;
    if (AS_MEMBER_PTR(type)->target->kind == TK_FUNCTION) {
        SYMBOL copy;

        if (from_bases == ONE_BASE && to_bases == ONE_BASE) {
            value->type = type;
            SIMPLIFY_MEMBER_PTR_TYPE(value);
            return value;
        }
    through_memory:
        copy = NEW_TEMPORARY(type);
        copy->flags |= SYMF_USED | SYMF_WARNED;
        value = STORE_MEMBER_PTR(value, offset, base, type, copy);
        value = MAKE_NODE(EOP_COMMA, type, value, MAKE_SYMBOL_NODE(copy));
    } else {
        EXPR change;

        if (from_bases == WITH_VIRTUAL_BASES && to_bases == WITH_VIRTUAL_BASES && AS_CLASS(AS_MEMBER_PTR(value->type)->owner)->flags & STF_VIRTUAL_BASES)
            goto through_memory;
        SIMPLIFY_MEMBER_PTR_TYPE(value);
        switch (to_bases) {
        case ONE_BASE:
        case SEVERAL_BASES:
            change = MAKE_UNSIGNED(offset);
            break;
        case WITH_VIRTUAL_BASES:
            change = MAKE_INT_CONSTANT(BASIC_TYPES[TK_ULONG], (unsigned long) (unsigned) base << 16 | (unsigned) offset);
        }
        value = CONVERT_FOR_ASSIGNMENT(value, change->type, 1);
        if (change->left.number)
            value = MAKE_CHECKED_NODE(EOP_ADD, value, change);
    }
    return value;
}

/* an assignment with EOP_MEMBER_PTR_CONVERT on the right: no temporary is needed */
EXPR far pascal LOWER_MEMBER_PTR_ASSIGNMENT(EXPR value)
{
    EXPR conversion = value->right.expr;

    value = STORE_MEMBER_PTR(conversion->left.expr, AS_MEMBER_CONST(conversion)->offset, AS_MEMBER_CONST(conversion)->base,
                             value->left.expr->type, value->left.expr->left.symbol);
    return value;
}

/* the part of VALUE at OFFSET, which has TYPE */
static EXPR near pascal PART_OF_VALUE(EXPR value, int offset, TYPE type)
{
    TYPE pointer_type;

    value = CONVERT_EXPR_TO_TYPE(value, type);
    value = ADDRESS_OF(value);
    pointer_type = value->type;
    pointer_type = NEW_POINTER_TYPE(type, pointer_type->kind, pointer_type->attributes, 0, pointer_type->mode);
    if (offset) {
        value = MAKE_NODE(EOP_ADD, pointer_type, value, MAKE_UNSIGNED(offset));
        value = SIMPLIFY_EXPRESSION(value);
    }
    return MAKE_CHECKED_NODE(EOP_DEREF, value, 0);
}

/* == and !=, word by word */
EXPR far pascal LOWER_MEMBER_PTR_COMPARISON(EXPR value)
{
    int op = value->op;
    TYPE result_type = value->type;
    EXPR left = value->left.expr;
    EXPR right = value->right.expr;
    TYPE type = left->type;
    EXPR result;
    EXPR part;
    EXPR first;
    EXPR right_first;
    register int offset;
    register unsigned size;

    if (left->op == EOP_MEMBER_PTR_CONST) {
        if (right->op == EOP_MEMBER_PTR_CONST) {
            int is_same = AS_MEMBER_CONST(left)->member == AS_MEMBER_CONST(right)->member &&
                          AS_MEMBER_CONST(left)->offset == AS_MEMBER_CONST(right)->offset &&
                          AS_MEMBER_CONST(left)->table_pointer == AS_MEMBER_CONST(right)->table_pointer &&
                          AS_MEMBER_CONST(left)->base == AS_MEMBER_CONST(right)->base &&
                          AS_MEMBER_CONST(left)->virtual_index == AS_MEMBER_CONST(right)->virtual_index;

            if (op == EOP_NE)
                is_same ^= 1;
            value = MAKE_INT_CONSTANT(result_type, is_same);    /* only read in the code: the node is lost, and RESULT and FIRST have no value */
            goto done;
        }
        left = right;
        right = value->left.expr;
    }
    if (AS_MEMBER_PTR(type)->target->kind != TK_FUNCTION || AS_MEMBER_PTR(type)->bases == ONE_BASE) {
        value->right.expr = LOWER_CPP_EXPR(value->right.expr);
        value->left.expr = LOWER_CPP_EXPR(value->left.expr);
        return value;
    }
    size = MEMBER_PTR_SIZE(type);
    offset = 0;
    result = 0;
    left = EVALUATE_ONCE(left, &first);
    if (right->op == EOP_MEMBER_PTR_CONST) {
        if (!AS_MEMBER_CONST(right)->member) {
            do {
                part = PART_OF_VALUE(DUPLICATE_EXPR(left), offset, BASIC_TYPES[TK_UINT]);
                result = result ? MAKE_CHECKED_NODE(EOP_OR, result, part) : part;
                offset += 2;
            } while (size -= 2);
            if (op == EOP_EQ)
                result = MAKE_CHECKED_NODE(EOP_NOT, result, 0);
            goto done;
        }
        right = MEMBER_PTR_CONSTANT_IN_MEMORY(right);
    }
    right = EVALUATE_ONCE(right, &right_first);
    if (right_first)
        first = first ? MAKE_NODE(EOP_COMMA, BASIC_TYPES[TK_VOID], first, right_first) : right_first;
    do {
        EXPR left_part = PART_OF_VALUE(DUPLICATE_EXPR(left), offset, BASIC_TYPES[TK_UINT]);
        EXPR right_part = PART_OF_VALUE(DUPLICATE_EXPR(right), offset, BASIC_TYPES[TK_UINT]);

        part = MAKE_CHECKED_NODE(op, left_part, right_part);
        result = result ? MAKE_CHECKED_NODE(op == EOP_EQ ? EOP_ANDAND : EOP_OROR, result, part) : part;
        offset += 2;
    } while (size -= 2);
done:
    if (first)
        result = MAKE_NODE(EOP_COMMA, result->type, first, result);
    return result;
}

/* the address of a virtual function, read from the table of OBJECT (a pointer): what LOWER_VIRTUAL_CALL in CPPEXPR.C has written out
   in it. Nothing calls this. */
EXPR far pascal VIRTUAL_FUNCTION_ADDRESS(SYMBOL function, EXPR object)
{
    TYPE type;
    TYPE owner;
    TYPE char_pointer;
    EXPR value;
    TYPE table_type;
    TYPE slot_type;
    int distance;
    register int place;
    register int is_near;

    owner = AS_MEMBER(function)->owner;
    type = function->type;
    object = CONVERT_FOR_ASSIGNMENT(object, type->more.params->type, 1);
    is_near = object->kind == TK_NEAR_PTR ? 1 : 0;
    if (object->op == EOP_ERROR)
        return object;
    char_pointer = is_near ? CHAR_NEAR_POINTER : CHAR_FAR_POINTER;
    value = DUPLICATE_EXPR(object);
    place = FIND_VTABLE_POINTER(AS_MEMBER(function)->owner)->value;
    if (place)
        value = MAKE_CHECKED_NODE(EOP_ADD, CONVERT_EXPR_TO_TYPE(value, char_pointer), MAKE_UNSIGNED(place));
    table_type = AS_CLASS(owner)->flags & STF_FAR_OBJECT ? (&FAR_TO_FAR_POINTER)[is_near] : (&FAR_TO_NEAR_POINTER)[is_near];
    value = MAKE_CHECKED_NODE(EOP_DEREF, CONVERT_FOR_ASSIGNMENT(value, table_type, 1), 0);
    distance = (byte) (function->flags & SYMF_FAR ? DIST_FAR : DIST_NEAR);
    slot_type = MAKE_POINTER_TYPE(type, 0, 0, distance);
    if (AS_MEMBER(function)->flags & FNF_DISPATCHED) {
        SYMBOL dispatch = AS_CLASS(owner)->flags & STF_FAR_OBJECT ? DISPATCH_FAR : DISPATCH_NEAR;
        TYPE result_type;

        value = CALL_LIBRARY(dispatch, value, MAKE_INT_CONSTANT(BASIC_TYPES[TK_INT], AS_MEMBER(function)->virtual_index), (EXPR) 0);
        result_type = MAKE_POINTER_TYPE(slot_type, 0, 0, DIST_FAR);
        value = CONVERT_EXPR_TO_TYPE(value, result_type);
    } else {
        place = AS_MEMBER(function)->virtual_index - 1;
        if (place)
            value = MAKE_CHECKED_NODE(EOP_ADD, value, MAKE_UNSIGNED(place));
    }
    value = MAKE_NODE(EOP_DEREF, table_type, value, 0);
    return value;
}
