/* EXPR.H: expressions: MEMBNODE.C, CASTS.C, EVALUATE.C, EXPRTEXT.C, OPERATE.C,
   CALLNODE.C, EVALNODE.C, and PARSER.C, which the parsers share.

   Each language has its own parser (EXPRC.H, EXPRPAS.H, EXPRASM.H). It gets its tokens with nextToken() and builds a tree out
   of the nodes of nodeList; evaluateTree() then works the tree out, and each node gets its value in its own place. */
#ifndef EXPR_H
#define EXPR_H

#include "TDWNAMES.H"
#include "VALUETXT.H"
#include "CLASSES.H"

typedef int (far *tokenReader)(void);			/* gives a TK_ */

/* ---- a node of the tree, and so the value of an operand too */
typedef struct {
	char kind;			/* NK_ */
	int flags;			/* NF_ */
	unsigned char op;		/* OP_; of NF_REGISTER the number of the register */
	int type;			/* or UNKNOWN_TYPE */
	int scope;			/* the function whose frame `at' counts from; 0 for none, -1 for the current BP */
	address at;			/* where it is */
	union {
		long n;
		unsigned long u;
		int i[5];
		unsigned w[5];
		char c[10];
		address at;		/* a pointer */
		void far *pointer;
		char *space;		/* with NF_LONG_VALUE: where it lies */
		extended real;
		unsigned long bits[2];	/* of a bit field: the value, and its mask */
	} v;				/* what it is */
	char left, right;		/* numbers of nodes, or NO_NODE */
} node;
#define NO_NODE		-1
#define NODES		48
#ifdef TD286
/* match: the names on the right are those that the linker sees, here and in other headers. Turbo C 2.01 puts the variables of a
   module in the order of a hash of their names, another one than that of the other programs' compiler */
#define tokenNumber	parsedConstant
#define tokenLength	tokenLengthFound
#define frameAddress	framePlace
#define unitsFirst	tryUnits
#define changesForbidden	noChanges
#define operatorOfToken	operatorCode
#define localsOfFrame	scopeOfFrame
#define lineOfEvaluation	visiblePlace
#define currentKind	typeOfToken
#define treeSize	sizeOfNodes
#define nextToken	scanOneToken
#define tokenIsScope	expectMember
#endif
#define operatorFlags	lastOperation	/* match: the linker's name; see makeNode */
/* match: the variables of 3.0's PARSER.C show that they were declared in this order */
extern node nodeList[NODES];
extern char treeSize;			/* the next free one. evaluateAs() leaves here which node has the result */
extern char changesForbidden;	/* nothing may be assigned and no function called */

/* node.kind: what evaluateNode() does with it */
#define NK_OPERAND	0
#define NK_OPERATOR	1		/* left and right; only one of them for operators with one operand */
#define NK_CALL		2
#define NK_CAST		3
#define NK_RETYPE	4		/* takes over the node on the right with another type */
#define NK_CONDITION	5		/* ? : */
#define NK_CHECK	6		/* the range of a type (inferred) */
#define NK_DONE		7		/* it is a value now */

/* node.flags. resolveSymbol() sets the first ones: they are its VF_ */
#define NF_MEMORY	1		/* it is at `at' in the program and can be changed */
#define NF_REGISTER	2		/* it is a register */
#define NF_BITS		4		/* a bit field, v.bits[1] is the mask */
#define NF_UNKNOWN	8
#define NF_UNSCALED	0x10		/* a pointer to which bytes are added, not elements */
#define NF_BY_ADDRESS	0x20
#define NF_OWN		0x40		/* `at' is in the debugger's own memory */
#define NF_COPROCESSOR	0x80		/* a register of the coprocessor; or Turbo Pascal's MemAvail or MaxAvail: OP is their FN_ */
#define NF_LONG_VALUE	0x100		/* the value lies in nodes that were taken for it */
#define NF_VIRTUAL	0x200
#define NF_MEMBER	0x400		/* a member of the object that a member function works on */
#define NF_FUNCTION	0x800		/* a member that is not in the object */
#define NF_STATIC	0x1000		/* a static member function: it gets no object */
#define NF_SPECIAL	0x2000		/* a constructor or destructor */
#define NF_STATIC_DATA	0x4000

/* operators: node.op and operatorOfToken. They are the places in the tables of the languages (the parsers have the tables) */
#define OP_ASSIGN	0
#define OP_ADD		1
#define OP_SUBTRACT	2
#define OP_MULTIPLY	3		/* also: what a pointer points to */
#define OP_DIVIDE	4
#define OP_REMAINDER	5
#define OP_DIV		6		/* Pascal's, of integers */
#define OP_POINT	8		/* Pascal's ^ */
#define OP_ARROW	9
#define OP_DOT		0x0A
#define OP_OPEN		0x0B		/* ( */
#define OP_CLOSE	0x0C
#define OP_INDEX	0x0D		/* [ */
#define OP_INDEX_END	0x0E
#define OP_COLON	0x0F		/* segment:offset */
#define OP_COMMA	0x10
#define OP_MODULE	0x11		/* # */
#define OP_LOGICAL_OR	0x12
#define OP_LOGICAL_AND	0x13
#define OP_UNEQUAL	0x14
#define OP_EQUAL	0x15
#define OP_NOT_LESS	0x16
#define OP_NOT_GREATER	0x17
#define OP_LESS		0x18
#define OP_GREATER	0x19
#define OP_QUESTION	0x1A
#define OP_ELSE		0x1B		/* the : of ? : */
#define OP_AND		0x1C		/* also: the address of */
#define OP_ADDRESS	0x1D		/* Pascal's @@ */
#define OP_COMPLEMENT	0x1E
#define OP_XOR		0x1F
#define OP_OR		0x20
#define OP_NOT		0x21
#define OP_SHIFT_LEFT	0x22
#define OP_SHIFT_RIGHT	0x23
#define OP_INCREMENT	0x24
#define OP_DECREMENT	0x25
#define OP_SIZEOF	0x30
#define OP_IN		0x31
#define OP_EQV		0x32		/* BASIC's */
#define OP_IMP		0x33
#define OP_HI		0x34		/* Pascal's functions */
#define OP_LO		0x35
#define OP_SEG		0x36
#define OP_OFS		0x37
#define OP_LENGTH	0x38
#define OP_SWAP		0x39
#define OP_ABS		0x3A
#define OP_SUCC		0x3B
#define OP_PRED		0x3C
#define OP_ROUND	0x3D
#define OP_TRUNC	0x3E
#define OP_SCOPE	0x3F		/* :: */
#define OP_THROUGH	0x40		/* the debugger's own: to a virtual parent, whose offset is a word in the object */
#define OP_NONE		0xFF

/* ---- the token that nextToken() has read */
extern char *exprText;		/* behind it */
extern int tokenLength;
extern char nameOfToken[];		/* a name */
#ifdef BC30
extern char *setBits;		/* also in EXPRPAS.H */
#endif
extern union tokenValues {
	long n;
	unsigned long u;
	unsigned w[5];
	extended real;			/* with TK_REAL */
} tokenNumber;
extern char *textOfStart;
extern int operatorOfToken;
extern int currentKind;
#define TK_CHARACTER	0
#define TK_INTEGER	1
#define TK_LONG		2
#define TK_REAL		3
#define TK_NAME		4
#define TK_STRING	5
#define TK_OPERATOR	6
#define TK_KEYWORD	7		/* operatorOfToken is its place in the list of keywords of the language */
#define TK_REGISTER	8		/* operatorOfToken is its place in pseudoRegisters */
#define TK_END		9
extern char operatorFlags;	/* OF_ of operatorOfToken */

/* where names are looked up */
extern address evalAddress;
extern unsigned frameAddress;	/* the BP of the function whose frame was looked for last, or 0 */
extern int localsOfFrame;	/* and the function */
extern char commaIsOperator;	/* tokens for textToBytes(): a comma only stands between them */
extern char unitsFirst;		/* while a name may be a module's (inferred) */
#ifdef BC30
#ifdef PROFILER
extern int parserTypes[];	/* only one word, and nothing is ever in it: see ROUTCNT.C */
#else
extern typeBuffer parserTypes[];	/* types that no symbol table has: the parsers make them, for casts and pointers */
#endif
#endif
extern char tokenIsScope;	/* the next token may be the :: behind a class */
extern sourcePlace lineOfEvaluation;	/* the line of evalAddress */
extern tokenReader nextToken;	/* of the language */
extern char *activeNode;	/* number of the last operand of the parser that is at work */
typedef struct {		/* to try something and go back */
	char *text;
	int error;
	char nodeCount;
} parserMark;

/* ---- how the tree is worked out */
extern char onlyParse;		/* names and types are wanted, no values */
extern typeBuffer *nextOwnType;	/* in parserTypes */
#define OWN_TYPES	16
#ifdef TD286
/* match: the names on the right are those that the linker sees. Turbo C 2.01 puts the variables of a module in the order of a
   hash of their names */
#define postIncrement	stepToFollow
#define pendingNode	pendingOperand
#define pendingFlags	flagsOfStep
#endif
#if !defined(TDW) || defined(PROFILER)	/* static in TDW.EXE */
extern char skipDepth;		/* how many operators are being worked out */
#endif
#if !defined(TDW) || defined(PROFILER)	/* static in TDW.EXE */
extern char postIncrement;	/* 1 or -1 for a ++ or -- behind an operand, or 0 */
#endif
#if !defined(TDW) || defined(PROFILER)	/* static in TDW.EXE */
extern address currentObject;	/* the object whose member was named last */
#endif
#ifdef BC30
extern char newPointer;		/* the pointer behind .* is a TID_MEMBER_POINTER, and not a TID_TO_MEMBER */
#endif
#if !defined(TDW) || defined(PROFILER)	/* static in TDW.EXE */
extern int currentClass;
#endif
extern char everywhere;		/* names are looked for in all scopes */

#define SET_BYTES	32		/* the room for a value of Pascal: a set, */
#define STRING_BYTES	256		/* and a string with its length */

#define COUNT(table)		(sizeof(table) / sizeof(table[0]))
typedef char (near *level)(void);

/* what an operator with two operands works on (OPERATE.C) */
#define WITH_REALS	1
#define WITH_POINTERS	2
#define WITH_OFFSET	4		/* a pointer and a number */
#define WITH_INTEGERS	8
#define WITH_SET	0x10
#define WITH_CHOICES	0x20

#ifdef PROFILER				/* ADDRTEXT.C has these two under other names, which fit the order there */
#define expressionError	placeError
#define nameIsAmbiguous	foundTwoNames
#else
#define nameIsAmbiguous	twoSymbolsFit
#endif
/* match: the names on the right are those that the linker sees. It puts the functions of an overlay in the order of a hash of
   their names, and no better name fits into it */
#define makeNode		useNextEntry
#define loadNodeValue		loadNodeHere
#define nodeIsTrue		nodeTrueHere
#define isUnsignedType		unsignedTypeHere
#define integerTypeOfKind	typeNumberByKindHere
#define takeRoomFor		getRoomIn
#define takeRoomForKind		takeSpaceBy
#define appendHexDigit		addNextHex
#define appendOctalDigit	shiftBase8
#define appendBinaryDigit	addBinary
#define findExactText		lookTextCase
#define findTextIgnoringCase	findSpellingIgnoring
#define useRegister		useCpuSymbol
#define followReference		followReferred
#define storeReal		storeFrom
#define readMemoryOrRegisters	copyDataOut
#define writeMemoryOrRegisters	changeMemoryAt
extern int expressionError;			/* the number of a message, or one of these */
#define NO_ERROR	-1
#define ERROR_SILENT	-2			/* it stops without a message (inferred: the messages skip it) */

/* ---- numbers of messages in errors (MESSAGES.H), for expressionError */
#define ERROR_NO_MEMORY		0x10
#define ERROR_STRING		BY_VERSION(0x29, 0x25)	/* "Unterminated string" */
#define ERROR_CHARACTER		BY_VERSION(0x2A, 0x26)
#define ERROR_UNKNOWN		BY_VERSION(0x2B, 0x27)	/* "Unknown character" */
#define ERROR_NOT_IN_MEMORY	BY_VERSION(0x2C, 0x28)
#define ERROR_TOO_COMPLEX	BY_VERSION(0x2D, 0x29)
#define ERROR_NOT_FOUND		BY_VERSION(0x2E, 0x2A)
#ifdef BC30
#define ERROR_NOT_AVAILABLE	0x2B			/* "Variable not available": optimized code has it nowhere now */
#endif
#define ERROR_NO_TYPE		BY_VERSION(0x2F, 0x2C)
#define ERROR_END		BY_VERSION(0x30, 0x2D)	/* "Unexpected end of line" */
#define ERROR_KEYWORD		BY_VERSION(0x31, 0x2E)
#define ERROR_NO_CLOSE		BY_VERSION(0x32, 0x2F)	/* "')' expected" */
#define ERROR_NO_SYMBOL		BY_VERSION(0x33, 0x30)
#define ERROR_ARGUMENTS		BY_VERSION(0x34, 0x31)
#define ERROR_NOT_FUNCTION	BY_VERSION(0x35, 0x32)
#define ERROR_PARAMETER		BY_VERSION(0x36, 0x33)

/* "Invalid operator/data combination", with a help text for each kind of operand */
#define ERROR_COMBINATION	BY_VERSION(0x37, 0x34)
#define ERROR_WITH_INTEGER	BY_VERSION(0x40, 0x3D)
#define ERROR_WITH_REAL		BY_VERSION(0x41, 0x3E)
#define ERROR_WITH_ARRAY	BY_VERSION(0x42, 0x3F)
#define ERROR_WITH_POINTER	BY_VERSION(0x43, 0x40)
#define ERROR_WITH_STRUCT	BY_VERSION(0x44, 0x41)
#define ERROR_WITH_SET		BY_VERSION(0x45, 0x42)
#define ERROR_NO_INDEX_END	BY_VERSION(0x38, 0x35)	/* "']' expected" */
#define ERROR_NOT_STRUCT	BY_VERSION(0x39, 0x36)	/* on the left side of a . */
#define ERROR_NOT_MEMBER	BY_VERSION(0x3A, 0x37)
#define ERROR_NO_STRUCT		BY_VERSION(0x3B, 0x38)	/* a tag that is not known */
#define ERROR_CAST		BY_VERSION(0x3C, 0x39)
#define ERROR_NO_COLON		BY_VERSION(0x3D, 0x3A)	/* behind a ? */
#define ERROR_EXTRA		BY_VERSION(0x3E, 0x3B)	/* something follows the expression */
#define ERROR_SYNTAX		BY_VERSION(0x3F, 0x3C)
#define ERROR_DIVIDE		BY_VERSION(0x46, 0x43)
#define ERROR_OPERAND		BY_VERSION(0x47, 0x44)
#define ERROR_NO_FRAME		BY_VERSION(0x48, 0x45)
#define ERROR_NO_START		BY_VERSION(0x49, 0x46)	/* the program has not got as far as main() */
#define ERROR_AMBIGUOUS		BY_VERSION(0x4A, 0x47)
#define ERROR_RANGE		BY_VERSION(0x4B, 0x48)
#define ERROR_CHANGES		BY_VERSION(0x4C, 0x49)	/* "Expression with side effects not permitted" */
#define ERROR_CALL		BY_VERSION(0x4D, 0x4A)
#define ERROR_CONSTRUCTOR	BY_VERSION(0x4E, 0x4B)
#define ERROR_FORMAT		BY_VERSION(0x4F, 0x4C)
#define ERROR_INVALID_VALUE	BY_VERSION(0x50, 0x4D)

/* ---- EVALNODE.C */
void far pascal evaluateTree(char number);
#ifdef TD286
static		/* match: its callers are all in one module there, and the calls before the function know that */
#endif
void far pascal evaluateNode(char number);

/* ---- MEMBNODE.C */
void far pascal memberNode(unsigned offset, int classType, int type, int scope, unsigned mask, char bits);
void far putStepNode(int step);
int far pascal memberName(int class, unsigned *offset, unsigned *mask, char *bits);
int far pascal makePointerTo(int type, int isFar);
char far pascal derefPointer(node *p, char number);
int far pascal isPointerToFunction(int type);

/* ---- PARSER.C. match: from 3.0 on the entries have the order in which the functions are declared. Before, three pairs of
   names have the same hash, and the linker keeps their order: nameIsAmbiguous() before loadNodeValue(), and the two under #ifndef */
#ifndef BC30
int far pascal integerTypeOfKind(int kind);		/* before findExactText() */
int far pascal isUnsignedType(int type);		/* before makeNode() */
#endif
int far registerName(void);
void far pascal storeReal(extended *from, void *to, int kind);
void far pascal writeMemoryOrRegisters(void *from, address *to, int inDebugger, int size);
#ifdef PROFILER
void far foundTwoNames(void);
#else
int far nameIsAmbiguous(void);
#endif
void far pascal noteMistakeOnce(int error);	/* only the first one stays, unless it is ERROR_SILENT */
#ifdef BC30
void far pascal notemistakeOnce(int error);	/* match: the same; PARSER.C spells it so */
#endif
char far pascal translateWholeTree(char *text);
int far pascal nodeIsTrue(node *p);
int far pascal makeNode(char kind, char op, int type, int left, int right, int scope);
int far pascal followPointer(node *p);
void far pascal useVoidPointer(node *p);
int far pascal addType(typeBuffer *t);
void far pascal useRegister(node *p, int number);
int far programModelType(void);			/* DATA_, where evalAddress is */
void far pascal chooseModel(typeBuffer *t, int kind);
int far pascal takeAddressOfOperand(node *p, int type);
int far pascal findTextIgnoringCase(char **list, char *text);
void far noteContext(void);
void far wrongOperandType(void);
int far pascal makesComparisonResult(int op);
void far syntaxError(void);
int far pascal isOneOf(int n, int *list, int count);
void far pascal getReal(char *text);
int far pascal appendHexDigit(unsigned char *n, char digit);
int far pascal isOctalValue(char digit);
int far pascal appendOctalDigit(unsigned char *n, char digit);
int far pascal appendBinaryDigit(unsigned char *n, char digit);
int far pascal readNameOrLineOperand(tokenReader next, int number);
typedef struct {
	char *text;
	char flags;			/* OF_ */
} operatorEntry;
#define OF_ASSIGN	1
#define OF_UNARY	2
#define OF_POSTFIX	4
int far pascal recognizeNextOperator(operatorEntry *table, int count);
void far pascal holdParserPlace(parserMark *mark);
void far pascal rewindParser(parserMark *mark);
char far pascal parseSegmentedValue(tokenReader next, char (far *operand)(void));
int far pascal findExactText(char **list, char *text);
void far pascal promoteSignedKind(int *kind);
int far pascal integerTypeOfKind(int kind);
int far pascal isUnsignedType(int type);
void far pascal adaptCase(char *name);
void far pascal takeRoomFor(node *p, unsigned size);
void far pascal takeRoomForKind(node *p, int kind);
int far pascal isSubroutine(int kind);
char far pascal followReference(char number);
void far pascal setMemberFlags(node *p, char bits);
int far isHandleCast(char *name);
void far pascal readMemoryOrRegisters(void *to, address *from, int inDebugger, int size);
void far pascal loadNodeValue(node *p, int convert);

extern char registerPlaces[], *pseudoRegisters[];	/* by number: offsets in regsOfDebuggee, and _AX and so on */
#define FIRST_WORD_REGISTER	2			/* the numbers: IP, flags, 8 words, 8 bytes, 6 segments, 2 none, 8 longs */
#define FIRST_BYTE_REGISTER	10
#define LAST_BYTE_REGISTER	17
#define FIRST_SEGMENT_REGISTER	18
#define FIRST_LONG_REGISTER	26
#if defined(BC30) && !defined(TD286)
#ifndef TDW
#define VALUES_WITH_CASTS				/* readMemoryOrRegisters() and loadNodeValue() are in CASTS.C's second overlay */
extern char registerPairs[];
#endif
#endif
extern int arithmeticOperators[4], logicalOperators[2];	/* for isOneOf() */
extern char dotWillDo;					/* a name may begin with a dot (ASMPARSE.C) */
extern char usuallyDecimal;				/* a number without a base letter is decimal, not hexadecimal: EXPRASM.H */

/* ---- EVALUATE.C. What gives a `where' gives an AT_ of VALUETXT.H, or AT_NOWHERE */
int far pascal testIsTrue(node *from, char count, typeBuffer *types, char typeCount);	/* works out a kept expression: is it true? */
int far pascal parseTypedAddressOrValue(char **text, address *to, int what, int *scope);
#define A_NUMBER	0		/* what it is to find */
#define AN_ADDRESS	1
#define A_PLACE		2		/* an address, or a place that is not in the program's memory, such as a register */
int far pascal valueAtPlace(char *text, address *context, address *to, int *type, unsigned *mask, char report);
void far lookInVisibleOnly(void);
void far lookEverywhere(void);
void far pascal placeOfResult(address *at, int *type, int *own, unsigned *mask);
char * far pascal askForValue(message TEXT_FAR *title, list **history, int *type, address *to, char *where);
char * far lastComma(char *text);
void far pascal narrowReal(char number);
void far forgetFrameAddress(void);
void far pascal runCompiledExpression(node *from, char count, typeBuffer *types, char typeCount);
int far tellError(void);

/* ---- CASTS.C */
int far pascal castOffset(int to, int from, int *offset);
void far pascal castValue(char number);
void far pascal addFrame(node *p);
void far pascal compareLongs(node *a, node *b, int op, char isUnsigned);
int far pascal bothKnownTypes(int a, int b);
void far pascal widenValue(node *p);
void far pascal realValue(node *p);

/* ---- EXPRTEXT.C. What gives an error gives the number of its message, or NO_ERROR */
int far pascal savedAsString(node *from, char count, typeBuffer *types, char typeCount, char *to, char *format);
node * far pascal keepExpression(char *text, char *count, typeBuffer **types, char *typeCount, address *context);
int far pascal evaluateText(char *text, int complete);
#define RESULT_IS_VARIABLE	2	/* what it gives then */
int far pascal assignValueText(address *at, int type, char *text, int registerNumber, unsigned mask);
int far pascal evaluateAs(char *text, char *to, char inWindow);
int far pascal textToBytes(char *text);	/* also in ASK.H */
int far pascal typeNamed(char *text);
#ifdef BC30
#ifndef TD286
#if !defined(TDW) || defined(PROFILER)	/* static in TDW.EXE */
extern char keepAddress;		/* of a name without a type: gives its address, not an int. It is EXPRTEXT.C's, as the order in memory shows */
#endif
#endif
#if !defined(TDW) || defined(PROFILER)	/* static in TDW.EXE */
extern char resultBuffer[];		/* match: declared here for the order in memory; only EXPRTEXT.C uses it */
#endif
#endif
extern message shownResult;		/* for the Evaluate dialog: the result as a message */
extern char caretIsControl;		/* ^ begins a control character, as in ^A (PASPARSE.C) */
extern unsigned char integerFormat;	/* how whole numbers are shown, by default 0, 1 or 2 */
#define SHOW_HEX	0x80		/* the same for one value */
#define SHOW_DECIMAL	0x81

/* ---- OPERATE.C */
void far pascal moveSegment(node *p, int count, segmentMove *move);
int far pascal unitForPointer(node *p);			/* how many bytes adding 1 to a pointer is */
int far pascal isMemory(node *p);			/* 0 after a message: it is a value only */
void far pascal arrayToPointer(node *p);
void far pascal doUnaryOperation(char number);
void far pascal loadWordValue(node *p);
void far pascal applyTwoOperands(char number);
void far pascal logicalOperator(int number);
void far pascal applyAssignment(char number);
void far finishPendingSteps(void);
void far pascal postfixOperatorStep(char number);
void far pascal useMemberPointer(char number);

/* ---- CALLNODE.C */
void far pascal putSetBack(node *p, char *from);
void far pascal chooseOperator(char number);
void far pascal checkRange(char number);
void far pascal callNode(char number);

#endif
