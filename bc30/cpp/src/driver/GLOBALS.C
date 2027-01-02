/* in the IDE: 76 at C1B2 */
/* segment: 19 at 2548 */
/* in BCC: 8 at 67AC */
/* GLOBALS.C: variables of the whole program. The compiler puts the last one first; unused_... are those of parts that only BCC has. */
#define GLOBALS_C
#include "TREES.H"
#include "CPP.H"
#include "DIAG.H"
#include "INPUT.H"
#include "OPTIONS.H"
#include "TOKEN.H"
#ifdef IDE

/* ---- the compiler in the IDE: also names for the assembler, and other owners of memory */
byte WARNING_ENABLED[NUMBER_OF_WARNINGS];
int COMPILE_JMPBUF[10];
byte CPLUSPLUS;
NAME KEYWORDS[TOK_NONE];
EXPR (far pascal *COMPLETE_HOOK)(EXPR value);
EXPR (far pascal *SIMPLIFY_HOOK)(EXPR value);
SYMBOL STRING_SYMBOL;
byte SAVEREGS_PENDING, ARGSUSED_PENDING;
byte NAME_IS_PASTED, NAME_WAS_KEPT, KEEP_NEXT_NAME;
int CURRENT_FILE;
int CURRENT_LINE;
byte MODEL_FAR_DATA, MODEL_FAR_CODE;
byte IN_ASM;
byte IN_DIRECTIVE;
char NAME_BUFFER[34];
char NUMBER_TEXT[4096];
long IDE_MEMORY_LIMIT;
int FILE_JOB;
int SESSION_JOB;
byte NEVER_READ;
char far *TASM_SOURCE_NAME;
char far *TASM_OBJECT_NAME;
char far *TASM_ARGUMENTS;
byte SAVED_OPTIONS[OPTION_BLOCK_SIZE];
#else
#ifndef BCC

static char unused_1;
#endif
byte SAVED_OPTIONS[OPTION_BLOCK_SIZE];  /* the options as they were before the file */
int FILE_JOB2;
byte WARNING_ENABLED[NUMBER_OF_WARNINGS];
struct Directory far *INCLUDE_DIRECTORIES;
struct Definition far *DEFINITIONS, far *LAST_DEFINITION;
int COMPILE_JMPBUF[10];
struct Directory far *LIBRARY_DIRECTORIES;
NAME KEYWORDS[TOK_NONE];
byte CPLUSPLUS;
#ifdef BCC
byte NEVER_READ;                        /* only cleared */
EXPR (far pascal *COMPLETE_HOOK)(EXPR value);
EXPR (far pascal *SIMPLIFY_HOOK)(EXPR value);
#else
static char unused_1_2;
#endif
int FILE_JOB;
static char unused_1_3;
SYMBOL STRING_SYMBOL;                   /* the strings of the program */
#ifdef BCC
byte SAVEREGS_PENDING, ARGSUSED_PENDING;
#else
static char unused_2[2];
#endif
byte NAME_IS_PASTED, NAME_WAS_KEPT, KEEP_NEXT_NAME;     /* for SCANNER.ASM */
int CURRENT_FILE;
int CURRENT_LINE;
byte MODEL_FAR_DATA, MODEL_FAR_CODE;
byte IN_ASM;                            /* set by the compiler only: an assembler statement is being read, where the end of the line is also a token */
byte IN_DIRECTIVE;
char NAME_BUFFER[34];
char NUMBER_TEXT[4096];
#endif
