/* SYMTAB.H: the symbol table that TLINK writes with /v, and what the debugger keeps beside it: TABPAGES.C, NUMBEROF.C, DISKTAB.C

   A record is asked for by its number, which counts from 1; 0 means none. The tables may be in memory, in
   expanded memory, or partly in the file (tablesInFile). In the last two cases the record that a function
   gives back stays only until the next one is asked for; holdPageOrMark() and switchToPage() go round code
   that must not disturb its caller's record. */
#ifndef SYMTAB_H
#define SYMTAB_H

#include "TDWNAMES.H"
#include "TYPES.H"

#if (!defined(PROFILER) || defined(BC30)) && !defined(TD286)
#define KNOWS_WINDOWS			/* the symbols may be those of a Windows program, whose segments are numbers. TD286.EXE knows it, too, but
					   there it is the only kind (inferred) */
#endif

#ifdef TD286
/* match: the names on the right are those that the linker sees. In TD286.EXE the variables of all sources about the symbol
   table are in one module, and its compiler puts them in the order of a hash of their names */
#define segmentBefore		segmentSeenBefore
#define tablesOfSymbols		allTables
#define directoriesToSearch	searchPath
#define lastLineAddress		lastAddress
#define classWanted		wantedClass
#define withOverlays		hasOverlaysHere
#define spelledName		nameBufferNow
#define moduleOfLastLine	thatModuleSeen
#define fileOfLine		sourceFileNow
#define recentLine		lastLineNumber
#define chosenModule		chosenModuleHere
#endif

#if defined(BC30) && !defined(TD286)
#define HOW_MANY		unsigned		/* match: from 3.0 on these are compared without a sign */
#else
#define HOW_MANY		int
#endif

/* ---- the records in the file. DEBUGTAB.H of ../tdump has the same with bit fields */
typedef struct {
	unsigned magic;
	unsigned version;		/* 0x0209 is 2.09 */
	long nameBytes;
	unsigned names;
	unsigned types;
	unsigned members;
	unsigned symbols;
	int globals;			/* the first symbols are these */
	HOW_MANY modules;
	unsigned locals;
	int scopes;
	unsigned lines;
	unsigned files;
	unsigned segments;
	unsigned correlations;
	long imageSize;
	void far *hook;
	unsigned char flags;		/* DF_ */
	unsigned stringSegment;		/* from here on since version 2.09 */
	unsigned dataCount;
	char unused;
	unsigned extensionSize;
} debugHeader;
#define VERSION_2_09	0x0209		/* debugHeader.version */
#define VERSION_3_00	0x0300		/* 3.00, the newest version that is read. From it on there are tables behind the data, and a unit
					   of Turbo Pascal has two sizes at the start of a virtual table */
#ifdef BC30
#define VERSION_3_10	0x0310		/* the newest version that Turbo Debugger 3.0 reads. Before the names it has the options that the
					   compiler had for each module */
#endif
#define DF_CASE		1		/* linked with small and capital letters apart */
#define DF_OVERLAYS	2		/* Turbo Pascal overlays */
#define DF_CPP		4		/* the debugger's own: a module is in C++ */
#define DF_UNDERBAR	0x10		/* the debugger's own: names end in _, as "main_" does */

typedef struct {			/* behind it since version 2.09 */
	unsigned classes;
	unsigned parents;
	unsigned globalClasses;
	unsigned overloads;
	unsigned scopeClasses;
	unsigned moduleClasses;
	unsigned coverageOffsets;	/* since version 3.00 */
	long names;
#ifdef BC30
	unsigned browserEntries;	/* since version 3.10 */
	unsigned optimizedSymbols;
	unsigned debugFlags;
	char later[6];			/* 30 bytes are kept */
#else
	char later[14];			/* 32 bytes are kept */
#endif
} debugExtension;
#ifdef BC30

typedef struct {			/* where a symbol is defined, for a browser */
	unsigned symbol;
	unsigned file;
	unsigned line;
} browserEntry;

typedef struct {			/* where a variable is in one part of its function: optimized code moves it */
	unsigned next;			/* the same variable's next part, or 0 */
	unsigned offset;		/* as in symbol */
	unsigned char flags;		/* SC_ */
	unsigned start;			/* the part, as offsets of the code */
	unsigned end;
} variableRange;
#endif

typedef struct {
	int name;
	int type;
	unsigned offset;		/* or the register, the distance from BP, the constant */
	unsigned segment;
	unsigned char flags;		/* SC_ */
} symbol;

#define SC_PARAMETER	8		/* set beside the class: it is a parameter */
#define SC_HAS_FRAME	8		/* the same bit of a function: it makes itself a frame. The four bits above say how many
					   words lie between the place that BP points to and the return address */
#define SC_MASK		7		/* the class of a symbol */
#define SC_STATIC	0
#define SC_ABSOLUTE	1
#define SC_AUTO		2
#define SC_PASCAL_VAR	3		/* on the stack: the address of the variable */
#define SC_REGISTER	4
#define SC_CONSTANT	5
#define SC_TYPEDEF	6
#define SC_TAG		7
#define classOf(s)	((s)->flags & SC_MASK)
#define IMPORTED	0x8000		/* in symbol.segment: in another module of a Windows program; offset is
					   that module's name, and the other bits are the symbol's number there */
#define IMPORT_SYMBOL	0x3FFF		/* that number */

typedef struct {
	int name;
	unsigned char language;		/* LANGUAGE_ */
	unsigned char model;
	unsigned symbols;
	unsigned symbolCount;
	unsigned files;
	unsigned fileCount;
	unsigned correlations;
	HOW_MANY correlationCount;
} moduleRecord;
#define LANGUAGE_C	1
#define LANGUAGE_PASCAL	2
#define LANGUAGE_BASIC	3
#define LANGUAGE_ASM	4
#define LANGUAGE_CPP	5

typedef struct {
	int name;
	long time;
} sourceFile;

typedef struct {
	int number;
	unsigned offset;
} lineRecord;

typedef struct {
	unsigned symbols;
	unsigned symbolCount;
	unsigned parent;
	unsigned function;		/* its symbol, or one of the next */
	unsigned offset;
	unsigned length;
} scope;
#define SCOPE_UNIT	0xFFFF		/* everything in a Turbo Pascal unit (inferred). The first scopes are these */
#define SCOPE_ALIAS	0xFFFE		/* stands for the scope whose number is in symbols */

typedef struct {
	unsigned module;
	unsigned segment;
	unsigned offset;
	unsigned length;
	unsigned scopes;
	unsigned scopeCount;
	unsigned correlations;
	HOW_MANY correlationCount;
} segmentRecord;

typedef struct {			/* the lines that one file has in one segment */
	unsigned segment;
	unsigned file;
	unsigned lines;
	unsigned lineCount;
} correlation;

/* ---- where the tables are */
typedef struct {			/* the symbols that lie in one segment, by address, while tablesInFile */
	unsigned segment;
	unsigned first;		/* the number of the first one in the whole index */
	unsigned count;
	unsigned far *offsets;
	unsigned char last;	/* no other segment follows */
} segmentIndex;

typedef struct {			/* symbols in another order than that of their numbers */
	unsigned byAddress;		/* how many have an address, for a module */
	unsigned byName;		/* how many, for a unit */
	unsigned symbols[1];
} sortedSymbols;

#ifdef BC30
typedef struct {			/* the first ones with one hash of their names; 0 for none */
	unsigned name;
	unsigned link;			/* the symbol's, its place in symbolChains */
} nameBucket;

typedef struct {
	unsigned number;		/* of the symbol */
	unsigned next;			/* the place in symbolChains of the next one with the same hash, or 0 */
} symbolLink;

#endif
typedef struct {
	char far *start;		/* the tables; the numbers below are distances from it. First come the symbols */
	long modules;
	long files;
	long lines;
	long scopes;
	long segments;
	long correlations;
	long types;
	long members;
	long names;			/* their texts, with a 0 behind each */
	long data;
	long classes;			/* from here on since version 2.09 */
	long parents;
	long overloads;
	long scopeClasses;
	long moduleClasses;
	long coverage;			/* since version 3.00 */
	long coverageOffsets;
#ifdef BC30
	long browserEntries;		/* from here on since version 3.10 */
	long variableRanges;
	long compilerOptions;		/* a long for each module */
#endif
	long nameOffsets;		/* from here on made by the debugger: where each name starts */
	long globalsByName;		/* the numbers of the global symbols */
	long sortedNames;		/* the numbers of all names */
#ifdef BC30
	long nameBuckets;		/* from here on for the search by a hash of the name (NAMEHASH.C) */
	long nameChains;		/* for each name the number of the next one with the same hash */
	symbolLink far *symbolChains;	/* the same for the global symbols, and those of the units behind them */
	unsigned buckets;		/* a power of 2 */
#endif
	unsigned far *modulesByName;
#ifdef PROFILER
#ifdef BC30
	unsigned far *segmentsByCoverage;	/* how many blocks (coverageOffsets) each segment has */
#endif
	long far *moduleTicks;		/* for each module, how often the timer found the program in it */
#endif
	sortedSymbols far * far *moduleSymbols;		/* while tablesInFile as many segmentIndex pointers follow */
	sortedSymbols far * far *unitSymbols;		/* the same */
	unsigned globalCount;		/* in globalsByName; as many are in the index by address */
	unsigned firstWithAddress;	/* the first global symbol that has an address */
	unsigned units;			/* scopes with SCOPE_UNIT */
	segmentIndex far *globalIndex;
	char unknown106[48];		/* nothing uses it */
} symbolTables;

/* the numbers of the tables, for recordAt() and numberOfRecord() */
#define T_SYMBOLS	0
#define T_MODULES	1
#define T_FILES		2
#define T_LINES		3
#define T_SCOPES	4
#define T_SEGMENTS	5
#define T_CORRELATIONS	6
#define T_TYPES		7
#define T_MEMBERS	8
#define T_NAMES		9
#define T_DATA		10
#define T_NAME_OFFSETS	11
#define T_GLOBALS_BY_NAME 12
#define T_SORTED_NAMES	13
#ifdef BC30
#define T_NAME_BUCKETS	14
#define T_NAME_CHAINS	15
#endif
#define T_CLASSES	BY_VERSION(14, 16)
#define T_PARENTS	BY_VERSION(15, 17)
#define T_OVERLOADS	BY_VERSION(16, 18)
#define T_SCOPE_CLASSES	BY_VERSION(17, 19)
#define T_MODULE_CLASSES BY_VERSION(18, 20)
#define T_COVERAGE	BY_VERSION(19, 21)
#define T_COVERAGE_OFFSETS BY_VERSION(20, 22)
#ifdef BC30
#define T_BROWSER	23
#define T_VARIABLE_RANGES 24
#define T_COMPILER_OPTIONS 25
#endif

typedef struct {
	int position;			/* the field of symbolTables */
	int size;			/* of a record */
	char onDisk;			/* stays in the file while tablesInFile */
} tableKind;
extern tableKind tableKinds[];
#if defined(TDW) || defined(TD286) || defined(BC30)
typedef struct tableBlock {		/* a piece of a table, less than 64K, as a pointer does not reach further in protected
				   mode. A long table has several. TDW.EXE and TD286.EXE */
	long start;			/* its place in the tables, counted as the numbers of symbolTables */
	unsigned size;			/* in 3.0 it may be 0, for 64K */
	char far *memory;
	struct tableBlock *next;
} tableBlock;
#define TABLES		BY_VERSION(21, 26)
#endif

extern symbolTables *symbolTable;	/* the current symbol table */
/* match: ADDRLOOK.C has the variables from here to tablesOfSymbols, and _BSS of 3.0 shows this order of their declarations */
extern char withOverlays;	/* the program has overlays: the segments are not in order */
#if defined(BC30) && defined(TDW) && !defined(PROFILER)	/* match: between these; SYMBOLS.H says what they are */
extern int nameLength;
#endif
extern symbol far *foundSymbol;	/* by the last search */
extern debugHeader headerOfSymbols;	/* its header */
extern debugExtension debugExtra;
#if defined(BC30) && !defined(TD286)
extern long unusedLong;		/* nothing was found that uses it */
#endif
extern int chosenModule;	/* the current module, or 0 */
extern void far *lastProbe;	/* the last element that findSorted() looked at (SEARCH.C) */
#if defined(BC30) && defined(TDW) && !defined(PROFILER)	/* match: likewise */
extern list *matchingNames;
extern int charsToCompare;
#endif
#define NAME_SIZE	81
extern char spelledName[NAME_SIZE];	/* the names that the functions of SYMBOLS.H give back. Each one goes over the last one */
extern char currentLanguage;	/* LANGUAGE_: that of the current module, or 0 when it has none */
extern list *directoriesToSearch;	/* for source files: the names of the directories */
extern symbolTables tablesOfSymbols;	/* symbolTable points to it */
extern char tablesInFile;		/* symbols, lines, scopes, types, members and names stay in the file */
#if defined(BC30) && !defined(TD286)
extern int nameLength;			/* SYMBOLS.H. match: SYMLOAD.C has it behind tableBlocks and loadSegment in memory */
#endif
#if defined(TDW) || defined(TD286)
extern char symbolsInEms, symbolPageCount;	/* EMS.H */
extern tableBlock *tableBlocks[TABLES];	/* the first one of each table */
#endif
#include "EMS.H"			/* match: behind tablesInFile, for the order of the variables of TABPAGES.C */

/* ---- records by their numbers, and pages of the tables in expanded memory (TABPAGES.C; NUMBEROF.C) */
extern unsigned char currentPage;	/* the first of the four in the frame, or NO_PAGE */
#define NO_PAGE		0xFF
void far * far pascal recordAt(int number, int table);
int far holdPageOrMark(void);
void far pascal switchToPage(int pageOrMark);
#if defined(TDW) || defined(TD286)
void far * far pascal placeInBlocks(long position, int table);
#endif
#if defined(BC30) && !defined(INSTALLER)
void far * far pascal lastInBlock(void far *record, int table);	/* the last record of the block of TABLE that RECORD is in */
#endif
void far startPages(void);
void far * far pascal followingPage(void far *p);
void far loadSymbolPages(void);
void far forgetSymbolPage(void);		/* no page of the symbol table is in the frame */
int far pascal pageOfPosition(long position);
long far recordPositionInFile(int number, int table);
int far pascal numberOfRecord(void far *record, int table);

/* ---- tables that stay in the file (DISKTAB.C) */
void far * far pascal diskRecord(long position, int size, int table);
int far openTables(int file, unsigned long nameOffsets, unsigned long end);
int far pascal numberInFile(int table, long start, int size);
int far saveMark(void);
void far pascal restoreRecord(int mark);
void far pascal forgetMark(int mark);
void near pascal readBytes(int file, long position, char *to, int size);
extern int loadSegment;			/* where the program was loaded, while tablesInFile; otherwise 0 */

#define PAGE_SIZE	0x4000		/* of expanded memory */
#define AT(field)	((int)&((symbolTables *)0)->field)

#endif
