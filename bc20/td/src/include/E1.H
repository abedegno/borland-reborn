/* E1.H: package E1: the symbol table that TLINK writes with /v, and what the debugger keeps beside it

   A record is asked for by its number, which counts from 1; 0 means none. The tables may be in memory, in
   expanded memory, or partly in the file (tablesOnDisk). In the last two cases the record that a function
   gives back stays only until the next one is asked for; holdPageOrMark() and switchToPage() go round code
   that must not disturb its caller's record. */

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
} debugExtension;

typedef struct {
	int name;
	int type;
	unsigned offset;		/* or the register, the distance from BP, the constant */
	unsigned segment;
	unsigned char flags;		/* SC_ */
} symbol;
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

typedef struct {			/* a type of the kind TID_MEMBER_FUNCTION: two records */
	typeRecord type;		/* its unknown8[0] is the type of the class */
} memberFunction;

/* ---- where the tables are */
typedef struct {			/* the symbols that lie in one segment, by address, while tablesOnDisk */
	unsigned segment;
	unsigned first;			/* the number of the first one in the whole index */
	unsigned count;
	unsigned far *offsets;
	unsigned char last;			/* no other segment follows */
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
	sortedSymbols far * far *moduleSymbols;		/* while tablesOnDisk as many segmentIndex pointers follow */
	sortedSymbols far * far *unitSymbols;		/* the same */
	unsigned globalCount;		/* in globalsByName; as many are in the index by address */
	unsigned firstWithAddress;	/* the first global symbol that has an address */
	unsigned units;			/* scopes with SCOPE_UNIT */
	segmentIndex far *globalIndex;
	char unknown106[48];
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
	char onDisk;			/* stays in the file while tablesOnDisk */
} tableKind;
extern tableKind tableKinds[];

extern symbolTables *symbolTable;	/* the current symbol table */
extern debugHeader debugInfo;		/* its header */
extern debugExtension debugMore;
/* symbols.tsv has this byte under a name that does not fit; without the next line tablesOnDisk can take its place */
extern char tablesOnDisk;		/* symbols, lines, scopes, types, members and names stay in the file */

/* ---- pages of the tables in expanded memory (TABPAGES.C, ovr086; NUMBEROF.C, ovr087) */
extern char symbolsInEms;
extern char symbolPages;		/* how many pages they have */
extern unsigned emsSegment;
extern int symbolsEms;
extern unsigned char currentPage;	/* the first of the four in the frame, or NO_PAGE */
#define NO_PAGE		0xFF
int far pascal pageOfPosition(long position);
long far recordPositionInFile(int number, int table);
void far * far pascal recordAt(int number, int table);
void far loadSymbolPages(void);
int far holdPageOrMark(void);
void far pascal switchToPage(int pageOrMark);
void far startPages(void);
void far * far pascal followingPage(void far *p);
void far forgetSymbolPage(void);
int far pascal numberOfRecord(void far *record, int table);

/* ---- tables that stay in the file (DISKTAB.C, ovr119) */
void near pascal readBytes(int file, long position, char *to, int size);
void far * far pascal diskRecord(long position, int size, int table);
int far openTables(int file, unsigned long nameOffsets, unsigned long end);
int far pascal numberInFile(int table, long start, int size);
int far saveMark(void);
void far pascal restoreRecord(int mark);
void far pascal forgetMark(int mark);
extern int loadSegment;			/* where the program was loaded, while tablesOnDisk; otherwise 0 */

/* ---- records by number (RECORDS.C, ovr139) */
#define NAME_SIZE	81
extern char nameBuffer[NAME_SIZE];	/* the names that these functions give back */
typedef struct {			/* a line of the source */
	int module;
	int file;			/* counts from 0 among the files of the module */
	int line;
} sourcePlace;
extern char language;			/* LANGUAGE_: of expressions, now */
extern char moduleLanguage;
extern int currentModule;
extern unsigned char nameCase;			/* CASE_ */
#define CASE_EXACT	0
#define CASE_SMALL	1		/* all names are changed to small letters */
#define CASE_CAPITALS	2		/* or to capitals */
typedef struct {			/* two records of the table */
	typeRecord type;
	char rest[2];
} typeBuffer;
extern typeBuffer firstTypes[];	/* types that the debugger makes itself */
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
typeRecord far * far pascal typeNumbered(int number);
#define PAGE_SIZE	0x4000		/* of expanded memory */
#define AT(field)	((int)&((symbolTables *)0)->field)

/* ---- expanded memory (seg005) */
void far pascal mapPage(int handle, unsigned page, char framePage, unsigned char pages);

/* ---- far strings and files (seg023) */
int far pascal farStrcmp(char far *a, char far *b);
int far pascal farStrlen(char far *s);
int far pascal farMemcmp(void far *a, void far *b, int n);
void far pascal farStrcpy(char far *to, char far *from);
void far pascal farMemmove(void far *to, void far *from, unsigned n);
int far pascal farRead(int file, void far *to, long n);
void far * far newFarBlock(unsigned long size);		/* MEMORY.C */

/* ---- searches (SEARCH.C) */
extern void far *lastProbe;		/* the last element that findSorted() looked at */
void far * far pascal findFirst(void *key, char far *element, int count, int size, comparison compare);
void far * far pascal findSorted(void *key, char far *array, int count, int size, comparison compare);

/* ---- the program */
int far isWindows(void);			/* seg021: a Windows program is loaded */
char * far programPath(void);		/* seg040 */
int far pascal compareNumbers(unsigned a, unsigned b);	/* seg022: -1, 0 or 1 */

/* ---- the modules of a Windows program and its libraries (seg047). They are numbered from 1 */
void far importAddress(char *module, int number, address *to);
int far windowsModules(void);
int far moduleHasSymbols(int number);		/* bit 0 of its flags */
int far moduleRejected(int number);		/* bit 2: rejectModule() was called */
void far rejectModule(int number);
int far moduleHandle(int number);
char * far dllName(int number);
int far moduleOfSegment(unsigned segment);
extern int symbolsModuleHandle;			/* the module that the symbol table belongs to */

/* ---- file names (ovr075) */
char * far pascal pathAndName(char *directory, char *name);
int far pascal fileFound(char *name);
char * far pascal nameIn(char *name);

/* ---- elsewhere */
int far pascal hasSymbolFile(char *name);	/* ovr089 */
int far loadSymbolTable(char *name, char quiet);	/* ovr105 */
void far showLanguage(void);			/* ovr105: in the menu */
int far pascal isMemberFunction(typeRecord far *type);	/* ovr114 */
int far pascal readableName(char *name, char *to, int size, char *className, char *member, int withArguments);	/* ovr072 */
unsigned far pascal symbolSegmentNumber(symbol far *s);	/* ovr141 */
extern list *sourceDirectories;
extern char chosenLanguage;			/* LANGUAGE_, or 0: that of the module */
extern char dotText[];				/* "." */
extern char colonsText[];			/* "::" */
symbol far * far pascal symbolByAddress(int number, int module);	/* ovr142 */

/* ---- the run-time library's */
char *strrchr(char *s, int c);
int stricmp(char *a, char *b);
char *strncat(char *to, char *from, unsigned n);
long lseek(int file, long position, int from);

/* ---- symbols and scopes (SYMBOLS.C, ovr142) */
#define LONGEST_SYMBOL	130		/* as much of a name as is looked at */
extern int prefixLength;		/* not 0: looks for all names that begin with so many characters */
extern list *matches;			/* the symbols found then, by their numbers */
extern char wantedClass;		/* 0: anything but typedefs and tags; otherwise only this SC_ */
extern char membersToo;			/* compareSymbol() also finds member functions */
extern symbol far *foundSymbol;		/* by the last search */
extern int nameLength;			/* of a name of the program that is compared */
extern unsigned char startAtEntry;	/* the configuration: do not go on to main() */
extern address programEntry;		/* where the program begins */
extern unsigned programStack;		/* its SS */
extern address programCounter;		/* its CS:IP */
extern char programOverlaid;		/* the program has overlays: the segments are not in order */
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
extern sourcePlace currentPlace;	/* 9A2Eh: where the program stands */
extern address programAt;		/* 9CDCh */
extern address nextLineAt;		/* 9CE0h: lineRangeAddress() leaves here where the line ends ... */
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

/* ---- C++ and Pascal scopes, of other packages */
int far pascal findClassInModuleWithName(int module, char *name);		/* ovr114_0DC0 */
int far pascal addressOfMember(int member, address *to, int *flags);	/* ovr078_00ED */
scope far * far pascal unitScopeFor(segmentRecord far *s);		/* ovr158_0388 */
symbol far * far pascal symbolInUnit(address *at, scope far *s, char *to);	/* ovr158_026E */
int far pascal adjustSegment(unsigned *segment);			/* ovr152_0073 */
void far toNumber(address *at, address *to);	/* ovr089_237D: a selector becomes its segment's number */
int far sortingNames(void);				/* ovr089_03F8: the task that sorts the names is not ready */
extern char scratch[];
extern char hashText[];			/* "#" */
extern char noText[];			/* "" */
extern char *separators[];		/* by language - 1: between module, file and line */
extern char lineFormat[], addressFormat[];
#define TID_FUNCTION	0x23
#define TID_LABEL	0x24
#define TID_MEMBER_POINTER 0x2C		/* not known what, only that main can have it */
#define TID_NONE	0x40		/* typeKind(): no type */
int sprintf(char *to, char *format, ...);
extern symbolTables tables;		/* 97FAh: symbolTable points to it */
extern address lastLineAddress;		/* 9894h: the last address whose line was looked up, for LOOKUP.C */
extern segmentRecord lastSegment;	/* 97B8h: the one of the last address */
extern int segmentNumber;		/* 9898h: its number, or 0 */
extern int lastLineModule;		/* 98F4h: and what was found: module, */
extern int lastLineFile;		/* file (its number among all) */
extern int lastLine;			/* and line; negative when the address is inside the line */
