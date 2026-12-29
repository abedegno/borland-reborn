/* E5.H: package E5: expressions of Pascal. TD.H, E1.H, A2.H, A4.H, E8.H, E3.H, E2.H and E4.H come first

   ovr135 PASPARSE.C, ovr136 PASPARTS.C, ovr137 PASFUNC.C */

/* ---- tokenOperator for a TK_KEYWORD of Pascal: the names of types, and three more */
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
#define PK_PCHAR	0x0B
#define PK_NIL		0x0C
#define PK_BOOLEAN	0x0D
#define PK_STRING	0x0E
#define PK_SIZEOF	0x0F

/* the numbers of Pascal's types, which every table has */
#define TYPE_REAL	0x11
#define TYPE_BOOLEAN	0x12
#define TYPE_COMP	0x15

/* ---- PASPARSE.C (ovr135) */
int far pascalTypeNamed(void);			/* the type that is named at textAt, or UNKNOWN_TYPE */
int far pascal farPointerType(int type);	/* the type of a far pointer to TYPE */
char far pascalExpression(void);		/* or an assignment, up to a token that does not belong to it */
char far readPascalOperand(void);		/* a constant, a name, a function, a cast or an expression in brackets */
int far scanPascalToken(void);			/* the nextToken() of Pascal. It also gives the TK_ */
tokenReader far tokenReaderOfPascal(void);	/* scanPascalToken() */
char far pascal wholePascalTree(char *text);	/* the top of the tree */

/* ---- PASPARTS.C (ovr136) */
char far pascal callArguments(char function);	/* behind the ( of a call. Gives the NK_CALL */
void far pascal constantSet(node *p);		/* behind a [ */
void far pascal checkAssignment(char target, char *number);	/* puts a cast above node *NUMBER when node TARGET needs it */
int far pascal readTypeName(int *type);		/* 0 when the token is not the name of a type */
extern char inSetConstant;			/* 979Ah: a dot does not belong to a number: 1..5 */
extern char *setBits;				/* 8536h: the 32 bytes of the set that is being read */

/* ---- PASFUNC.C (ovr137) */
long far freeMemory(void);			/* MemAvail */
long far largestFreeBlock(void);		/* MaxAvail */
int far pascal isInRange(int type, long n);	/* 1 when N is a value of TYPE */
void far pascal stepValue(node *p, int op);	/* Succ and Pred: OP_SUCC, OP_PRED */

/* ---- texts of DGROUP that several files use */
extern char modText[];				/* 587Ah: "mod" */
extern char wordText[], byteText[], shortintText[], integerText[], longintText[];	/* 5ABEh, 5AC3h, 5AC8h, 5AD1h, 5AD9h */
extern char singleText[], realText[], compText[], extendedText[];	/* 5AE1h, 5AE8h, 5AEDh, 5AF2h */
extern char booleanText[];			/* 5B29h */
extern char unequalText[], assignText[];	/* 5B33h: "<>", 5B36h: ":=" */
extern char atText[], nilText[];		/* 5BBCh: "@", 5BBEh */
/* F2.H has these, too */
extern char notText[], divText[], andText[], shlText[], shrText[], orText[], xorText[], inText[];	/* 587Eh to 5899h */
