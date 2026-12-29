/* SYMTAB.H: the symbol table that TLINK writes with /v, and what the debugger keeps beside it: TABPAGES.C, NUMBEROF.C, DISKTAB.C

   A record is asked for by its number, which counts from 1; 0 means none. The tables may be in memory, in
   expanded memory, or partly in the file (tablesInFile). In the last two cases the record that a function
   gives back stays only until the next one is asked for; holdPageOrMark() and switchToPage() go round code
   that must not disturb its caller's record. */
#ifndef SYMTAB_H
#define SYMTAB_H

#include "TDWNAMES.H"
#include "TYPES.H"
#include "EMS.H"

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
	int modules;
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
	char later[14];			/* 32 bytes are kept */
} debugExtension;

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
	int correlationCount;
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
	int correlationCount;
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
	long nameOffsets;		/* from here on made by the debugger: where each name starts */
	long globalsByName;		/* the numbers of the global symbols */
	long sortedNames;		/* the numbers of all names */
	unsigned far *modulesByName;
#ifdef PROFILER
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
#define T_CLASSES	14
#define T_PARENTS	15
#define T_OVERLOADS	16
#define T_SCOPE_CLASSES	17
#define T_MODULE_CLASSES 18
#define T_COVERAGE	19
#define T_COVERAGE_OFFSETS 20

typedef struct {
	int position;			/* the field of symbolTables */
	int size;			/* of a record */
	char onDisk;			/* stays in the file while tablesInFile */
} tableKind;
extern tableKind tableKinds[];
#if defined(TDW) || defined(TD286)
typedef struct tableBlock {		/* a piece of a table, less than 64K, as a pointer does not reach further in protected
				   mode. A long table has several. TDW.EXE and TD286.EXE */
	long start;			/* its place in the tables, counted as the numbers of symbolTables */
	unsigned size;
	char far *memory;
	struct tableBlock *next;
} tableBlock;
#define TABLES		21
extern tableBlock *tableBlocks[TABLES];	/* the first one of each table */
#endif

extern symbolTables *symbolTable;	/* the current symbol table */
extern debugHeader headerOfSymbols;	/* its header */
extern debugExtension debugExtra;
extern symbolTables tablesOfSymbols;	/* symbolTable points to it */
extern char tablesInFile;		/* symbols, lines, scopes, types, members and names stay in the file */

/* ---- records by their numbers, and pages of the tables in expanded memory (TABPAGES.C; NUMBEROF.C) */
extern unsigned char currentPage;	/* the first of the four in the frame, or NO_PAGE */
#define NO_PAGE		0xFF
int far pascal pageOfPosition(long position);
long far recordPositionInFile(int number, int table);
void far * far pascal recordAt(int number, int table);
#if defined(TDW) || defined(TD286)
void far * far pascal placeInBlocks(long position, int table);
#endif
void far loadSymbolPages(void);
int far holdPageOrMark(void);
void far pascal switchToPage(int pageOrMark);
void far startPages(void);
void far * far pascal followingPage(void far *p);
int far pascal numberOfRecord(void far *record, int table);

/* ---- tables that stay in the file (DISKTAB.C) */
void near pascal readBytes(int file, long position, char *to, int size);
void far * far pascal diskRecord(long position, int size, int table);
int far openTables(int file, unsigned long nameOffsets, unsigned long end);
int far pascal numberInFile(int table, long start, int size);
int far saveMark(void);
void far pascal restoreRecord(int mark);
void far pascal forgetMark(int mark);
extern int loadSegment;			/* where the program was loaded, while tablesInFile; otherwise 0 */

#define PAGE_SIZE	0x4000		/* of expanded memory */
#define AT(field)	((int)&((symbolTables *)0)->field)

#endif
