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
struct Scope {
    int kind;                           /* SCOPE_... */
    SCOPE outer;
    union {                             /* 6h */
        int number;                     /* of a file or class: what its symbols have at 4h */
        SYMBOL symbols;                 /* of a function or block */
    } names;
    char wA[4];
};
extern SCOPE GLOBAL_SCOPE;
extern SYMBOL ALL_SYMBOLS;              /* those of the whole file, by NEXT_IN_FILE */
#define NEXT_IN_FILE(symbol)    (*(SYMBOL far *) (symbol)->w12)
SYMBOL far pascal FIND_SYMBOL(NAME name, byte space);
SYMBOL far pascal FIND_IN_SCOPE(NAME name, byte space, SCOPE scope);
SYMBOL far pascal DECLARE_SYMBOL(NAME name, SCOPE scope, byte space, byte storage, TYPE type, int w8, int w6);  /* 34:0D78 */
extern SCOPE CURRENT_SCOPE;             /* 650A */
SCOPE far pascal ENTER_SCOPE(int kind, SCOPE outer);    /* 34:1930 */
void far pascal LEAVE_SCOPE(void);      /* 34:19E5 */
#define SCOPE_FUNCTION  2
#define SCOPE_PROTOTYPE 3
#define SCOPE_TEMPLATE  4               /* probably */
extern SCOPE FUNCTION_SCOPE;            /* 6506 */
int far pascal NEW_SCOPE_NUMBER(void);  /* 34:19D9 */
SYMBOL far pascal LOOKUP_NAME(NAME name, byte space);   /* 34:08E9: also in the class whose members are read */
SYMBOL far pascal FIND_NESTED_TYPE(NAME name, int warn);        /* 35:008E: the only class that has such a type in it */
SYMBOL far pascal FIND_CLASS_MEMBER(NAME name, TYPE type);      /* 34:0A3E */
SYMBOL far pascal DECLARE_MEMBER(NAME name, byte space, byte storage, TYPE type, int flags);   /* 39:2D5F: of the class being defined */
void far pascal DECLARE_NAMED_GLOBAL(char near *name, int is_pascal);   /* 34:1C86 */
SYMBOL far pascal ADD_STRUCT_MEMBER(NAME name, SYMBOL _ss *first, SYMBOL _ss *last, TYPE type, unsigned offset, int bit, int width,
                                    int qualifiers, int scope);         /* 34:1B49 */
extern SCOPE LOOKUP_SCOPE;              /* 6512: of LOOKUP_CLASS */
extern TYPE LOOKUP_CLASS;               /* 6516: names are also looked up in this class, while its members are read */
/* STRUCT_OPTIONS: the options of -V that were on */
#define STO_DEEP_VIRTUAL_BASES   0x01
#define STO_THIS_SIZED_BASES     0x02
#define STO_ARGUMENTS_BY_ADDRESS 0x04
#define STO_PASCAL_THIS_FIRST    0x08
#define STO_NO_HIDDEN_MEMBERS    0x10
#define STO_VTABLE_POINTER_LAST  0x20
#define CLASS_SCOPE(type)       (*(SCOPE far *) ((char far *) (type) + 0x1C))

/* classes */
extern TYPE CLASS_BEING_DEFINED;        /* 7CD0 */
extern NAME CLASS_BEING_DEFINED_NAME;   /* 7CE0 */
extern int READING_MEMBERS;             /* 7CCE: of a class */
TYPE far pascal PARSE_CLASS_BODY(TYPE type, int has_modifier, int w6);  /* 39:1E76 */
void far pascal DECLARE_ANONYMOUS_UNION(TYPE type, int at_file);        /* 22:0000 */
void far pascal PARSE_TEMPLATE_DECLARATION(void);                       /* 3:2B2C */
SYMBOL far pascal DECLARE_CPP_FUNCTION(SCOPE scope, byte storage, TYPE type, int w12, int flags, int _ss *w6);  /* 39:448A */
void far pascal DEFINE_CPP_FUNCTION(byte storage, TYPE type, int flags, int distance, int w6);  /* 22:0491 */
extern int TEMPLATE_MAY_MATCH;          /* 7CC6: DECLARE_CPP_FUNCTION found a template of this name (probably) */
void far pascal sub_3_4501(SYMBOL function);
extern int IN_MEMBER_FUNCTION_COPY;     /* 7C82: an inline function is being read (probably) */
/* a variable with a destructor, in a list */
void far *far pascal ADD_DESTRUCTION(SYMBOL variable, TYPE type, long offset, void far *list);  /* 17:0387 */
extern void far *GLOBAL_DESTRUCTIONS;   /* 60EA */
extern byte CLASS_IN_ITS_FUNCTIONS;     /* 7D22: it is a parameter or a result in its own definition */
int far pascal HAS_SEVERAL_BASES(TYPE type);            /* 43:0A78 */
void far pascal ADD_FIRST_PARAMETER(TYPE function, NAME name, TYPE type);      /* 39:373F */
SYMBOL far pascal EXPAND_TEMPLATE(SYMBOL symbol, int w8, int w6);      /* 3:2E2E */

/* names in C++; the first three begin with the token TOKEN */
void far pascal READ_QUALIFIED_NAME(int global);        /* 39:052B: a::b becomes one token */
int far pascal PARSE_OPERATOR_NAME(void);               /* 39:0000; 0 after a mistake, as the next one */
int far pascal PARSE_DESTRUCTOR_NAME(SYMBOL object);    /* 39:012C */
int far pascal IS_PARAMETER_LIST(void);                 /* 45:03CE: whether ( begins one, and not the values of a variable */
void far pascal PARSE_DEFAULT_ARGUMENT(struct Param far *param);       /* 29:58B6 */
#define CONSTRUCTOR_NAME KEYWORDS[TOK_LBRACE]           /* a sign cannot be a name, so these are free */
#define DESTRUCTOR_NAME KEYWORDS[TOK_RBRACE]
extern NAME BLANK_NAME;
#define PARAM_RECORD_SIZE FIRST_DEBUG_ID                /* 605A: how long a record of a parameter is, in C and in C++ */
extern int FIRST_DEBUG_ID;

/* TYPESPEL.C: names as the program would write them, for messages; they stand where the next text is read */
char near *far pascal SPELL_SYMBOL(SYMBOL symbol);
char near *far pascal SPELL_STRUCT(TYPE type);
char near *far pascal SPELL_TYPE(TYPE type, int w6);    /* 46:0A4D */
char near *far pascal SPELL_MEMBER(NAME name, TYPE type);       /* 46:0A02 */
char far *far pascal LINKER_NAME(SYMBOL symbol);        /* 46:1ADA */
void far cdecl REPORT_SYMBOL_AND_SKIP(int message, SYMBOL symbol);     /* 32:0B15 */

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
extern int DATA_SEGMENT, BSS_SEGMENT;
int far pascal DEFINE_FAR_SEGMENT(unsigned size);
#ifndef SEGNAMES_C     /* defined in SEGNAMES.C */
extern char far *CODE_CLASS_NAME;
#endif
int far pascal DEFINE_SEGMENT(int kind, char far *name, char far *group, char far *class_name);
char far *far pascal COPY_TEXT(char far *text);
unsigned far pascal SEGMENT_SIZE(int segment);          /* what it holds so far (62:16C9) */

int far pascal DEFINE_COMMON_SEGMENT(int number, int segment, int w10, char far *name);        /* 62:0FF2 */
char far *far pascal KEEP_TEXT(char far *text);         /* 32:04BF: a copy on the heap */
extern int COMMON_SEGMENTS;             /* 60F0: how many there are */

/* the statements of a function; the numbers are blocks of code */
int far pascal INIT_FUNCTION_STATE(SYMBOL function, TYPE result, struct Param far *params, byte convention, byte flags, int segment,
                                   int file, int line, unsigned long position);        /* 49:0478 */
int far pascal NEW_SCOPE_ENTER_BLOCK(SCOPE scope, int outer);                          /* 49:0516 */
int far pascal NEW_SCOPE_EXIT_BLOCK(int enter_block);                                  /* 49:0749 */
void far pascal APPEND_BLOCK_CHAIN(int chain, int block, int weight);                  /* 49:0994 */
void far pascal FINISH_FUNCTION_BLOCKS(int chain, int file, int line);                 /* 49:067C */
int far pascal PARSE_BLOCK_BODY(int whole_function);    /* 25:0000: whether the end can be reached */
int far pascal FIND_OR_ADD_VARIABLE(SYMBOL symbol, int kind, int flags);               /* 52:074E */

/* initializers; the first token of the value is TOKEN */
void far pascal INITIALIZE_STATIC(SYMBOL symbol, int mode);             /* 23:0AD3 */
void far pascal INITIALIZE_AUTO(SYMBOL symbol);                         /* 23:0DF4 */
void far pascal CONSTRUCT_VARIABLE(SYMBOL symbol, byte storage);        /* 23:13B0 */
void far pascal sub_23_17F0(SYMBOL symbol);             /* a global object whose constructor does not have to be called (probably) */

/* where things are defined: kept with the symbols when this is on */
extern byte KEEP_PLACES;                /* 19F4: an option */
int far pascal SOURCE_FILE_NUMBER(void);                /* 52:1C0B */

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
extern void (far pascal *EMIT_NEAR_ADDRESS)(SYMBOL symbol, int offset, int segment_only);
extern void (far pascal *EMIT_FAR_ADDRESS)(SYMBOL symbol, int offset);
extern int (far pascal *SELECT_SEGMENT)(int segment);
extern void (far pascal *ALIGN_SEGMENT)(int alignment);
extern void (far pascal *PLACE_SYMBOL)(SYMBOL symbol);  /* it begins where the segment ends now */
void far pascal EMIT_INITIALIZER_VALUE(EXPR value, int direct);         /* 53:1B16 */
void far pascal RESERVE_VARIABLE(SYMBOL variable);      /* a variable without a value gets its room (23:11F6) */

void far pascal RECORD_SOURCE_NAME(void);
#endif
