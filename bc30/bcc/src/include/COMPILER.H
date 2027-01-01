/* COMPILER.H: what only the compiler has, for the files that it shares with CPP.EXE */
#ifndef COMPILER_H
#define COMPILER_H

/* TOKSTRM.C: tokens that are kept to be read again */
#ifndef LEXER_C
extern int STRING_STREAM, PEEK_STREAM;
#endif
#ifndef TOKSTRM_C
extern unsigned READING_STREAM;              /* more than 0: tokens come from one of them */
extern int RECORDING_STREAM;            /* more than 0: tokens go into one of them */
extern int NEXT_ONE_IS_KEPT;
extern unsigned STRING_LEFT;
#endif
void far pascal INIT_TOKEN_STREAMS(void);
int far pascal NEW_TOKEN_STREAM(int kept);
int far pascal READ_STREAM_CHAR(void);
int far pascal READ_KEPT_CHAR(void);
void far pascal READ_KEPT_TOKEN(void);
void far pascal RECORD_TOKEN(void);
unsigned long far pascal START_RECORDING(int number);
void far pascal STOP_RECORDING(void);
void far pascal REPLAY_TOKENS(int number, unsigned long place);
void far pascal READ_TOKENS_AGAIN(void);

/* where the present declaration begins, for the debugger */
extern int DECLARATION_LINE, DECLARATION_FILE;
extern unsigned long DECLARATION_POSITION;

char far *far pascal NAME_OF_FILE(int file);

/* a template that is being expanded */
struct Expansion {
    char w0[4];
    TYPE type;                          /* 4h */
    void far *d8;
    char wC[10];
    struct Expansion far *outer;        /* 16h */
};
extern struct Expansion far *CURRENT_EXPANSION;

/* the numbers of the source files for the debugger */
int far pascal REUSE_FILE_NUMBER(int file);
void far pascal COPY_FILE_NUMBER(int file);

/* names and their meanings */
NAME far pascal FIND_NAME(void);        /* SI is the address of its text */
struct Scope;
typedef struct Scope far *SCOPE;
extern SCOPE GLOBAL_SCOPE;
SYMBOL far pascal FIND_SYMBOL(NAME name, byte space);
SYMBOL far pascal FIND_IN_SCOPE(NAME name, byte space, SCOPE scope);

/* TYPESPEL.C: names as the program would write them, for messages; they stand where the next text is read */
char near *far pascal SPELL_SYMBOL(SYMBOL symbol);
char near *far pascal SPELL_STRUCT(TYPE type);

/* TYPES.C */
int far pascal DEFINE_ARRAY_SEGMENTS(TYPE type);
int far pascal TYPE_ALIGNMENT(TYPE type);
int far pascal RETURNED_IN_MEMORY(TYPE type);

#include "FUNCSTAT.H"

/* more than 0 while the compiler reads a body inside something else; an error ends only this (templates, probably) */
extern int NESTED_BODIES;
extern byte NESTED_BODY_FAILED;
extern EXPR (far pascal *SIMPLIFY_HOOK)(EXPR value);
EXPR far pascal SIMPLIFY_NOTHING(EXPR value);   /* this one from the first error on */

/* making expressions */
void far pascal CHOOSE_SIMPLIFY(void);
void far pascal INIT_CPP_EXPR(void);
int far pascal CHECK_ACCESS(SYMBOL member, TYPE used_in);               /* whether private: and protected: allow it */
EXPR far pascal COPY_EXPR(EXPR value);
EXPR far pascal MAKE_MEMBER_NAME(NAME name, SYMBOL member, EXPR object);  /* a member whose object is not known yet */

EXPR far pascal MAKE_MEMBER_PTR_CONSTANT(TYPE type, SYMBOL function, int offset, int base, int w14, int w16);
void far pascal NEED_FUNCTION(SYMBOL function);                         /* code is made for an inline function that is used as any other */
void far pascal CHECK_PURE_CALL(EXPR call);

/* functions that the compiler makes code for, by the number in Symbol.value */
struct Intrinsic { char near *name; int w2, w4, w6, w8; };
extern struct Intrinsic INTRINSICS[];
void far pascal SWITCH_INTRINSIC(SYMBOL symbol, int on);

/* what a #pragma says about the next function */
extern byte SAVEREGS_PENDING, ARGSUSED_PENDING;
void far pascal ADD_STARTUP_FUNCTION(SYMBOL function, int priority);
void far pascal ADD_EXIT_FUNCTION(SYMBOL function, int priority);

/* segments */
extern int CODE_SEGMENT, DEFAULT_CODE_SEGMENT;
extern char far *CODE_CLASS_NAME;
int far pascal DEFINE_SEGMENT(int kind, char far *name, char far *group, char far *class_name);
char far *far pascal COPY_TEXT(char far *text);

/* the start of the output, when there is none yet, and a new start from the beginning of the file */
void far pascal BEGIN_OUTPUT(void);
void far pascal ABANDON_FILE(int result);

/* PCH.C: precompiled headers */
extern char far *HEADER_FILE_NAME;      /* the file with them */
void far pascal NOTE_SOURCE_FILE(void);
void far pascal REPLAY_HEADER(void);
void far pascal SAVE_WARNING_SWITCH(char near *name, int sign);
void far pascal SAVE_OPTION(char near *option);
void far pascal HEADER_NOT_USABLE(void);

/* constants in the output */
extern void (far pascal *EMIT_BYTE)(byte value);
void far pascal KEEP_STRING_BYTE(byte value);
extern int (far pascal *SELECT_SEGMENT)(int segment);

void far pascal RECORD_SOURCE_NAME(void);
#endif
