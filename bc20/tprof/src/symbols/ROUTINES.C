/* tprof: ovr094 */
/* opts: -mm -O -d -Y -Z */
/* tprof bc30: ovr102 */
/* tprofw bc30: seg017_0000 */
/* ROUTINES.C: where routines begin and end, and lists of modules, units and routines by number, for the windows that show the
   program's parts.

   The symbol nearest to an address is looked for in three places: among the global symbols, among those of the module and
   among the scopes, for nested procedures of Turbo Pascal. The best of the three is taken.

   Turbo Profiler for Windows has this file, ISROUT.C, ROUTSYM.C, ROUTCNT.C, MODLINES.C, FINDNAME.C and BLOCKS.C as one module: their
   calls of one another are near ones, which the compiler makes only within a file. The order of the functions there shows how this one
   takes up the others. The variables of 3.0's TPROF.EXE say the same, see ROUTCNT.C. There #pragma codeseg would give each part its overlay */
#ifdef TDW
extern int foundMember;			/* match: in front of the headers, for the last place. ROUTCNT.C has it */
#endif
#include "AREALIST.H"
#include "AREAS.H"
#include "OVERLAYS.H"
#include "ROUTINES.H"
#include "TEXTS.H"
#include "TIMES.H"
#include "WINDOWS.H"

#define SOURCES		3		/* the three places. The numbers and offsets that were found in them are in arrays: */
#define IN_GLOBALS	0
#define IN_MODULE	1
#define IN_SCOPES	2

#ifdef BC30
#define HERE		&numbered
#define IN_TABLE	numbered	/* the address as the symbol table has it, see selectorToNumber() */
#define HOW_MANY			/* the numbers of segments and modules are unsigned */
#else
#define HERE		at
#define IN_TABLE	where
#define HOW_MANY	(int)
#endif

#ifndef BC30				/* there ROUTCNT.C has it */
char routineText[NAME_SIZE];
#endif

#ifdef TDW
#include "ISROUT.C"
#include "ROUTSYM.C"
#endif

/* which of the offsets is the largest: IN_ */
static int near pascal largestOf(unsigned *offsets)
{
	if (offsets[0] > offsets[1]) {
		if (offsets[0] > offsets[2])
			return IN_GLOBALS;
	} else if (offsets[1] > offsets[2])
		return IN_MODULE;
	return IN_SCOPES;
}

/* the first symbol behind AT, when S is the one at AT or before it. S 0: the search has found nothing, and
   ended at lastProbe */
static symbol far * near pascal symbolBehind(symbol far *s, address *at)
{
	int n;

	if (!s) {
		s = lastProbe;
		if (tablesInFile)
			n = numberOfRecord(s, T_SYMBOLS);
		if (s && compareWithSymbol(at, s) > 0)
			s = tablesInFile ? symbolEntryAt(n + 1) : s + 1;
	} else if (tablesInFile)
		s = symbolEntryAt(numberOfRecord(s, T_SYMBOLS) + 1);
	else
		s++;
	return s;
}

/* the last symbol at AT or before it, or 0 */
static symbol far * near pascal symbolBefore(address *at)
{
	address where;
	moduleRecord far *module;
	symbol far *s;
	int numbers[SOURCES];
	unsigned offsets[SOURCES];
#ifdef BC30
	address numbered;
#endif
	moduleRecord m;
	int n;

	where = *at;
	module = moduleOfAddress(&where);
	m = *module;
#ifdef BC30
	selectorToNumber(at, &numbered);
#endif
	numbers[IN_GLOBALS] = numbers[IN_MODULE] = numbers[IN_SCOPES] = 0;
	offsets[IN_GLOBALS] = offsets[IN_MODULE] = offsets[IN_SCOPES] = 0;
	if (symbolTable->globalCount) {
		s = symbolBehind(globalRoutineAt(HERE), HERE);
		if (s) {
			n = numberOfRecord(s, T_SYMBOLS) - 1;
			if (tablesInFile)
				s = symbolEntryAt(n);
			else
				s--;
			if (SEGMENT_OF(s) == at->segment) {
				offsets[IN_GLOBALS] = s->offset;
				numbers[IN_GLOBALS] = n;
			}
		}
	}
	if (module && m.symbolCount) {
		s = symbolBehind(routineInModuleAt(HERE), HERE);
		if (s) {
			n = numberOfRecord(s, T_SYMBOLS) - 1;
			if (tablesInFile)
				s = symbolEntryAt(n);
			else
				s--;
			if (SEGMENT_OF(s) == at->segment && n >= m.symbols) {
				offsets[IN_MODULE] = s->offset;
				numbers[IN_MODULE] = n;
			}
		}
	}
	if (module && symbolTable->units) {
		s = procedureAt(at, 0);
		if (s) {
			numbers[IN_SCOPES] = numberOfRecord(s, T_SYMBOLS);
			offsets[IN_SCOPES] = s->offset;
		}
	}
	return (n = numbers[largestOf(offsets)]) != 0 ? symbolEntryAt(n) : 0;
}

/* moves AT back to where its routine begins. 0: there is none */
int far pascal backToRoutine(address *at)
{
	symbol far *s;

	while ((s = symbolBefore(at)) != 0 && !isRoutine(s)) {
		if ((at->offset = s->offset) != 0)
			at->offset--;
		else
			return 0;
	}
	if (!s)
		return 0;
	at->offset = s->offset;
	return 1;
}

/* which of the offsets is the smallest that is not 0: IN_ */
static int near pascal smallestOf(unsigned *offsets)
{
	if (offsets[0] && (!offsets[1] || offsets[0] < offsets[1])) {
		if (!offsets[2] || offsets[0] < offsets[2])
			return IN_GLOBALS;
	} else if (offsets[1] && (!offsets[2] || offsets[1] < offsets[2]))
		return IN_MODULE;
	return IN_SCOPES;
}

/* the last symbol at AT or before it, when S is what a search has found. S 0: the search ended at lastProbe */
static symbol far * near pascal symbolAtOrBefore(symbol far *s, address *at)
{
	int n;

	if (!s) {
		s = lastProbe;
		if (tablesInFile)
			n = numberOfRecord(s, T_SYMBOLS);
		if (s && compareWithSymbol(at, s) < 0)
			if (tablesInFile)
				s = symbolEntryAt(n - 1);
			else
				s--;
	}
	return s;
}

/* the first symbol behind AT in its segment, or 0 */
static symbol far * far pascal symbolAfter(address far *at)
{
	address where;
	moduleRecord far *module;
	symbol far *s;
	int numbers[SOURCES];
	unsigned offsets[SOURCES];
#ifdef BC30
	address numbered;
#endif
	moduleRecord m;
	unsigned n, last;

	where = *at;
#ifdef BC30
	selectorToNumber(&where, &numbered);
#endif
	if ((module = moduleOfAddress(&where)) != 0)
		m = *module;
	numbers[IN_GLOBALS] = numbers[IN_MODULE] = numbers[IN_SCOPES] = 0;
	offsets[IN_GLOBALS] = offsets[IN_MODULE] = offsets[IN_SCOPES] = 0;
	if (symbolTable->globalCount) {
		s = symbolAtOrBefore(globalRoutineAt(&IN_TABLE), &IN_TABLE);
		if (s) {
			n = numberOfRecord(s, T_SYMBOLS) + 1;
			if (tablesInFile)
				s = symbolEntryAt(n);
			else
				s++;
#ifdef BC30
			if (n <= symbolTable->globalCount && SEGMENT_OF(s) == at->segment && s->offset != at->offset) {
#else
			if (SEGMENT_OF(s) == at->segment && s->offset != at->offset) {
#endif
				offsets[IN_GLOBALS] = s->offset;
				numbers[IN_GLOBALS] = n;
			}
		}
	}
	if (module && m.symbolCount) {
		s = symbolAtOrBefore(routineInModuleAt(&IN_TABLE), &IN_TABLE);
		if (s) {
			last = m.symbols + m.symbolCount - 1;
			n = numberOfRecord(s, T_SYMBOLS);
			do {
				n++;
				if (tablesInFile)
					s = symbolEntryAt(n);
				else
					s++;
			} while ((classOf(s) != SC_STATIC || s->offset == at->offset) && n <= last);
#ifdef BC30
			if (n <= last && SEGMENT_OF(s) == at->segment) {
#else
			if (SEGMENT_OF(s) == at->segment && n <= last) {
#endif
				offsets[IN_MODULE] = s->offset;
				numbers[IN_MODULE] = n;
			}
		}
	}
	if (module && symbolTable->units) {
		s = procedureAt(&where, 1);
		if (s) {
			numbers[IN_SCOPES] = numberOfRecord(s, T_SYMBOLS);
			offsets[IN_SCOPES] = s->offset;
		}
	}
	return (n = numbers[smallestOf(offsets)]) != 0 ? symbolEntryAt(n) : 0;
}

/* the bytes between two addresses. TO_THE_END: that many or more */
unsigned far pascal distance(address far *from, address far *to)
{
	unsigned long bytes;

	bytes = (((unsigned long)to->segment << 4) + to->offset) - (((unsigned long)from->segment << 4) + from->offset);
	if (bytes > TO_THE_END)
		bytes = TO_THE_END;
	return bytes;
}

/* moves AT to the end of its segment, or of the program when it is in none */
static void near pascal toSegmentEnd(address *at)
{
	segmentRecord far *s;

	s = whichSegment(at);
	if (s) {
		at->segment = SEGMENT_OF(s);
		at->offset = s->offset + s->length;
	} else
		*at = endOfCode;
}

/* moves AT on by the length of the function whose scope it is in. 0: it is in none */
static int far pascal toScopeEnd(address *at)
{
	segmentRecord far *segment;
	unsigned end;
	scope s;
	unsigned n;

	segment = whichSegment(at);
	if (segment) {
		n = segment->scopes;
		end = n + segment->scopeCount;
		for (; n < end; n++) {
			s = *scopeRecordAt(n);
			if (!isNotFunction(&s) && isInScope(at->offset, &s)) {
				s = *scopeRecordAt(n);
				if (s.function && !isNotFunction(&s)) {
					at->offset += s.length;		/* right only if AT is where it begins */
					return 1;
				}
			}
		}
	}
	return 0;
}

/* the length of an area that begins at AT: up to the next symbol or the next area, which is left in *NEXT (0: none) */
unsigned far pascal lengthOfArea(area far * far *next, address far *at)
{
	symbol far *s;
	address far *from;
	address end;

	s = symbolAfter(at);
	from = at;
	end = *at;
	*next = areaNotBefore(&end);
	if (!s) {
		if (!toScopeEnd(&end))
			toSegmentEnd(&end);
	} else
		symbolPlace(s, &end);
	if (*next && compareFarAddresses(&(*next)->at, &end) < 0)
		end = (*next)->at;
	return distance(from, &end);
}

/* the length of the routine that begins at AT: up to the next symbol */
unsigned far pascal lengthOfCode(address far *at)
{
	symbol far *s;
	address far *from;
	address end;

	s = symbolAfter(at);
	from = at;
	end = *at;
	if (s)
		symbolPlace(s, &end);
	else if (!toScopeEnd(&end))
		toSegmentEnd(&end);
	return distance(from, &end);
}

/* symbolicAddress() for a far address */
int far pascal addressText(address far *at, char *to, char what)
{
	address where;

	where = *at;
	*to = 0;
	return symbolicAddress(&where, to, what);
}

#ifdef TDW
#include "ROUTCNT.C"
#endif

/* how many symbols of a module have an address */
int far pascal symbolsInModule(int module)
{
	sortedSymbols far *s;

	s = *(symbolTable->moduleSymbols + module - 1);
	if (!s)
		return 0;
	return s->byAddress;
}

/* the same for a unit of Turbo Pascal, which has all its symbols in one scope */
int far pascal unitSymbolCount(int unit)
{
	return scopeRecordAt(unit)->symbolCount;
}

int far numberOfGlobalNames(void)
{
	return headerOfSymbols.globals;
}

int far countModuleRecords(void)
{
	return headerOfSymbols.modules;
}

char * far moduleNameSorted(int number)
{
	return moduleNameAt(sortedNameNumber(number));
}

int far pascal compareSegmentsNumerically(unsigned segment, segmentRecord far *s)
{
	return compareNumbers(segment, SEGMENT_OF(s));
}

/* the module that SEGMENT belongs to, or 0 */
int far pascal whichModuleHoldingSegment(unsigned segment)
{
	segmentRecord far *s;

	s = findSorted((void *)segment, (char far *)codeSegmentNumber(1), headerOfSymbols.segments, sizeof(segmentRecord),
		(comparison)compareSegmentsNumerically);
	if (s)
		return s->module;
	return 0;
}

/* of the module that AT is in, or 0 */
int far pascal moduleNumber(address *at)
{
	moduleRecord far *m;

	m = moduleOfAddress(at);
	if (m)
		return numberOfRecord(m, T_MODULES);
	return 0;
}

/* segments of the program that are in overlays */
int far numberOfOverlays(void)
{
	segmentRecord far *s;
#ifdef BC30
	int count;
	unsigned n;
#else
	int count, n;
#endif

	count = 0;
	if (withOverlays) {
		s = codeSegmentNumber(1);
		for (n = 1; n <= HOW_MANY headerOfSymbols.segments; n++, s++)
			if (inStub(s->segment))
				count++;
	}
	return count;
}

unsigned far pascal lengthOfSegmentNumber(int number)
{
	return codeSegmentNumber(number)->length;
}

/* whether segment NUMBER is in memory, if it is an overlay's */
int far segmentInMemory(int number)
{
	unsigned segment;

	segment = codeSegmentNumber(number)->segment;
	return adjustSegment(&segment);
}

/* the number of the first routine behind symbol NUMBER, up to LAST (0: up to the last global one), or 0. With INCLUSIVE, symbol
   NUMBER may be the one */
int far pascal nextRoutineSymbolFrom(unsigned number, unsigned last, int inclusive)
{
	symbol far *s;

	s = symbolEntryAt(number);
	if (inclusive && isRoutine(s))
		return number;
	while (number) {
		number++;
		if (last && number > last)
			return 0;
		if (tablesInFile)
			s = symbolEntryAt(number);
		else
			s++;
		if (isRoutine(s))
			break;
	}
	return number;
}

/* isRoutine() for symbol NUMBER, without disturbing the page of the tables */
static int near pascal isRoutineNumber(int number)
{
	int page, is;

	page = holdPageOrMark();
	is = isRoutine(symbolEntryAt(number));
	switchToPage(page);
	return is;
}

/* as nextRoutineSymbolFrom(), but with places in the list of the global symbols by name */
#ifdef BC30
int far pascal nextRoutineInTheNameOrder(unsigned number, int inclusive)
#else
int far pascal nextRoutineInTheNameOrder(unsigned number, unsigned last, int inclusive)
#endif
{
	unsigned far *s;

	s = recordAt(number, T_GLOBALS_BY_NAME);
	if (inclusive && isRoutineNumber(*s))
		return number;
	while (number) {
		number++;
#ifndef BC30
		if (last && number > last)
			return 0;
#endif
		s++;
		if (isRoutineNumber(*s))
			break;
	}
	return number;
}

/* NUMBER counts within the module if INCLUSIVE, otherwise it is that of a symbol, as is the result */
int far pascal nextFunctionInAModule(int number, int module, int inclusive)
{
	moduleRecord far *m;
	int first;

	m = moduleRecordAt(module);
	if (!m)
		return 0;
	first = m->symbols;
	if (inclusive)
		number += first - 1;
	return nextRoutineSymbolFrom(number, first + m->symbolCount - 1, inclusive);
}

/* the number of the last routine before symbol NUMBER, down to FIRST, or 0. This and the next two go backwards as the three
   above go forwards */
int far pascal previousRoutineFrom(unsigned number, unsigned first)
{
	symbol far *s;

	s = symbolEntryAt(number);
	while (number) {
		number--;
		if (number < first)
			return 0;
		if (tablesInFile)
			s = symbolEntryAt(number);
		else
			s--;
		if (isRoutine(s))
			break;
	}
	return number;
}

int far pascal previousGlobalByName(unsigned number, unsigned first)
{
	unsigned far *s;

	s = recordAt(number, T_GLOBALS_BY_NAME);
	while (number) {
		number--;
		if (number < first)
			return 0;
		s--;
		if (isRoutineNumber(*s))
			break;
	}
	return number;
}

int far pascal precedingInAModule(int number, int module)
{
	return previousRoutineFrom(number, moduleRecordAt(module)->symbols);
}

/* the number of the global symbol whose place in the list by name is PLACE */
int far pascal numberOfGlobalByName(int place)
{
	return *(unsigned far *)recordAt(place, T_GLOBALS_BY_NAME);
}

/* the number of the symbol that is routine NUMBER of those in all units, or 0 */
int far pascal procedureInUnit(int number)
{
	int unit;
	int count;
	scope u;
	int n, end;
	symbol far *s;

	unit = number;
	count = unitWithNumberedRoutine(&unit);
	u = *scopeRecordAt(unit);
	n = 0;
	end = u.symbolCount;
	s = symbolEntryAt(n = u.symbols);
	end += n;
	do {
		if (isRoutine(s)) {
			if (count == number)
				return n;
			count++;
		}
		n++;
		if (tablesInFile)
			s = symbolEntryAt(n);
		else
			s++;
	} while (n < end);
	return 0;
}

/* the name of symbol NUMBER */
char * far pascal routineNameOf(int number, int unused)
{
	return number ? fullNameOfNumber(number) : noText;
}

/* the same, with its unit and a dot before it */
char * far pascal qualifiedNameWithUnit(int number, int unused)
{
	int unit;

	if (number) {
		if ((unit = moduleWithSymbolNumber(number)) != 0) {
			strcpy(routineText, moduleNameAt(unit));
			strcat(routineText, dotText);
		} else
			routineText[0] = 0;
		strncat(routineText, fullNameOfNumber(number), NAME_SIZE - strlen(routineText) - 1);
		return routineText;
	}
	return noText;
}

/* *NUMBER counts the routines of all units: replaces it by the unit that has this one, and gives the number of the
   unit's first. countRoutinesInUnit() has left the number of routines in the length of each unit's scope */
int far pascal unitWithNumberedRoutine(int *number)
{
	unsigned before;
	scope far *s;
#ifdef BC30
	unsigned n;
#else
	int n;
#endif

	before = 0;
#ifdef BC30
	for (n = 1; n <= headerOfSymbols.modules; n++) {
#else
	for (n = 1; countModuleRecords() >= n; n++) {
#endif
		s = scopeRecordAt(n);
		if (s->symbolCount) {
			if (before + s->length < *number)
#ifdef BC30
				before = before + s->length;
#else
				before += s->length;
#endif
			else {
				*number = n;
				return before + 1;
			}
		}
	}
	return 0;
}

int far countUnits(void)
{
	return symbolTable->units;
}

/* lines of the source that have code, in the whole program */
int far lineCount(void)
{
	return headerOfSymbols.lines;
}

#ifdef TDW
#include "MODLINES.C"
#include "FINDNAME.C"
#include "BLOCKS.C"
#endif

#ifdef BC30
/* the number of the symbol that is routine NUMBER of MODULE. It goes on from the one that was asked for last. The first symbol
   counts as routine 1 even when it is none */
int far routineOfModule(int module, unsigned number)
{
	int further;

	if (module != lastModule || !lastRoutine) {
		lastRoutineCount = 1;
		lastRoutine = nextFunctionInAModule(1, lastModule = module, 1);
	}
	if ((further = number - lastRoutineCount) > 0)
		while (further--) {
			lastRoutineCount++;
			lastRoutine = nextFunctionInAModule(lastRoutine, module, 0);
		}
	else if (further < 0)
		if (-further < number >> 1)
			while (further++) {
				lastRoutineCount--;
				lastRoutine = precedingInAModule(lastRoutine, module);
			}
		else {
			lastRoutineCount = 1;
			lastRoutine = nextFunctionInAModule(1, module, 1);
			return routineOfModule(module, number);
		}
	return lastRoutine;
}

/* the same for routine NUMBER of the global symbols: its place in the order of names */
int far globalRoutine(unsigned number)
{
	int further;

	if (!lastGlobal) {
		lastGlobalCount = 1;
		lastGlobal = nextRoutineInTheNameOrder(1, 1);
	}
	if ((further = number - lastGlobalCount) > 0)
		while (further--) {
			lastGlobalCount++;
			lastGlobal = nextRoutineInTheNameOrder(lastGlobal, 0);
		}
	else if (further < 0)
		if (-further < number >> 1)
			while (further++) {
				lastGlobalCount--;
				lastGlobal = previousGlobalByName(lastGlobal, 0);
			}
		else {
			lastGlobal = 0;
			return globalRoutine(number);
		}
	return lastGlobal;
}
#endif
