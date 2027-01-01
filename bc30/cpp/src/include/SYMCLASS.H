/* SYMCLASS.H: where a symbol is stored (Symbol.storage) */
#ifndef SYMCLASS_H
#define SYMCLASS_H
#define SC_GLOBAL       1
#define SC_EXTERN       2
#define SC_STATIC       3
#define SC_BLOCK_STATIC 4
#define SC_AUTO         5
#define SC_PARAM        6
#define SC_PSEUDO_REG   7
#define SC_TYPEDEF      8
#define SC_KNOWN_CONST   9
#define SC_INTRINSIC    10
#define SC_TAG          11              /* of a struct, union, class or enum */
#define SC_DECL_REGISTER 13             /* the word register, before there is a symbol */
#define SC_MEMBER       14
#define SC_ENUM_CONST     15
#define SC_LABEL        16              /* of a statement */
#define SC_ALIAS        17              /* C++, probably: a member that a class gives other access; next is the member itself */
#define SC_TEMPLATE     18
#define SC_TEMPLATE_VALUE 19            /* an argument of a template that is a value */
#define SC_INLINE       20              /* the word inline */
#endif
