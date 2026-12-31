/* target: ovr086 */
/* tprof: ovr130 */
/* tdw: seg001_1BC0 */
/* td286: seg007 */
/* td286 bc30: seg007 */
/* opts: -mm -O -d -Y -Z */
/* tprof bc30: seg043 */
/* tdw bc30: seg001_1BD4 */
/* tprofw bc30: seg033_05D8 */
/* td bc30: ovr088 */
/* TABPAGES.C: finds a record of the symbol table, which may lie in far memory, in expanded memory, or in the file */
#include <dos.h>
#include "SYMTAB.H"

/* variables that the headers declare */
char tablesInFile, symbolsInEms, symbolPageCount;
#if defined(TDW) && !defined(BC30)	/* later, and in TD286.EXE, SYMLOAD.C has it */
tableBlock *tableBlocks[TABLES];
#endif

unsigned pageOffsets[4] = { 0, 0x4000, 0x8000, 0xC000 };	/* of the pages in the frame. Nothing uses it */
unsigned char currentPage = NO_PAGE;

/* where each table is, the size of its records, and whether it can stay in the file */
tableKind tableKinds[] = {
	{ 0,				sizeof(symbol),		1 },
	{ AT(modules),			sizeof(moduleRecord),		0 },
	{ AT(files),			sizeof(sourceFile),	0 },
	{ AT(lines),			sizeof(lineRecord),	1 },
	{ AT(scopes),			sizeof(scope),		1 },
	{ AT(segments),			sizeof(segmentRecord),	0 },
	{ AT(correlations),		sizeof(correlation),	0 },
	{ AT(types),			8,			1 },
	{ AT(members),			sizeof(member),		1 },
	{ AT(names),			0,			1 },
	{ AT(data),			1,			0 },
	{ AT(nameOffsets),		sizeof(long),		0 },
	{ AT(globalsByName),		sizeof(int),		0 },
	{ AT(sortedNames),		sizeof(int),		0 },
#ifdef BC30
	{ AT(nameBuckets),		sizeof(nameBucket),	0 },
	{ AT(nameChains),		sizeof(int),		0 },
#endif
	{ AT(classes),			11,			1 },
	{ AT(parents),			sizeof(int),		1 },
	{ AT(overloads),		8,			1 },
	{ AT(scopeClasses),		4,			1 },
	{ AT(moduleClasses),		8,			0 },
	{ AT(coverage),			sizeof(int),		0 },
	{ AT(coverageOffsets),		sizeof(int),		1 },
#ifdef BC30
	{ AT(browserEntries),		sizeof(browserEntry),	1 },
	{ AT(variableRanges),		sizeof(variableRange),	1 },
	{ AT(compilerOptions),		sizeof(long),		1 }
#endif
};

int far pascal pageOfPosition(long position)
{
	return (FP_SEG(position) << 2) + (FP_OFF(position) >> 14);
}

#if defined(TDW) || defined(TD286)
/* where the byte at POSITION of the tables is in memory, or 0. It must be in TABLE */
void far * far pascal placeInBlocks(long position, int table)
{
	tableBlock *block;
	unsigned long offset;

	for (block = tableBlocks[table]; block; block = block->next) {
		offset = position - block->start;
#ifdef BC30
		if ((block->size ? block->size : 0x10000) > offset)
#else
		if (block->size > offset)
#endif
			return block->memory + (unsigned)offset;
	}
	return 0;
}
#ifdef BC30

void far * far pascal lastInBlock(void far *record, int table)
{
	tableBlock *block;

	block = tableBlocks[table];
	while (block && FP_SEG(block->memory) != FP_SEG(record))
		block = block->next;
	return block->memory + ((block->size ? block->size : 0x10000) - tableKinds[table].size);
}
#endif
#endif

/* how far record NUMBER of TABLE is from the start of the tables, or -1. For a name NUMBER says which name,
   and 0 is the start of them all */
long far recordPositionInFile(int number, int table)
{
	long position;

	if (--number == -1 && table != T_NAMES)
		return -1;
	if (table == T_SYMBOLS)
		position = (long)(unsigned)number * sizeof(symbol);
	else if (table == T_NAMES) {
		if (number == -1)
			position = symbolTable->names;
		else
			position = *(long far *)recordAt(number + 1, T_NAME_OFFSETS);
	} else {
		int field;
		unsigned size;

		field = tableKinds[table].position;
		size = tableKinds[table].size;
		position = *(long *)((char *)symbolTable + field) + (long)(unsigned)number * size;
	}
	return position;
}

/* record NUMBER of TABLE, or 0 */
void far * far pascal recordAt(int number, int table)
{
	long position;
#if !defined(TDW) && !defined(TD286)
	unsigned char page, wanted;
#endif

	position = recordPositionInFile(number, table);
#if !defined(TDW) && !defined(TD286)
	page = 0;
#endif
	if (position < 0)
		return 0;
#if defined(TDW) || defined(TD286)
	return placeInBlocks(position, table);
#else
	if (tablesInFile && tableKinds[table].onDisk)
		return diskRecord(position, tableKinds[table].size, table);
	page = pageOfPosition(position);
	position = (unsigned)position & PAGE_SIZE - 1;
	if (!symbolsInEms)
		return MK_FP(FP_SEG(symbolTable->start) + (page << 10), (unsigned)position + FP_OFF(symbolTable->start));
	if (page > symbolPageCount - 4) {
		wanted = page;
		page = larger(symbolPageCount - 4, 0);
		position += (wanted - page) << 14;
	}
	if (page != currentPage) {
		currentPage = page;
		loadSymbolPages();
	}
	return MK_FP(emsSegment, (unsigned)position);
#endif
}

#if defined(TDW) || defined(TD286)
#include "NUMBEROF.C"
#endif

/* put currentPage and the three behind it into the frame */
void far loadSymbolPages(void)
{
	int i;

	if (currentPage != NO_PAGE)
		for (i = 0; i < 4; i++)
			mapPage(symbolsEms, currentPage + i, i, symbolPageCount);
}

/* what switchToPage() needs to get the last record back */
int far holdPageOrMark(void)
{
	return tablesInFile ? saveMark() : currentPage;
}

void far pascal switchToPage(int pageOrMark)
{
	if (symbolsInEms && currentPage != pageOrMark) {
		currentPage = pageOrMark;
		loadSymbolPages();
	} else if (tablesInFile)
		restoreRecord(pageOrMark);
}

void far startPages(void)
{
	currentPage = 0;
	loadSymbolPages();
}

/* P is in the second of the pages in the frame, or in as much far memory: where the same byte is when the
   next page has become the first */
void far * far pascal followingPage(void far *p)
{
	int up;

	if (symbolsInEms) {
		up = 0;
		currentPage++;
		loadSymbolPages();
	} else
		up = PAGE_SIZE >> 4;
	return MK_FP(FP_SEG(p) + up, FP_OFF(p) - PAGE_SIZE);
}

void far forgetSymbolPage(void)
{
	currentPage = NO_PAGE;
}
