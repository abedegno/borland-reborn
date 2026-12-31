/* SYMBOLS.H: what the symbol table says: records by number (SYMRECS.C), names and scopes (SYMBOLS.C), addresses and
   lines (ADDRLOOK.C), lists of names (NAMELIST.C) */
#ifndef SYMBOLS_H
#define SYMBOLS_H

#include "TDWNAMES.H"
#include "SYMTAB.H"

/* ---- records by number (SYMRECS.C) */
#define NAME_SIZE	81
extern char spelledName[NAME_SIZE];	/* the names that these functions give back. Each one goes over the last one */
typedef struct {			/* a line of the source */
	int module;
	int file;			/* counts from 0 among the files of the module */
	int line;
} sourcePlace;
extern char language;		/* LANGUAGE_: of expressions, now */
extern char currentLanguage;	/* that of the current module, or 0 when it has none */
extern int chosenModule;	/* the current module, or 0 */
extern unsigned char nameCase;	/* CASE_ */
#define CASE_EXACT	0
#define CASE_SMALL	1	/* all names are changed to small letters */
#define CASE_CAPITALS	2	/* or to capitals */
#ifdef TD286
#define parserTypes	privateTypes		/* match: the linker's name; see EXPR.H */
#endif
extern typeBuffer parserTypes[];	/* types that no symbol table has: the parsers make them, for casts and pointers */
#define FIRST_OWN_TYPE	BY_VERSION(32001, 65000U)	/* the number of the first one */
int far pascal findSourceFile(char *to, sourcePlace *place);
char * far pascal moduleNameAt(int number);
char * far fullNameOfNumber(int number);
moduleRecord far * far pascal moduleRecordAt(int number);
#ifndef PROFILER
void far pascal putFullSymbolName(symbol far *s, char *to, int inFull);
int far isImports(symbol far *s);
#endif
int far moduleFile(int number, int module);
int far pascal moduleNamed(char *name);
sourceFile far * far pascal getFileAt(int number);
typeRecord far * far pascal rawTypeAt(int number);
int far pascal sourceModule(int number);
int far sourceModules(void);
int far pascal whichFile(char *name, int module);
void far followLanguage(void);
void far pascal switchToModule(int number);
#ifndef PROFILER
int far loadSymbolsFor(unsigned segment);
#endif
int far pascal languageOf(int module);
lineRecord far * far pascal lineRecordAt(int number);
char * far moduleNameNumber(int number);
int far pascal sortedNameNumber(int place);
symbol far * far pascal symbolEntryAt(int number);
segmentRecord far * far pascal codeSegmentNumber(int number);	/* in the profiler SEARCH.C has it */
char far * far pascal nameBytes(int number);
void far pascal assumeModuleNumber(int number);
#ifndef TDW
int far pascal compareLineOffset(unsigned offset, lineRecord far *line);
#ifndef BC30
int far pascal compareIndexEntry(unsigned offset, unsigned far *entry);	/* in ADDRLOOK.C; the order of the stubs wants it here */
#endif
int far pascal compareNamesEntry(char *name, unsigned far *number);
#endif
correlation far * far pascal correlationRecord(int number);
#ifndef TDW
int far searchPlace(char *directory, char *name);
#endif
int far pascal symbolPlace(symbol far *s, address *to);
int far filesCount(int module);
int far pascal addressInModule(int number, address *to, int module);
char * far fileNameFor(int number, int module);
int far pascal addressOfNumbered(int number, address *to);
char * far nameInModule(int number, int module);

/* ---- symbols and scopes (SYMBOLS.C) */
#define LONGEST_SYMBOL	130	/* as much of a name as is looked at */
extern int charsToCompare;	/* not 0: looks for all names that begin with so many characters */
extern list *matchingNames;	/* the symbols found then, by their numbers */
extern char classWanted;	/* of a symbol. 0: anything but typedefs and tags; otherwise only this SC_ */
extern char membersToo;		/* compareSymbol() also finds member functions */
extern symbol far *foundSymbol;	/* by the last search */
#ifdef TD286
#define nameLength	lettersInNames	/* match: the order of the variables of SYMLOAD.C */
#endif
extern int nameLength;		/* of a name of the program that is compared */
extern unsigned char startAtEntry;	/* the configuration: do not go on to main() */
extern address startPlace;	/* where the program begins */
extern char withOverlays;	/* the program has overlays: the segments are not in order */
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
scope far * far pascal scopeRecordAt(int number);
symbol far * far pascal symbolByAddress(int number, int module);	/* in SYMBOLS.C */
int far pascal searchScopeOfAddress(address *at, segmentRecord far *s);
int far pascal compareSymbol(char *name, symbol far *s);
char * far pascal prependUnderscoreName(char *name);
#ifdef PROFILER
int far pascal nameOrLineFor(address *at, int *name, unsigned char *file, char what);
#else
int far isTableOfProgram(void);
#endif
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
extern unsigned *selectors;		/* the segment for each number */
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
int far pascal positionOfLine(address *to, sourcePlace *p, list *all);	/* ALL: 0, or it gets a lineCode for each place */
#define POSITION_OF(to, p)	positionOfLine(to, p, 0)
#else
int far pascal positionOfLine(address *to, sourcePlace *p);
#define POSITION_OF	positionOfLine
#endif
int far pascal nameAddress(address *at, char *to, char what);
#define NAME_ANY	-1		/* what nameAddress() may give, and does: 0 for nothing */
#define NAME_GLOBAL	1		/* a global symbol */
#define NAME_IN_MODULE	2		/* one of a module, with the module's name */
#define NAME_LINE	3		/* a line */
#ifdef BC30
char far pascal symbolicAddressWithClass(address *at, char *to, char what);	/* and the class of a member function behind it */
#endif
char far pascal symbolicAddress(address *at, char *to, char what);
int far pascal rangeForLineAddress(address *at, unsigned *start, int *length);
#ifdef BC30
typedef struct {			/* a line can have code in several places, as in a template */
	address at;
	int distance;			/* so many lines behind the one that was wanted */
	int how;			/* the result of positionOfLine() */
} lineCode;
int far pascal placeOf(address *at, sourcePlace *p, unsigned *lineStart);	/* LINESTART: 0, or it gets where the line's code begins */
#define PLACE_OF(at, p)		placeOf(at, p, 0)
int far chooseAddress(list *all, address *to);		/* the user picks one of these places. 0 for Esc */
#else
int far pascal placeOf(address *at, sourcePlace *p);
#define PLACE_OF		placeOf
#endif
int far pascal compareWithSymbol(address *at, symbol far *s);
#ifndef TDW
int far pascal compareWithSegment(address *at, segmentRecord far *s);
#endif
segmentRecord far * far pascal whichSegment(address *at);
moduleRecord far * far pascal moduleOfAddress(address *at);
#ifdef PROFILER
extern int codeLineBytes;		/* positionOfLine() leaves here how many bytes the line has */
void far countAtAddress(address *at);	/* the timer found the program there */
void far findTheSegmentAt(address *at);
int far pascal segmentNumberFromAddress(address *at);
int far pascal lineOfAddress(address *at, segmentRecord far *s, int *file);
symbol far * far pascal lookThroughScopes(segmentRecord far *s, address *at, char *to);
unsigned long far ticksForAModule(int module);
void far resetAllTicksOfModules(void);
#endif
unsigned far pascal segmentHoldingTheSymbol(symbol far *s);	/* in ADDRLOOK.C */
int far pascal moduleNumberOfCode(address *at);
symbol far * far pascal findSymbolThroughOffsets(address *at, segmentIndex far *s);
#ifndef TDW
#endif
symbol far * far pascal globalSymbolOf(address *at);

/* ---- lists of names (NAMELIST.C) */
list * far namesBeginning(char *with);
#ifdef BC30
int far compilerOptionsOf(int module);		/* the options that the compiler had, when the table knows them, or 0 */
#endif
#ifndef TDW
int far pascal comparePrefix(char *prefix, unsigned far *number);
#endif
int far matchCount(void);
symbol far * far pascal searchSymbolAt(address *at, int module);
char * far pascal appendUnderbar(char *name);
extern char *separators[];					/* by language - 1: between module, file and line */
extern char lineFormat[], addressFormat[];			/* "%d"; "%.4x:%.4x" */

/* what ADDRLOOK.C keeps from the last search */
extern address lastLineAddress;	/* the last address whose line was looked up */
extern segmentRecord segmentBefore;	/* the segment of the last address that was looked up */
extern int segmentFoundNumber;	/* its number, or 0 */

/* go on from the symbol S, whose number is N, to the next one */
#define nextSymbol(s, n) (tablesInFile ? symbolEntryAt(++(n)) : (s) + 1)

/* ---- the characters of a name, in the language of the current module (PARSER.C) */
int far pascal isNameStart(char c);
int far pascal isNameCharacter(char c);

#endif
