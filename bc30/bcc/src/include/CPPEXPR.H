/* CPPEXPR.H: what the expression parser of the compiler uses of the C++ files and of the symbol table (EXPRPARS.C) */
#ifndef CPPEXPR_H
#define CPPEXPR_H

#ifndef EOP_MEMBER_NAME                 /* operators that only the compiler has */
#define EOP_LIST        0x2C            /* arguments: the ones before, and one more */
#define EOP_ARROW       0x38            /* operator->, only when one is looked for */
#define EOP_INDEX       0x39            /* the same for operator[] */
#define EOP_MEMBER_NAME 0x41            /* a member without an object */
#define EOP_BOUND_MEMBER 0x42           /* a member function with its object, not called yet */
#define EOP_OVERLOADED  0x46            /* the name of overloaded functions; EXPROP.H calls it EOP_MEMBER_PTR */
#define EOP_OVERLOADED_MEMBER 0x47      /* the same in a class, without an object */
#endif
#define HAS_ADDRESS_SIGN(node)  (*(int far *) ((node)->w14 + 4))        /* of EOP_OVERLOADED_MEMBER: & stands before it */

/* messages (EXPRPARS.C) */
#define MSG_CALL_NEEDS_PARENTHESIS 0x5E
#define MSG_DESTRUCTOR_IN_CONDITION 0x68
#define MSG_MEMBER_FUNCTION_NOT_CALLED 0xBB
#define MSG_MEMBER_ADDRESS_NEEDS_SCOPE 0xCA
#define MSG_PROTOTYPE_NEEDED 0xD2
#define MSG_MEMBER_EXPECTED 0xD9
#define MSG_ARROW_NEEDS_POINTER 0xE2
#define MSG_DOT_NEEDS_STRUCT 0xE7
#define MSG_THIS_OUTSIDE_MEMBER 0xEC
#define MSG_NOT_A_PUBLIC_BASE 0xF0
#define MSG_MEMBER_POINTER_REQUIRED 0x113
#define MSG_NEAR_MEMBER_FAR_POINTER 0x120
#define MSG_ENUM_ASSIGNED 0x14F
#define MSG_PREFIX_OPERATOR_USED 0x165
#define MSG_NO_DECLARATION 0x171
#define WARN_PRO        6               /* in WARNING_ENABLED */
#define TEXT_SUBSCRIPT  0x13            /* for GET_TEXT */

/* Symbol.flags of functions */
#define SYMF_PASCAL     0x400
#define SYMF_FASTCALL   0x2000
#define STF_NEEDS_COPY  0x20            /* StructType.flags: the class has an operator= or a constructor for copies (probably) */
#define EF_RESULT_OBJECT 0x8000         /* Expr.flags: a call and the temporary object that it has filled */

extern NAME TEMPORARY_NAME, RESULT_NAME;        /* of objects that the compiler makes */

#define NAME_DESTRUCTOR KEYWORDS[TOK_RBRACE]    /* no name of a program can be the same */

#define IS_REFERENCE(type) ((KIND_FLAGS[(type)->kind] & KF_POINTER) && ((type)->attributes & TA_REFERENCE))

/* objects that an expression has made and that have to be destroyed after it, the newest first */
struct Temporary {
    struct Temporary far *next;         /* (probably) */
    TYPE type;
};
extern struct Temporary far *near *TEMPORARIES;         /* the list of the function, or the one outside of functions */

extern SCOPE CURRENT_SCOPE;
extern TYPE IMPLICIT_FUNCTION_TYPE;     /* int f() */
extern int LOOKUP_FAILED;               /* looking for a name ended with an error, which has been reported */
extern int CONVERSION_FAILED;           /* the same for FIND_USER_CONVERSION */
extern int ONLY_CHECKING;               /* not 0: what is read now makes no output */
extern EXPR (far pascal *COMPLETE_HOOK)(EXPR value);    /* called for a value that is used by itself, as in a statement */

/* names */
void far cdecl REPORT_TOKEN_ERROR(int message);
void far cdecl REPORT_NAME_WARNING(int message, NAME name);
SYMBOL far pascal FIND_MEMBER(NAME name, TYPE type);
SYMBOL far pascal DECLARE_SYMBOL(NAME name, SCOPE scope, byte space, int storage, TYPE type, int segment, unsigned flags);
void far pascal PARSE_QUALIFIED_NAME(int global);       /* the result is TOKEN.value.qualified; kind is 0 after an error */
int far pascal PARSE_OPERATOR_NAME(void);               /* the name goes to LAST_DECLARATION */
int far pascal IS_TYPE_IN_PARENTHESES(void);            /* looks ahead: a cast, not the start of an expression */
char near *far pascal SPELL_TYPE(TYPE type, int qualifiers);
char near *far pascal SPELL_EXPR_TYPE(EXPR value);

/* strings that the output gets */
int far pascal STRING_POOL_LENGTH(void);
int far pascal MERGE_DUPLICATE_STRING(int position);    /* gives the position of an equal one, when there is one */

/* expressions in general */
int far pascal HAS_SIDE_EFFECTS(EXPR value);
EXPR far pascal EXPAND_COMPOUND_ASSIGN(EXPR value);     /* x += y becomes x = x + y */
EXPR far pascal DUPLICATE_EXPR(EXPR value);
EXPR far pascal BUILD_FUNCTION_CALL(EXPR function, EXPR arguments);

/* C++: names and overloaded functions */
EXPR far pascal PARSE_CPP_PRIMARY(void);                /* a name, with :: or not, new, delete, operator */
EXPR far pascal BUILD_CPP_CALL(EXPR function, EXPR arguments);
EXPR far pascal RESOLVE_MEMBER_NAME(EXPR name);         /* gives it the object this */
EXPR far pascal RESOLVE_OVERLOADED(TYPE wanted, EXPR name);
EXPR far pascal REPORT_OVERLOADED_USE(EXPR name);
EXPR far pascal MEMBER_ADDRESS(EXPR name);              /* a member pointer constant */
EXPR far pascal MAKE_BOUND_MEMBER(int op, EXPR object, SYMBOL function, long w1A, long w16, int w1E);
EXPR far pascal BUILD_MEMBER_ACCESS(EXPR pointer, NAME name, TYPE qualifier, int unchecked);
EXPR far pascal BUILD_MEMBER_PTR_ACCESS(EXPR pointer, EXPR member);

/* operators of classes; the result is 0 when there is none */
EXPR far pascal TRY_UNARY_OPERATOR(int op, EXPR operand);
EXPR far pascal TRY_BINARY_OPERATOR(int op, EXPR left, EXPR right);

/* conversions of classes */
int far pascal IS_DERIVED_FROM(TYPE derived, TYPE base, int only_once);
int far pascal IS_ACCESSIBLE_BASE(TYPE derived, TYPE base);
EXPR far pascal CONVERT_TO_BASE(EXPR pointer, TYPE base, TYPE wanted, int w8, int w6);
EXPR far pascal CONVERT_ASSIGNED_OBJECT(EXPR to, EXPR value);           /* to the base class that TO is */
SYMBOL far pascal FIND_USER_CONVERSION(TYPE wanted, int kinds, TYPE type, int flags, int w8, int w6);
EXPR far pascal CALL_CONVERSION(EXPR value, SYMBOL function);

/* C++: references, and what has an address */
EXPR far pascal FOLLOW_REFERENCE(EXPR reference);
EXPR far pascal MAKE_VARIABLE_OF_CONSTANT(EXPR constant);               /* the variable behind a const that is used as a number */
int far pascal IS_CPP_LVALUE(EXPR value);                               /* an assignment, and a comma or ?: with lvalues */
EXPR far pascal MAKE_CPP_LVALUE(EXPR value);
void far pascal FORGET_TEMPORARY(SYMBOL symbol);
EXPR far pascal DESTROY_TEMPORARIES(EXPR value, struct Temporary far *older);   /* those that are newer, after the value */
#endif
