/* segment: 11 at 0000 */
/* in BCC: 16 at 02F5 */
/* cc: BC20 */
/* opts: -O -G */
/* COMPEND.C: the end of a file, and two questions about symbols that only the compiler asks */
/* the compiler of Borland C++ 2.0, which this file was compiled with, does not know the word */
#define _fastcall

#include "TREES.H"
#include "CPP.H"
#include "MEMORY.H"
#include "OPTIONS.H"

/* what follows Symbol.storage */
#define MEMBER_FLAGS(symbol)    (symbol)->more_flags
#define MEMBER_STATIC           8
#define MEMBER_OVERLOADED       4       /* probably: the symbol only leads to the functions of this name */
#define NEXT_OVERLOADED(symbol) (*(SYMBOL far *) ((char far *) (symbol) + 0x28))        /* of a member */
#define FIRST_FUNCTION(symbol)  (*(SYMBOL far *) ((char far *) (symbol) + 0x1F))        /* of a name outside a class */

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
    if ((signed char) symbol->storage <= SC_STATIC)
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
        switch ((signed char) symbol->storage) {
        case SC_MEMBER:
            do
                symbol = NEXT_OVERLOADED(symbol);
            while (symbol && MEMBER_FLAGS(symbol) & MEMBER_OVERLOADED);
            return symbol;
        case SC_GLOBAL:
        case SC_EXTERN:
        case SC_STATIC:
            return FIRST_FUNCTION(symbol);
        }
    }
    return 0;
}

void far pascal END_COMPILE(int failed)
{
    unsigned long free = FREE_MEMORY();

    if (MIN_FREE_MEMORY > free)
        MIN_FREE_MEMORY = free;
    if (!failed)
        BEGIN_OUTPUT();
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
