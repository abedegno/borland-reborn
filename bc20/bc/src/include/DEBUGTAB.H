/* DEBUGTAB.H: the debugger of the IDE: the symbol table that TLINK writes with /v, where its parts are, and what the debugger
   knows of the stopped program. The records are those of bc20/td/src/include/SYMTAB.H, with the bit fields of bc20/tdump.

   A record is asked for by its number, which counts from 1; 0 means none. Each table is one block of memory, whose segment
   is in a _seg pointer here. When the tables do not fit into memory (tablesInFile), only modules, files, segments, correlations
   and parents are such blocks; readRecord() reads the others in pages from the program's file, and the record that it returns
   stays only until other ones have been asked for. */
#ifndef DEBUGTAB_H
#define DEBUGTAB_H
#include <dos.h>

typedef struct {
	unsigned magic;
	unsigned version;		/* 0x0209 is 2.09 */
	long nameBytes;
	unsigned names;
	unsigned types;
	unsigned members;
	unsigned symbols;
	unsigned globals;		/* the first symbols are these */
	unsigned modules;
	unsigned locals;
	unsigned scopes;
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

typedef struct {			/* behind it since version 2.09 */
	unsigned classes;
	unsigned parents;
	unsigned globalClasses;
	unsigned overloads;
	unsigned scopeClasses;
	unsigned moduleClasses;
	unsigned coverageOffsets;	/* since version 3.00 */
	long names;			/* where the names are, from the end of this record */
	char later[14];
} debugExtension;

typedef struct {
	unsigned name;
	unsigned type;
	unsigned offset;		/* or the register, the distance from BP, the constant */
	unsigned segment;
	struct {
		unsigned class:3;		/* SC_ */
		unsigned hasReturn:1;		/* a function: returnWords is valid; a local variable: it is a parameter */
		unsigned returnWords:3;		/* a function: how many words lie between BP's place and the return address */
		unsigned unused:1;
	} flags;
} symbol;
#define SC_STATIC	0
#define SC_ABSOLUTE	1
#define SC_AUTO		2
#define SC_PASCAL_VAR	3		/* on the stack: the address of the variable */
#define SC_REGISTER	4
#define SC_CONSTANT	5
#define SC_TYPEDEF	6
#define SC_TAG		7

typedef struct {
	unsigned name;
	unsigned char language;		/* LANGUAGE_ */
	struct { unsigned model:3, other:5; } options;	/* model: 0 to 5: tiny to huge */
	unsigned symbols;
	unsigned symbolCount;
	unsigned files;
	unsigned fileCount;
	unsigned correlations;
	unsigned correlationCount;
} moduleRecord;
#define LANGUAGE_CPP	5

typedef struct {
	unsigned name;
	long time;
} sourceFile;

typedef struct {
	unsigned number;
	unsigned offset;
} lineRecord;
#define BLOCK_SIZE(n)	((n) + sizeof(nameBlock) + 8 - 1 & ~7)	/* for a name of N bytes */
#define LINES_IN_PAGE	16		/* the table of lines is read in groups of so many */

typedef struct {
	unsigned symbols;
	unsigned symbolCount;
	unsigned parent;
	unsigned function;		/* its symbol, or one of the next */
	unsigned offset;
	unsigned length;
} scope;
#define NO_FUNCTION	0xFFFF		/* function: a scope in a function of a class; symbolCount and offset lead to it (inferred) */

typedef struct {
	unsigned module;
	unsigned segment;
	unsigned offset;
	unsigned length;
	unsigned scopes;
	int scopeCount;
	unsigned correlations;
	unsigned correlationCount;
} segmentRecord;

typedef struct {			/* the lines that one file has in one segment */
	unsigned segment;
	unsigned file;
	unsigned lines;
	unsigned lineCount;
} correlation;

typedef struct {			/* a type; some take two records */
	unsigned char id;		/* TID_ */
	unsigned name;
	unsigned size;
	unsigned info:7;		/* a function: how it is called. FAR_CALL */
	unsigned varargs:1;
	unsigned to;			/* the type it points to, returns, has as elements ... */
} typeRecord;
#define CLASS_OF(t)	(*(unsigned far *)((t) + 1))	/* of a member function: its second record */
#define TID_VOID	0
#define TID_PSTR	3		/* a string of Pascal: its length comes first */
#define TID_SCHAR	4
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
#define TID_NEAR386	0x18
#define TID_FAR386	0x19
#define TID_ARRAY	0x1A
#define TID_PARRAY	0x1C		/* of Pascal: more[0] is the type of the index */
#define TID_STRUCT	0x1E
#define TID_UNION	0x1F
#define TID_BIG_STRUCT	0x20
#define TID_BIG_UNION	0x21
#define TID_ENUM	0x22
#define TID_NAMED_SEG	0x30		/* a pointer into a segment that has a name (inferred) */
#define TID_SET		0x25
#define TID_FUNCTION	0x23
#define TID_LABEL	0x24
#define TID_TEXT_FILE	0x26
#define TID_FILE	0x27
#define TID_BOOL	0x28
#define TID_PWORD	0x2A
#define TID_TYPEDEF	0x29		/* inferred: the record only leads on to another */
#define TID_TBYTE	0x2B
#define TID_PROTOTYPE	0x2C		/* a function whose parameters are known, too */
#define TID_SPECIAL	0x2D		/* a function of a class */
#define TID_CLASS	0x2E
#define TID_TO_MEMBER	0x33		/* a pointer to a member */
#define TID_NEAR_REF	0x34		/* references */
#define TID_FAR_REF	0x35
#define TID_WORD_BOOL	0x36
#define TID_LONG_BOOL	0x37
#define FAR_CALL	4
#define PLAIN_CHAR	2		/* the numbers of two types that every program has (inferred) */
#define PLAIN_UCHAR	8

typedef struct {
	struct { unsigned width:6, isPlace:1, last:1; } flags;	/* isPlace: no member; the next one lies at .name, if width is 0 */
	unsigned name;
	unsigned type;			/* of an enum: the value */
} memberRecord;
typedef struct {
	unsigned parents;		/* the first in the table of parents */
	unsigned parentCount;
	unsigned members;
	unsigned name;
	unsigned virtualPointer;	/* where an object has the address of its virtual table */
	unsigned char flags;		/* CLASS_ */
} classRecord;
#define CLASS_IS_STRUCT	1
#define CLASS_FAR_TABLES	2		/* the virtual table is far */
#define VIRTUAL_PARENT	0x8000		/* in a number in the table of parents: it stands for an int less than 0 */
#define CLASS_NUMBER	0x7FFF
typedef struct {			/* the type of a function of a class, two records */
	unsigned char id;
	unsigned name;
	unsigned size;
	unsigned call:7;		/* less than FAR_CALL: near */
	unsigned varargs:1;
	unsigned to;
	unsigned class;			/* a number in T_CLASSES */
	unsigned slot;			/* of a virtual function: where its address is in the virtual table */
	unsigned symbolNumber;		/* its symbol, or 0 */
	unsigned char unused;
	unsigned other:4;
	unsigned kind:4;		/* MF_ */
} functionType;
#define MF_MEMBER	1
#define MF_KNOWN	2		/* only tested */
#define MF_DYNAMIC	8		/* of Turbo Pascal: found by its number, not by its place */

/* the tables, for readRecord() */
#define T_SYMBOLS	0
#define T_SCOPES	1
#define T_TYPES		2
#define T_MEMBERS	3
#define T_LINES		4
#define T_CLASSES	5
#define T_OVERLOADS	6
#define TABLES		7

typedef struct {
	long position;			/* in the file */
	unsigned size;			/* of what is read at a time: a record, two types, 16 lines */
	unsigned pages;			/* so many are kept in memory */
	struct pageHead *first;		/* offset in pagePool of the page that was used longest ago */
	unsigned unused;
	char *name;			/* never used */
	void _seg **records;		/* the table, when it is in memory */
} tableKind;
extern tableKind tableKinds[TABLES];			/* DS:2E86 */

typedef struct pageHead {		/* a page of a table, in pagePool; the pages of a table are a ring */
	struct pageHead *next;
	struct pageHead *previous;
	unsigned number;		/* of the record */
	char *data;			/* offset in pagePool */
} pageHead;

typedef struct nameBlock {		/* a block for the text of a name in pagePool, in front of the text */
	struct nameBlock *next;
	struct nameBlock *previous;
	unsigned size;			/* with this record */
	int name;			/* its number, or -1: free */
} nameBlock;

typedef struct hashedName {		/* a name in the table by hash key */
	struct hashedName *next;
	unsigned name;
	unsigned count;			/* of the global symbols that have this name */
	unsigned *symbols;		/* offset in symbolNumbers of the first one's number */
} hashedName;
#define HASH_KEYS	1024

/* what POOL_ALLOC and the like work on */
typedef struct { void _seg *segment; unsigned size, used, freeItem; } segmentPool;

/* the program's registers, as the switch to the IDE saves them */
typedef struct {
	unsigned ax, bx, cx, dx, bp, si, di, ds, es;
	unsigned ip, cs, flags, sp, ss;
} registers;

typedef struct { int file, line; } sourceLine;

/* ---- the tables.
   The compiler puts the uninitialized variables of a file in an order that it works out from their names, not in the order of the source. Borland's
   names are not known; where no plain name gives BC.EXE's place, the plain name stands for a longer one that does */
#define frameBp		frameBpVar
#define frameSp		frameSpPlace
#define frameCs		frameCsSet
#define frameIp		ourFrameIpNow
#define frameDi		ideFrameDiSet
#define callerIp		debugCallerIpCurrent
#define callerSi		callerSiValue
#define callerDi		callerDiKnown
#define currentFunction	currentFunctionKnown
#define functionNumber		ourFunctionNumberPlace
#define memberName		memberNameSlot
#define foundNumber		debugFoundNumberPlace
#define foundScope		debugFoundScopeStore
#define moduleOfLine		moduleOfLineShared
#define segmentOfLine		ownSegmentOfLineVar
#define nameLength		ideNameLength
#define nameOffsets		ownNameOffsetsSlot
#define savedRegisters		ownSavedRegistersSet
#define symbolsLoaded		debugSymbolsLoadedItem
#define tablesInFile		tablesInFileSet
#define pagePool		pagePoolKnown
#define firstName		firstNameKnown
#define hashedNames		ideHashedNames
#define fileNames		ownFileNamesVar
#define fileNamesUsed		debugFileNamesUsedValue
#define symbolNumbers		ourSymbolNumbersVariable
#define loadSegment		ideLoadSegmentShared
#define overlaid		ownOverlaidNow
#define timeOfProgram		ideTimeOfProgram
#define DEBUG_LANGUAGE		cppProgram
#ifdef BCX
#define inServer		ownInServerVar
#endif

extern symbol _seg *symbolTable;			/* DS:A776 */
extern moduleRecord _seg *allModules;			/* DS:A73A */
extern sourceFile _seg *programFilesTable;		/* DS:A73E: name is an offset in fileNames */
extern lineRecord _seg *lineList;			/* DS:A75C */
extern scope _seg *scopesMemory;			/* DS:A734 */
extern segmentRecord _seg *segmentsTable;		/* DS:A706 */
extern correlation _seg *debugCorrelationTable;	/* DS:A736 */
extern typeRecord _seg *typeTable;			/* DS:A760 */
extern char _seg *memberTable, _seg *classList;		/* DS:A772, A74A */
extern char _seg *parentTable, _seg *overloadsOfProgram;	/* DS:A774, A730 */
extern char _seg *nameTable;				/* DS:A75E: their texts, with a 0 behind each */
extern unsigned _seg *nameOffsets;			/* DS:A76E: where each name starts: in nameTable, or longs: in the file */
extern segmentPool pagePool;					/* DS:A7C4: pages of the tables and texts of names, while tablesInFile */
extern nameBlock *firstName, *firstFreeBlock;			/* DS:A7DE, A79C: in it, the ring of texts and the ring of free blocks */
extern hashedName *_seg *nameHash;				/* DS:A838: for each key the first hashedName */
extern segmentPool hashedNames;				/* DS:A83A */
extern segmentPool symbolNumbers;				/* DS:A82E */
extern char _seg *fileNames;				/* DS:A810 */
extern unsigned fileNamesUsed;				/* DS:A82C */
extern int tablesInFile;				/* DS:A7C2 */
extern int symbolFile;					/* DS:2E66: the handle, or -1 */
extern debugHeader tableHeader;			/* DS:A84C */
extern long timeOfProgram;				/* DS:A87C: of its file */
extern int loadSegment;					/* DS:A7D8: where the program was loaded */
extern unsigned char DEBUG_LANGUAGE;			/* DS:A72C: 1 when a part of the program is in C++. bcc/src has it by this name */
extern unsigned char symbolsLoaded;				/* DS:A73C */
extern int overlaid;					/* DS:A816 */
extern unsigned (far *moduleOverlay)(void);			/* DS:A7FC: the program's __ISOVERLAYMOD */

/* ---- LOADSYM.C, 1307 */
/* the results of loadSymbols(): .file is -1 and .line is one of these, or an error of loadProgram() */
#define NO_SYMBOLS	(-1)
#define NOT_FOUND	(-2)
#define NOT_A_PROGRAM	(-3)
#define NO_MEMORY	(-4)
#define WRONG_SYMBOLS	(-5)
#define WINDOWS_PROGRAM	(-9)
sourceLine loadSymbols(char far *file, unsigned paragraphs);
sourceLine near failLoading(int error);
void closeSymbols(void);
int indexGlobals(void);

/* ---- the frames of the functions on the stack */
extern registers savedRegisters;			/* DS:A778 */
extern registers far *programRegisters;			/* DS:18FC */
extern unsigned frameBp, frameSp, frameCs, frameIp;	/* DS:A702, A718, A704, A708: of the function in question */
extern unsigned far *frameSi, far *frameDi;			/* DS:A754, A758: where its SI and DI are */
extern unsigned callerBp, callerSp, callerCs, callerIp;	/* DS:A722, A732, A724, A72A: of the function that called it */
extern unsigned far *callerSi, far *callerDi;		/* DS:A70C, A710 */
extern symbol currentFunction;				/* DS:A740 */
extern unsigned functionNumber;				/* DS:A738: its symbol, or 0 */

/* ---- the place whose names are looked up (set by INSPITEM.C: inferred) */
typedef struct {
	moduleRecord *module;
	unsigned scopeNumber;
	unsigned function;		/* the function that it is in */
	struct { unsigned hasModule:1, inFrame:1, unused:6; } flags;
} debugPlace;
extern debugPlace inspectedPlace;			/* DS:A71A */
#define currentModule	inspectedPlace.module
#define currentScope	inspectedPlace.scopeNumber
#define scopeFunction	inspectedPlace.function
#define placeFlags	inspectedPlace.flags
extern debugPlace DEBUG_PLACE;				/* DS:A74C: where the program stands */
#define outerScope	DEBUG_PLACE.scopeNumber		/* where getInstance() begins without another scope (inferred) */

/* ---- answers of SYMBOLS.C */
extern sourceLine matchingLine;				/* DS:A6EC */
extern symbol symbolsFound[2];				/* DS:A6F0. One variable: the second record lies on an odd address */
#define foundSymbol	symbolsFound[0]
#define foundThis	symbolsFound[1]		/* DS:A6F9 */
extern char far *memberName;				/* DS:A714 */
extern int foundNumber;					/* DS:A728: the number of foundSymbol; 0: not found; -1: found, but it has no value here */
extern unsigned foundScope;				/* DS:A72E */
extern moduleRecord far *moduleOfLine;			/* DS:A762 */
extern segmentRecord far *segmentOfLine;		/* DS:A766 */
extern unsigned nameLength;				/* DS:A76A: of the name of the last hashName() */
extern unsigned nearbyLine;				/* DS:A76C */
extern int outOfScope;					/* DS:A770 */
extern char nameText[];					/* DS:B794 */

/* ---- SYMBOLS.C */
sourceLine startLineOf(char far *name);
int hasLines(unsigned segment);
unsigned nearestAt(unsigned first, unsigned count, unsigned segment, unsigned offset, unsigned low, symbol far *to);
unsigned blockWithOffset(segmentRecord far *where, unsigned offset, scope _ss *to);
int lookUpFile(char far *name, unsigned line);
int filesCount(void);
void setFileName(unsigned number, char far *name);
char far * getFileName(unsigned number);
void far * readEntry(int table, unsigned number, void _ss *to);
void far * readRecord(int table, unsigned number, void _ss *to);
int addressOfStart(sourceLine line, void far * far *to);
sourceLine lookUpLine(void far *address, void far * far *start, unsigned far *length);
#define SYMBOL_ROOM	66		/* for the name of a symbol, with its 0 */
char far * loadName(unsigned number);
char far * nameOf(unsigned number);
unsigned hashName(char far *name);
symbol * searchScope(unsigned first, unsigned count, char *name, hashedName *hashed, int tags, symbol _ss *to);
symbol * lookInRange(unsigned first, unsigned count, char *name, hashedName *hashed, int tags, symbol _ss *to);
symbol * getInstance(unsigned scopeNumber);
symbol * findSymbol(char far *name, int locals, int others, int tags, symbol _ss *to);
unsigned mapOverlay(unsigned segment);
char loadByte(char far *at);
void storeByte(char far *at, char value);
unsigned loadWord(void far *at);
void storeWord(void far *at, unsigned value);
long loadLong(void far *at);
void storeLong(void far *at, long value);
int textSize(char far *text);
/* ---- FRAMES.C */
segmentRecord far * findSegment(unsigned segment, unsigned offset);
unsigned whichFunction(unsigned segment, unsigned offset, int isFunction, symbol far *to);
void firstFrame(void);
int nextFrame(void);

/* the offset of record N in its segment, as a near pointer to be added to the _seg pointer */
#define NEAR_RECORD(type, n)	((type *)0 + (n) - 1)

/* A field of the record at P, a near pointer, in a table. The address of the field is a near pointer too, and is added to the _seg
   pointer */
#define FIELD(table, p, field)	(*((void _seg *)(table) + &(p)->field))

/* the text at an offset in a segment of texts */
#define TEXT_AT(segment, offset)	((char far *)(char huge *)((segment) + (offset)))
#define NAME_POSITIONS	((long _seg *)nameOffsets)

/* the macro of DOS.H as it was before Borland C++ 2.0 */
#define FAR_POINTER(segment, offset)	((void far *)((unsigned long)(segment) << 16 | (unsigned)(offset)))
/* ---- COPYPROG.C (0EBC) */
extern void forgetProgram(void);				/* 0004: there is none, and no symbols */
extern void copyProgram(void far *to, void far *from, unsigned n);	/* 0014: from or to the debugged program */
extern void outOfMemoryInCompiler(void);			/* 0113 */

/* ---- The memory of the program. BC.EXE reads and writes it like its own. BCX.OVY runs in protected mode under the loader, BCX.EXE, while
   the program runs in real mode: an address in the program has a paragraph, for which the IDE must first get a selector. haveExtended is
   set then. The compiler's evaluator wants an address of the program for everything, therefore the registers, and a value that has no
   address, are also in memory of the loader below 1M; it gives their addresses when a program is loaded (LOADPROG.ASM, BCXSERV.INC) */
#ifdef BCX
extern signed char haveExtended;				/* DS:001A */
extern int inServer;						/* 1 while the IDE answers a request of the loader (RUNDEBUG.ASM): it cannot be asked then */
extern void far *serverBlock;					/* room for a value */
extern registers far *serverRegisters;				/* the program's registers, as the loader has them */
extern registers far *serverCopy;				/* room for savedRegisters */
extern void storeInProgram(void far *to, void far *from, unsigned n);	/* only TO is an address of the program */
extern void readProgram(void far *to, void far *from, unsigned n);	/* only FROM is one */
#define PROGRAM_BYTE(at)	((unsigned char)loadByte(at))
#define PROGRAM_WORD(at)	loadWord(at)
#define PROGRAM_LONG(at)	loadLong(at)
#define READ_VALUE(to, at, inIde, n)	if (!(inIde)) readProgram(to, at, n); else copyProgram(to, at, n)
#define SERVE_OVERLAY_HOOK	0x1105		/* functions of the loader's int 41h, for BX: DX:AX = the hook for the program's overlay manager */
#define SERVE_CALL		0x1106		/* calls DX:CX, a function of the program, with AX */
#else
#define storeInProgram	copyProgram
#define readProgram	copyProgram
#define PROGRAM_BYTE(at)	(*(unsigned char far *)(at))
#define PROGRAM_WORD(at)	(*(unsigned far *)(at))
#define PROGRAM_LONG(at)	(*(long far *)(at))
#define READ_VALUE(to, at, inIde, n)	copyProgram(to, at, n)
#endif

#endif
