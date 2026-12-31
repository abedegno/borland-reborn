/* VALUETXT.H: values and types as text (VALUES.C), and which variable a name means (FINDVAR.C) */
#ifndef VALUETXT_H
#define VALUETXT_H

#include "TDWNAMES.H"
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

#ifdef TD286
#define mayShowList	mayShowAList		/* match: the order of the variables of CLASSES.C (CLASSES.H) */
#endif
extern int mayShowList;			/* a name with several meanings may open a list of them */
#ifdef TD286
#define askedOnce	chosenAlready		/* match: the linker's name; see EXPR.H */
#endif
extern char askedOnce;			/* that was done */

/* ---- FINDVAR.C: types, entries of lists with values, and choosing among symbols of one name */
int far pascal inspectEntry(int n, pairs *l);
int far pascal changeEntryValue(int n, pairs *l);
int far pascal assignValueRefresh(address *at, int type, char *text, int registerNumber, unsigned mask);
int far pascal entryPlaceAndType(int n, pairs *l, address *to, int *type);
int far pascal isScalarType(int type);
int far pascal rangeValues(int type, long *first, long *count);
int far pascal lookByTagName(char *name, address *at);
int far pascal lookForTypeName(char *name, address *at);
int far pascal typeOfObject(address *at, int scope);
int far inspectReturnValue(void);
#ifndef BC30				/* match: the stubs of 3.0 have those without a declaration here at the end */
int far pascal chooseMatchSymbol(address *to, int *flags);
#endif

/* ---- FINDVAR.C: which symbol a name means at some place */
int far pascal isElementaryValue(unsigned char id);
int far pascal isNumber(int class);
int far unitCount(void);		/* how many symbols with an address the units have together, not how many units: the name
					   has to fit the order of the stubs */
int far pascal findNamed(address *to, int *flags, char *name, int *scope, char everywhere);
int far pascal findAnywhereName(address *to, int *flags, char *name, int *scope, char everywhere);
void far pascal numberToDoubleValue(void *x, int type);
unsigned far pascal countWithAddress(int module);
unsigned far pascal frameForScope(int scope);
#define NO_FRAME	BY_VERSION(0, 0xFFFF)	/* the function is not running */
int far pascal inCurrentScope(int scope);
void far pascal readTableDataBytes(void *to, int first, int n);
#ifdef BC30
int far pascal findOptimized(symbol *s, address *at);	/* S is a copy: it gets the place that a variable of optimized code has now */
#endif
void far pascal toLongDouble(void *from, extended *to, int type);
#ifndef BC30
symbol far * far pascal findThis(int number, int count);
int far pascal findVisible(address *at, int *flags, char *name, int *scope, char class, segmentRecord far *segment);
#endif
extern char *thisNames[], *otherThisNames[];	/* "self" and "this", "SELF" and "THIS" */
#ifdef BC30
int far pascal isFunctionKind(int kind);		/* TID_ */
int far pascal functionPlace(symbol far *s, address *to);	/* 0 when S is no function */
int far globalSymbolCount(void);				/* how many there are */
unsigned far pascal scopeSymbolCount(int number);
unsigned far pascal moduleSymbolCount(int module);	/* of those with an address */
symbol far * far pascal symbolOfScope(int n, int number);	/* N counts from 1 */
symbol far * far pascal symbolOfModule(int n, int module);
#endif

/* ---- VALUES.C: the parts of a value, which are numbered from 2 on; 1 is the value itself */
char * far pascal partLine(window *w, int type, address *at, int from, unsigned count, int n, char where, unsigned mask);
int far pascal partOf(address *at, int type, int n, char *to, char *where, unsigned *mask);
int far pascal askElements(int type);
#define MOST_PARTS	0x7FFF		/* no list gets longer */
#define rangeStart	leastElement	/* match: the name that puts it where it is among the variables of INSPECT.C in TD286.EXE */
extern int rangeStart, rangeCount;	/* the answer to askElements() */
/* of the configuration (CONFIG.H): how many elements to show when nothing else is said, and digits of a real */
#ifdef BC30
extern int usualLength;
extern unsigned char realDigits;
#else
extern unsigned char usualLength, realDigits;
#endif
unsigned far pascal numberOfParts(int type, address *at, int from, unsigned count, char where);

/* ---- VALUES.C: a type as text */
void far pascal typeText(int type, char *to, char *name, int size);

/* ---- VALUES.C: a value as text, scopes, lines of panes, questions about types */
extern char quotes[];			/* of a string: the second for Pascal */
extern char *truthTexts[];		/* "False", "True" */
extern char typeClasses[];		/* TC_ for each type */
#define RK_NEAR		0		/* what returnKind() gives; NESTED can be added */
#define RK_FAR		1
#define RK_INTERRUPT	2
/* match: the names on the right are those that the linker sees. It puts the functions of an overlay in the order of a hash of
   their names, and no better name fits into it */
#define valueText		showAllText
#define shortValueText		showShortLine
#define symbolValueText		showTextValue
#define hexBytes		hexBytesHere
#define twoColumns		twoColumnsHere
#define usualSegment		usualRegisterBase
#define pointerSegment		pointerForSegment
#define classAndRecord		lookRecordType
#define classOfType		getClassKind
#define isClassType		checkClass
#define isPointerType		isOrdinaryKindPointer
#define lineForModuleSymbol	lineOfModuleName
#define lineForUnitSymbol	unitVariableColumns
void far moduleSymbolValue(int number, char *to, int module);
void far symbolValueText(int number, char *to);
char * far pascal lineForGlobalSymbol(int n, window *w);
char * far pascal lineForModuleSymbol(int n, int module, window *w);
#ifdef BC30
void far pascal localsOfFunction(pairs *l, int scope, unsigned bp, address *at);	/* AT: where the program is in it */
#else
void far pascal localsOfFunction(pairs *l, int scope, unsigned bp);
#endif
char * far pascal lineForVariableEntry(window *w, int n, pairs *l);
int far pascal returnKind(int type, int *result);
int far pascal checkTopBit(int type);
int far pascal isPascalType(int type);
char * far pascal symbolAddressAndType(address *to, int n, int module, int *type);
char * far pascal paneText(window *w, char *left, char *right);
char * far pascal twoColumns(int width, char *left, char *right);
int far pascal classOfType(int type);
char * far pascal lineForUnitSymbol(int n, window *w);
int far pascal typeSize(int type);
int far pascal innerScopeOf(address *at);
void far pascal scopeAddress(address *to, int scope);
int far pascal findTarget(int type, address *at, int where);
int far pascal modelDataKind(address *at);
#define DATA_NEAR	0		/* what it gives: the pointers to data of the memory model */
#define DATA_FAR	1
#define DATA_HUGE	2
void far pascal followFarPointer(address *at);
void far pascal valueText(int type, char *to, address *at, int where);
void far pascal hexBytes(char *to, char *prefix, char *from, int n);
int far pascal isClassType(int type, int *class);
int far pascal scopeOfAddress(address *at);
void far pascal shortValueText(int type, char *to, address *at, int where);
int far pascal appendIfFits(char *to, char *what, int comma);
void far pascal charactersText(address *at, char *to, int room, int limit, int where, int isPart);
void far pascal scalarTypeText(char *to, long n, typeRecord far *t);
int far pascal classAndRecord(int type, typeRecord far **t);
int far pascal isReference(int type);
int far pascal isPointerType(int type);
int far pascal pointerSegmentOfType(int type);
#define SEGMENT_IN_POINTER -1		/* what the two give when the pointer has a segment of its own */
#ifdef TD286
static		/* match: all its callers are in VALUES.C, and those before the function know that there */
#endif
unsigned far pascal usualSegment(char info);
#ifdef TD286
static		/* match: all its callers are in VALUES.C, and those before the function know that there */
#endif
void far pascal getPointer(typeRecord far *t, address *at, int where);
#ifdef TD286
static		/* match: all its callers are in VALUES.C, and those before the function know that there */
#endif
void far pascal putValue(int type, char *to, address *at, int brief, char where);
int far pascal hasText(address *at);
unsigned far pascal elementCount(typeRecord far *t, unsigned size);
#if defined(BC30) && !defined(TD286)
int far pascal notInSegment(unsigned number, segmentRecord far *s);	/* a comparison for findFirst() */
#endif
typeRecord far * far pascal followToPointer(address *at, int *type, unsigned count, char *to, char *where);
#ifdef BC30
int far compareName(pair *item, char *name);	/* a visitor: 0 when the item has this name */
#endif
int far pointerSegment(typeRecord far *t);

/* ---- VALUES.C: arguments of functions, and the active functions */
typedef int (far *argumentVisitor)(symbol far *s, void *to, int n, char *counter, int context);
int far pascal activeCalls(pairs *l, address *at, unsigned bp);
int far pascal functionResultValue(void *to, int type);
unsigned far pascal frameNow(address *at);
#ifdef TD286
#define passedByReference	wasReference	/* match: for the order of the variables, see SYMTAB.H */
#endif
int far pascal functionArguments(address *at, char *to, int n);
int far pascal typeMatchesType(int type, int parameter);
#define FITS_AS_VALUE	1		/* what it gives; 0 when it does not fit */
#define FITS_BY_ADDRESS	2
int far pascal argumentType(address *at, int n);
#ifdef TD286
static		/* match: all its callers are in VALUES.C, and those before the function know that there */
#endif
int far pascal beforeFrame(address *at, unsigned *bp);
extern char specialCharacters[];	/* those that C writes with a \: 8, 0Ch, 0Ah, 0Dh, 9, \ and ' */
extern char escapeLetters[];

#endif
