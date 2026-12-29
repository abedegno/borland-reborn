/* UNARYOP.H: the declarations and record layouts of expr/UNARYOP.C. */
#ifndef UNARYOP_H
#define UNARYOP_H
#include "DATA.H"

extern unsigned int EXPR_POOL_SEG;
extern unsigned int far pascal ANALYZE_EXPRESSION(unsigned int,unsigned int,unsigned int);
extern unsigned int far pascal REPORT_EXPR_ERROR_PLAIN(unsigned int,unsigned int);
extern unsigned int far pascal CONVERT_TO_RVALUE(unsigned int);
extern unsigned int far pascal NODE_ENUM_TO_INT(unsigned int);
extern unsigned char far pascal TRY_UNARY_OPERATOR_CALL(unsigned int far *,unsigned int,unsigned int);
extern unsigned int far pascal APPLY_CONVERSION_FUNCTION(unsigned int,unsigned int,unsigned int);

extern unsigned int far pascal APPLY_BASED_POINTER(unsigned int);
extern unsigned int far pascal DECAY_TO_POINTER(unsigned int);
extern void far pascal FREE_EXPR_NODE(unsigned int);
extern long far pascal TYPE_SIZE(unsigned int);
extern unsigned int far pascal MAKE_POINTER_TYPE(unsigned int,unsigned int,unsigned char);
extern void far pascal REPORT_CURRENT_TOKEN(unsigned int);
extern unsigned int far pascal DEREF_REFERENCE_EXPR(unsigned int);
extern unsigned int far pascal REWRITE_FOR_REFERENCE_BIND(unsigned int);
extern unsigned char far pascal IS_LVALUE(unsigned int);
extern unsigned char far pascal MEMBER_ACCESSIBLE(unsigned int,unsigned int);
extern unsigned int far pascal COPY_TYPE_RECORD(unsigned int);
extern void far pascal FREE_EXPR_TREE(unsigned int);
extern unsigned int far pascal MAKE_INT_CONSTANT(unsigned int,long);
extern unsigned int far pascal REPORT_EXPR_ERROR(unsigned int,long,long,unsigned int);
extern unsigned int far pascal CHECK_DOT_MEMBER(unsigned int,unsigned char);
extern unsigned int far pascal RESOLVE_SYMBOL_REFERENCE(unsigned int,unsigned int);
extern unsigned int far pascal MAKE_INITIALIZED_TEMP(unsigned int);
extern unsigned int far pascal MAKE_MEMBER_POINTER(unsigned int,unsigned char);
extern long far pascal FORMAT_MEMBER(unsigned int);
unsigned int far pascal BUILD_DEREF(unsigned int,unsigned int,unsigned char);
unsigned int far pascal BUILD_ADDRESS_OF(unsigned int,unsigned int,unsigned int);

extern unsigned char far pascal IS_MODIFIABLE_NODE(unsigned int);
extern unsigned int far pascal CONVERT_EXPR_TO_TYPE(unsigned int,unsigned int,unsigned int);
extern unsigned int far pascal CONVERT_CLASS_TO_SCALAR(unsigned int);
extern unsigned int far pascal MAKE_CAST_NODE(unsigned int,unsigned int);
unsigned int far pascal BUILD_INCDEC(unsigned int,unsigned int);
unsigned int far pascal BUILD_UNARY_ARITH(unsigned int,unsigned int,unsigned int);
unsigned int far pascal BUILD_COMPLEMENT(unsigned int,unsigned int,unsigned int);
unsigned int far pascal BUILD_LOGICAL_NOT(unsigned int,unsigned int);

#endif
