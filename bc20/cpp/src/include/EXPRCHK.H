/* EXPRCHK.H: the declarations and record layouts of expr/EXPRCHK.C. */
#ifndef EXPRCHK_H
#define EXPRCHK_H
#include "DATA.H"

extern unsigned int EXPR_POOL_SEG;
extern unsigned int far pascal ANALYZE_EXPRESSION(unsigned int,unsigned int,unsigned int);
extern unsigned int far pascal REPORT_EXPR_ERROR_PLAIN(unsigned int,unsigned int);
extern unsigned int far pascal CONVERT_TO_RVALUE(unsigned int);

#endif
