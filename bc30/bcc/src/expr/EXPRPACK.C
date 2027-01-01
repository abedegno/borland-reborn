/* in BCC: 47 at 0000 */
/* in the IDE: 176 at 0000 */
/* EXPRPACK.C: expressions that are kept: the default values of parameters and the bodies of inline functions. The nodes of an
   expression are lost when the statement ends; PACK_EXPR makes a copy that stays, and UNPACK_EXPR makes nodes of it for each use.
   A variable that the compiler made for the expression must be another one in every use. So the copy has the number of the variable
   in place of its symbol, and a comma around the whole expression says how many there are. */
#include "TREES.H"
#include "CPP.H"
#include "MEMORY.H"
#include "CLASSES.H"

#define IS_TEMPORARY(symbol)    ((symbol)->name == TEMPORARY_NAME)
#define TEMPORARY_NUMBER(node)  ((node)->w6)            /* in a kept expression, of a symbol that is 0 */
/* the temporary of a node with EF_RESULT_OBJECT has its number in the upper half of the pointer */
#define NUMBER_AS_SYMBOL(number) ((SYMBOL) ((unsigned long) (unsigned) (number) << 16 | 0xABCD))
#define NUMBER_OF_SYMBOL(symbol) ((int) FP_SEG(symbol))

unsigned TEMPORARY_COUNT;
static SYMBOL far *UNPACKED_TEMPORARIES;        /* those of the expression that is unpacked, by number; 0 until it is used */

static EXPR near pascal PACK_NODE(EXPR value)
{
    EXPR kept;
    register int op;

    if (!value)
        return 0;
    kept = KEEP_ALLOC(sizeof(struct Expr), KEEP_EXPR);
    *kept = *value;
    op = value->op;
    if (op <= EOP_ELLIPSIS) {
        if ((op == EOP_SYMBOL || op == EOP_PARAM || op == EOP_AUTO) && IS_TEMPORARY(value->left.symbol)) {
            kept->left.symbol = 0;
            TEMPORARY_NUMBER(kept) = value->left.symbol->value;
        }
        return kept;
    }
    if (value->flags & EF_RESULT_OBJECT)
        TEMPORARY_OF(kept) = NUMBER_AS_SYMBOL(TEMPORARY_OF(kept)->value);
    if (op >= EOP_VIRTUAL_CALL) switch (op) {
    case EOP_BITFIELD:
        kept->left.expr = PACK_NODE(value->left.expr);
        return kept;
    case EOP_ARGUMENT_OBJECT:
        if (IS_TEMPORARY(TEMPORARY_OF(value))) {
            TEMPORARY_OF(kept) = 0;
            TEMPORARY_NUMBER(kept) = TEMPORARY_OF(value)->value;
        }
        kept->left.expr = PACK_NODE(value->left.expr);
        return kept;
    case EOP_VIRTUAL_CALL:
        kept->right.expr = PACK_NODE(value->right.expr);
        kept->left.expr = PACK_NODE(value->left.expr);
        return kept;
    case EOP_BOUND_MEMBER:
        OFFSET_EXPR(kept) = PACK_NODE(OFFSET_EXPR(value));
        return kept;
    case EOP_IF_NOT_NULL: break;
    case EOP_MEMBER_PTR_CONVERT:
        kept->left.expr = PACK_NODE(kept->left.expr);
        return kept;
    case EOP_KEEP: break;
    case EOP_MEMBER_NAME:
    case EOP_OVERLOADED:
    case EOP_OVERLOADED_MEMBER:
        return kept;
    }
    kept->right.expr = PACK_NODE(value->right.expr);
    kept->left.expr = PACK_NODE(value->left.expr);
    return kept;
}

/* OLDER: the temporaries there were before the expression; its own are not destroyed here, but after each use */
EXPR far pascal PACK_EXPR(EXPR value, struct Destruction far *older)
{
    if (*TEMPORARIES != older && older)
        *TEMPORARIES = FORGET_DESTRUCTIONS(*TEMPORARIES, older);
    if (TEMPORARY_COUNT || value->op == EOP_COMMA)
        value = MAKE_NODE(EOP_COMMA, BASIC_TYPES[TK_VOID], MAKE_INT_CONSTANT(BASIC_TYPES[TK_VOID], TEMPORARY_COUNT), value);
    return PACK_NODE(value);
}

/* the variable for the temporary NUMBER, whose type is that of NODE */
static SYMBOL near pascal UNPACKED_TEMPORARY(int number, EXPR node)
{
    SYMBOL symbol = UNPACKED_TEMPORARIES[number];
    if (!symbol) {
        TYPE type = node->type;
        symbol = UNPACKED_TEMPORARIES[number] = NEW_TEMPORARY(type);
    }
    return symbol;
}

static EXPR near pascal UNPACK_NODE(EXPR kept)
{
    EXPR value;
    register int op;

    if (!kept)
        return 0;
    value = ALLOC_EXPR_NODE();
    *value = *kept;
    op = kept->op;
    if (op <= EOP_ELLIPSIS) {
        if ((op == EOP_SYMBOL || op == EOP_PARAM) && !kept->left.symbol) {
            int number = TEMPORARY_NUMBER(value);
            SYMBOL symbol;
            TEMPORARY_NUMBER(value) = 0;
            symbol = UNPACKED_TEMPORARY(number, kept);
            value->op = symbol->storage == SC_AUTO ? EOP_PARAM : EOP_SYMBOL;
            value->left.symbol = symbol;
        }
        return value;
    }
    if (kept->flags & EF_RESULT_OBJECT)
        TEMPORARY_OF(value) = UNPACKED_TEMPORARY(NUMBER_OF_SYMBOL(TEMPORARY_OF(kept)), kept);
    if (op >= EOP_VIRTUAL_CALL) switch (op) {
    case EOP_BITFIELD:
        value->left.expr = UNPACK_NODE(kept->left.expr);
        return value;
    case EOP_ARGUMENT_OBJECT:
        if (!TEMPORARY_OF(kept)) {
            int number = TEMPORARY_NUMBER(value);
            TEMPORARY_NUMBER(value) = 0;
            TEMPORARY_OF(value) = UNPACKED_TEMPORARY(number, kept);
        }
        value->left.expr = UNPACK_NODE(kept->left.expr);
        return value;
    case EOP_VIRTUAL_CALL:
        value->right.expr = UNPACK_NODE(kept->right.expr);
        value->left.expr = UNPACK_NODE(kept->left.expr);
        return value;
    case EOP_BOUND_MEMBER:
        OFFSET_EXPR(value) = UNPACK_NODE(OFFSET_EXPR(kept));
        return value;
    case EOP_IF_NOT_NULL: break;
    case EOP_MEMBER_PTR_CONVERT:
        value->left.expr = UNPACK_NODE(kept->left.expr);
        return value;
    case EOP_KEEP: break;
    case EOP_MEMBER_NAME:
    case EOP_OVERLOADED:
    case EOP_OVERLOADED_MEMBER:
        return value;
    }
    value->right.expr = UNPACK_NODE(kept->right.expr);
    value->left.expr = UNPACK_NODE(kept->left.expr);
    return value;
}

EXPR far pascal UNPACK_EXPR(EXPR kept)
{
    EXPR value;
    register unsigned count = 0;

    if (kept->op == EOP_COMMA) {
        count = (int) kept->left.expr->left.number;
        if (count) {
            unsigned size = count * sizeof(SYMBOL);
            UNPACKED_TEMPORARIES = HEAP_ALLOC(size);
            RTL_MEMSET(UNPACKED_TEMPORARIES, 0, size);
        }
        kept = kept->right.expr;
    }
    value = UNPACK_NODE(kept);
    if (count) {
        SYMBOL far *symbol = UNPACKED_TEMPORARIES;
        do {
            SYMBOL temporary = *symbol;
            if (temporary) {
                TYPE type = temporary->type;
                if (type->kind == TK_STRUCT && AS_STRUCT(type)->flags & STF_DESTRUCTOR)
                    DESTROY_LATER(temporary, type);
            }
            symbol++;
        } while (--count);
        HEAP_FREE(UNPACKED_TEMPORARIES);
    }
    return value;
}

/* of an expression without temporaries */
EXPR far pascal PACK_SIMPLE_EXPR(EXPR value)
{
    return PACK_NODE(value);
}

EXPR far pascal COPY_EXPR(EXPR value)
{
    return UNPACK_NODE(value);
}
