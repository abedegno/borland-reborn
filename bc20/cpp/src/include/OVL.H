/* OVL.H: the functions of the compiler that other files call: one
   prototype each, written as its definition is, with the source that defines it. */
#ifndef OVL_H
#define OVL_H
#ifdef TC101
/* 1.01: the operator checkers have no context parameter (2.0 added it).  These macros take
   it out of the prototypes, the definitions and the calls alike. */
#define CHECK_MULTIPLICATIVE_OP(node,context,type,mask) CHECK_MULTIPLICATIVE_OP(node,type,mask)
#define CHECK_SUBTRACTION(node,context,type) CHECK_SUBTRACTION(node,type)
#define CHECK_INTEGRAL_OP(node,context) CHECK_INTEGRAL_OP(node)
#define CHECK_COMPARISON(node,context) CHECK_COMPARISON(node)
#define CHECK_LOGICAL_OP(node,context) CHECK_LOGICAL_OP(node)
#define CHECK_ADDITION(node,context,type) CHECK_ADDITION(node,type)
#define BUILD_LOGICAL_NOT(node,context) BUILD_LOGICAL_NOT(node)
#define BUILD_UNARY_ARITH(node,context,type) BUILD_UNARY_ARITH(node,type)
#define BUILD_COMPLEMENT(node,context,type) BUILD_COMPLEMENT(node,type)
#endif
unsigned char far pascal TYPES_COMPATIBLE(unsigned int first, unsigned int second,unsigned int mode); /* TYPESIZE.C */
unsigned int far pascal MAKE_POINTER_TYPE(unsigned int type, unsigned int kind,unsigned char reference); /* TYPESIZE.C */
unsigned int far pascal CPP_TYPE_ALIGNMENT(unsigned int type);                          /* TYPESIZE.C */
long far pascal TYPE_SIZE(unsigned int type);                                       /* TYPESIZE.C */
unsigned int far pascal CHECK_MULTIPLICATIVE_OP(unsigned int node,unsigned int mode, unsigned int type,unsigned int hint); /* EXPRCHK.C */
unsigned int far pascal CHECK_SUBTRACTION(unsigned int node,unsigned int mode,unsigned int type); /* EXPRCHK.C */
unsigned int far pascal CHECK_INTEGRAL_OP(unsigned int node,unsigned int mode);     /* EXPRCHK.C */
unsigned int far pascal CHECK_COMPARISON(unsigned int node,unsigned int mode);      /* EXPRCHK.C */
unsigned int far pascal CHECK_LOGICAL_OP(unsigned int node,unsigned int mode);      /* EXPRCHK.C */
unsigned int far pascal CHECK_ADDITION(unsigned int node,unsigned int mode,unsigned int kind); /* EXPRCHK.C */
unsigned int far pascal BCC_SYMBOL_CREATE(char far *text,unsigned int value);       /* NAMEPOOL.C */
unsigned int far pascal ADD_CV_QUALIFIERS(unsigned int type,unsigned char second, unsigned char first); /* DECLSPEC.C */
int far pascal LEX_NEXT_TOKEN(void);                                                /* LEXER.C */
int far pascal NAME_VALIDATE(char far *text);                                       /* LEXER.C */
int far pascal NEXT_POOL_CHARACTER(int reset);                                      /* LEXER.C */
unsigned int far pascal PARSE_ASSIGNMENT_EXPR(unsigned int stop);                   /* OPPREC.C */
void far pascal RESET_EXPR_PARSER(void);                                            /* OPPREC.C */
void far pascal FREE_EXPR_NODE(unsigned int node);                                  /* EXPRPOOL.C */
unsigned int far pascal MAKE_INT_CONSTANT(unsigned int type,long value);            /* EXPRPOOL.C */
unsigned int far pascal REPORT_EXPR_ERROR_PLAIN(unsigned int code,unsigned int node); /* EXPRPOOL.C */
void far pascal FREE_EXPR_TREE(unsigned int node);                                  /* EXPRPOOL.C */
unsigned int far pascal CREATE_TYPE(unsigned int kind);                             /* CPPSCOPE.C */
void far pascal SET_TYPE_DEBUG_ID(unsigned int type,unsigned int value);            /* CPPSCOPE.C */
unsigned int far pascal POOL_ALLOC(unsigned int far *pool,unsigned int size);       /* POOLS.C */
int far pascal COMPILE_ONE_FILE(char far *name);                                    /* OPTIONS.C */
int far pascal APPLY_OPTION(char far *argument,unsigned int pass);                  /* OPTIONS.C */
void far pascal SAVE_WARNINGS_AS_DEFAULT(void);                                     /* OPTIONS.C */
void far pascal RESET_WARNINGS_TO_DEFAULT(void);                                    /* OPTIONS.C */
unsigned int far pascal SIMPLIFY_EXPRESSION(unsigned int expr,unsigned char mode);  /* SIMPLIFY.C */
int far pascal CPP_EVAL_PP_CONDITION(void);                                       /* CPPIFEXP.C */
char far * far pascal MEMBER_NAME_TEXT(unsigned int member);                        /* DIAG.C */
char far * far pascal NAME_TEXT_COPY(unsigned int name);                            /* DIAG.C */
void far pascal SKIP_TO_SYNC_TOKEN(unsigned int token);                             /* DIAG.C */
void far pascal SKIP_BRACE_GROUP(void);                                             /* DIAG.C */
void far pascal REPORT_DIAGNOSTIC_LINE(int code,long first,long second);            /* DIAG.C */
void far pascal REPORT_NAME_DIAGNOSTIC(int code,unsigned int name);                 /* DIAG.C */
void far pascal REPORT_CURRENT_TOKEN(int code);                                     /* DIAG.C */
void far pascal REPORT_DIAGNOSTIC(int code,long first,long second);                 /* DIAG.C */
char far * far pascal SYMBOL_NAME_TEXT(unsigned int symbol);                        /* DIAG.C */
void far pascal REPORT_DIAGNOSTIC_AT(int code,long first,long second, unsigned int line,unsigned int column); /* DIAG.C */
void far pascal PEEK_TOKEN(void);                                                   /* TOKADV.C */
void far pascal ADVANCE_TOKEN(void);                                                /* TOKADV.C */
int far pascal NEXT_LITERAL_CHAR(unsigned int mode);                                /* TOKADV.C */
int far pascal BCC_SYMBOL_CURRENT_TEST(void);                                       /* MACROS.C */
unsigned int far pascal MACRO_DEFINE(char far *name,char far *replacement, signed char flag,unsigned int list); /* MACROS.C */
int far pascal MACRO_DEFINED(char far *text);                                       /* MACROS.C */
unsigned int far pascal MACRO_LOOKUP(unsigned int offset);                          /* MACROS.C */
void far pascal MACRO_REMOVE(char far *text);                                       /* MACROS.C */
void far pascal EXPAND_RESPONSE_FILES(int far *count,char far * far * far *arguments); /* DRVLINK.C */
void far pascal FATAL_EXIT(int error);                                              /* DRVLINK.C */
void far pascal PROCESS_FILE_ARGUMENT(char far *path);                              /* DRVLINK.C */
void far pascal CHECK_CTRL_BREAK(void);                                                /* DRVLINK.C */
char far * far pascal ADD_DEFAULT_EXTENSION(char far *first,char far *second);      /* DRVLINK.C */
char far * far pascal READ_CONFIG_AND_ARGS(int argc,char far * far *argv);          /* CONFIG.C */
unsigned int far pascal BUILD_LOGICAL_NOT(unsigned int expression,unsigned int context); /* UNARYOP.C */
unsigned int far pascal BUILD_UNARY_ARITH(unsigned int expression,unsigned int context, unsigned int hint); /* UNARYOP.C */
unsigned int far pascal BUILD_COMPLEMENT(unsigned int expression,unsigned int context, unsigned int hint); /* UNARYOP.C */
unsigned int far pascal ANALYZE_EXPRESSION(unsigned int expression,unsigned int type,unsigned int context); /* EXPRDISP.C */
unsigned int far pascal RESOLVE_SYMBOL_REFERENCE(unsigned int expression,unsigned int type); /* EXPRDISP.C */
unsigned int far pascal ANALYZE_AND_DECAY(unsigned int expression,unsigned int type); /* EXPRDISP.C */
unsigned int far pascal CHECK_CAST(unsigned int expression);                        /* CONVERT.C */
unsigned int far pascal CONVERT_TO_RVALUE(unsigned int node);                       /* CONVERT.C */
unsigned int far pascal CONVERT_EXPR_TO_TYPE(unsigned int target,unsigned int expression,unsigned int mode); /* CONVERT.C */
#endif
