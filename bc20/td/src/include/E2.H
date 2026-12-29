/* E2.H: package E2: expressions. TD.H, E1.H, A2.H, A4.H (after E1.H), E8.H and E3.H come first

   ovr077 PARSER.C, ovr078 MEMBNODE.C, ovr079 CASTS.C, ovr080 EVALUATE.C, ovr081 EXPRTEXT.C, ovr082 OPERATE.C,
   ovr083 FUNCNODE.C, ovr084 EVALNODE.C

   Each language has its own parser (ovr133, ovr135, ovr138). It gets its tokens with nextToken() and builds a tree out
   of nodes[]; evaluateTree() then works the tree out, and each node gets its value in its own place. */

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
extern node nodes[NODES];		/* 80A2h */
extern char nodeCount;			/* 8093h: the next free one. evaluateAs() leaves here which node has the result */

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
#define NF_COPROCESSOR	0x80		/* a register of the coprocessor; or Turbo Pascal's MemAvail or MaxAvail, which OP tells apart */
#define NF_LONG_VALUE	0x100		/* the value lies in nodes that were taken for it */
#define NF_VIRTUAL	0x200
#define NF_MEMBER	0x400		/* a member of the object that a member function works on */
#define NF_FUNCTION	0x800		/* a member that is not in the object */
#define NF_STATIC	0x1000		/* a static member function: it gets no object */
#define NF_SPECIAL	0x2000		/* a constructor or destructor */
#define NF_STATIC_DATA	0x4000

/* operators: node.op and tokenOperator. They are the places in the tables of the languages (seg312 has the ends) */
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
#define OP_THROUGH	0x40		/* the debugger's own: through a pointer to a member */
#define OP_NONE		0xFF

/* ---- the token that nextToken() has read */
extern void (far *nextToken)(void);	/* 8538h: of the language */
extern int tokenKind;			/* 8692h */
#define TK_CHARACTER	0
#define TK_INTEGER	1
#define TK_LONG		2
#define TK_REAL		3
#define TK_NAME		4
#define TK_STRING	5
#define TK_OPERATOR	6
#define TK_END		9
extern int tokenOperator;		/* 858Eh */
extern char tokenText[];		/* 853Ch: a name */
extern int tokenLength;			/* 852Ch */
extern union {
	long n;
	unsigned long u;
	unsigned w[5];
	extended real;			/* with TK_REAL */
} tokenNumber;				/* 8522h */
extern char *tokenStart;		/* 8694h */
extern char *textAt;			/* 8532h: behind it */
extern char readsScope;			/* 852Eh: the next token may be the :: behind a class */
extern char *activeNode;		/* 9798h: number of the last operand of the parser that is at work */
typedef struct {			/* to try something and go back */
	char *text;
	int error;
	char nodeCount;
} parserMark;

/* ---- how the tree is worked out */
extern char onlyParse;			/* 810h: names and types are wanted, no values */
extern char keepAddress;		/* 8696h */
extern typeBuffer *nextOwnType;		/* 814h: in firstTypes */
#define OWN_TYPES	16
#define TID_GLOBAL_HANDLE	0x3E	/* casts to gh2fp and lh2fp: from a handle of Windows to a pointer */
#define TID_LOCAL_HANDLE	0x3F
extern char conditionDepth;		/* 86F0h: how many operators are being worked out */
extern char pendingIncrement;		/* 86F1h: 1 or -1 for a ++ or -- behind an operand, or 0 */
extern char pendingNode;		/* 86F2h: the operand */
extern char pendingFlags;		/* 86F3h: its NF_ */
extern address thisObject;		/* 86F4h: the object whose member was named last */
extern int thisType;			/* 86F8h */
extern address contextAt;		/* 8096h: where names are looked up */

extern char everywhere;			/* 811h: names are looked for in all scopes */
extern int frameScope;			/* 8530h: the function whose frame was looked for last */
extern unsigned frameBase;		/* 80A0h: and its BP, or 0 */
extern char noChanges;			/* 8690h: nothing may be assigned and no function called */

/* ---- numbers of messages in errors (A4.H), for expressionError */
#define ERROR_NOT_IN_MEMORY	0x2C
#define ERROR_TOO_COMPLEX	0x2D
#define ERROR_NO_MEMORY		0x10
#define ERROR_NO_TYPE		0x2F
#define ERROR_NOT_FOUND		0x2E
#define ERROR_NOT_FUNCTION	0x35
#define ERROR_PARAMETER		0x36
#define ERROR_CAST		0x3C
/* "Invalid operator/data combination", with a help text for each kind of operand */
#define ERROR_COMBINATION	0x37
#define ERROR_WITH_INTEGER	0x40
#define ERROR_WITH_REAL		0x41
#define ERROR_WITH_ARRAY	0x42
#define ERROR_WITH_POINTER	0x43
#define ERROR_WITH_STRUCT	0x44
#define ERROR_WITH_SET		0x45
#define ERROR_DIVIDE		0x46
#define ERROR_NO_FRAME		0x48
#define ERROR_NO_SYMBOL		0x33
#define ERROR_EXTRA		0x3E		/* something follows the expression */
#define ERROR_SYNTAX		0x3F
#define ERROR_OPERAND		0x47
#define ERROR_NO_START		0x49		/* the program has not got as far as main() */
#define ERROR_AMBIGUOUS		0x4A
#define ERROR_RANGE		0x4B
#define ERROR_FORMAT		0x4F
#define ERROR_CALL		0x4D

/* ---- EVALNODE.C (ovr084) */
void far pascal evaluateNode(char number);
void far pascal evaluateTree(char number);

/* ---- MEMBNODE.C (ovr078) */
void far pascal memberNode(unsigned offset, int classType, int type, int scope, unsigned mask, char bits);
int far pascal makePointerTo(int type, int isFar);
void far putStepNode(int step);
int far pascal memberName(int class, unsigned *offset, unsigned *mask, char *bits);
char far pascal derefPointer(node *p, char number);
int far pascal isPointerToFunction(int type);

/* ---- PARSER.C (ovr077). The order matters in three pairs of names that are equal for the compiler's sorting:
   twoSymbolsFit() before loadNodeHere(), typeNumberByKindHere() before lookTextCase(), unsignedTypeHere() before
   useNextEntry() */
void far pascal noteMistakeOnce(int error);	/* only the first one stays, unless it is ERROR_SILENT */
void far syntaxError(void);
void far wrongOperandType(void);
int far twoSymbolsFit(void);
void far pascal loadNodeHere(node *p, int convert);
int far pascal addType(typeBuffer *t);
int far pascal typeNumberByKindHere(int kind);
int far pascal lookTextCase(char **list, char *text);
int far pascal unsignedTypeHere(int type);
int far pascal findSpellingIgnoring(char **list, char *text);
int far pascal isOneOf(int n, int *list, int count);
int far pascal nodeTrueHere(node *p);
int far pascal followPointer(node *p);
int far pascal useNextEntry(char kind, char op, int type, int left, int right, int scope);
void far pascal useVoidPointer(node *p);
int far pascal makesComparisonResult(int op);
void far pascal holdParserPlace(parserMark *mark);
void far pascal returnParser(parserMark *mark);
void far pascal getRoomIn(node *p, unsigned size);
void far pascal useCpuSymbol(node *p, int number);
void far pascal takeSpaceBy(node *p, int kind);
int far pascal isSubroutine(int kind);
int far pascal symbolLineNameOperand(void (far *next)(void), int number);
char far pascal followReferred(char number);
int far pascal addNextHex(unsigned char *n, char digit);
int far pascal isOctalValue(char digit);
int far pascal shiftBase8(unsigned char *n, char digit);
int far pascal addBinary(unsigned char *n, char digit);
void far noteContext(void);
char far pascal translateWholeTree(char *text);
void far pascal promoteSignedKind(int *kind);
void far pascal storeFrom(extended *from, void *to, int kind);
char far pascal parseSegmentedValue(void (far *next)(void), char (far *operand)(void));
void far pascal getReal(char *text);
typedef struct {
	char *text;
	char flags;			/* OF_ */
} operatorEntry;
#define OF_ASSIGN	1
#define OF_UNARY	2
#define OF_POSTFIX	4
int far pascal recognizeSignOperator(operatorEntry *table, int count);
int far programModelType(void);			/* 0 near data, 1 far, 2 huge, where contextAt is */
void far pascal chooseModel(typeBuffer *t, int kind);
int far registerName(void);
void far pascal changeMemoryAt(void *from, address *to, int inDebugger, int size);
void far pascal copyDataOut(void *to, address *from, int inDebugger, int size);
int far pascal pointToOperandOf(node *p, int type);
void far pascal adaptCase(char *name);
void far pascal setMemberFlags(node *p, char bits);
int far isHandleCast(char *name);

extern char registerPlaces[], *pseudoRegisters[];	/* 794h, 7B6h: by number: offsets in programRegs, and _AX and so on */
#define FIRST_BYTE_REGISTER	10		/* the numbers: IP, flags, 8 words, 8 bytes, 6 segments, 2 none, 8 longs */
#define LAST_BYTE_REGISTER	17
#define FIRST_SEGMENT_REGISTER	18
#define FIRST_LONG_REGISTER	26
extern int arithmeticOperators[4], logicalOperators[2];		/* 804h, 80Ch: for isOneOf() */
extern char operatorFlags;		/* 8092h: OF_ of tokenOperator */
extern char modulesFirst;		/* 8094h: while a name may be a module's (inferred) */
extern sourcePlace contextPlace;	/* 809Ah: the line of contextAt */
extern char usuallyDecimal;		/* 97A4h: a number without a base letter is decimal, not hexadecimal: E6.H */
extern char wordsAreNames;		/* 97A3h: an instruction is read; no operators in words, and names are not cut */
extern char dotWillDo;			/* 97AAh: ovr138: a name may begin with a dot */

/* ---- EVALUATE.C (ovr080). What gives a `where' gives an AT_ of E8.H, or AT_NOWHERE */
#define AT_NOWHERE	3
char * far pascal askForValue(message far *title, list **history, int *type, address *to, char *where);
void far pascal runCompiledExpression(node *from, char count, typeBuffer *types, char typeCount);
void far lookEverywhere(void);
void far pascal narrowReal(char number);
void far lookInVisibleOnly(void);
void far pascal placeOfResult(address *at, int *type, int *own, unsigned *mask);
char * far lastComma(char *text);
int far pascal parseRange(char **text, address *to, int what, int *scope);
int far tellError(void);
void far resetFrame(void);
int far pascal valueAtPlace(char *text, address *context, address *to, int *type, unsigned *mask, char report);
int far pascal testIsTrue(node *from, char count, typeBuffer *types, char typeCount);	/* works out a kept expression: is it true? */

/* ---- CASTS.C (ovr079) */
void far pascal compareLongs(node *a, node *b, int op, char isUnsigned);
void far pascal addFrame(node *p);
int far pascal bothKnownTypes(int a, int b);
int far pascal castOffset(int to, int from, int *offset);
void far pascal castValue(char number);
void far pascal realValue(node *p);
void far pascal widenValue(node *p);

/* ---- EXPRTEXT.C (ovr081). What gives an error gives the number of its message, or NO_ERROR */
int far pascal savedAsString(node *from, char count, typeBuffer *types, char typeCount, char *to, char *format);
node * far pascal keepExpression(char *text, char *count, typeBuffer **types, char *typeCount, address *context);
int far pascal evaluateText(char *text, int complete);
int far pascal typeNamed(char *text);
int far pascal assignValueText(address *at, int type, char *text, int registerNumber, unsigned mask);
int far pascal evaluateAs(char *text, char *to, char inWindow);
extern message shownResult;		/* 8698h: for the Evaluate dialog: the result as a message */
extern char resultText[];		/* 869Eh: its text */
extern char listOfBytes;		/* 8534h: tokens for textToBytes(): a comma only stands between them */
extern char pascalTokens;		/* 4FDCh: ^ begins a control character, as in ^A (PASPARSE.C) */
extern unsigned char integerFormat;	/* 2D44h: C3.H: how whole numbers are shown, by default 0, 1 or 2 */
#define SHOW_HEX	0x80		/* the same for one value */
#define SHOW_DECIMAL	0x81

/* ---- OPERATE.C (ovr082) */
int far pascal isMemory(node *p);			/* 0 after a message: it is a value only */
void far pascal arrayToPointer(node *p);
int far pascal unitForPointer(node *p);			/* how many bytes adding 1 to a pointer is */
void far finishPendingSteps(void);
#ifdef BA_LOG					/* C2.H: segmentMove */
void far pascal moveSegment(node *p, int count, segmentMove *move);
#endif
void far pascal loadWordValue(node *p);
void far pascal useMemberPointer(char number);
void far pascal logicalOperator(int number);
void far pascal doUnaryOperation(char number);
void far pascal postfixOperatorStep(char number);
void far pascal applyTwoOperands(char number);
void far pascal applyAssignment(char number);

/* ---- FUNCNODE.C (ovr083) */
void far pascal checkRange(char number);
void far pascal callNode(char number);
void far pascal putSetBack(node *p, char *from);
void far pascal chooseOperator(char number);

/* ---- of other packages */
void far * far lockedHandle(int handle, int isLocal);	/* C3.H; in fact the second one is 1 for a global handle */
void far updateCalls(void);				/* lists the active functions anew */
int far pascal scopeOfNames(address *at);		/* where the current window stands; 0 when it has no place */
char * far pascal askExpressionAt(window *w, message far *title, list **history);	/* asks for a text */
long far freeMemory(void);				/* Turbo Pascal's MemAvail (PASFUNC.C) */
long far largestFreeBlock(void);				/* and its MaxAvail */
int far pascal isInRange(int type, long n);		/* 1 when N is a value of TYPE, or its size is not known */
int far pascal inStub(unsigned segment);		/* 1 for an overlay that is not loaded, or its stub (inferred) */
int far isAtStart(void);				/* C1.H: DS is still the PSP */
void far findPlaceOnce(void);				/* C1.H: fills currentPlace */
void far showBreakpoints(void);				/* the windows with breakpoints and lines show the new state */
int far pascal callProgram(address *function, int how, int ownStack);	/* C1.H */
typedef int (far *tokenReader)(void);			/* gives a TK_ */
tokenReader far tokenReaderOfPascal(void);			/* nextToken() of a language, as a function with a value */
tokenReader far assemblerTokenReader(void);
tokenReader far cTokenReader(void);
int far pascalTypeNamed(void);				/* reads the name of a type, up to the end of the text */
int far typeInAssembler(void);
int far typeInC(void);
void far pascal checkAssignment(char target, char *number);	/* the check that a language does before node NUMBER is ... */
void far pascal adaptAsmValue(char target, char *number);	/* ... assigned to node TARGET. It may put another one above it */
void far pascal convertAssigned(char target, char *number);
void far pascal stepValue(node *p, int op);		/* the next or the previous value: OP_SUCC, OP_PRED (inferred) */
int far pascal setTag(int n, int what);			/* after the coprocessor's register N has changed: D7.H */
void far pascal hexByte(char *to, char c);		/* two hexadecimal digits */
char far pascal wholePascalTree(char *text);		/* parses TEXT: Pascal, assembler, C and C++. The top of the tree */
char far pascal translateAssemblerText(char *text);
char far pascal parseC(char *text);
extern char *registerNames[16], *segmentNames[6];	/* 598Fh, 59B1h: F2.H: ax to di, al to bh; es, cs, ss ... */
extern char *longNames[8];		/* 59DFh: F2.H: eax to edi */
extern char ipText[];			/* 598Ch */
