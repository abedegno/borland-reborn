/* target: ovr089 */
/* tprof: ovr129 */
/* td286: seg038 */
/* td286 bc30: seg040 */
/* opts: -mm -O -d -Y -Z */
/* also at: 0B20 0B25 0B2D 0B32 1F88 24B3 */
/* tdw: seg012_0000 */
/* tdw bc30: seg013_0000 */
/* tprof bc30: ovr138 */
/* tprofw bc30: seg032_0000 */
/* td bc30: ovr091 */
/* SYMLOAD.C: reads the symbol table of a program, which TLINK or TDSTRIP has put behind it or into a .TDS file, sorts
   the symbols and the modules, and moves everything to where the program was loaded.

   The tables go to one far block, to expanded memory, or, when there is not enough of both, stay partly in the file
   (DISKTAB.C). Names are sorted by a task that works while the debugger waits for a key (TASKS.C); all else is
   done at once. During the loading four blocks help:
	namePlace	where each name is: its page of 16 KB and the offset in it, as a far pointer
	nameCopy	the names themselves, when the tables are not in ordinary memory
	globalSymbols	the name of each global symbol, so that a symbol's record need not be read for it
	theGlobalNumbers the numbers of the global symbols, which are sorted here

   TDW.EXE and TD286.EXE, which work in protected mode, do it in another way: each table is read into a block of its own, or into
   a list of them (tableBlock) when it has more than 64K. A block ends with the scopes of a segment, the symbols of a module or
   the lines of a file, so that these lie behind each other. It never leaves tables in the file: nothing there sets tablesInFile */
#include <dos.h>
#include <io.h>
#include <fcntl.h>
#include <alloc.h>
#include "MENUS.H"
#include "FILES.H"
#include "TASKS.H"
#include "SYMLOAD.H"
#include "UNMANGLE.H"
#include "CLASSES.H"
#include "LOADPROG.H"
#include "WINPROG.H"
#include "REMOTE.H"
#include "CLASSWIN.H"
#include "CONFIG.H"
#include "TOOLS.H"
#if defined(TDW) || defined(TD286)
#include "SYMBOLS.H"
#endif
#ifdef BC30
#include "NAMEHASH.H"
#endif
#ifdef PROFILER
/* of ROUTINES.H, whose countUnits() is another one */
extern int routineCount;			/* all functions of the program */
#include "OVERLAYS.H"
extern int routineGlobals;			/* those among the global symbols */
extern unsigned far *globalModules;		/* the module of each global symbol */
void far findProgramEnd(void);
void far findModules(void);			/* fills globalModules */
#ifdef BC30
void far areasForTable(char *name);		/* MAINCMDS.H */
#endif
#endif

#define DEBUG_MAGIC	0x52FB			/* debugHeader.magic */
#define CODEVIEW_MAGIC	('N' | 'B' << 8)	/* "NB": what stands before and behind Microsoft's tables */
#define EXE_MAGIC	('M' | 'Z' << 8)
#define EXTENSION_SIZE	sizeof(debugExtra)	/* a table of a newer version may have more: that is not read */
#define MOST_SEGMENTS	512			/* in selectors[] */
#define MOST_NAMES	0x3F80
#define NAMES_SHARED	128			/* bytes of the names that two blocks have (TDW.EXE and TD286.EXE) */
#define COPIED_AT_ONCE	128			/* bytes of the names, while tablesInFile */
#define FAR_BLOCK_END	0xFF00			/* go no further with one pointer */
#if defined(TDW) || defined(TD286)
#define MOST_IN_BLOCK	0xFE00			/* bytes of a table in one tableBlock */
#ifdef BC30
#define GLOBALS_IN_BLOCKS				/* the global symbols, too, may need more than one block */
#endif
#endif
#define SORT_STACK	BY_VERSION(1024, 2048)
#ifdef BC30
#define SORTING_NAMES	1			/* sorting: what the task is at */
#define SORTING_GLOBALS	2
#endif
#define OVERLAY_STUB	0x3FCD			/* INT 3Fh: how the stubs of an overlay begin */
#define FAR_JUMP	0xEA

typedef struct {
	char id[4];				/* "FBOV", "FBDB": the kind of what follows */
	long size;				/* without this header */
	char unknown8[8];			/* nothing here reads it */
} appendedHeader;

typedef struct {				/* the start of an .EXE file */
	int magic;
	unsigned lastPage;	/* bytes in it, or 0 for a full one */
	unsigned pages;		/* of 512 bytes */
	char rest[58];
} exeHeader;

#if defined(TDW) || defined(BC30) && !defined(TD286)
int far pascal compareGlobal(unsigned far *a, unsigned far *b);
#endif

typedef int (far pascal *numberComparison)(unsigned far *a, unsigned far *b);

/* what a task that sorts has to take up again after a pause */
typedef struct {
	unsigned far *numbers;
	numberComparison compare;
	int page;
} sortState;

static int symbolFile = -1;			/* open while tablesInFile */
#ifdef BC30
#ifdef TD286
static			/* the others keep it with a table that is put away (TABLESET.C) */
#endif
int sorting = 0;				/* what the task does: SORTING_, or 0 when there is none */
#else
static char sorting = 0;			/* the task runs */
#endif
#if !defined(TDW) && !defined(TD286)
static unsigned char firstInFrame = NO_PAGE;	/* the pages that compareNames() has mapped */
static unsigned char secondInFrame = NO_PAGE;
#endif
static char quiet = 0;				/* set by readTableQuietly(), and read by nothing */

typedef struct {
	unsigned char id;			/* TID_ */
	int name;
	int size;
	unsigned char info;
	int to;
} plainRecord;
typedef struct {				/* a type with limits takes two records */
	plainRecord type;
	long least, most;
} rangeRecord;

/* the types that are there without a program. Their places give the TYPE_ numbers of TYPES.H */
static struct {
	plainRecord nothing;
	rangeRecord whole[6];
	plainRecord reals[5];
	rangeRecord character;
	plainRecord large[3];
} ownTypes = {
	{ TID_VOID, 0, 0 },
	{
		{ { TID_SCHAR, 0, 1 }, -128L, 127L },
		{ { TID_SINT, 0, 2 }, -32768L, 32767L },
		{ { TID_SLONG, 0, 4 }, 0x80000000L, 0x7FFFFFFFL },
		{ { TID_UCHAR, 0, 1 }, 0L, 255L },
		{ { TID_UINT, 0, 2 }, 0L, 65535L },
		{ { TID_ULONG, 0, 4 }, 0L, 0xFFFFFFFFL }
	},
	{
		{ TID_FLOAT, 0, 4 },
		{ TID_DOUBLE, 0, 8 },
		{ TID_EXTENDED, 0, 10 },
		{ TID_REAL48, 0, 6 },				/* Turbo Pascal's real */
		{ TID_BOOL, 0, 1 }
	},
	{ { TID_PCHAR, 0, 1 }, 0L, 255L },			/* Pascal's char */
	{
		{ TID_SQUAD, 0, 8 },
		{ TID_UQUAD, 0, 8 },
		{ TID_TBYTE, 0, 10 }
	}
};

#ifdef TD286	/* match: Turbo C 2.01 orders the variables by a sum over their names, and these two would not fit */
#define sortSymbols		symbolsToSort
#define countOfComparisons	stepsSincePause
#endif

#if defined(BC30) && !defined(TD286)
static char *debuggedModule;			/* the Windows program that the table is for */
static unsigned far *sortedArray;		/* what quickSort() works on; only set */
static int far *sortSymbols;			/* the names of the symbols that are sorted now, from baseOfIndex on */
static int far *globalSymbols;
static int baseOfIndex;
static unsigned far *theGlobalNumbers;
#ifndef TDW
static void far * far *namePlace;
static char far *nameCopy;
#endif
static numberComparison compareBy;
static unsigned countOfComparisons;		/* comparisons since the last pause */
static int sortingTaskId;
#ifdef TDW
static long allTablesStart;			/* where the tables begin in the file */
#else
static void far *reservedBlocks;
#endif
static unsigned addedParagraph;			/* the segment for which the symbols are right now */
#ifdef TDW
tableBlock *tableBlocks[TABLES];
#endif
int loadSegment;
int nameLength;
#else
static unsigned far *theGlobalNumbers;
#ifdef KNOWS_WINDOWS
static char *debuggedModule;			/* the Windows program that the table is for */
#endif
#ifndef BC30
static void far *reservedBlocks;
#endif
static int sortingTaskId;
static unsigned far *sortedArray;		/* what quickSort() works on; only set */
static int far *sortSymbols;			/* the names of the symbols that are sorted now, from baseOfIndex on */
int loadSegment;
#ifdef TD286
tableBlock *tableBlocks[TABLES];
#endif
#if !defined(TDW) && !defined(TD286)
static void far * far *namePlace;
static char far *nameCopy;
#endif
static int far *globalSymbols;
static int baseOfIndex;
static unsigned countOfComparisons;		/* comparisons since the last pause */
static unsigned addedParagraph;			/* the segment for which the symbols are right now */
int nameLength;
#if defined(TDW) || defined(TD286)
static long allTablesStart;			/* where the tables begin in the file */
#endif
static numberComparison compareBy;
#endif

#define isAddressKind(kind)	((kind) == SC_STATIC || (kind) == SC_ABSOLUTE || (kind) == SC_CONSTANT)
#define hasAddress(s)	isAddressKind(classOf(s))

#if defined(TDW) || defined(TD286)
#define symbolAt	symbolEntryAt
#define moduleAt	moduleRecordAt
#define segmentAt	codeSegmentNumber
#define typeAt		rawTypeAt
#else
static symbol far * far pascal symbolAt(int number)
{
	return recordAt(number, T_SYMBOLS);
}

static moduleRecord far * far pascal moduleAt(int number)
{
	return recordAt(number, T_MODULES);
}

static segmentRecord far * far pascal segmentAt(int number)
{
	return recordAt(number, T_SEGMENTS);
}

static typeRecord far * far pascal typeAt(int number)
{
	return recordAt(number, T_TYPES);
}

#endif

static scope far * far scopeAt(int number)
{
	return recordAt(number, T_SCOPES);
}

/* in a task: let the debugger go on now and then, more often while a dialog is open. Another sort may have run when the task
   comes back, and other pages of the table may be in the frame */
#define PAUSE() \
	if (state) { \
		if ((dialogState ? 4 : 32) <= ++countOfComparisons) { \
			countOfComparisons = 0; \
			state->page = holdPageOrMark(); \
			pauseTask(); \
			sortedArray = state->numbers; \
			compareBy = state->compare; \
			switchToPage(state->page); \
		} \
	}

#define SWAP(a, b) { \
		unsigned t; \
		t = *(a); \
		*(a) = *(b); \
		*(b) = t; \
	}

/* sort COUNT numbers by compareBy. STATE is 0 when this is not a task.
   match: the compiler joins the ends of two SWAP()s at two places, although T is another variable in each. Turbo C++ 1.00 as
   sold does not do that: only Borland's changed compiler gives the right code (../tdstrip/tools/TAILS.ASM) */
static void near pascal quickSortNumbers(unsigned far *numbers, unsigned count, sortState *state)
{
	unsigned far *low;
	unsigned far *high;
	unsigned below, above;

	for (;;) {
		if (count <= 2) {
			if (count == 2) {
				if (compareBy(numbers, high = numbers + 1) > 0)
					SWAP(numbers, high);
			}
			return;
		}
		/* the median of the first, the middle and the last one goes to the front */
		high = numbers + (count - 1);
		low = numbers + count / 2;
		if (compareBy(low, high) > 0)
			SWAP(low, high);
		if (compareBy(low, numbers) > 0)
			SWAP(low, numbers)
		else if (compareBy(numbers, high) > 0)
			SWAP(numbers, high);
		if (count == 3) {
			SWAP(numbers, low);
			return;
		}
		low = numbers + 1;
		do {
			PAUSE();
			while (compareBy(low, numbers) < 0) {
				PAUSE();
				if (low < high)
					low++;
				else
					goto divided;
			}
			while (low < high) {
				PAUSE();
				if (compareBy(numbers, high) < 0)
					high--;
				else {
					SWAP(low, high);
					low++;
					high--;
					break;
				}
			}
		} while (low < high);
divided:
		if (compareBy(low, numbers) < 0)
			SWAP(low, numbers);
		below = low - numbers;
		above = count - below;
		if (below < above) {
			if (below > 0)
				quickSortNumbers(numbers, below, state);
			count = above;
			numbers = low;
		} else {
			if (above > 0)
				quickSortNumbers(low, above, state);
			count = below;
		}
	}
}

/* sort COUNT numbers by COMPARE, without a pause */
void far sortArrayNow(unsigned far *numbers, unsigned count, numberComparison compare)
{
	sortedArray = numbers;
	if (count >= 2) {
		compareBy = compare;
		quickSortNumbers(numbers, count, 0);
	}
}

#ifdef BC30
int far sortingNames(void)
{
	return sorting != 0;
}

int far sortingGlobals(void)
{
	return sorting == SORTING_GLOBALS;
}
#else
int far sortingNames(void)
{
	return sorting;
}
#endif

/* the same with pauses, for a task, which ends when the numbers are sorted */
void far sortNumbersBackground(unsigned far *numbers, unsigned count, numberComparison compare)
{
	sortState state;

	sortedArray = numbers;
	if (count >= 2) {
		state.numbers = numbers;
		state.compare = compareBy = compare;
		quickSortNumbers(numbers, count, &state);
	}
#ifndef BC30
	sorting = 0;
	endTask(0);
#endif
}

/* how many global symbols have an address or a value. Finds the first of them, too, and gets memory for the index of
   segments when the symbols stay in the file.
   bug (read, not run): nobody looks whether there was memory for that index */
static int near countGlobals(void)
{
	int segment;
	unsigned segments;
	unsigned inSegments;
	int count;
	symbol far *s;
#ifdef GLOBALS_IN_BLOCKS
	symbol far *last;		/* of its block */
#endif
#if defined(BC30) && !defined(TD286)
	unsigned n;
#else
	int n;
#endif

	segment = -1;
	segments = 0;
	inSegments = 0;
	s = symbolAt(1);
#ifdef GLOBALS_IN_BLOCKS
	last = lastInBlock(s, T_SYMBOLS);
#endif
	symbolTable->firstWithAddress = 0;
	count = 0;
	for (n = 1; n <= headerOfSymbols.globals; n++) {
		if (hasAddress(s)) {
			if (symbolTable->firstWithAddress == 0)
				symbolTable->firstWithAddress = n;
			count++;
		}
		if (tablesInFile) {
			if (classOf(s) == SC_STATIC) {
				inSegments++;
				if (s->segment != segment) {
					segments++;
					segment = s->segment;
				}
			}
			s = symbolAt(n + 1);
#ifdef GLOBALS_IN_BLOCKS
		} else if (s == last) {
			s = symbolAt(n + 1);
			last = lastInBlock(s, T_SYMBOLS);
#endif
		} else
			s++;
	}
	if (segments && inSegments) {
		symbolTable->globalIndex = newFarBlock(segments * sizeof(segmentIndex));
		symbolTable->globalIndex->offsets = newFarBlock(inSegments * sizeof(unsigned));
	} else
		symbolTable->globalIndex = 0;
	return count;
}

#if defined(TDW) || defined(TD286)
/* where the name with that number is, which counts from 0 here; or 0 */
static char far * near pascal placeOfName(int number)
{
	long position;
	tableBlock *block;

	position = ((long far *)tableBlocks[T_NAME_OFFSETS]->memory)[number];
	block = tableBlocks[T_NAMES];
	do {
		unsigned long offset;

		offset = position - block->start;
		if (block->size > offset)
			return block->memory + (unsigned)offset;
		block = block->next;
	} while (block);
	return 0;
}

/* the order of the names with the numbers A and B, which count from 0 here. With READABLE, names of C++ are compared as they are
   in the source */
static int near compareNames(int a, int b, int readable)
{
	char buffer[LONGEST_SYMBOL - 1];
	char far *first;
	char far *second;

	first = placeOfName(a);
	second = placeOfName(b);
	if (readable) {
		buffer[sizeof(buffer) - 1] = 0;
		if (*first == '@') {
			farMemmove(buffer, first, sizeof(buffer) - 1);
			readableName(buffer, scratch, NAME_SIZE - 1, 0, 0, 0);
			first = scratch;
		}
		if (*second == '@') {
			farMemmove(buffer, second, sizeof(buffer) - 1);
			readableName(buffer, spelledName, NAME_SIZE - 1, 0, 0, 0);
			second = spelledName;
		}
	}
	return farStrcmp(first, second);
}
#else
/* the order of the names with the numbers A and B, which count from 0 here. With READABLE, names of C++ are compared as they are
   in the source */
static int near compareNames(int a, int b, int readable)
{
	char far *first;
	char far *second;
	void far *firstPlace;
	void far *secondPlace;
	char buffer[LONGEST_SYMBOL - 1];

	if (namePlace == 0) {
		long position;

		position = recordPositionInFile(a + 1, T_NAMES);
		firstPlace = MK_FP(pageOfPosition(position), (unsigned)position & PAGE_SIZE - 1);
		position = recordPositionInFile(b + 1, T_NAMES);
		secondPlace = MK_FP(pageOfPosition(position), (unsigned)position & PAGE_SIZE - 1);
	} else {
		firstPlace = namePlace[a];
		secondPlace = namePlace[b];
	}
	if (nameCopy) {
		first = MK_FP(FP_SEG(nameCopy) + (FP_SEG(firstPlace) << 10), FP_OFF(nameCopy) + FP_OFF(firstPlace));
		second = MK_FP(FP_SEG(nameCopy) + (FP_SEG(secondPlace) << 10), FP_OFF(nameCopy) + FP_OFF(secondPlace));
	} else if (tablesInFile) {
		first = diskRecord(((unsigned long)FP_SEG(firstPlace) << 14) + FP_OFF(firstPlace), 0, T_NAMES);
		farMemmove(buffer, first, sizeof(buffer));
		first = buffer;
		second = diskRecord(((unsigned long)FP_SEG(secondPlace) << 14) + FP_OFF(secondPlace), 0, T_NAMES);
	} else if (symbolsInEms) {
		/* two pages for each name: it may go on in the next one */
#if defined(BC30) && !defined(TD286)
		unsigned inFrame;
		unsigned char firstPage;
		unsigned char secondPage;
#else
		unsigned char firstPage;
		unsigned char secondPage;
		unsigned inFrame;
#endif

		firstPage = FP_SEG(firstPlace);
		secondPage = FP_SEG(secondPlace);
		if (namePlace == 0 || holdPageOrMark() == NO_PAGE)
			firstInFrame = secondInFrame = NO_PAGE;
		if (firstPage != firstInFrame) {
			mapPage(symbolsEms, firstPage, 0, symbolPageCount);
			mapPage(symbolsEms, firstPage + 1, 1, symbolPageCount);
			firstInFrame = firstPage;
		}
		if (secondPage != firstPage) {
			if (secondPage != secondInFrame) {
				mapPage(symbolsEms, secondPage, 2, symbolPageCount);
				mapPage(symbolsEms, secondPage + 1, 3, symbolPageCount);
				secondInFrame = secondPage;
			}
			inFrame = 2 * PAGE_SIZE;
		} else
			inFrame = 0;
		first = MK_FP(emsSegment, FP_OFF(firstPlace));
		second = MK_FP(emsSegment, inFrame + FP_OFF(secondPlace));
	} else {
		first = MK_FP(FP_SEG(symbolTable->start) + (FP_SEG(firstPlace) << 10), FP_OFF(symbolTable->start) + FP_OFF(firstPlace));
		second = MK_FP(FP_SEG(symbolTable->start) + (FP_SEG(secondPlace) << 10), FP_OFF(symbolTable->start) + FP_OFF(secondPlace));
	}
	if (readable) {
		buffer[sizeof(buffer) - 1] = 0;
		if (*first == '@') {
			farMemmove(buffer, first, sizeof(buffer) - 1);
			readableName(buffer, scratch, NAME_SIZE - 1, 0, 0, 0);
			first = scratch;
		}
		if (*second == '@') {
			farMemmove(buffer, second, sizeof(buffer) - 1);
			readableName(buffer, spelledName, NAME_SIZE - 1, 0, 0, 0);
			second = spelledName;
		}
	}
	return farStrcmp(first, second);
}
#endif

/* the order of two global symbols: by name; of two with the same name a member function comes first */
int far pascal compareGlobal(unsigned far *a, unsigned far *b)
{
#if defined(BC30) && !defined(TD286)
	int name;
	int other;
	typeRecord far *type;
	int result;
#else
	int name;
	typeRecord far *type;
	int result;
	int other;
#endif

	name = sortSymbols[*a - baseOfIndex];
	other = sortSymbols[*b - baseOfIndex];
	result = compareNames(name, other, debugExtra.classes || headerOfSymbols.flags & DF_CPP);
	if (result == 0) {
		type = typeAt(symbolAt(*a)->type);
		if (isMemberFunction(type))
			result = -1;
		else {
			type = typeAt(symbolAt(*b)->type);
			if (isMemberFunction(type))
				result = 1;
		}
		forgetSymbolPage();
	}
	return result;
}

#ifdef BC30
/* the same for the task, which has no table with the names of the symbols */
int far pascal compareGlobalLater(unsigned far *a, unsigned far *b)
{
#if defined(BC30) && !defined(TD286)
#ifndef TDW
	int mark = holdPageOrMark();	/* what the debugger had in the page frame */
#endif
	int name;
	int other;
	typeRecord far *type;
	int result;
#else
	int name;
	typeRecord far *type;
	int result;
	int other;
#endif

	name = *a;
	other = *b;
	name = symbolAt(name)->name - 1;
	other = symbolAt(other)->name - 1;
	result = compareNames(name, other, debugExtra.classes || headerOfSymbols.flags & DF_CPP);
	if (result == 0) {
		type = typeAt(symbolAt(*a)->type);
		if (isMemberFunction(type))
			result = -1;
		else {
			type = typeAt(symbolAt(*b)->type);
			if (isMemberFunction(type))
				result = 1;
		}
	}
#if !defined(TDW) && !defined(TD286)
	forgetSymbolPage();
	switchToPage(mark);
#endif
	return result;
}
#endif

/* the order of two modules, by name */
int far pascal compareModule(unsigned far *a, unsigned far *b)
{
	moduleRecord far *modules;
	int name;
	int other;

	modules = moduleAt(1);
	name = (modules + *a - 1)->name - 1;
	other = (modules + *b - 1)->name - 1;
#if !defined(TDW) && !defined(TD286)
	if (!tablesInFile && nameCopy == 0)
		forgetSymbolPage();
#endif
	return compareNames(name, other, 0);
}

/* the order of two names, for the task: what the debugger had in the page frame must be there again afterwards */
int far pascal compareNumberedTexts(unsigned far *a, unsigned far *b)
{
#if !defined(TDW) && !defined(TD286)
	int mark;
#endif
	int result;

#if !defined(TDW) && !defined(TD286)
	mark = holdPageOrMark();
#endif
	result = compareNames(*a - 1, *b - 1, 0);
#if !defined(TDW) && !defined(TD286)
	if (!tablesInFile) {
		forgetSymbolPage();
		switchToPage(mark);
	} else
		forgetMark(mark);
#endif
	return result;
}

/* put the numbers of the COUNT symbols with an address, from symbol NUMBER on, into NUMBERS, and their names into
   NAMES, if that is not 0. While tablesInFile, INDEX gets an entry for each segment, with the offsets of its symbols.
   bug (read, not run): INDEX is 0 when none of the symbols lies in a segment, and is used all the same: the last lines then
   write to the interrupt vectors, at 0000:0004 and 0000:000A */
static void near pascal indexSymbols(unsigned far *numbers, segmentIndex far *index, int number, int far *names, unsigned count)
{
#ifdef BC30
	unsigned n;
#endif
#if defined(BC30) && !defined(TD286)
	unsigned start;
#else
	int start;
#endif
	symbol far *s;
#ifdef GLOBALS_IN_BLOCKS
	symbol far *last;		/* of its block */
#endif
	unsigned far *offsets;
	int segment;
#if defined(BC30) && !defined(TD286)
	unsigned segments;
	unsigned inSegments;
#else
	int segments;
	int inSegments;
#endif
#ifndef BC30
	unsigned n;
#endif

	start = number;
	s = symbolAt(baseOfIndex = number);
#ifdef GLOBALS_IN_BLOCKS
	last = lastInBlock(s, T_SYMBOLS);
#endif
	segment = -1;
	segments = 0;
	inSegments = 0;
	if (tablesInFile)
		offsets = index->offsets;
	for (n = 0; n < count; number++) {
#ifdef BC30
		int kind;

		kind = classOf(s);
		if (isAddressKind(kind)) {
#else
		if (hasAddress(s)) {
#endif
			numbers[n] = number;
			n++;
			if (names)
				*(names + number - baseOfIndex) = s->name - 1;
		} else if (n == 0)
			baseOfIndex++;
		if (tablesInFile) {
#ifdef BC30
			if (kind == SC_STATIC) {
#else
			if (classOf(s) == SC_STATIC) {
#endif
				if (s->segment != segment) {
					if (segments++) {
						index->count = start + inSegments - index->first;
						index->last = 0;
						index++;
					} else
						start = number;
					segment = index->segment = s->segment;
					index->first = number;
					index->offsets = offsets;
				}
				*offsets = s->offset;
				offsets++;
				inSegments++;
			}
			s = symbolAt(number + 1);
#ifdef GLOBALS_IN_BLOCKS
		} else if (s == last) {
			s = symbolAt(number + 1);
			last = lastInBlock(s, T_SYMBOLS);
#endif
		} else
			s++;
	}
	if (tablesInFile) {
		index->count = start + inSegments - index->first;
		index->last = 1;
	}
	forgetSymbolPage();
}

/* four functions that do nothing. match: their names give the order of the overlay's entries */
void far nothingNeeded(void)
{
}

int far always1(void)
{
	return 1;
}

void far noOp1(void)
{
}

void far nothing(void)
{
}

/* fill theGlobalNumbers with the global symbols that have an address or a value, by name (in 3.0 by their numbers) */
static void near sortGlobals(void)
{
	if (headerOfSymbols.globals) {
		indexSymbols(theGlobalNumbers, symbolTable->globalIndex, symbolTable->firstWithAddress, globalSymbols, symbolTable->globalCount);
#ifndef BC30				/* keepGlobals() does it */
		sortSymbols = globalSymbols;
		sortArrayNow(theGlobalNumbers, symbolTable->globalCount, compareGlobal);
#endif
	}
}

/* fill symbolTable->modulesByName */
static void near sortModules(void)
{
	unsigned far *p;
	int n;

	p = symbolTable->modulesByName;
	for (n = 1; n <= headerOfSymbols.modules; n++, p++)
		*p = n;
	sortArrayNow(symbolTable->modulesByName, headerOfSymbols.modules, compareModule);
}

#if defined(PROFILER) && defined(BC30)
/* the number of the first block that the table has for the coverage analysis of SEGMENT */
static int far pascal firstBlockIn(int segment)
{
	return *(int far *)recordAt(segment, T_COVERAGE);
}

/* the order of two segments by these */
int far pascal compareFirstBlock(unsigned far *a, unsigned far *b)
{
	return firstBlockIn(*a) - firstBlockIn(*b);
}

/* fill symbolTable->segmentsByCoverage: the segments in the order of their first blocks; then in place of each one how many
   blocks there are from its first one to the next segment's.
   bug (read, not run): so the numbers stand in this order, and BLOCKS.C looks for them by the number of the segment. It is the same
   when the segments have their blocks one after the other */
static void far countSegmentBlocks(void)
{
	unsigned far *p;
	unsigned n;

	if (symbolTable->segmentsByCoverage) {
		p = symbolTable->segmentsByCoverage;
		for (n = 1; n <= headerOfSymbols.segments; p++, n++)
			*p = n;
		sortArrayNow(symbolTable->segmentsByCoverage, headerOfSymbols.segments, compareFirstBlock);
		p = symbolTable->segmentsByCoverage;
		for (n = 1; n <= headerOfSymbols.segments; n++, p++)
			*p = (n < headerOfSymbols.segments ? firstBlockIn(p[1]) : debugExtra.coverageOffsets + 1) - firstBlockIn(*p);
	}
}
#endif

/* the task that sorts all names */
void far orderNameNumbers(void)
{
#ifdef BC30				/* and before them the global symbols */
	if (sorting == SORTING_GLOBALS) {
		if (headerOfSymbols.globals)
			sortNumbersBackground(recordAt(1, T_GLOBALS_BY_NAME), symbolTable->globalCount, compareGlobalLater);
		sorting = SORTING_NAMES;
	}
	if (sorting == SORTING_NAMES) {
		sortNumbersBackground(recordAt(1, T_SORTED_NAMES), headerOfSymbols.names, compareNumberedTexts);
		sorting = 0;
	}
	endTask(0);
#else
	sortNumbersBackground(recordAt(1, T_SORTED_NAMES), headerOfSymbols.names, compareNumberedTexts);
#endif
}

/* find where each name begins, change its letters to capitals or small ones as nameCase says, and start the task that sorts
   them */
static void near prepareNames(void)
{
#if defined(TDW) || defined(TD286)
	unsigned far *sorted;
#ifdef BC30
	char far *name;
#endif
	unsigned names;
	char far *p;
	unsigned long position;			/* in the table of names */
	unsigned long start;			/* the same of BLOCK */
	long far *offsets;
	tableBlock *block = tableBlocks[T_NAMES];
	unsigned n = 0;

	names = headerOfSymbols.names;
	p = block->memory;
	position = 0;
	start = 0;
	offsets = recordAt(1, T_NAME_OFFSETS);
	nameLength = 0;
	if (nameCase && symbolTable->units)
		nameCase = CASE_CAPITALS;
#ifdef BC30
	for (n = 1; n <= names; n++, offsets++) {
		int length = 0;

		if (n % MOST_NAMES == 0)	/* bug (read, not run): now this is one too far, but only with as many names as there can be */
#else
	for (n = 0; n < names; n++, offsets++) {
		int length = 0;

		if ((n + 1) % MOST_NAMES == 0)
#endif
			offsets = recordAt(n + 1, T_NAME_OFFSETS);
		*offsets = position + symbolTable->names;
		if (start + block->size <= position) {
			start += block->size;
#if defined(TDW) && defined(BC30)	/* match: the order in which it is worked out */
			p = block->next->memory + (position - start);
#else
			p = block->next->memory + (unsigned)(position - start);
#endif
			block = block->next;
		}
#ifdef BC30
		name = p;
#endif
		while (*p) {
			if (nameCase == CASE_SMALL && *p >= 'A' && *p <= 'Z')
				*p += 'a' - 'A';
			if (nameCase == CASE_CAPITALS && *p >= 'a' && *p <= 'z')
				*p += 'A' - 'a';
			p++;
			length++;
		}
#ifdef BC30
		farMemmove(scratch, name, ++length);
		addNameToHash(n, scratch);
		p++;
#else
		p++;
		length++;
#endif
		position += length;
		if (length - 1 > nameLength)
			nameLength = length - 1;
	}
	sorted = recordAt(1, T_SORTED_NAMES);
	for (n = 1; n <= names; n++, sorted++)
		*sorted = n;
#else
#if defined(BC30) && !defined(TD286)
	unsigned far *sorted;
	char far *name;
	unsigned names;
	char far *p;
	long position;
	long far *offsets;
	void far * far *places;
	int length;
	unsigned n = 0;
	char *q;
#else
	unsigned far *sorted;
	unsigned names;
	char far *p;
	long position;
	long far *offsets;
	void far * far *places;
	unsigned n = 0;
	int length;
#endif

	names = headerOfSymbols.names;
	p = nameCopy ? nameCopy : recordAt(0, T_NAMES);
	position = symbolTable->names;
	places = namePlace;
	nameLength = 0;
	if (nameCase && symbolTable->units)
		nameCase = CASE_CAPITALS;
#ifdef BC30
	for (n = 1; n <= names; n++, places++) {
#else
	for (n = 0; n < names; n++, places++) {
#endif
		length = 0;
		*places = MK_FP(pageOfPosition(position), (unsigned)position & PAGE_SIZE - 1);
		if (tablesInFile && nameCopy == 0)
			p = diskRecord(position, 0, T_NAMES);
		else if (FP_OFF(p) > PAGE_SIZE) {
			if (nameCopy)
				p = MK_FP(FP_SEG(p) + (PAGE_SIZE >> 4), FP_OFF(p) - PAGE_SIZE);
			else
				p = followingPage(p);
		}
#ifdef BC30
		name = p;
#endif
		while (*p) {
			if (!tablesInFile || nameCopy) {
				if (nameCase == CASE_SMALL && *p >= 'A' && *p <= 'Z')
					*p += 'a' - 'A';
				else if (nameCase == CASE_CAPITALS && *p >= 'a' && *p <= 'z')
					*p += 'A' - 'a';
			}
			p++;
			length++;
		}
#ifdef BC30
		farMemmove(scratch, name, ++length);
		if (tablesInFile && nameCopy == 0)
			for (q = scratch; *q; q++)
				if (nameCase == CASE_SMALL && *q >= 'A' && *q <= 'Z')
					*q += 'a' - 'A';
				else if (nameCase == CASE_CAPITALS && *q >= 'a' && *q <= 'z')
					*q += 'A' - 'a';
		addNameToHash(n, scratch);
		p++;
#else
		p++;
		length++;
#endif
		position += length;
		if (length - 1 > nameLength)
			nameLength = length - 1;
	}
	offsets = recordAt(1, T_NAME_OFFSETS);
	places = namePlace;
	for (n = 0; n < names; n++, offsets++, places++) {
		*offsets = ((unsigned long)FP_SEG(*places) << 14) + FP_OFF(*places);
		if (FP_OFF(offsets) > PAGE_SIZE)
			offsets = followingPage(offsets);
	}
	if (nameCopy)
		nameCopy = (char huge *)nameCopy - symbolTable->names;		/* from now on positions in the tables serve for it, too */
	sorted = recordAt(1, T_SORTED_NAMES);
	for (n = 1; n <= names; n++, sorted++)
		*sorted = n;
#endif
#ifndef BC30				/* keepGlobals() does it */
	if (!tablesInFile) {
		/* bug (read, not run): newTask() gives -1 or -2 when it cannot, and never 0 */
		if ((sortingTaskId = newTask(orderNameNumbers, SORT_STACK)) == 0)
			fatal("Can't start symbol table sorting task");
		else
			sorting++;
	}
#endif
}

#ifdef BC30
void far startSorting();			/* match: it was declared without its argument */

/* put theGlobalNumbers into the table that they came from (so this moves nothing), and start the task that sorts them; or sort
   them now, while tablesInFile */
static void near keepGlobals(void)
{
	if (!tablesInFile) {
		farMemmove(recordAt(1, T_GLOBALS_BY_NAME), theGlobalNumbers, symbolTable->globalCount * sizeof(int));
		startSorting(SORTING_GLOBALS);
	} else if (symbolTable->globalCount) {
		sortSymbols = globalSymbols;
		sortArrayNow(theGlobalNumbers, symbolTable->globalCount, compareGlobal);
		farMemmove(recordAt(1, T_GLOBALS_BY_NAME), theGlobalNumbers, symbolTable->globalCount * sizeof(int));
	}
}
#endif

/* get memory for the sorted symbols of one module or unit, which has COUNT symbols from number FIRST on. The pointer to them
   goes into TABLE, at place N of TOTAL; behind these places come as many for the indexes of segments. 0 when there is no memory */
#ifdef BC30				/* COUNTSONLY: without the symbols, for a unit: they are found by their hash */
static int near pascal newSymbolIndex(int first, int count, void far * far *table, int n, int total, int countsOnly)
#else
static int near pascal newSymbolIndex(int first, int count, void far * far *table, int n, int total)
#endif
{
#if defined(BC30) && !defined(TD286)
	unsigned all;
	int located;
#else
	int located;
	unsigned all;
#endif

	all = 0;
	located = 0;
	if (count) {
		symbol far *s;
		int segment;
		int segments;
		unsigned inSegments;

		s = symbolAt(first);
		segment = -1;
		segments = 0;
		inSegments = 0;
		while (count--) {
#ifdef BC30
			int kind;

			kind = classOf(s);
			if (kind == SC_STATIC || kind == SC_ABSOLUTE)
				located++;
			else if (kind == SC_CONSTANT)
				all++;
			if (tablesInFile && kind == SC_STATIC) {
#else
			if (classOf(s) == SC_STATIC || classOf(s) == SC_ABSOLUTE)
				located++;
			else if (classOf(s) == SC_CONSTANT)
				all++;
			if (tablesInFile && classOf(s) == SC_STATIC) {
#endif
				inSegments++;
				if (s->segment != segment) {
					segments++;
					segment = s->segment;
				}
			}
			if (tablesInFile)
				s = symbolAt(++first);
			else
				s++;
		}
		if ((all += located) != 0) {
#ifdef BC30
			if (countsOnly) {
				if ((table[n] = newFarBlock(sizeof(sortedSymbols) - sizeof(unsigned))) == 0)
					return 0;
				((sortedSymbols far *)table[n])->byAddress = located;
				((sortedSymbols far *)table[n])->byName = all;
			} else {
#endif
			if ((table[n] = newFarBlock((all + 3) * sizeof(unsigned))) == 0)
				return 0;
			((sortedSymbols far *)table[n])->byAddress = located;
			((sortedSymbols far *)table[n])->byName = all;
			((sortedSymbols far *)table[n])->symbols[0] = 0;
#ifdef BC30
			}
#endif
		}
		if (segments && inSegments) {
			if ((*(table + total + n) = newFarBlock(segments * sizeof(segmentIndex))) == 0)
				return 0;
			if ((((segmentIndex far *)*(table + total + n))->offsets = newFarBlock(inSegments * sizeof(unsigned))) == 0)
				return 0;
		} else
			*(table + total + n) = 0;
	}
	if (all == 0) {
		table[n] = 0;
		*(table + total + n) = 0;
	}
	return 1;
}

#ifdef BC30				/* the last argument of newSymbolIndex() */
#define INDEX_ALL	, 0
#define COUNTS_ONLY	, 1
#else
#define INDEX_ALL
#define COUNTS_ONLY
#endif

/* a table for symbolTable->moduleSymbols, with memory for all modules; or 0 */
static void far * near newModuleIndexes(void)
{
	void far * far *table;
	unsigned n;

	table = newFarBlock(headerOfSymbols.modules * 2 * sizeof(void far *));
	if (table)
		for (n = 0; n < headerOfSymbols.modules; n++) {
			moduleRecord far *m;

			m = moduleAt(n + 1);
			if (m->language == LANGUAGE_CPP)
				headerOfSymbols.flags |= DF_CPP;
			if (!newSymbolIndex(m->symbols, m->symbolCount, table, n, headerOfSymbols.modules INDEX_ALL))
				return 0;
		}
	return table;
}

/* fill in the symbols of module N. They stay in the order of their numbers */
static void near pascal indexModule(int n)
{
#if defined(BC30) && !defined(TD286)
	unsigned far *numbers;
	unsigned count;
	segmentIndex far *index;
#else
	unsigned far *numbers;
	segmentIndex far *index;
	unsigned count;
#endif

	if ((*(symbolTable->moduleSymbols + n - 1))) {
		numbers = (*(symbolTable->moduleSymbols + n - 1))->symbols;
		count = numbers[-1];
		index = (segmentIndex far *)*(symbolTable->moduleSymbols + headerOfSymbols.modules + n - 1);
		indexSymbols(numbers, index, moduleAt(n)->symbols, 0, count);
	}
}

/* how many scopes are whole units of Turbo Pascal */
static int near countUnits(void)
{
	scope far *s;
#if defined(BC30) && !defined(TD286)
	unsigned n;
#else
	int n;
#endif
	int units;

	s = scopeAt(1);
	units = 0;
	for (n = 1; n <= headerOfSymbols.scopes; n++) {
		if (s->function != SCOPE_UNIT)
			break;
		units++;
		s = tablesInFile ? scopeAt(n + 1) : s + 1;
	}
	return units;
}

/* the same for symbolTable->unitSymbols */
static void far * near newUnitIndexes(void)
{
	void far * far *table;
	unsigned n;
	unsigned units;

	units = symbolTable->units;
	table = newFarBlock(units * 2 * sizeof(void far *));
	if (table)
		for (n = 0; n < units; n++) {
			scope far *s;

			s = scopeAt(n + 1);
			if (!newSymbolIndex(s->symbols, s->symbolCount, table, n, units COUNTS_ONLY))
				return 0;
		}
	return table;
}

#ifdef BC30
/* while tablesInFile: fill in INDEX, with the offsets of the COUNT symbols with an address from symbol NUMBER on */
static void near pascal indexSegments(segmentIndex far *index, int number, unsigned count)
{
#if defined(BC30) && !defined(TD286)
	unsigned n;
	unsigned start;
	symbol far *s;
	unsigned far *offsets;
	int segment;
	unsigned segments;
	unsigned inSegments;
#else
	unsigned n;
	int start;
	symbol far *s;
	unsigned far *offsets;
	int segment;
	int segments;
	int inSegments;
#endif

	start = number;
	s = symbolAt(baseOfIndex = number);
	segment = -1;
	segments = 0;
	inSegments = 0;
	if (tablesInFile)
		offsets = index->offsets;
	for (n = 0; n < count; number++) {
		int kind;

		kind = classOf(s);
		if (kind == SC_STATIC) {
			if (s->segment != segment) {
				if (segments++) {
					index->count = start + inSegments - index->first;
					index->last = 0;
					index++;
				} else
					start = number;
				segment = index->segment = s->segment;
				index->first = number;
				index->offsets = offsets;
			}
			*offsets = s->offset;
			offsets++;
			inSegments++;
		}
		if (isAddressKind(kind))
			n++;
		s = symbolAt(number + 1);
	}
	index->count = start + inSegments - index->first;
	index->last = 1;
	forgetSymbolPage();
}

/* fill in the index of segments of unit N */
static void near pascal indexUnit(int n)
{
	if ((*(symbolTable->unitSymbols + n - 1))) {
		unsigned far *symbols;
		unsigned count;
		segmentIndex far *index;

		symbols = &(*(symbolTable->unitSymbols + n - 1))->byName;
		count = *symbols;
		index = (segmentIndex far *)*(symbolTable->unitSymbols + symbolTable->units + n - 1);
		if (index) {
			scope far *s;

			s = scopeAt(n);
			indexSegments(index, s->symbols, count);
		}
	}
}
#else
/* fill in the symbols of unit N, and sort them by name */
static void near pascal sortUnit(int n)
{
	if ((*(symbolTable->unitSymbols + n - 1))) {
		unsigned far *numbers;
		unsigned count;
		segmentIndex far *index;
		scope far *s;
		int *names;

		numbers = (*(symbolTable->unitSymbols + n - 1))->symbols;
		count = numbers[-1];
		index = (segmentIndex far *)*(symbolTable->unitSymbols + symbolTable->units + n - 1);
		s = scopeAt(n);
		names = newZeroed(s->symbolCount * sizeof(int));
		if (names) {
			sortSymbols = names;
			indexSymbols(numbers, index, s->symbols, sortSymbols, count);
			sortArrayNow(numbers, count, compareGlobal);
			dispose(names);
		}
	}
}
#endif

#if !defined(TDW) && !defined(TD286)
/* copy the names from the tables to nameCopy, or, when OUT is 0, back into the tables: their letters may have been changed */
static void near pascal copyNames(int out)
{
	char huge *copy;
	unsigned long left;
	unsigned long position;
	char far *p;
	unsigned long part;
	unsigned most;

	copy = nameCopy;
	left = headerOfSymbols.nameBytes;
	position = symbolTable->names;
	p = tablesInFile ? diskRecord(position, 0, T_NAMES) : recordAt(0, T_NAMES);
	most = tablesInFile ? COPIED_AT_ONCE : PAGE_SIZE;
	while (left) {
		part = most < left ? most : left;
		if (out)
			farMemmove(copy, p, part);
		else
			farMemmove(p, copy, part);
		copy += part;
		if (tablesInFile)
			p = diskRecord(position += part, 0, T_NAMES);
		else
			p = followingPage(p + part);
		left -= part;
	}
}
#endif

/* bug (read, not run): what readTables() has got with farmalloc() by then is not given back */
#define NO_ROOM() { \
		result = SYMBOLS_NO_ROOM; \
		goto done; \
	}

#if defined(TDW) || defined(TD286)
/* read SIZE bytes of a table, which begin at START of the tables, into BLOCK. 0 when there is no memory, or no such bytes */
static int near pascal readPiece(int file, tableBlock *block, long start, unsigned size)
#ifdef BC30
{
	block->size = size;
	block->start = start;
	if (size) {
		if ((block->memory = newFarBlock(size)) == 0)
			return 0;
		lseek(file, allTablesStart + start, SEEK_SET);
		if (farRead(file, block->memory, size) == -1)
			return 0;
	}
	return 1;
}
#else
{
	if ((block->memory = newFarBlock(size)) == 0)
		return 0;
	block->size = size;
	block->start = start;
	lseek(file, allTablesStart + start, SEEK_SET);
	if (farRead(file, block->memory, size) == -1)
		return 0;
	return 1;
}
#endif

/* The next six read the long tables. The last record of a block of types is in the next one, too, for a type may have two records */
static int near pascal readTypes(int file)
{
	long left;
	long position;
	tableBlock *block;
	unsigned size;

	left = (unsigned long)headerOfSymbols.types * sizeof(plainRecord);
	position = symbolTable->types;
	block = tableBlocks[T_TYPES];
	while (left) {
		size = left > MOST_IN_BLOCK - 2 * sizeof(plainRecord) ? MOST_IN_BLOCK - 2 * sizeof(plainRecord) : left;
		if ((block->memory = newFarBlock(size + 2 * sizeof(plainRecord))) == 0)
			return 0;
		block->size = size;
		block->start = position;
		lseek(file, allTablesStart + position, SEEK_SET);
		if (farRead(file, block->memory, size) == -1)
			return 0;
		left -= size;
		position += size;
		if (left) {
			left += sizeof(plainRecord);
			block->size -= sizeof(plainRecord);
			position -= sizeof(plainRecord);
			block->next = newZeroed(sizeof(tableBlock));
			block = block->next;
		}
	}
	return 1;
}

/* the last bytes of a block are in the next one, too: a name can begin in them */
static int near pascal readNames(int file)
{
	long left;
	long position;
	tableBlock *block;
	unsigned size;

	left = headerOfSymbols.nameBytes;
	position = symbolTable->names;
	block = tableBlocks[T_NAMES];
	while (left) {
		size = left > MOST_IN_BLOCK ? MOST_IN_BLOCK : left;
		if (!readPiece(file, block, position, size))
			return 0;
		left -= size;
		position += size;
		if (left) {
			left += NAMES_SHARED;
			block->size -= NAMES_SHARED;
			position -= NAMES_SHARED;
			block->next = newZeroed(sizeof(tableBlock));
			block = block->next;
		}
	}
	return 1;
}

#ifdef BC30
/* a block ends with the scopes of a segment.
   bug (read, not run): a segment's first scope has a number that counts from 1, so a block gets one scope of the next segment,
   too. And when no segment goes on over the end of a block, this looks for one behind the table of segments */
static int near pascal readScopes(int file)
{
	long left;
	long position;
	tableBlock *block;
	segmentRecord far *s;
	unsigned done;				/* scopes */

	left = (unsigned long)(unsigned)headerOfSymbols.scopes * sizeof(scope);
	position = symbolTable->scopes;
	block = tableBlocks[T_SCOPES];
	s = segmentAt(1);
	done = 0;
	while (left) {
		unsigned size;

		if (left > MOST_IN_BLOCK) {
			unsigned n = 0;

			s = segmentAt(1);
			for (;;) {
				if (s->scopes < done + MOST_IN_BLOCK / sizeof(scope)
				    && s->scopes + s->scopeCount > done + MOST_IN_BLOCK / sizeof(scope)) {
					n = s->scopes - done;
					break;
				}
				s++;
			}
			if (n == 0)
				return 0;
			size = n * sizeof(scope);
			done += n;
		} else
			size = left;
		if (!readPiece(file, block, position, size))
			return 0;
		left -= size;
		position += size;
		if (left) {
			block->next = newZeroed(sizeof(tableBlock));
			block = block->next;
		}
	}
	return 1;
}
#else
/* a block ends with the scopes of a segment.
   bug (read, not run): a segment's first scope has a number that counts from 1, so a block gets one scope of the next segment,
   too. In readLocals() and readLines() there is a 1 taken off */
static int near pascal readScopes(int file)
{
	long left;
	long position;
	tableBlock *block;
	segmentRecord far *s;
	unsigned done;				/* scopes */

	left = (unsigned long)(unsigned)headerOfSymbols.scopes * sizeof(scope);
	position = symbolTable->scopes;
	block = tableBlocks[T_SCOPES];
	s = segmentAt(1);
	done = 0;
	while (left) {
		unsigned size;

		if (left > MOST_IN_BLOCK) {
			unsigned most = MOST_IN_BLOCK / sizeof(scope);
			unsigned n = 0;

			while (s->scopes + s->scopeCount < most + done || n == 0) {
				if (s->scopeCount > 0)
					n = s->scopes + s->scopeCount - done;
				s++;
			}
			size = n * sizeof(scope);
			done += n;
		} else
			size = left;
		if (!readPiece(file, block, position, size))
			return 0;
		left -= size;
		position += size;
		if (left) {
			block->next = newZeroed(sizeof(tableBlock));
			block = block->next;
		}
	}
	return 1;
}

#endif

/* the symbols behind the global ones, which are in the first block (in 3.0 the first blocks). Here a block ends with the symbols of a module */
static int near pascal readLocals(int file)
{
	long left;
	long position;
	moduleRecord far *m;
	unsigned done;				/* symbols */
	tableBlock *block;
	unsigned size;

	left = (unsigned long)(headerOfSymbols.symbols - headerOfSymbols.globals) * sizeof(symbol);
#ifdef BC30
	position = (unsigned long)(unsigned)headerOfSymbols.globals * sizeof(symbol);
#else
	position = (unsigned)(headerOfSymbols.globals * sizeof(symbol));
#endif
	block = tableBlocks[T_SYMBOLS];
	m = moduleAt(1);
	done = 0;
#ifdef BC30
	if (block->memory) {
		while (block->next)
			block = block->next;
		block = block->next = newZeroed(sizeof(tableBlock));
	}
#else
	block->next = newZeroed(sizeof(tableBlock));
	block = block->next;
#endif
	while (left) {
		if (left > MOST_IN_BLOCK) {
			unsigned most = MOST_IN_BLOCK / sizeof(symbol);
			unsigned n = 0;

			while (m->symbolCount == 0 || m->symbols - 1 + m->symbolCount < most + headerOfSymbols.globals + done) {
				if (m->symbolCount)
					n = m->symbols - 1 - headerOfSymbols.globals + m->symbolCount - done;
				m++;
			}
			size = n * sizeof(symbol);
			done += n;
		} else
			size = left;
		if (!readPiece(file, block, position, size))
			return 0;
		left -= size;
		position += size;
		if (left) {
			block->next = newZeroed(sizeof(tableBlock));
			block = block->next;
		}
	}
	return 1;
}

/* a block ends with the lines of a file in a segment */
static int near pascal readLines(int file)
{
	long left;
	long position;
	unsigned done;				/* lines */
	tableBlock *block;
	correlation far *c;

	left = (unsigned long)headerOfSymbols.lines * sizeof(lineRecord);
	position = symbolTable->lines;
	done = 0;
	block = tableBlocks[T_LINES];
	c = correlationRecord(1);
	while (left) {
		unsigned size;

		if (left > MOST_IN_BLOCK) {
			unsigned most = MOST_IN_BLOCK / sizeof(lineRecord);
			unsigned n = 0;

			while (c->lines + c->lineCount < most + done) {
				n = c->lines + c->lineCount - done - 1;
				c++;
			}
			if (n == 0)
				return 0;
			size = n * sizeof(lineRecord);
			done += n;
		} else
			size = left;
		if (!readPiece(file, block, position, size))
			return 0;
		left -= size;
		position += size;
		if (left) {
			block->next = newZeroed(sizeof(tableBlock));
			block = block->next;
		}
	}
	return 1;
}

/* a block ends with a whole member */
static int near pascal readMembers(int file)
{
	long left;
	long position;
	tableBlock *block;
	unsigned size;

	left = (unsigned long)headerOfSymbols.members * sizeof(member);
	position = symbolTable->members;
	block = tableBlocks[T_MEMBERS];
	while (left) {
		size = left > MOST_IN_BLOCK ? MOST_IN_BLOCK / sizeof(member) * sizeof(member) : left;
		if (!readPiece(file, block, position, size))
			return 0;
		left -= size;
		position += size;
		if (left) {
			block->next = newZeroed(sizeof(tableBlock));
			block = block->next;
		}
	}
	return 1;
}

#ifdef BC30
/* where the variables of optimized code are */
static int near pascal readRanges(int file)
{
	long left;
	long position;
	tableBlock *block;
	unsigned size;

	left = debugExtra.optimizedSymbols * sizeof(variableRange);
	position = symbolTable->variableRanges;
	block = tableBlocks[T_VARIABLE_RANGES];
	while (left) {
		size = left > MOST_IN_BLOCK ? MOST_IN_BLOCK / sizeof(variableRange) * sizeof(variableRange) : left;
		if (!readPiece(file, block, position, size))
			return 0;
		left -= size;
		position += size;
		if (left) {
			block->next = newZeroed(sizeof(tableBlock));
			block = block->next;
		}
	}
	return 1;
}

/* where the symbols are defined. Nothing in Turbo Debugger uses it (inferred) */
static int near pascal readBrowser(int file)
{
	long left;
	long position;
	tableBlock *block;
	unsigned size;

	left = debugExtra.browserEntries * sizeof(browserEntry);
	position = symbolTable->browserEntries;
	block = tableBlocks[T_BROWSER];
	while (left) {
		size = left > MOST_IN_BLOCK ? MOST_IN_BLOCK / sizeof(browserEntry) * sizeof(browserEntry) : left;
		if (!readPiece(file, block, position, size))
			return 0;
		left -= size;
		position += size;
		if (left) {
			block->next = newZeroed(sizeof(tableBlock));
			block = block->next;
		}
	}
	return 1;
}

#endif

/* memory for the three tables that are not in the file. 0 when there is none */
static int near newNameOffsets(void)
{
	unsigned left;
	tableBlock *block;
	long position;

	left = headerOfSymbols.names * sizeof(long);
	block = tableBlocks[T_NAME_OFFSETS];
	position = symbolTable->nameOffsets;
	while (left) {
		unsigned size;

		size = left > MOST_IN_BLOCK ? MOST_IN_BLOCK : left;
		if ((block->memory = newFarBlock(size)) == 0)
			return 0;
		block->size = size;
		block->start = position;
		left -= size;
		position += size;
	}
	return 1;
}

static int near newGlobalsByName(void)
{
	tableBlock *block;
	unsigned size;

	size = symbolTable->globalCount * sizeof(int);
	block = tableBlocks[T_GLOBALS_BY_NAME];
	if ((block->memory = newFarBlock(size)) == 0)
		return 0;
	block->size = size;
	block->start = symbolTable->globalsByName;
	return 1;
}

static int near newSortedNames(void)
{
	tableBlock *block;
	unsigned size;

	size = headerOfSymbols.names * sizeof(int);
	block = tableBlocks[T_SORTED_NAMES];
	if ((block->memory = newFarBlock(size)) == 0)
		return 0;
	block->size = size;
	block->start = symbolTable->sortedNames;
	return 1;
}

#ifdef BC30
/* memory for the search by a hash of the names */
static int near newHashTables(void)
{
	tableBlock *block;
	unsigned size;

	size = chooseBuckets(headerOfSymbols.names) * sizeof(nameBucket);
	block = tableBlocks[T_NAME_BUCKETS];
	if ((block->memory = newFarBlock(size)) == 0)
		return 0;
	block->size = size;
	block->start = symbolTable->nameBuckets;
	size = headerOfSymbols.names * sizeof(int);
	block = tableBlocks[T_NAME_CHAINS];
	if ((block->memory = newFarBlock(size)) == 0)
		return 0;
	block->size = size;
	block->start = symbolTable->nameChains;
	return 1;
}

/* the offsets for the coverage of the lines */
static int near pascal readCoverageOffsets(int file)
{
	long left;
	long position;
	tableBlock *block;
	unsigned size;

	left = (unsigned long)debugExtra.coverageOffsets * sizeof(int);
	position = symbolTable->coverageOffsets;
	block = tableBlocks[T_COVERAGE_OFFSETS];
	while (left) {
		size = left > MOST_IN_BLOCK ? MOST_IN_BLOCK : left;
		if (!readPiece(file, block, position, size))
			return 0;
		left -= size;
		position += size;
		if (left) {
			block->next = newZeroed(sizeof(tableBlock));
			block = block->next;
		}
	}
	return 1;
}

/* the global symbols */
static int near pascal readGlobals(int file)
{
	long left;
	long position;
	tableBlock *block;
	unsigned size;

	left = (unsigned long)(unsigned)headerOfSymbols.globals * sizeof(symbol);
	position = 0;
	block = tableBlocks[T_SYMBOLS];
	while (left) {
		size = left > MOST_IN_BLOCK ? MOST_IN_BLOCK / sizeof(symbol) * sizeof(symbol) : left;
		if (!readPiece(file, block, position, size))
			return 0;
		left -= size;
		position += size;
		if (left) {
			block->next = newZeroed(sizeof(tableBlock));
			block = block->next;
		}
	}
	return 1;
}

#endif

/* read all tables of the file, and get memory for two of the others (four in 3.0). 0 when one of them failed */
static int near pascal readAllTables(int file)
{
	int i;
	int done;

	allTablesStart = lseek(file, 0L, SEEK_CUR);
	for (i = 0; i < TABLES; i++)
		tableBlocks[i] = newZeroed(sizeof(tableBlock));
#ifdef BC30
	if ((done = readGlobals(file)) != 0
#else
	if ((done = readPiece(file, tableBlocks[T_SYMBOLS], 0L, headerOfSymbols.globals * sizeof(symbol))) != 0
#endif
		&& (done = readPiece(file, tableBlocks[T_MODULES], symbolTable->modules, headerOfSymbols.modules * sizeof(moduleRecord))) != 0
		&& (done = readPiece(file, tableBlocks[T_FILES], symbolTable->files, headerOfSymbols.files * sizeof(sourceFile))) != 0
		&& (done = readPiece(file, tableBlocks[T_SEGMENTS], symbolTable->segments, headerOfSymbols.segments * sizeof(segmentRecord))) != 0
		&& (done = readPiece(file, tableBlocks[T_CORRELATIONS], symbolTable->correlations, headerOfSymbols.correlations * sizeof(correlation))) != 0
		&& (done = readPiece(file, tableBlocks[T_DATA], symbolTable->data, headerOfSymbols.dataCount)) != 0
#ifdef BC30
		&& (done = readPiece(file, tableBlocks[T_COVERAGE], symbolTable->coverage, headerOfSymbols.segments * sizeof(int))) != 0
		&& (done = readCoverageOffsets(file)) != 0
		&& (headerOfSymbols.version <= VERSION_3_00
		    || (done = readPiece(file, tableBlocks[T_COMPILER_OPTIONS], symbolTable->compilerOptions, headerOfSymbols.modules * sizeof(long))) != 0)
#endif
		&& (done = readTypes(file)) != 0
		&& (done = readNames(file)) != 0
		&& (done = readScopes(file)) != 0
		&& (done = readLocals(file)) != 0
		&& (done = readLines(file)) != 0
		&& (done = readMembers(file)) != 0
#ifdef BC30
		&& (done = readRanges(file)) != 0
		&& (done = readBrowser(file)) != 0
#endif
		&& (done = newNameOffsets()) != 0
		&& (done = newSortedNames()) != 0
#ifdef BC30
		&& (done = newHashTables()) != 0
#endif
		&& debugExtra.classes
		&& (done = readPiece(file, tableBlocks[T_CLASSES], symbolTable->classes, debugExtra.classes * sizeof(classRecord))) != 0
		&& (done = readPiece(file, tableBlocks[T_PARENTS], symbolTable->parents, debugExtra.parents * sizeof(int))) != 0
		&& (done = readPiece(file, tableBlocks[T_OVERLOADS], symbolTable->overloads, debugExtra.overloads * sizeof(overload))) != 0
		&& (done = readPiece(file, tableBlocks[T_SCOPE_CLASSES], symbolTable->scopeClasses, debugExtra.scopeClasses * sizeof(scopeClasses))) != 0
		&& (done = readPiece(file, tableBlocks[T_MODULE_CLASSES], symbolTable->moduleClasses, debugExtra.moduleClasses * sizeof(moduleClasses))) != 0)
		;
	return done;
}
#endif

/* headerOfSymbols and debugExtra have been read, and FILE stands behind them: find out where each table is, read them, and
   sort. The result is SYMBOLS_ */
static int near pascal readTables(int file)
{
#if defined(TDW) || defined(TD286)
	int result = SYMBOLS_LOADED;
#else
	char huge *start;
	long end;
	long size;
	char far *buffer;
	long part;
	int result = SYMBOLS_LOADED;
#endif

	nameCase = ignoreCase ? CASE_SMALL : headerOfSymbols.flags & DF_CASE ? CASE_EXACT : CASE_SMALL;
	symbolTable->modules = (unsigned long)headerOfSymbols.symbols * sizeof(symbol);
	symbolTable->files = symbolTable->modules + headerOfSymbols.modules * sizeof(moduleRecord);
	symbolTable->lines = symbolTable->files + headerOfSymbols.files * sizeof(sourceFile);
	symbolTable->scopes = symbolTable->lines + (unsigned long)headerOfSymbols.lines * sizeof(lineRecord);
	symbolTable->segments = symbolTable->scopes + (unsigned long)(unsigned)headerOfSymbols.scopes * sizeof(scope);
	symbolTable->correlations = symbolTable->segments + headerOfSymbols.segments * sizeof(segmentRecord);
	symbolTable->types = symbolTable->correlations + headerOfSymbols.correlations * sizeof(correlation);
	symbolTable->members = symbolTable->types + (unsigned long)headerOfSymbols.types * sizeof(plainRecord);
	symbolTable->classes = symbolTable->members + (unsigned long)headerOfSymbols.members * sizeof(member);
	symbolTable->parents = symbolTable->classes + (unsigned long)debugExtra.classes * sizeof(classRecord);
	symbolTable->overloads = symbolTable->parents + (unsigned long)debugExtra.parents * sizeof(int);
	symbolTable->scopeClasses = symbolTable->overloads + (unsigned long)debugExtra.overloads * sizeof(overload);
	symbolTable->moduleClasses = symbolTable->scopeClasses + (unsigned long)debugExtra.scopeClasses * sizeof(scopeClasses);
	symbolTable->data = symbolTable->moduleClasses + debugExtra.moduleClasses * sizeof(moduleClasses);
#ifdef BC30
	if (headerOfSymbols.version < VERSION_3_00 || !headerOfSymbols.extensionSize)
		symbolTable->coverage = symbolTable->coverageOffsets = symbolTable->variableRanges = symbolTable->browserEntries
			= symbolTable->compilerOptions = symbolTable->names = symbolTable->data + headerOfSymbols.dataCount;
	else {
		symbolTable->coverage = symbolTable->data + headerOfSymbols.dataCount;
		symbolTable->coverageOffsets = symbolTable->coverage + (debugExtra.coverageOffsets ? headerOfSymbols.segments : 0) * sizeof(int);
		symbolTable->browserEntries = symbolTable->coverageOffsets + debugExtra.coverageOffsets * sizeof(int);
		symbolTable->variableRanges = symbolTable->browserEntries + debugExtra.browserEntries * sizeof(browserEntry);
		symbolTable->compilerOptions = symbolTable->variableRanges + debugExtra.optimizedSymbols * sizeof(variableRange);
		symbolTable->names = debugExtra.names ? debugExtra.names : symbolTable->compilerOptions;
	}
	if (!debugExtra.names && headerOfSymbols.version > VERSION_3_00)
		symbolTable->names += headerOfSymbols.modules * sizeof(long);
#else
	if (headerOfSymbols.version < VERSION_3_00)
		symbolTable->names = symbolTable->data + headerOfSymbols.dataCount;
	else {
		symbolTable->coverage = symbolTable->data + headerOfSymbols.dataCount;
		symbolTable->coverageOffsets = symbolTable->coverage + (debugExtra.coverageOffsets ? headerOfSymbols.segments : 0) * sizeof(int);
		symbolTable->names = debugExtra.names ? debugExtra.names
			: symbolTable->coverageOffsets + debugExtra.coverageOffsets * sizeof(int);
	}
#endif
	/* up to here they are in the file; the debugger makes the others */
#if !defined(TDW) && !defined(TD286)
	size = symbolTable->nameOffsets = symbolTable->names + headerOfSymbols.nameBytes;
#endif
	symbolTable->globalsByName = symbolTable->nameOffsets + headerOfSymbols.names * sizeof(long);
	if (headerOfSymbols.names > MOST_NAMES)
		return SYMBOLS_BAD;
	symbolTable->sortedNames = symbolTable->globalsByName + headerOfSymbols.globals * sizeof(int);
#ifdef BC30
	symbolTable->nameBuckets = symbolTable->sortedNames + headerOfSymbols.names * sizeof(int);
	symbolTable->nameChains = symbolTable->nameBuckets + chooseBuckets(headerOfSymbols.names) * sizeof(nameBucket);
#endif
#if defined(TDW) || defined(TD286)
	if (!readAllTables(file))
		result = SYMBOLS_NO_ROOM;
#else
#ifdef BC30
	end = symbolTable->nameChains + headerOfSymbols.names * sizeof(int);
#else
	end = symbolTable->sortedNames + headerOfSymbols.names * sizeof(int);
#endif

	if (!(unsigned char)useEms) {
withoutEms:
		if ((tablesInFile = openTables(file, size, end)) == 0) {
			if ((start = newFarBlock(end)) != 0) {
				if (farRead(file, start, size) == -1)
					result = SYMBOLS_BAD;
				else
					symbolTable->start = start;
			} else
				result = SYMBOLS_NO_ROOM;
		}
	} else {
		int page;

		if (emsForSymbols(end / PAGE_SIZE + (end % PAGE_SIZE ? 1 : 0))) {
			page = 0;
			buffer = farmalloc((long)PAGE_SIZE);
			if (buffer == 0)
				result = SYMBOLS_NO_ROOM;
			else {
				start = MK_FP(emsSegment, 0);
				while (size) {
					part = size > PAGE_SIZE ? PAGE_SIZE : size;
					mapPage(symbolsEms, page++, 0, symbolPageCount);
					if (farRead(file, buffer, part) == -1) {
						result = SYMBOLS_BAD;
						break;
					}
					farMemmove(start, buffer, part);
					size -= part;
				}
				freeFarBlock(buffer);
			}
			if (!result) {
				symbolTable->start = start;
				startPages();
			}
		} else
			goto withoutEms;
	}
#endif

	if (!result) {
		int n;

		globalSymbols = 0;
#if !defined(TDW) && !defined(TD286)
		namePlace = 0;
#endif
		theGlobalNumbers = 0;
		symbolTable->units = countUnits();
		symbolTable->globalCount = countGlobals();
		if (headerOfSymbols.modules && (symbolTable->modulesByName = newFarBlock(headerOfSymbols.modules * sizeof(int))) == 0)
#ifdef PROFILER
			result = SYMBOLS_NO_ROOM;	/* bug (read, not run): it goes on, and sortModules() writes through the
							   pointer */
		if (headerOfSymbols.modules && (symbolTable->moduleTicks = newFarBlock(headerOfSymbols.modules * sizeof(long))) == 0)
#ifdef BC30
			result = SYMBOLS_NO_ROOM;
		if (debugExtra.coverageOffsets
				&& (symbolTable->segmentsByCoverage = newFarBlock(headerOfSymbols.segments * sizeof(unsigned))) == 0)
			result = SYMBOLS_NO_ROOM;
		if (!clearNameHash())
#endif
			NO_ROOM()
		if (headerOfSymbols.globals && (globalModules = farmalloc(headerOfSymbols.globals * sizeof(int))) == 0)
			NO_ROOM()
#else
#ifdef BC30
			result = SYMBOLS_NO_ROOM;	/* bug (read, not run): it goes on, and sortModules() writes through the
							   pointer */
		if (!clearNameHash())
#endif
			NO_ROOM()
		if (!allocateClassTree())
			NO_ROOM()
#endif
		if (headerOfSymbols.modules && (symbolTable->moduleSymbols = newModuleIndexes()) == 0)
			NO_ROOM()
		if (symbolTable->units && (symbolTable->unitSymbols = newUnitIndexes()) == 0)
			NO_ROOM()
#if defined(TDW) || defined(TD286)
		if (headerOfSymbols.globals && (globalSymbols = farmalloc(headerOfSymbols.globals * sizeof(int))) == 0)
			NO_ROOM()
		newGlobalsByName();	/* bug (read, not run): without memory for it recordAt() gives 0, and the numbers are written through
					   that pointer: a protection fault, as both programs run in protected mode */
		theGlobalNumbers = recordAt(1, T_GLOBALS_BY_NAME);
#else
		if (symbolTable->globalCount && (theGlobalNumbers = farmalloc(symbolTable->globalCount * sizeof(int))) == 0)
			NO_ROOM()
		if (headerOfSymbols.names && (namePlace = farmalloc(headerOfSymbols.names * sizeof(void far *))) == 0 || headerOfSymbols.names > 0x4000)
			NO_ROOM()
		if (headerOfSymbols.globals && (globalSymbols = farmalloc(headerOfSymbols.globals * sizeof(int))) == 0)
			NO_ROOM()
		if ((useEms || tablesInFile) && (nameCopy = farmalloc(headerOfSymbols.nameBytes)) != 0)
			copyNames(1);
		if (tablesInFile && nameCopy == 0)
			NO_ROOM()
#endif
		prepareNames();
		sortGlobals();
#ifdef BC30
		keepGlobals();
#endif
		sortModules();
		for (n = 1; n <= headerOfSymbols.modules; n++)
			indexModule(n);
#ifdef BC30
		if (tablesInFile)
			for (n = 1; n <= symbolTable->units; n++)
				indexUnit(n);
#ifdef PROFILER
		countSegmentBlocks();
#endif
#else
		for (n = 1; n <= symbolTable->units; n++)
			sortUnit(n);
#endif
#if !defined(TDW) && !defined(TD286)
#ifndef BC30				/* keepGlobals() has done it */
		farMemmove(recordAt(1, T_GLOBALS_BY_NAME), theGlobalNumbers, symbolTable->globalCount * sizeof(int));
#endif
		if (nameCopy) {
			nameCopy = (char huge *)nameCopy + symbolTable->names;
			if (!tablesInFile)
				copyNames(0);
			freeFarBlock(nameCopy);
		}
#endif
		if (globalSymbols)
			freeFarBlock(globalSymbols);
#if !defined(TDW) && !defined(TD286)
		if (namePlace)
			freeFarBlock(namePlace);
		if (theGlobalNumbers)
			freeFarBlock(theGlobalNumbers);
		namePlace = 0;
		nameCopy = 0;
#endif
	}
done:
#ifdef BC30
	if (!result) {
		addAllSymbols();
		hasSymbolTable++;
#ifdef PROFILER
		resetAllTicksOfModules();
#endif
	}
#else
	if (!result)
		hasSymbolTable++;
#endif
#if defined(PROFILER) && !defined(BC30)
	/* bug (read, not run): also when there was no memory for the tables. moduleTicks is 0:0 then, and the zeros go over the
	   interrupt vectors, 4 bytes for each module. 3.0 does it only when all is well */
	resetAllTicksOfModules();
#endif
	return result;
}

#ifndef TDW
/* headerOfSymbols has the first bytes of something that was put behind the program at POSITION: go through all such things until
   one is "FBDB" with a symbol table in it, or a symbol table without such a header. The result is 0 when headerOfSymbols has
   the header of the table now, or else SYMBOLS_ */
static int near pascal findAppended(int file, long position)
{
	int got;
	appendedHeader header;
	int result = 0;

	header = *(appendedHeader *)&headerOfSymbols;
	lseek(file, -(long)sizeof(debugHeader), SEEK_CUR);
	while (!result) {
		if (strncmp(header.id, "FB", 2) == 0) {
			if (strncmp(header.id + 2, "DB", 2) == 0) {
readHeader:
				if (read(file, &headerOfSymbols, sizeof(debugHeader)) != sizeof(debugHeader))
					result = SYMBOLS_BAD;
				else if (headerOfSymbols.magic != DEBUG_MAGIC)
					result = SYMBOLS_BAD;
				else
					break;
			}
			position += header.size + sizeof(header);
			if (lseek(file, position, SEEK_SET) == -1L)
				result = SYMBOLS_BAD;
			else {
				got = read(file, &header, sizeof(header));
				if (got == 0)
					result = SYMBOLS_NONE;
				else if (got != sizeof(header))
					result = SYMBOLS_BAD;
			}
		} else {
			lseek(file, -(long)sizeof(header), SEEK_CUR);
			goto readHeader;
		}
	}
	return result;
}
#endif

/* the same, but only the way to the table: when the result is 0, FILE stands behind the table's first 16 bytes, as many as an
   appendedHeader has */
static int near pascal findTable(int file)
{
	appendedHeader header;
	long position;
	int magic;
	int got;
	int result = 0;

	header = *(appendedHeader *)&headerOfSymbols;
	position = lseek(file, -(long)sizeof(debugHeader), SEEK_CUR);
	magic = DEBUG_MAGIC;
	while (!result) {
		if (strncmp(header.id, (char *)&magic, 2) == 0)
			break;
		if (strncmp(header.id, "FB", 2) == 0) {
			position += header.size + sizeof(header);
			if (lseek(file, position, SEEK_SET) == -1L)
				result = SYMBOLS_BAD;
			else {
				got = read(file, &header, sizeof(header));
				if (got == 0)
					result = SYMBOLS_NONE;
				else if (got != sizeof(header))
					result = SYMBOLS_BAD;
			}
		} else
			result = SYMBOLS_BAD;
	}
	return result;
}

long far findSymbolsPosition(int file)
{
	long length;
	struct {
		char id[4];
		long size;
	} tail;

	length = bytesOfOpenFile(file);
	lseek(file, length - sizeof(tail), SEEK_SET);
	read(file, &tail, sizeof(tail));
	if (tail.id[0] == 'N' && tail.id[1] == 'B') {
		lseek(file, length - tail.size, SEEK_SET);
		read(file, &tail, sizeof(tail.id));
		if (tail.id[0] == 'N' && tail.id[1] == 'B')
			return length - tail.size;
	}
#ifndef TDW
	{
#if defined(BC30) && defined(TD286)
		debugHeader saved;
#endif
		long position;
#ifdef BC30
		long end;			/* of the program, as its header says */
#endif
		exeHeader exe;
#if defined(BC30) && !defined(TD286)
		debugHeader saved;
#endif

		lseek(file, 0L, SEEK_SET);
		if (read(file, &exe, sizeof(exe)) == sizeof(exe) && exe.magic == EXE_MAGIC) {
#if defined(BC30) && defined(TD286)
			end = position = exe.lastPage + ((unsigned long)(exe.pages - (exe.lastPage ? 1 : 0)) << 9);
#else
			position = exe.lastPage + ((unsigned long)(exe.pages - (exe.lastPage ? 1 : 0)) << 9);
#if defined(BC30) && !defined(TD286)
			end = position;
#endif
#endif
			position += 15;
			position &= ~15L;
#ifdef BC30
			if (lseek(file, position, SEEK_SET) != -1L) {
				saved = headerOfSymbols;
				if (read(file, &headerOfSymbols, sizeof(debugHeader)) == sizeof(debugHeader))
					if (headerOfSymbols.magic == DEBUG_MAGIC)
						length = position;
					else if (!findAppended(file, position))
						length = lseek(file, 0L, SEEK_CUR) - sizeof(debugHeader);
					else {
						lseek(file, end, SEEK_SET);
						read(file, &headerOfSymbols, sizeof(debugHeader));
						if (headerOfSymbols.magic == DEBUG_MAGIC)
							length = end;
					}
				headerOfSymbols = saved;
			}
#else
			if (lseek(file, position, SEEK_SET) != -1L
				&& read(file, &headerOfSymbols, sizeof(debugHeader)) == sizeof(debugHeader)) {
				if (headerOfSymbols.magic == DEBUG_MAGIC)
					length = position;
				else if (!findAppended(file, position))
					length = lseek(file, 0L, SEEK_CUR) - sizeof(debugHeader);
			}
#endif
		}
	}
#endif
	return length;
}

#if defined(TDW) || defined(TD286)
/* forget the blocks of all tables; their memory is given back with the far blocks */
void far disposeTables(void)
{
	tableBlock *next;
	int i;
	tableBlock *block;

	for (i = 0; i < TABLES; i++)
		for (block = tableBlocks[i]; block; block = next) {
			next = block->next;
			dispose(block);
		}
	setmem(tableBlocks, sizeof(tableBlocks), 0);
}
#endif

#ifdef BC30
#ifdef TD286
static
#endif
void far stopSorting(void)
{
	if (sorting) {
		endTask(sortingTaskId);
		sorting = 0;
	}
}
#endif

/* give back all that belongs to the symbol table, and leave an empty one */
void far forgetSymbols(void)
{
	if (tablesInFile) {
		close(symbolFile);
		symbolFile = -1;
	}
#ifdef BC30
	stopSorting();
#else
	if (sorting) {
		endTask(sortingTaskId);
		sorting = 0;
	}
#endif
	disposeFarBlocks();
#if defined(BC30) && !defined(TD286)
	forgetTables();
#endif
#if defined(TDW) || defined(TD286)
	disposeTables();
#endif
	setmem(symbolTable, sizeof(symbolTables), 0);
	setmem(&headerOfSymbols, sizeof(debugHeader), 0);
	setmem(&debugExtra, EXTENSION_SIZE, 0);
	hasSymbolTable = 0;
}

int far pascal readTableQuietly(char *program)
{
#if defined(BC30) && !defined(TD286)
	int result;
#else
	register int result;	/* match: register */
#endif

	quiet++;
	result = loadTheTable(program);
	quiet = 0;
#ifdef TD286
	return result;		/* the other programs forget it */
#endif
}

#if !defined(BC30) || !defined(TDW) && !defined(TD286)	/* TDW.EXE and TD286.EXE of 3.0 have no option -sm */
void far reserveSymbolMemory(void)
{
#ifdef BC30
	unsigned most;
	unsigned long size;

	most = smaller(((unsigned)largestDosBlock() >> 5) - 64, symbolMemory);
	if (symbolMemory && reservedBlocks == 0) {
		size = (unsigned long)most << 10;
#else
	unsigned long size;

	if (symbolMemory && reservedBlocks == 0) {
		size = (long)(int)symbolMemory << 10;
#endif
		if (useEms && size < PAGE_SIZE)
			size = PAGE_SIZE;
		reservedBlocks = farmalloc(size);
	}
}

void far returnMemory(void)
{
	if (reservedBlocks) {
		freeFarBlock(reservedBlocks);
		reservedBlocks = 0;
	}
	freeSymbolsEms();
}
#endif

#ifdef BC30
/* start the task that sorts: WHAT is SORTING_, where it begins */
void far startSorting(char what)
{
	stopSorting();
#if defined(BC30) && !defined(TD286)
	sorting = what;
	if (sorting) {
		/* bug (read, not run): newTask() gives -1 or -2 when it cannot, and never 0 */
		sortingTaskId = newTask(orderNameNumbers, SORT_STACK);
		if (sortingTaskId == 0)
			fatal("Can't start symbol table sorting task");
	}
#else
	if ((sorting = what) != 0)
		/* bug (read, not run): newTask() gives -1 or -2 when it cannot, and never 0 */
		if ((sortingTaskId = newTask(orderNameNumbers, SORT_STACK)) == 0)
			fatal("Can't start symbol table sorting task");
#endif
}
#endif

/* read the symbol table of PROGRAM, from the program itself or from its .TDS file. When LOAD is 0, only find out whether
   there is one. The result is SYMBOLS_.
   bug (read, not run): when LOAD is 0 headerOfSymbols is put back, but debugExtra and exeFile keep what the other program
   has */
static int near pascal readSymbols(char *program, int load)
{
	int tryAgain;
	debugHeader saved;
	int file;
	int result;

	result = SYMBOLS_NONE;
	tryAgain = 1;
	saved = headerOfSymbols;
	if (load) {
		if (!startingUp)
			setState(STATE_WAIT);
#ifdef KNOWS_WINDOWS
		if (isWindows()) {
			char name[128];
			int i;

			strcpy(name, nameIn(program));
			symbolsModuleHandle = handleOfPath(program);
			cutExt(name);
			toCapitals(name);
			assignString(&debuggedModule, name);
			if (selectors == 0)
#ifdef BC30
				selectors = farmalloc((long)(MOST_SEGMENTS * sizeof(unsigned)));
#else
				selectors = newZeroed(MOST_SEGMENTS * sizeof(unsigned));
#endif
			for (i = 0; i < MOST_SEGMENTS; i++)
				selectors[i] = i;
		}
#endif
#if defined(BC30) && !defined(TD286)
		if (isWindows()) {		/* each module keeps its own table (DLLS.C) */
			if (useTable(program))
				return SYMBOLS_LOADED;
		} else
			forgetSymbols();
#else
		forgetSymbols();
#endif
	}
	if ((file = open(program, O_RDONLY | O_BINARY)) == -1)
		return result = SYMBOLS_NO_FILE;
	else {
		long position;

		position = findSymbolsPosition(file);
		exeFile = 1;
		if (bytesOfOpenFile(file) != position && lseek(file, position, SEEK_SET) != -1L) {
again:
			if (read(file, &headerOfSymbols, sizeof(debugHeader)) != sizeof(debugHeader))
				result = SYMBOLS_NONE;
			else if (headerOfSymbols.magic == CODEVIEW_MAGIC) {
				lseek(file, position + sizeof(appendedHeader), SEEK_SET);
				goto again;
			} else if (headerOfSymbols.magic == DEBUG_MAGIC) {
				if (headerOfSymbols.version > BY_VERSION(VERSION_3_00, VERSION_3_10))
					result = SYMBOLS_NEWER;
				else {
					if (headerOfSymbols.extensionSize) {
						int size;

						size = smaller(headerOfSymbols.extensionSize, EXTENSION_SIZE);
						read(file, &debugExtra, size);
						lseek(file, (unsigned long)(headerOfSymbols.extensionSize - size), SEEK_CUR);
#ifdef BC30
					} else	/* bug (read, not run): these are the arguments of setmem(); so it clears no bytes */
						memset(&debugExtra, EXTENSION_SIZE, 0);
#else
					}
#endif
					if (load)
						result = readTables(file);
					else
						result = SYMBOLS_LOADED;
				}
			} else if (!findTable(file)) {
				position = lseek(file, 0L, SEEK_CUR) - sizeof(appendedHeader);
				lseek(file, position, SEEK_SET);
				goto again;
			} else
				result = SYMBOLS_BAD;
		} else
			exeFile = 0;
		if (result && result != SYMBOLS_NO_ROOM && tryAgain) {
			char name[128];

			tryAgain = 0;
			close(file);
			strcpy(name, program);
			changeExt(name, "tds");
			if (fileTime(name) >= fileTime(program) && (file = open(name, O_RDONLY | O_BINARY)) >= 0) {
				exeFile = stricmp("COM", strrchr(program, '.') + 1);
				goto again;
			}
		}
	}
	if (load) {
		if (tablesInFile)
			symbolFile = file;
		else
			close(file);
#if defined(BC30) && !defined(TD286)
		if (!result) {
#ifndef PROFILER
			if (isWindows())
				keepTable(program);
#else
			if (isWindows()) {
				areasForTable(program);
				keepTable(program);
			}
#endif
		} else {
#else
		if (result) {
#endif
			setmem(&headerOfSymbols, sizeof(debugHeader), 0);
#ifdef KNOWS_WINDOWS
			dispose(debuggedModule);
			debuggedModule = 0;
#ifdef BC30
			/* bug (read, not run): without Windows selectors is 0:0, and this clears the first word of the interrupt vectors */
			farMemset(selectors, 0, sizeof(unsigned));
#else
			/* bug (read, not run): without Windows selectors is 0, and this clears the first word of DGROUP */
			setmem(selectors, sizeof(unsigned), 0);
#endif
#endif
		}
#if !defined(BC30) || !defined(TDW) && !defined(TD286)
		reserveSymbolMemory();
#endif
	} else {
		close(file);
		headerOfSymbols = saved;
	}
	return result;
}

int far pascal loadTheTable(char *program)
{
	return readSymbols(program, 1);
}

int far pascal hasSymbolFile(char *program)
{
	return readSymbols(program, 0) == SYMBOLS_LOADED;
}

#if (defined(BC30) || !defined(PROFILER)) && !defined(TD286)
/* TO gets AT as the symbol table has it: for a Windows program with the number of the segment in place of its selector.
   bug (read, not run): for a selector that is not one of the program's, an address in a DLL or in Windows itself, the
   segment of TO stays what it was; the callers pass a local variable that nothing has set, and search for that */
void far selectorToNumber(address *at, address *to)
{
#ifdef BC30
	unsigned far *p;
#else
	unsigned *p;
#endif

	if (!windowsProgram)
		*to = *at;
	else {
#ifdef BC30
		for (p = selectors; p && selectors + MOST_SEGMENTS > p; p++)
#else
		for (p = selectors; selectors + MOST_SEGMENTS > p; p++)
#endif
			if (*p == at->segment) {
				to->segment = p - selectors;
				break;
			}
		to->offset = at->offset;
	}
}

#endif

#if !defined(TDW) || !defined(PROFILER)
#define FOLLOWS_OVERLAY_JUMPS		/* Turbo Profiler for Windows leaves the entries of VROOMM's stubs as they are */

/* the number of the first type for far functions, or 0 */
static int near findFarFunction(void)
{
	plainRecord far *t;
	unsigned n;
	unsigned most;

	t = recordAt(1, T_TYPES);
	most = smaller(headerOfSymbols.types, (unsigned)(FAR_BLOCK_END - 0x100 - FP_OFF(t)) >> 4);
	for (n = 0; n < most; n++, t++) {
		char kind;
		char id;

		if ((id = t->id) == TID_FUNCTION || id == TID_PROTOTYPE) {
			if ((kind = t->info & 0x7F) == FAR_C		/* the top bit: it takes any number of arguments */
				|| kind == FAR_PASCAL)
				return n + 1;
		} else if (id >= TID_SCHAR && id <= TID_ULONG || id == TID_PCHAR || id == TID_BIG_STRUCT || id == TID_BIG_UNION
				|| id == TID_ENUM || id == TID_PROTOTYPE) {
			t++;			/* it has two records */
			n++;
		}
	}
	return 0;
}

#endif

/* add BY to the segments in INDEX */
static void near pascal shiftIndex(segmentIndex far *index, unsigned by)
{
	if (index)
		do
			index->segment += by;
		while (!(index++)->last);
}

void far pascal setLoadSegmentTo(unsigned segment)
{
	shiftSymbols(segment - addedParagraph);
	addedParagraph = segment;
}

#ifdef KNOWS_WINDOWS
/* call VISIT for each segment of the Windows program, with its selector, its number and CONTEXT */
void far everySelector(selectorVisitor visit, int context)
{
#ifdef BC30
	unsigned far *p;
#else
	unsigned *p;
#endif

#ifndef TDW
	if (windowsProgram && linkOpen)
#endif
		for (p = selectors + 1; *p && selectors + MOST_SEGMENTS > p; p++)
			visit(*p, p - selectors, context);
}

/* fill selectors[] with the segments of the Windows module PROGRAM, as far as they are known */
void far fetchSelectors(char *program)
{
	list *segments;
	int n;
	int selector;

#ifdef BC30
	segments = segmentsOf(program);
	if (segments && selectors)
#else
	if ((segments = segmentsOf(program)) != 0)
#endif
		for (n = 1; n < MOST_SEGMENTS; n++) {
			selector = (int)listItem(segments, n);
			selectors[n] = selector;
			if (selector == 0)
				break;
		}
}

#endif

/* the program was loaded, and its segments are BY higher now. The symbol of a function in an overlay is an entry of VROOMM's
   stubs. Once the overlay is in memory, or when it is one that stays, the entry is a far jump, and the symbol is moved to where
   that leads.
   match: with `+= (long)by' Turbo C 2.01 adds BY to memory, as TD286.EXE does, and the other compilers add in AX, as all but
   TD.EXE of 3.0 do */
#if defined(BC30) && !defined(TD286)
#define BY		by
#else
#define BY		(long)by
#endif
void far pascal shiftSymbols(unsigned by)
{
	segmentRecord far *segment;
#ifdef FOLLOWS_OVERLAY_JUMPS
	int farFunction;
#endif
	symbol far *s;
	unsigned i;

#ifdef FOLLOWS_OVERLAY_JUMPS
	farFunction = findFarFunction();
#endif
	s = symbolAt(1);
#ifdef KNOWS_WINDOWS
	if (isWindows()) {
		int n;
		int selector;

		for (n = 1; n < MOST_SEGMENTS; n++) {
			selector = segmentOfProgram(n);
			selectors[n] = selector;
			if (selector == 0)
#ifdef PROFILER
				break;
#else
				return;
#endif
		}
#ifdef PROFILER
		findProgramEnd();
		findModules();
#endif
		return;
	}
#endif
	if (!tablesInFile) {
#if defined(TDW) || defined(TD286)
		for (i = 1; i <= headerOfSymbols.globals; i++) {
#else
		for (i = 1; i <= headerOfSymbols.symbols; i++) {
#endif
			if (classOf(s) == SC_STATIC) {
#ifndef FOLLOWS_OVERLAY_JUMPS
				s->segment += BY;
#else
				address at;

				s->segment += BY;
				at.segment = s->segment;
				at.offset = 0;
				if (readWord(&at) == OVERLAY_STUB) {
					at.offset = s->offset;
					if ((unsigned char)readByte(&at) == FAR_JUMP) {
						at.offset++;
						s->offset = readWord(&at);
						s->type = farFunction;
#ifdef PROFILER
						if (i <= headerOfSymbols.globals)
							routineGlobals++;
						routineCount++;
#endif
					}
				}
#endif
			}
#if !defined(TDW) && !defined(TD286)
			if (FP_OFF(s) > FAR_BLOCK_END)
				s = symbolAt(i + 1);
			else
#endif
				s++;
		}
	} else
		loadSegment = by;
#if defined(TDW) || defined(TD286)
	{					/* the other symbols are in blocks of their own */
		tableBlock *block;
		int number;

		block = tableBlocks[T_SYMBOLS];
		number = headerOfSymbols.globals + 1;
#ifdef BC30
		/* bug (read, not run): with more than 7224 global symbols the second block has global ones, too: the loop above goes on
		   behind the first block, and this one takes them for the others */
		if (headerOfSymbols.globals)
			block = block->next;
		while (block) {
			unsigned count;

#else
		while (block && block->next) {
			unsigned count;

			block = block->next;
#endif
			count = block->size / sizeof(symbol);
			s = symbolAt(number);
			for (i = 0; i < count; i++, number++, s++)
				if (classOf(s) == SC_STATIC)
					s->segment += BY;
#ifdef BC30
			block = block->next;
#endif
		}
	}
#endif
	segment = segmentAt(1);
	for (i = 0; i < headerOfSymbols.segments; i++, segment++)
		segment->segment += BY;
	headerOfSymbols.hook = MK_FP(FP_SEG(headerOfSymbols.hook) + by, FP_OFF(headerOfSymbols.hook));
	if (tablesInFile) {
		segmentIndex far * far *p;

		p = (segmentIndex far * far *)symbolTable->moduleSymbols + headerOfSymbols.modules;
		for (i = 0; i < headerOfSymbols.modules; i++, p++)
			shiftIndex(*p, by);
		p = (segmentIndex far * far *)symbolTable->unitSymbols + symbolTable->units;
		for (i = 0; i < symbolTable->units; i++, p++)
			shiftIndex(*p, by);
		shiftIndex(symbolTable->globalIndex, by);
	}
#ifdef PROFILER
	findOverlays();
	findProgramEnd();
	findModules();
#endif
	addedParagraph = by;
}

void far setOwnTypes(void)
{
	setmem(symbolTable, sizeof(symbolTables), 0);
	setmem(&headerOfSymbols, sizeof(debugHeader), 0);
	symbolTable->start = (char far *)&ownTypes;
	headerOfSymbols.types = sizeof(ownTypes) / sizeof(plainRecord);
#if defined(TDW) || defined(TD286)
	{
		tableBlock *block;

		tableBlocks[T_TYPES] = block = newZeroed(sizeof(tableBlock));
		block->size = sizeof(ownTypes);
		block->memory = (char far *)&ownTypes;
	}
#endif
}

/* add NAME to directoriesToSearch, and to sourcePath, which has them all as one text, if there is room */
void far pascal addSourceDirectory(char *name)
{
	if (directoriesToSearch == 0)
		directoriesToSearch = newList(0);
	addString(directoriesToSearch, name);
	if (strlen(sourcePath) < sizeof(sourcePath) - strlen(name) - 1) {
		if (*sourcePath)
			strcat(sourcePath, ";");
		strcat(sourcePath, name);
	}
}
