/* DEBUGEXP.H: what the compiler in the IDE uses for an expression of the debugger (Inspect, Evaluate, Watch): COMPILER_USE is
   USE_EXPRESSION then. Only the IDE has this. Names with (probably) are guesses from the use. */
#ifndef DEBUGEXP_H
#define DEBUGEXP_H
#include "INPUT.H"

#ifdef IDE
extern int DEBUG_STATE;                 /* of the program that is being debugged */
extern byte DEBUG_LANGUAGE;             /* of that program: 1 C++ */
#define DEBUG_STOPPED   2               /* it has begun, and waits */
extern unsigned DEBUG_DS;               /* its register DS */

void far *far pascal EXPRESSION_ALLOC(unsigned size);   /* in MEMORY.C: cleared, and given back when the debugger has its value */

/* nodes for names of the program that is being debugged, 0 when it has no such name. What the names say is from version 2.0. */
EXPR far pascal MAKE_DEBUG_NAME_NODE(NAME name, TYPE owner, int global);        /* name, owner::name or ::name */
EXPR far pascal MAKE_MODULE_NAME_NODE(char far *module, NAME name);             /* .module.name */
EXPR far pascal MAKE_FUNCTION_LOCAL_NODE(EXPR function, NAME name);             /* function.name: one of its variables */
EXPR far pascal FIND_DEBUG_STATIC(NAME name, TYPE type);                /* (type) name, for a static one */
EXPR far pascal SELECT_DEBUG_MEMBER(EXPR pointer, NAME name);           /* pointer->name */
EXPR far pascal FIND_MEMBER_POINTER_FUNCTION(EXPR object, EXPR pointer);        /* object->*pointer */

EXPR far pascal SELECT_DEBUG_CLASS_MEMBER(EXPR pointer, NAME name, TYPE qualifier, int unchecked);      /* the same in C++ */
EXPR far pascal SELECT_MEMBER_BY_POINTER(EXPR pointer, EXPR member);    /* object->*member with virtual bases */
void far pascal PARSE_DEBUG_QUALIFIED_NAME(int global);                 /* as PARSE_QUALIFIED_NAME */

#define MSG_NO_NEW_AND_DELETE   0xC3
#define MSG_NO_PROGRAM_RUNNING  0xBF    /* (probably) */
#endif
#endif
