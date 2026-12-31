/* EXPRPAS.H: expressions of Pascal (PASPARSE.C) */
#ifndef EXPRPAS_H
#define EXPRPAS_H

#include "EXPR.H"

/* ---- operatorOfToken for a TK_KEYWORD of Pascal: the names of types, and three more */
#define PK_SHORTINT	0
#define PK_BYTE		1
#define PK_INTEGER	2
#define PK_WORD		3
#define PK_LONGINT	4
#define PK_CHAR		5
#define PK_REAL		6
#define PK_SINGLE	7
#define PK_DOUBLE	8
#define PK_COMP		9
#define PK_EXTENDED	0x0A
#ifndef TD286
#define PK_PCHAR	0x0B
#define PK_NIL		0x0C
#define PK_BOOLEAN	0x0D
#define PK_STRING	0x0E
#define PK_SIZEOF	0x0F
#else				/* TD286.EXE knows nothing of Windows, and so not Turbo Pascal's PChar */
#define PK_NIL		0x0B
#define PK_BOOLEAN	0x0C
#define PK_STRING	0x0D
#define PK_SIZEOF	0x0E
#endif

#define PASCAL_CALL	2		/* node.op of a call: callNode() converts the arguments to the types of the parameters */
#define FN_MEMAVAIL	15		/* node.op with NF_COPROCESSOR; the other FN_ are in PASPARSE.C */
#define FN_MAXAVAIL	16

/* ---- PASPARSE.C: the parser */
tokenReader far tokenReaderOfPascal(void);	/* scanPascalToken() */
char far pascal wholePascalTree(char *text);	/* the top of the tree */
int far pascalTypeNamed(void);			/* the type that is named at exprText, or UNKNOWN_TYPE */
char far pascalExpression(void);		/* or an assignment, up to a token that does not belong to it */
#ifndef TDW
int far scanPascalToken(void);			/* match: its place among the entries of 3.0. TDW's compiler makes other calls with it */
#endif
int far pascal farPointerType(int type);	/* the type of a far pointer to TYPE */

/* ---- PASPARSE.C: its parts */
void far pascal checkAssignment(char target, char *number);	/* puts a cast above node *NUMBER when node TARGET needs it */
void far pascal parseConstantSet(node *p);	/* behind a [ */
int far pascal readTypeName(int *type);		/* 0 when the token is not the name of a type */
char far pascal callArguments(char function);	/* behind the ( of a call. Gives the NK_CALL */
#ifdef TD286
#define setBits		bytesForSet		/* match: the linker's name; see EXPR.H */
#endif
extern char *setBits;				/* the 32 bytes of the set that is being read */

/* ---- PASPARSE.C: functions of Turbo Pascal */
long far heapMemoryLeft(void);			/* MemAvail */
long far largestFreeBlock(void);		/* MaxAvail */
int far pascal isInRange(int type, long n);	/* 1 when N is a value of TYPE */
void far pascal stepValue(node *p, int op);	/* Succ and Pred: OP_SUCC, OP_PRED */

#endif
