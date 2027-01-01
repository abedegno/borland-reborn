/* TREES.H: what the compiler knows about names, types and expressions. All of it is reached through far pointers; version 2.0 had
   offsets into the heap of HEAPMAIN.C instead. The records are packed. */
#ifndef TREES_H
#define TREES_H

typedef unsigned char byte;
typedef struct Name far *NAME;
typedef struct Type far *TYPE;
typedef struct Symbol far *SYMBOL;
typedef struct Expr far *EXPR;

/* a word of the program */
struct Name {
    char w0[12];
    byte token;                         /* Ch: TOK_... of a word of the language */
    char w13;
    char text[1];
};

/* a type. Arrays, functions, near, far, huge and _seg pointers have this record; of the basic types only the first two
   members exist, and the kinds below it have records of their own. INIT_TYPES says how long each is. */
struct Type {
    int kind;                           /* 0h: TK_... */
    int debug_id;                       /* 2h: the number of a basic type for the debugger; of a template parameter, which one */
    byte attributes;                    /* 4h: TA_..., of a function FF_... */
    TYPE target;                        /* 5h: what it points to, returns or consists of */
    union {                             /* 9h */
        long count;                     /* array: the elements, 0 when not known */
        struct Param far *params;       /* function */
        char far *base;                 /* near pointer: the text that it is based on */
    } more;
    byte mode;                          /* Dh: pointer: the segment it is in, PM_...; function: who cleans up, and the name */
};

/* Type.attributes */
#define TA_CONST        0x01
#define TA_VOLATILE     0x02
#define TA_HUGE_ARRAY   0x01            /* of an array */
#define TA_REFERENCE    0x80            /* a pointer made for a C++ reference */
#define FF_FAR          0x01
#define FF_ELLIPSIS     0x04
#define FF_NO_PROTOTYPE 0x08
#define FF_NEAR         0x40            /* written in the source */
#define FF_FAR_GIVEN    0x03            /* written in the source, or of the huge model */

/* Type.mode of a near pointer */
#define PM_CODE         2
#define PM_STACK        3
#define PM_DATA         4

struct Param { struct Param far *next; NAME name; TYPE type; };

struct StructType {                     /* longer in C++ */
    int kind;                           /* TK_STRUCT, for a union as well */
    int debug_id;
    unsigned size;                      /* 4h: 0 while it is not defined */
    SYMBOL members;                     /* 6h */
    SYMBOL tag;                         /* Ah */
    unsigned flags;                     /* Eh: STF_... */
};

/* StructType.flags */
#define STF_HUGE        0x04            /* class huge */
#define STF_FAR         0x08            /* class far */
#define STF_CONSTRUCTOR 0x20            /* an object is made, and copied, by a constructor */
#define STF_DESTRUCTOR  0x40
#define STF_VIRTUAL_BASES 0x80

struct EnumType {
    int kind;
    int debug_id;
    char w4[8];
    TYPE base;                          /* Ch: the integer that holds it */
    char w10[2];
};

struct MemberPtrType {
    int kind;
    int debug_id;
    TYPE target;                        /* 4h */
    TYPE owner;                         /* 8h: the class */
    byte flags;                         /* Ch: 10h for far functions */
    byte bases;                         /* Dh: 2 the class may have several bases, 3 virtual ones too */
};

#define AS_STRUCT(type)         ((struct StructType far *) (type))
#define AS_ENUM(type)           ((struct EnumType far *) (type))
#define AS_MEMBER_PTR(type)     ((struct MemberPtrType far *) (type))

struct Symbol {
    SYMBOL owner;                       /* 0h: of an enum constant, the symbol of the enum (probably) */
    char w4[2];
    unsigned flags;                     /* 6h: SYMF_... */
    int w8;
    NAME name;                          /* Ah */
    TYPE type;                          /* Eh */
    char w12[4];
    int value;                          /* 16h: a number, or the offset in the stack or the segment */
#ifdef BCC                              /* from w1A on everything is 4 bytes further on */
#define uses segment
    int segment;                        /* 18h: of a parameter how often it is used, of anything else its segment */
    int w1A, w1C;
#else
    int uses;                           /* 18h */
#endif
    byte storage;                       /* 1Ah: SC_... */
    char w1B;
    SYMBOL next;                        /* 1Ch: the next member of a struct */
    unsigned more_flags;                /* 20h */
};
#ifdef BCC
#define FUNCTION_FLAGS(symbol)  (*(unsigned far *) &(symbol)->next)      /* of a function that is not a member */
#define TEMPLATE_VALUE(symbol)  (*(EXPR far *) (*(char far *far *) &(symbol)->value + 6))
#endif

#define SYMF_REGISTER   0x08            /* in a register, or wanted there */
#define SYMF_FAR        0x10
#define SYMF_ASSIGNED   0x20
#define SYMF_WARNED     0x40            /* "Possible use of '%s' before definition" was given */
#define SYMF_USED       0x80
#define SYMF_ADDRESSED  0x100

/* a node of an expression */
struct Expr {
    int op;                             /* 0h: EOP_... */
    int kind;                           /* 2h: the kind of its type */
    int flags;                          /* 4h */
    int w6;
    TYPE type;                          /* 8h */
    union {                             /* Ch */
        EXPR expr;                      /* the operand, or the left one */
        SYMBOL symbol;
        long number;
    } left;
    union {                             /* 10h */
        EXPR expr;
        int offset;
        struct { byte width, shift; } field;
    } right;
    char w14[12];
};

/* Expr.flags; the lowest two are TA_CONST and TA_VOLATILE */
#define EF_IN_NEAR_SEGMENT 0x04         /* a name in the code or the data that near pointers reach */
#define EF_IMPLICIT     0x2000          /* an address that was not written: the name of an array or a function */

#define OFFSET_EXPR(node)  (*(EXPR far *) ((char far *) &(node)->left + 2))         /* the operand of operator 42h, after a number */
#define REAL_VALUE(node)   ((void far *) &(node)->left)        /* a real constant: ten bytes, over right as well */

#include "EXPROP.H"
#include "KIND.H"
#endif
