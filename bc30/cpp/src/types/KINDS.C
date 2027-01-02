/* in the IDE: 76 at 2B26 */
/* segment: 19 at 201C */
/* in BCC: 8 at 376C */
/* KINDS.C: sizes and limits by kind of type, TK_... */
#include "TREES.H"
#include "CPP.H"

/* a kind, the signed kind of the same size, alignment, size (0: it depends on the type) */
struct KindSize KIND_SIZES[] = {
    { TK_UNDEFINED, TK_UNDEFINED, 0, 0 },
    { TK_CHAR, TK_CHAR, 1, 1 },
    { TK_UCHAR, TK_CHAR, 1, 1 },
    { TK_SHORT, TK_SHORT, 2, 2 },
    { TK_USHORT, TK_SHORT, 2, 2 },
    { TK_SHORT, TK_SHORT, 2, 2 },
    { TK_USHORT, TK_SHORT, 2, 2 },
    { TK_LONG, TK_LONG, 2, 4 },
    { TK_ULONG, TK_LONG, 2, 4 },
    { TK_FLOAT, TK_FLOAT, 2, 4 },
    { TK_DOUBLE, TK_DOUBLE, 2, 8 },
    { TK_LDOUBLE, TK_LDOUBLE, 2, 10 },
    { TK_VOID, TK_VOID, 1, 0 },
    { TK_NEAR_PTR, TK_SHORT, 2, 2 },
    { TK_SEG_PTR, TK_SHORT, 2, 2 },
    { TK_FAR_PTR, TK_LONG, 2, 4 },
    { TK_HUGE_PTR, TK_LONG, 2, 4 },
    { TK_ARRAY, TK_ARRAY, 1, 0 },
    { TK_FUNCTION, TK_FUNCTION, 1, 0 },
    { TK_STRUCT, TK_STRUCT, 2, 0 },
    { TK_ENUM, TK_SHORT, 2, 2 }
};

/* the whole numbers from TK_CHAR to TK_ULONG */
struct KindLimits KIND_LIMITS[] = {
    { -128, 127 },
    { 0, 255 },
    { -32768L, 32767 },
    { 0, 65535L },
    { -32768L, 32767 },
    { 0, 65535L },
    { -2147483647L, 2147483647L },
    { 0, 0xFFFFFFFFL }
};
