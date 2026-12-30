/* STMTCPP.H: the declarations and record layouts of parser/STMTCPP.C. */
#ifndef STMTCPP_H
#define STMTCPP_H
#include "VERSION.H"
#include "DATA.H"

extern unsigned int SCOPE_POOL_SEG;
extern unsigned int far pascal UNPACK_EXPR_TREE(unsigned int);
extern unsigned int far pascal JOIN_COMMA_EXPR(unsigned int,unsigned int);
extern void far pascal FREE_TEMP_ENTRY(unsigned int);
extern void far pascal APPEND_ANALYZED_EXPRESSION(unsigned int);

#endif
