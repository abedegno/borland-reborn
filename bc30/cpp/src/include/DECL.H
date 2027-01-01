/* DECL.H: reading declarations */
#ifndef DECL_H
#define DECL_H

/* near, pascal, _export and the like */
struct Modifiers {
    byte distance;                      /* DIST_... */
    byte convention;                    /* CONV_... */
    byte flags;                         /* MODF_... */
    byte unused;
};

/* Modifiers.distance: how far a pointer or function reaches, or the segment a near pointer is in */
#define DIST_DEFAULT    0               /* by the memory model */
#define DIST_ES         1
#define DIST_CS         2
#define DIST_SS         3
#define DIST_DS         4
#define DIST_SEG        7
#define DIST_NEAR       8
#define DIST_FAR        9
#define DIST_HUGE       10

/* Modifiers.convention, and Type.mode of a function */
#define CONV_CDECL      1
#define CONV_PASCAL     2
#define CONV_FASTCALL   3
#define CONV_INTERRUPT  4

#define MODF_LOADDS     0x02
#define MODF_SAVEREGS   0x10
#define MODF_EXPORT     0x80

/* what the last specifiers said */
#ifndef DECLSPEC_C     /* defined in DECLSPEC.C */
extern TYPE DECL_TYPE;
extern int DECL_QUALIFIERS;             /* TA_CONST, TA_VOLATILE */
extern struct Modifiers DECL_MODIFIERS;
extern byte DECL_STORAGE;               /* SC_... */
extern int DECL_WORD;                   /* DIST_FAR after the name of a far type; CPP only clears it */
#endif
#ifndef PARSVARS_C     /* defined in PARSVARS.C */
extern byte FRIEND_COUNT, FRIEND_ALLOWED;
extern byte VIRTUAL_COUNT, VIRTUAL_ALLOWED;
extern byte OVERLOAD_COUNT, OVERLOAD_ALLOWED;
extern byte NO_TYPE_GIVEN;              /* int was assumed */
extern byte STATIC_WITH_INLINE;
#endif

/* DECLSPEC.C */
extern char near *STORAGE_TEXTS[];      /* by SC_... */
struct Modifiers far pascal PARSE_TYPE_MODIFIERS(void);
int far pascal TOKEN_IS_TYPE_START(int token);
TYPE far pascal PARSE_DECL_SPECIFIERS(void);
TYPE far pascal MAKE_FUNCTION_TYPE(TYPE result, struct Param far *params, byte convention, byte flags);
TYPE far pascal MAKE_POINTER_TYPE(TYPE target, byte attributes, void far *base, byte distance);
void far pascal REPORT_MULTIPLE_DECLARATION(NAME name);
#ifdef BCC
#ifndef DECLSPEC_C
extern int TEMPLATE_MEMBER;             /* the declaration comes from a template */
#endif
/* where a declaration stands */
#define AT_BLOCK        0
#define AT_FILE         1
#define AT_MEMBER       2               /* a static member of a template; its declarator has been read */
void far pascal PARSE_EXTERNAL_DECLARATION(void);
void far pascal PARSE_BLOCK_DECLARATION(void);
void far pascal PARSE_DECLARATORS(byte storage, TYPE base, byte place);
void far pascal ENTER_FUNCTION_SCOPE(void);
void far pascal REPORT_UNDEFINED_LABELS(void);
int far pascal DECLARE_PARAMETERS(struct Param far *params);
void far pascal CHECK_OLD_PARAMETERS(SYMBOL function, struct Param far *prototype, struct Param far *given);
void far pascal DEFAULT_PARAMETER_TYPES(struct Param far *params);
#endif
long far pascal MULTIPLY_CHECKED(long a, long b);       /* when the product is too large, only the overflow flag says so */

/* a declarator that has been read: a list of its parts. In "int *a[3]" that is the pointer, then the array, then the name. */
typedef struct Declarator far *DECLARATOR;
struct Declarator {
    int kind;                           /* 0h: TK_NEAR_PTR for every pointer, TK_ARRAY, TK_FUNCTION, or 0 for the name */
    byte flags;                         /* 2h: TA_..., of a function FF_... */
    long count;                         /* 3h: of an array; of a function Declaration.mark. A pointer to a member has something here. */
    struct Modifiers modifiers;         /* 7h */
    void far *extra;                    /* Bh: the parameters, or the text that a pointer is based on */
    DECLARATOR inner;                   /* Fh: the part closer to the name */
#ifdef BCC
    TYPE owner;                         /* 13h: of a pointer to a member, the class */
#define w13 owner
#else
    long w13;
#endif
    int this_qualifiers;                /* 17h: of a pointer to a member function */
};

/* what a declarator says about the name */
struct Declaration {
    byte distance;                      /* 0h: DIST_FAR, DIST_NEAR or 0 */
    byte convention;                    /* 1h: CONV_... */
    char w2[2];
    NAME name;                          /* 4h: 0 when there is none */
    int line, file;                     /* 8h: where the name stands */
    unsigned long position;             /* Ch */
    byte param_list;                    /* 10h: PARAMS_..., of the parameter list read last */
    TYPE qualifier;                     /* 11h: what stands before :: */
    byte name_kind;                     /* 15h: NAME_... */
    TYPE conversion_type;               /* 16h: of an operator for a type */
    int this_qualifiers;                /* 1Ah: const and volatile after the parameters of a member function */
    byte mark;                          /* 1Ch: of the parameter list; CPP never sets it */
    char w1D;
};

/* Declaration.name_kind */
#define NAME_ORDINARY    0
#define NAME_OPERATOR    1
#define NAME_CONVERSION  2              /* the operator for a type */
#define NAME_CONSTRUCTOR 3

/* Declaration.param_list */
enum ParamList {
    PARAMS_WRONG,
    PARAMS_PROTOTYPE,
    PARAMS_NONE,                        /* () or only names */
    PARAMS_ELLIPSIS
};

#ifndef CDECLR_C     /* defined in CDECLR.C */
extern struct Declaration DECLARATION;  /* this is filled in while a declarator is read */
extern struct Declaration LAST_DECLARATION;     /* and copied to here */
#endif

/* CDECLR.C */
void far pascal INIT_DECLARATIONS(void);
void far pascal FREE_DECLARATIONS(void);
TYPE far pascal BIND_DECLARATOR(DECLARATOR declarator, TYPE type);
#define IN_NEW          3               /* a context: the type after new, where the first array can have any size */
#define IN_NEW_BARE     4               /* the same without parentheses */
#ifdef BCC
#define IN_CONVERSION   5               /* the type after operator */
#define AFTER_CONVERSION 6              /* what follows that type */
DECLARATOR far pascal PARSE_CONVERSION_PARAMETERS(void);
TYPE far pascal PARSE_TEMPLATE_PARAMETER(TYPE type, NAME _ss *name);
#endif
DECLARATOR far pascal PARSE_DECLARATOR(int names_allowed, byte context);
DECLARATOR far pascal PARSE_ABSTRACT_DECLARATOR(byte context);
DECLARATOR far pascal PARSE_TYPE_NAME_DECLARATOR(void);
#endif
