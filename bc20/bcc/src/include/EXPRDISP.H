/* EXPRDISP.H: the declarations and record layouts of expr/EXPRDISP.C. */
#ifndef EXPRDISP_H
#define EXPRDISP_H
#include "DATA.H"
#include "OVL.H"

/* The segment word of the expression pool. */
extern unsigned int EXPR_POOL_SEG;
/* The mode is a byte that is passed as a word. */
extern long (far pascal *TOKEN_CONVERT)(long,int);

extern void cdecl REPORT_FATAL(unsigned int,...);

#endif
