/* segment: 11 at 0000 */
/* in BCC: 16 at 02F5 */
/* in the IDE: 164 at 15FD */
/* cc: BC20 */
/* opts: -O -G */
/* opts in the IDE: */
/* COMPEND.C: the end of a file, and two questions about symbols that only the compiler asks */
#ifndef IDE
/* the compiler of Borland C++ 2.0, which this file was compiled with, does not know the word */
#define _fastcall
#endif

#include "TREES.H"
#include "CPP.H"
#include "MEMORY.H"
#include "OPTIONS.H"
#ifdef BCC
#include "TOKEN.H"
#include "COMPILER.H"
#endif

#ifdef IDE
#define STORAGE(symbol)         (symbol)->storage
#else
#define STORAGE(symbol)         (signed char) (symbol)->storage
#endif
/* what follows Symbol.storage */
#define MEMBER_FLAGS(symbol)    (symbol)->more_flags
#define MEMBER_STATIC           8
#define MEMBER_OVERLOADED       4       /* probably: the symbol only leads to the functions of this name */
#ifdef BCC
#define NEXT_OVERLOADED(symbol) (*(SYMBOL far *) ((char far *) (symbol) + 0x2C))
#define FIRST_FUNCTION(symbol)  (*(SYMBOL far *) ((char far *) (symbol) + 0x23))
#else
#define NEXT_OVERLOADED(symbol) (*(SYMBOL far *) ((char far *) (symbol) + 0x28))        /* of a member */
#define FIRST_FUNCTION(symbol)  (*(SYMBOL far *) ((char far *) (symbol) + 0x1F))        /* of a name outside a class */
#endif

extern int FILE_JOB;

unsigned long far pascal FREE_MEMORY(void);
void far pascal FINISH_OUTPUT(int failed);
void far pascal END_BACKEND(void);
void far pascal FREE_TYPES(void);
void far pascal FREE_EXPR_POOL(void);
void far pascal DISPOSEJOB(int tag);
void far pascal YOMFORGETJOB(int tag);
void far pascal CLEAR_FILE_STATE(void);

/* the symbol is a variable or a function with an address of its own */
int far pascal HAS_FIXED_ADDRESS(SYMBOL symbol)
{
    if (STORAGE(symbol) <= SC_STATIC)
        return 1;
    if (symbol->storage != SC_MEMBER)
        return 0;
    if (MEMBER_FLAGS(symbol) & MEMBER_STATIC)
        return 1;
    if (symbol->type->kind != TK_FUNCTION)
        return 0;
    if (MEMBER_FLAGS(symbol) & MEMBER_OVERLOADED)
        return 0;
    return 1;
}

/* the function that a name stands for, or 0 */
SYMBOL far pascal FUNCTION_OF_NAME(SYMBOL symbol)
{
    if (symbol->type && symbol->type->kind == TK_FUNCTION) {
        switch (STORAGE(symbol)) {
        case SC_MEMBER:
            for (;;) {
                symbol = NEXT_OVERLOADED(symbol);
                if (!symbol || !(MEMBER_FLAGS(symbol) & MEMBER_OVERLOADED))
                    return symbol;
            }
        case SC_GLOBAL:
        case SC_EXTERN:
        case SC_STATIC:
            return FIRST_FUNCTION(symbol);
        }
    }
    return 0;
}

#ifdef BCC
/* goes over all names of the file: the last warnings about them, and room for the variables that have no value */
static void near pascal FINISH_SYMBOLS(void)
{
    SYMBOL symbol;
    TYPE type;
    SYMBOL variable;
    TYPE variable_type;
    int segment;

    for (symbol = ALL_SYMBOLS; symbol; symbol = NEXT_IN_FILE(symbol)) {
        if (symbol->flags & 0x8000)
            continue;
        type = symbol->type;
        switch (STORAGE(symbol)) {
        case SC_TAG:
            if (type->kind == TK_STRUCT && AS_STRUCT(type)->size == 0 && !CPLUSPLUS)
                REPORT_SYMBOL_WARNING(MSG_UNDEFINED_STRUCT_WARNING, symbol);
            break;
        case SC_EXTERN:
            if (symbol->flags & SYMF_SIZE_UNKNOWN && TYPE_SIZE(type) == 0) {
                symbol->flags &= ~SYMF_SIZE_UNKNOWN;
                continue;
            }
            break;
        case SC_STATIC:
        case SC_BLOCK_STATIC:
            if (!(symbol->flags & SYMF_USED)) {
                if (CPLUSPLUS) {
                    if (symbol->type->kind != TK_FUNCTION || !(FUNCTION_FLAGS(symbol) & 0x1010)) {
                        REPORT_WARNING(MSG_DECLARED_NOT_USED, (char far *) SPELL_SYMBOL(symbol));
                        (void) 0;       /* match: a statement without effect, so that the two calls keep their own ends */
                    }
                } else
                    REPORT_SYMBOL_WARNING(MSG_DECLARED_NOT_USED, symbol);
            }
            /* and then it is as a global name */
        case SC_GLOBAL:
            if (symbol->flags & SYMF_ASSIGNED)
                continue;
            if (type->kind == TK_FUNCTION) {
                if (symbol->flags & SYMF_USED) {
                    if (CPLUSPLUS)
                        REPORT_ERROR(MSG_UNDEFINED_SYMBOL, (char far *) SPELL_SYMBOL(symbol));
                    else
                        REPORT_SYMBOL_ERROR(MSG_UNDEFINED_SYMBOL, symbol);
                }
                continue;
            }
            if (symbol->segment == -1) {
                variable_type = symbol->type;
                if (symbol->flags & SYMF_FAR) {
                    if (variable_type->kind == TK_ARRAY && variable_type->attributes & TA_HUGE_ARRAY)
                        segment = DEFINE_ARRAY_SEGMENTS(variable_type);
                    else
                        segment = DEFINE_FAR_SEGMENT(TYPE_SIZE(variable_type));
                } else
                    segment = BSS_SEGMENT;
                symbol->segment = segment;
            }
            RESERVE_VARIABLE(symbol);
            break;
        case SC_KNOWN_CONST:             /* or a const variable whose value is known: it is only stored when it is needed */
            variable = symbol->next_of_name;
            if (!(variable->flags & SYMF_USED))
                continue;
            if (variable->flags & SYMF_ASSIGNED)
                continue;
            if (variable->storage == SC_STATIC && !(variable->flags & SYMF_ADDRESSED))
                continue;
            variable->flags |= SYMF_USED | SYMF_WARNED | SYMF_ASSIGNED;
            SELECT_SEGMENT(variable->segment);
            if (OPTION_ALIGN)
                ALIGN_SEGMENT(TYPE_ALIGNMENT(variable->type));
            PLACE_SYMBOL(variable);
            EMIT_INITIALIZER_VALUE(MAKE_INT_CONSTANT(symbol->type, *(long far *) &symbol->value), 4);
            break;
        }
    }
}
#endif

void far pascal END_COMPILE(int failed)
{
#ifndef IDE
    unsigned long free = FREE_MEMORY();

    if (MIN_FREE_MEMORY > free)
        MIN_FREE_MEMORY = free;
#endif
#ifdef BCC
    if (!failed) {
        BEGIN_OUTPUT();
        FINISH_SYMBOLS();
    }
#else
    if (!failed)
        BEGIN_OUTPUT();
#endif
    if (SESSION_PHASE == PHASE_OUTPUT)
        FINISH_OUTPUT(failed);
    END_BACKEND();
    FREE_TYPES();
    FREE_EXPR_POOL();
    FREE_ALL_MEMORY();
    DISPOSEJOB(FILE_JOB);
    YOMFORGETJOB(FILE_JOB);
    CLEAR_FILE_STATE();
}
