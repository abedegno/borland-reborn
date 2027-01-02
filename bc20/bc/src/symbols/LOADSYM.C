/* target: ovr195 */
/* opts: -mm -p -Y -Z -d -y -DIDE */
/* in 3.0: 183 at 0023 */
/* cc in 3.0: BC30 */
/* opts in 3.0: -K -d */
/* LOADSYM.C: the debugger: loads a program and its symbol table.

   TLINK writes the table behind the program's image: a header (debugHeader), since version 2.09 an extension of it, and then the
   tables one behind another, the names last. When a program has overlays, their file is in between.

   When two thirds of the free memory are enough for the tables and the program, all tables are read, each into a block of its
   own. If not, only modules, files, segments, correlations and parents are; the others stay in the file. Then pagePool holds, in
   this order: the heads of the pages of all tables (pageHead), the pages, and NAMES_SIZE bytes for the texts of names. The
   global and local symbols are read once in groups, to make the hash table: for each name that a symbol has, a hashedName with
   the numbers of these symbols. */
#include <dos.h>
#include "NAMES30.H"
#include "RTL.H"
#include "DATA.H"
#include "OVL.H"
#include "IDE.H"
#include "HEAPPOOL.H"
#include "FILENAME.H"
#include "LOADPROG.H"
#include "IDEMEM.H"
#include "EVALUATE.H"
#include "DEBUGTAB.H"
#include "CATCH.H"
#include "INSPITEM.H"
#include "VERSION.H"

extern void SET_DEFAULT_OWNER_TAG(char owner);
extern unsigned char GET_DEFAULT_OWNER_TAG(void);
extern char ALLOCATE_OWNER_TAG(void);
extern void FREE_OWNER_TAG(int owner);
#ifdef BC30
extern unsigned long HEAP_SPACE_BELOW_LIMIT(void);
#else
extern long HEAP_SPACE_BELOW_LIMIT(void);
#endif
extern void POOL_SET_USED(unsigned far *pool, unsigned size);
extern void overlayHook(void);				/* the program's overlay manager calls it */

#ifdef REAL_MODE_PROGRAM
#define SPARE_BYTE	1	/* the last field of a symbol is one byte; reading it as a word must not fail at the end of the segment (inferred) */
#else
#define SPARE_BYTE	0
#endif

/* ---- the variables. ...Bytes: the size of a table; ...At, or ...Start: its place in the file. The others are in DEBUGTAB.H, which also says why some names
   stand for longer ones */
#define parentBytes		parentBytesVar
#define symbolBytes		symbolBytesVar
#define segmentBytes		segmentBytesSet
#define namesAt		namesAtVariable
#define scopesAt		theScopesAtVariable
#define modulesAt		ourModulesAtNow
#define headBytes		debugHeadBytesGlobal
#define pageBytes		debugPageBytesWord
#define symbolsAt		theSymbolsAt
#define correlationsAt		ourCorrelationsAtSet
#define membersAt		ourMembersAtCurrent
#define overloadsAt		overloadsAtWord
#define overloadBytes		overloadBytesItem
#define fileBytes		theFileBytes
#define ownerBefore		ownerBeforeKept
#define classBytes		classBytesSet
#define namesStart		ownNamesStartNow
#define lineBytes		ideLineBytesVar
#define namesSize		ideNamesSize
#define typeBytes		theTypeBytesVar
#define hashKeys		hashKeysItem
#define tablesOwner		ideTablesOwnerVar
#define memberBytes		ownMemberBytesStore

/* in the order in which 3.0 has them in _BSS, from its end */
debugHeader tableHeader;
int tablesInFile;
char _seg *fileNames;
unsigned fileNamesUsed;
int loadSegment;
int overlaid;
int hasExtension;
long timeOfProgram;
unsigned (far *moduleOverlay)(void);
segmentPool pagePool;
nameBlock near *firstFreeBlock;
nameBlock near *firstName;
hashedName near *_seg *nameHash;
segmentPool hashedNames;
segmentPool symbolNumbers;
int ownerBefore;	/* of heap blocks, when loadSymbols() was called */
int symbolsOwner;
int tablesOwner;
debugExtension optionalInfoPart;
long symbolBytes;
long moduleTableBytes;
long fileBytes;
long lineBytes;
long scopeTableBytes;
long segmentBytes;
long correlationBytes;
long typeBytes;
long memberBytes;
long classBytes;
long parentBytes;
#ifdef BC30
long browserBytes;
long rangeBytes;
#else
long overloadBytes;
#endif
long symbolsAt;
long modulesAt;
long lineTableStart;
long scopesAt;
long typeTableStart;
long membersAt;
long filesAt;
long segmentsAt;
long correlationsAt;
long namesAt;
long classTableAt;
long parentsAt;
#ifdef BC30
long browserAt;		/* not read */
long rangesAt;
#else
long overloadsAt;
#endif
unsigned _seg *hashKeys;	/* of each name */
segmentPool chainSymbolLinks;	/* lists of symbols with the same name: the next one */
segmentPool listNumbers;	/* and its number */
unsigned headBytes;
unsigned pageBytes;
unsigned hashedCount;	/* how many addSymbol() has had */
unsigned namesStart;	/* the part of pagePool for texts of names */
unsigned namesSize;	/* its size */

#define NAMES_SIZE	1024
#define MOST_NAMES	0xFFF0		/* bytes of names that are read at a time */
#define SYMBOLS_AT_ONCE	1024

/* bytes of a record */
#define MEMBER_SIZE	5
#define CLASS_SIZE	11
#ifdef BC30
#define BROWSER_SIZE	6		/* where a symbol is defined, for a browser */
/* the last table that is read */
#define LAST_TABLE	variableRanges
#define LAST_AT		rangesAt
#define LAST_BYTES	rangeBytes
#else
#define OVERLOAD_SIZE	8
#define LAST_TABLE	overloadsOfProgram
#define LAST_AT		overloadsAt
#define LAST_BYTES	overloadBytes
#endif

#define POOL(p)		((unsigned far *)&(p))
#ifdef BC30
typedef unsigned COUNTER;	/* the counts of the records were signed before */
#else
typedef int COUNTER;
#endif
#define HIGH_WORD(n)	(((unsigned *)&(n))[1])

typedef struct {
	unsigned magic;			/* EXE_MAGIC */
	unsigned bytesInLastPage;	/* 0: it is full */
	unsigned pages;			/* of 512 bytes */
	unsigned relocations, headerSize, minMemory, maxMemory, ss, sp, checksum, ip, cs;
	unsigned relocationsAt;
	unsigned overlay;
	char unused[6];
} exeHeader;
#define EXE_MAGIC	0x5A4D		/* MZ */
#define PAGE_PARAGRAPHS	32
#define NEW_EXE		0x40		/* relocationsAt of a program for Windows or OS/2 */
#define NEW_HEADER_AT	0x3CL
#define NE_MAGIC	0x454E

typedef struct {			/* in front of the overlays */
	char magic[4];			/* FBOV */
	long size;			/* behind this header */
	char unused[8];
} overlayHeader;
#define SYMBOLS_MAGIC	0x52FB
#define OVERLAYS_MAGIC	0x4246

#if !defined(TC101) && !defined(BC30)
/* match: tableKinds begins one byte later than the text needs. Perhaps the text was in a small file of its own, whose data the linker
   put here */
char thisText[6] = "this";
#endif

static int near readTable(void near *to, long position, unsigned size);
static int near initPages(void);

/* the end of loadSymbols() after an error */
sourceLine near failLoading(int error)
{
	sourceLine result;

	FREE_OWNER_TAG(symbolsOwner);
	FREE_OWNER_TAG(tablesOwner);
	SET_DEFAULT_OWNER_TAG(ownerBefore);
	RTL_MEMSET(&tableHeader, 0, sizeof(tableHeader));
	symbolsLoaded = DEBUG_LANGUAGE = 0;
	if (symbolFile >= 0) {
		RTL_CLOSE(symbolFile);
		symbolFile = -1;
	}
	result.file = -1;
	result.line = error;
	return result;
}

/* Loads a program with its symbol table. It gets PARAGRAPHS of memory besides its image. The result is
   the line of main(), 0 when that has no lines, or an error */
sourceLine loadSymbols(char far *file, unsigned paragraphs)
{
	unsigned segment;
	long position;
	long end;
	long rest;
	segmentRecord near *s;
	symbol *found;
	sourceFile near *f;
	sourceLine start;
	moduleRecord near *m;
	unsigned used;
#ifndef BC30
	long before;
	long taken;			/* never used */
#endif
	exeHeader exe;
	overlayHeader overlays;
	int i;

#ifndef BC30
	before = HEAP_SPACE_BELOW_LIMIT();
#endif
	ownerBefore = GET_DEFAULT_OWNER_TAG();
	symbolsOwner = ALLOCATE_OWNER_TAG();
	tablesOwner = ALLOCATE_OWNER_TAG();
	SET_DEFAULT_OWNER_TAG(symbolsOwner);
	i = SET_JUMP(ERROR_JUMP_BUFFER);
	if (i)
		return failLoading(i);
	segment = FP_SEG(file);
	symbolFile = IDE_OPEN(&segment, FP_OFF(file), 0);
	if (symbolFile < 0)
		return failLoading(NOT_FOUND);
	segment = _DS;			/* the stack is in it, too */
	i = IDE_READ(symbolFile, &segment, (unsigned)&exe, sizeof(exe));
	if (i != sizeof(exe) || exe.magic != EXE_MAGIC)
		return failLoading(NOT_A_PROGRAM);
#ifdef TC101
	position = ((unsigned long)(exe.pages - 1) << 9) + exe.bytesInLastPage;
#else
	if (exe.relocationsAt == NEW_EXE) {
		long newHeader;
		unsigned magic;

		IDE_LSEEK(symbolFile, NEW_HEADER_AT, 0);
		IDE_READ(symbolFile, &segment, (unsigned)&newHeader, sizeof(newHeader));
		IDE_LSEEK(symbolFile, newHeader, 0);
		if (IDE_READ(symbolFile, &segment, (unsigned)&magic, sizeof(magic)) == sizeof(magic) && magic == NE_MAGIC)
			return failLoading(WINDOWS_PROGRAM);
	}
	/* the table begins at the next paragraph behind the image */
	position = ((unsigned long)(exe.pages - 1) << 9) + (((unsigned long)exe.bytesInLastPage + 16 - 1) & ~15L);
#endif
	if (exe.bytesInLastPage == 0)
		position += 512;
	IDE_LSEEK(symbolFile, position, 0);
	overlaid = 0;
again:
	i = IDE_READ(symbolFile, &segment, (unsigned)&tableHeader, sizeof(tableHeader));
	if (i != sizeof(tableHeader))
		return failLoading(NO_SYMBOLS);
	if (tableHeader.magic != SYMBOLS_MAGIC) {
		if (tableHeader.magic != OVERLAYS_MAGIC)
			return failLoading(NO_SYMBOLS);
		IDE_LSEEK(symbolFile, position, 0);
		IDE_READ(symbolFile, &segment, (unsigned)&overlays, sizeof(overlays));
		IDE_LSEEK(symbolFile, overlays.size, 1);
		overlaid = 1;
		goto again;
	}
#ifdef TC101
	if (tableHeader.extensionSize == sizeof(optionalInfoPart)) {
		i = IDE_READ(symbolFile, &segment, (unsigned)&optionalInfoPart, sizeof(optionalInfoPart));
		if (i != sizeof(optionalInfoPart))
			return failLoading(NO_SYMBOLS);
#else
	namesAt = 0;
	if (tableHeader.extensionSize) {
		unsigned size;

		RTL_MEMSET(&optionalInfoPart, 0, sizeof(optionalInfoPart));
		size = tableHeader.extensionSize;
		if (size > sizeof(optionalInfoPart))
			size = sizeof(optionalInfoPart);
		i = IDE_READ(symbolFile, &segment, (unsigned)&optionalInfoPart, size);
		if (i != size)
			return failLoading(NO_SYMBOLS);
		if (tableHeader.extensionSize > sizeof(optionalInfoPart))
			IDE_LSEEK(symbolFile, tableHeader.extensionSize - sizeof(optionalInfoPart), 1);
		if (size >= 16 && tableHeader.version >= 0x300)
			namesAt = optionalInfoPart.names;
#endif
		hasExtension = 1;
	} else
		hasExtension = 0;
	position = IDE_LSEEK(symbolFile, 0L, 1);
	end = IDE_LSEEK(symbolFile, 0L, 2);
	rest = end - position;
	if (!rest)
		return failLoading(WRONG_SYMBOLS);
#ifndef TC101
	if (namesAt)
		namesAt += position;
#endif
	IDE_LSEEK(symbolFile, position, 0);

	symbolBytes = (unsigned long)tableHeader.symbols * sizeof(symbol);
	moduleTableBytes = (unsigned long)tableHeader.modules * sizeof(moduleRecord);
	fileBytes = (unsigned long)tableHeader.files * sizeof(sourceFile);
	lineBytes = (unsigned long)tableHeader.lines * sizeof(lineRecord);
	scopeTableBytes = (unsigned long)tableHeader.scopes * sizeof(scope);
	segmentBytes = (unsigned long)tableHeader.segments * sizeof(segmentRecord);
	correlationBytes = (unsigned long)tableHeader.correlations * sizeof(correlation);
	typeBytes = (unsigned long)tableHeader.types * sizeof(typeRecord);
	memberBytes = (unsigned long)tableHeader.members * MEMBER_SIZE;
	if (hasExtension) {
		classBytes = (unsigned long)optionalInfoPart.classes * CLASS_SIZE;
		parentBytes = (unsigned long)optionalInfoPart.parents * sizeof(unsigned);
#ifdef BC30
		browserBytes = (unsigned long)optionalInfoPart.browserEntries * BROWSER_SIZE;
		rangeBytes = (unsigned long)optionalInfoPart.variableRanges * sizeof(variableRange);
	} else
		classBytes = parentBytes = browserBytes = rangeBytes = 0;
#else
		overloadBytes = (unsigned long)optionalInfoPart.overloads * OVERLOAD_SIZE;
	} else
		classBytes = parentBytes = overloadBytes = 0;
#endif

	symbolsAt = position;
	position = position + symbolBytes;
	modulesAt = position;
	position = position + moduleTableBytes;
	filesAt = position;
	position = position + fileBytes;
	lineTableStart = position;
	position = position + lineBytes;
	scopesAt = position;
	position = position + scopeTableBytes;
	segmentsAt = position;
	position = position + segmentBytes;
	correlationsAt = position;
	position = position + correlationBytes;
	typeTableStart = position;
	position = position + typeBytes;
	membersAt = position;
	position = position + memberBytes;
	if (hasExtension) {
		if (HIGH_WORD(parentBytes))
			return failLoading(NO_MEMORY);
		classTableAt = position;
		position = position + (classBytes + optionalInfoPart.globalClasses * 4);
		parentsAt = position;
#ifdef BC30
		position = position + (parentBytes + optionalInfoPart.scopeClasses * 4 + optionalInfoPart.moduleClasses * 8 +
			optionalInfoPart.coverageOffsets * 2);
		if (optionalInfoPart.coverageOffsets)
			position += tableHeader.segments * 2;
		browserAt = position;
		position = position + browserBytes;
		rangesAt = position;
		position = position + rangeBytes;
#else
		position = position + parentBytes;
		overloadsAt = position;
		position = position + (overloadBytes + optionalInfoPart.scopeClasses * 4 + optionalInfoPart.moduleClasses * 8);
#endif
	}
#ifndef TC101
	if (!namesAt)
#endif
		namesAt = position;

	SET_DEFAULT_OWNER_TAG(tablesOwner);
	if ((HIGH_WORD(symbolBytes) | HIGH_WORD(moduleTableBytes) | HIGH_WORD(fileBytes) | HIGH_WORD(lineBytes) | HIGH_WORD(scopeTableBytes) |
	     HIGH_WORD(segmentBytes) | HIGH_WORD(correlationBytes) | HIGH_WORD(typeBytes) | HIGH_WORD(memberBytes) |
	     HIGH_WORD(classBytes) | HIGH_WORD(parentBytes) | HIGH_WORD(LAST_BYTES) | HIGH_WORD(tableHeader.nameBytes)) == 0) {
		unsigned long needed;
		int failed;

		needed = symbolBytes + moduleTableBytes + fileBytes + lineBytes + scopeTableBytes + segmentBytes + correlationBytes + typeBytes +
			memberBytes + classBytes + parentBytes + LAST_BYTES + tableHeader.nameBytes;
		needed += tableHeader.names * 4;
		needed += (unsigned long)(exe.pages * PAGE_PARAGRAPHS + paragraphs) << 4;
		if (HEAP_SPACE_BELOW_LIMIT() * 2 / 3 > needed) {
			failed = readTable(&symbolTable, symbolsAt, (unsigned)symbolBytes + SPARE_BYTE) |
				readTable(&allModules, modulesAt, (unsigned)moduleTableBytes) |
				readTable(&lineList, lineTableStart, (unsigned)lineBytes) |
				readTable(&scopesMemory, scopesAt, (unsigned)scopeTableBytes) |
				readTable(&typeTable, typeTableStart, (unsigned)typeBytes) |
				readTable(&memberTable, membersAt, (unsigned)memberBytes) |
				readTable(&programFilesTable, filesAt, (unsigned)fileBytes) |
				readTable(&segmentsTable, segmentsAt, (unsigned)segmentBytes) |
				readTable(&debugCorrelationTable, correlationsAt, (unsigned)correlationBytes) |
				readTable(&classList, classTableAt, (unsigned)classBytes) |
				readTable(&parentTable, parentsAt, (unsigned)parentBytes) |
				readTable(&LAST_TABLE, LAST_AT, (unsigned)LAST_BYTES) |
				readTable(&nameTable, namesAt, (unsigned)tableHeader.nameBytes);
			if (!failed) {
				if ((tableHeader.flags & DF_CASE) == 0) {
					char near *at;
					unsigned count;

					for (count = (unsigned)tableHeader.nameBytes, at = 0; count; count--, at++)
						*(nameTable + at) = TOLOWER(*(nameTable + at));
				}
				POOL_INIT(POOL(nameOffsets), tableHeader.names * sizeof(unsigned));
				if (nameOffsets) {
					unsigned near *to;
					unsigned at;

					to = 0;
					at = 0;
					i = tableHeader.names;
					do {
						*(nameOffsets + to) = at;
						to++;
						at += STRING_LENGTH(nameTable + at) + 1;
					} while (--i);
					tablesInFile = 0;
					SET_DEFAULT_OWNER_TAG(symbolsOwner);
					goto loaded;
				}
			}
			FREE_OWNER_TAG(tablesOwner);
			SET_DEFAULT_OWNER_TAG(symbolsOwner);
		}
	}
	{
		char near *name;
		long near *to;
		unsigned near *key;
		unsigned size;
		long at;
		unsigned long left;
		unsigned length;

		/* the names are read in parts, for their places in the file and their hash keys */
#ifdef BC30
		name = 0;
		size = 0;
#endif
		left = tableHeader.nameBytes;
		at = namesAt;
		if (HIGH_WORD(left))
			POOL_INIT(POOL(nameTable), MOST_NAMES + 1);
		else
			POOL_INIT(POOL(nameTable), (unsigned)left);
		POOL_INIT(POOL(nameOffsets), (tableHeader.names + 1) * sizeof(long));
		POOL_INIT(POOL(hashKeys), tableHeader.names * sizeof(unsigned));
		if (!nameOffsets || !nameTable || !hashKeys)
			return failLoading(NO_MEMORY);
		to = 0;
		key = 0;
		i = tableHeader.names;
		goto read;
		do {
			length = STRING_LENGTH(nameTable + name) + 1;
			if (name + length > (char near *)size) {
				left += length - 1;		/* the part of a name at the end is read again */
			read:
				size = (unsigned)left;
				if (HIGH_WORD(left))
					size = MOST_NAMES;
				left -= size;
				IDE_LSEEK(symbolFile, at, 0);
				if (IDE_READ(symbolFile, POOL(nameTable), 0, size) != size)
					;
				name = 0;
				if (left)
					*(nameTable + &name[MOST_NAMES]) = 0;
				length = STRING_LENGTH(nameTable + name) + 1;
			}
#ifndef TC101
			if ((tableHeader.flags & DF_CASE) == 0)
				RTL_STRLWR(nameTable + name);
#endif
			*(hashKeys + key) = hashName(nameTable + name);
			key++;
			*(NAME_POSITIONS + to) = at;
			to++;
			at += length;
			name += length;
		} while (--i);
		*(NAME_POSITIONS + to) = at;
		FREE_HANDLE_BLOCK(POOL(nameTable));
		i = indexSymbols();
		if (i)
			return failLoading(i);
		if (readTable(&allModules, modulesAt, (unsigned)moduleTableBytes) ||
		    readTable(&programFilesTable, filesAt, (unsigned)fileBytes) ||
		    readTable(&segmentsTable, segmentsAt, (unsigned)segmentBytes) ||
		    readTable(&debugCorrelationTable, correlationsAt, (unsigned)correlationBytes) ||
		    readTable(&parentTable, parentsAt, (unsigned)parentBytes))
			return failLoading(NO_MEMORY);
		tablesInFile = 1;
	}
loaded:
	/* complete names of the source files; offset 0 is none */
	used = 2;
	POOL_INIT(POOL(fileNames), used);
	if (!fileNames)
		return failLoading(NO_MEMORY);
	for (f = 0, i = 0; i < (COUNTER)tableHeader.files; i++, f++)
		if (FIELD(programFilesTable, f, name)) {
			unsigned size;

			STRING_COPY(TOKEN_TEXT_BUFFER, loadName(FIELD(programFilesTable, f, name)));
			STRING_TO_UPPER(TOKEN_TEXT_BUFFER);
			fullPath(TOKEN_TEXT_BUFFER, TOKEN_TEXT_BUFFER);
			size = used + STRING_LENGTH(TOKEN_TEXT_BUFFER) + 1;
			if (RESIZE_POOL_BLOCK(POOL(fileNames), size))
				return failLoading(NO_MEMORY);
			FIELD(programFilesTable, f, name) = used;
			STRING_COPY(fileNames + used, TOKEN_TEXT_BUFFER);
			used = size;
		}
	fileNamesUsed = used;
#ifndef BC30
	taken = before - HEAP_SPACE_BELOW_LIMIT();
#endif

	giveMemory(exe.pages * PAGE_PARAGRAPHS + paragraphs, GIVE_KEEP_OVERLAY);
	i = loadProgram(file);
	if (i) {
		takeMemory();
		return failLoading(i);
	}
	loadSegment = startDebugging();
	symbolsLoaded = 1;
	timeOfProgram = FILE_TIME(file);
	for (m = 0, i = 0; i < (COUNTER)tableHeader.modules; m++, i++)
		if (FIELD(allModules, m, language) == LANGUAGE_CPP) {
			DEBUG_LANGUAGE = 1;
			break;
		}
	if (!tablesInFile) {
		symbol near *p;

		for (p = 0, i = 0; i < (COUNTER)tableHeader.symbols; i++, p++)
			if (FIELD(symbolTable, p, flags).class == SC_STATIC)
				ADD_TO(FIELD(symbolTable, p, segment), loadSegment);
	}
	for (s = 0, i = 0; i < (COUNTER)tableHeader.segments; i++, s++)
		ADD_TO(FIELD(segmentsTable, s, segment), loadSegment);
	SET_DEFAULT_OWNER_TAG(ownerBefore);
	if (overlaid) {
		void (far * far *hook)(void);

		found = findSymbol("__OVRHOOK__", 0, 1, 0, 0);
		if (!found)
			return failLoading(WRONG_SYMBOLS);
		hook = FAR_POINTER(found->segment, found->offset);
#ifdef REAL_MODE_PROGRAM
		if (haveExtended) {	/* the program calls its hook in real mode, where the IDE has no code: it gets the loader's */
			void (far *loaders)(void);

			_BX = SERVE_OVERLAY_HOOK;
#ifdef BC30
			callServer(0, 0);
#else
			geninterrupt(0x41);
#endif
			loaders = MK_FP(_DX, _AX);
			_AX = 0;		/* match: nothing uses it, but no other form is known that clears AX here */
			storeLong(hook, (long)loaders);
		} else
#endif
		*hook = overlayHook;
		found = findSymbol("__ISOVERLAYMOD", 0, 1, 0, 0);
		if (!found)
			return failLoading(WRONG_SYMBOLS);
		moduleOverlay = FAR_POINTER(found->segment, found->offset);
	}
	codeOfMain = programRegisters->cs;
	/* bug (read, not run): there is no test that errno and main are found */
	found = findSymbol("errno", 0, 1, 0, 0);
	errnoIsIn = found->segment;
	found = findSymbol("main", 0, 1, 0, 0);
	start.file = 0;
	start.line = 0;
	if (found->flags.class != SC_STATIC)
		return start;
	if (found->type) {
		typeRecord far *t;

		t = readEntry(T_TYPES, found->type, 0);
		if (t->id != TID_FUNCTION)
			return start;
	}
	codeOfMain = found->segment;
	{
		void far *begin;
		unsigned length;

		start = lookUpLine(FAR_POINTER(found->segment, found->offset), &begin, &length);
	}
	return start;
}

/* the kinds of tables */
tableKind tableKinds[TABLES] = {
	{ 0L, sizeof(symbol), 128, 0, 0, "symbol", (void _seg **)&symbolTable },
	{ 0L, sizeof(scope), 32, 0, 0, "scope", (void _seg **)&scopesMemory },
	{ 0L, 2 * sizeof(typeRecord), 128, 0, 0, "type", (void _seg **)&typeTable },
	{ 0L, MEMBER_SIZE, 128, 0, 0, "member", (void _seg **)&memberTable },
	{ 0L, LINES_IN_PAGE * sizeof(lineRecord), 32, 0, 0, "line", (void _seg **)&lineList },
	{ 0L, CLASS_SIZE, 32, 0, 0, "class", (void _seg **)&classList },
#ifdef BC30
	{ 0L, sizeof(variableRange), 32, 0, 0, "opt-sym", (void _seg **)&variableRanges }
#else
	{ 0L, OVERLOAD_SIZE, 32, 0, 0, "overload", (void _seg **)&overloadsOfProgram }
#endif
};

/* reads a table into a block of its own; 1 when there is no memory for it */
static int near readTable(void near *to, long position, unsigned size)
{
	if (!size)
		return 0;
	POOL_INIT((unsigned far *)to, size);
	if (!*(unsigned *)to)
		return 1;
	IDE_LSEEK(symbolFile, position, 0);
	if (IDE_READ(symbolFile, (unsigned far *)to, 0, size) != size)
		return 0;		/* bug (read, not run): a short table counts as read */
	return 0;
}

/* ends the program and forgets its symbols */
void closeSymbols(void)
{
	if (symbolFile >= 0) {
		RTL_CLOSE(symbolFile);
		symbolFile = -1;
	}
	endProgram();
	if (DEBUG_PROGRAM_STATE == PROGRAM_ENDED) {
		DEBUG_PROGRAM_STATE = 0;
		takeMemory();
		RTL_MEMSET(&tableHeader, 0, sizeof(tableHeader));
		ownerBefore = GET_DEFAULT_OWNER_TAG();
		FREE_OWNER_TAG(symbolsOwner);
		FREE_OWNER_TAG(tablesOwner);
		SET_DEFAULT_OWNER_TAG(ownerBefore);
	}
	DEBUG_LANGUAGE = symbolsLoaded = 0;
}

/* puts a symbol into the hash table: to the hashedName of its name, which is made if there is none, in front of its list */
static void near addSymbol(unsigned name, unsigned number)
{
	unsigned key;
	unsigned near *link, near *place;
	hashedName near *e;

	key = *(hashKeys + (name - 1));
	for (e = nameHash[key]; e; e = FIELD(hashedNames.segment, e, next))
		if (FIELD(hashedNames.segment, e, name) == name)
			break;
	if (!e) {
		e = (hashedName near *)POOL_ALLOC(POOL(hashedNames), sizeof(hashedName));
		FIELD(hashedNames.segment, e, count) = 0;
		FIELD(hashedNames.segment, e, symbols) = 0;
		FIELD(hashedNames.segment, e, name) = name;
		FIELD(hashedNames.segment, e, next) = nameHash[key];
		nameHash[key] = e;
	}
	link = (unsigned near *)POOL_ALLOC(POOL(chainSymbolLinks), sizeof(unsigned));
	place = (unsigned near *)POOL_ALLOC(POOL(listNumbers), sizeof(unsigned));
	*((unsigned _seg *)chainSymbolLinks.segment + link) = (unsigned)FIELD(hashedNames.segment, e, symbols);
	*((unsigned _seg *)listNumbers.segment + place) = number;
	FIELD(hashedNames.segment, e, symbols) = link;
	FIELD(hashedNames.segment, e, count)++;
	hashedCount++;
}

/* puts the numbers of the symbols with the same name behind each other into symbolNumbers, instead of the lists. The places in links
   and numbers are the same */
static void near orderNumbers(void)
{
	unsigned key;
	unsigned near *to;
	hashedName near *e;
	unsigned near *link;

	POOL_SET_USED(POOL(symbolNumbers), hashedCount * sizeof(unsigned));
	to = 0;
	for (key = 0; key < HASH_KEYS; key++)
		for (e = nameHash[key]; e; e = FIELD(hashedNames.segment, e, next)) {
			link = FIELD(hashedNames.segment, e, symbols);
			FIELD(hashedNames.segment, e, symbols) = to;
			do {
				*((unsigned _seg *)symbolNumbers.segment + to) = *((unsigned _seg *)listNumbers.segment + link);
				to++;
				link = (unsigned near *)*((unsigned _seg *)chainSymbolLinks.segment + link);
			} while (link);
		}
}

/* Makes the part of pagePool for texts of names, from START: the first two names of the table as the ring of used blocks, and one
   free block.
   bug (read, not run): their numbers must be 1 and 2, as loadName() counts, but 0 and 1 are put in; so loadName(1) gives the
   second name as long as that block is there */
static void near initNames(REGISTER_20 nameBlock near *start, unsigned size)
{
#ifdef TC101
	register nameBlock near *second;
	unsigned length, secondLength;
	unsigned firstSize, secondSize;
	nameBlock near *first;
#else
	nameBlock near *first;
	nameBlock near *second;
	unsigned length, secondLength;
	unsigned firstSize, secondSize;
#endif

	namesStart = (unsigned)start;
	namesSize = size;
	length = (unsigned)NAME_POSITIONS[1] - (unsigned)NAME_POSITIONS[0];
	secondLength = (unsigned)NAME_POSITIONS[2] - (unsigned)NAME_POSITIONS[1];
	firstSize = BLOCK_SIZE(length);
	secondSize = BLOCK_SIZE(secondLength);
	first = start;
	second = (nameBlock near *)((char near *)start + firstSize);
	start = (nameBlock near *)((char near *)second + secondSize);
	FIELD(pagePool.segment, first, next) = second;
	FIELD(pagePool.segment, first, previous) = second;
	FIELD(pagePool.segment, first, size) = firstSize;
	FIELD(pagePool.segment, first, name) = 0;
	FIELD(pagePool.segment, second, next) = first;
	FIELD(pagePool.segment, second, previous) = first;
	FIELD(pagePool.segment, second, size) = secondSize;
	FIELD(pagePool.segment, second, name) = 1;
	IDE_LSEEK(symbolFile, NAME_POSITIONS[0], 0);
	IDE_READ(symbolFile, POOL(pagePool), (unsigned)(first + 1), length);
	IDE_LSEEK(symbolFile, NAME_POSITIONS[1], 0);
	IDE_READ(symbolFile, POOL(pagePool), (unsigned)(second + 1), secondLength);
	FIELD(pagePool.segment, start, next) = FIELD(pagePool.segment, start, previous) = start;
	FIELD(pagePool.segment, start, name) = -1;
	FIELD(pagePool.segment, start, size) = size - firstSize - secondSize;
	firstName = first;
	firstFreeBlock = start;
}

/* makes pagePool: the ring of page heads of each table, the pages, still empty, and the part for names. Always 0 */
static int near initPages(void)
{
	char near *data;
	unsigned i;
	pageHead near *p;

	headBytes = 0;
	pageBytes = 0;
	for (i = 0; i < TABLES; i++) {
		tableKinds[i].first = (pageHead near *)headBytes;
		headBytes += tableKinds[i].pages * sizeof(pageHead);
		pageBytes += tableKinds[i].pages * tableKinds[i].size;
	}
	pagePool.used = pagePool.size = headBytes + pageBytes + NAMES_SIZE;
	pagePool.freeItem = 0;
	POOL_INIT(POOL(pagePool), headBytes + pageBytes + NAMES_SIZE);
	initNames((nameBlock near *)(headBytes + pageBytes), NAMES_SIZE);
	pageBytes += NAMES_SIZE;
	data = (char near *)headBytes;
	for (i = 0; i < TABLES; i++) {
		unsigned n;

		p = tableKinds[i].first;
		n = tableKinds[i].pages;
		do {
			FIELD(pagePool.segment, p, previous) = p - 1;
			FIELD(pagePool.segment, p, next) = p + 1;
			FIELD(pagePool.segment, p, number) = -1;
			FIELD(pagePool.segment, p, data) = data;
			data += tableKinds[i].size;
			p++;
		} while (--n);
		p--;
		FIELD(pagePool.segment, p, next) = tableKinds[i].first;
		FIELD(pagePool.segment, tableKinds[i].first, previous) = p;
	}
	tableKinds[T_SYMBOLS].position = symbolsAt;
	tableKinds[T_SCOPES].position = scopesAt;
	tableKinds[T_TYPES].position = typeTableStart;
	tableKinds[T_MEMBERS].position = membersAt;
	tableKinds[T_LINES].position = lineTableStart;
	tableKinds[T_CLASSES].position = classTableAt;
#ifdef BC30
	tableKinds[T_RANGES].position = rangesAt;
#else
	tableKinds[T_OVERLOADS].position = overloadsAt;
#endif
	return 0;
}

/* a pool that is empty; its first two bytes are not used, so that no item has the offset 0 */
#define INIT_POOL(p)	(p).used = (p).size = 2, (p).freeItem = 0, POOL_INIT(POOL(p), 2)

/* Reads the symbols in groups and makes the hash table of their names, and then pagePool. The result is 0 or an error */
int indexSymbols(void)
{
	unsigned number;
	REGISTER_101 unsigned count;
	REGISTER_20 symbol near *s;
	REGISTER_20 unsigned left;

	left = tableHeader.symbols;
	count = 0;
	POOL_INIT(POOL(symbolTable), (left > SYMBOLS_AT_ONCE ? SYMBOLS_AT_ONCE : left) * sizeof(symbol));
	if (!symbolTable)
		return NO_MEMORY;
	IDE_LSEEK(symbolFile, symbolsAt, 0);
	POOL_INIT(POOL(nameHash), HASH_KEYS * sizeof(hashedName near *));
	if (!nameHash)
		return NO_MEMORY;
	{
		hashedName near * near *all;

		all = 0;
		RTL_MEMSET(nameHash + all, 0, HASH_KEYS * sizeof(hashedName near *));
	}
	INIT_POOL(hashedNames);
	INIT_POOL(chainSymbolLinks);
	INIT_POOL(listNumbers);
	INIT_POOL(symbolNumbers);
	hashedCount = 0;
	for (number = 1; number <= tableHeader.symbols; s++, count--, number++) {
		if (!count) {
			unsigned size;

			count = left > SYMBOLS_AT_ONCE ? SYMBOLS_AT_ONCE : left;
			left -= count;
			size = count * sizeof(symbol);
			if (IDE_READ(symbolFile, POOL(symbolTable), 0, size) != size)
				return NO_MEMORY;
			s = 0;
		}
		if (FIELD(symbolTable, s, name) <= tableHeader.names)
			addSymbol(FIELD(symbolTable, s, name), number);
	}
	FREE_HANDLE_BLOCK(POOL(symbolTable));
	orderNumbers();
	FREE_HANDLE_BLOCK(POOL(chainSymbolLinks));
	FREE_HANDLE_BLOCK(POOL(listNumbers));
	return initPages();
}
