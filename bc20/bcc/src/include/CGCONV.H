/* CGCONV.H: the declarations and record layouts of codegen/CGCONV.C. */
#ifndef CGCONV_H
#define CGCONV_H
#include "DATA.H"

typedef union EmissionPair {
    unsigned long value;
    struct { unsigned int low,high; } words;
} EmissionPair;
extern unsigned int EXPR_POOL_SEG;
extern unsigned int (far pascal *GET_TYPE_FLAGS_ALT_HOOK)(unsigned int);
extern void far cdecl REPORT_FATAL(unsigned int);
extern unsigned long far pascal GENERATE_EXPRESSION(unsigned int,unsigned int);
extern unsigned int far pascal NEW_CONSTANT_NODE(unsigned int,unsigned long);
extern unsigned int far pascal NEW_CODE_NODE(unsigned int,unsigned char,unsigned int,unsigned int);
extern unsigned int far pascal FLOAT_TEMP_NODE(int,unsigned int);
extern unsigned char far pascal SEGMENT_REGISTER_CODE(unsigned int);
extern void far pascal EMIT_HELPER_CALL(char near *,unsigned int);

#endif
