/* in BCC: 34 at 05AD */
/* in the IDE: 125 at 0000 */
/* opts: -b- */
/* SYMBOLS.C: the symbol table: scopes, looking for names, and declaring them. What a name means in the file, in a class or in the
   prototype of a template stands in the list of the name (Name.symbols), the newest first; each symbol there has the number of its
   scope. The symbols of a function or block are in a list of the scope. */
#define SYMBOLS_C
#include "TREES.H"
#include "CPP.H"
#include "DIAG.H"
#include "MEMORY.H"
#include "OPTIONS.H"
#include "RTL.H"
#include "TOKEN.H"
#include "DECL.H"
#include "TYPES.H"
#include "CLASSES.H"

/* in reverse, as the compiler places them */
TYPE LOOKUP_CLASS;                      /* names are also looked up in this class, while its members are read */
SCOPE LOOKUP_SCOPE;                     /* its scope */
SCOPE GLOBAL_SCOPE;
SCOPE CURRENT_SCOPE;
SCOPE FUNCTION_SCOPE;
unsigned LAST_SCOPE_NUMBER;
int GLOBAL_SCOPE_NUMBER;
SYMBOL ALL_SYMBOLS;
byte near *SYMBOL_SIZES;         /* by storage: how long the record of a symbol is */
static SYMBOL FOUND_MEMBER;             /* by FIND_ASM_MEMBER */

static byte C_SYMBOL_SIZES[] = {
    0x20, 0x20, 0x20, 0x20, 0x20, 0x20, 0x20, 0x20, 0x20, 0x20, 0x20, 0x20, 0x20, 0x20,
    0x24,                               /* SC_MEMBER */
    0x24,                               /* SC_ENUM_CONST */
    0x2A,                               /* SC_LABEL */
    0, 0, 0
};
static byte CPP_SYMBOL_SIZES[] = {
    0x20, 0x20, 0x20, 0x20, 0x20, 0x20, 0x20, 0x20, 0x20, 0x20, 0x20, 0x20, 0x20, 0x20,
    0x2A,                               /* SC_MEMBER */
    0x24,                               /* SC_ENUM_CONST */
    0x2A,                               /* SC_LABEL */
    0x24,                               /* SC_ALIAS */
    0x38,                               /* SC_TEMPLATE */
    0x20                                /* SC_TEMPLATE_VALUE */
};
#define FUNCTION_SYMBOL_SIZE 0x30       /* in C++ */

#define LOCAL_EXTERN(symbol)    (*(SYMBOL far *) &(symbol)->type)       /* of SC_EXTERN in a function: the symbol of the file */
#define FIRST_NAMED_INTRINSIC   7       /* the ones before it have names of their own, and no macro */
/* where objects with destructors are noted: TEMPORARIES */
#define FILE_LIST               (&FILE_DESTRUCTORS)
#define FUNCTION_LIST           (&FUNCTION_STATE.destructions)
#define BITFIELD_SHIFT(member)  (*(byte far *) &(member)->segment)
#define BITFIELD_WIDTH(member)  (*((byte far *) &(member)->segment + 1))
#define SAVED_TEXT              (NUMBER_TEXT + 0xE00)

NAME far pascal FIND_NAME(void);
void far pascal DEFINE_MACRO(char far *name, char far *text);
extern NAME far NAME_TABLE[1024];

void far pascal INIT_SYMBOLS(void)
{
    SYMBOL_SIZES = CPLUSPLUS ? CPP_SYMBOL_SIZES : C_SYMBOL_SIZES;
    CURRENT_SCOPE = LOOKUP_SCOPE = 0;
    LOOKUP_CLASS = 0;
    LAST_SCOPE_NUMBER = 0;
    GLOBAL_SCOPE = ENTER_SCOPE(SCOPE_FILE, 0);
    GLOBAL_SCOPE_NUMBER = LAST_SCOPE_NUMBER;
    ALL_SYMBOLS = 0;
}

/* in C++ the name of a class is found as an ordinary name as well */
SYMBOL far pascal FIND_IN_SCOPE(NAME name, NAME_SPACE space, SCOPE scope)
{
    SYMBOL symbol;
    int number, tags_too;
    tags_too = CPLUSPLUS && space == 0 ? 1 : 0;
    if (scope->kind <= SCOPE_CLASS) {
        number = scope->names.number;
        for (symbol = name->symbols; FP_SEG(symbol); symbol = NEXT_IN_SCOPE(symbol))
            if (symbol->scope_number == number) {
                if (SYMBOL_SPACE(symbol) == space) return symbol;
                if (tags_too && SYMBOL_SPACE(symbol) == SPACE_TAG) return symbol;
            }
    }
    else
        for (symbol = scope->names.symbols; FP_SEG(symbol); symbol = NEXT_IN_SCOPE(symbol))
            if (symbol->name == name) {
                if (SYMBOL_SPACE(symbol) != space) {
                    if (tags_too && SYMBOL_SPACE(symbol) == SPACE_TAG) return symbol;
                    continue;
                }
                if (symbol->storage != SC_EXTERN) return symbol;
                return LOCAL_EXTERN(symbol);
            }
    return symbol;
}

SYMBOL far pascal FIND_LOCAL_SYMBOL(NAME name, NAME_SPACE space)
{
    SCOPE scope;
    SYMBOL symbol;
    scope = CURRENT_SCOPE;
    do {
        symbol = FIND_IN_SCOPE(name, space, scope);
        if (symbol) break;
        scope = scope->outer;
    } while (scope != GLOBAL_SCOPE);
    return symbol;
}

SYMBOL far pascal FIND_SYMBOL(NAME name, NAME_SPACE space)
{
    SYMBOL symbol;
    SCOPE scope;
    LOOKUP_FAILED = 0;
    if (CURRENT_SCOPE != GLOBAL_SCOPE) {
        scope = CURRENT_SCOPE;
        do {
            if (CPLUSPLUS && scope->kind == SCOPE_CLASS) symbol = FIND_CLASS_MEMBER(name, space, scope->type, 1);
            else symbol = FIND_IN_SCOPE(name, space, scope);
            if (symbol) return symbol;
            scope = scope->outer;
        } while (scope != GLOBAL_SCOPE);
    }
    if (LOOKUP_SCOPE) {
        scope = LOOKUP_SCOPE;
        do {
            symbol = FIND_CLASS_MEMBER(name, space, scope->type, 1);
            if (symbol) return symbol;
            scope = scope->outer;
        } while (scope && scope->kind == SCOPE_CLASS);
        if (scope && scope->kind == SCOPE_FUNCTION) {
            symbol = FIND_IN_SCOPE(name, space, scope);
            if (symbol) return symbol;
        }
    }
    return FIND_IN_SCOPE(name, space, GLOBAL_SCOPE);
}

/* as FIND_SYMBOL, but it reports nothing: 0 when the name could mean several things */
SYMBOL far pascal LOOKUP_NAME(NAME name, NAME_SPACE space)
{
    SYMBOL symbol;
    SCOPE scope;
    LOOKUP_FAILED = 0;
    if (CURRENT_SCOPE != GLOBAL_SCOPE) {
        scope = CURRENT_SCOPE;
        do {
            if (CPLUSPLUS && scope->kind == SCOPE_CLASS) symbol = FIND_CLASS_MEMBER(name, space, scope->type, 0);
            else symbol = FIND_IN_SCOPE(name, space, scope);
            if (symbol) {
                if (LOOKUP_FAILED) symbol = 0;
                return symbol;
            }
            scope = scope->outer;
        } while (scope != GLOBAL_SCOPE);
    }
    if (LOOKUP_SCOPE) {
        scope = LOOKUP_SCOPE;
        do {
            symbol = FIND_CLASS_MEMBER(name, space, scope->type, 0);
            if (symbol) {
                if (!LOOKUP_FAILED) return symbol;
                return 0;
            }
            scope = scope->outer;
        } while (scope && scope->kind == SCOPE_CLASS);
    }
    return FIND_IN_SCOPE(name, space, GLOBAL_SCOPE);
}

/* a member of any kind, not in base classes */
SYMBOL far pascal FIND_MEMBER(NAME name, TYPE type)
{
    SYMBOL symbol;
    SCOPE scope;
    int number;
    if (CPLUSPLUS) {
        scope = AS_CLASS(type)->scope;
        if (!scope) return 0;
        number = scope->names.number;
    }
    else {
        number = AS_STRUCT(type)->tag->value;
        if (!number) return 0;
    }
    for (symbol = name->symbols; FP_SEG(symbol); symbol = NEXT_IN_SCOPE(symbol))
        if (symbol->scope_number == number) {
            if (symbol->storage != SC_MEMBER && AS_MEMBER(symbol)->flags & FNF_TEMPLATE_NAME) symbol = IF_INSIDE_CLASS(symbol);
            return symbol;
        }
    return symbol;
}

/* a member that is a type, when there are two with the name: not the tag */
SYMBOL far pascal FIND_OWN_MEMBER(NAME name, TYPE type)
{
    SYMBOL symbol, found;
    int number;
    found = 0;
    number = AS_CLASS(type)->scope->names.number;
    for (symbol = name->symbols; FP_SEG(symbol); symbol = NEXT_IN_SCOPE(symbol))
        if (symbol->scope_number == number) {
            if (found) {
                if (SYMBOL_SPACE(symbol) == 0) {
                    if (symbol->storage == SC_TYPEDEF) found = symbol;
                }
                else if (found->storage != SC_TYPEDEF) found = symbol;
                return found;
            }
            found = symbol;
        }
    return found;
}

/* The header files declare a function as, say, __strlen__ and define a macro strlen for it. With -Oi the macro is made, when the
   program has no function strlen of its own with another type; without it the macro is taken away. */
void far pascal SWITCH_INTRINSIC(SYMBOL symbol, int on)
{
    SYMBOL function;
    NAME name;
    char far *text;
    char hidden_name[20], plain_name[20];
    register unsigned length;
    if (SESSION_PHASE != PHASE_OUTPUT) return;
    if ((unsigned) symbol->value < FIRST_NAMED_INTRINSIC) return;
    STRING_COPY(hidden_name, symbol->name->text);
    length = STRING_LENGTH(hidden_name);
    STRING_COPY(plain_name, hidden_name + 2);
    plain_name[length - 4] = 0;
    _SI = (unsigned) plain_name;
    name = FIND_NAME();
    function = FIND_IN_SCOPE(name, 0, GLOBAL_SCOPE);
    if (function) {
        if (function->storage != SC_EXTERN) return;
        if (!TYPES_COMPATIBLE(function->type, symbol->type, COMPARE_EXACTLY)) return;
    }
    hidden_name[length - 2] = '_';
    hidden_name[length] = 0xFB;
    hidden_name[length + 1] = 0;
    if (on) {
        if (name->macro != NO_MACRO) return;
        DEFINE_MACRO(plain_name, hidden_name);
    }
    else if (name->macro != NO_MACRO) {
        text = name->macro;
        if (*text++ == (char) 0xFF && !STRING_COMPARE(text, hidden_name)) name->macro = NO_MACRO;
    }
}

void far pascal SWITCH_ALL_INTRINSICS(void)
{
    int number;
    SYMBOL symbol;
    struct Intrinsic near *intrinsic;
    if (SESSION_PHASE != PHASE_OUTPUT) return;
    STRING_COPY(SAVED_TEXT, NUMBER_TEXT);
    for (number = 0, intrinsic = INTRINSICS; intrinsic->name; intrinsic++, number++) {
        _SI = (unsigned) intrinsic->name;
        symbol = FIND_IN_SCOPE(FIND_NAME(), 0, GLOBAL_SCOPE);
        if (symbol && symbol->storage == SC_INTRINSIC && symbol->type) SWITCH_INTRINSIC(symbol, (byte) INLINE_INTRINSICS);
    }
    STRING_COPY(NUMBER_TEXT, SAVED_TEXT);
}

static SYMBOL near pascal DECLARE_LOCAL_EXTERN(NAME name, SCOPE scope, NAME_SPACE space, TYPE type, int segment, unsigned flags);

/* a name that is known already in this scope gets what the new declaration adds, or there is a message; FLAGS with SYMF_NAMELESS:
   it is not looked for */
SYMBOL far pascal DECLARE_SYMBOL(NAME name, SCOPE scope, NAME_SPACE space, byte storage, TYPE type, int segment, unsigned flags)
{
    SYMBOL symbol, tag;
    unsigned is_far;
    int size;
    is_far = flags & SYMF_FAR;
    tag = 0;
    if (scope->kind <= SCOPE_CLASS) {
        int number;
        if (flags & SYMF_NAMELESS) goto add;
        number = scope->names.number;
        for (symbol = name->symbols; symbol; symbol = NEXT_IN_SCOPE(symbol)) {
            if (symbol->scope_number == number) {
            if (SYMBOL_SPACE(symbol) == space) goto known;
            if (SYMBOL_SPACE(symbol) == SPACE_ANY && space == 0) { SYMBOL_SPACE(symbol) = space; goto known; }
            if (CPLUSPLUS == 0) continue;
            if (SYMBOL_SPACE(symbol) == 0 && space == SPACE_TAG) {
                tag = symbol;
                if (symbol->storage == SC_TYPEDEF && !TYPES_COMPATIBLE(symbol->type, type, COMPARE_EXACTLY))
                    REPORT_MULTIPLE_DECLARATION(name);
            }
            else if (SYMBOL_SPACE(symbol) == SPACE_TAG && space == 0) {
                if (storage == SC_TYPEDEF && !TYPES_COMPATIBLE(symbol->type, type, COMPARE_EXACTLY))
                    REPORT_MULTIPLE_DECLARATION(name);
                else if (symbol->type->kind == TK_ENUM && symbol->type != type)
                    REPORT_MULTIPLE_DECLARATION(name);
            }
            }
        }
        goto add;

    known:
        if (symbol->flags & flags & SYMF_ASSIGNED) {
            if (type->kind != TK_FUNCTION && storage <= SC_BLOCK_STATIC) REPORT_NAME_ERROR(MSG_INITIALIZED_TWICE, name);
            else REPORT_MULTIPLE_DECLARATION(name);
            return symbol;
        }
        switch (storage) {
        case SC_EXTERN:
            if (symbol->storage == SC_INTRINSIC) {
                if (!symbol->type) {
                    symbol->type = type;
                    if (INLINE_INTRINSICS) SWITCH_INTRINSIC(symbol, (byte) INLINE_INTRINSICS);
                    return symbol;
                }
                break;
            }
            if (symbol->storage != SC_EXTERN && symbol->storage != SC_STATIC && symbol->storage != SC_GLOBAL)
                REPORT_MULTIPLE_DECLARATION(name);
            else if (is_far && symbol->storage == SC_EXTERN && symbol->segment != -1)
                REPORT_MULTIPLE_DECLARATION(name);
            break;
        case SC_GLOBAL:
            symbol->flags |= SYMF_USED;
        case SC_STATIC:
            if (symbol->storage != SC_EXTERN && symbol->storage != SC_GLOBAL && symbol->storage != SC_STATIC)
                REPORT_MULTIPLE_DECLARATION(name);
            else if (symbol->storage != SC_STATIC) {
                if (LANGUAGE == LANG_ANSI && storage == SC_STATIC && symbol->storage == SC_EXTERN)
                    REPORT_SYMBOL_WARNING(MSG_BOTH_EXTERN_AND_STATIC, symbol);
                symbol->storage = storage;
                symbol->flags |= SYMF_WARNED;
            }
            if (flags & SYMF_ASSIGNED) symbol->segment = segment;
            break;
        case SC_TYPEDEF:
            if (symbol->storage == SC_TYPEDEF && (CPLUSPLUS || LANGUAGE != LANG_ANSI)
                && TYPES_COMPATIBLE(symbol->type, type, COMPARE_EXACTLY)) return symbol;
        default:
            REPORT_MULTIPLE_DECLARATION(name);
            return symbol;
        }
        symbol->flags &= ~SYMF_FAR;
        symbol->flags |= flags;
        if (TYPES_COMPATIBLE(symbol->type, type, COMPARE_EXACTLY)) symbol->type = FULLER_TYPE(type, symbol->type);
        else REPORT_NAME_ERROR(MSG_REDECLARED_TYPE, name);
        return symbol;
    }

    if (!(flags & SYMF_NAMELESS)) {
        for (symbol = scope->names.symbols; symbol; symbol = NEXT_IN_SCOPE(symbol)) {
            if (symbol->name != name) continue;
            if (SYMBOL_SPACE(symbol) == space) break;
            if (CPLUSPLUS == 0) continue;
            if (SYMBOL_SPACE(symbol) == 0 && space == SPACE_TAG) {
                if (symbol->storage == SC_TYPEDEF && !TYPES_COMPATIBLE(symbol->type, type, COMPARE_EXACTLY))
                    REPORT_MULTIPLE_DECLARATION(name);
            }
            else if (SYMBOL_SPACE(symbol) == SPACE_TAG && space == 0) {
                if (storage == SC_TYPEDEF && !TYPES_COMPATIBLE(symbol->type, type, COMPARE_EXACTLY))
                    REPORT_MULTIPLE_DECLARATION(name);
                else if (symbol->type->kind == TK_ENUM && symbol->type != type)
                    REPORT_MULTIPLE_DECLARATION(name);
            }
        }
        if (storage == SC_EXTERN) {
            if (symbol) {
                SYMBOL global;
                if (symbol->storage != SC_EXTERN) REPORT_MULTIPLE_DECLARATION(name);
                global = LOCAL_EXTERN(symbol);
                if (!TYPES_COMPATIBLE(global->type, type, COMPARE_EXACTLY)) REPORT_NAME_ERROR(MSG_REDECLARED_TYPE, name);
                else global->type = FULLER_TYPE(type, global->type);
                return global;
            }
            return DECLARE_LOCAL_EXTERN(name, scope, space, type, segment, flags);
        }
        if (symbol) {
            if (CPLUSPLUS && storage == SC_TYPEDEF && symbol->storage == SC_TYPEDEF
                && TYPES_COMPATIBLE(symbol->type, type, COMPARE_EXACTLY)) return symbol;
            REPORT_MULTIPLE_DECLARATION(name);
            return symbol;
        }
    }
    switch (storage) {
    case SC_TYPEDEF:
    case SC_KNOWN_CONST:
        flags |= SYMF_USED;
    case SC_BLOCK_STATIC:
        flags |= SYMF_WARNED;
    }
    size = SYMBOL_SIZES[storage];
    if (CPLUSPLUS && storage <= SC_BLOCK_STATIC && type && type->kind == TK_FUNCTION) size = FUNCTION_SYMBOL_SIZE;
    if (storage == SC_BLOCK_STATIC || storage == SC_ENUM_CONST || storage == SC_TAG && CPLUSPLUS) symbol = KEEP_ALLOC(size, KEEP_SYMBOL);
    else if (scope->kind == SCOPE_PROTOTYPE && storage == SC_TAG || scope->kind == SCOPE_TEMPLATE) symbol = KEEP_ALLOC(size, KEEP_SYMBOL);
    else symbol = SCRATCH_ALLOC(size);
    NEXT_IN_SCOPE(symbol) = scope->names.symbols;
    scope->names.symbols = symbol;
    symbol->storage = storage;
    symbol->type = type;
    symbol->name = name;
    symbol->flags = flags;
    SYMBOL_SPACE(symbol) = space;
    symbol->segment = segment;
    return symbol;

add:
    if (!is_far && type->kind == TK_FUNCTION) segment = CODE_SEGMENT;
    switch (storage) {
    case SC_STATIC:
        flags |= SYMF_WARNED;
        break;
    case SC_PSEUDO_REG:
    case SC_INTRINSIC:
        flags |= SYMF_WARNED | SYMF_USED;
        break;
    case SC_EXTERN:
        if (is_far) segment = -1;
        break;
    case SC_GLOBAL:
    case SC_TYPEDEF:
    case SC_KNOWN_CONST:
        flags |= SYMF_WARNED | SYMF_USED;
    }
    size = SYMBOL_SIZES[storage];
    if (CPLUSPLUS) {
        if (storage == SC_INTRINSIC || storage <= SC_BLOCK_STATIC && type && type->kind == TK_FUNCTION) size = FUNCTION_SYMBOL_SIZE;
        else if (flags & SYMF_CLASS_MEMBER) size = 0x2A;
    }
    symbol = KEEP_ALLOC(size, KEEP_SYMBOL);
    if (tag) {
        if (tag->storage == SC_KNOWN_CONST) tag = NEXT_IN_SCOPE(tag);
        NEXT_IN_SCOPE(symbol) = NEXT_IN_SCOPE(tag);
        NEXT_IN_SCOPE(tag) = symbol;
    }
    else {
        NEXT_IN_SCOPE(symbol) = name->symbols;
        name->symbols = symbol;
    }
    symbol->all_next = ALL_SYMBOLS;
    ALL_SYMBOLS = symbol;
    symbol->scope_number = scope->names.number;
    symbol->storage = storage;
    symbol->type = type;
    symbol->name = name;
    SYMBOL_SPACE(symbol) = space;
    symbol->flags = flags;
    symbol->segment = segment;
    return symbol;
}

/* extern in a function: the symbol belongs to the file, and the scope gets one that leads to it */
static SYMBOL near pascal DECLARE_LOCAL_EXTERN(NAME name, SCOPE scope, NAME_SPACE space, TYPE type, int segment, unsigned flags)
{
    SYMBOL symbol;
    int size;
    unsigned no_segment;
    no_segment = flags & SYMF_FAR;
    no_segment = flags & SYMF_FAR;      /* match: twice */
    for (symbol = name->symbols; symbol; symbol = NEXT_IN_SCOPE(symbol)) {
        if (symbol->scope_number == GLOBAL_SCOPE_NUMBER) {
            if (SYMBOL_SPACE(symbol) == space) goto known;
            if (SYMBOL_SPACE(symbol) == SPACE_ANY) goto known;
        }
    }
    if (no_segment) segment = -1;
    else if (type->kind == TK_FUNCTION) segment = CODE_SEGMENT;
    size = 0x20;
    if (CPLUSPLUS && type->kind == TK_FUNCTION) size = FUNCTION_SYMBOL_SIZE;
    symbol = KEEP_ALLOC(size, KEEP_SYMBOL);
    symbol->all_next = ALL_SYMBOLS;
    ALL_SYMBOLS = symbol;
    symbol->storage = SC_EXTERN;
    symbol->type = type;
    symbol->name = name;
    SYMBOL_SPACE(symbol) = SPACE_ANY;
    symbol->flags = flags;
    symbol->scope_number = GLOBAL_SCOPE_NUMBER;
    symbol->segment = segment;
    NEXT_IN_SCOPE(symbol) = name->symbols;
    name->symbols = symbol;
    goto add;

known:
    if (symbol->storage == SC_INTRINSIC && !symbol->type) {
        symbol->type = type;
        return symbol;
    }
    symbol->flags |= flags;
    if (symbol->storage != SC_EXTERN && symbol->storage != SC_STATIC && symbol->storage != SC_GLOBAL)
        REPORT_MULTIPLE_DECLARATION(name);
    else if (no_segment && symbol->storage == SC_EXTERN && symbol->segment != -1) REPORT_MULTIPLE_DECLARATION(name);
    else if (TYPES_COMPATIBLE(symbol->type, type, COMPARE_EXACTLY)) symbol->type = FULLER_TYPE(type, symbol->type);
    else if (CPLUSPLUS && type->kind == TK_FUNCTION && symbol->type->kind == TK_FUNCTION) symbol = DECLARE_OVERLOADED(symbol, type);
    else REPORT_NAME_ERROR(MSG_REDECLARED_TYPE, name);

add:
    {
        SYMBOL local;
        local = SCRATCH_ALLOC(0x20);
        local->storage = SC_EXTERN;
        local->name = name;
        LOCAL_EXTERN(local) = symbol;
        local->flags = symbol->flags;
        NEXT_IN_SCOPE(local) = scope->names.symbols;
        scope->names.symbols = local;
    }
    return symbol;
}

/* for the value of a function with a class as its result */
SYMBOL far pascal NEW_RESULT_VARIABLE(TYPE type)
{
    return DECLARE_SYMBOL(BLANK_NAME, CURRENT_SCOPE, 0, CURRENT_SCOPE->kind == SCOPE_FUNCTION ? SC_AUTO : SC_BLOCK_STATIC, type, 0,
                          SYMF_NAMELESS);
}

SYMBOL far pascal NEW_TEMPORARY(TYPE type)
{
    SYMBOL symbol;
    if (CPLUSPLUS && type->kind == TK_STRUCT && AS_STRUCT(type)->flags & STF_ABSTRACT)
        REPORT_ERROR(MSG_ABSTRACT_CLASS, (char far *) SPELL_STRUCT(type));
    symbol = DECLARE_SYMBOL(TEMPORARY_NAME, CURRENT_SCOPE, 0, CURRENT_SCOPE->kind == SCOPE_FUNCTION ? SC_AUTO : SC_BLOCK_STATIC, type, 0,
                            SYMF_NAMELESS | SYMF_USED | SYMF_WARNED);
    symbol->segment = -1;
    symbol->value = TEMPORARY_COUNT;
    TEMPORARY_COUNT++;
    return symbol;
}

/* the new scope becomes the present one, when OUTER is that */
SCOPE far pascal ENTER_SCOPE(register int kind, SCOPE outer)
{
    SCOPE scope;
    TEMPORARIES = FILE_LIST;
    if (kind <= SCOPE_CLASS) {
        scope = KEEP_ALLOC(sizeof(struct Scope), KEEP_SCOPE);
        LAST_SCOPE_NUMBER++;
        scope->names.number = LAST_SCOPE_NUMBER;
    }
    else {
        if (kind == SCOPE_FUNCTION) {
            TEMPORARIES = FUNCTION_LIST;
            scope = SCRATCH_ALLOC(sizeof(struct Scope));
        }
        else scope = HEAP_ALLOC(sizeof(struct Scope));
        scope->names.symbols = 0;
    }
    scope->kind = kind;
    scope->outer = outer;
    if (CURRENT_SCOPE == outer) CURRENT_SCOPE = scope;
    return scope;
}

int far pascal NEW_SCOPE_NUMBER(void)
{
    LAST_SCOPE_NUMBER++;
    return LAST_SCOPE_NUMBER;
}

/* with the warnings about names that were not used */
void far pascal LEAVE_SCOPE(void)
{
    SCOPE scope;
    SYMBOL symbol;
    unsigned use;
    scope = CURRENT_SCOPE;
    CURRENT_SCOPE = scope->outer;
    if (scope->kind <= SCOPE_CLASS) goto done;
    {
        if (scope->kind == SCOPE_PROTOTYPE) HEAP_FREE(scope);
        else
            for (symbol = scope->names.symbols; symbol; symbol = NEXT_IN_SCOPE(symbol)) {
                if (!symbol->name) continue;
                if (symbol->storage == SC_TAG) {
                    if (symbol->type->kind != TK_ENUM && AS_STRUCT(symbol->type)->size == 0 && !(int) CPLUSPLUS)
                        REPORT_SYMBOL_WARNING(MSG_UNDEFINED_STRUCT_WARNING, symbol);
                    continue;
                }
                if (symbol->storage != SC_EXTERN && !READING_INLINE_BODY) {
                use = symbol->flags & (SYMF_WARNED | SYMF_USED);
                if (use == SYMF_WARNED) {
                    if (symbol->storage == SC_PARAM) {
                        if (!(symbol->flags & SYMF_NAMELESS) && !(int) ARGSUSED_PENDING)
                            REPORT_SYMBOL_WARNING(MSG_PARAMETER_NEVER_USED, symbol);
                    }
                    else if (SYMBOL_SPACE(symbol) != SPACE_LABEL && symbol->storage != SC_TYPEDEF)
                        REPORT_SYMBOL_WARNING(MSG_VALUE_NEVER_USED, symbol);
                }
                else if (!use && !(symbol->flags & SYMF_NAMELESS)) REPORT_SYMBOL_WARNING(MSG_DECLARED_NOT_USED, symbol);
                }
            }
    }
done:
    if (CURRENT_SCOPE->kind == SCOPE_FUNCTION) TEMPORARIES = FUNCTION_LIST;
    else TEMPORARIES = FILE_LIST;
}

/* a data member of a struct in C. Each struct has a number of its own, and those after it belong to the structs that are read inside of
   it: so a member with a number that is not smaller can be one of this struct. */
SYMBOL far pascal ADD_STRUCT_MEMBER(NAME name, SYMBOL _ss *first, SYMBOL _ss *last, TYPE type, unsigned offset, int shift, int width,
                                    int qualifiers, int scope)
{
    SYMBOL member, other;
    for (other = name->symbols; other && (unsigned) other->scope_number >= (unsigned) scope; other = NEXT_IN_SCOPE(other))
        if (other->scope_number == scope && SYMBOL_SPACE(other) == 0) {
            REPORT_MULTIPLE_DECLARATION(name);
            return 0;
        }
    other = *last;
    member = *last = KEEP_ALLOC(SYMBOL_SIZES[SC_MEMBER], KEEP_SYMBOL);
    NEXT_IN_SCOPE(member) = name->symbols;
    name->symbols = member;
    if (*first) other->next = member;
    else *first = member;
    member->storage = SC_MEMBER;
    SYMBOL_SPACE(member) = 0;
    member->name = name;
    member->value = offset;
    BITFIELD_SHIFT(member) = shift;
    BITFIELD_WIDTH(member) = width;
    member->type = type;
    member->flags = qualifiers;
    member->scope_number = scope;
    return member;
}

/* a function of the library that the compiler calls */
SYMBOL far pascal DECLARE_NAMED_GLOBAL(char near *text, int is_pascal)
{
    SYMBOL symbol;
    NAME name;
    unsigned flags;
    _SI = (unsigned) text;
    name = FIND_NAME();
    symbol = FIND_IN_SCOPE(name, 0, GLOBAL_SCOPE);
    if (symbol) symbol->flags |= SYMF_USED;
    else {
        flags = SYMF_USED;
        if (!(int) NEAR_HELPER_CALLS) flags |= SYMF_FAR;
        if (is_pascal) flags |= SYMF_PASCAL;
        symbol = DECLARE_SYMBOL(name, GLOBAL_SCOPE, 0, SC_EXTERN, HELPER_TYPE, 0, flags);
    }
    return symbol;
}

/* whether another struct has such a member at another place or with another type */
static int near pascal IS_AMBIGUOUS_MEMBER(SYMBOL member)
{
    if (FOUND_MEMBER && (FOUND_MEMBER->value != member->value || !TYPES_COMPATIBLE(FOUND_MEMBER->type, member->type, COMPARE_EXACTLY))) {
        REPORT_SYMBOL_ERROR(MSG_AMBIGUOUS_MEMBER, member);
        return 1;
    }
    FOUND_MEMBER = member;
    return 0;
}

/* a member named in an assembler statement without its struct: of any struct that is known here */
SYMBOL far pascal FIND_ASM_MEMBER(NAME name)
{
    NAME far *list;
    NAME other;
    SYMBOL tag;
    SCOPE scope;
    FOUND_MEMBER = 0;
    for (list = NAME_TABLE; list < NAME_TABLE + 1024; list++) {
        for (other = *list; other; other = other->next)
            for (tag = other->symbols; tag; tag = NEXT_IN_SCOPE(tag))
                if (tag->storage == SC_TAG && tag->type->kind == TK_STRUCT) {
                    SYMBOL member;
                    member = FIND_MEMBER(name, tag->type);
                    if (member && IS_AMBIGUOUS_MEMBER(member)) return FOUND_MEMBER;
                }
    }
    for (scope = CURRENT_SCOPE; scope != GLOBAL_SCOPE; scope = scope->outer) {
        SYMBOL tag, member;
        for (tag = scope->names.symbols; tag; tag = NEXT_IN_SCOPE(tag)) {
            if (tag->storage != SC_TAG) continue;
            if (tag->type->kind != TK_STRUCT) continue;
            member = FIND_MEMBER(name, tag->type);
            if (member && IS_AMBIGUOUS_MEMBER(member)) return FOUND_MEMBER;
        }
    }
    return FOUND_MEMBER;
}
