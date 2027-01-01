/* CPP.H: what the files of CPP.EXE share */
#ifndef CPP_H
#define CPP_H

#define FP_SEG(pointer)         ((unsigned) (void _seg *) (void far *) (pointer))

/* memory for records that are all given back at once */
struct PoolBlock { struct PoolBlock far *next; unsigned size; char data[1]; };
struct Pool {
    struct PoolBlock far *first, far *last;
    char far *free;
    unsigned end;
    unsigned block_size;
    byte keep;
};

void far pascal POOL_INIT(struct Pool far *pool, unsigned block_size, byte keep);
void far pascal POOL_FREE(struct Pool far *pool);
void far pascal POOL_RESET(struct Pool far *pool);
void far *far pascal POOL_ALLOC(struct Pool far *pool, unsigned size);

void far pascal RTL_MEMSET(void far *to, int value, unsigned count);
void far pascal RTL_MEMMOVE(void far *to, void far *from, unsigned count);

void far cdecl REPORT_ERROR(int message, ...);

extern int PARSE_STATE;
extern byte CPLUSPLUS;
extern byte LANGUAGE;                   /* LANG_... */
#define LANG_ANSI 1

/* what a kind of type is, by TK_... */
extern byte KIND_FLAGS[];
#define KF_SIGNED       0x20
#define KF_POINTER      0x14
#define KF_UNSIGNED     2
extern struct { byte code, more[3]; } KIND_SIZES[];

extern byte OPERATOR_HAS_EFFECT[];

#include "MSG.H"
#include "SYMCLASS.H"

void far cdecl REPORT_FATAL(int message, ...);
void far cdecl REPORT_WARNING(int message, ...);
void far cdecl REPORT_SYMBOL_WARNING(int message, SYMBOL symbol);
void far cdecl REPORT_SYMBOL_ERROR(int message, SYMBOL symbol);
int far pascal STRING_COMPARE(char far *a, char far *b);

EXPR far pascal ALLOC_EXPR_NODE(void);
EXPR far pascal MAKE_NODE(int op, TYPE type, EXPR left, EXPR right);
EXPR far pascal MAKE_NAME_NODE(int op, SYMBOL symbol);
EXPR far pascal MAKE_STORAGE_NODE(int op, TYPE type, SYMBOL symbol, int offset, int flags);
void far pascal CHECK_UNUSED_VALUE(EXPR node);
EXPR far pascal SIMPLIFY_EXPRESSION(EXPR value);
int far pascal TYPES_COMPATIBLE(TYPE a, TYPE b, int strict);
int far pascal IS_MEMORY_REFERENCE(EXPR value);
unsigned far pascal TYPE_SIZE(TYPE type);
int far pascal IS_INFINITE(void far *real);
long far pascal TRUNCATE_CONSTANT(long number, int kind);

void far pascal RTL_LONG_TO_LDOUBLE(long number, void far *real);
void far pascal RTL_ULONG_TO_LDOUBLE(unsigned long number, void far *real);
void far pascal RTL_LDOUBLE_ROUND_TO_FLOAT(void far *real);
void far pascal RTL_LDOUBLE_ROUND_TO_DOUBLE(void far *real);
long far pascal RTL_LDOUBLE_TO_LONG(void far *real);
unsigned long far pascal RTL_LDOUBLE_TO_ULONG(void far *real);
#endif
