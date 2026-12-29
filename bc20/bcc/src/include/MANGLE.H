/* MANGLE.H: the declarations and record layouts of cpp/MANGLE.C. */
#ifndef MANGLE_H
#define MANGLE_H
#include "RTL.H"
#include "DATA.H"
#include "OVL.H"
/* A name that is being built; at most 511 characters are kept. */
struct NameBuffer { unsigned int length; char text[514]; };
union NameTextRef {
    char far *raw;
    struct { unsigned int offset; unsigned int near *segment; } parts;
};
/* Types that the argument list already named, for the "t" back-references. */
union ArgumentHistory {
    struct { unsigned int seen[36]; int search; } fields;
    unsigned int slots[37];
};
extern unsigned int NAME_POOL_SEG;
extern struct NameBuffer MANGLED_NAME_BUFFER; /* DS64AC, text begins64AE */
extern char far * near MANGLE_TYPE_CODES[]; /* DS0DCE */
extern char far *MANGLE_BACKREF_CODES; /* DS0E26 */
static void near pascal MANGLE_ARGUMENTS(unsigned int,unsigned char,unsigned char,
    struct NameBuffer far *);
void far pascal APPEND_DECIMAL(unsigned long,struct NameBuffer far *);
void far pascal MANGLE_PLAIN_NAME(unsigned int,unsigned int,struct NameBuffer far *);
void far pascal MANGLE_FUNCTION_PREFIX(unsigned int,unsigned int,struct NameBuffer far *);

#endif
