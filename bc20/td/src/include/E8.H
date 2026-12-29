/* E8.H: package E8: values and types as text. TD.H and E1.H come first

   ovr144 VALTEXT.C, ovr145 CALLTEXT.C, ovr148 PARTS.C, ovr149 TYPETEXT.C, ovr150 VARIABLE.C, ovr151 PICKSYM.C */

/* ---- a value: its type and where it is. Watches and the panes of variables keep pairs of a name and one of these */
typedef struct {
	int type;
	address at;
	char where;			/* AT_ */
} value;
/* what AT is */
#define AT_MEMORY	0		/* an address in the program */
#define AT_CONSTANT	1		/* an address in the debugger's own memory */
#define AT_REGISTER	2		/* the same, of a register of the program */
#define AT_BITS		4		/* the address of a word, with the bit field in it */

/* ---- types: TYPE.id. DEBUGTAB.H of ../tdconvrt has some of them, TDINFO.C of ../tdump has names for all */
#define TID_VOID	0
#define TID_PSTR	3		/* a string of Pascal: its length comes first */
#define TID_SINT	5
#define TID_SLONG	6
#define TID_SQUAD	7
#define TID_UCHAR	8
#define TID_UINT	9
#define TID_ULONG	0x0A
#define TID_UQUAD	0x0B
#define TID_PCHAR	0x0C
#define TID_FLOAT	0x0D
#define TID_REAL48	0x0E
#define TID_DOUBLE	0x0F
#define TID_EXTENDED	0x10
#define TID_BCD		0x14		/* the last number */
#define TID_NEAR	0x15		/* pointers */
#define TID_FAR		0x16
#define TID_SEG		0x17
#define TID_NEAR386	0x18		/* used here for a dword */
#define TID_FAR386	0x19		/* used here for a pword */
#define TID_ARRAY	0x1A
#define TID_PARRAY	0x1C		/* of Pascal: unknown8[0] is the type of the index */
#define TID_STRUCT	0x1E
#define TID_UNION	0x1F
#define TID_BIG_STRUCT	0x20
#define TID_BIG_UNION	0x21
#define TID_ENUM	0x22
#define TID_SET		0x25
#define TID_TEXT_FILE	0x26
#define TID_FILE	0x27
#define TID_BOOL	0x28
#define TID_PWORD	0x2A
#define TID_TBYTE	0x2B
#define TID_PROTOTYPE	0x2C
#define TID_SPECIAL	0x2D		/* a function of a class */
#define TID_CLASS	0x2E
#define TID_TO_MEMBER	0x33		/* a pointer to a member */
#define TID_NEAR_REF	0x34		/* references */
#define TID_FAR_REF	0x35
#define TID_WORD_BOOL	0x36
#define TID_LONG_BOOL	0x37
#define UNKNOWN_TYPE	-1		/* a type's number that means none */

/* the first types of every symbol table have fixed numbers */
#define TYPE_VOID	1
#define TYPE_CHAR	2
#define TYPE_INT	4		/* inferred */
#define TYPE_UCHAR	8
#define TYPE_PCHAR	0x13

/* a type with the smallest and the largest value */
typedef struct {
	unsigned char id;
	int name;
	int size;
	unsigned char info;
	int to;
	long low, high;
} rangeType;
#define RANGE(t)	((rangeType far *)(t))
#define LOW(t)		(*(unsigned far *)&(t)->unknown8[0])	/* the same of an enumeration */
#define HIGH(t)		(*(unsigned far *)&(t)->unknown8[1])
#define INDEX_TYPE(t)	((t)->unknown8[0])
#define CLASS_OF(t)	((t)->unknown8[0])	/* of a member function */
#define HUGE_POINTER	1		/* info of a far pointer */
#define TO_CHARACTERS	2		/* info of a pointer, one bit: Pascal's PChar */

/* info of a function */
#define CONVENTION	0x3F
#define NESTED		0x40
#define NEAR_C		0
#define NEAR_PASCAL	1
#define FAR_C		4
#define FAR_PASCAL	5
#define INTERRUPT	7

/* lookRecordType(): how a value of the type is handled */
#define TC_INTEGER	0
#define TC_REAL		1		/* also a quad */
#define TC_ARRAY	2
#define TC_POINTER	3		/* also a reference */
#define TC_STRUCT	4
#define TC_FUNCTION	5
#define TC_SET		6
#define TC_CHOICE	7		/* a character, a truth value or an enumeration */
#define TC_OTHER	8
#define TC_NONE		9		/* no type */

#define SC_PARAMETER	8		/* in symbol.flags */
#define LONGEST_TEXT	81		/* a line of a pane, with the 0 */
#define nextSymbol(s, n) (tablesOnDisk ? symbolEntryAt(++(n)) : (s) + 1)

/* ---- the registers of the program: C1.H has the whole structure */
extern unsigned programBx, programDx, programSp, programBp, programDs, programEs;	/* 99F2h, 99FAh, 99FEh, 9A02h, 9A14h, 9A18h */
#ifndef C1_H
struct regs;
extern struct regs programRegs;		/* 99EEh: AX is the first */
struct fpu {
	char state[94];
};
extern struct fpu savedFpu;		/* 9E40h: as FSAVE writes it */
#endif
#define programAx	(*(int *)&programRegs)
#define programTop	(*(extended *)(savedFpu.state + 14))	/* ST(0) */

/* ---- an active function, the second one of a pair in the list of the stack */
typedef struct {
	int scope;			/* 0 in code without symbols */
	address at;
	unsigned bp;
} activation;
#define MOST_CALLS	128

/* ---- expressions (E2) */
extern int expressionError;		/* 812h: the number of a message, or one of these */
#define NO_ERROR	-1
#define ERROR_SILENT	-2		/* it stops without a message (inferred: the messages skip it) */
extern int mayAsk;			/* 94CEh: a name with several meanings may open a list of them */
extern char hasAsked;			/* 8095h: that was done */

/* ---- PICKSYM.C (ovr151) */
extern char returnValue[];		/* 997Ch: what a function gave back, out of the program's registers */
extern char returnValueText[];		/* 560Eh */
#ifdef B1_H
typedef message heading;
#else
typedef struct {
	char far *text;
	int help;
} heading;
#endif
extern heading far headings[];		/* seg304: titles of prompts */
#define PICK_SYMBOL	40
#define ENTER_RANGE	38
int far pascal rangeValues(int type, long *first, long *count);
int far inspectReturnValue(void);
int far pascal isScalarType(int type);
int far pascal assignValueRefresh(address *at, int type, char *text, int registerNumber, unsigned mask);
int far pascal lookByTagName(char *name, address *at);
int far pascal lookForTypeName(char *name, address *at);
char * far matchName(int n);
int far pascal chooseMatchSymbol(address *to, int *flags);
int far pascal inspectEntry(int n, pairs *l);
int far pascal changeEntryValue(int n, pairs *l);
int far pascal itemValue(int n, pairs *l, address *to, int *type);
int far pascal typeOfObject(address *at, int scope);

/* ---- VARIABLE.C (ovr150) */
void far pascal copyData(void *to, int first, int n);
int far pascal isNumber(int class);
#define returnsNearCall	isNumber		/* for isNumberClass of E2.H */
unsigned far pascal addressSymbols(int module);
int far unitCount(void);
symbol far * far pascal findThis(int number, int count);
int far pascal findVisible(address *at, int *flags, char *name, int *scope, char class, segmentRecord far *segment);
int far pascal isElementaryValue(unsigned char id);
extern char *thisNames[], *otherThisNames[];	/* 560Ah, 5606h: "self" and "this", "SELF" and "THIS" */
int far pascal findAnywhereName(address *to, int *flags, char *name, int *scope, char everywhere);
int far pascal findNamed(address *to, int *flags, char *name, int *scope, char everywhere);
void far pascal toLongDouble(void *from, extended *to, int type);
void far pascal numberToDoubleValue(void *x, int type);
unsigned far pascal frameForScope(int scope);
int far pascal inCurrentScope(int scope);

/* ---- PARTS.C (ovr148): the parts of a value, which are numbered from 2 on; 1 is the value itself */
int far pascal askElements(int type);
char * far pascal partLine(window *w, int type, address *at, int from, unsigned first, int n, char where, unsigned mask);
unsigned far pascal numberOfParts(int type, address *at, int inBytes, unsigned first, char where);
extern int rangeStart, rangeLength;	/* 9EB0h, 9EACh: the answer to askElements() */
extern unsigned char usualLength;	/* 2D46h, the configuration: elements to show when nothing else is said */
int far pascal partOf(address *at, int type, int n, char *to, char *where, unsigned *mask);

/* ---- TYPETEXT.C (ovr149) */
void far pascal typeText(int type, char *to, char *name, int size);

/* the earlier names, for the files of the expressions, which are not finished */
#define typeClass		lookRecordType
#define classOfType		getClassKind
#define columnsOf		paneText
#define valueText		putValue
#define appendText		appendIfFits
#define briefValue		showAllText
#define fullValue		showShortLine
#define isPointer		isOrdinaryKindPointer
#define isPascalFunction	isPascalType
#define dataPointerKind		modelDataKind
#define pointsTo		findTarget
#define pointerSegmentOf	pointerSegmentOfType
#define hasInfoBit7		checkTopBit

/* ---- VALTEXT.C (ovr144) */
extern char quotes[];			/* 5345h: of a string: the second for Pascal */
extern char *truthTexts[];		/* 5339h: "False", "True" */
extern char typeClasses[];		/* 53C9h: TC_ for each type */
#define RK_NEAR		0		/* what returnKind() gives; NESTED can be added */
#define RK_FAR		1
#define RK_INTERRUPT	2
int far pascal appendIfFits(char *to, char *what, int comma);
int far pascal hasText(address *at);
void far pascal charactersText(address *at, char *to, int room, int limit, int where, int isPart);
void far pascal scalarTypeText(char *to, long n, typeRecord far *t);
unsigned far pascal elementCount(typeRecord far *t, unsigned size);
void far pascal hexBytesHere(char *to, char *prefix, char *from, int n);
void far pascal putValue(int type, char *to, address *at, int brief, char where);
void far pascal showAllText(int type, char *to, address *at, int where);
void far pascal showShortLine(int type, char *to, address *at, int where);
void far showTextValue(int number, char *to);
void far moduleSymbolValue(int number, char *to, int module);
int far pascal scopeOfAddress(address *at);
int far pascal notInSegment(unsigned number, segmentRecord far *s);
void far pascal scopeAddress(address *to, int scope);
char * far pascal symbolAndAddressType(address *to, int n, int module, int *type);
int far pascal innerScopeOf(address *at);
int far pascal typeSize(int type);
char * far pascal twoColumnsHere(int width, char *left, char *right);
char * far pascal paneText(window *w, char *left, char *right);
typeRecord far * far pascal followToPointer(address *at, int *type, unsigned first, char *to, char *where);
unsigned far pascal usualRegisterBase(char info);
void far pascal getPointer(typeRecord far *t, address *at, int where);
int far pascal modelDataKind(address *at);
char * far pascal lineForGlobalSymbol(int n, window *w);
char * far pascal lineOfModuleName(int n, int module, window *w);
char * far pascal unitVariableColumns(int n, window *w);
char * far pascal lineForVariableEntry(window *w, int n, pairs *l);
int far compareName(pair *item, char *name);
void far pascal followFarPointer(address *at);
void far pascal localsOfFunction(pairs *l, int scope, unsigned bp);
int far pascal findTarget(int type, address *at, int where);
int far pascal returnKind(int type, int *result);
int far pascal checkTopBit(int type);
int far pascal isPascalType(int type);
int far pointerForSegment(typeRecord far *t);	/* -1 when it is part of the pointer */
int far pascal pointerSegmentOfType(int type);
int far pascal lookRecordType(int type, typeRecord far **t);
int far pascal getClassKind(int type);
int far pascal checkClass(int type, int *class);
int far pascal isReference(int type);
int far pascal isOrdinaryKindPointer(int type);

/* ---- CALLTEXT.C (ovr145) */
typedef int (far *argumentVisitor)(symbol far *s, void *to, int n, char *counter, int context);
extern int byReference;			/* 9974h: the argument asked for last is a var parameter */
int far putTypeName(symbol far *s, void *to, int n, char *counter, int context);
int far putArgument(symbol far *s, char *to, unsigned bp, char *first, int current);
int far getArgumentType(symbol far *s, int *to, int n, char *counter, int context);
int far pascal functionArguments(address *at, char *to, int n);
int far pascal activeCalls(pairs *l, address *at, unsigned bp);
int far pascal beforeFrame(address *at, unsigned *bp);
unsigned far pascal frameNow(address *at);
int far pascal functionResultValue(void *to, int type);
int far pascal argumentType(address *at, int n);
int far pascal typeMatchesType(int type, int parameter);

/* ---- texts of DGROUP that several files use */
extern char numberText[];		/* 5443h: "%d" */
extern char dotsText[];			/* 550Fh: ".." */
extern char farText[], labelText[];	/* 5512h: "far ", 5517h */
extern char spacedColon[];		/* 551Dh: " : " */
extern char typeUnknownText[];		/* 554Fh: "Type unknown" */
extern char lengthFormat[];		/* 555Ch: "[%u]" */
extern char classText[], strucText[], structText[], unionText[];	/* 5561h: with a blank behind them */
extern char objectText[], recordText[], textFileText[], fileText[];	/* 557Eh, 5585h, 558Ch, 5591h (the end of "TEXT FILE") */
extern char callText[];			/* 5596h: "()" */
extern char pascalPrefix[], interruptText[], interruptBehind[];	/* 5599h: "pascal ", 55A1h: "interrupt ", 55ACh: " interrupt" */
extern char procedureText[], functionText[];	/* 55B7h, 55C1h */
extern char arrayText[], ofText[], arrayBehind[];	/* 55CAh: "ARRAY ", 55D1h: " OF ", 55D6h: " ARRAY " */
extern char pointerText[], pcharText[], ptrText[];	/* 55DEh, 55E6h, 55ECh: "ptr " */
extern char segText[], hugeText[], setText[];	/* 55F1h: "_seg ", 55F7h: "huge ", 55FDh: "SET OF " */
extern char enumText[];			/* 5B0Eh */
extern char questionText[];		/* 5B31h: "?" */
extern char openText[], closeText[], openIndex[], closeIndex[];	/* 5B49h: "(", ")", "[", "]" */
extern char referenceText[];		/* 5BB8h: "&" */
extern char stringText[];		/* 5B66h: "STRING" */
extern char unsignedText[];		/* 54B3h: "%u" */
extern char commaText[];		/* 5B47h: "," */
extern char commaNumber[];		/* 550Ah: ", %d" */
extern char inBrackets[];		/* 5527h: "[%d]" */
extern char unknownPart[];		/* 552Ch: "*** UNKNOWN ***" */
extern char constantText[], bitFieldText[];	/* 553Ch, 5545h */
extern char registerText[];		/* 5804h: "Register" */
extern char pairOfHex[];		/* 5500h: "%.4X:%.4X" */
extern char specialCharacters[];	/* 4D54h: those that C writes with a \: 8, 0Ch, 0Ah, 0Dh, 9, \ and ' */

/* ---- elsewhere. What CLASSES.C and MEMBERS.C have is in E3.H, which comes behind this file */
void far dropHistory(void);
int far pascal seg022_00AA(address *from, unsigned stack, address *callee);	/* the word at STACK is where a call of CALLEE returns */
int far pascal disassemble(address *at, char *to, int size);	/* ovr094: the bytes the instruction has; TO may be 0 */
void far pascal codeToStubSegment(address *at);				/* for programs with overlays */
void far stubCodeOffset(address *at);
int far pascal unsignedTypeHere(int type);				/* PARSER.C */
int far pascal isSubroutine(int kind);
void far pascal storeFrom(extended *from, void *to, int type);
int far pascal seg022_0286(char *text, int *first, int *second);	/* reads two numbers with a comma; 0 when it cannot */
void far pascal elementBrackets(typeRecord far *t, char *value, char *to, unsigned first, unsigned n);	/* the index of an array's element */
void far pascal putValueAsSet(address *at, char *to, int type, int elementType);	/* a set */
void far pascal fileVariableAsText(address *at, char *to);			/* a file of Pascal */
void far pascal seg022_01E2(char *to, char c);				/* two hexadecimal digits */
void far pascal seg022_0214(char *to, unsigned n);			/* four of them */
void far pascal changedKind(int kind);					/* seg020 */
void far pascal setState(char state);
void far pascal readBlock(void *to, address *from, int n);		/* seg040 */
#ifndef B4_H					/* for the files that do without it */
int far pascal pickFromList(heading far *title, char * (far *text)(int n), void (far *unknown1)(void),
	int (far *count)(void), int (far *key)(void *l, int key), void (far *unknown2)(void), char unknown3);	/* ovr166 */
#endif
void far pascal copyDataOut(void *to, address *from, int inDebugger, int size);	/* PARSER.C: reads a value that is anywhere */
int far ovr077_1319(void);						/* error 74 */
int far pascal assignValueText(address *at, int type, char *text, int registerNumber, unsigned mask);	/* EXPRTEXT.C */
int far pascal memberName(int class, unsigned *offset, unsigned *mask, char *bits);	/* MEMBNODE.C */
void far pascal memberNode(unsigned offset, int classType, int type, int scope, unsigned mask, char bits);
pairs * far ovr185_0101(void);						/* the active functions: activeCalls() */
int far pascal lookInUnits(address *to, char *name, char class, int *flags);	/* a symbol of a unit */
int far pascal inspectObjectSymbol(symbol far *s);
int far pascal symbolNumberInUnit(int unit, unsigned *n);
int far pascal ovr182_034F(address *at, int type, char *title, char where, char unknown1, int unknown2);	/* opens an Inspector window */
int far pascal ovr182_02A6(address *at, int type, char *title, int where, int unknown);	/* asks for a new value */
