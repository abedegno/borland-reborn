/* CONVERT.H: the declarations and record layouts of expr/CONVERT.C. */
#ifndef CONVERT_H
#define CONVERT_H
#include "DATA.H"

extern unsigned int EXPR_POOL_SEG;
struct NodePayload { unsigned char bytes[6]; };
extern unsigned int far pascal MAKE_UNARY_NODE(unsigned int,unsigned int);
extern unsigned int far pascal MAKE_POINTER_TYPE(unsigned int,unsigned int,unsigned char);

extern unsigned char far pascal TYPES_COMPATIBLE(unsigned int,unsigned int,unsigned int);
extern long far pascal TYPE_SIZE(unsigned int);
extern void far pascal REPORT_CURRENT_TOKEN(unsigned int);
extern unsigned int far pascal CHECK_NULL_CONSTANT(unsigned int,unsigned char far *);
extern unsigned char far pascal IS_ASSIGNABLE_TYPE(unsigned int,unsigned int,unsigned char);
extern unsigned int far pascal APPLY_CONVERSION_FUNCTION(unsigned int,unsigned int,unsigned int);
extern unsigned int far pascal MAKE_CAST_NODE(unsigned int,unsigned int);
extern unsigned int far pascal ANALYZE_EXPRESSION(unsigned int,unsigned int,unsigned int);

struct Range { long minimum,maximum; };
extern struct Range TYPE_RANGE_TABLE[];
struct TokenRecord { unsigned char bytes[19]; };
extern struct TokenRecord CURRENT_TOKEN_RECORD;
extern char far * far pascal NAME_TEXT_COPY(unsigned int);
extern unsigned int far pascal REPORT_EXPR_ERROR_PLAIN(unsigned int,unsigned int);
extern unsigned int far pascal REPORT_EXPR_ERROR(unsigned int,long,long,unsigned int);
extern void far pascal FREE_EXPR_NODE(unsigned int);
extern void far pascal FREE_EXPR_TREE(unsigned int);
extern unsigned int far pascal DEREF_REFERENCE_EXPR(unsigned int);
extern long far pascal FORMAT_TYPE(unsigned int);
extern unsigned char far pascal IS_LVALUE(unsigned int);
extern unsigned int far pascal NULL_CONSTANT_TO_POINTER(unsigned int,unsigned int);
extern unsigned char far pascal IS_BASE_CLASS(unsigned int,unsigned int,unsigned char);
extern void far pascal BCC_INPUT_STRING_PTR(unsigned int,unsigned int);
extern void far pascal ADVANCE_TOKEN(void);
extern unsigned int far pascal PARSE_ASSIGNMENT_EXPR(unsigned int);
extern unsigned int far pascal POP_INPUT_CONTEXT(unsigned int);
extern unsigned int far pascal MAKE_BINARY_NODE(unsigned int,unsigned int,unsigned int);
unsigned int far pascal APPLY_BASED_POINTER(unsigned int);

#endif
