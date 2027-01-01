/* in BCC: 37 at 0000 */
/* in the IDE: 165 at 0000 */
/* opts: -b- */
/* KEEPCONV.C: the addresses in the kept memory become numbers before it is written to a file of precompiled headers, and addresses
   again when it has been read. A byte before each record says what it is (KEEP_...). For each kind there is a function here that
   converts the addresses in a record and returns how long it is. */
#include "TREES.H"
#include "CPP.H"
#include "MEMORY.H"
#include "TOKEN.H"
#include "TYPES.H"
#include "TYPEPOOL.H"
#include "CLASSES.H"
#include "PCH.H"
#include "STREAM.H"

/* of TK_TEMPLATE_PARAM: struct TemplateParamType in BASES.C */
#define TEMPLATE_PARAM_NAME(type) (*(SYMBOL far *) ((char far *) (type) + 4))
#define OFFSET_OF(pointer)      (*(unsigned *) &(pointer))
#define CONVERT(pointer)        CONVERT_POINTER((void far *far *) &(pointer))

static int TO_NUMBERS;                  /* the direction */
static void (far pascal *CONVERT_POINTER)(void far *far *pointer);

enum StorageClass { STORAGE_NONE, STORAGE_LAST = SC_INLINE };      /* SC_...; a byte, as this file is compiled with -b- */

static int near pascal CONVERT_TYPE(TYPE type)
{
    int kind = type->kind;

    switch (kind) {
    case TK_VOID:
        break;
    case TK_NEAR_PTR:
    case TK_SEG_PTR:
    case TK_FAR_PTR:
    case TK_HUGE_PTR:
        CONVERT(type->target);
        CONVERT(type->more.base);
        break;
    case TK_ARRAY:
        CONVERT(type->target);
        break;
    case TK_FUNCTION:
        CONVERT(type->target);
        CONVERT(type->more.params);
        break;
    case TK_STRUCT:
        CONVERT(AS_CLASS(type)->members);
        CONVERT(AS_CLASS(type)->tag);
        if (CPLUSPLUS) {
            CONVERT(AS_CLASS(type)->bases);
            CONVERT(AS_CLASS(type)->friends);
            CONVERT(AS_CLASS(type)->scope);
            CONVERT(AS_CLASS(type)->published);
            CONVERT(AS_CLASS(type)->vtable);
            CONVERT(AS_CLASS(type)->expansion);
            CONVERT(AS_CLASS(type)->virtual_bases);
        }
        break;
    case TK_ENUM:
        CONVERT(ENUM_CONSTANTS(type));
        CONVERT(ENUM_TAG(type));
        CONVERT(AS_ENUM(type)->base);
        break;
    case TK_MEMBER_PTR:
        CONVERT(AS_MEMBER_PTR(type)->target);
        CONVERT(AS_MEMBER_PTR(type)->owner);
        break;
    case TK_TEMPLATE_PARAM:
        CONVERT(TEMPLATE_PARAM_NAME(type));
        break;
    }
    return RECORD_SIZES[kind];
}

/* The type of a symbol is needed here to know what the symbol has, so its address is converted last on the way to numbers, and first
   on the way back. */
static int near pascal CONVERT_SYMBOL(SYMBOL symbol)
{
    enum StorageClass storage = symbol->storage;
    int size = SYMBOL_SIZES[storage];

    if (symbol->flags & SYMF_CLASS_MEMBER) {
        if (storage == SC_ENUM_CONST) {
            size = ENUM_CONSTANT_SIZE;
            CONVERT(AS_MEMBER(symbol)->owner);
        } else {
            if (storage != SC_MEMBER)
                CONVERT(symbol->next);
            size = ENUM_CONSTANT_SIZE;
            CONVERT(AS_MEMBER(symbol)->owner);
        }
    }
    if (!TO_NUMBERS) {
        CONVERT(symbol->next_of_name);
        CONVERT(symbol->name);
        CONVERT(symbol->type);
        CONVERT(symbol->all_next);
    }
    switch (storage) {
    case SC_GLOBAL:
    case SC_EXTERN:
    case SC_STATIC:
    case SC_BLOCK_STATIC:
        if (CPLUSPLUS && symbol->type->kind == TK_FUNCTION) {
            size = sizeof(struct FunctionSymbol);
            CONVERT(AS_FUNCTION(symbol)->overloaded);
            CONVERT(AS_FUNCTION(symbol)->template_params);
            if (AS_FUNCTION(symbol)->flags & FNF_FROM_TEMPLATE)
                CONVERT(AS_FUNCTION(symbol)->body);
        }
        break;
    case SC_AUTO:
    case SC_PARAM:
        break;
    case SC_INTRINSIC:
        if (CPLUSPLUS)
            size = sizeof(struct FunctionSymbol);
        break;
    case SC_TYPEDEF:
    case SC_TAG:
        if (symbol->flags & SYMF_CLASS_MEMBER)
            size = SYMBOL_SIZES[SC_MEMBER];
        break;
    case SC_ENUM_CONST:
        CONVERT(symbol->next);
        break;
    case SC_MEMBER:
        CONVERT(symbol->next);
        if (CPLUSPLUS) {
            if (symbol->type->kind == TK_FUNCTION) {
                CONVERT(AS_MEMBER(symbol)->overloaded);
                size = sizeof(struct MemberSymbol);
            } else
                size = SYMBOL_SIZES[SC_MEMBER];
        }
        break;
    case SC_ALIAS:
        CONVERT(symbol->next);
        break;
    case SC_TEMPLATE:
        CONVERT(AS_TEMPLATE(symbol)->parameters);
        CONVERT(AS_TEMPLATE(symbol)->w28);
        CONVERT(AS_TEMPLATE(symbol)->members);
        CONVERT(AS_TEMPLATE(symbol)->expansions);
        break;
    case SC_TEMPLATE_VALUE:
        CONVERT(VALUE_ARGUMENT(symbol));
        break;
    }
    if (TO_NUMBERS) {
        CONVERT(symbol->next_of_name);
        CONVERT(symbol->name);
        CONVERT(symbol->type);
        CONVERT(symbol->all_next);
    }
    return size;
}

static int near pascal CONVERT_SCOPE(SCOPE scope)
{
    CONVERT(scope->outer);
    if (scope->kind == SCOPE_CLASS)
        CONVERT(scope->type);
    return sizeof(struct Scope);
}

static int near pascal CONVERT_NAME(NAME name)
{
    CONVERT(name->next);
    CONVERT(name->symbols);
    if (name->macro != NO_MACRO)
        CONVERT(name->macro);
    return name->length + sizeof(struct Name);
}

static int near pascal CONVERT_PARAM(struct Param far *param)
{
    CONVERT(param->next);
    CONVERT(param->name);
    CONVERT(param->type);
    if (CPLUSPLUS)
        CONVERT(param->default_value);
    return PARAM_RECORD_SIZE;
}

static int near pascal CONVERT_EXPR(EXPR value)
{
    int op;

    if (!value)
        return 0;
    CONVERT(value->type);
    op = value->op;
    if (op <= EOP_ELLIPSIS || op >= EOP_VIRTUAL_CALL) {
        switch (op) {
        case EOP_SYMBOL:
        case EOP_REGISTER:
        case EOP_PARAM:
        case EOP_AUTO:
        case EOP_OVERLOADED:
            CONVERT(value->left.symbol);
            return sizeof(struct Expr);
        case EOP_CONST:
            return sizeof(struct Expr);
        case EOP_REAL_CONST:
        case EOP_ELLIPSIS:
            return sizeof(struct Expr);
        case EOP_MEMBER_PTR_CONST:
            /* It does not return here, so member is converted twice, and offset and base as if they were an address (only read in the
               code) */
            CONVERT(AS_MEMBER_CONST(value)->member);
            break;
        case EOP_BITFIELD:
            CONVERT(value->left.expr);
            return sizeof(struct Expr);
        case EOP_ARGUMENT_OBJECT:
            CONVERT(value->left.expr);
            return sizeof(struct Expr);
        case EOP_VIRTUAL_CALL:
            CONVERT(AS_VIRTUAL_CALL(value)->object);
            CONVERT(AS_VIRTUAL_CALL(value)->arguments);
            return sizeof(struct Expr);
        case EOP_BOUND_MEMBER:
            CONVERT(AS_BOUND_MEMBER(value)->object);
            CONVERT(AS_BOUND_MEMBER(value)->qualifier);
            CONVERT(AS_BOUND_MEMBER(value)->used_in);
            CONVERT(AS_BOUND_MEMBER(value)->function);
            return sizeof(struct Expr);
        case EOP_IF_NOT_NULL:
            break;
        case EOP_MEMBER_PTR_CONVERT:
            CONVERT(value->left.expr);
            return sizeof(struct Expr);
        case EOP_MEMBER_NAME:
        case EOP_OVERLOADED_MEMBER:
            CONVERT(AS_MEMBER_NAME(value)->name);
            CONVERT(AS_MEMBER_NAME(value)->member);
            CONVERT(AS_MEMBER_NAME(value)->qualifier);
            return sizeof(struct Expr);
        case EOP_KEEP:
            CONVERT(value->left.expr);
            return sizeof(struct Expr);
        }
    }
    CONVERT(value->right.expr);
    CONVERT(value->left.expr);
    return sizeof(struct Expr);
}

static int near pascal CONVERT_VIRTUAL_BASE(struct VirtualBase far *base)
{
    CONVERT(base->next);
    CONVERT(base->type);
    return sizeof(struct VirtualBase);
}

static int near pascal CONVERT_CLASS_LIST(struct ClassList far *list)
{
    CONVERT(list->next);
    CONVERT(list->type);
    return sizeof(struct ClassList);
}

/* functions that are needed, and tables of virtual functions */
static int near pascal CONVERT_SYMBOL_LIST(struct SymbolList far *list)
{
    CONVERT(list->next);
    CONVERT(list->symbol);
    return sizeof(struct SymbolList);
}

static int near pascal CONVERT_FRIEND_FUNCTION(struct FriendFunction far *list)
{
    CONVERT(list->next);
    CONVERT(list->function);
    CONVERT(list->classes);
    return sizeof(struct FriendFunction);
}

static int near pascal CONVERT_TEMPLATE_ARGUMENT(struct TemplateArgument far *argument)
{
    CONVERT(argument->next);
    CONVERT(argument->what.type);
    return sizeof(struct TemplateArgument);
}

static int near pascal CONVERT_TEMPLATE_PARAM(struct TemplateParam far *param)
{
    CONVERT(param->next);
    CONVERT(param->name);
    if (param->is_value) {
        CONVERT(param->type);
        CONVERT(param->default_value);
    }
    return sizeof(struct TemplateParam);
}

static int near pascal CONVERT_EXPANSION(struct Expansion far *expansion)
{
    CONVERT(expansion->next);
    CONVERT(expansion->type);
    CONVERT(expansion->outer);
    CONVERT(expansion->function);
    CONVERT(expansion->template);
    CONVERT(expansion->arguments);
    return sizeof(struct Expansion);
}

static int near pascal CONVERT_WAITING_EXPANSION(struct WaitingExpansion far *list)
{
    CONVERT(list->next);
    CONVERT(list->expansion);
    return sizeof(struct WaitingExpansion);
}

static int near pascal CONVERT_TEMPLATE_MEMBER(struct TemplateMember far *member)
{
    CONVERT(member->next);
    CONVERT(member->name);
    CONVERT(member->type);
    CONVERT(member->parameters);
    return sizeof(struct TemplateMember);
}

static int near pascal CONVERT_POINTER_TYPES(struct TypeBlock far *block)
{
    int size = RECORD_SIZES[TK_FAR_PTR];
    int left;
    char far *type;

    CONVERT(block->next);
    left = block->used;
    type = (char far *) (block + 1);
    while (left) {
        CONVERT(((TYPE) type)->target);
        CONVERT(((TYPE) type)->more.base);
        left--;
        OFFSET_OF(type) = OFFSET_OF(type) + size;
    }
    return block->size * size + sizeof(struct TypeBlock);
}

/* the records from RECORD to END, an offset in the same segment, or to the mark KEEP_END_OF_CHUNK */
void far pascal CONVERT_KEEP_RECORDS(char far *record, unsigned end, int to_numbers)
{
    TO_NUMBERS = to_numbers;
    CONVERT_POINTER = to_numbers ? (void (far pascal *)(void far *far *)) KEEP_ADDRESS_TO_NUMBER : KEEP_NUMBER_TO_ADDRESS;
    do {
        unsigned what = (unsigned) *(byte far *) record++;
        switch (what) {
        case KEEP_SCOPE:
            record += CONVERT_SCOPE((SCOPE) record);
            break;
        case KEEP_TYPE:
            record += CONVERT_TYPE((TYPE) record);
            break;
        case KEEP_SYMBOL:
            record += CONVERT_SYMBOL((SYMBOL) record);
            break;
        case KEEP_NAME:
            record += CONVERT_NAME((NAME) record);
            break;
        case KEEP_PARAM:
            record += CONVERT_PARAM((struct Param far *) record);
            break;
        case KEEP_EXPR:
            record += CONVERT_EXPR((EXPR) record);
            break;
        case KEEP_MACRO:                /* the first byte is the number of its parameters, which can be 0 */
            do
                record++;
            while (*record);
            record++;
            break;
        case KEEP_BASE_NAME:
        case KEEP_FILE_NAME:
            while (*record)
                record++;
            record++;
            break;
        case KEEP_END_OF_CHUNK:
            return;
        case KEEP_BASE:
            record += CONVERT_VIRTUAL_BASE((struct VirtualBase far *) record);
            break;
        case KEEP_CLASS_LIST:
            record += CONVERT_CLASS_LIST((struct ClassList far *) record);
            break;
        case KEEP_FRIEND_FUNCTION:
            record += CONVERT_FRIEND_FUNCTION((struct FriendFunction far *) record);
            break;
        case KEEP_SYMBOL_LIST:
            record += CONVERT_SYMBOL_LIST((struct SymbolList far *) record);
            break;
        case KEEP_POINTER_TYPES:
            record += CONVERT_POINTER_TYPES((struct TypeBlock far *) record);
            break;
        case KEEP_TEMPLATE_ARGUMENT:
            record += CONVERT_TEMPLATE_ARGUMENT((struct TemplateArgument far *) record);
            break;
        case KEEP_TEMPLATE_PARAM:
            record += CONVERT_TEMPLATE_PARAM((struct TemplateParam far *) record);
            break;
        case KEEP_EXPANSION:
            record += CONVERT_EXPANSION((struct Expansion far *) record);
            break;
        case KEEP_WAITING_EXPANSION:
            record += CONVERT_WAITING_EXPANSION((struct WaitingExpansion far *) record);
            break;
        case KEEP_TEMPLATE_MEMBER:
            record += CONVERT_TEMPLATE_MEMBER((struct TemplateMember far *) record);
            break;
        case KEEP_TOKENS:
            record += CONVERT_TOKENS(record, CONVERT_POINTER);
            break;
        }
    } while ((unsigned) record < end);
}

/* the opposite of KEEP_ADDRESS_TO_NUMBER in MEMORY.C: the upper half is the number of a chunk, and becomes the segment where that
   chunk is now */
void far pascal KEEP_NUMBER_TO_ADDRESS(void far *far *address)
{
    void far *pointer = *address;
    struct SavedChunk far *chunk;

    if (pointer) {
        chunk = KEEP_CHUNKS + (((unsigned *) &pointer)[1] - 1);
        ((unsigned far *) address)[0] += chunk->start;
        ((unsigned far *) address)[1] = chunk->segment;
    }
}
