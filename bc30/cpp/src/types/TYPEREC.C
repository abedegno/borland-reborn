/* segment: 6 at 0702 */
/* in BCC: in TYPES.C */
/* in the IDE: in TYPES.C */
/* TYPEREC.C: making the records of types */
#define TYPEREC_C
#include "TREES.H"
#include "CPP.H"
#include "INPUT.H"
#include "TYPEPOOL.H"

#ifdef IDE
/* a type that an expression of the debugger makes is forgotten with the expression */
#include "DEBUGEXP.H"
#define TYPE_ALLOC(type, size) \
    if (COMPILER_USE == USE_EXPRESSION) \
        type = EXPRESSION_ALLOC(size); \
    else \
        type = KEEP_ALLOC(size, KEEP_TYPE)
#else
#define TYPE_ALLOC(type, size) type = KEEP_ALLOC(size, KEEP_TYPE)
#endif

/* what a kind of type is */
byte KIND_FLAGS[] = {
    KF_UNSIGNED | KF_INTEGER,                                       /* undefined */
    KF_INTEGER, KF_UNSIGNED | KF_INTEGER,                           /* char */
    KF_INTEGER, KF_UNSIGNED | KF_INTEGER,                           /* short */
    KF_INTEGER, KF_UNSIGNED | KF_INTEGER,                           /* int */
    KF_INTEGER, KF_UNSIGNED | KF_INTEGER,                           /* long */
    KF_REAL, KF_REAL, KF_REAL,
    0,                                                              /* void */
    8 | 4, 8 | 0x10, 8 | 4, 8 | 4,                                  /* near, _seg, far, huge */
    0, 0, 0,                                                        /* array, function, struct */
    KF_INTEGER,                                                     /* enum */
    0x80,                                                           /* pointer to member */
    0
};

/* how long the record of each kind is */
static byte C_RECORD_SIZES[] = {
    4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 14, 14, 14, 14, 14, 14, 16, 18, 0, 0
};
static byte CPP_RECORD_SIZES[] = {
    4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 14, 14, 14, 14, 14, 14, 54, 18, 14, 8
};

/* the numbers that the debugger has for the basic types */
static byte DEBUG_IDS[] = { 0, 2, 8, 4, 10, 4, 10, 6, 12, 14, 15, 16, 1 };

#define OFFSET_OF(pointer)      (*(unsigned *) &(pointer))

byte near *RECORD_SIZES;
TYPE BASIC_TYPES[TK_VOID + 1];
TYPE CHAR_TYPE;
#ifdef BCC
TYPE IMPLICIT_FUNCTION_TYPE;
TYPE HELPER_TYPE;
#else
static char unused_8[8];
#endif
TYPE UNDECLARED_TYPE;
int PARAM_RECORD_SIZE;
struct TypePool POINTER_TYPES;

void far pascal INIT_TYPES(void)
{
    TYPE type;
    int kind;

    RECORD_SIZES = CPLUSPLUS ? CPP_RECORD_SIZES : C_RECORD_SIZES;
    PARAM_RECORD_SIZE = CPLUSPLUS ? 20 : 16;
    POINTER_TYPES.first = POINTER_TYPES.last = 0;
    POINTER_TYPES.left = 0;
    POINTER_TYPES.free = 0;
    for (kind = 0; kind <= TK_VOID; kind++) {
        BASIC_TYPES[kind] = type = KEEP_ALLOC(RECORD_SIZES[kind], KEEP_TYPE);
        type->kind = kind;
        type->debug_id = DEBUG_IDS[kind];
    }
    CHAR_TYPE = BASIC_TYPES[UNSIGNED_CHAR ? TK_UCHAR : TK_CHAR];
}

void far pascal FREE_TYPES(void)
{
}

TYPE far pascal NEW_ARRAY_TYPE(long count, TYPE element, int huge_array)
{
    long size;
    TYPE type;

    size = TYPE_SIZE(element);
    if (huge_array & TA_HUGE_ARRAY) {
        if ((unsigned long) (size * count) > 0xFFFFFFL)
            REPORT_ERROR(MSG_ARRAY_TOO_LARGE);
    } else if ((unsigned long) (size * count) > 0xFFFFL)
        REPORT_ERROR(MSG_ARRAY_TOO_LARGE);
    TYPE_ALLOC(type, RECORD_SIZES[TK_ARRAY]);
    type->kind = TK_ARRAY;
    type->target = element;
    type->more.count = count;
    type->attributes = huge_array;
    return type;
}

TYPE far pascal NEW_FUNCTION_TYPE(TYPE result, struct Param far *params, byte convention, byte flags)
{
    TYPE type = KEEP_ALLOC(RECORD_SIZES[TK_FUNCTION], KEEP_TYPE);

    type->kind = TK_FUNCTION;
    type->target = result;
    type->more.params = params;
    type->attributes = flags;
    type->mode = convention;
    return type;
}

/* pointer types are made only once: the same one is given back for the same arguments */
TYPE far pascal NEW_POINTER_TYPE(TYPE target, int kind, int qualifiers, char far *base, byte mode)
{
    TYPE type;
    struct TypeBlock far *block;
    union { struct Type type; char longest[54]; } made;
    int size;

    size = RECORD_SIZES[kind];
    made.type.kind = kind;
    made.type.debug_id = 0;
    made.type.attributes = qualifiers;
    made.type.target = target;
    made.type.mode = mode;
    made.type.more.base = base;
    type = FIND_POINTER_TYPE(&made.type, size);
    if (type == 0) {
        if (POINTER_TYPES.left == 0) {
#ifdef BCC
            block = KEEP_ALLOC_SOME(sizeof(struct TypeBlock), size, KEEP_POINTER_TYPES, &POINTER_TYPES.left);
#else
            block = KEEP_ALLOC_SOME(sizeof(struct TypeBlock), size, &POINTER_TYPES.left);
#endif
            block->next = 0;
            block->size = POINTER_TYPES.left;
            block->used = 0;
            if (POINTER_TYPES.last)
                POINTER_TYPES.last->next = block;
            else
                POINTER_TYPES.first = block;
            POINTER_TYPES.last = block;
            POINTER_TYPES.free = (char far *) (block + 1);
        }
        type = (TYPE) POINTER_TYPES.free;
        OFFSET_OF(POINTER_TYPES.free) = OFFSET_OF(POINTER_TYPES.free) + size;
        POINTER_TYPES.left--;
        POINTER_TYPES.last->used++;
        RTL_MEMMOVE(type, &made, size);
    }
    return type;
}

TYPE far pascal NEW_ENUM_TYPE(void)
{
    TYPE type;

    TYPE_ALLOC(type, RECORD_SIZES[TK_ENUM]);
    type->kind = TK_ENUM;
    AS_ENUM(type)->base = BASIC_TYPES[TK_INT];
    return type;
}

TYPE far pascal NEW_STRUCT_TYPE(unsigned flags)
{
    TYPE type;

    TYPE_ALLOC(type, RECORD_SIZES[TK_STRUCT]);
    type->kind = TK_STRUCT;
    AS_STRUCT(type)->flags = flags;
    return type;
}
