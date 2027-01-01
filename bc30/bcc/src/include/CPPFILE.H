/* CPPFILE.H: what the top level of the compiler uses of other files (PREPFILE.C with TOPLEVEL.INC and BUILTINS.INC). A name with
   a number is the address in BCC.EXE of something whose use is not known yet. */
#ifndef CPPFILE_H
#define CPPFILE_H
#include "CPPEXPR.H"

/* messages */
#define MSG_UNKNOWN_LANGUAGE    0x36
#define MSG_FILE_WITHOUT_DECLARATION 0x90
#define MSG_UNEXPECTED_BRACE    0x96

/* CURRENT_LINKAGE, and FUNCTION_LINKAGE of a symbol */
#define LINKAGE_C       1
#define LINKAGE_CPP     2

/* fields of the symbol of a function; Symbol has no names for them yet */
#define FUNCTION_LINKAGE(symbol) (*((byte far *) (symbol) + 0x22))
#define NEXT_OVERLOADED(symbol) (*(SYMBOL far *) ((byte far *) (symbol) + 0x23))
#define SYMBOL_2B(symbol)       (*((byte far *) (symbol) + 0x2B))       /* 1: operator new or delete of the compiler (probably) */

#define KEEP_PARAM      4               /* for KEEP_ALLOC */
#define CALL_CDECL_GIVEN 1              /* for MAKE_FUNCTION_TYPE: cdecl, whatever the option says */

void far pascal PARSE_EXTERNAL_DECLARATION(void);
void far pascal PARSE_ASM(void);                        /* after asm, outside of functions as well */
void far pascal FINISH_CPP_FILE(void);                  /* inline functions, initializers and tables that are still missing */
void far pascal BEGIN_DEBUG_INFO(void);                /* (the name is a guess) */
SYMBOL far pascal NEW_SYMBOL(NAME name, byte storage, TYPE type, int segment, unsigned flags, SCOPE scope);

extern int HEADER_LOADED;               /* precompiled headers were used */
extern unsigned HIDDEN_NAMES;           /* how many NEW_HIDDEN_NAME has made */

extern TYPE MEMBER_PTR_LAYOUTS[2][3];
extern TYPE EMPTY_STRUCT;               /* not used anywhere, as it seems */
extern TYPE NEAR_PURE_TYPE, FAR_PURE_TYPE;

/* without FAR_: with pointers of the memory model */
extern SYMBOL OPERATOR_NEW, FAR_OPERATOR_NEW, OPERATOR_DELETE, FAR_OPERATOR_DELETE;
extern SYMBOL VECTOR_NEW, VECTOR_VNEW, VECTOR_DELETE, FAR_VECTOR_NEW, FAR_VECTOR_VNEW, FAR_VECTOR_DELETE;
extern SYMBOL VECTOR_APPLY, VECTOR_VAPPLY;
extern SYMBOL NEAR_PURE_ERROR, FAR_PURE_ERROR;
extern SYMBOL CAST_MEMBER_PTR, DISPATCH_NEAR, DISPATCH_FAR;

/* what has to be done at the end of the file (CPPFINAL.C). In the queues the last one stands first in memory */

/* an inline function, or one that the compiler makes itself, that is needed as any other function */
struct NeededFunction { struct NeededFunction far *next; SYMBOL function; };
extern struct NeededFunctionQueue { struct NeededFunction far *last, far *first; } NEEDED_FUNCTIONS;

/* an expression that gives variables of the file their values when the program starts */
struct FileInitializer {
    struct FileInitializer far *next;
    EXPR value;                         /* 4h: from PACK_EXPR */
};
extern struct FileInitializerQueue { struct FileInitializer far *last, far *first; } FILE_INITIALIZERS;

/* struct WaitingExpansion is in COMPILER.H: what templates were used */
struct WaitingExpansionQueue { struct WaitingExpansion far *last, far *first; };
#ifndef TEMPLATE_C
extern struct WaitingExpansionQueue WAITING_EXPANSIONS;
#endif

/* a table of virtual functions that has to be written */
struct WaitingTable { struct WaitingTable far *next; SYMBOL symbol; };
extern struct WaitingTable far *WAITING_TABLES;
#ifndef INLINEBD_C
extern struct WaitingClass far *WAITING_CLASSES, far *LAST_WAITING_CLASS;   /* CLASSES.H */
#endif
#ifndef ACCESS_C
extern struct FriendFunction far *FRIEND_FUNCTIONS;      /* CLASSES.H */
#endif
/* a function that calls a virtual function for a pointer to it: MAKE_VIRTUAL_THUNK */
struct Thunk {
    struct Thunk far *next;
    SYMBOL symbol;                      /* 4h */
    int vtable_pointer;                 /* 8h: where the pointer to the table is in the object */
    int virtual_index;                  /* Ah */
    int this_offset;                    /* Ch: where this is on the stack, behind the return address */
    byte far_this, far_object;          /* Eh: STF_FAR_THIS and STF_FAR_OBJECT of the class */
    byte is_far;                        /* 10h: the function */
};
extern struct Thunk far *THUNKS;

/* a constructor without arguments that calls one whose arguments all have default values: MAKE_DEFAULT_CONSTRUCTOR */
struct DefaultConstructor {
    struct DefaultConstructor far *next;
    SYMBOL constructor;                 /* 4h: the one of the program */
    SYMBOL made;                        /* 8h */
};
extern struct DefaultConstructor far *DEFAULT_CONSTRUCTORS;
#ifndef INLINEBD_C
extern struct ExpandedCall far *EXPANDED_CALLS;
#endif
extern int PARAMETER_DEPTH;
#ifndef TEMPLATE_C
extern int DEFINING_TEMPLATE_MEMBER;                   /* a member of a template class is being defined from its tokens */
extern int READING_FUNCTION_TEMPLATE;                   /* a template is being declared that is not a class */
extern int READING_TEMPLATE_PARAMETERS;                   /* the parameters of a template are being read; nothing uses it */
#endif
#ifndef CLASSDEF_C
extern int LOOKING_FOR_SIMILAR;
#endif
#ifndef TEMPLATE_C
extern unsigned TEMPLATE_DEPTH;         /* how many template classes are being expanded */
#endif
#ifndef OVERLOAD_C
extern unsigned OPERATOR_DEPTH;             /* OVERLOAD.C: how many CALL_OPERATOR are running */
#endif
#ifndef SPECMEMB_C
extern unsigned DESTRUCTOR_DEPTH, CONSTRUCTOR_DEPTH;
#endif
#endif
