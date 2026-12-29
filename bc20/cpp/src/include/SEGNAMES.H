/* SEGNAMES.H: the declarations and record layouts of driver/SEGNAMES.C. */
/* SEGNAMES.H: the declarations and record layouts of driver/SEGNAMES.C. */
#ifndef SEGNAMES_H
#define SEGNAMES_H
#include <dos.h>
#include "RTL.H"
#include "DATA.H"
struct PseudoRegister { char near *name; unsigned int flags; signed char type; unsigned char reserved[2]; };
struct PoolBank { unsigned int segment,capacity,used,extra; };
struct ModelInfo { char far *name; unsigned char far_data,far_code; };
extern struct PoolBank STRING_POOL_SEG,EXPR_POOL_SEG;
extern struct ModelInfo near MODEL_INFO[6];
extern unsigned char MODEL_FAR_CODE;
extern unsigned char OPTION_OVERLAY_CODE;
extern unsigned char OPTION_CALLING_CONVENTION;
extern unsigned char OPTION_WINDOWS_MODE;
extern unsigned char OPTION_FLAGS;
extern unsigned char COMPILER_MODE;
extern unsigned char OPTION_COMPILE_VIA_ASM;
extern signed char OPTION_MEMORY_MODEL;
extern char far *OPTION_OUTPUT_DIR;
extern char far *OPTION_OBJECT_NAME;
extern unsigned int far pascal MACRO_DEFINE(char far *,char far *,signed char,unsigned int);
extern unsigned int far pascal POOL_ALLOC(unsigned int far *,unsigned int);
void far pascal INIT_SEGMENT_NAMES(char far *);
unsigned int far pascal BCC_INTERN_STRING(char far *);
#endif
