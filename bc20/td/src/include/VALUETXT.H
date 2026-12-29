/* VALUETXT.H: values and types as text: VALTEXT.C (ovr144), CALLTEXT.C (ovr145), PARTS.C (ovr148), TYPETEXT.C (ovr149), VARIABLE.C
   (ovr150), PICKSYM.C (ovr151) */
#ifndef VALUETXT_H
#define VALUETXT_H

#include "SYMBOLS.H"
#include "LONGDBL.H"
#include "WINDOWS.H"
#include "MESSAGES.H"
#include "PROGRAM.H"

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
#define AT_NOWHERE	3
#define LONGEST_TEXT	81		/* a line of a pane, with the 0 */

/* ---- an active function, the second one of a pair in the list of the stack */
typedef struct {
	int scope;			/* 0 in code without symbols */
	address at;
	unsigned bp;
} activation;
#define MOST_CALLS	128
#define programTop	(*(extended *)savedFpu.registers)	/* ST(0) */

extern int mayQuestion;			/* 94CEh: a name with several meanings may open a list of them */
extern char askedOnce;			/* 8095h: that was done */

/* ---- PICKSYM.C (ovr151) */
extern char returnValue[];		/* 997Ch: what a function gave back, out of the program's registers */
extern char returnValueText[];		/* 560Eh */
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
extern int rangeStart, rangeCount;	/* 9EB0h, 9EACh: the answer to askElements() */
extern unsigned char usualLength;	/* 2D46h, the configuration: elements to show when nothing else is said */
int far pascal partOf(address *at, int type, int n, char *to, char *where, unsigned *mask);

/* ---- TYPETEXT.C (ovr149) */
void far pascal typeText(int type, char *to, char *name, int size);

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

/* ---- texts that these files share. They lie at 5443h to 5627h */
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
extern char unsignedText[];		/* 54B3h: "%u" */
extern char commaNumber[];		/* 550Ah: ", %d" */
extern char inBrackets[];		/* 5527h: "[%d]" */
extern char unknownPart[];		/* 552Ch: "*** UNKNOWN ***" */
extern char constantText[], bitFieldText[];	/* 553Ch, 5545h */
extern char pairOfHex[];		/* 5500h: "%.4X:%.4X" */
extern char specialCharacters[];	/* 4D54h: those that C writes with a \: 8, 0Ch, 0Ah, 0Dh, 9, \ and ' */
extern char escapeLetters[];

#endif
