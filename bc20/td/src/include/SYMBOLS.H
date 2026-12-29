/* SYMBOLS.H: what the symbol table says: records by number (RECORDS.C, ovr139), names and scopes (SYMBOLS.C, ovr142), addresses and
   lines (LOOKUP.C, ovr141), lists of names (NAMELIST.C, ovr143) */
#ifndef SYMBOLS_H
#define SYMBOLS_H

#include "SYMTAB.H"

/* ---- records by number (RECORDS.C, ovr139) */
#define NAME_SIZE	81
extern char spelledName[NAME_SIZE];	/* the names that these functions give back */
typedef struct {			/* a line of the source */
	int module;
	int file;			/* counts from 0 among the files of the module */
	int line;
} sourcePlace;
extern char language;			/* LANGUAGE_: of expressions, now */
extern char currentLanguage;
extern int chosenModule;
extern unsigned char nameCase;			/* CASE_ */
#define CASE_EXACT	0
#define CASE_SMALL	1		/* all names are changed to small letters */
#define CASE_CAPITALS	2		/* or to capitals */
extern typeBuffer typesOfLeft[];	/* types that the debugger makes itself */
#define FIRST_OWN_TYPE	32001		/* the number of the first */
int far pascal findSourceFile(char *to, sourcePlace *place);
char * far pascal moduleNameAt(int number);
char * far symbolNumberName(int number);
moduleRecord far * far pascal moduleRecordAt(int number);
void far pascal putFullSymbolName(symbol far *s, char *to, int inFull);
int far isImports(symbol far *s);
int far moduleFile(int number, int module);
int far pascal moduleNamed(char *name);
sourceFile far * far pascal getFileAt(int number);
typeRecord far * far pascal rawTypeAt(int number);
int far pascal sourceModule(int number);
int far sourceModules(void);
int far pascal whichFile(char *name, int module);
void far followLanguage(void);
void far pascal switchToModule(int number);
int far loadSymbolsFor(unsigned segment);
int far pascal languageOf(int module);
lineRecord far * far pascal lineRecordAt(int number);
char * far moduleNameNumber(int number);
int far pascal sortedNameNumber(int place);
symbol far * far pascal symbolEntryAt(int number);
segmentRecord far * far pascal codeSegmentNumber(int number);
char far * far pascal nameBytes(int number);
void far pascal assumeModuleNumber(int number);
int far pascal compareModuleName(char *name, unsigned far *number);
correlation far * far pascal correlationRecord(int number);
int far searchPlace(char *directory, char *name);
int far pascal symbolPlace(symbol far *s, address *to);
int far filesCount(int module);
int far pascal addressInModule(int number, address *to, int module);
char * far fileNameFor(int number, int module);
int far pascal addressOfNumbered(int number, address *to);
char * far nameInModule(int number, int module);

/* ---- symbols and scopes (SYMBOLS.C, ovr142) */
#define LONGEST_SYMBOL	130		/* as much of a name as is looked at */
extern int charsToCompare;		/* not 0: looks for all names that begin with so many characters */
extern list *matchingNames;			/* the symbols found then, by their numbers */
extern char classWanted;		/* 0: anything but typedefs and tags; otherwise only this SC_ */
extern char membersToo;			/* compareSymbol() also finds member functions */
extern symbol far *foundSymbol;		/* by the last search */
extern int nameLength;			/* of a name of the program that is compared */
extern unsigned char startAtEntry;	/* the configuration: do not go on to main() */
extern address startAddress;		/* where the program begins */
extern char withOverlays;		/* the program has overlays: the segments are not in order */
/* what resolveSymbol() finds out */
#define VF_MEMORY	1		/* in memory */
#define VF_REGISTER	0x42		/* two bits: in a register, whose number is in the offset */
#define VF_BY_ADDRESS	0x20		/* a parameter whose address was passed */
void far pascal resolveSymbol(symbol far *s, address *to, int *flags);
long far pascal fileTimeAtLink(sourcePlace *p);
scope far * far pascal scopeRecordAt(int number);
int far pascal isInScope(unsigned offset, scope far *s);
void far putAddressAsText(address *a, char *to);
scope far * far pascal scopeOfAlias(scope far *s);
int far pascal symbolNamedInModule(address *to, char *name, int module, char class, int *flags);
int far pascal symbolInScopeByName(address *to, char *name, int scope, int *flags);
void far pascal programStartPlace(address *to);
int far pascal findGlobalSymbolNamed(address *to, char *name, int *flags);
int far pascal searchScopeOfAddress(address *at, segmentRecord far *s);
int far pascal compareSymbol(char *name, symbol far *s);
int far pascal isNotFunction(scope far *s);
int far isTableOfProgram(void);
void far forgetLastFound(void);
int far pascal lookInSystemName(address *to, char *name);
int far pascal typeKind(int type);
char * far pascal appendUnderbar(char *name);
int far pascal compareSymbolName(char *name, unsigned far *number);
char * far pascal prependUnderscoreName(char *name);
int far pascal innerScopeAt(unsigned first, unsigned last, unsigned offset);

/* ---- addresses and lines (LOOKUP.C, ovr141) */
extern unsigned char windowsProgram;	/* symbols have the numbers of segments, not segments */
extern unsigned *selectors;		/* the segment for each number */
extern sourcePlace programPlace;	/* 9A2Eh: where the program stands */
extern address programAt;		/* 9CDCh */
extern address lineAfter;		/* 9CE0h: lineRangeAddress() leaves here where the line ends ... */
extern sourcePlace nextLinePlace;	/* 9CF0h: ... and what comes there; line 0 when nothing is known */
int far pascal placeOf(address *at, sourcePlace *p);
char far pascal symbolicAddress(address *at, char *to, char what);
int far pascal lineRangeAddress(address *at, unsigned *start, int *length);
symbol far * far pascal globalSymbolAtAddress(address *at);
int far pascal codeOfLine(address *to, sourcePlace *p);
moduleRecord far * far pascal moduleRecordOf(address *at);
int far pascal compareLine(unsigned offset, lineRecord far *line);
segmentRecord far * far pascal segmentHoldingAddress(address *at);
symbol far * far pascal findSymbolAt(address *at, int module);
symbol far * far pascal lookInSegments(address *at, segmentIndex far *s);
int far pascal whichModule(address *at);
int far pascal compareWithSymbol(address *at, symbol far *s);
int far pascal compareIndexEntry(unsigned offset, unsigned far *entry);
int far pascal compareWithSegment(address *at, segmentRecord far *s);
int far pascal nameAddress(address *at, char *to, char what);
#define NAME_ANY	-1		/* what nameAddress() may give, and does: 0 for nothing */
#define NAME_GLOBAL	1		/* a global symbol */
#define NAME_IN_MODULE	2		/* one of a module, with the module's name */
#define NAME_LINE	3		/* a line */

/* ---- lists of names (NAMELIST.C, ovr143) */
list * far namesBeginning(char *with);
int far pascal comparePrefix(char *prefix, unsigned far *number);
int far matchCount(void);
unsigned far pascal symbolSegmentNumber(symbol far *s);	/* ovr141 */
symbol far * far pascal symbolByAddress(int number, int module);	/* ovr142 */
extern char *separators[];		/* by language - 1: between module, file and line */
extern char lineFormat[], addressFormat[];
extern address lastLineAddress;		/* 9894h: the last address whose line was looked up, for LOOKUP.C */
extern segmentRecord segmentBefore;	/* 97B8h: the one of the last address */
extern int segmentFoundNumber;		/* 9898h: its number, or 0 */
extern int moduleOfLastLine;		/* 98F4h: and what was found: module, */
extern int fileOfLine;		/* file (its number among all) */
extern int recentLine;			/* and line; negative when the address is inside the line */

#define nextSymbol(s, n) (tablesInFile ? symbolEntryAt(++(n)) : (s) + 1)

/* ---- names in the language of the current module (ovr077) */
int far pascal isNameStart(char c);
int far pascal isNameCharacter(char c);

#endif
