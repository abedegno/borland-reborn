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

#ifndef EXPRPOOL_C     /* defined in EXPRPOOL.C */
extern int PARSE_STATE;
#endif
#ifndef GLOBALS_C     /* defined in GLOBALS.C */
extern byte CPLUSPLUS;
extern byte MODEL_FAR_CODE, MODEL_FAR_DATA;
#endif
extern byte LANGUAGE;                   /* LANG_... */
#define LANG_ANSI 1

/* what a kind of type is, by TK_... */
extern byte KIND_FLAGS[];
#define KF_INTEGER      1
#define KF_REAL         2
#define KF_POINTER      0x14
#define KF_UNSIGNED     0x20
#define KF_MEMBER_PTR   0x80
struct KindSize { byte code, like, align, size; };
extern struct KindSize KIND_SIZES[];       /* like: the signed kind of the same size */
struct KindLimits { long minimum, maximum; };
extern struct KindLimits KIND_LIMITS[];            /* of the whole numbers only, from TK_CHAR on */
#define KIND_RANGE(kind) KIND_LIMITS[(kind) - TK_CHAR]

/* options */
extern byte UNSIGNED_CHAR;             /* -K */
extern byte DS_IS_NOT_SS;           /* the stack may be in a segment of its own */
extern byte SS_EQUALS_DS;

extern byte OPERATOR_HAS_EFFECT[];

#ifdef IDE                              /* the lowest SP that the functions that call themselves accept */
#define STACK_LIMIT     0xE06C
#elif defined(BCC)
#define STACK_LIMIT     0x985C
#else
#define STACK_LIMIT     0x3BDC
#endif

/* memory that stays to the end of the file; the size goes in CX. In the compiler, which can write this memory to a file with
   precompiled headers, a byte before each record says what it is; it goes in AL. */
void far *far pascal KEEP_ALLOC_CX(void);
#ifdef BCC
#define KEEP_ALLOC(size, what)  (_CX = (size) + 1, _AL = (what), KEEP_ALLOC_CX())
void far *far pascal KEEP_ALLOC_SOME(unsigned header, unsigned size, byte what, unsigned far *count);
#else
#define KEEP_ALLOC(size, what)  (_CX = (size), KEEP_ALLOC_CX())
void far *far pascal KEEP_ALLOC_SOME(unsigned header, unsigned size, unsigned far *count);	/* fills COUNT: how many of SIZE behind HEADER */
#endif
#define KEEP_TYPE       2
#define KEEP_SCOPE      1
#define KEEP_SYMBOL     3
#define KEEP_PARAM      4
#define KEEP_BASE_NAME  5
#define KEEP_BASE       6               /* struct Base and struct VirtualBase */
#define KEEP_CLASS_LIST 7
#define KEEP_FRIEND_FUNCTION 8
#define KEEP_EXPR       9
#define KEEP_TOKENS     10
#define KEEP_FILE_NAME  11
#define KEEP_POINTER_TYPES 12
#define KEEP_SYMBOL_LIST 13
#define KEEP_TEMPLATE_ARGUMENT 15
#define KEEP_TEMPLATE_PARAM 16
#define KEEP_TEMPLATE_MEMBER 17
#define KEEP_EXPANSION  18
#define KEEP_WAITING_EXPANSION 19
#define KEEP_END_OF_CHUNK 20
#define KEEP_NAME       250
#define KEEP_MACRO      251

#include "MSG.H"
#include "SYMCLASS.H"

void far cdecl REPORT_FATAL(int message, ...);
void far cdecl REPORT_WARNING(int message, ...);
void far cdecl REPORT_SYMBOL_WARNING(int message, SYMBOL symbol);
void far cdecl REPORT_SYMBOL_ERROR(int message, SYMBOL symbol);
void far cdecl REPORT_NAME_ERROR(int message, NAME name);
int far pascal STRING_COMPARE(char far *a, char far *b);

EXPR far pascal ALLOC_EXPR_NODE(void);
EXPR far pascal MAKE_NODE(int op, TYPE type, EXPR left, EXPR right);
EXPR far pascal MAKE_INT_CONSTANT(TYPE type, long value);
EXPR far pascal MAKE_REAL_CONSTANT(TYPE type, void far *value);
EXPR far pascal MAKE_ERROR_NODE(void);
EXPR far pascal REPORT_EXPR_ERROR(int message);
EXPR far pascal MAKE_SYMBOL_NODE(SYMBOL symbol);
EXPR far pascal MAKE_OFFSET_NODE(int op, TYPE type, int offset);
EXPR far pascal MAKE_BITFIELD_NODE(EXPR value, TYPE type, byte width, byte shift);
EXPR far pascal CONVERT_EXPR_TO_TYPE(EXPR value, TYPE type);
void far pascal MARK_USES(EXPR node);
int far pascal IS_NULL_POINTER(EXPR node);
EXPR far pascal MAKE_NAME_NODE(int op, SYMBOL symbol);
EXPR far pascal MAKE_STORAGE_NODE(int op, TYPE type, SYMBOL symbol, int offset, int flags);
void far pascal CHECK_UNUSED_VALUE(EXPR node);
EXPR far pascal SIMPLIFY_EXPRESSION(EXPR value);
/* types: see TYPEREC.C, TYPECOMP.C and TYPESIZE.C */
#ifndef TYPEREC_C     /* defined in TYPEREC.C */
extern TYPE BASIC_TYPES[];              /* by kind, to TK_VOID */
extern TYPE CHAR_TYPE;            /* char, or unsigned char with -K */
#endif
#define ERROR_TYPE      BASIC_TYPES[TK_UNDEFINED]
TYPE far pascal NEW_ARRAY_TYPE(long count, TYPE element, int huge_array);
TYPE far pascal NEW_FUNCTION_TYPE(TYPE result, struct Param far *params, byte convention, byte flags);
TYPE far pascal NEW_POINTER_TYPE(TYPE target, int kind, int qualifiers, char far *base, byte mode);
TYPE far pascal NEW_ENUM_TYPE(void);
TYPE far pascal NEW_STRUCT_TYPE(unsigned flags);
TYPE far pascal NEW_MEMBER_PTR_TYPE(TYPE target, TYPE owner, byte bases, int flags);
int far pascal MEMBER_PTR_SIZE(TYPE type);
int far pascal TYPES_COMPATIBLE(TYPE a, TYPE b, byte strict);
int far pascal IS_MEMORY_REFERENCE(EXPR value);
unsigned long far pascal TYPE_SIZE(TYPE type);
int far pascal IS_INFINITE(void far *real);
long far pascal TRUNCATE_CONSTANT(long number, int kind);

void far pascal RTL_LONG_TO_LDOUBLE(long number, void far *real);
void far pascal RTL_ULONG_TO_LDOUBLE(unsigned long number, void far *real);
void far pascal RTL_LDOUBLE_ROUND_TO_FLOAT(void far *real);
void far pascal RTL_LDOUBLE_ROUND_TO_DOUBLE(void far *real);
long far pascal RTL_LDOUBLE_TO_LONG(void far *real);
unsigned long far pascal RTL_LDOUBLE_TO_ULONG(void far *real);
#endif
