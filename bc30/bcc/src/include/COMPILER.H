/* COMPILER.H: what only the compiler has, for the files that it shares with CPP.EXE */
#ifndef COMPILER_H
#define COMPILER_H

/* TOKSTRM.C: tokens that are kept to be read again */
#ifndef LEXER_C
extern int BODY_STREAM, TEMPLATE_STREAM;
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
#include "DECL.H"
#define DECLARATION_LINE        LAST_DECLARATION.line
#define DECLARATION_FILE        LAST_DECLARATION.file
#define DECLARATION_POSITION    LAST_DECLARATION.position

char far *far pascal NAME_OF_FILE(int file);

/* templates; how they work is at the head of TEMPLATE.C */
/* an argument, as a class or function that is made from a template has it, in the order of the parameters */
struct TemplateArgument {
    struct TemplateArgument far *next;
    int is_value;                       /* 4h: 0: a type */
    union { TYPE type; EXPR value; } what;      /* 6h */
    int qualifiers;                     /* Ah: of a type of a function template: TA_CONST, TA_VOLATILE */
};
struct TemplateParam {
    struct TemplateParam far *next;
    NAME name;                          /* 4h: 0 when it has none */
    int is_value;                       /* 8h: and not a type */
    union {                             /* Ah */
        SYMBOL symbol;                  /* what the name means now: its symbol while the template is read or expanded */
        TYPE type;                      /* while a function is compared with the template: the type it stands for, 0 when not yet known */
    } meaning;
    int qualifiers;                     /* Eh: of meaning.type */
    TYPE type;                          /* 10h: when it is a value */
    EXPR default_value;                 /* 14h */
};
/* a function or static member of a template class that is defined outside of it */
struct TemplateMember {
    struct TemplateMember far *next;
    NAME name;                          /* 4h */
    TYPE type;                          /* 8h */
    unsigned long body;                 /* Ch: where its tokens are kept, from what follows the declarator */
    int distance;                       /* 10h: Modifiers.distance */
    struct TemplateParam far *parameters;       /* 12h: they can have other names here than in the class */
    byte name_kind;                     /* 16h: NAME_... */
    unsigned flags;                     /* 17h: SYMF_..., and the qualifiers of this */
    int qualifiers;                     /* 19h: DECL_QUALIFIERS */
    int no_type_given;                  /* 1Bh */
};
/* a template with arguments: a class or function that is made from it */
struct Expansion {
    struct Expansion far *next;         /* of the same template; only classes have it */
    TYPE type;                          /* 4h: the class, or 0 */
    SYMBOL function;                    /* 8h: the function, or 0 */
    SYMBOL template;                    /* Ch: TEMPLATE_PARAMETERS has what the arguments stand for */
    struct TemplateArgument far *arguments;     /* 10h */
    unsigned flags;                     /* 14h: EXF_... */
    struct Expansion far *outer;        /* 16h: CURRENT_EXPANSION when this one was begun */
    byte mode;                          /* 1Ah: TEMPLATE_MODE: TEMPLATES_... */
    byte only_in_inline;                /* 1Bh: so far only the body of an inline function uses it, and it may never be needed */
    byte is_made;                       /* 1Ch: EXPAND_WAITING_TEMPLATES is done with it */
    byte needs_members;                 /* 1Dh: a constructor or destructor is made, so that the functions of the class are needed */
};
/* something that is made from a template, in the order of use: EXPAND_WAITING_TEMPLATES makes its functions */
struct WaitingExpansion {
    struct WaitingExpansion far *next;
    struct Expansion far *expansion;
    byte mode;                          /* 8h: TEMPLATE_MODE; nothing reads it */
};
/* Expansion.mode: where its functions come from, by the option -Jg */
#define TEMPLATES_COMMON 0              /* their code stands in segments that the files of a program share */
#define TEMPLATES_GLOBAL 1              /* -Jgd: as of any other function */
#define TEMPLATES_EXTERNAL 2            /* -Jgx: another file has them */
#define EXF_SPECIAL     1               /* the program defines this class itself: class X<int> { ... } */
#define EXF_BEING_MADE  4
#define EXF_WRONG       8               /* an argument has no type */
/* the symbol of a class template, SC_TEMPLATE. The one of a function template is as of any other function: FunctionSymbol.template_params */
struct TemplateSymbol {
    char common[0x20];
    struct TemplateParam far *parameters;       /* 20h */
    unsigned long body;                 /* 24h: where the tokens of the class are kept; 0 while it is only declared */
    void far *w28;                      /* never set */
    unsigned class_flags;               /* 2Ch: STF_... */
    unsigned options;                   /* 2Eh: STO_... */
    struct TemplateMember far *members; /* 30h: the last one first */
    struct Expansion far *expansions;   /* 34h */
};
#define AS_TEMPLATE(symbol)     ((struct TemplateSymbol far *) (symbol))
#ifndef TEMPLATE_C
extern struct Expansion far *CURRENT_EXPANSION;
#endif
#define TEMPLATE_PARAMETERS(symbol)     (AS_TEMPLATE(symbol)->parameters)       /* of Expansion.template, for a class */

/* the numbers of the source files for the debugger */
int far pascal REUSE_FILE_NUMBER(int file);
int far pascal COPY_FILE_NUMBER(int file);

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
    TYPE type;                          /* Ah: of a class */
};
#ifdef SYMBOLS_C                        /* it is compiled with -b-, where an enum is a byte */
enum NameSpace { SPACE_ORDINARY, SPACE_TAGS, SPACE_NOT_FOUND, SPACE_LABELS };        /* as SPACE_... */
#define NAME_SPACE enum NameSpace
#else
#define NAME_SPACE byte
#endif
#ifndef SYMBOLS_C
extern SCOPE GLOBAL_SCOPE;
extern SYMBOL ALL_SYMBOLS;              /* those of the whole file, by NEXT_IN_FILE */
#endif
#define SYMF_CLASS_MEMBER 0x200         /* Symbol.flags: of a class: not SC_MEMBER, but a static member, a type or a constant in it */
#define NEXT_IN_FILE(symbol)    ((symbol)->all_next)
SYMBOL far pascal FIND_SYMBOL(NAME name, NAME_SPACE space);
SYMBOL far pascal FIND_IN_SCOPE(NAME name, NAME_SPACE space, SCOPE scope);
#ifndef SYMBOLS_C
extern SCOPE CURRENT_SCOPE;             /* 650A */
#endif
SCOPE far pascal ENTER_SCOPE(int kind, SCOPE outer);    /* 34:1930 */
void far pascal LEAVE_SCOPE(void);      /* 34:19E5 */
#define SCOPE_FILE      0
#define SCOPE_CLASS     1
#define SCOPE_FUNCTION  2
#define SCOPE_PROTOTYPE 3
#define SCOPE_TEMPLATE  4               /* probably */
#ifndef SYMBOLS_C
extern SCOPE FUNCTION_SCOPE;            /* 6506 */
#endif
int far pascal NEW_SCOPE_NUMBER(void);  /* 34:19D9 */
SYMBOL far pascal LOOKUP_NAME(NAME name, NAME_SPACE space);   /* 34:08E9: also in the class whose members are read */
SYMBOL far pascal FIND_NESTED_TYPE(NAME name, int warn);        /* 35:008E: the only class that has such a type in it */
SYMBOL far pascal FIND_MEMBER(NAME name, TYPE type);      /* 34:0A3E */
SYMBOL far pascal DECLARE_MEMBER(NAME name, byte space, byte storage, TYPE type, int flags);   /* 39:2D5F: of the class being defined */
SYMBOL far pascal DECLARE_NAMED_GLOBAL(char near *name, int is_pascal);   /* 34:1C86 */
SYMBOL far pascal ADD_STRUCT_MEMBER(NAME name, SYMBOL _ss *first, SYMBOL _ss *last, TYPE type, unsigned offset, int shift, int width,
                                    int qualifiers, int scope);         /* 34:1B49 */
#ifndef SYMBOLS_C
extern int GLOBAL_SCOPE_NUMBER;         /* 6502: GLOBAL_SCOPE->names.number */
extern SCOPE LOOKUP_SCOPE;              /* 6512: of LOOKUP_CLASS */
extern TYPE LOOKUP_CLASS;               /* 6516: names are also looked up in this class, while its members are read */
#endif
/* STRUCT_OPTIONS: the options of -V that were on */
#define STO_DEEP_VIRTUAL_BASES   0x01
#define STO_THIS_SIZED_BASES     0x02
#define STO_ARGUMENTS_BY_ADDRESS 0x04
#define STO_PASCAL_THIS_FIRST    0x08
#define STO_NO_HIDDEN_MEMBERS    0x10
#define STO_VTABLE_POINTER_LAST  0x20
#define CLASS_SCOPE(type)       (*(SCOPE far *) ((char far *) (type) + 0x1C))

/* classes */
/* a list of classes: the friends of a class or of a function */
struct ClassList { struct ClassList far *next; TYPE type; };
/* a symbol that a class lists */
struct SymbolList { struct SymbolList far *next; SYMBOL symbol; };
/* a virtual function of a base that this class has under the same name, but with other parameters: for a warning */
struct HiddenFunction {
    struct HiddenFunction far *next;
    int file, line;                     /* 4h: not used (probably that) */
#ifdef IDE
    unsigned column;
#endif
    SYMBOL hidden;                      /* 8h: in the base */
    SYMBOL function;                    /* Ch: in the class */
};
/* functions that are friends, each with its classes */
struct FriendFunction { struct FriendFunction far *next; SYMBOL function; struct ClassList far *classes; };

/* the class whose body is being read (7CD0, 59h bytes). It is saved as a whole when there is a class in a class. The records
   it points to, and the numbers, are in CLASSES.H. */
struct ClassState {
    TYPE type;
    SCOPE scope;                        /* 4h */
    int number;                         /* 8h: SCOPE.names.number of it */
    int access;                         /* Ah: of the members that come now, ACCESS_... */
    unsigned flags;                     /* Ch: STF_... so far */
    unsigned options;                   /* Eh: STO_... */
    NAME name;                          /* 10h */
    SYMBOL members;                     /* 14h: by Symbol.next */
    SYMBOL last_member;                 /* 18h */
    struct SymbolList far *friend_bodies;       /* 1Ch: inline friends whose bodies are still to be read */
    unsigned long size;                 /* 20h: so far, without the virtual bases */
    unsigned bases_size;                /* 24h: what the bases take; the pointer to the virtual functions can stand behind them */
    unsigned bits;                      /* 26h: of the bit fields since size */
    unsigned vtable_size;               /* 28h: of the table of virtual functions, in bytes, with those of the first base */
    struct SymbolList far *published;   /* 2Ah: ClassType.published */
    int this_kind;                      /* 2Eh: of a pointer to an object, TK_... */
    int this_mode;                      /* 30h: PM_... of it */
    TYPE this_types[4];                 /* 32h: pointers to an object, a const, a volatile and a const volatile one; the last three are
                                           made when a member function needs them */
    struct HiddenFunction far *hidden, far *last_hidden;        /* 42h */
    unsigned member_flags;              /* 4Ah: what the classes of the members have of STF_CONSTRUCTOR_RUNS, STF_ASSIGNMENT and STF_CONSTRUCTOR */
    byte has_destructor;                /* 4Ch: these four: the program declares it */
    byte has_constructor;
    byte has_copy_constructor;
    byte has_assignment;
    byte has_fixed_member;              /* 50h: a const member or a reference */
    byte has_bodies;                    /* 51h: some inline functions in it are still to be read */
    byte in_its_functions;              /* 52h: it is a parameter or a result in its own definition */
    byte has_abstract_base;             /* 53h */
    int qualifiers;                     /* 54h: these four: of the declaration that is being read; TA_..., and the SYMF_... of the symbol */
    byte is_friend;                     /* 56h */
    byte is_virtual;                    /* 57h */
    byte no_type_given;                 /* 58h */
};
#ifndef CLASSDEF_C
extern struct ClassState CLASS_STATE;                   /* 7CD0 */
extern unsigned READING_MEMBERS;        /* 7CCE: of a class; more than 1 in a class in a class */
#endif
#define CLASS_BEING_DEFINED             CLASS_STATE.type
#define CLASS_BEING_DEFINED_NAME        CLASS_STATE.name
#define CLASS_IN_ITS_FUNCTIONS          CLASS_STATE.in_its_functions
TYPE far pascal PARSE_CLASS_BODY(TYPE type, int has_modifier, int w6);  /* 39:1E76 */
void far pascal DECLARE_ANONYMOUS_UNION(TYPE type, int at_file);        /* 22:0000 */
void far pascal PARSE_TEMPLATE_DECLARATION(void);                       /* 3:2B2C */
SYMBOL far pascal DECLARE_CPP_FUNCTION(SCOPE scope, byte storage, TYPE type, int w12, unsigned flags, int _ss *w6);  /* 39:448A */
void far pascal DEFINE_CPP_FUNCTION(byte storage, TYPE type, int flags, int distance, int w6);  /* 22:0491 */
#ifndef CLASSDEF_C
extern int TEMPLATE_MAY_MATCH;          /* 7CC6: DECLARE_CPP_FUNCTION found a template of this name (probably) */
#endif
void far pascal MATCH_TEMPLATES(SYMBOL function);
#ifndef INLINEBD_C
extern int READING_INLINE_BODY;     /* 7C82: an inline function is being read (probably) */
#endif
/* an object that has to be destroyed when its scope ends; the last one comes first. The list of a
   function, and TEMPORARIES for the one that is in use: also the objects that an expression makes */
struct Destruction {
    struct Destruction far *next;
    TYPE type;                          /* 4h: of SYMBOL, or its class when it is an array */
    SYMBOL symbol;                      /* 8h */
    SYMBOL flag;                        /* Ch: of a static one in a function: 0 when it was made (INIT_ONCE_FLAG), or 0 */
};
struct Destruction far *far pascal ADD_DESTRUCTION(SYMBOL symbol, TYPE type, SYMBOL flag, struct Destruction far *list);  /* 17:0387 */
extern struct Destruction far *FILE_DESTRUCTORS;   /* 60EA */
void far pascal ADD_FIRST_PARAMETER(TYPE function, NAME name, TYPE type);      /* 39:373F */
SYMBOL far pascal EXPAND_TEMPLATE(SYMBOL symbol, int w8, int w6);      /* 3:2E2E */

/* names in C++; the first three begin with the token TOKEN */
void far pascal PARSE_QUALIFIED_NAME(int global);        /* 39:052B: a::b becomes one token */
int far pascal PARSE_OPERATOR_NAME(void);               /* 39:0000; 0 after a mistake, as the next one */
int far pascal PARSE_DESTRUCTOR_NAME(TYPE object);      /* 39:012C: after . and -> the class of the object, otherwise 0 */
int far pascal IS_PARAMETER_LIST(void);                 /* 45:03CE: whether ( begins one, and not the values of a variable */
void far pascal PARSE_DEFAULT_ARGUMENT(struct Param far *param);       /* 29:58B6 */
#define CONSTRUCTOR_NAME KEYWORDS[TOK_LBRACE]           /* a sign cannot be a name, so these are free */
#define DESTRUCTOR_NAME KEYWORDS[TOK_RBRACE]
extern int PARAM_RECORD_SIZE;           /* 605A: how long a record of a parameter is, in C and in C++ */

/* TYPESPEL.C: names as the program would write them, for messages; they stand where the next text is read */
char near *far pascal SPELL_SYMBOL(SYMBOL symbol);
char near *far pascal SPELL_STRUCT(TYPE type);
char near *far pascal SPELL_TYPE(TYPE type, int qualifiers);    /* 46:0A4D */
char near *far pascal SPELL_MEMBER(NAME name, TYPE type);       /* 46:0A02 */
char far *far pascal LINKER_NAME(SYMBOL symbol);        /* 46:1ADA */
void far cdecl REPORT_SYMBOL_AND_SKIP(int message, SYMBOL symbol);     /* 32:0B15 */

/* TYPES.C */
int far pascal DEFINE_ARRAY_SEGMENTS(TYPE type);
int far pascal TYPE_ALIGNMENT(TYPE type);
int far pascal RETURNED_IN_MEMORY(TYPE type);

#include "FUNCSTAT.H"

/* more than 0 while the compiler reads a body inside something else; an error ends only this (templates, probably) */
struct NestedBody {
    byte failed;
    byte this_is_null;                  /* 1h: of a constructor that is expanded: it gets the memory itself */
    EXPR value;                         /* 2h: of the local declaration that was read last: what gives its variables their values */
};
#ifndef INLINEBD_C
extern unsigned NESTED_BODIES;
extern struct NestedBody NESTED_BODY;
#endif
#define NESTED_BODY_FAILED NESTED_BODY.failed
extern EXPR (far pascal *SIMPLIFY_HOOK)(EXPR value);
EXPR far pascal RETURN_ERROR_NODE(EXPR value);   /* this one from the first error on */

/* making expressions */
void far pascal CHOOSE_SIMPLIFY(void);
void far pascal INIT_CPP_EXPR(void);
int far pascal CHECK_ACCESS(SYMBOL member, TYPE used_in);               /* whether private: and protected: allow it */
EXPR far pascal COPY_EXPR(EXPR value);
EXPR far pascal MAKE_MEMBER_NAME(NAME name, SYMBOL member, TYPE qualifier);  /* a member whose object is not known yet */

EXPR far pascal NARROW_INTEGER(EXPR value);     /* without the casts that only make it longer */
int far pascal HAS_SIDE_EFFECTS(EXPR value);
EXPR far pascal EXPAND_COMPOUND_ASSIGN(EXPR node);      /* x op= y as x = x op y */
EXPR far pascal EXPAND_POSTINC(EXPR node);
EXPR far pascal DROP_UNUSED_VALUE(EXPR value);  /* leaves only what does something, at the top of an expression */
void far pascal COUNT_VARIABLE_USE(int variable);       /* in the table of the code generator */
SYMBOL far pascal NEW_TEMPORARY(TYPE type);     /* a variable without a name */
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
extern unsigned NESTED_CALLS;
#endif
#define PARAM_HIDDEN    0x80            /* in Param.qualifiers: the compiler passes it, not the program */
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
#ifndef OVERLOAD_C
extern int CONVERSION_FAILED;        /* set by FIND_USER_CONVERSION: there are several, which it has reported when REPORT is set */
#endif
SYMBOL far pascal FIND_USER_CONVERSION(TYPE to, int kinds, TYPE from, int from_flags, int exact, int report);
EXPR far pascal MAKE_CONSTRUCTOR_CALL(EXPR address, TYPE type, EXPR arguments, int dereference);
EXPR far pascal CALL_CONVERSION(EXPR value, SYMBOL function);
void far pascal DESTROY_LATER(SYMBOL object, TYPE type);
EXPR far pascal CONVERT_FOR_INITIALIZATION(byte use, EXPR value, SYMBOL object, TYPE type, int qualifiers, int _ss *is_complete);
SYMBOL far pascal NEW_RESULT_VARIABLE(TYPE type);
void far pascal CHECK_EMIT_ARGUMENTS(int intrinsic, EXPR arguments);

/* base classes */
#ifndef BASES_C
extern int BASE_IS_VIRTUAL;             /* set by IS_DERIVED_FROM and the two after it */
#endif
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
void far pascal EXPAND_INLINE_CALL(EXPR call);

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
struct PseudoRegister {
    char near *name;
    int number;                         /* the word registers, then ES, CS and so on; the byte registers count again from 0 */
    byte type;                          /* TK_... */
    byte debug_codes[2];                /* for the debugger, and for the expressions of the built-in assembler (probably) */
};
#ifndef SEGNAMES_C     /* defined in SEGNAMES.C */
extern struct PseudoRegister PSEUDO_REGISTERS[];
#endif

/* SYMBOLS.C: a symbol with these values, new or known already */
SYMBOL far pascal DECLARE_SYMBOL(NAME name, SCOPE scope, NAME_SPACE space, byte storage, TYPE type, int segment, unsigned flags);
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
int far pascal SOURCE_FILE_NUMBER(void);       /* gives the present file a number for the debugger, probably */
void far pascal CLEAR_BACKEND_COUNTERS(void);      /* the variables of the back end from LAST_FILE_NUMBER on */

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
extern int BSS_IS_SEPARATE, DATA_IS_FAR;
#endif
int far pascal DEFINE_SEGMENT(int kind, char far *name, char far *group, char far *class_name);
char far *far pascal COPY_TEXT(char far *text);
unsigned long far pascal SEGMENT_SIZE(int segment);          /* what it holds so far (62:16C9) */

int far pascal DEFINE_COMMON_SEGMENT(int number, int segment, int w10, char far *name);        /* 62:0FF2 */
char far *far pascal KEEP_TEXT(char far *text);         /* 32:04BF: a copy on the heap */
extern int COMMON_SEGMENTS;             /* 60F0: how many there are */

/* the statements of a function; the numbers are blocks of code */
int far pascal INIT_FUNCTION_STATE(SYMBOL function, TYPE result, struct Param far *params, byte convention, byte flags, int segment,
                                   int file, int line, unsigned long position);        /* 49:0478 */
int far pascal NEW_SCOPE_ENTER_BLOCK(SCOPE scope, int outer);                          /* 49:0516 */
int far pascal NEW_SCOPE_EXIT_BLOCK(int enter_block);                                  /* 49:0749 */
void far pascal APPEND_BLOCK_CHAIN(int unused, int chain, int weight);                 /* 49:0994 */
void far pascal FINISH_FUNCTION_BLOCKS(int unused, int file, int line);                /* 49:067C */
int far pascal PARSE_BLOCK_BODY(int whole_function);    /* 25:0000: whether the end can be reached */
#ifndef CODE_H          /* the back end has flags as a byte */
int far pascal FIND_OR_ADD_VARIABLE(SYMBOL symbol, int kind, int flags);               /* 52:074E */
#endif

unsigned long far pascal ARRAY_SIZE(TYPE type, int _ss *padding);       /* 30:0351: with the bytes that a huge array has before its first element */
void far pascal RESERVE_ARRAY_REMAINDER(TYPE type, unsigned done);      /* 23:112E: room for the elements of a huge array after DONE ones */
/* initializers; the first token of the value is TOKEN */
void far pascal INITIALIZE_STATIC(SYMBOL symbol, int mode);             /* 23:0AD3 */
void far pascal INITIALIZE_AUTO(SYMBOL symbol);                         /* 23:0DF4 */
void far pascal CONSTRUCT_VARIABLE(SYMBOL symbol, byte storage);        /* 23:13B0 */
void far pascal EMIT_OBJECT_AS_DATA(SYMBOL symbol);     /* 23:17F0: a global object whose constructor would only set the pointer to its virtual functions */

/* where things are defined: kept with the symbols when this is on */
extern byte BROWSER_INFO;                /* 19F4: an option */

/* the start of the output, when there is none yet, and a new start from the beginning of the file */
void far pascal BEGIN_OUTPUT(void);
void far pascal ABANDON_FILE(int result);

/* PCH.C: precompiled headers */
extern char far *HEADER_FILE_NAME;      /* the file with them */
void far pascal NOTE_SOURCE_FILE(void);
void far pascal REPLAY_HEADER(void);
void far pascal SAVE_WARNING_SWITCH(char near *name, int sign);
void far pascal SAVE_OPTION(char near *option);
void far pascal HEADER_NEEDS_ASSEMBLER(void);

/* constants in the output */
extern void (far pascal *EMIT_BYTE)(byte value);
#ifdef LEXER_C
void far pascal KEEP_STRING_BYTE(int value);    /* match: LEXER.C passes an int, all others a byte */
#else
void far pascal KEEP_STRING_BYTE(byte value);
#endif
#ifdef IDE
/* for expressions of the debugger: the type with the name that is the present token, in the program that is being debugged, or 0 */
TYPE far pascal FIND_DEBUG_TYPE(int is_tag, int qualified);
#endif
extern void (far pascal *EMIT_NEAR_ADDRESS)(SYMBOL symbol, int offset, int segment_only);
extern void (far pascal *EMIT_FAR_ADDRESS)(SYMBOL symbol, int offset);
extern int (far pascal *SELECT_SEGMENT)(int segment);
extern void (far pascal *ALIGN_SEGMENT)(int alignment);
extern void (far pascal *PLACE_SYMBOL)(SYMBOL symbol);  /* it begins where the segment ends now */
void far pascal EMIT_INITIALIZER_VALUE(EXPR value, int flags);          /* 53:1B16 */
void far pascal RESERVE_VARIABLE(SYMBOL variable);      /* a variable without a value gets its room (23:11F6) */
extern void (far pascal *EMIT_DEPENDENCY)(char far *name);      /* a source file, for MAKE */

void far pascal RECORD_SOURCE_NAME(void);

/* names that are words of the language: the object of a member function, and what a function gets the place of its result in */
#include "TOKEN.H"
#define THIS_NAME               KEYWORDS[TOK_THIS]
#define RESULT_POINTER_NAME     KEYWORDS[TOK_RETURN]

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
void far pascal EXPAND_WAITING_TEMPLATES(void);          /* 3:382E: bodies for the classes and functions of templates that were used (probably) */
#endif
