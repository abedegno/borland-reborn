/* CGOPER.H: the declarations and record layouts of codegen/CGOPER.C. */
#ifndef CGOPER_H
#define CGOPER_H
#include "DATA.H"
#include "VERSION.H"

typedef union EmissionPair {
    unsigned long value;
    struct { unsigned int low, high; } words;
} EmissionPair;
extern unsigned int EXPR_POOL_SEG;
extern unsigned char OPTION_TARGET_CPU, HUGE_PTR_AHSHIFT_MODE;
extern unsigned int (far pascal *SYMBOL_INDEX_HOOK)(unsigned int);
extern unsigned int (far pascal *DECLARE_NAMED_GLOBAL_HOOK)(char near *,unsigned int);
extern void far cdecl REPORT_FATAL(unsigned int);
STATIC_101 unsigned long near pascal GENERATE_CONVERSION(unsigned int);
extern unsigned long far pascal GENERATE_EXPRESSION(unsigned int,unsigned int);
extern unsigned int far pascal NEW_CODE_NODE(unsigned int,unsigned char,unsigned int,unsigned int);
extern unsigned int far pascal NEW_CONSTANT_NODE(unsigned int,unsigned long);
extern unsigned int far pascal NEW_VARIABLE_NODE(unsigned int,unsigned int,unsigned int,unsigned char);
extern unsigned int far pascal NEW_PLAIN_CODE_NODE(unsigned int,unsigned int,unsigned int);
extern unsigned int far pascal CODE_OP_FOR_NODE(unsigned int);
extern unsigned int far pascal EMIT_FLOAT_CONSTANT(unsigned int);
extern unsigned int far pascal GEN_FPU_BINARY_OP(unsigned int,unsigned int,unsigned int);
extern unsigned int far pascal GEN_FPU_STORE(unsigned int,unsigned int);
extern void far pascal EMIT_OPERATOR_HELPER(unsigned int);
extern void far pascal EMIT_HELPER_CALL(char near *,unsigned int);
extern unsigned int (far pascal *GET_TYPE_FLAGS_ALT_HOOK)(unsigned int);
extern unsigned int far pascal FLOAT_TEMP_NODE(int,unsigned int);
extern unsigned char far pascal SEGMENT_REGISTER_CODE(unsigned int);

#endif
