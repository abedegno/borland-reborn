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
    NAME next;                          /* 0h: with the same hash */
    SYMBOL symbols;                     /* 4h: what it means in the file and in classes, by NEXT_IN_SCOPE */
    char far *macro;                    /* 8h: its text, or NO_MACRO */
    byte token;                         /* Ch: TOK_... of a word of the language */
    byte length;                        /* Dh: of the text, without the 0 at its end */
    char text[1];
};

#define NO_MACRO        ((char far *) -1L)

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

struct Param {
    struct Param far *next;
    NAME name;
    TYPE type;
#ifdef BCC                              /* in C++ it is longer: PARAM_RECORD_SIZE */
    byte wC, wD;
    byte qualifiers;                    /* Eh: TA_CONST, TA_VOLATILE */
    EXPR default_value;                 /* Fh: 0 when there is none */
    byte w13;
#endif
};

struct StructType {                     /* longer in C++ */
    int kind;                           /* TK_STRUCT, for a union as well */
    int debug_id;
    unsigned size;                      /* 4h: 0 while it is not defined */
    SYMBOL members;                     /* 6h */
    SYMBOL tag;                         /* Ah */
    unsigned flags;                     /* Eh: STF_... */
};

/* StructType.flags */
#define STF_UNION       0x01
#define STF_CLASS       0x02
#define STF_FAR_THIS    0x04            /* class far: far pointers to its objects; _export and huge have both of these */
#define STF_FAR_OBJECT  0x08            /* class huge: and the objects in segments of their own */
#define STF_EXPORT      0x10            /* class _export */
#define STF_CONSTRUCTOR 0x20            /* it has one */
#define STF_DESTRUCTOR  0x40
#define STF_VIRTUAL_BASES 0x80
#define STF_ABSTRACT    0x100
#define STF_CONSTRUCTOR_RUNS 0x4000     /* probably: its constructor does more than set pointers to virtual functions */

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

#define ENUM_CONSTANTS(type)    (*(SYMBOL far *) &((struct EnumType far *) (type))->w4[0])     /* the first; then by Symbol.next */
#define ENUM_TAG(type)          (*(SYMBOL far *) &((struct EnumType far *) (type))->w4[4])
#define STRUCT_OPTIONS(type)    (*(int far *) ((char far *) (type) + 0x26))                    /* C++: STO_..., the options of -V */
#define AS_STRUCT(type)         ((struct StructType far *) (type))
#define AS_ENUM(type)           ((struct EnumType far *) (type))
#define AS_MEMBER_PTR(type)     ((struct MemberPtrType far *) (type))

struct Symbol {
    SYMBOL next_of_name;                /* 0h: the next one of the same name, or the one declared before it in a function */
    int scope_number;                   /* 4h: which file or class it belongs to: Scope.names.number */
    unsigned flags;                     /* 6h: SYMF_... */
    int w8;
    NAME name;                          /* Ah */
    TYPE type;                          /* Eh */
    SYMBOL all_next;                    /* 12h: in ALL_SYMBOLS */
    int value;                          /* 16h: a number, or the offset in the stack or the segment */
#ifdef BCC                              /* from defined_file on everything is 4 bytes further on */
#define uses segment
    int segment;                        /* 18h: of a parameter how often it is used, of anything else its segment */
    int defined_file, defined_line;     /* the source file (0 none) and the line where it is defined, for a browser: -R */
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
#define MEMBER_OWNER(symbol)    (*(TYPE far *) ((char far *) (symbol) + 0x26))  /* of a member, its class */
#define SYMBOL_SPACE(symbol)    (*(byte far *) &(symbol)->w1B)   /* SPACE_... */
#define SPACE_TAG       1               /* 0: everything else */
#define SPACE_ANY       2               /* extern in a function: the next declaration says which */
#define SPACE_LABEL     3
#define TEMPLATE_VALUE(symbol)  (*(EXPR far *) (*(char far *far *) &(symbol)->value + 6))
#endif

#define SYMF_IN_NEAR_SEGMENT 0x04       /* reached with near pointers */
#define NEXT_IN_SCOPE(symbol)   ((symbol)->next_of_name)       /* the symbol declared before it in the same scope */
#define SYMF_REGISTER   0x08            /* in a register, or wanted there */
#define SYMF_FAR        0x10
#define SYMF_ASSIGNED   0x20
#define SYMF_WARNED     0x40            /* "Possible use of '%s' before definition" was given */
#define SYMF_USED       0x80
#define SYMF_ADDRESSED  0x100
#define SYMF_SIZE_UNKNOWN 0x800         /* probably: it was declared when its type had no size */
#define SYMF_PASCAL     0x400
#define SYMF_EXPORT     0x1000          /* _export; in the type of a function it is the bit TA_REFERENCE */
#define SYMF_FASTCALL   0x2000
#define SYMF_COMMON     0x4000          /* in a segment of its own, which several files can have */
#define SYMF_NAMELESS   0x8000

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
        struct { unsigned low, high; } words;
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
