/* CALLCHK.H: the declarations and record layouts of expr/CALLCHK.C. */
#ifndef CALLCHK_H
#define CALLCHK_H
#include "DATA.H"

extern unsigned int EXPR_POOL_SEG;
extern unsigned int far pascal ANALYZE_EXPRESSION(unsigned int,unsigned int,unsigned int);
extern unsigned int far pascal REPORT_EXPR_ERROR_PLAIN(unsigned int,unsigned int);
extern unsigned int far pascal REPORT_EXPR_ERROR(unsigned int,long,long,unsigned int);
extern long far pascal FORMAT_TYPE(unsigned int);
extern unsigned int far pascal CONVERT_TO_RVALUE(unsigned int);
extern unsigned int far pascal NODE_ENUM_TO_INT(unsigned int);
extern unsigned int far pascal CONVERT_EXPR_TO_TYPE(unsigned int,unsigned int,unsigned int);

extern char far * far pascal FORMAT_SYMBOL(unsigned int);
extern void far pascal REPORT_DIAGNOSTIC_AT(unsigned int,char far *,long,unsigned int,unsigned int);
extern unsigned int far pascal STRIP_CV_QUALIFIERS(unsigned int);
extern void far pascal LOWER_VIRTUAL_CALL(unsigned int,unsigned int far *);
extern void far pascal QUEUE_DEFERRED_SYMBOL(unsigned int);
extern unsigned int far pascal MAKE_DEREFERENCE(unsigned int);

extern unsigned int EXPR_POOL_SEG; extern unsigned int SCOPE_POOL_SEG;
extern long far pascal TYPE_SIZE(unsigned int);
extern unsigned char far pascal TYPES_COMPATIBLE(unsigned int,unsigned int,unsigned int);
extern unsigned int far pascal MAKE_POINTER_TYPE(unsigned int,unsigned int,unsigned char);
extern unsigned int far pascal CREATE_LOCAL_TEMP(unsigned int);
extern unsigned int far pascal MAKE_SYMBOL_NODE(unsigned int);
extern unsigned int far pascal REGISTER_TEMP_DESTRUCTOR(unsigned int,unsigned int,unsigned int);
extern unsigned int far pascal COPY_EXPR_TREE(unsigned int);
extern unsigned int far pascal MAKE_ADDRESS_OF(unsigned int);
extern unsigned int far pascal MAKE_CAST_NODE(unsigned int,unsigned int);
extern unsigned int far pascal MAKE_LIST_NODE(unsigned int,unsigned int);
extern unsigned int far pascal JOIN_COMMA_EXPR(unsigned int,unsigned int);
extern unsigned int far pascal MAKE_UNARY_NODE(unsigned int,unsigned int);

extern char far * far pascal NAME_TEXT_COPY(unsigned int);
extern char far * far pascal SYMBOL_NAME_TEXT(unsigned int);
extern void far pascal REPORT_DIAGNOSTIC(unsigned int,char far *,long);
extern void far pascal REPORT_CURRENT_TOKEN(unsigned int);
extern unsigned int far pascal NULL_CONSTANT_TO_POINTER(unsigned int,unsigned int);
extern unsigned char far pascal IS_ASSIGNABLE_TYPE(unsigned int,unsigned int,unsigned char);
extern unsigned int far pascal DEFAULT_ARGUMENT(unsigned int);
extern unsigned int far pascal CONVERT_ARGUMENT(unsigned int,unsigned int,unsigned int,int);
extern unsigned int far pascal PREPARE_CALL(unsigned int,unsigned int far *);
extern unsigned int far pascal EXPAND_INLINE_CALL(unsigned int);
void far pascal REPORT_ARGUMENT_MISMATCH(unsigned int,unsigned int,unsigned int,int,unsigned int);
unsigned int far pascal CHECK_CALL_ARGUMENTS(unsigned int,unsigned int);
unsigned int far pascal ANALYZE_CALL(unsigned int,unsigned int);

#endif
