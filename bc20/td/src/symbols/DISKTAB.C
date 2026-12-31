/* target: ovr119 */
/* tprof: ovr102 */
/* tdw: seg004_1A42 */
/* td286: seg023 */
/* td286 bc30: seg024 */
/* opts: -mm -O -d -Y -Z */
/* tprof bc30: seg023 */
/* tdw bc30: seg006_0000 */
/* td bc30: ovr124 */
/* DISKTAB.C: large tables of the symbol table that stay in the file, for want of memory. Blocks of the file are kept
   in memory; the one used last is the first of the list. diskRecord() gives a copy of the record in diskEntry,
   which the next call overwrites. saveMark() notes which record that was and restoreRecord() reads it again */
#include <dos.h>
#include "SYMBOLS.H"

#define BLOCK_SIZE	512

typedef struct block {
	char data[BLOCK_SIZE];
	struct block far *next;
	int number;
	int file;
} block;

typedef struct {			/* what diskRecord() was asked for */
	long position;
	int size;
	int table;
} request;

typedef struct mark {
	request request;
	struct mark *next;
} mark;

#ifdef TDW
int unusedInDiskTables = -2;		/* nothing reads it */
#endif

static union {
	symbol symbol;
	char name[LONGEST_SYMBOL - 1];
} diskEntry;
static int tableFile;
static long tableStart;			/* where the tables begin in the file */
static mark *savedMarks;
static request lastQuery;
static block far *blocks;

static void near pascal moveToFront(block far *b)
{
	block far *p, far *before;

	if (b != blocks) {
		for (p = blocks; p != b; p = p->next)
			before = p;
		before->next = p->next;
		p->next = blocks;
		blocks = p;
	}
}

/* the block, or 0; then the first of the list is the one to read it into */
static block far * far findBlock(int file, int number)
{
	block far *b, far *before;

	b = blocks;
	before = 0;
	while (b) {
		if (b->number == number && b->file == file) {
			moveToFront(b);
			return blocks;
		}
		before = b;
		b = b->next;
	}
	moveToFront(before);
	blocks->file = file;
	blocks->number = number;
	return 0;
}

#if !defined(TDW) && !defined(TD286)
/* get memory for COUNT blocks. 1 when there was enough */
static int near pascal newBlocks(int count)
{
	block far *b;

	blocks = 0;
	while (count--) {
		if ((b = newFarBlock(sizeof(block))) == 0)
			break;
		b->file = -1;
		b->next = blocks;
		blocks = b;
	}
	return count == -1;
}
#endif

/* make block NUMBER of FILE the first of the list, and read it from the file when it was not in memory */
static void near pascal fillBlock(int file, int number)
{
	if (!findBlock(file, number)) {
		lseek(blocks->file, (long)blocks->number << 9, 0);
		farRead(blocks->file, blocks, (long)BLOCK_SIZE);
	}
}

/* SIZE bytes, no more than a block has */
void near pascal readBytes(int file, long position, char *to, int size)
{
	int number, offset, two;
	int first;

	number = position / BLOCK_SIZE;
	offset = position % BLOCK_SIZE;
	two = (first = BLOCK_SIZE - offset) < size;
	fillBlock(file, number);
	farMemmove(to, (char far *)blocks + offset, two ? first : size);
	if (two) {
		fillBlock(file, number + 1);
#if defined(BC30) && !defined(TD286)	/* match */
		farMemmove((char huge *)(to + first), blocks, size - first);
#else
		farMemmove((char far *)to + first, blocks, size - first);
#endif
	}
}

/* the record of TABLE that is at POSITION in the tables */
void far * far pascal diskRecord(long position, int size, int table)
{
	lastQuery.position = position;
	lastQuery.size = size;
	lastQuery.table = table;
	if (table == T_NAMES)
		size = 128;
	else if (table == T_TYPES)
		size = 16;
	else if (table == T_LINES)
		size *= 16;
	readBytes(tableFile, position + tableStart, (char *)&diskEntry, size);
	if (table == T_SYMBOLS) {
		if (classOf(&diskEntry.symbol) == SC_STATIC)
#if defined(BC30) && !defined(TD286)
			diskEntry.symbol.segment += loadSegment;
#else
			diskEntry.symbol.segment += (long)loadSegment;	/* match: see shiftSymbols() */
#endif
	} else if (table == T_NAMES) {
		if (nameCase == CASE_SMALL)
			lowerCase(diskEntry.name);
		else if (nameCase == CASE_CAPITALS)
			toCapitals(diskEntry.name);
	}
	return &diskEntry;
}

#if !defined(TDW) && !defined(TD286)
static int near pascal readTable(int file, long position, long size, char far *to)
{
	lseek(file, tableStart + position, 0);
	return farRead(file, to, size) == -1 ? 0 : 1;
}
#endif

/* the tables begin where FILE is now. Read the ones that must be in memory, and leave the others on the disk.
   NAMEOFFSETS is where the names end, and END where the tables that the debugger makes will end. 1 when it worked.
   TDW.EXE and TD286.EXE have all tables in memory, and this only clears what is left of the other way; nothing calls it there */
int far openTables(int file, unsigned long nameOffsets, unsigned long end)
{
	int done = 0;

	while (savedMarks) {
		mark *m = savedMarks;

		savedMarks = savedMarks->next;
		dispose(m);
	}
	loadSegment = 0;
#if !defined(TDW) && !defined(TD286)
	if (nameOffsets > 0x8000L) {
		int count;
		char huge *p;
		long moved;
		long size1, size2, size3, size4;
		symbolTables t;

		count = smaller((nameOffsets >> 16) * 6, 64) + 32;
		t = *symbolTable;
		size1 = symbolTable->lines - symbolTable->modules;
		size2 = symbolTable->types - symbolTable->segments;
		size3 = symbolTable->coverageOffsets - symbolTable->moduleClasses;
		size4 = end - nameOffsets;
		tableFile = file;
		tableStart = lseek(file, 0L, 1);
		if ((p = newFarBlock(size1 + size2 + size3 + size4)) != 0) {
			t.start = p;
			if ((done = readTable(file, symbolTable->modules, size1, p)) != 0) {
				p += size1;
				moved = t.modules;
				t.modules = 0;
				t.files = t.files - moved;
				if ((done = readTable(file, symbolTable->segments, size2, p)) != 0) {
					p += size2;
					moved += t.segments - t.lines;
					t.segments = t.segments - moved;
					t.correlations = t.correlations - moved;
					if ((done = readTable(file, symbolTable->moduleClasses, size3, p)) != 0) {
						p += size3;
						moved += t.moduleClasses - t.types;
						t.moduleClasses = t.moduleClasses - moved;
						t.data = t.data - moved;
						t.coverage = t.coverage - moved;
#ifdef BC30				/* the names, and from the last table read up to them */
						moved += headerOfSymbols.nameBytes + t.names - t.coverageOffsets;
#else
						moved += headerOfSymbols.nameBytes + debugExtra.coverageOffsets * 2;
#endif
						t.nameOffsets = t.nameOffsets - moved;
						t.globalsByName = t.globalsByName - moved;
						t.sortedNames = t.sortedNames - moved;
#ifdef BC30
						t.nameBuckets = t.nameBuckets - moved;
						t.nameChains = t.nameChains - moved;
#endif
						if ((done = newBlocks(count)) != 0)
							*symbolTable = t;
					}
				}
			}
			lseek(file, tableStart, 0);
		}
	}
#endif
	return done;
}

/* the number of the record that diskEntry has, when it is of TABLE; otherwise 0. START is where the table begins */
int far pascal numberInFile(int table, long start, int size)
{
	if (table == lastQuery.table && table != T_NAMES)
		return (unsigned long)(lastQuery.position - start) / size + 1;
	return 0;
}

int far saveMark(void)
{
	mark *m;

	if ((m = newBlock(sizeof(mark))) != 0) {
		m->request = lastQuery;
		m->next = savedMarks;
		savedMarks = m;
	}
	return (int)m;
}

/* get the record of MARK back, and dispose of it and the marks after it */
void far pascal restoreRecord(int mark)
{
	int found = 0;
	struct mark *m;

	while (savedMarks && !found) {
		m = savedMarks;
		if (mark == (int)savedMarks) {
			diskRecord(savedMarks->request.position, savedMarks->request.size, savedMarks->request.table);
			found = 1;
		}
		savedMarks = savedMarks->next;
		dispose(m);
	}
}

/* only dispose of them */
void far pascal forgetMark(int mark)
{
	int found = 0;
	struct mark *m;

	while (savedMarks && !found) {
		m = savedMarks;
		if (mark == (int)savedMarks)
			found = 1;
		savedMarks = savedMarks->next;
		dispose(m);
	}
}
