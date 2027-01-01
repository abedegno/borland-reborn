/* CLASSES.H: the classes of C++: their records, and what the files that read them, build expressions with them and make their
   functions share. */
#ifndef CLASSES_H
#define CLASSES_H
#include "COMPILER.H"
#include "CPPEXPR.H"
#include "STATEMNT.H"

/* a base class in the list of a class */
struct Base {
    struct Base far *next;
    TYPE type;                          /* 4h */
    int offset;                         /* 8h: of a virtual base, where the pointer to it is */
    byte flags;                         /* Ah: BASE_... */
};
#define BASE_PRIVATE    0x01            /* neither this nor the next one: protected */
#define BASE_PUBLIC     0x02
#define BASE_VIRTUAL    0x04
#define BASE_UNREACHABLE 0x10           /* probably: it is in another base as well, and cannot be named; left out in every search */

/* a virtual base, in the list of all that a class has, its own and those of its bases */
struct VirtualBase {
    struct VirtualBase far *next;
    TYPE type;                          /* 4h */
    int offset;                         /* 8h: behind the part of the object that is not virtual */
    byte flags;                         /* Ah: VBF_... */
};
#define VBF_DIRECT      0x20            /* probably: a virtual base of the class itself, not only of its bases */
#define VBF_HIDDEN      0x40            /* two hidden bytes stand before it: see STO_NO_HIDDEN_MEMBERS (probably) */

/* a list of classes: the friends of a class or of a function */
struct ClassList { struct ClassList far *next; TYPE type; };

/* a symbol that a class lists */
struct SymbolList { struct SymbolList far *next; SYMBOL symbol; };

/* struct StructType as C++ has it */
struct ClassType {
    int kind;                           /* TK_STRUCT */
    int debug_id;
    unsigned size;                      /* 4h: all of it, with the virtual bases */
    SYMBOL members;                     /* 6h */
    SYMBOL tag;                         /* Ah */
    unsigned flags;                     /* Eh: STF_... */
    struct Base far *bases;             /* 10h */
    unsigned debug_class;               /* 14h: its number for the debugger */
    int w16;
    struct ClassList far *friends;      /* 18h: classes that may use everything in it */
    SCOPE scope;                        /* 1Ch */
    struct SymbolList far *published;   /* 20h: members of bases that get another access here (probably) */
    unsigned own_size;                  /* 24h: without the virtual bases */
    unsigned options;                   /* 26h: STO_... */
    unsigned virtual_functions;         /* 28h: how many its table has */
    SYMBOL vtable;                      /* 2Ah: the table */
    struct Expansion far *expansion;    /* 2Eh: of a class that was made from a template */
    struct VirtualBase far *virtual_bases;      /* 32h */
};
#define AS_CLASS(type)  ((struct ClassType far *) (type))
/* StructType.flags that only classes of C++ have */
#define STF_RELATIVES   0x800           /* it has bases or virtual functions, or is a base itself */
#define STF_VIRTUAL     0x1000          /* it has virtual functions; the pointer to their table is in it or in its first base */
#define STF_VTABLE      0x2000          /* it has a table of its own (probably) */

/* Symbol as a member of a class has it, and as any other function has it */
struct MemberSymbol {
    char common[0x24];
    unsigned flags;                     /* 24h: ACCESS_..., FNF_...; Symbol.more_flags */
    TYPE owner;                         /* 26h */
    unsigned virtual_index;             /* 2Ah: 1 for the first; 0 when it is not virtual */
    SYMBOL overloaded;                  /* 2Ch: the next function with its name */
    union {                             /* 30h */
        unsigned long body;             /* of an inline function: where its tokens are kept */
        byte made;                      /* of one that the compiler makes: MADE_... */
    } more;
    byte kind;                          /* 34h: FK_... */
};
struct FunctionSymbol {
    char common[0x20];
    unsigned flags;                     /* 20h: FNF_...; FUNCTION_FLAGS */
    byte b22;
    SYMBOL overloaded;                  /* 23h */
    unsigned long body;                 /* 27h */
    byte kind;                          /* 2Bh */
};
#define AS_MEMBER(symbol)       ((struct MemberSymbol far *) (symbol))
#define AS_FUNCTION(symbol)     ((struct FunctionSymbol far *) (symbol))
/* MemberSymbol.flags and FunctionSymbol.flags */
#define ACCESS_BITS     3
#define ACCESS_NONE     0
#define ACCESS_PRIVATE  1
#define ACCESS_PROTECTED 2
#define ACCESS_PUBLIC   3
#define FNF_HIDDEN      0x04            /* the compiler made it, and the debugger does not see it */
#define FNF_STATIC      0x08            /* a static member, data or function */
#define FNF_INLINE      0x10
#define FNF_EXPANDS     0x20            /* inline, and nothing in it prevents that a call becomes its body */
#define FNF_HAS_CODE    0x40            /* an inline function that is also needed as any other */
#define FNF_ARGSUSED    0x100           /* #pragma argsused stood before it */
#define FNF_TEMPLATE_NAME 0x400         /* in a class: the name of an argument of its template */
#define FNF_DISPATCHED  0x2000          /* a virtual function that is called through a helper function (probably) */
/* FunctionSymbol.kind, MemberSymbol.kind: FK_CONVERSION is in COMPILER.H */
#define FK_ORDINARY     0
#define FK_OPERATOR     1
#define FK_CONSTRUCTOR  3
#define FK_DESTRUCTOR   4
/* MemberSymbol.more.made */
#define MADE_CONSTRUCTOR 0
#define MADE_COPY_CONSTRUCTOR 1
#define MADE_DESTRUCTOR 2
#define MADE_ASSIGNMENT 3
#define MADE_IMPOSSIBLE 4               /* a bit, while the first use of it has not been reported: a base or member does not allow it */

/* the class whose body is being read (7CD0, 59h bytes). It is saved as a whole when there is a class in a class. What is not named is
   not known yet. CLASS_BEING_DEFINED, CLASS_BEING_DEFINED_NAME and CLASS_IN_ITS_FUNCTIONS are three of its members under names of
   their own; the files that do not copy it use those. */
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
    char w20[0x31];
    byte has_bodies;                    /* 51h: some inline functions in it are still to be read */
    byte in_its_functions;              /* 52h: CLASS_IN_ITS_FUNCTIONS */
    char w53[6];
};
/* classes whose inline functions are read when the outermost class is complete */
struct WaitingClass { struct WaitingClass far *next; struct ClassState state; };
extern struct WaitingClass far *WAITING_CLASSES;        /* 7C78 */

/* functions that are friends, each with its classes */
struct FriendFunction { struct FriendFunction far *next; SYMBOL function; struct ClassList far *classes; };
#ifndef ACCESS_C
extern struct FriendFunction far *FRIEND_FUNCTIONS;     /* 7CA6 */
#endif
#define FRIEND_CLASSES  (*(struct ClassList far *near *) FUNCTION_STATE.w25)    /* those of the present function */

/* the object that gets a value (segments 23 and 24) */
extern int INIT_NOT_PLACED;             /* 5FF4: the object has no place in its segment yet */
extern SYMBOL INIT_ONCE_FLAG;           /* 5FF6: of a static object of a function: the variable that says that it was made */
extern int INIT_ONCE_LABEL;             /* 5FFA: 0 while there is no such variable */
extern byte INIT_IN_FUNCTION;           /* 5FFC: an automatic object */
extern byte INIT_ONCE;                  /* 5FFD: a static one of a function */
extern int INIT_OFFSET;                 /* 6000: of the part of the object that gets the value */
extern SYMBOL INIT_OBJECT;              /* 6002 */
extern int INIT_FLAGS;                  /* 6006 */

/* expressions that are kept: temporaries are numbered */
extern int TEMPORARY_COUNT;             /* 7F94: how many the expression has so far */

#define CONVERSION_NAME KEYWORDS[TOK_OPERATOR_CONVERSION]
#define TOK_OPERATOR_CONVERSION 0x3B    /* only for the name of these functions */
#define UNCHECKED_CLASS ((TYPE) 0x2BADFFFFL)    /* in place of the class before ::, for a use that is not checked */

/* nodes: EXPROP.H has the others */
#define EOP_MEMBER_PTR_CALL 0x3D        /* (object.*member)(...) */
#define EOP_VIRTUAL_CALL 0x3E           /* w14 is the function, w14 + 4 the offset of the object's pointer to the table */
#define EOP_MEMBER_PTR_ACCESS 0x43      /* object.*member, of a data member (probably) */
#define EOP_MEMBER_PTR_CONVERT 0x44     /* a member pointer to one of another class; right has the two offsets */

/* -- base classes (segment 30) -- */
int far pascal NEEDS_DESTRUCTOR(TYPE type);                             /* 30:13D6: also of an array */
int far pascal SIZE_OF_VALUE(int kind, TYPE type);                      /* 30:140E: as an argument; TYPE only matters for an enum and a struct */
TYPE far pascal MAKE_TEMPLATE_PARAM_TYPE(SYMBOL name);                  /* 30:1453 */
int far pascal VTABLE_SIZE(TYPE type);                                  /* 30:1492: 0 when it has none of its own */

/* -- making nodes (segment 32) -- */
EXPR far pascal MAKE_VIRTUAL_CALL(EXPR object, EXPR arguments, SYMBOL function);        /* 32:00E0 */
EXPR far pascal sub_32_01C8(SYMBOL symbol, EXPR value);                 /* node 40h */
EXPR far pascal MAKE_IF(EXPR condition, EXPR value, int is_condition);  /* 32:0291: CONDITION ? VALUE : nothing; 0: it is a pointer to test */
int far pascal IS_NEVER_NULL(EXPR pointer);                             /* 32:04FB */

/* -- symbols (segment 34) -- */
SYMBOL far pascal FIND_LOCAL_SYMBOL(NAME name, NAME_SPACE space);             /* 34:0727: in all scopes but that of the file */
SYMBOL far pascal FIND_OWN_MEMBER(NAME name, TYPE type);                /* 34:0AF0: not in its bases */

/* -- members, friends and access (segment 43) -- */
void far pascal ADD_FRIEND_FUNCTION(TYPE type, SYMBOL function);        /* 43:0049 */
void far pascal ADD_FRIEND_CLASS(TYPE type, TYPE its_friend);           /* 43:013E */
int far pascal IS_FRIEND_OF(TYPE type);                                 /* 43:018F: the function or class that is being read */
SYMBOL far pascal FIND_CONVERSION(TYPE result, TYPE type);              /* 43:02DC: operator RESULT() of TYPE */
SYMBOL far pascal IF_INSIDE_CLASS(SYMBOL symbol);                       /* 43:0339: SYMBOL in a scope inside its class, otherwise 0 */
SYMBOL far pascal FIND_CLASS_MEMBER(NAME name, NAME_SPACE space, TYPE type, int report);      /* 43:0694: also in bases; sets LOOKUP_FAILED */
void far pascal LIST_VIRTUAL_BASES(TYPE type);                          /* 43:0872 */
int far pascal HAS_HIDDEN_MEMBERS(TYPE type);                           /* 43:09D3 */
int far pascal VIRTUAL_BASE_OFFSET(struct VirtualBase far *first, TYPE base);           /* 43:0A09 */
int far pascal ENTER_FUNCTION(int makes_code, SYMBOL function, struct Param far *params);       /* 43:0FC4; gives the number of parameters (probably) */
void far pascal LEAVE_FUNCTION(int makes_code);                           /* 43:11F8 */

/* -- looking ahead (segment 45) -- */
extern byte TOKEN_USES[];               /* 0157: where a token can stand, by TOK_... */
#define TU_ANY          0x01            /* also in the body of a class */
#define TU_OPERATOR     0x02            /* a name after the word operator */
#define TU_EXPRESSION   0x04
#define TU_DECLARATION  0x08            /* in the parameters of a function, with TU_EXPRESSION */
#define TU_STATEMENT    0x10            /* it begins a statement that keeps a function from being expanded inline (probably) */
#define TU_DECLARATOR   0x20            /* behind the ( of a declarator */
int far pascal IS_TYPE_PARAMETER(void);                                 /* 45:0449: after class in the head of a template */
int far pascal IS_CLASS_DECLARATION(void);                              /* 45:0485: after class: not only a type with that word */

/* -- which function of several (segment 45) -- */
SYMBOL far pascal CHOOSE_FUNCTION(SYMBOL functions, EXPR arguments, TYPE object);       /* OBJECT: its type, or 0; 45:0F40: reports when none fits */
SYMBOL far pascal TRY_CHOOSE_FUNCTION(SYMBOL functions, EXPR arguments, TYPE object);   /* 45:0FA3 */
EXPR far pascal CALL_OPERATOR(int op, SYMBOL functions, SYMBOL member_functions, EXPR left, EXPR right, int left_kinds, int right_kinds);
                                                                        /* 45:0FED; KF_... that the operator itself takes */
SYMBOL far pascal CHOOSE_CONVERSION(TYPE wanted, int kinds, TYPE type, int exact, int _ss *failed, int report);   /* 45:1759: a conversion of the class TYPE;
                                                                           kinds: KF_... when only the kind of the result matters */

/* -- names as the program would write them, for messages (segment 46) -- */
char near *far pascal SPELL_SYMBOL_WITH_TYPE(SYMBOL symbol);            /* 46:09AA: only its name, with its class */
char near *far pascal SPELL_CONVERSION(TYPE result);                    /* 46:0A9A */
char near *far pascal SPELL_CALL(SYMBOL function, EXPR arguments);      /* 46:0B7D */
char far *far pascal SPELL_MEMBER_NAME(NAME name, TYPE type, TYPE result);      /* 46:0C25: RESULT of a conversion */
char near *far pascal SPELL_QUALIFIED(SYMBOL symbol);                   /* 46:0CCA: with its class */
char far *far pascal LINKER_NAME_OF_MEMBER(SYMBOL member);              /* 46:1AFD: nothing calls it */

/* -- expressions that are kept: inline functions, default values (segment 47) -- */
EXPR far pascal PACK_EXPR(EXPR value, struct Temporary far *older);     /* 47:0250 */
EXPR far pascal UNPACK_EXPR(EXPR value);                                /* 47:058B */
EXPR far pascal PACK_SIMPLE_EXPR(EXPR value);                           /* 47:0667 */
int far pascal IS_LINK_TIME_CONSTANT(EXPR value);                       /* 48:14DE */

/* -- expressions with classes (segment 29) -- */
EXPR far pascal INSERT_ARGUMENT(EXPR arguments, EXPR second);           /* 29:0F6B */
EXPR far pascal MAKE_FUNCTION_NAME(SYMBOL function);                    /* 29:151D */
EXPR far pascal ACCESS_MEMBER(EXPR pointer, TYPE qualifier, SYMBOL member);     /* 29:1D47 */
EXPR far pascal CALL_OPERATOR_FUNCTION(SYMBOL function, EXPR arguments);        /* 29:2249 */
int far pascal VECTOR_FLAGS(SYMBOL function);                           /* 29:32B1: what the vector functions of the library want to know of it */
EXPR far pascal CALL_DESTRUCTOR(EXPR pointer, SYMBOL destructor, int flags, int dispatch, int keep_pointer);    /* 29:32EE */
EXPR far cdecl CALL_LIBRARY(SYMBOL function, EXPR last_argument, ...);  /* 29:354F: the last argument first, 0 at the end */
EXPR far pascal DESTROY_ARRAY(EXPR pointer, EXPR count, int size, SYMBOL destructor, int flags);        /* 29:3611 */
SYMBOL far pascal FIND_DEFAULT_CONSTRUCTOR(TYPE type);                  /* 29:3B2A */
EXPR far pascal CONSTRUCT_ARRAY(EXPR pointer, EXPR count, int flags);   /* 29:3DA8 */
EXPR far pascal CALL_OPERATOR_NEW(TYPE type);                           /* 29:4AEC */
EXPR far pascal CALL_OPERATOR_DELETE(TYPE type);                        /* 29:4BDE: of this */
EXPR far pascal REPORT_IMPOSSIBLE(SYMBOL function);                     /* 29:5446: one that the compiler cannot make */
SYMBOL far pascal MATCH_OVERLOADED(EXPR name, TYPE wanted);             /* 29:549C */
TYPE far pascal VIRTUAL_BASE_PLACE_TYPE(TYPE base);                     /* 29:5D9B: of a pointer to the pointer to it */
EXPR far pascal FOLLOW_VIRTUAL_BASE(EXPR place, TYPE base);             /* 29:5E08 */
EXPR far pascal LOWER_CPP_EXPR(EXPR value);                             /* 29:603B: member pointers and virtual calls in terms of C */
EXPR far pascal EVALUATE_ONCE(EXPR value, EXPR _ss *first);             /* 29:63C1: VALUE can be used twice after FIRST */

/* -- member pointers in terms of C (segment 3, the first file) -- */
EXPR far pascal MEMBER_PTR_CONSTANT_IN_MEMORY(EXPR constant);           /* 3:0000 */
void far pascal SIMPLIFY_MEMBER_PTR_TYPE(EXPR value);                   /* 3:010F */
EXPR far pascal LOWER_MEMBER_PTR_CONVERSION(EXPR value);                /* 3:0819 */
EXPR far pascal LOWER_MEMBER_PTR_ASSIGNMENT(EXPR value);                /* 3:0A4D */
EXPR far pascal LOWER_MEMBER_PTR_COMPARISON(EXPR value);                /* 3:0B5A */

/* -- templates (segment 3) -- */
void far pascal DECLARE_TEMPLATE_NAMES(struct Expansion far *expansion, void far *names);       /* 3:24DB */
void far pascal READ_TEMPLATE_CLASS_BODIES(void);                       /* 3:3358 */
SYMBOL far pascal MATCH_FUNCTION_TEMPLATE(SYMBOL function, SYMBOL symbol, TYPE type);           /* 3:436E (probably) */
SYMBOL far pascal MATCH_TEMPLATE_CALL(SYMBOL function, EXPR arguments, int expand);             /* 3:4467 (probably) */

/* -- classes (segment 39) -- */
SYMBOL far pascal FIND_SAME_FUNCTION(SYMBOL functions, TYPE type, int w8, int is_result);       /* 39:12B6 */
void far pascal READ_INLINE_BODIES(void);                               /* 39:1DCB: of the class that is complete */
SYMBOL far pascal DECLARE_OVERLOADED(SYMBOL function, TYPE type);       /* 39:4351 */
SYMBOL far pascal FIND_COPY_FUNCTION(TYPE type, int for_constant);      /* 39:5018: the constructor X(X&) */

/* -- functions that the compiler makes, and inline functions (segments 22, 24, 42 and 44) -- */
void far pascal READ_FUNCTION_BODY(void);                               /* 22:0368 */
void far pascal DO_ONCE(EXPR value);                                    /* 24:0000: in the first call of the function */
void far pascal DEFINE_ONCE_FLAG(void);                                 /* 24:00FB */
void far pascal EMIT_MEMBER_PTR(EXPR value);                            /* 24:0157 */
void far pascal INITIALIZE_OBJECT(EXPR value, TYPE type, struct Temporary far *older);  /* 24:02CF */
EXPR far pascal MAKE_NAMED_CONSTANT(SYMBOL symbol);                     /* 24:0549 */
void far pascal INITIALIZE_BY(EXPR call, struct Temporary far *older);  /* 24:06BD */
void far pascal KEEP_INLINE_BODY(SYMBOL function);                      /* 42:0990 */
void far pascal READ_INLINE_BODY(SYMBOL function);                      /* 42:11FA */
EXPR far pascal MAKE_BODY(SYMBOL function, EXPR arguments);             /* 42:1DC2: of one that the program does not define */
void far pascal READ_WAITING_CLASSES(void);                             /* 42:1F07 */
void far pascal DECLARE_VTABLE(TYPE type);                              /* 44:0000 */

/* -- initialization and destruction (segments 17 and 23) -- */
void far pascal ADD_FILE_INITIALIZER(EXPR value, struct Temporary far *older);          /* 17:0000 */
EXPR far pascal DESTROY_OBJECT(EXPR pointer, TYPE type, TYPE its_class);                /* 17:00BE: or an array */
void far pascal ADD_TEMPORARY(SYMBOL symbol);                           /* 17:0512 */
SYMBOL far pascal MAKE_DEFAULT_CONSTRUCTOR(SYMBOL constructor);         /* 17:1871: one without arguments, that calls this one */
SYMBOL far pascal MAKE_VIRTUAL_THUNK(SYMBOL function);                  /* 17:1DB7: calls the virtual function of an object, for member pointers */
void far pascal PLACE_INIT_OBJECT(void);                                /* 23:08F3 */
#endif
