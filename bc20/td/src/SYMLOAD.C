/* target: ovr089 */
/* tprof: ovr129 */
/* opts: -mm -O -d -Y -Z */
/* also at: 0B20 0B25 0B2D 0B32 1F88 24B3 */
/* SYMLOAD.C: reads the symbol table of a program, which TLINK or TDSTRIP has put behind it or into a .TDS file, sorts
   the symbols and the modules, and moves everything to where the program was loaded.

   The tables go to one far block, to expanded memory, or, when there is not enough of both, stay partly in the file
   (DISKTAB.C). Names are sorted by a task that works while the debugger waits for a key (TASKS.C); all else is
   done at once. During the loading four blocks help:
	namePlace	where each name is: its page of 16 KB and the offset in it, as a far pointer
	nameCopy	the names themselves, when the tables are not in ordinary memory
	globalSymbols	the name of each global symbol, so that a symbol's record need not be read for it
	publicNumbers	the numbers of the global symbols, which are sorted here */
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
#ifdef PROFILER
/* of ROUTINES.H, whose countUnits() is another one */
extern int routineCount;			/* all functions of the program */
#include "OVERLAYS.H"
extern int routineGlobals;			/* those among the global symbols */
extern unsigned far *globalModules;		/* the module of each global symbol */
void far findProgramEnd(void);
void far findModules(void);			/* fills globalModules */
#endif

#define DEBUG_MAGIC	0x52FB			/* debugHeader.magic */
#define CODEVIEW_MAGIC	('N' | 'B' << 8)	/* "NB": what stands before and behind Microsoft's tables */
#define EXE_MAGIC	('M' | 'Z' << 8)
#define NEWEST_VERSION	0x300
#define EXTENSION_SIZE	sizeof(debugExtra)	/* a table of a newer version may have more: that is not read */
#define MOST_SEGMENTS	512			/* in selectors[] */
#define MOST_NAMES	0x3F80
#define FAR_BLOCK_END	0xFF00			/* go no further with one pointer */
#define SORT_STACK	1024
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

typedef int (far pascal *numberComparison)(unsigned far *a, unsigned far *b);

/* what a task that sorts has to take up again after a pause */
typedef struct {
	unsigned far *numbers;
	numberComparison compare;
	int page;
} sortState;

static int symbolFile = -1;			/* open while tablesInFile */
static char sorting = 0;			/* the task runs */
static unsigned char firstInFrame = NO_PAGE;	/* the pages that compareNames() has mapped */
static unsigned char secondInFrame = NO_PAGE;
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

static unsigned far *publicNumbers;
#ifndef PROFILER
static char *debuggedModule;			/* the Windows program that the table is for */
#endif
static void far *reservedMemory;
static int sortTask;
static unsigned far *sortedArray;		/* what quickSort() works on; only set */
static int far *sortSymbols;			/* the names of the symbols that are sorted now, from firstNumber on */
int loadSegment;
static void far * far *namePlace;
static char far *nameCopy;
static int far *globalSymbols;
static int firstNumber;
static unsigned countOfComparisons;		/* comparisons since the last pause */
static unsigned loadedAt;			/* the segment for which the symbols are right now */
int nameLength;
static numberComparison compareBy;

#define hasAddress(s)	(classOf(s) == SC_STATIC || classOf(s) == SC_ABSOLUTE || classOf(s) == SC_CONSTANT)

static symbol far * far pascal symbolAt(register int number)
{
	return recordAt(number, T_SYMBOLS);
}

static moduleRecord far * far pascal moduleAt(register int number)
{
	return recordAt(number, T_MODULES);
}

static segmentRecord far * far pascal segmentAt(register int number)
{
	return recordAt(number, T_SEGMENTS);
}

static typeRecord far * far pascal typeAt(register int number)
{
	return recordAt(number, T_TYPES);
}

static scope far * far scopeAt(register int number)
{
	return recordAt(number, T_SCOPES);
}

/* in a task: let the debugger go on now and then, more often while a dialog is open. Another sort may have run when the task
   comes back, and other pages of the table may be in the frame */
#define PAUSE() \
	if (state) { \
		if ((dialogDepth ? 4 : 32) <= ++countOfComparisons) { \
			countOfComparisons = 0; \
			state->page = holdPageOrMark(); \
			pauseTask(); \
			sortedArray = state->numbers; \
			compareBy = state->compare; \
			switchToPage(state->page); \
		} \
	}

#define SWAP(a, b) { \
		register unsigned t; \
		t = *(a); \
		*(a) = *(b); \
		*(b) = t; \
	}

/* sort COUNT numbers by compareBy. STATE is 0 when this is not a task.
   match: the compiler joins the ends of two SWAP()s at two places, although T is another variable in each. Turbo C++ 1.00 as
   sold does not do that: only Borland's changed compiler gives the right code (../tdstrip/tools/TAILS.ASM) */
static void near pascal quickSortNumbers(unsigned far *numbers, register unsigned count, register sortState *state)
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
				if (low >= high)
					goto divided;
				low++;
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

void far sortArrayNow(unsigned far *numbers, register unsigned count, numberComparison compare)
{
	sortedArray = numbers;
	if (count >= 2) {
		compareBy = compare;
		quickSortNumbers(numbers, count, 0);
	}
}

int far sortingNames(void)
{
	return sorting;
}

/* the same with pauses, for a task, which ends when the numbers are sorted */
void far sortNumbersBackground(unsigned far *numbers, register unsigned count, numberComparison compare)
{
	sortState state;

	sortedArray = numbers;
	if (count >= 2) {
		state.numbers = numbers;
		state.compare = compareBy = compare;
		quickSortNumbers(numbers, count, &state);
	}
	sorting = 0;
	endTask(0);
}

/* how many global symbols have an address or a value. Finds the first of them, too, and gets memory for the index of
   segments when the symbols stay in the file.
   bug (read, not run): nobody looks whether there was memory for that index */
static int near countGlobals(void)
{
	int segment;
	unsigned segments;
	int count;
	symbol far *s;
	register int n;
	register unsigned inSegments;

	segment = -1;
	segments = 0;
	inSegments = 0;
	s = symbolAt(1);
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

/* the order of the names with the numbers A and B, which count from 0 here. With READABLE, names of C++ are compared as they are
   in the source */
static int near compareNames(int a, register int b, int readable)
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
		unsigned char firstPage;
		unsigned char secondPage;
		register unsigned inFrame;

		firstPage = FP_SEG(firstPlace);
		secondPage = FP_SEG(secondPlace);
		if (namePlace == 0 || holdPageOrMark() == NO_PAGE)
			firstInFrame = secondInFrame = NO_PAGE;
		if (firstPage != firstInFrame) {
			mapPage(symbolsEms, firstPage, 0, symbolPages);
			mapPage(symbolsEms, firstPage + 1, 1, symbolPages);
			firstInFrame = firstPage;
		}
		if (secondPage != firstPage) {
			if (secondPage != secondInFrame) {
				mapPage(symbolsEms, secondPage, 2, symbolPages);
				mapPage(symbolsEms, secondPage + 1, 3, symbolPages);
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

/* the order of two global symbols: by name; of two with the same name a member function comes first */
int far pascal compareGlobal(unsigned far *a, unsigned far *b)
{
	int name;
	typeRecord far *type;
	register int result;
	register int other;

	name = sortSymbols[*a - firstNumber];
	other = sortSymbols[*b - firstNumber];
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

int far pascal compareModule(unsigned far *a, unsigned far *b)
{
	moduleRecord far *modules;
	register int name;
	register int other;

	modules = moduleAt(1);
	name = (modules + *a - 1)->name - 1;
	other = (modules + *b - 1)->name - 1;
	if (!tablesInFile && nameCopy == 0)
		forgetSymbolPage();
	return compareNames(name, other, 0);
}

/* the order of two names, for the task: what the debugger had in the page frame must be there again afterwards */
int far pascal compareNumberedTexts(unsigned far *a, unsigned far *b)
{
	register int mark;
	register int result;

	mark = holdPageOrMark();
	result = compareNames(*a - 1, *b - 1, 0);
	if (!tablesInFile) {
		forgetSymbolPage();
		switchToPage(mark);
	} else
		forgetMark(mark);
	return result;
}

/* put the numbers of the COUNT symbols with an address, from symbol NUMBER on, into NUMBERS, and their names into
   NAMES, if that is not 0. While tablesInFile, INDEX gets an entry for each segment, with the offsets of its symbols.
   bug (read, not run): INDEX is 0 when none of the symbols lies in a segment, and is used all the same: the last lines then
   write to the interrupt vectors, at 0000:0004 and 0000:000A */
static void near pascal indexSymbols(unsigned far *numbers, segmentIndex far *index, register int number, int far *names, unsigned count)
{
	int start;
	symbol far *s;
	unsigned far *offsets;
	int segment;
	int segments;
	int inSegments;
	register unsigned n;

	start = number;
	s = symbolAt(firstNumber = number);
	segment = -1;
	segments = 0;
	inSegments = 0;
	if (tablesInFile)
		offsets = index->offsets;
	for (n = 0; n < count; number++) {
		if (hasAddress(s)) {
			numbers[n] = number;
			n++;
			if (names)
				*(names + number - firstNumber) = s->name - 1;
		} else if (n == 0)
			firstNumber++;
		if (tablesInFile) {
			if (classOf(s) == SC_STATIC) {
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
		} else
			s++;
	}
	if (tablesInFile) {
		index->count = start + inSegments - index->first;
		index->last = 1;
	}
	forgetSymbolPage();
}

/* four functions that do nothing. The order of the overlay's entries needs the names */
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

static void near sortGlobals(void)
{
	if (headerOfSymbols.globals) {
		indexSymbols(publicNumbers, symbolTable->globalIndex, symbolTable->firstWithAddress, globalSymbols, symbolTable->globalCount);
		sortSymbols = globalSymbols;
		sortArrayNow(publicNumbers, symbolTable->globalCount, compareGlobal);
	}
}

static void near sortModules(void)
{
	unsigned far *p;
	register int n;

	p = symbolTable->modulesByName;
	for (n = 1; n <= headerOfSymbols.modules; n++, p++)
		*p = n;
	sortArrayNow(symbolTable->modulesByName, headerOfSymbols.modules, compareModule);
}

/* the task that sorts all names */
void far orderNameNumbers(void)
{
	sortNumbersBackground(recordAt(1, T_SORTED_NAMES), headerOfSymbols.names, compareNumberedTexts);
}

/* find where each name begins, change its letters to capitals or small ones as nameCase says, and start the task that sorts
   them */
static void near prepareNames(void)
{
	unsigned far *sorted;
	unsigned names;
	char far *p;
	long position;
	long far *offsets;
	void far * far *places;
	register unsigned n = 0;
	register int length;

	names = headerOfSymbols.names;
	p = nameCopy ? nameCopy : recordAt(0, T_NAMES);
	position = symbolTable->names;
	places = namePlace;
	nameLength = 0;
	if (nameCase && symbolTable->units)
		nameCase = CASE_CAPITALS;
	for (n = 0; n < names; n++, places++) {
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
		while (*p) {
			if (!tablesInFile || nameCopy) {
				if (nameCase == CASE_SMALL && *p >= 'A' && *p <= 'Z')
					*p = *p + ('a' - 'A');
				else if (nameCase == CASE_CAPITALS && *p >= 'a' && *p <= 'z')
					*p = *p - ('a' - 'A');
			}
			p++;
			length++;
		}
		p++;
		length++;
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
	if (!tablesInFile) {
		/* bug (read, not run): newTask() gives -1 or -2 when it cannot, and never 0 */
		if ((sortTask = newTask(orderNameNumbers, SORT_STACK)) == 0)
			fatal("Can't start symbol table sorting task");
		else
			sorting++;
	}
}

/* get memory for the sorted symbols of one module or unit, which has COUNT symbols from number FIRST on. The pointer to them
   goes into TABLE, at place N of TOTAL; behind these places come as many for the indexes of segments. 0 when there is no memory */
static int near pascal newSymbolIndex(int first, int count, void far * far *table, register int n, int total)
{
	int located;
	symbol far *s;
	int segment;
	int segments;
	unsigned inSegments;
	unsigned all;

	all = 0;
	located = 0;
	if (count) {
		s = symbolAt(first);
		segment = -1;
		segments = 0;
		inSegments = 0;
		while (count--) {
			if (classOf(s) == SC_STATIC || classOf(s) == SC_ABSOLUTE)
				located++;
			else if (classOf(s) == SC_CONSTANT)
				all++;
			if (tablesInFile && classOf(s) == SC_STATIC) {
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
			if ((table[n] = newFarBlock((all + 3) * sizeof(unsigned))) == 0)
				return 0;
			((sortedSymbols far *)table[n])->byAddress = located;
			((sortedSymbols far *)table[n])->byName = all;
			((sortedSymbols far *)table[n])->symbols[0] = 0;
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

/* a table for symbolTable->moduleSymbols, with memory for all modules; or 0 */
static void far * near newModuleIndexes(void)
{
	void far * far *table;
	moduleRecord far *m;
	register unsigned n;

	table = newFarBlock(headerOfSymbols.modules * (2 * sizeof(void far *)));
	if (table)
		for (n = 0; n < headerOfSymbols.modules; n++) {
			m = moduleAt(n + 1);
			if (m->language == LANGUAGE_CPP)
				headerOfSymbols.flags = headerOfSymbols.flags | DF_CPP;
			if (!newSymbolIndex(m->symbols, m->symbolCount, table, n, headerOfSymbols.modules))
				return 0;
		}
	return table;
}

/* fill in the symbols of module N. They stay in the order of their numbers */
static void near pascal indexModule(register int n)
{
	unsigned far *numbers;
	segmentIndex far *index;
	register unsigned count;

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
	register int n;
	register int units;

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
	scope far *s;
	register unsigned n;
	register unsigned units;

	units = symbolTable->units;
	table = newFarBlock(units * (2 * sizeof(void far *)));
	if (table)
		for (n = 0; n < units; n++) {
			s = scopeAt(n + 1);
			if (!newSymbolIndex(s->symbols, s->symbolCount, table, n, units))
				return 0;
		}
	return table;
}

/* fill in the symbols of unit N, and sort them by name */
static void near pascal sortUnit(register int n)
{
	unsigned far *numbers;
	unsigned count;
	segmentIndex far *index;
	scope far *s;
	int *names;

	if ((*(symbolTable->unitSymbols + n - 1))) {
		numbers = (*(symbolTable->unitSymbols + n - 1))->symbols;
		count = numbers[-1];
		index = (segmentIndex far *)*(symbolTable->unitSymbols + symbolTable->units + n - 1);
		s = scopeAt(n);
		if ((names = newZeroed(s->symbolCount * sizeof(int))) != 0) {
			sortSymbols = names;
			indexSymbols(numbers, index, s->symbols, sortSymbols, count);
			sortArrayNow(numbers, count, compareGlobal);
			dispose(names);
		}
	}
}

/* copy the names from the tables to nameCopy, or, when OUT is 0, back into the tables: their letters may have been changed */
static void near pascal copyNames(register int out)
{
	char huge *copy;
	unsigned long left;
	unsigned long position;
	char far *p;
	unsigned long part;
	register unsigned most;

	copy = nameCopy;
	left = headerOfSymbols.nameBytes;
	position = symbolTable->names;
	p = tablesInFile ? diskRecord(position, 0, T_NAMES) : recordAt(0, T_NAMES);
	most = tablesInFile ? 128 : PAGE_SIZE;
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

/* bug (read, not run): what readTables() has got with farmalloc() by then is not given back */
#define NO_ROOM() { \
		result = SYMBOLS_NO_ROOM; \
		goto done; \
	}

/* headerOfSymbols and debugExtra have been read, and FILE stands behind them: find out where each table is, read them, and
   sort. The result is SYMBOLS_ */
static int near pascal readTables(int file)
{
	char huge *start;
	long end;
	long size;
	char far *buffer;
	long part;
	register int result = SYMBOLS_LOADED;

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
	if (headerOfSymbols.version < 0x300)
		symbolTable->names = symbolTable->data + headerOfSymbols.dataCount;
	else {
		symbolTable->coverage = symbolTable->data + headerOfSymbols.dataCount;
		symbolTable->coverageOffsets = symbolTable->coverage + (debugExtra.coverageOffsets ? headerOfSymbols.segments : 0) * sizeof(int);
		symbolTable->names = debugExtra.names ? debugExtra.names
			: symbolTable->coverageOffsets + debugExtra.coverageOffsets * sizeof(int);
	}
	/* up to here they are in the file; the debugger makes the others */
	size = symbolTable->nameOffsets = symbolTable->names + headerOfSymbols.nameBytes;
	symbolTable->globalsByName = symbolTable->nameOffsets + headerOfSymbols.names * sizeof(long);
	if (headerOfSymbols.names > MOST_NAMES)
		return SYMBOLS_BAD;
	symbolTable->sortedNames = symbolTable->globalsByName + headerOfSymbols.globals * sizeof(int);
	end = symbolTable->sortedNames + headerOfSymbols.names * sizeof(int);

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

		if (!emsForSymbols(end / PAGE_SIZE + (end % PAGE_SIZE ? 1 : 0)))
			goto withoutEms;
		page = 0;
		buffer = farmalloc((long)PAGE_SIZE);
		if (buffer == 0)
			result = SYMBOLS_NO_ROOM;
		else {
			start = MK_FP(emsSegment, 0);
			while (size) {
				part = size > PAGE_SIZE ? PAGE_SIZE : size;
				mapPage(symbolsEms, page++, 0, symbolPages);
				if (farRead(file, buffer, part) == -1) {
					result = SYMBOLS_BAD;
					break;
				}
				farMemmove(start, buffer, part);
				size -= part;
			}
			farfree(buffer);
		}
		if (!result) {
			symbolTable->start = start;
			startPages();
		}
	}

	if (!result) {
		int n;

		globalSymbols = 0;
		namePlace = 0;
		publicNumbers = 0;
		symbolTable->units = countUnits();
		symbolTable->globalCount = countGlobals();
		if (headerOfSymbols.modules && (symbolTable->modulesByName = newFarBlock(headerOfSymbols.modules * sizeof(int))) == 0)
#ifdef PROFILER
			result = SYMBOLS_NO_ROOM;	/* bug (read, not run): it goes on, and sortModules() writes through the
							   pointer */
		if (headerOfSymbols.modules && (symbolTable->moduleTicks = newFarBlock(headerOfSymbols.modules * sizeof(long))) == 0)
			NO_ROOM()
		if (headerOfSymbols.globals && (globalModules = farmalloc(headerOfSymbols.globals * sizeof(int))) == 0)
			NO_ROOM()
#else
			NO_ROOM()
		if (!allocateClassTree())
			NO_ROOM()
#endif
		if (headerOfSymbols.modules && (symbolTable->moduleSymbols = newModuleIndexes()) == 0)
			NO_ROOM()
		if (symbolTable->units && (symbolTable->unitSymbols = newUnitIndexes()) == 0)
			NO_ROOM()
		if (symbolTable->globalCount && (publicNumbers = farmalloc(symbolTable->globalCount * sizeof(int))) == 0)
			NO_ROOM()
		if (headerOfSymbols.names && (namePlace = farmalloc(headerOfSymbols.names * sizeof(void far *))) == 0 || headerOfSymbols.names > 0x4000)
			NO_ROOM()
		if (headerOfSymbols.globals && (globalSymbols = farmalloc(headerOfSymbols.globals * sizeof(int))) == 0)
			NO_ROOM()
		if ((useEms || tablesInFile) && (nameCopy = farmalloc(headerOfSymbols.nameBytes)) != 0)
			copyNames(1);
		if (tablesInFile && nameCopy == 0)
			NO_ROOM()
		prepareNames();
		sortGlobals();
		sortModules();
		for (n = 1; n <= headerOfSymbols.modules; n++)
			indexModule(n);
		for (n = 1; n <= symbolTable->units; n++)
			sortUnit(n);
		farMemmove(recordAt(1, T_GLOBALS_BY_NAME), publicNumbers, symbolTable->globalCount * sizeof(int));
		if (nameCopy) {
			nameCopy = (char huge *)nameCopy + symbolTable->names;
			if (!tablesInFile)
				copyNames(0);
			farfree(nameCopy);
		}
		if (globalSymbols)
			farfree(globalSymbols);
		if (namePlace)
			farfree(namePlace);
		if (publicNumbers)
			farfree(publicNumbers);
		namePlace = 0;
		nameCopy = 0;
	}
done:
	if (!result)
		hasSymbolTable++;
#ifdef PROFILER
	/* bug (read, not run): also when there was no memory for the tables. moduleTicks is 0:0 then, and the zeros go over the
	   interrupt vectors, 4 bytes for each module */
	resetAllTicksOfModules();
#endif
	return result;
}

/* headerOfSymbols has the first bytes of something that was put behind the program at POSITION: go through all such things until
   one is "FBDB" with a symbol table in it, or a symbol table without such a header. The result is 0 when headerOfSymbols has
   the header of the table now, or else SYMBOLS_ */
static int near pascal findAppended(register int file, long position)
{
	int got;
	appendedHeader header;
	register int result = 0;

	header = *(appendedHeader *)&headerOfSymbols;
	lseek(file, -(long)sizeof(debugHeader), SEEK_CUR);
	while (!result) {
		if (strncmp(header.id, "FB", 2) == 0) {
			if (strncmp(header.id + 2, "DB", 2) == 0) {
readHeader:
				if (read(file, &headerOfSymbols, sizeof(debugHeader)) != sizeof(debugHeader))
					result = SYMBOLS_BAD;
				else if (headerOfSymbols.magic == DEBUG_MAGIC)
					break;
				else
					result = SYMBOLS_BAD;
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

/* the same, but only the way to the table: when the result is 0, FILE stands behind the table's first 16 bytes, as many as an
   appendedHeader has */
static int near pascal findTable(register int file)
{
	long position;
	int magic;
	int got;
	appendedHeader header;
	register int result = 0;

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

long far findSymbolsPosition(register int file)
{
	long length;
	struct {
		char id[4];
		long size;
	} tail;
	long position;
	exeHeader exe;

	length = bytesOfOpenFile(file);
	lseek(file, length - sizeof(tail), SEEK_SET);
	read(file, &tail, sizeof(tail));
	if (tail.id[0] == 'N' && tail.id[1] == 'B') {
		lseek(file, length - tail.size, SEEK_SET);
		read(file, &tail, sizeof(tail.id));
		if (tail.id[0] == 'N' && tail.id[1] == 'B')
			return length - tail.size;
	}
	lseek(file, 0L, SEEK_SET);
	if (read(file, &exe, sizeof(exe)) == sizeof(exe) && exe.magic == EXE_MAGIC) {
		position = exe.lastPage + ((unsigned long)(exe.pages - (exe.lastPage ? 1 : 0)) << 9);
		position += 15;
		position &= ~15L;
		if (lseek(file, position, SEEK_SET) != -1L
			&& read(file, &headerOfSymbols, sizeof(debugHeader)) == sizeof(debugHeader)) {
			if (headerOfSymbols.magic == DEBUG_MAGIC)
				length = position;
			else if (!findAppended(file, position))
				length = lseek(file, 0L, SEEK_CUR) - sizeof(debugHeader);
		}
	}
	return length;
}

void far forgetSymbols(void)
{
	if (tablesInFile) {
		close(symbolFile);
		symbolFile = -1;
	}
	if (sorting) {
		endTask(sortTask);
		sorting = 0;
	}
	disposeFarBlocks();
	setmem(symbolTable, sizeof(symbolTables), 0);
	setmem(&headerOfSymbols, sizeof(debugHeader), 0);
	setmem(&debugExtra, EXTENSION_SIZE, 0);
	hasSymbolTable = 0;
}

void far pascal readTableQuietly(register char *program)
{
	register int result;

	quiet++;
	result = loadTheTable(program);
	quiet = 0;
}

void far reserveSymbolMemory(void)
{
	unsigned long size;

	if (symbolMemory && reservedMemory == 0) {
		size = (long)(int)symbolMemory << 10;
		if (useEms && size < PAGE_SIZE)
			size = PAGE_SIZE;
		reservedMemory = farmalloc(size);
	}
}

void far returnMemory(void)
{
	if (reservedMemory) {
		farfree(reservedMemory);
		reservedMemory = 0;
	}
	freeSymbolsEms();
}

/* read the symbol table of PROGRAM, from the program itself or from its .TDS file. When LOAD is 0, only find out whether
   there is one. The result is SYMBOLS_.
   bug (read, not run): when LOAD is 0 headerOfSymbols is put back, but debugExtra and exeProgram keep what the other program
   has */
static int near pascal readSymbols(char *program, int load)
{
	int tryAgain;
	debugHeader saved;
	char name[128];
	register int file;
	register int result;

	result = SYMBOLS_NONE;
	tryAgain = 1;
	saved = headerOfSymbols;
	if (load) {
		if (!startingUp)
			setState(1);
#ifndef PROFILER
		if (isWindows()) {
			int i;

			strcpy(name, nameIn(program));
			symbolsModuleHandle = handleOfPath(program);
			cutExt(name);
			toCapitals(name);
			assignString(&debuggedModule, name);
			if (selectors == 0)
				selectors = newZeroed(MOST_SEGMENTS * sizeof(unsigned));
			for (i = 0; i < MOST_SEGMENTS; i++)
				selectors[i] = i;
		}
#endif
		forgetSymbols();
	}
	if ((file = open(program, O_RDONLY | O_BINARY)) == -1)
		return result = SYMBOLS_NO_FILE;
	else {
		long position;
		int size;

		position = findSymbolsPosition(file);
		exeProgram = 1;
		if (bytesOfOpenFile(file) != position && lseek(file, position, SEEK_SET) != -1L) {
again:
			if (read(file, &headerOfSymbols, sizeof(debugHeader)) != sizeof(debugHeader))
				result = SYMBOLS_NONE;
			else if (headerOfSymbols.magic == CODEVIEW_MAGIC) {
				lseek(file, position + sizeof(appendedHeader), SEEK_SET);
				goto again;
			} else if (headerOfSymbols.magic == DEBUG_MAGIC) {
				if (headerOfSymbols.version > NEWEST_VERSION)
					result = SYMBOLS_NEWER;
				else {
					if (headerOfSymbols.extensionSize) {
						size = smaller(headerOfSymbols.extensionSize, EXTENSION_SIZE);
						read(file, &debugExtra, size);
						lseek(file, (unsigned long)(headerOfSymbols.extensionSize - size), SEEK_CUR);
					}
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
			exeProgram = 0;
		if (result && result != SYMBOLS_NO_ROOM && tryAgain) {
			tryAgain = 0;
			close(file);
			strcpy(name, program);
			changeExt(name, "tds");
			if (fileTime(name) >= fileTime(program) && (file = open(name, O_RDONLY | O_BINARY)) >= 0) {
				exeProgram = stricmp("COM", strrchr(program, '.') + 1);
				goto again;
			}
		}
	}
	if (load) {
		if (tablesInFile)
			symbolFile = file;
		else
			close(file);
		if (result) {
			setmem(&headerOfSymbols, sizeof(debugHeader), 0);
#ifndef PROFILER
			dispose(debuggedModule);
			debuggedModule = 0;
			/* bug (read, not run): without Windows selectors is 0, and this clears the first word of DGROUP */
			setmem(selectors, sizeof(unsigned), 0);
#endif
		}
		reserveSymbolMemory();
	} else {
		close(file);
		headerOfSymbols = saved;
	}
	return result;
}

int far pascal loadTheTable(register char *program)
{
	return readSymbols(program, 1);
}

int far pascal hasSymbolFile(register char *program)
{
	return readSymbols(program, 0) == SYMBOLS_LOADED;
}

#ifndef PROFILER
void far selectorToNumber(register address *at, register address *to)
{
	register unsigned *p;

	if (!windowsProgram)
		*to = *at;
	else {
		for (p = selectors; selectors + MOST_SEGMENTS > p; p++)
			if (*p == at->segment) {
				to->segment = p - selectors;
				break;
			}
		to->offset = at->offset;
	}
}

#endif

/* the number of the first type for far functions, or 0 */
static int near findFarFunction(void)
{
	plainRecord far *t;
	register unsigned n;
	register unsigned most;

	t = recordAt(1, T_TYPES);
	most = smaller(headerOfSymbols.types, (unsigned)(FAR_BLOCK_END - 0x100 - FP_OFF(t)) >> 4);
	for (n = 0; n < most; n++, t++) {
		register char id;
		register char kind;

		id = t->id;
		if (id == TID_FUNCTION || id == TID_PROTOTYPE) {
			kind = t->info & 0x7F;		/* the top bit: it takes any number of arguments */
			if (kind == FAR_C || kind == FAR_PASCAL)
				return n + 1;
		} else if (id >= TID_SCHAR && id <= TID_ULONG || id == TID_PCHAR || id == TID_BIG_STRUCT || id == TID_BIG_UNION
				|| id == TID_ENUM || id == TID_PROTOTYPE) {
			t++;			/* it has two records */
			n++;
		}
	}
	return 0;
}

/* add BY to the segments in INDEX */
static void near pascal shiftIndex(segmentIndex far *index, register unsigned by)
{
	if (index)
		do
			index->segment += by;
		while (!(index++)->last);
}

void far pascal setLoadSegmentTo(register unsigned segment)
{
	shiftSymbols(segment - loadedAt);
	loadedAt = segment;
}

#ifndef PROFILER
void far everySelector(selectorVisitor visit, register int context)
{
	register unsigned *p;

	if (windowsProgram && linkOpen)
		for (p = selectors + 1; *p && selectors + MOST_SEGMENTS > p; p++)
			visit(*p, p - selectors, context);
}

void far fetchSelectors(char *program)
{
	list *segments;
	register int n;
	register int selector;

	if ((segments = segmentsOf(program)) != 0)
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
   that leads */
void far pascal shiftSymbols(register unsigned by)
{
	segmentRecord far *segment;
	int farFunction;
	symbol far *s;
	register unsigned i;

	farFunction = findFarFunction();
	s = symbolAt(1);
#ifndef PROFILER
	if (isWindows()) {
		int n;
		int selector;

		for (n = 1; n < MOST_SEGMENTS; n++) {
			selector = segmentOfProgram(n);
			selectors[n] = selector;
			if (selector == 0)
				return;
		}
		return;
	}
#endif
	if (!tablesInFile) {
		for (i = 1; i <= headerOfSymbols.symbols; i++) {
			if (classOf(s) == SC_STATIC) {
				address at;

				s->segment = s->segment + by;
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
			}
			if (FP_OFF(s) > FAR_BLOCK_END)
				s = symbolAt(i + 1);
			else
				s++;
		}
	} else
		loadSegment = by;
	segment = segmentAt(1);
	for (i = 0; i < headerOfSymbols.segments; i++, segment++)
		segment->segment = segment->segment + by;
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
	loadedAt = by;
}

void far setOwnTypes(void)
{
	setmem(symbolTable, sizeof(symbolTables), 0);
	setmem(&headerOfSymbols, sizeof(debugHeader), 0);
	symbolTable->start = (char far *)&ownTypes;
	headerOfSymbols.types = sizeof(ownTypes) / sizeof(plainRecord);
}

/* add NAME to directoriesToSearch, and to sourcePath, which has them all as one text, if there is room */
void far pascal addSourceDirectory(register char *name)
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
