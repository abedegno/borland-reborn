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

EXPR far pascal NARROW_INTEGER(EXPR value);     /* without the casts that only make it longer */
int far pascal HAS_SIDE_EFFECTS(EXPR value);
EXPR far pascal EXPAND_COMPOUND_ASSIGN(EXPR node);      /* x op= y as x = x op y */
EXPR far pascal EXPAND_POSTINC(EXPR node);
EXPR far pascal DROP_UNUSED_VALUE(EXPR value);  /* leaves only what does something, at the top of an expression */
void far pascal COUNT_VARIABLE_USE(int variable);       /* in the table of the code generator */
SYMBOL far pascal NEW_TEMPORARY(TYPE type);     /* a variable without a name */
extern byte POST_TO_ASSIGN_VALUES[];    /* += for ++, -= for -- */
#define POST_TO_ASSIGN_OP       (POST_TO_ASSIGN_VALUES - EOP_POSTINC)
EXPR far pascal MAKE_MEMBER_PTR_CONSTANT(TYPE type, SYMBOL function, int offset, int base, int w14, int w16);

/* ASSIGN.C, and what it needs for C++ */
struct CallState {                      /* the call whose arguments are checked */
    int argument;                       /* its number, for messages */
    NAME parameter;
    SYMBOL function;                    /* 0 for a call through a pointer */
    struct Param far *parameters;       /* those that are left */
    int ellipsis;
};
#ifndef ASSIGN_C
extern struct CallState CALL;
extern int NESTED_CALLS;
#endif
#define PARAM_FLAGS(param)      (*((byte far *) (param) + 0xE))         /* 80h: the compiler passes it, not the program */
#define PASSED_IN_TEMPORARY(type) (*(unsigned far *) ((char far *) (type) + 0x26) & 4)     /* a class */
#define FUNCTION_KIND(symbol)   (*((byte far *) (symbol) + 0x34))       /* of a member */
#define FK_CONVERSION   2
#define TEMPORARY_OF(node)      (*(SYMBOL far *) (node)->w14)           /* where the value of a call is */
int far pascal CAN_BE_ASSIGNED(EXPR value, TYPE type);
char far *far pascal NAME_OF_CALLED(void);
void far pascal WARN_TEMPORARY(void);
EXPR far pascal PROMOTE_ARGUMENTS(EXPR arguments);
EXPR far pascal CONVERT_ARGUMENTS(EXPR arguments);
EXPR far pascal ADD_RESULT_ARGUMENT(TYPE type, EXPR arguments, SYMBOL place);
EXPR far pascal MAKE_CALL(EXPR function, EXPR arguments);
EXPR far pascal MAKE_POINTER_NEAR(EXPR pointer);
EXPR far pascal REPORT_OVERLOADED_USE(EXPR name);
EXPR far pascal RESOLVE_MEMBER_NAME(EXPR name);     /* as a member of *this, or a static one */
extern int CONVERSION_FAILED;        /* set by FIND_USER_CONVERSION, which has reported it */
SYMBOL far pascal FIND_USER_CONVERSION(TYPE to, int w10, TYPE from, int from_flags, int constructors, int report);
EXPR far pascal MAKE_CONSTRUCTOR_CALL(EXPR address, TYPE type, EXPR arguments, int dereference);
EXPR far pascal CALL_CONVERSION(EXPR value, SYMBOL function);
void far pascal DESTROY_LATER(SYMBOL object, TYPE type);
EXPR far pascal sub_29_282B(int w14, EXPR value, EXPR wC, TYPE type, int qualifiers, int _ss *w6);
SYMBOL far pascal NEW_RESULT_VARIABLE(TYPE type);
void far pascal CHECK_EMIT_ARGUMENTS(int intrinsic, EXPR arguments);

/* base classes */
extern int BASE_IS_VIRTUAL;             /* set by IS_DERIVED_FROM and the two after it */
int far pascal IS_DERIVED_FROM(TYPE derived, TYPE base, int public_only);      /* public_only: and there is only one */
int far pascal IS_ACCESSIBLE_BASE(TYPE derived, TYPE base);
int far pascal IS_ONE_BASE(TYPE derived, TYPE base);
int far pascal HAS_SEVERAL_BASES(TYPE type);            /* or virtual ones */
int far pascal BASE_OFFSET(TYPE derived, TYPE base, int _ss *virtual_offset);   /* -1 after an error */
EXPR far pascal CONVERT_TO_BASE(EXPR value, TYPE w10, TYPE base, int reference, int check_null);
EXPR far pascal CONVERT_TO_DERIVED(EXPR value, TYPE type, int check_null);
EXPR far pascal MAKE_MEMBER_PTR_CONVERSION(EXPR value, int offset, int virtual_offset);
EXPR far pascal ADJUST_MEMBER_PTR(EXPR value, int offset, int virtual_offset, TYPE type);

void far pascal NEED_FUNCTION(SYMBOL function);                         /* code is made for an inline function that is used as any other */
void far pascal CHECK_PURE_CALL(EXPR call);

/* functions that the compiler makes code for, by the number in Symbol.value */
struct Intrinsic {
    char near *name;
    byte result;                        /* 2h: TK_... */
    byte register_kind;                 /* 3h: probably what the result is in the register */
    byte params;                        /* 4h: how many; 255 for __emit__ */
    byte b5;
    byte param_kinds[4];                /* 6h: TK_... */
};
extern struct Intrinsic INTRINSICS[];
void far pascal SWITCH_INTRINSIC(SYMBOL symbol, int on);
void far pascal SWITCH_ALL_INTRINSICS(void);            /* as -Oi says */

/* _AX and the others */
struct PseudoRegister { char near *name; int number; byte kind; byte b5, b6; };
extern struct PseudoRegister PSEUDO_REGISTERS[];
extern SYMBOL BP_SYMBOL, SP_SYMBOL;

/* SYMBOLS.C: a symbol with these values, new or known already */
SYMBOL far pascal DECLARE_SYMBOL(NAME name, SCOPE scope, byte space, byte storage, TYPE type, int segment, unsigned flags);
void far pascal INIT_SYMBOLS(void);

/* what the C and the C++ parser do with an expression; from SIMPLIFY_HOOK on */
struct ExprHooks { EXPR (far pascal *simplify)(EXPR value), (far pascal *class_to_value)(EXPR value); };
extern struct ExprHooks C_HOOKS, CPP_HOOKS;

/* extern "C" { ... }: the languages around the present one */
struct Linkage { struct Linkage far *outer; byte language; };       /* language: the one outside of it */
extern struct Linkage far *LINKAGE_STACK;
extern byte CURRENT_LINKAGE;                    /* 0 none, 1 "C", 2 "C++" */

void far pascal PROCESS_FILE(void);     /* all declarations to the end of the file */
void far pascal LOAD_HEADER(void);      /* PCH.C: takes the precompiled header when there is one that fits */
void far pascal START_BACKEND(char far *file);
int far pascal sub_52_1C0B(void);       /* gives the present file a number for the debugger, probably */
void far pascal sub_49_00AA(void);      /* clears 79 bytes at 8102h */

/* what a #pragma says about the next function */
extern byte SAVEREGS_PENDING, ARGSUSED_PENDING;
void far pascal ADD_STARTUP_FUNCTION(SYMBOL function, int priority);
void far pascal ADD_EXIT_FUNCTION(SYMBOL function, int priority);

/* segments */
extern int CODE_SEGMENT, DEFAULT_CODE_SEGMENT;
extern char far *CODE_CLASS_NAME;
extern int DATA_SEGMENT, BSS_SEGMENT;
extern int BSS_IS_SEPARATE;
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
extern void (far pascal *EMIT_DEPENDENCY)(char far *name);      /* a source file, for MAKE */

void far pascal RECORD_SOURCE_NAME(void);

extern SYMBOL STRING_SYMBOL;            /* the strings of the program */
extern TYPE UNDECLARED_TYPE;            /* of a function that was not declared, void */
extern TYPE IMPLICIT_FUNCTION_TYPE;     /* the same, int */
extern TYPE HELPER_TYPE;                /* of a function of the library that the compiler calls */

/* the other programs: TASM and TLINK */
int far pascal RUN(char far *program, char far *arguments);     /* CPPMAIN.C */
int far pascal WRITE_LINKER_FILE(int argc, char far *far *argv);        /* DRIVER.C: turboc.$ln; 0 when there is nothing to link */
void far pascal RUN_ASSEMBLER(char far *path, int delete_it, int is_source);
char far *far pascal RTL_SEARCHPATH(char far *name);
int far pascal DELETE_FILE(char far *name);
void far pascal ADD_TRAILING_BACKSLASH(char far *path);
void far pascal RTL_STRNCPY(char far *to, char far *from, unsigned count);

/* -T: an option for TASM */
struct TasmOption { struct TasmOption far *next; char text[1]; };
extern struct TasmOption far *TASM_OPTIONS, far *LAST_TASM_OPTION;
extern byte LINK_Y_SWITCHES[], LINK_T_SWITCHES[];       /* /ya to /yz and /Ta to /Tz */
extern char far *MODULE_DEFINITION_FILE;
void far pascal LEND_MEMORY(void);
void far pascal TAKE_MEMORY_BACK(void);

/* the output file */
int far pascal CREATE_OUTPUT(char far *name);
void far pascal CLOSE_OUTPUT(void);
void far pascal DISCARD_OUTPUT(void);
#endif
