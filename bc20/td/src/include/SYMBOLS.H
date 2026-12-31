/* SYMBOLS.H: what the symbol table says: records by number (SYMRECS.C), names and scopes (SYMBOLS.C), addresses and
   lines (ADDRLOOK.C), lists of names (NAMELIST.C) */
#ifndef SYMBOLS_H
#define SYMBOLS_H

#include "TDWNAMES.H"
#include "SYMTAB.H"

/* ---- records by number (SYMRECS.C) */
extern char language;		/* LANGUAGE_: of expressions, now */
extern unsigned char nameCase;	/* CASE_ */
#define CASE_EXACT	0
#define CASE_SMALL	1	/* all names are changed to small letters */
#define CASE_CAPITALS	2	/* or to capitals */
#ifdef TD286
#define parserTypes	privateTypes		/* match: the linker's name; see EXPR.H */
#endif
#ifndef BC30				/* match: EXPR.H has it there, in its place among the parsers' variables */
extern typeBuffer parserTypes[];	/* types that no symbol table has: the parsers make them, for casts and pointers */
#endif
#define FIRST_OWN_TYPE	BY_VERSION(32001, 65000U)	/* the number of the first one */
/* match: the stubs of 3.0 show this order of the functions, here and below. 2.0's compiler puts them in the order of a sum over their
   names, and those with the same sum in the order of their declarations: so these seven come first there */
#ifndef BC30
#ifndef PROFILER
int far loadSymbolsFor(unsigned segment);
#endif
int far pascal languageOf(int module);
#ifndef TDW
int far pascal compareIndexEntry(unsigned offset, unsigned far *entry);	/* in ADDRLOOK.C */
int far pascal compareNamesEntry(char *name, unsigned far *number);
#endif
correlation far * far pascal correlationRecord(int number);
#ifndef TDW
int far searchPlace(char *directory, char *name);
#endif
int far pascal symbolPlace(symbol far *s, address *to);
#endif
int far pascal sourceModule(int number);
char * far pascal moduleNameAt(int number);
char * far moduleNameNumber(int number);
char * far fileNameFor(int number, int module);
int far moduleFile(int number, int module);
int far sourceModules(void);
int far filesCount(int module);
char * far fullNameOfNumber(int number);
char * far nameInModule(int number, int module);
int far pascal addressOfNumbered(int number, address *to);
int far pascal addressInModule(int number, address *to, int module);
int far pascal findSourceFile(char *to, sourcePlace *place);
int far pascal moduleNamed(char *name);
int far pascal nameAddress(address *at, char *to, char what);
#define NAME_ANY	-1		/* what nameAddress() may give, and does: 0 for nothing */
#define NAME_GLOBAL	1		/* a global symbol */
#define NAME_IN_MODULE	2		/* one of a module, with the module's name */
#define NAME_LINE	3		/* a line */
#ifdef BC30
#define NAME_ADDRESS	4		/* an address that has no name; from evaluateLocation() of the profiler */
#endif
#ifdef BC30
int far pascal positionOfLine(address *to, sourcePlace *p, list *all);	/* ALL: 0, or it gets a lineCode for each place */
#define POSITION_OF(to, p)	positionOfLine(to, p, 0)
#else
int far pascal positionOfLine(address *to, sourcePlace *p);
#define POSITION_OF	positionOfLine
#endif
#ifdef BC30
int far pascal placeOf(address *at, sourcePlace *p, unsigned *lineStart);	/* LINESTART: 0, or it gets where the line's code begins */
#define PLACE_OF(at, p)		placeOf(at, p, 0)
#else
int far pascal placeOf(address *at, sourcePlace *p);
#define PLACE_OF		placeOf
#endif
char far pascal symbolicAddress(address *at, char *to, char what);
#ifdef BC30
char far pascal symbolicAddressWithClass(address *at, char *to, char what);	/* as symbolicAddress(), and the class of a member function
						   behind it */
#endif
void far pascal switchToModule(int number);
int far pascal rangeForLineAddress(address *at, unsigned *start, int *length);
void far followLanguage(void);
void far pascal assumeModuleNumber(int number);
int far pascal whichFile(char *name, int module);
int far pascal languageOf(int module);
int far pascal sortedNameNumber(int place);
#ifdef PROFILER
unsigned long far ticksForAModule(int module);
#endif
#if !defined(PROFILER) || defined(BC30)
int far loadSymbolsFor(unsigned segment);
#endif
#ifdef BC30
int far chooseAddress(list *all, address *to);		/* the user picks one of these places (lineCode). 0 for Esc */
#endif
int far pascal compareWithSymbol(address *at, symbol far *s);
segmentRecord far * far pascal whichSegment(address *at);
symbol far * far pascal symbolEntryAt(int number);
moduleRecord far * far pascal moduleRecordAt(int number);
char far * far pascal nameBytes(int number);
typeRecord far * far pascal rawTypeAt(int number);
sourceFile far * far pascal getFileAt(int number);
segmentRecord far * far pascal codeSegmentNumber(int number);	/* in the profiler SEARCH.C has it */
correlation far * far pascal correlationRecord(int number);
lineRecord far * far pascal lineRecordAt(int number);
typeRecord far * far pascal typeNumbered(int number);
moduleRecord far * far pascal moduleOfAddress(address *at);
int far pascal symbolPlace(symbol far *s, address *to);
unsigned far pascal segmentHoldingTheSymbol(symbol far *s);
#ifdef PROFILER
int far pascal segmentNumberFromAddress(address *at);
#endif
int far pascal moduleNumberOfCode(address *at);
symbol far * far pascal findSymbolThroughOffsets(address *at, segmentIndex far *s);
#if !defined(PROFILER) || defined(BC30)
int far isImports(symbol far *s);
#endif
symbol far * far pascal globalSymbolOf(address *at);
#ifdef BC30
int far compilerOptionsOf(int module);		/* the options that the compiler had, when the table knows them, or 0 */
#endif
#ifndef PROFILER
void far pascal putFullSymbolName(symbol far *s, char *to, int inFull);
#endif
#ifndef TDW
int far searchPlace(char *directory, char *name);
#ifndef BC30
int far pascal compareLineOffset(unsigned offset, lineRecord far *line);
#endif
int far pascal compareNamesEntry(char *name, unsigned far *number);
#endif
#ifdef PROFILER
void far findTheSegmentAt(address *at);
#ifdef BC30
int far pascal lineOfAddress(address *at, segmentRecord far *s, int *file, unsigned *lineStart);
#else
int far pascal lineOfAddress(address *at, segmentRecord far *s, int *file);
#endif
#endif
#ifndef TDW
#ifdef BC30
int far pascal compareLineOffset(unsigned offset, lineRecord far *line);
#endif
int far pascal compareWithSegment(address *at, segmentRecord far *s);
#ifdef BC30
int far pascal compareIndexEntry(unsigned offset, unsigned far *entry);
#endif
#endif
symbol far * far pascal searchSymbolAt(address *at, int module);
#ifdef PROFILER
symbol far * far pascal lookThroughScopes(segmentRecord far *s, address *at, char *to);
#endif
#if defined(BC30) && !defined(TD286)
void far useTableFor(unsigned segment);		/* takes the symbols of the module that SEGMENT belongs to, when they are kept */
#endif
#ifdef PROFILER
void far resetAllTicksOfModules(void);
#endif

/* ---- symbols and scopes (SYMBOLS.C) */
#define LONGEST_SYMBOL	130	/* as much of a name as is looked at */
#if defined(BC30) && !defined(TD286)		/* match: in the order in which CLASSES.C has them in memory; what they are is said in VALUETXT.H, CLASSES.H and PROGRAM.H */
extern int mayShowList;
extern list *matchingNames;
extern int charsToCompare, searchKind, namedClass, selfOffset;
extern char anyVirtuals;
extern unsigned staticsOfProgram;
#endif
extern int charsToCompare;	/* not 0: looks for all names that begin with so many characters */
extern list *matchingNames;	/* the symbols found then, by their numbers */
extern char membersToo;		/* compareSymbol() also finds member functions */
#ifdef TD286
#define nameLength	lettersInNames	/* match: the order of the variables of SYMLOAD.C */
#endif
extern int nameLength;		/* of a name of the program that is compared */
extern unsigned char startAtEntry;	/* the configuration: do not go on to main() */
extern address startPlace;	/* where the program begins */
/* what resolveSymbol() finds out */
#define VF_MEMORY	1	/* in memory */
#define VF_REGISTER	0x42	/* two bits: in a register, whose number is in the offset */
#define VF_BY_ADDRESS	0x20	/* a parameter whose address was passed */
long far pascal fileTimeAtLink(sourcePlace *p);
void far pascal programStartPlace(address *to);
void far forgetLastFound(void);
int far pascal typeKind(int type);
int far pascal symbolNamedInModule(address *to, char *name, int module, char class, int *flags);
int far pascal findGlobalSymbolNamed(address *to, char *name, int *flags);
int far pascal symbolInScopeByName(address *to, char *name, int scope, int *flags);
void far putAddressAsText(address *a, char *to);
#if !defined(PROFILER) || defined(BC30)
int far isTableOfProgram(void);
#endif
scope far * far pascal scopeRecordAt(int number);
symbol far * far pascal symbolByAddress(int number, int module);	/* in SYMBOLS.C */
int far pascal searchScopeOfAddress(address *at, segmentRecord far *s);
int far pascal compareSymbol(char *name, symbol far *s);
void far pascal nameText(int name, char *to);
char * far pascal prependUnderscoreName(char *name);
int far pascal isInScope(unsigned offset, scope far *s);
int far pascal isNotFunction(scope far *s);
scope far * far pascal scopeOfAlias(scope far *s);
void far pascal resolveSymbol(symbol far *s, address *to, int *flags);
#ifndef TDW
int far pascal compareSymbolName(char *name, unsigned far *number);
#endif
int far pascal innerScopeAt(unsigned first, unsigned last, unsigned offset);
int far pascal lookInSystemUnit(address *to, char *name);

/* ---- addresses and lines (ADDRLOOK.C) */
extern unsigned char windowsProgram;	/* symbols have the numbers of segments, not segments */
#if defined(BC30) && !defined(TD286)
extern unsigned far *selectors;		/* the segment for each number */
#else
extern unsigned *selectors;		/* the segment for each number */
#endif
#ifdef BC30
#define SEGMENT_OF(r)	(windowsProgram ? selectors[(r)->segment] : (r)->segment)	/* of a segmentRecord */
#else
#define SEGMENT_OF(r)	(r)->segment		/* match: only 3.0's profiler, not that of 2.0, knows Windows programs */
#endif
#ifdef TD286
#define programPlace spotPlace	/* its name there has to fit another order of the variables */
#define lineAfter behindNext	/* likewise */
#define nextLinePlace followingNext	/* likewise */
#endif
extern sourcePlace programPlace;	/* where the program stands */
extern address programAt;		/* the same as an address */
extern address lineAfter;		/* rangeForLineAddress() leaves here where the line ends ... */
extern sourcePlace nextLinePlace;	/* ... and what comes there; line 0 when nothing is known */
#ifdef BC30
typedef struct {			/* a line can have code in several places, as in a template */
	address at;
	int distance;			/* so many lines behind the one that was wanted */
	int how;			/* the result of positionOfLine() */
} lineCode;
#endif
#ifdef PROFILER
extern int codeLineBytes;		/* positionOfLine() leaves here how many bytes the line has */
void far countAtAddress(address *at);	/* the timer found the program there */
#endif

/* ---- lists of names (NAMELIST.C) */
list * far namesBeginning(char *with);
int far matchCount(void);
#ifndef TDW
int far pascal comparePrefix(char *prefix, unsigned far *number);
#endif
char * far pascal appendUnderbar(char *name);
#ifdef PROFILER
int far pascal nameOrLineFor(address *at, int *name, unsigned char *file, char what);	/* in SYMBOLS.C */
#endif
extern char *separators[];					/* by language - 1: between module, file and line */
extern char lineFormat[], addressFormat[];			/* "%d"; "%.4x:%.4x" */

/* go on from the symbol S, whose number is N, to the next one */
#define nextSymbol(s, n) (tablesInFile ? symbolEntryAt(++(n)) : (s) + 1)

/* ---- the characters of a name, in the language of the current module (PARSER.C) */
#if defined(BC30) && !defined(PROFILER)	/* match: the order of the entries, with one of EXPR.H's */
int far registerName(void);
int far pascal isNameCharacter(char c);
#endif
#if !defined(PROFILER) || defined(INSTALLER)	/* otherwise ADDRTEXT.H has them */
int far pascal isNameStart(char c);
int far pascal isNameCharacter(char c);
#endif

#endif
