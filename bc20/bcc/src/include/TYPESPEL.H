/* TYPESPEL.H: the declarations and record layouts of diag/TYPESPEL.C. */
#ifndef TYPESPEL_H
#define TYPESPEL_H
#include "DATA.H"
#include "OVL.H"
/* A text that is being built; at most 511 characters are kept. */
struct NameBuffer { unsigned int count; char text[511]; };
struct NameRecord { unsigned int next,offset; unsigned int near *segment; };
union NameTextRef {
    char far *raw;
    struct { unsigned int offset; unsigned int near *segment; } parts;
};
extern struct NameBuffer DIAG_NAME_BUFFER;
extern unsigned int NAME_POOL_SEG;
extern unsigned int EXPR_POOL_SEG;
extern char near * near TYPE_KIND_NAMES[];
extern char far * near POINTER_QUALIFIER_TEXTS[];
extern void far pascal APPEND_DECIMAL(unsigned long,struct NameBuffer far *);
static void near pascal APPEND_CHAR(unsigned char,struct NameBuffer far *);
static void near pascal APPEND_TEXT(char far *,struct NameBuffer far *);
static void near pascal APPEND_SYMBOL_NAME(unsigned int,struct NameBuffer far *);
static void near pascal APPEND_PARAM_LIST(unsigned int,unsigned char,struct NameBuffer far *);
static void near pascal APPEND_TYPE_SPELLING(unsigned int,struct NameBuffer far *);
static void near pascal APPEND_FUNCTION_NAME(unsigned int,unsigned int,unsigned char far *,struct NameBuffer far *);
#endif
