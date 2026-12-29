/* EXPRPACK.H: the declarations and record layouts of expr/EXPRPACK.C. */
#ifndef EXPRPACK_H
#define EXPRPACK_H
#include "RTL.H"
#include "DATA.H"
#include "OVL.H"
struct SourceLocation { unsigned int file,line,column; };
struct PackedExprHeader {
    unsigned char kind,flags;
    unsigned int type;
    struct SourceLocation location;
};
struct PoolBank { unsigned int segment,capacity,used,free_list; };
extern unsigned int EXPR_POOL_SEG;
#endif
