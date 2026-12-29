/* UNARYOP.H: the declarations and record layouts of expr/UNARYOP.C. */
#ifndef UNARYOP_H
#define UNARYOP_H
#include "DATA.H"
#include "OVL.H"

extern unsigned int EXPR_POOL_SEG;
extern unsigned int far pascal ANALYZE_EXPRESSION(unsigned int,unsigned int,unsigned int);
extern unsigned int far pascal REPORT_EXPR_ERROR_PLAIN(unsigned int,unsigned int);
extern unsigned int far pascal CONVERT_TO_RVALUE(unsigned int);
extern unsigned int far pascal NODE_ENUM_TO_INT(unsigned int);

extern long far pascal TYPE_SIZE(unsigned int);

extern unsigned int far pascal CONVERT_EXPR_TO_TYPE(unsigned int,unsigned int,unsigned int);
extern unsigned int far pascal MAKE_CAST_NODE(unsigned int,unsigned int);
unsigned int far pascal BUILD_UNARY_ARITH(unsigned int,unsigned int,unsigned int);
unsigned int far pascal BUILD_COMPLEMENT(unsigned int,unsigned int,unsigned int);
unsigned int far pascal BUILD_LOGICAL_NOT(unsigned int,unsigned int);

#endif
