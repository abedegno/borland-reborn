/* target: ovr195 */
/* opts: -mm -p -Y -Z -d -y -DIDE */
/* LOADSYM.C: the debugger: loads a program and its symbol table.

   TLINK writes the table behind the program's image: a header (debugHeader), since version 2.09 an extension of it, and then the
   tables one behind another, the names last. When a program has overlays, their file is in between.

   When two thirds of the free memory are enough for the tables and the program, all tables are read, each into a block of its
   own. If not, only modules, files, segments, correlations and parents are; the others stay in the file. Then pagePool holds, in
   this order: the heads of the pages of all tables (pageHead), the pages, and NAMES_SIZE bytes for the texts of names. The
   global and local symbols are read once in groups, to make the hash table: for each name that a symbol has, a hashedName with
   the numbers of these symbols. */
#include <dos.h>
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

extern void SET_DEFAULT_OWNER_TAG(char owner);
extern unsigned char GET_DEFAULT_OWNER_TAG(void);
extern char ALLOCATE_OWNER_TAG(void);
extern void FREE_OWNER_TAG(int owner);
extern long HEAP_SPACE_BELOW_LIMIT(void);
extern void POOL_SET_USED(unsigned far *pool, unsigned size);
extern unsigned char ERROR_JUMP_BUFFER[];
extern int far pascal SET_JUMP(void far *frame);
extern void overlayHook(void);				/* seg103_010D: the program's overlay manager calls it (inferred) */

/* ---- the size of each table in bytes, and its place in the file */
extern long symbolBytes, moduleBytes, fileBytes, lineBytes;	/* DS:A798, A81C, A820, A842 */
extern long scopeBytes, segmentBytes, correlationBytes;		/* DS:A812, A7BE, A818 */
extern long typeBytes, memberBytes;				/* DS:A848, A898 */
extern long classBytes, parentBytes, overloadBytes;		/* DS:A828, A794, A808 */
extern long symbolsAt, modulesAt, filesAt, linesAt;		/* DS:A7F0, A7E0, A7E4, A7CC */
extern long scopesAt, segmentsAt, correlationsAt;		/* DS:A7DA, A80C, A7F4 */
extern long typesAt, membersAt;					/* DS:A7D0, A7F8 */
extern long classesAt, parentsAt, overloadsAt, namesAt;		/* DS:A7E8, A800, A804, A7D4 */
extern debugExtension extensionOfSymbols;			/* DS:A79E */
extern int hasExtension;					/* DS:A824 */

#ifdef BCX
#define SPARE_BYTE	1	/* the last field of a symbol is one byte; reading it as a word must not fail at the end of the segment (inferred) */
#else
#define SPARE_BYTE	0
#endif

extern int ownerBefore;						/* DS:A826: of heap blocks, when loadSymbols() was called */
extern int symbolsOwner, tablesOwner;				/* DS:A884, A886 */
extern long timeOfProgram;					/* DS:A87C */
extern unsigned mainSegment;					/* DS:A8D8: of main(), or where the program starts */
extern unsigned errnoSegment;					/* DS:A8F4 */

/* ---- for the hash table */
extern unsigned _seg *hashKeys;					/* DS:A880: of each name */
extern unsigned hashedSymbols;					/* DS:A882: how many addSymbol() has had */
extern segmentPool links, numbers;					/* DS:A888, A890: lists of symbols with the same name: the next one, its number */

/* ---- pagePool */
extern unsigned headBytes, pageBytes;				/* DS:A7EC, A7EE */
extern unsigned namesStart, namesSize;				/* DS:A836, A846: the part for texts of names */
#define NAMES_SIZE	1024
#define MOST_NAMES	0xFFF0		/* bytes of names that are read at a time */
#define SYMBOLS_AT_ONCE	1024

/* bytes of a record */
#define MEMBER_SIZE	5
#define CLASS_SIZE	11
#define OVERLOAD_SIZE	8

#define NAME_POSITIONS	((long _seg *)nameOffsets)
#define POOL(p)		((unsigned far *)&(p))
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

/* match: tableKinds begins one byte later than the text needs. Perhaps the text was in a small file of its own, whose data the linker
   put here */
char thisText[6] = "this";

static int near readTable(void *to, long position, unsigned size);
static int near initPages(void);

/* the end of loadSymbols() after an error */
sourceLine near failLoading(int error)
{
	sourceLine result;

	FREE_OWNER_TAG(symbolsOwner);
	FREE_OWNER_TAG(tablesOwner);
	SET_DEFAULT_OWNER_TAG(ownerBefore);
	RTL_MEMSET(&headerOfSymbols, 0, sizeof(headerOfSymbols));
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
	segmentRecord *s;
	sourceFile *f;
	sourceLine start;
	moduleRecord *m;
	unsigned used;
	long before;
	long taken;			/* never used */
	exeHeader exe;
	overlayHeader overlays;
	int i;
	symbol *found;

	before = HEAP_SPACE_BELOW_LIMIT();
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
	if (exe.bytesInLastPage == 0)
		position += 512;
	IDE_LSEEK(symbolFile, position, 0);
	overlaid = 0;
again:
	i = IDE_READ(symbolFile, &segment, (unsigned)&headerOfSymbols, sizeof(headerOfSymbols));
	if (i != sizeof(headerOfSymbols))
		return failLoading(NO_SYMBOLS);
	if (headerOfSymbols.magic != SYMBOLS_MAGIC) {
		if (headerOfSymbols.magic != OVERLAYS_MAGIC)
			return failLoading(NO_SYMBOLS);
		IDE_LSEEK(symbolFile, position, 0);
		IDE_READ(symbolFile, &segment, (unsigned)&overlays, sizeof(overlays));
		IDE_LSEEK(symbolFile, overlays.size, 1);
		overlaid = 1;
		goto again;
	}
	namesAt = 0;
	if (headerOfSymbols.extensionSize) {
		unsigned size;

		RTL_MEMSET(&extensionOfSymbols, 0, sizeof(extensionOfSymbols));
		size = headerOfSymbols.extensionSize;
		if (size > sizeof(extensionOfSymbols))
			size = sizeof(extensionOfSymbols);
		i = IDE_READ(symbolFile, &segment, (unsigned)&extensionOfSymbols, size);
		if (i != size)
			return failLoading(NO_SYMBOLS);
		if (headerOfSymbols.extensionSize > sizeof(extensionOfSymbols))
			IDE_LSEEK(symbolFile, headerOfSymbols.extensionSize - sizeof(extensionOfSymbols), 1);
		if (size >= 16 && headerOfSymbols.version >= 0x300)
			namesAt = extensionOfSymbols.names;
		hasExtension = 1;
	} else
		hasExtension = 0;
	position = IDE_LSEEK(symbolFile, 0L, 1);
	end = IDE_LSEEK(symbolFile, 0L, 2);
	rest = end - position;
	if (!rest)
		return failLoading(WRONG_SYMBOLS);
	if (namesAt)
		namesAt += position;
	IDE_LSEEK(symbolFile, position, 0);

	symbolBytes = (unsigned long)headerOfSymbols.symbols * sizeof(symbol);
	moduleBytes = (unsigned long)headerOfSymbols.modules * sizeof(moduleRecord);
	fileBytes = (unsigned long)headerOfSymbols.files * sizeof(sourceFile);
	lineBytes = (unsigned long)headerOfSymbols.lines * sizeof(lineRecord);
	scopeBytes = (unsigned long)headerOfSymbols.scopes * sizeof(scope);
	segmentBytes = (unsigned long)headerOfSymbols.segments * sizeof(segmentRecord);
	correlationBytes = (unsigned long)headerOfSymbols.correlations * sizeof(correlation);
	typeBytes = (unsigned long)headerOfSymbols.types * sizeof(typeRecord);
	memberBytes = (unsigned long)headerOfSymbols.members * MEMBER_SIZE;
	if (hasExtension) {
		classBytes = (unsigned long)extensionOfSymbols.classes * CLASS_SIZE;
		parentBytes = (unsigned long)extensionOfSymbols.parents * sizeof(unsigned);
		overloadBytes = (unsigned long)extensionOfSymbols.overloads * OVERLOAD_SIZE;
	} else
		classBytes = parentBytes = overloadBytes = 0;

	symbolsAt = position;
	position = position + symbolBytes;
	modulesAt = position;
	position = position + moduleBytes;
	filesAt = position;
	position = position + fileBytes;
	linesAt = position;
	position = position + lineBytes;
	scopesAt = position;
	position = position + scopeBytes;
	segmentsAt = position;
	position = position + segmentBytes;
	correlationsAt = position;
	position = position + correlationBytes;
	typesAt = position;
	position = position + typeBytes;
	membersAt = position;
	position = position + memberBytes;
	if (hasExtension) {
		if (HIGH_WORD(parentBytes))
			return failLoading(NO_MEMORY);
		classesAt = position;
		position = position + (classBytes + extensionOfSymbols.globalClasses * 4);
		parentsAt = position;
		position = position + parentBytes;
		overloadsAt = position;
		position = position + (overloadBytes + extensionOfSymbols.scopeClasses * 4 + extensionOfSymbols.moduleClasses * 8);
	}
	if (!namesAt)
		namesAt = position;

	SET_DEFAULT_OWNER_TAG(tablesOwner);
	if ((HIGH_WORD(symbolBytes) | HIGH_WORD(moduleBytes) | HIGH_WORD(fileBytes) | HIGH_WORD(lineBytes) | HIGH_WORD(scopeBytes) |
	     HIGH_WORD(segmentBytes) | HIGH_WORD(correlationBytes) | HIGH_WORD(typeBytes) | HIGH_WORD(memberBytes) |
	     HIGH_WORD(classBytes) | HIGH_WORD(parentBytes) | HIGH_WORD(overloadBytes) | HIGH_WORD(headerOfSymbols.nameBytes)) == 0) {
		unsigned long needed;
		int failed;

		needed = symbolBytes + moduleBytes + fileBytes + lineBytes + scopeBytes + segmentBytes + correlationBytes + typeBytes +
			memberBytes + classBytes + parentBytes + overloadBytes + headerOfSymbols.nameBytes;
		needed += headerOfSymbols.names * 4;
		needed += (unsigned long)(exe.pages * PAGE_PARAGRAPHS + paragraphs) << 4;
		if (HEAP_SPACE_BELOW_LIMIT() * 2 / 3 > needed) {
			failed = readTable(&symbols, symbolsAt, (unsigned)symbolBytes + SPARE_BYTE) |
				readTable(&modules, modulesAt, (unsigned)moduleBytes) |
				readTable(&lines, linesAt, (unsigned)lineBytes) |
				readTable(&scopes, scopesAt, (unsigned)scopeBytes) |
				readTable(&types, typesAt, (unsigned)typeBytes) |
				readTable(&members, membersAt, (unsigned)memberBytes) |
				readTable(&files, filesAt, (unsigned)fileBytes) |
				readTable(&segments, segmentsAt, (unsigned)segmentBytes) |
				readTable(&correlations, correlationsAt, (unsigned)correlationBytes) |
				readTable(&classes, classesAt, (unsigned)classBytes) |
				readTable(&parents, parentsAt, (unsigned)parentBytes) |
				readTable(&overloads, overloadsAt, (unsigned)overloadBytes) |
				readTable(&names, namesAt, (unsigned)headerOfSymbols.nameBytes);
			if (!failed) {
				if ((headerOfSymbols.flags & DF_CASE) == 0) {
					char *at;
					unsigned count;

					for (count = (unsigned)headerOfSymbols.nameBytes, at = 0; count; count--, at++)
						*(names + at) = TOLOWER(*(names + at));
				}
				POOL_INIT(POOL(nameOffsets), headerOfSymbols.names * sizeof(unsigned));
				if (nameOffsets) {
					unsigned *to;
					unsigned at;

					to = 0;
					at = 0;
					i = headerOfSymbols.names;
					do {
						*(nameOffsets + to) = at;
						to++;
						at += STRING_LENGTH(names + at) + 1;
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
		char *name;
		long *to;
		unsigned *key;
		unsigned size;
		long at;
		unsigned long left;
		unsigned length;

		/* the names are read in parts, for their places in the file and their hash keys */
		left = headerOfSymbols.nameBytes;
		at = namesAt;
		if (HIGH_WORD(left))
			POOL_INIT(POOL(names), MOST_NAMES + 1);
		else
			POOL_INIT(POOL(names), (unsigned)left);
		POOL_INIT(POOL(nameOffsets), (headerOfSymbols.names + 1) * sizeof(long));
		POOL_INIT(POOL(hashKeys), headerOfSymbols.names * sizeof(unsigned));
		if (!nameOffsets || !names || !hashKeys)
			return failLoading(NO_MEMORY);
		to = 0;
		key = 0;
		i = headerOfSymbols.names;
		goto read;
		do {
			length = STRING_LENGTH(names + name) + 1;
			if (name + length > (char *)size) {
				left += length - 1;		/* the part of a name at the end is read again */
			read:
				size = (unsigned)left;
				if (HIGH_WORD(left))
					size = MOST_NAMES;
				left -= size;
				IDE_LSEEK(symbolFile, at, 0);
				if (IDE_READ(symbolFile, POOL(names), 0, size) != size)
					;
				name = 0;
				if (left)
					*(names + &name[MOST_NAMES]) = 0;
				length = STRING_LENGTH(names + name) + 1;
			}
			if ((headerOfSymbols.flags & DF_CASE) == 0)
				RTL_STRLWR(names + name);
			*(hashKeys + key) = hashName(names + name);
			key++;
			*(NAME_POSITIONS + to) = at;
			to++;
			at += length;
			name += length;
		} while (--i);
		*(NAME_POSITIONS + to) = at;
		FREE_HANDLE_BLOCK(POOL(names));
		i = indexGlobals();
		if (i)
			return failLoading(i);
		if (readTable(&modules, modulesAt, (unsigned)moduleBytes) ||
		    readTable(&files, filesAt, (unsigned)fileBytes) ||
		    readTable(&segments, segmentsAt, (unsigned)segmentBytes) ||
		    readTable(&correlations, correlationsAt, (unsigned)correlationBytes) ||
		    readTable(&parents, parentsAt, (unsigned)parentBytes))
			return failLoading(NO_MEMORY);
		tablesInFile = 1;
	}
loaded:
	/* complete names of the source files; offset 0 is none */
	used = 2;
	POOL_INIT(POOL(fileNames), used);
	if (!fileNames)
		return failLoading(NO_MEMORY);
	for (f = 0, i = 0; i < (int)headerOfSymbols.files; i++, f++)
		if (FIELD(files, f, name)) {
			unsigned size;

			STRING_COPY(TOKEN_TEXT_BUFFER, loadName(FIELD(files, f, name)));
			STRING_TO_UPPER(TOKEN_TEXT_BUFFER);
			fullPath(TOKEN_TEXT_BUFFER, TOKEN_TEXT_BUFFER);
			size = used + STRING_LENGTH(TOKEN_TEXT_BUFFER) + 1;
			if (RESIZE_POOL_BLOCK(POOL(fileNames), size))
				return failLoading(NO_MEMORY);
			FIELD(files, f, name) = used;
			STRING_COPY(fileNames + used, TOKEN_TEXT_BUFFER);
			used = size;
		}
	fileNamesUsed = used;
	taken = before - HEAP_SPACE_BELOW_LIMIT();

	giveMemory(exe.pages * PAGE_PARAGRAPHS + paragraphs, 1);
	i = loadProgram(file);
	if (i) {
		takeMemory();
		return failLoading(i);
	}
	loadSegment = startDebugging();
	symbolsLoaded = 1;
	timeOfProgram = FILE_TIME(file);
	for (m = 0, i = 0; i < (int)headerOfSymbols.modules; m++, i++)
		if (FIELD(modules, m, language) == LANGUAGE_CPP) {
			DEBUG_LANGUAGE = 1;
			break;
		}
	if (!tablesInFile) {
		symbol *p;

		for (p = 0, i = 0; i < (int)headerOfSymbols.symbols; i++, p++)
			if (FIELD(symbols, p, flags).class == SC_STATIC)
				FIELD(symbols, p, segment) += loadSegment;
	}
	for (s = 0, i = 0; i < (int)headerOfSymbols.segments; i++, s++)
		FIELD(segments, s, segment) += loadSegment;
	SET_DEFAULT_OWNER_TAG(ownerBefore);
	if (overlaid) {
		void (far * far *hook)(void);

		found = findSymbol("__OVRHOOK__", 0, 1, 0, 0);
		if (!found)
			return failLoading(WRONG_SYMBOLS);
		hook = FAR_POINTER(found->segment, found->offset);
#ifdef BCX
		if (haveExtended) {	/* the program calls its hook in real mode, where the IDE has no code: it gets the loader's */
			void (far *loaders)(void);

			_BX = SERVE_OVERLAY_HOOK;
			geninterrupt(0x41);
			loaders = MK_FP(_DX, _AX);
			_AX = 0;		/* nothing uses it; match: the original clears AX here, and no other form is known that does */
			storeLong(hook, (long)loaders);
		} else
#endif
		*hook = overlayHook;
		found = findSymbol("__ISOVERLAYMOD", 0, 1, 0, 0);
		if (!found)
			return failLoading(WRONG_SYMBOLS);
		overlayAt = FAR_POINTER(found->segment, found->offset);
	}
	mainSegment = programRegisters->cs;
	/* bug (read, not run): there is no test that errno and main are found */
	found = findSymbol("errno", 0, 1, 0, 0);
	errnoSegment = found->segment;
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
	mainSegment = found->segment;
	{
		void far *begin;
		unsigned length;

		start = lookUpLine(FAR_POINTER(found->segment, found->offset), &begin, &length);
	}
	return start;
}

/* the kinds of tables */
tableKind tableKinds[TABLES] = {
	{ 0L, sizeof(symbol), 128, 0, 0, "symbol", (void _seg **)&symbols },
	{ 0L, sizeof(scope), 32, 0, 0, "scope", (void _seg **)&scopes },
	{ 0L, 2 * sizeof(typeRecord), 128, 0, 0, "type", (void _seg **)&types },
	{ 0L, MEMBER_SIZE, 128, 0, 0, "member", (void _seg **)&members },
	{ 0L, LINES_IN_PAGE * sizeof(lineRecord), 32, 0, 0, "line", (void _seg **)&lines },
	{ 0L, CLASS_SIZE, 32, 0, 0, "class", (void _seg **)&classes },
	{ 0L, OVERLOAD_SIZE, 32, 0, 0, "overload", (void _seg **)&overloads }
};

/* reads a table into a block of its own; 1 when there is no memory for it */
static int near readTable(void *to, long position, unsigned size)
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
		RTL_MEMSET(&headerOfSymbols, 0, sizeof(headerOfSymbols));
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
	unsigned *link, *place;
	hashedName *e;

	key = *(hashKeys + (name - 1));
	for (e = nameHash[key]; e; e = FIELD(hashedNames.segment, e, next))
		if (FIELD(hashedNames.segment, e, name) == name)
			break;
	if (!e) {
		e = (hashedName *)POOL_ALLOC(POOL(hashedNames), sizeof(hashedName));
		FIELD(hashedNames.segment, e, count) = 0;
		FIELD(hashedNames.segment, e, symbols) = 0;
		FIELD(hashedNames.segment, e, name) = name;
		FIELD(hashedNames.segment, e, next) = nameHash[key];
		nameHash[key] = e;
	}
	link = (unsigned *)POOL_ALLOC(POOL(links), sizeof(unsigned));
	place = (unsigned *)POOL_ALLOC(POOL(numbers), sizeof(unsigned));
	*((unsigned _seg *)links.segment + link) = (unsigned)FIELD(hashedNames.segment, e, symbols);
	*((unsigned _seg *)numbers.segment + place) = number;
	FIELD(hashedNames.segment, e, symbols) = link;
	FIELD(hashedNames.segment, e, count)++;
	hashedSymbols++;
}

/* puts the numbers of the symbols with the same name behind each other into symbolNumbers, instead of the lists. The places in links
   and numbers are the same */
static void near orderNumbers(void)
{
	unsigned key;
	unsigned *to;
	hashedName *e;
	unsigned *link;

	POOL_SET_USED(POOL(symbolNumbers), hashedSymbols * sizeof(unsigned));
	to = 0;
	for (key = 0; key < HASH_KEYS; key++)
		for (e = nameHash[key]; e; e = FIELD(hashedNames.segment, e, next)) {
			link = FIELD(hashedNames.segment, e, symbols);
			FIELD(hashedNames.segment, e, symbols) = to;
			do {
				*((unsigned _seg *)symbolNumbers.segment + to) = *((unsigned _seg *)numbers.segment + link);
				to++;
				link = (unsigned *)*((unsigned _seg *)links.segment + link);
			} while (link);
		}
}

/* Makes the part of pagePool for texts of names, from START: the first two names of the table as the ring of used blocks, and one
   free block.
   bug (read, not run): their numbers must be 1 and 2, as loadName() counts, but 0 and 1 are put in; so loadName(1) gives the
   second name as long as that block is there */
static void near initNames(register nameBlock *start, unsigned size)
{
	nameBlock *second;
	unsigned length, secondLength;
	unsigned firstSize, secondSize;
	register nameBlock *first;

	namesStart = (unsigned)start;
	namesSize = size;
	length = (unsigned)NAME_POSITIONS[1] - (unsigned)NAME_POSITIONS[0];
	secondLength = (unsigned)NAME_POSITIONS[2] - (unsigned)NAME_POSITIONS[1];
	firstSize = BLOCK_SIZE(length);
	secondSize = BLOCK_SIZE(secondLength);
	first = start;
	second = (nameBlock *)((char *)start + firstSize);
	start = (nameBlock *)((char *)second + secondSize);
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
	firstFree = start;
}

/* makes pagePool: the ring of page heads of each table, the pages, still empty, and the part for names */
static int near initPages(void)
{
	char *data;
	unsigned i;
	pageHead *p;

	headBytes = 0;
	pageBytes = 0;
	for (i = 0; i < TABLES; i++) {
		tableKinds[i].first = (pageHead *)headBytes;
		headBytes += tableKinds[i].pages * sizeof(pageHead);
		pageBytes += tableKinds[i].pages * tableKinds[i].size;
	}
	pagePool.used = pagePool.size = headBytes + pageBytes + NAMES_SIZE;
	pagePool.freeItem = 0;
	POOL_INIT(POOL(pagePool), headBytes + pageBytes + NAMES_SIZE);
	initNames((nameBlock *)(headBytes + pageBytes), NAMES_SIZE);
	pageBytes += NAMES_SIZE;
	data = (char *)headBytes;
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
	tableKinds[T_TYPES].position = typesAt;
	tableKinds[T_MEMBERS].position = membersAt;
	tableKinds[T_LINES].position = linesAt;
	tableKinds[T_CLASSES].position = classesAt;
	tableKinds[T_OVERLOADS].position = overloadsAt;
	return 0;
}

/* a pool that is empty; its first two bytes are not used, so that no item has the offset 0 */
#define INIT_POOL(p)	(p).used = (p).size = 2, (p).freeItem = 0, POOL_INIT(POOL(p), 2)

/* Reads the symbols in groups and makes the hash table of their names, and then pagePool. The result is 0 or an error */
int indexGlobals(void)
{
	unsigned number;
	unsigned count;
	register symbol *s;
	register unsigned left;

	left = headerOfSymbols.symbols;
	count = 0;
	POOL_INIT(POOL(symbols), (left > SYMBOLS_AT_ONCE ? SYMBOLS_AT_ONCE : left) * sizeof(symbol));
	if (!symbols)
		return NO_MEMORY;
	IDE_LSEEK(symbolFile, symbolsAt, 0);
	POOL_INIT(POOL(nameHash), HASH_KEYS * sizeof(hashedName *));
	if (!nameHash)
		return NO_MEMORY;
	{
		hashedName **all;

		all = 0;
		RTL_MEMSET(nameHash + all, 0, HASH_KEYS * sizeof(hashedName *));
	}
	INIT_POOL(hashedNames);
	INIT_POOL(links);
	INIT_POOL(numbers);
	INIT_POOL(symbolNumbers);
	hashedSymbols = 0;
	for (number = 1; number <= headerOfSymbols.symbols; s++, count--, number++) {
		if (!count) {
			unsigned size;

			count = left > SYMBOLS_AT_ONCE ? SYMBOLS_AT_ONCE : left;
			left -= count;
			size = count * sizeof(symbol);
			if (IDE_READ(symbolFile, POOL(symbols), 0, size) != size)
				return NO_MEMORY;
			s = 0;
		}
		if (FIELD(symbols, s, name) <= headerOfSymbols.names)
			addSymbol(FIELD(symbols, s, name), number);
	}
	FREE_HANDLE_BLOCK(POOL(symbols));
	orderNumbers();
	FREE_HANDLE_BLOCK(POOL(links));
	FREE_HANDLE_BLOCK(POOL(numbers));
	return initPages();
}
