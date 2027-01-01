/* in BCC: 40 at 0000 */
/* in the IDE: 168 at 0000 */
/* SYMINFO.C: what the code generator and the output ask of symbols and types. They keep the pointers, but only these functions
   know the records. In 2.0 there were two sets of them, one for each parser (TYPEREC.C has some); now there is one record.
   A constant variable whose value is known (SC_KNOWN_CONST) has a symbol of its own, and the variable itself is its owner. */
#include "OUTPUT.H"
#include "KIND.H"
#include "INPUT.H"

void far pascal RESET_EXPR_POOL(void);

#define REAL_SYMBOL(symbol) \
    if ((symbol)->storage == SC_KNOWN_CONST) \
        symbol = (symbol)->next_of_name

void far pascal FREE_EXPRESSIONS(void)
{
    RESET_EXPR_POOL();
}

TYPE far pascal TYPE_OF_KIND(int kind)
{
    return BASIC_TYPES[kind];
}

int far pascal TYPE_ATTRIBUTES(TYPE type)
{
    return type->attributes;
}

/* a near pointer with _based */
int far pascal IS_BASED_POINTER(TYPE type)
{
    if (type->kind == TK_NEAR_PTR && type->more.base)
        return 1;
    return 0;
}

int far pascal CALL_KIND(TYPE function)
{
    return function->mode;
}

int far pascal POINTER_SEGMENT(TYPE pointer)
{
    return pointer->mode;
}

/* how many a call has, with the hidden one for a result in memory */
int far pascal COUNT_PARAMETERS(TYPE function)
{
    struct Param far *param;
    register int count;

    if (function->attributes & FF_NO_PROTOTYPE)
        return 0x7FFF;
    count = 0;
    param = function->more.params;
    while (param) {
        param = param->next;
        count++;
    }
    function = function->target;
    if ((function->kind == TK_STRUCT || function->kind == TK_MEMBER_PTR) && RETURNED_IN_MEMORY(function))
        count++;
    return count;
}

int far pascal KIND_OF_TYPE(TYPE type)
{
    return type->kind;
}

int far pascal ELEMENT_KIND(SYMBOL symbol)
{
    TYPE type;

    for (type = symbol->type; type->kind == TK_ARRAY; type = type->target)
        ;
    return type->kind;
}

void far pascal MARK_ASSIGNED(SYMBOL symbol)
{
    symbol->flags |= SYMF_ASSIGNED;
}

void far pascal SET_SYMBOL_OFFSET(SYMBOL symbol, int offset)
{
    REAL_SYMBOL(symbol);
    symbol->value = offset;
}

int far pascal SYMBOL_OFFSET(SYMBOL symbol)
{
    REAL_SYMBOL(symbol);
    return symbol->value;
}

void far pascal SET_SYMBOL_SEGMENT(SYMBOL symbol, int segment)
{
    REAL_SYMBOL(symbol);
    symbol->segment = segment;
}

int far pascal SYMBOL_SEGMENT(SYMBOL symbol)
{
    int segment;

    REAL_SYMBOL(symbol);
    segment = symbol->segment;
    if (segment == 0 && symbol->storage <= SC_BLOCK_STATIC)
        segment = DATA_SEGMENT;
    return segment;
}

void far pascal SET_SYMBOL_VARIABLE(SYMBOL symbol, unsigned variable)
{
    REAL_SYMBOL(symbol);
    symbol->w8 = variable;
}

unsigned far pascal GET_SYMBOL_VARIABLE(SYMBOL symbol)
{
    REAL_SYMBOL(symbol);
    return symbol->w8;
}

/* a member (a function or static) is for the output as a name outside of classes */
int far pascal SYMBOL_CLASS(SYMBOL symbol)
{
    byte storage = symbol->storage;

    if (storage == SC_MEMBER)
        storage = symbol->flags & SYMF_ASSIGNED ? SC_GLOBAL : SC_EXTERN;
    else if (storage == SC_KNOWN_CONST)
        storage = SC_GLOBAL;
    return storage;
}

TYPE far pascal SYMBOL_TYPE(SYMBOL symbol)
{
    return symbol->type;
}

void far pascal SET_SYMBOL_REGISTER(SYMBOL symbol, int reg)
{
    REAL_SYMBOL(symbol);
    symbol->segment = reg;
    symbol->flags |= SYMF_IN_REGISTER;
}

SYMBOL far pascal GET_STRING_SYMBOL(void)
{
    return STRING_SYMBOL;
}

int far pascal IS_THIS(SYMBOL symbol)
{
    return CPLUSPLUS && symbol->name == KEYWORDS[TOK_THIS];
}

int far pascal IS_OPERATOR_DELETE(SYMBOL symbol)
{
    return CPLUSPLUS && symbol->name == KEYWORDS[TOK_DELETE];
}

/* this of the function in work */
SYMBOL far pascal THIS_SYMBOL(void)
{
    return FUNCTION_STATE.this_symbol;
}

int far pascal IS_MEMBER(SYMBOL symbol)
{
    return symbol->storage == SC_MEMBER;
}

/* what a pointer points to, or the type of the elements of an array */
TYPE far pascal TARGET_TYPE(TYPE type)
{
    return type->kind == TK_ARRAY ? type->target : type->target;
}

int far pascal IS_STATIC_MEMBER(SYMBOL symbol)
{
    return (symbol->more_flags & MEMBER_IS_STATIC) != 0;
}
