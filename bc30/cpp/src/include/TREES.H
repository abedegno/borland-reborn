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
    char w0[14];
    char text[1];
};

struct Type {
    int kind;                           /* 0h: TK_... */
    byte attributes;                    /* 2h */
    int debug_id;                       /* 3h */
    TYPE target;                        /* 5h: what it points to, returns or consists of */
    void far *params;                   /* 9h */
    byte mode;                          /* Dh */
};

struct Symbol {
    char w0[6];
    unsigned flags;                     /* 6h: SYMF_... */
    int w8;
    NAME name;                          /* Ah */
    TYPE type;                          /* Eh */
    char w12[4];
    int value;                          /* 16h: a number, or the offset in the stack or the segment */
    int uses;                           /* 18h */
    byte storage;                       /* 1Ah: SC_... */
};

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

#define OFFSET_EXPR(node)  (*(EXPR far *) ((char far *) &(node)->left + 2))         /* the operand of operator 42h, after a number */
#define REAL_VALUE(node)   ((void far *) &(node)->left)        /* a real constant: ten bytes, over right as well */

#include "EXPROP.H"
#include "KIND.H"
#endif
