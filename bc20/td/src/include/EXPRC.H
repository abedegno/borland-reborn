/* EXPRC.H: expressions of C and C++ (CPARSE.C, and CCASTS.C).

   Each level of the grammar is a function that finds its first token in currentKind, leaves the token behind it there, and
   gives the number of its node. An error does not stop it at once: noteMistakeOnce() keeps the number of the message, and
   the loops look at expressionError. */
#ifndef EXPRC_H
#define EXPRC_H

#include "EXPR.H"

/* operatorOfToken for a keyword of C */
#define CK_CHAR		0
#define CK_INT		1
#define CK_SHORT	2
#define CK_LONG		3
#define CK_FLOAT	4
#define CK_DOUBLE	5
#define CK_UNSIGNED	6
#define CK_NEAR		7
#define CK_FAR		8
#define CK_HUGE		9
#define CK_STRUCT	0x0A
#define CK_UNION	0x0B
#define CK_CLASS	0x0C
#define CK_ENUM		0x0D
#define CK_SIZEOF	0x0E
#define CK_VOID		0x0F
#define CK_SIGNED	0x10

/* ---- node.op of a call and of its arguments. Pascal has PASCAL_CALL for the call; callNode() only asks
   whether it is that */
#define CALL_OP		1

/* ---- CPARSE.C */
tokenReader far cTokenReader(void);		/* scanCToken() */
char far pascal parseC(char *text);		/* the top of the tree */
int far typeInC(void);				/* the type that is named at exprText, or UNKNOWN_TYPE */
#ifdef TD286
static		/* match: CCASTS.C is in this module there, and the calls before the function know that */
#endif
char far readCExpression(void);			/* with its assignments, up to a token that does not belong to it */
#ifndef TDW			/* match: without it the calls know that the function is in the same segment */
int far scanCToken(void);			/* the next token: its TK_ */
#endif
int far pascal integerTypeForSize(int size, int isUnsigned);	/* only bit 0 of the second one counts */

/* ---- CCASTS.C */
void far pascal convertAssigned(char target, char *number);	/* puts a cast above node NUMBER when node TARGET needs it */
void far pascal chooseReference(typeBuffer *t, int kind);	/* chooseModel() for a reference */
void far pascal readCType(int *type);				/* the type in the brackets of a cast; the ( is the current token */
int far pascal globalName(node *p);				/* the token is a name behind ::. Gives its type */
char far pascal readArguments(char function);			/* behind the ( of a call. Gives the NK_CALL */
char far pascal copyTree(char number);

#endif
