/* in BCC: 41 at 0000 */
/* opts: -d -b- */
/* DEBUGREC.C: what the object file says to Turbo Debugger with -v: COMENT records (OMF.H has their classes and numbers) with the
   types, the symbols and the scopes. With -S they come out as ?debug C.
   A type is written once, after the types that it consists of, and gets a number, which is in Type.debug_id from then on; those of
   the basic types are fixed. The members of structures and enumerations are numbered too, and a type says which is its first. But
   the records with members are only written at the end (EMIT_PENDING_MEMBERS): EMIT_DEBUG_TYPE counts the members, and puts the type
   on a list. So both functions that write members can also just count.
   A class that is used in a function, and is not declared there, is not written at once: DEBUG_ELSEWHERE in its number says so, and
   it is written with the symbols of the scope that has it, or of the file. */
#include "TREES.H"
#include "CPP.H"
#include "SYMCLASS.H"
#include "OPTIONS.H"
#include "MEMORY.H"
#include "DECL.H"
#include "OUTPUT.H"
#include "COMPILER.H"
#include "OMF.H"

#define FULL_RECORD     4000            /* a record with more bytes is ended, and another one begins */
#define PARAMS_IN_RECORD 64             /* a power of 2 */
#define LEAVE_ONLY      0xFFFE          /* in place of a scope: it has no symbols */

/* members of records that TREES.H does not have */
#define DEBUG_CLASS(type)       (*(unsigned far *) ((char far *) (type) + 0x14))        /* the number of a class of C++ */
#define DEBUG_ELSEWHERE 0x8000
#define CLASS_NUMBER(type)      (DEBUG_CLASS(type) & 0x7FFF)
#define BASE_LIST(type)         (*(struct BaseClass far *far *) ((char far *) (type) + 0x10))
struct BaseClass {
    struct BaseClass far *next;
    TYPE type;                          /* 4h */
    int w8;
    byte flags;                         /* Ah */
};
#define BASE_VIRTUAL    0x04
/* StructType.flags */
#define STF_VIRTUAL     0x1000          /* it has virtual functions; the pointer to their table is in it or in its first base */
#define STF_RELATIVES   0x800           /* it has bases or virtual functions, or is a base itself */
/* the debugger is told about these as classes, and about the others as structures */
#define IS_CLASS(type)  (CPLUSPLUS && AS_STRUCT(type)->flags & (STF_RELATIVES | STF_CLASS))

#define NEXT_OVERLOAD(symbol)   (*(SYMBOL far *) ((byte far *) (symbol) + 0x2C))        /* of a member function */
#define VIRTUAL_INDEX(symbol)   (*(unsigned far *) ((byte far *) (symbol) + 0x2A))      /* of a member function: 0 when it is not virtual */
#define PLAIN_FUNCTION_KIND(symbol) (*((byte far *) (symbol) + 0x2B))                   /* as FUNCTION_KIND, not of a member */
/* Symbol.more_flags of a member, FUNCTION_FLAGS of any other function */
#define FNF_HIDDEN      0x04            /* the compiler made it, and the debugger does not see it (probably) */
#define FNF_STATIC_DATA 0x08            /* a static data member */
#define FNF_INLINE      0x10
#define FNF_HAS_CODE    0x40            /* an inline function that is also needed as any other */
/* Symbol.flags */
#define SYMF_IN_REGISTER 0x4000         /* of a variable of a function: Symbol.segment is its register */
#define SYMF_AT_NAME    0x4000          /* of a static symbol: it has a name with @ in the output */
#define SYMF_MANGLED    0x200           /* its name in the output has the class or the types in it */
#define SYMF_DEFINED    0x40            /* of a static symbol */
#define SYMBOL_LONG(symbol) (*(long far *) &(symbol)->value)
/* with -b- an enumeration is a byte, and a local variable of it has a word for itself */
enum StorageClass { STORAGE_NONE = 0, STORAGE_LAST = SC_INLINE };
enum FunctionKind { KIND_PLAIN = 0, KIND_OPERATOR = 1 };
struct MemberPlace { unsigned offset; byte bit, width; };       /* Symbol.value of a member; width is 0 when it is not a bit field */

/* a type whose members are still to be written */
struct PendingType {
    struct PendingType far *next;
    TYPE type;
};

static struct PendingType far *LAST_PENDING;
static struct PendingType far *FIRST_PENDING;
static SCOPE DEBUG_SCOPE;               /* whose symbols are written; 0 for the file */
static int NEXT_DEBUG_CLASS;
static int NEXT_DEBUG_TYPE;
static int MEMBER_COUNT;                /* how many members are written or counted so far */
static unsigned PARAM_COUNT;            /* in the present record */

/* by FUNCTION_KIND */
static byte MEMBER_KINDS[] = { TDM_METHOD, TDM_METHOD, TDM_CONVERSION, TDM_CONSTRUCTOR, TDM_DESTRUCTOR };

#define SCOPE_CLASS     1                /* Scope.kind; COMPILER.H has the others */

SYMBOL far pascal FIND_VTABLE_POINTER(TYPE type);          /* 43:0000: the pointer to virtual functions */
int far pascal DEBUG_REGISTER_CODE(char number);
extern NAME THIS_NAME, RESULT_POINTER_NAME, TEMPLATE_NAME;

/* begins another record of this class when the present one is long */
static void near pascal OBJ_SPLIT_RECORD(unsigned class)
{
    if (OBJ_RECORD_LENGTH() > FULL_RECORD) {
        OBJ_WRITE_RECORD(OMF_COMENT);
        OBJ_RESET_RECORD();
        OBJ_PUT_WORD(class);
    }
}

/* where the symbol is defined; only known with -R */
void far pascal OBJ_PUT_DEFINITION_PLACE(SYMBOL symbol)
{
    int file, line;

    file = symbol->defined_file;
    line = symbol->defined_line;
    OBJ_PUT_INDEX(file);
    if (file)
        OBJ_PUT_WORD(line);
}

/* the address of a static symbol */
static void near pascal PUT_STATIC_ADDRESS(SYMBOL symbol)
{
    unsigned group, segment;

    SEGMENT_AND_GROUP_NUMBER(symbol->segment, &group, &segment);
    OBJ_PUT_INDEX(group ? group : 0);           /* match: group alone would be the same */
    OBJ_PUT_INDEX(segment);
    OBJ_PUT_WORD(symbol->value);
}

/* a static symbol in the list that is being made; 0 when it does not belong there. The callers take that for "nothing is in the
   record", even when others are: these can get lost at the end of the list (only read in the code) */
static int near pascal PUT_STATIC_SYMBOL(SYMBOL symbol)
{
    TYPE type;
    int flags;

    if (symbol->flags & SYMF_AT_NAME)
        return 0;
    OBJ_SPLIT_RECORD(COM_SYMBOLS);
    type = symbol->type;
    flags = TDS_STATIC;
    if (type->kind == TK_FUNCTION) {
        if (ASSEMBLY_OUTPUT)
            return 0;
        if (CPLUSPLUS && symbol->storage != SC_MEMBER && NEXT_OVERLOAD(symbol))
            return 0;
        if (symbol->flags & SYMF_ASSIGNED)              /* its body is here */
            flags |= FRAME_FLAGS[type->mode];
    }
    OBJ_PUT_SYMBOL_NAME(symbol);
    OBJ_PUT_INDEX(type->debug_id);
    OBJ_PUT_BYTE(flags);
    PUT_STATIC_ADDRESS(symbol);
    OBJ_PUT_DEFINITION_PLACE(symbol);
    return 1;
}

/* the members of a structure, or only their count; the number of the first one. What the offsets of bit fields leave free has to be
   written as well, as a bit field without a name. */
static int near pascal EMIT_MEMBERS(TYPE type, int write)
{
    unsigned bits;                      /* of the byte at 'offset' that are used */
    unsigned size;
    int first;
    int is_union;
    SYMBOL member;
    unsigned offset;                    /* where the next member goes without anything in between */

    if (write) {
        OBJ_RESET_RECORD();
        OBJ_PUT_WORD(COM_MEMBERS);
    }
    first = MEMBER_COUNT;
    bits = offset = 0;
    is_union = AS_STRUCT(type)->flags & STF_UNION;
    for (member = AS_STRUCT(type)->members; member; member = member->next) {
        TYPE member_type = member->type;
        unsigned flags = member->more_flags;

        if (CPLUSPLUS && flags & FNF_HIDDEN)
            continue;
        switch (member->storage) {
        case SC_KNOWN_CONST:
        case SC_ENUM_CONST:
        case SC_TEMPLATE_VALUE:
            break;
        case SC_TYPEDEF:
        case SC_TAG:
            if (member->name == BLANK_NAME)
                break;
            MEMBER_COUNT++;
            if (write) {
                OBJ_SPLIT_RECORD(COM_MEMBERS);
                OBJ_PUT_BYTE(member->storage == SC_TAG ? TDM_TAG : TDM_TYPEDEF);
                OBJ_PUT_NAME(member->name->text);
                OBJ_PUT_INDEX(member_type->debug_id);
            }
            break;
        default:
            if (member_type->kind == TK_FUNCTION) {
                MEMBER_COUNT++;
                if (write) {
                    int kind;

                    OBJ_SPLIT_RECORD(COM_MEMBERS);
                    kind = MEMBER_KINDS[FUNCTION_KIND(member)];
                    if (VIRTUAL_INDEX(member))
                        kind |= TDM_VIRTUAL;
                    OBJ_PUT_BYTE(kind);
                    OBJ_PUT_SYMBOL_NAME(member);
                    OBJ_PUT_INDEX(member->type->debug_id);
                }
            } else if (CPLUSPLUS && flags & FNF_STATIC_DATA) {
                MEMBER_COUNT++;
                if (write) {
                    OBJ_SPLIT_RECORD(COM_MEMBERS);
                    OBJ_PUT_BYTE(TDM_STATIC_DATA);
                    OBJ_PUT_NAME(LINKER_NAME(member));
                    OBJ_PUT_INDEX(member_type->debug_id);
                }
            } else {
                unsigned free_bits;
                struct MemberPlace place;
                unsigned distance;

                place = *(struct MemberPlace far *) &member->value;
                free_bits = 0;
                if (!is_union) {
                    distance = place.offset - offset;
                    if (place.width) {
                        free_bits = place.bit - bits;
                        if ((int) free_bits < 0) {
                            free_bits += 8;
                            distance--;
                        }
                        while (free_bits > 8) {
                            free_bits -= 8;
                            distance++;
                        }
                    }
                    if (distance) {
                        if (distance > 1 || bits == 0) {
                            MEMBER_COUNT++;
                            if (write) {
                                OBJ_SPLIT_RECORD(COM_MEMBERS);
                                OBJ_PUT_BYTE(TDM_OFFSET);
                                OBJ_PUT_WORD(place.offset - (bits > 0 ? 1 : 0));
                                OBJ_PUT_WORD(0);
                            }
                            distance = 1;
                        }
                        offset = place.offset;
                        if (bits > 0) {
                            MEMBER_COUNT++;
                            if (write) {
                                OBJ_SPLIT_RECORD(COM_MEMBERS);
                                OBJ_PUT_BYTE((distance << 3) - bits);
                                OBJ_PUT_BYTE(0);
                                OBJ_PUT_BYTE(0);
                            }
                            bits = 0;
                        }
                    }
                }
                MEMBER_COUNT++;
                if (write)
                    OBJ_SPLIT_RECORD(COM_MEMBERS);
                if (place.width) {
                    if (free_bits > 0) {
                        if (write) {
                            OBJ_PUT_BYTE(free_bits);
                            OBJ_PUT_BYTE(0);
                            OBJ_PUT_BYTE(0);
                        }
                        bits += free_bits;
                        MEMBER_COUNT++;
                        if (write)
                            OBJ_SPLIT_RECORD(COM_MEMBERS);
                    }
                    if (write)
                        OBJ_PUT_BYTE(place.width);
                    bits += place.width;
                    while (bits >= 8) {
                        offset++;
                        bits -= 8;
                    }
                } else {
                    if (write)
                        OBJ_PUT_BYTE(0);
                    offset += (unsigned) TYPE_SIZE(member_type);
                    bits = 0;
                }
                if (write) {
                    OBJ_PUT_NAME(member->name->text);
                    OBJ_PUT_INDEX(member_type->debug_id);
                }
            }
        }
    }
    MEMBER_COUNT++;
    if (write) {
        OBJ_SPLIT_RECORD(COM_MEMBERS);
        size = AS_STRUCT(type)->size;
        OBJ_PUT_BYTE(TDM_END);
        OBJ_PUT_BYTE(size & 0xFF);
        OBJ_PUT_BYTE(size >> 8);
        OBJ_PUT_BYTE(0);
        OBJ_PUT_BYTE(0);
        OBJ_WRITE_RECORD(OMF_COMENT);
    }
    return first + 1;
}

/* the same for the constants of an enumeration */
static int near pascal EMIT_ENUM_CONSTANTS(TYPE type, int write)
{
    SYMBOL constant;
    int first;
    int mangled;

    first = MEMBER_COUNT;
    if (write) {
        OBJ_RESET_RECORD();
        OBJ_PUT_WORD(COM_ENUM_MEMBERS);
    }
    constant = ENUM_CONSTANTS(type);
    if (constant) {
        mangled = constant->flags & SYMF_MANGLED;
        do {
            SYMBOL next = constant->next;

            MEMBER_COUNT++;
            if (write) {
                OBJ_SPLIT_RECORD(COM_ENUM_MEMBERS);
                OBJ_PUT_BYTE(next ? 0 : TDM_LAST);
                OBJ_PUT_NAME(mangled ? LINKER_NAME(constant) : constant->name->text);
                OBJ_PUT_WORD(constant->value);
            }
            constant = next;
        } while (constant);
    }
    if (write)
        OBJ_WRITE_RECORD(OMF_COMENT);
    return first + 1;
}

/* a scope begins here in the code */
void far pascal EMIT_SCOPE_START(unsigned offset)
{
    OBJ_RESET_RECORD();
    OBJ_PUT_WORD(COM_SCOPE_START);
    OBJ_PUT_INDEX(CODE_SEGMENT);
    OBJ_PUT_WORD(offset);
    OBJ_WRITE_RECORD(OMF_COMENT);
}

static void near pascal EMIT_SCOPE_END(void)
{
    unsigned offset;

    offset = CURRENT_SEGMENT_SIZE();
    OBJ_RESET_RECORD();
    OBJ_PUT_WORD(COM_SCOPE_END);
    OBJ_PUT_WORD(offset);
    OBJ_WRITE_RECORD(OMF_COMENT);
}

/* the scope ends here: its symbols */
void far pascal EMIT_SCOPE_SYMBOLS(SCOPE scope)
{
    SYMBOL symbol;
    enum StorageClass storage;
    unsigned count;

    if ((unsigned) scope == LEAVE_ONLY) {
        if (!ASSEMBLY_OUTPUT)
            EMIT_SCOPE_END();
        return;
    }
    DEBUG_SCOPE = scope;
    for (symbol = scope->names.symbols; symbol; symbol = NEXT_IN_SCOPE(symbol))
        if (symbol->storage == SC_TAG || symbol->storage == SC_TYPEDEF)
            EMIT_DEBUG_TYPE(symbol->type);
    for (symbol = scope->names.symbols; symbol; symbol = NEXT_IN_SCOPE(symbol)) {
        storage = symbol->storage;
        if (storage == SC_EXTERN || storage == SC_STATIC || storage == SC_ENUM_CONST)
            continue;
        if (storage == SC_AUTO) {
            if (!(symbol->flags & (SYMF_ASSIGNED | SYMF_WARNED | SYMF_USED)))
                continue;
            if (symbol->value == 0 && !(symbol->flags & SYMF_IN_REGISTER)) {    /* the optimizer left nothing of it */
                symbol->flags &= ~(SYMF_ASSIGNED | SYMF_WARNED | SYMF_USED);
                continue;
            }
        }
        EMIT_DEBUG_TYPE(symbol->type);
    }
    OBJ_RESET_RECORD();
    OBJ_PUT_WORD(COM_SYMBOLS);
    count = 1;
    for (symbol = scope->names.symbols; symbol; symbol = NEXT_IN_SCOPE(symbol)) {
        NAME name;
        int flags;
        TYPE type;

        if (symbol->flags & SYMF_NAMELESS)
            continue;
        storage = symbol->storage;
        if (storage == SC_EXTERN || storage == SC_STATIC || storage == SC_ENUM_CONST)
            continue;
        type = symbol->type;
        if (!type)
            continue;
        if (storage == SC_AUTO && !(symbol->flags & (SYMF_ASSIGNED | SYMF_WARNED | SYMF_USED)))
            continue;
        if (OBJ_RECORD_LENGTH() > FULL_RECORD)
            count = 1;
        OBJ_SPLIT_RECORD(COM_SYMBOLS);
        count++;
        name = symbol->name;
        OBJ_PUT_NAME(name == BLANK_NAME ? (char far *) "" : name->text);
        OBJ_PUT_INDEX(type->debug_id);
        flags = 0;
        switch (storage) {
        case SC_BLOCK_STATIC:
            OBJ_PUT_BYTE(TDS_STATIC);
            PUT_STATIC_ADDRESS(symbol);
            break;
        case SC_KNOWN_CONST:
            OBJ_PUT_BYTE(TDS_CONSTANT);
            OBJ_PUT_WORD(SYMBOL_LONG(symbol) & 0xFFFFL);
            OBJ_PUT_WORD(SYMBOL_LONG(symbol) >> 16);
            break;
        case SC_ALIAS:
            OBJ_PUT_BYTE(TDS_FRAME);
            OBJ_PUT_WORD(symbol->next->value);
            break;
        case SC_PARAM:
            if (!CPLUSPLUS || symbol->name != THIS_NAME)
                flags = TDS_PARAMETER;
        case SC_AUTO:
        case SC_MEMBER:
            if (symbol->flags & SYMF_IN_REGISTER) {
                unsigned first, last;

                GET_REGISTER_RANGE(symbol->w8, &first, &last);
                if (first != 0xFFFF || last != 0xFFFF) {
                    OBJ_PUT_BYTE(TDS_OPTIMIZED);
                    OBJ_PUT_INDEX(1);
                    OBJ_PUT_WORD(first);
                    OBJ_PUT_WORD(last);
                }
                OBJ_PUT_BYTE(flags | TDS_REGISTER);
                OBJ_PUT_BYTE(DEBUG_REGISTER_CODE(symbol->segment));
            } else {
                OBJ_PUT_BYTE(flags | TDS_FRAME);
                OBJ_PUT_WORD(symbol->value);
            }
            break;
        case SC_TYPEDEF:
            OBJ_PUT_BYTE(TDS_TYPEDEF);
            break;
        case SC_TAG:
            OBJ_PUT_BYTE(TDS_TAG);
            break;
        }
        OBJ_PUT_DEFINITION_PLACE(symbol);
    }
    if (count > 1)
        OBJ_WRITE_RECORD(OMF_COMENT);
    if (!ASSEMBLY_OUTPUT)
        EMIT_SCOPE_END();
    DEBUG_SCOPE = 0;
}

/* the parameters, from the first one on. 'symbol' is that of the last one, and the others are behind it. */
static void near pascal PUT_PARAMETERS(struct Param far *param, SYMBOL symbol)
{
    TYPE type;
    NAME name;

    if (!param)
        return;
    PUT_PARAMETERS(param->next, NEXT_IN_SCOPE(symbol));
    if (PARAM_COUNT % PARAMS_IN_RECORD == 0) {
        OBJ_WRITE_RECORD(OMF_COMENT);
        OBJ_RESET_RECORD();
        OBJ_PUT_WORD(COM_SYMBOLS);
        PARAM_COUNT = 0;
    }
    PARAM_COUNT++;
    name = param->name;
    OBJ_PUT_NAME(name ? name->text : (char far *) "");
    type = param->type;
    if (type->kind == TK_FLOAT && FUNCTION_STATE.symbol->type->attributes & FF_NO_PROTOTYPE)
        OBJ_PUT_INDEX(TYPE_ID_DOUBLE);
    else
        OBJ_PUT_INDEX(type->debug_id);
    if (CPLUSPLUS && name == THIS_NAME)
        OBJ_PUT_BYTE(TDS_FRAME);
    else
        OBJ_PUT_BYTE(TDS_PARAMETER | TDS_FRAME);
    OBJ_PUT_WORD(symbol->value);
    OBJ_PUT_DEFINITION_PLACE(symbol);
}

/* the parameters of the function in work, and its name when it is a member */
void far pascal EMIT_PARAMETERS_DEBUG(void)
{
    struct Param far *params, far *param;
    SYMBOL symbol;

    DEBUG_SCOPE = FUNCTION_SCOPE;
    if (CPLUSPLUS && LOOKUP_SCOPE) {
        OBJ_RESET_RECORD();
        OBJ_PUT_WORD(COM_METHOD_CLASS);
        OBJ_PUT_SYMBOL_NAME(FUNCTION_STATE.symbol);
        OBJ_WRITE_RECORD(OMF_COMENT);
    }
    params = FUNCTION_STATE.symbol->type->more.params;
    for (param = params; param; param = param->next)
        EMIT_DEBUG_TYPE(param->type);
    if (params) {
        for (symbol = FUNCTION_SCOPE->names.symbols; symbol && symbol->storage != SC_PARAM; symbol = NEXT_IN_SCOPE(symbol))
            ;
        if (!symbol)
            return;
        if (symbol->name == RESULT_POINTER_NAME)
            symbol = NEXT_IN_SCOPE(symbol);
        OBJ_RESET_RECORD();
        OBJ_PUT_WORD(COM_SYMBOLS);
        PARAM_COUNT = 1;
        PUT_PARAMETERS(params, symbol);
        OBJ_WRITE_RECORD(OMF_COMENT);
    }
    DEBUG_SCOPE = 0;
}

/* all symbols of the file at the end of an object file; external and public ones have their types with EXTDEF and PUBDEF */
void far pascal EMIT_MODULE_DEBUG(void)
{
    SYMBOL symbol;
    int opened;                /* there is something in the record */

    DEBUG_SCOPE = 0;
    opened = 0;
    if (CPLUSPLUS) {
        for (symbol = ALL_SYMBOLS; symbol; symbol = NEXT_IN_FILE(symbol)) {
            if (symbol->storage == SC_TAG || symbol->storage == SC_TYPEDEF) {
                TYPE type = symbol->type;

                if (type->kind == TK_STRUCT && DEBUG_CLASS(type) & DEBUG_ELSEWHERE)
                    EMIT_DEBUG_TYPE(type);
            }
        }
    }
    for (symbol = ALL_SYMBOLS; symbol; symbol = NEXT_IN_FILE(symbol)) {
        enum StorageClass storage = symbol->storage;

        if ((storage == SC_STATIC || storage == SC_MEMBER || storage == SC_KNOWN_CONST) && !(symbol->flags & SYMF_NAMELESS))
            EMIT_DEBUG_TYPE(symbol->type);
    }
    OBJ_RESET_RECORD();
    OBJ_PUT_WORD(COM_SYMBOLS);
    for (symbol = ALL_SYMBOLS; symbol; symbol = NEXT_IN_FILE(symbol)) {
        TYPE type;

        if (symbol->flags & SYMF_NAMELESS)
            continue;
        switch (symbol->storage) {
        case SC_TAG:
            if (!CPLUSPLUS || VTABLE_MODE != 3)
                break;
            type = symbol->type;
            if (type->kind != TK_STRUCT)
                break;
            if (CPLUSPLUS && AS_STRUCT(type)->flags & STF_RELATIVES) {
                SYMBOL member;

                for (member = AS_STRUCT(type)->members; member; member = member->next) {
                    if (member->storage != SC_MEMBER)
                        continue;
                    if (member->type->kind == TK_FUNCTION) {
                        SYMBOL function;

                        for (function = member; function; function = NEXT_OVERLOAD(function)) {
                            if (function->more_flags & FNF_HAS_CODE) {
                                if (opened)
                                    OBJ_WRITE_RECORD(OMF_COMENT);
                                EMIT_METHOD_TYPE(function);
                                OBJ_RESET_RECORD();
                                OBJ_PUT_WORD(COM_SYMBOLS);
                                opened = PUT_STATIC_SYMBOL(function);
                            }
                        }
                    }
                }
            }
            break;
        case SC_STATIC:
            type = symbol->type;
            if (type->kind == TK_FUNCTION) {
                if (CPLUSPLUS && FUNCTION_FLAGS(symbol) & FNF_INLINE) {
                    if (FUNCTION_FLAGS(symbol) & FNF_HAS_CODE && VTABLE_MODE != 3) {
                        if (opened)
                            OBJ_WRITE_RECORD(OMF_COMENT);
                        EMIT_METHOD_TYPE(symbol);
                        OBJ_RESET_RECORD();
                        OBJ_PUT_WORD(COM_SYMBOLS);
                        opened = PUT_STATIC_SYMBOL(symbol);
                        break;
                    }
                } else if (!(symbol->flags & SYMF_USED))
                    break;
            }
            if (symbol != STRING_SYMBOL && symbol->flags & SYMF_DEFINED)
                opened = PUT_STATIC_SYMBOL(symbol);
            break;
        }
    }
    for (symbol = ALL_SYMBOLS; symbol; symbol = NEXT_IN_FILE(symbol)) {
        enum StorageClass storage = symbol->storage;
        TYPE type = symbol->type;

        if ((storage == SC_TYPEDEF || storage == SC_KNOWN_CONST) && symbol->name != BLANK_NAME && type->debug_id) {
            OBJ_SPLIT_RECORD(COM_SYMBOLS);
            OBJ_PUT_NAME(symbol->name->text);
            OBJ_PUT_INDEX(type->debug_id);
            opened = 1;
            if (storage == SC_TYPEDEF)
                OBJ_PUT_BYTE(TDS_TYPEDEF);
            else {
                OBJ_PUT_BYTE(TDS_CONSTANT);
                OBJ_PUT_WORD(SYMBOL_LONG(symbol) & 0xFFFFL);
                OBJ_PUT_WORD(SYMBOL_LONG(symbol) >> 16);
            }
            OBJ_PUT_DEFINITION_PLACE(symbol);
        }
    }
    for (symbol = ALL_SYMBOLS; symbol; symbol = NEXT_IN_FILE(symbol)) {
        TYPE type = symbol->type;

        if (symbol->storage == SC_TAG && symbol->name != BLANK_NAME && type && type->debug_id) {
            NAME name = symbol->name;

            OBJ_SPLIT_RECORD(COM_SYMBOLS);
            if (name == TEMPLATE_NAME)
                OBJ_PUT_NAME(LINKER_NAME(symbol));
            else
                OBJ_PUT_NAME(name->text);
            OBJ_PUT_INDEX(type->debug_id);
            OBJ_PUT_BYTE(TDS_TAG);
            opened = 1;
            OBJ_PUT_DEFINITION_PLACE(symbol);
        }
    }
    if (opened)
        OBJ_WRITE_RECORD(OMF_COMENT);
}

/* the members of all types that were written so far */
void far pascal EMIT_PENDING_MEMBERS(void)
{
    if (OPTION_DEBUG) {
        while (FIRST_PENDING) {
            TYPE type;
            struct PendingType far *pending;
            int count;

            pending = FIRST_PENDING;
            FIRST_PENDING = pending->next;
            type = pending->type;
            count = MEMBER_COUNT;
            if (type->kind == TK_ENUM)
                EMIT_ENUM_CONSTANTS(type, 1);
            else
                EMIT_MEMBERS(type, 1);
            MEMBER_COUNT = count;
            HEAP_FREE(pending);
        }
    }
}

/* all symbols of the file, for TASM: external and public ones as well, with their names */
void far pascal EMIT_GLOBALS_DEBUG(void)
{
    SYMBOL symbol;
    int opened;

    DEBUG_SCOPE = 0;
    for (symbol = ALL_SYMBOLS; symbol; symbol = NEXT_IN_FILE(symbol)) {
        if (symbol->flags & SYMF_NAMELESS)
            continue;
        switch (symbol->storage) {
        case SC_EXTERN:
            if (symbol->flags & SYMF_USED) {
                EMIT_DEBUG_TYPE(symbol->type);
                OBJ_RESET_RECORD();
                OBJ_PUT_WORD(COM_EXTERN);
                OBJ_PUT_SYMBOL_NAME(symbol);
                OBJ_PUT_INDEX(symbol->type->debug_id);
                OBJ_PUT_DEFINITION_PLACE(symbol);
                OBJ_WRITE_RECORD(OMF_COMENT);
            }
            break;
        case SC_STATIC:
            if (!(symbol->flags & SYMF_AT_NAME)) {
                EMIT_DEBUG_TYPE(symbol->type);
                break;
            }
        case SC_GLOBAL:
            EMIT_DEBUG_TYPE(symbol->type);
            OBJ_RESET_RECORD();
            OBJ_PUT_WORD(COM_PUBLIC);
            OBJ_PUT_SYMBOL_NAME(symbol);
            OBJ_PUT_INDEX(symbol->type->debug_id);
            if (symbol->type->kind == TK_FUNCTION && symbol->flags & SYMF_ASSIGNED)
                OBJ_PUT_BYTE(FRAME_FLAGS[symbol->type->mode]);
            else
                OBJ_PUT_BYTE(0);
            OBJ_PUT_DEFINITION_PLACE(symbol);
            OBJ_WRITE_RECORD(OMF_COMENT);
            break;
        case SC_TAG:
            if (CPLUSPLUS && symbol->type->kind == TK_STRUCT)
                EMIT_DEBUG_TYPE(symbol->type);
            break;
        }
    }
    OBJ_RESET_RECORD();
    OBJ_PUT_WORD(COM_SYMBOLS);
    opened = 0;
    for (symbol = ALL_SYMBOLS; symbol; symbol = NEXT_IN_FILE(symbol)) {
        if (symbol->flags & SYMF_NAMELESS)
            continue;
        if (symbol->storage == SC_STATIC) {
            if (symbol->type->kind == TK_FUNCTION && CPLUSPLUS && FUNCTION_FLAGS(symbol) & FNF_INLINE) {
                if (FUNCTION_FLAGS(symbol) & FNF_HAS_CODE) {
                    if (opened) {
                        OBJ_WRITE_RECORD(OMF_COMENT);
                        opened = 0;
                    }
                    EMIT_METHOD_TYPE(symbol);
                    OBJ_RESET_RECORD();
                    OBJ_PUT_WORD(COM_SYMBOLS);
                }
            } else if (symbol != STRING_SYMBOL && symbol->flags & SYMF_DEFINED)
                opened = PUT_STATIC_SYMBOL(symbol);
        } else {
            TYPE type;
            SYMBOL member;

            if (!CPLUSPLUS)
                continue;
            if (symbol->storage != SC_TAG)
                continue;
            type = symbol->type;
            if (type->kind != TK_STRUCT)
                continue;
            if (!(AS_STRUCT(type)->flags & STF_RELATIVES))
                continue;
            for (member = AS_STRUCT(type)->members; member; member = member->next) {
                TYPE function;
                unsigned flags;

                if (member->storage != SC_MEMBER)
                    continue;
                if (member->type->kind != TK_FUNCTION)
                    continue;
                flags = member->more_flags;
                if (flags & FNF_HIDDEN)
                    continue;
                if (flags & FNF_HAS_CODE) {
                    if (opened) {
                        OBJ_WRITE_RECORD(OMF_COMENT);
                        opened = 0;
                    }
                    EMIT_METHOD_TYPE(member);
                    OBJ_RESET_RECORD();
                    OBJ_PUT_WORD(COM_SYMBOLS);
                    continue;
                }
                if (flags & FNF_INLINE)
                    continue;
                if (!(member->flags & SYMF_DEFINED))
                    continue;
                function = member->type;
                if (opened) {
                    OBJ_WRITE_RECORD(OMF_COMENT);
                    opened = 0;
                }
                EMIT_DEBUG_TYPE(function);
                OBJ_RESET_RECORD();
                OBJ_PUT_WORD(COM_PUBLIC);
                OBJ_PUT_SYMBOL_NAME(member);
                OBJ_PUT_INDEX(function->debug_id);
                OBJ_PUT_BYTE(FRAME_FLAGS[function->mode]);
                OBJ_PUT_DEFINITION_PLACE(member);
                OBJ_WRITE_RECORD(OMF_COMENT);
            }
        }
    }
    for (symbol = ALL_SYMBOLS; symbol; symbol = NEXT_IN_FILE(symbol)) {
        if (symbol->storage != SC_TYPEDEF)
            continue;
        if (symbol->name == BLANK_NAME)
            continue;
        if (!symbol->type->debug_id)
            continue;
        OBJ_SPLIT_RECORD(COM_SYMBOLS);
        opened = 1;
        OBJ_PUT_NAME(symbol->name->text);
        OBJ_PUT_INDEX(symbol->type->debug_id);
        OBJ_PUT_BYTE(TDS_TYPEDEF);
        OBJ_PUT_DEFINITION_PLACE(symbol);
    }
    for (symbol = ALL_SYMBOLS; symbol; symbol = NEXT_IN_FILE(symbol)) {
        if (symbol->storage != SC_TAG)
            continue;
        if (symbol->name == BLANK_NAME)
            continue;
        if (!symbol->type->debug_id)
            continue;
        OBJ_SPLIT_RECORD(COM_SYMBOLS);
        opened = 1;
        OBJ_PUT_NAME(symbol->name->text);
        OBJ_PUT_INDEX(symbol->type->debug_id);
        OBJ_PUT_BYTE(TDS_TAG);
        OBJ_PUT_DEFINITION_PLACE(symbol);
    }
    if (opened)
        OBJ_WRITE_RECORD(OMF_COMENT);
}

/* the type of a member function or an inline one: two numbers, and the second part says more about the function */
void far pascal EMIT_METHOD_TYPE(SYMBOL symbol)
{
    TYPE type;
    int flags;
    unsigned function_flags;
    enum FunctionKind kind;

    type = symbol->type;
    if (type->debug_id)
        return;
    EMIT_DEBUG_TYPE(type->target);
    if (symbol->storage == SC_MEMBER)
        EMIT_DEBUG_TYPE(MEMBER_OWNER(symbol));
    type->debug_id = NEXT_DEBUG_TYPE;
    NEXT_DEBUG_TYPE += 2;
    OBJ_RESET_RECORD();
    OBJ_PUT_WORD(COM_TYPE);
    OBJ_PUT_INDEX(type->debug_id);
    OBJ_PUT_NAME("");
    OBJ_PUT_WORD(0);
    OBJ_PUT_BYTE(TD_MEMBER_FUNCTION);
    OBJ_PUT_INDEX(type->target->debug_id);
    flags = (type->mode - 1) & 3;
    if (type->attributes & FF_FAR)
        flags |= TD_FAR_CALL;
    OBJ_PUT_BYTE(flags);
    if (symbol->storage == SC_MEMBER) {
        flags = TDMF_MEMBER;
        function_flags = symbol->more_flags;
        kind = FUNCTION_KIND(symbol);
    } else {
        flags = 0;
        function_flags = FUNCTION_FLAGS(symbol);
        kind = PLAIN_FUNCTION_KIND(symbol);
    }
    if (function_flags & FNF_INLINE) {
        if (VTABLE_MODE != 3 || !(function_flags & FNF_HAS_CODE))
            flags |= TDMF_INLINE;
        if (function_flags & FNF_HAS_CODE)
            flags |= TDMF_HAS_CODE;
    }
    if (kind == KIND_OPERATOR)
        flags |= TDMF_OPERATOR;
    /* of a function that is not a member, MEMBER_OWNER is something else (only read in the code) */
    if (type->mode == CONV_PASCAL && !(STRUCT_OPTIONS(MEMBER_OWNER(symbol)) & STO_PASCAL_THIS_FIRST))
        flags |= TDMF_PASCAL_THIS;
    OBJ_PUT_BYTE(flags);
    if (symbol->storage == SC_MEMBER) {
        unsigned index;

        OBJ_PUT_INDEX(MEMBER_OWNER(symbol)->debug_id);
        index = VIRTUAL_INDEX(symbol);
        if (index)
            index = (index - 1) >> 1;
        OBJ_PUT_INDEX(index);
        if (!(flags & TDMF_INLINE))
            OBJ_PUT_SYMBOL_NAME(symbol);
    }
    OBJ_WRITE_RECORD(OMF_COMENT);
}

/* the types that a pointer to a member needs */
static void near pascal EMIT_MEMBER_PTR_TYPES(TYPE pointer)
{
    TYPE type;
    int flags;

    EMIT_DEBUG_TYPE(AS_MEMBER_PTR(pointer)->owner);
    type = AS_MEMBER_PTR(pointer)->target;
    if (type->kind != TK_FUNCTION) {
        EMIT_DEBUG_TYPE(type);
        return;
    }
    EMIT_DEBUG_TYPE(type->target);
    type->debug_id = NEXT_DEBUG_TYPE;
    NEXT_DEBUG_TYPE += 2;
    OBJ_RESET_RECORD();
    OBJ_PUT_WORD(COM_TYPE);
    OBJ_PUT_INDEX(type->debug_id);
    OBJ_PUT_NAME("");
    OBJ_PUT_WORD(0);
    OBJ_PUT_BYTE(TD_MEMBER_FUNCTION);
    OBJ_PUT_INDEX(type->target->debug_id);
    flags = (type->mode - 1) & 3;
    if (type->attributes & FF_FAR)
        flags |= TD_FAR_CALL;
    OBJ_PUT_BYTE(flags);
    flags = TDMF_MEMBER | TDMF_INLINE;          /* so no name follows */
    if (type->mode == CONV_PASCAL && !(STRUCT_OPTIONS(AS_MEMBER_PTR(pointer)->owner) & STO_PASCAL_THIS_FIRST))
        flags |= TDMF_PASCAL_THIS;
    OBJ_PUT_BYTE(flags);
    OBJ_PUT_INDEX(AS_MEMBER_PTR(pointer)->owner->debug_id);
    OBJ_PUT_INDEX(0);
    OBJ_WRITE_RECORD(OMF_COMENT);
}

static void near pascal EMIT_MEMBER_TYPES(TYPE type)
{
    SYMBOL member;

    for (member = AS_STRUCT(type)->members; member; member = member->next) {
        if (CPLUSPLUS && member->more_flags & FNF_HIDDEN)
            continue;
        if (member->type->kind == TK_FUNCTION)
            EMIT_METHOD_TYPE(member);
        else if (member->name != BLANK_NAME || member->storage != SC_TYPEDEF && member->storage != SC_TAG)
            EMIT_DEBUG_TYPE(member->type);
    }
}

/* the end of the record of a class, and the record with its bases, which is not written yet */
static void near pascal PUT_CLASS(TYPE type, int first_member, int bases)
{
    struct BaseClass far *base;
    int flags;

    OBJ_PUT_BYTE(TD_CLASS);
    OBJ_PUT_INDEX(CLASS_NUMBER(type));
    OBJ_WRITE_RECORD(OMF_COMENT);
    OBJ_RESET_RECORD();
    OBJ_PUT_WORD(COM_CLASS);
    OBJ_PUT_BYTE(0);
    OBJ_PUT_INDEX(CLASS_NUMBER(type));
    if (AS_STRUCT(type)->flags & STF_VIRTUAL)
        OBJ_PUT_WORD(FIND_VTABLE_POINTER(type)->value);
    else
        OBJ_PUT_WORD(0);
    OBJ_PUT_INDEX(first_member);
    flags = AS_STRUCT(type)->flags & STF_CLASS ? 0 : TDC_STRUCT;
    if (MEMORY_MODEL == MODEL_HUGE || FAR_VTABLES || AS_STRUCT(type)->flags & STF_FAR_OBJECT)
        flags |= TDC_FAR_VTABLE;
    if (AS_STRUCT(type)->flags & STF_FAR_THIS) {
        flags |= TDC_FAR_THIS;
        if (!(STRUCT_OPTIONS(type) & STO_THIS_SIZED_BASES))
            flags |= TDC_FAR_THIS_IN_BASES;
    }
    OBJ_PUT_BYTE(flags);
    OBJ_PUT_INDEX(bases);
    for (base = BASE_LIST(type), bases = 0; base; base = base->next, bases++) {
        flags = CLASS_NUMBER(base->type);
        if (base->flags & BASE_VIRTUAL)
            flags |= TDC_VIRTUAL_BASE;
        OBJ_PUT_WORD(flags);
    }
}

#define ADD_PENDING(pending, its_type) \
    pending = HEAP_ALLOC(sizeof(struct PendingType)); \
    pending->next = 0; \
    pending->type = its_type; \
    if (FIRST_PENDING) \
        LAST_PENDING->next = pending; \
    else \
        FIRST_PENDING = pending; \
    LAST_PENDING = pending;

/* writes a type when it has no number yet, and first the types that it needs */
void far pascal EMIT_DEBUG_TYPE(TYPE type)
{
    NAME name;
    int mangled;
    int first_member;
    int bases;

    mangled = 0;
    if (!type)
        return;
    if (type->debug_id) {
        if (CPLUSPLUS && type->kind == TK_STRUCT && DEBUG_CLASS(type) & DEBUG_ELSEWHERE) {
            name = BLANK_NAME;
            goto find_scope;
        }
        return;
    }
    name = BLANK_NAME;
    type->debug_id = NEXT_DEBUG_TYPE;
    NEXT_DEBUG_TYPE++;
    switch (type->kind) {
    case TK_ENUM: {
        struct PendingType far *pending;

        NEXT_DEBUG_TYPE++;
        first_member = EMIT_ENUM_CONSTANTS(type, 0);
        ADD_PENDING(pending, type)
        if (ENUM_TAG(type))
            name = ENUM_TAG(type)->name;
        break;
    }
    case TK_STRUCT: {
        struct PendingType far *pending;

        if (AS_STRUCT(type)->size == 0) {
            type->debug_id = TYPE_ID_VOID;
            NEXT_DEBUG_TYPE--;
            return;
        }
        if (IS_CLASS(type)) {
            struct BaseClass far *base;

            DEBUG_CLASS(type) = NEXT_DEBUG_CLASS;
            NEXT_DEBUG_CLASS++;
find_scope:
            if (DEBUG_SCOPE) {
                SYMBOL symbol;

                for (symbol = DEBUG_SCOPE->names.symbols; symbol; symbol = NEXT_IN_SCOPE(symbol)) {
                    if (symbol->storage != SC_TAG)
                        continue;
                    if (symbol->type != type)
                        continue;
                    if (AS_STRUCT(type)->tag == symbol)
                        goto declared_here;
                }
                DEBUG_CLASS(type) |= DEBUG_ELSEWHERE;
                return;
            }
declared_here:
            DEBUG_CLASS(type) &= ~DEBUG_ELSEWHERE;
            for (base = BASE_LIST(type), bases = 0; base; base = base->next) {
                EMIT_DEBUG_TYPE(base->type);
                bases++;
            }
        }
        ADD_PENDING(pending, type)
        first_member = EMIT_MEMBERS(type, 0);
        if (AS_STRUCT(type)->tag) {
            name = AS_STRUCT(type)->tag->name;
            if (CPLUSPLUS) {
                if (name == TEMPLATE_NAME)
                    mangled = 1;
                else {
                    SCOPE outer = CLASS_SCOPE(type)->outer;

                    if (outer && outer->kind == SCOPE_CLASS)
                        mangled = 1;
                }
            }
        }
        break;
    }
    case TK_ARRAY:
        EMIT_DEBUG_TYPE(type->target);
        break;
    case TK_NEAR_PTR:
        if (type->more.base)
            NEXT_DEBUG_TYPE++;
    case TK_SEG_PTR:
    case TK_FAR_PTR:
    case TK_HUGE_PTR:
        EMIT_DEBUG_TYPE(type->target);
        break;
    case TK_MEMBER_PTR:
        NEXT_DEBUG_TYPE++;
        EMIT_MEMBER_PTR_TYPES(type);
        break;
    case TK_FUNCTION:
        EMIT_DEBUG_TYPE(type->target);
        break;
    default:
        NEXT_DEBUG_TYPE--;
        return;
    }
    OBJ_RESET_RECORD();
    OBJ_PUT_WORD(COM_TYPE);
    OBJ_PUT_INDEX(type->debug_id);
    if (name == BLANK_NAME)
        OBJ_PUT_NAME("");
    else if (mangled)
        OBJ_PUT_NAME(LINKER_NAME(AS_STRUCT(type)->tag));
    else
        OBJ_PUT_NAME(name->text);
    OBJ_PUT_WORD(TYPE_SIZE(type));
    switch (type->kind) {
        int flags;

    case TK_ENUM:
        OBJ_PUT_BYTE(TD_ENUM);
        OBJ_PUT_BYTE(0);
        OBJ_PUT_WORD(0x8000);           /* the smallest and the largest value */
        OBJ_PUT_WORD(0x7FFF);
        OBJ_PUT_INDEX(first_member);
        break;
    case TK_STRUCT:
        if (IS_CLASS(type))
            PUT_CLASS(type, first_member, bases);
        else {
            OBJ_PUT_BYTE(AS_STRUCT(type)->flags & STF_UNION ? TD_UNION : TD_STRUCT);
            OBJ_PUT_INDEX(first_member);
        }
        break;
    case TK_ARRAY:
        OBJ_PUT_BYTE(TD_ARRAY);
        OBJ_PUT_INDEX(type->target->debug_id);
        break;
    case TK_MEMBER_PTR:
        OBJ_PUT_BYTE(TD_MEMBER_PTR);
        OBJ_PUT_BYTE(AS_MEMBER_PTR(type)->bases);
        OBJ_PUT_INDEX(AS_MEMBER_PTR(type)->target->debug_id);
        OBJ_PUT_INDEX(CLASS_NUMBER(AS_MEMBER_PTR(type)->owner));
        break;
    case TK_NEAR_PTR:
        flags = TD_NEAR_PTR;
        if (CPLUSPLUS && type->attributes & TA_REFERENCE)
            flags = TD_NEAR_REF;
        else if (type->more.base)
            flags = TD_BASED_PTR;
        OBJ_PUT_BYTE(flags);
        OBJ_PUT_INDEX(type->target->debug_id);
        if (flags == TD_BASED_PTR)
            OBJ_PUT_NAME(type->more.base);
        else
            OBJ_PUT_BYTE(type->mode);
        break;
    case TK_SEG_PTR:
        OBJ_PUT_BYTE(TD_SEG_PTR);
        OBJ_PUT_INDEX(type->target->debug_id);
        OBJ_PUT_BYTE(0);
        break;
    case TK_FAR_PTR:
        flags = TD_FAR_PTR;
        if (CPLUSPLUS && type->attributes & TA_REFERENCE)
            flags = TD_FAR_REF;
        OBJ_PUT_BYTE(flags);
        OBJ_PUT_INDEX(type->target->debug_id);
        OBJ_PUT_BYTE(0);
        break;
    case TK_HUGE_PTR:
        OBJ_PUT_BYTE(TD_FAR_PTR);
        OBJ_PUT_INDEX(type->target->debug_id);
        OBJ_PUT_BYTE(1);
        break;
    case TK_FUNCTION:
        flags = (type->mode - 1) & 3;
        if (type->attributes & FF_FAR)
            flags |= TD_FAR_CALL;
        OBJ_PUT_BYTE(TD_FUNCTION);
        OBJ_PUT_INDEX(type->target->debug_id);
        OBJ_PUT_BYTE(flags);
        OBJ_PUT_BYTE(type->attributes & FF_ELLIPSIS ? 1 : 0);
        break;
    }
    OBJ_WRITE_RECORD(OMF_COMENT);
    if (type->kind == TK_STRUCT)
        EMIT_MEMBER_TYPES(type);
}

/* a new file */
void far pascal BEGIN_DEBUG_INFO(void)
{
    MEMBER_COUNT = 0;
    NEXT_DEBUG_TYPE = FIRST_TYPE_ID;
    NEXT_DEBUG_CLASS = 1;
    DEBUG_SCOPE = 0;
    FIRST_PENDING = LAST_PENDING = 0;
}
