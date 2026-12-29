/* E4.H: package E4: expressions of C and C++. TD.H, E1.H, A2.H, A4.H, E8.H, E3.H and E2.H come first

   ovr133 CPARSE.C, ovr134 CTYPE.C

   Each level of the grammar is a function that finds its first token in tokenKind, leaves the token behind it there, and
   gives the number of its node. An error does not stop it at once: noteMistakeOnce() keeps the number of the message, and
   the loops look at expressionError. */

/* ---- two more kinds of tokens; the Pascal scanner has them too. They belong to the TK_ of E2.H */
#define TK_KEYWORD	7		/* tokenOperator is its place in the list of keywords */
#define TK_REGISTER	8		/* tokenOperator is its place in pseudoRegisters */

/* tokenOperator for a keyword of C */
#define KW_CHAR		0
#define KW_INT		1
#define KW_SHORT	2
#define KW_LONG		3
#define KW_FLOAT	4
#define KW_DOUBLE	5
#define KW_UNSIGNED	6
#define KW_NEAR		7
#define KW_FAR		8
#define KW_HUGE		9
#define KW_STRUCT	0x0A
#define KW_UNION	0x0B
#define KW_CLASS	0x0C
#define KW_ENUM		0x0D
#define KW_SIZEOF	0x0E
#define KW_VOID		0x0F
#define KW_SIGNED	0x10

/* ---- more numbers of types that every table has. The three real ones are the same as their TID_, but 0Eh is not: the kind
   TID_REAL48 has that number, and the kind of a float is 0Dh */
#define TYPE_LONG	6
#define TYPE_UINT	0x0A
#define TYPE_FLOAT	0x0E
#define TYPE_DOUBLE	0x0F
#define TYPE_LONG_DOUBLE 0x10

/* ---- node.op of a call and of its arguments. callNode() only asks whether it is 2; what 1 stands for is not known */
#define CALL_OP		1

/* ---- more messages for noteMistakeOnce() */
#define ERROR_STRING		0x29	/* "Unterminated string" */
#define ERROR_CHARACTER		0x2A
#define ERROR_UNKNOWN		0x2B	/* "Unknown character" */
#define ERROR_END		0x30	/* "Unexpected end of line" */
#define ERROR_KEYWORD		0x31
#define ERROR_NO_CLOSE		0x32	/* "')' expected" */
#define ERROR_ARGUMENTS		0x34
#define ERROR_NO_INDEX_END	0x38	/* "']' expected" */
#define ERROR_NOT_STRUCT	0x39	/* on the left side of a . */
#define ERROR_NOT_MEMBER	0x3A
#define ERROR_NO_STRUCT		0x3B	/* a tag that is not known */
#define ERROR_NO_COLON		0x3D	/* behind a ? */
#define ERROR_CHANGES		0x4C	/* "Expression with side effects not permitted" */
#define ERROR_CONSTRUCTOR	0x4E

/* ---- CPARSE.C (ovr133) */
char far readCExpression(void);			/* with its assignments, up to a token that does not belong to it */
char far cOperand(void);			/* a constant, a name, a register or an expression in brackets */
int far scanCToken(void);			/* the nextToken() of C. It also gives the TK_ */
char far pascal parseC(char *text);		/* the top of the tree */
tokenReader far cTokenReader(void);		/* scanCToken() */
int far typeInC(void);				/* the type that is named at textAt, or -1 */
int far pascal integerTypeForSize(int size, int isUnsigned);	/* only bit 0 of the second one counts */

/* ---- CTYPE.C (ovr134) */
char far pascal readArguments(char function);	/* behind the ( of a call. Gives the NK_CALL */
char far pascal copyTree(char number);
void far pascal convertAssigned(char target, char *number);	/* puts a cast above node NUMBER when node TARGET needs it */
int far pascal globalName(node *p);		/* the token is a name behind ::. Gives its type */
void far pascal readCType(int *type);		/* the type in the brackets of a cast; the ( is the current token */
void far pascal chooseReference(typeBuffer *t, int kind);	/* chooseModel() for a reference */

/* ---- texts that the languages share: they lie at 5AFBh to 5BBAh */
extern char voidText[], charText[], intText[], longText[];	/* 5AFBh, 5B00h, 5B05h, 5B09h */
extern char nearText[], farWord[];		/* 5B13h, 5B18h: "far"; farText has a blank behind it */
extern char floatText[], doubleText[], sizeofText[];		/* 5B1Ch, 5B22h, 5B6Dh */
extern char notLessText[], notGreaterText[], lessText[], greaterText[];	/* 5B39h, 5B3Ch, 5B41h, 5B43h */
extern char caretText[], slashText[], equalsText[], minusText[];	/* 5B3Fh, 5B51h, 5B53h, 5B57h */
extern char percentText[], exclamationText[];	/* 5BB6h, 5BBAh */
extern char plusText[], colonText[];		/* 5B55h, 5B45h */
