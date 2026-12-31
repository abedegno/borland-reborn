/* tprof: ovr097 */
/* opts: -mm -O -d -Y -Z */
/* tprof bc30: ovr105 */
/* ROUTCNT.C: what is counted once when a program was loaded: its routines, for the largest number of areas that are allowed, and
   the module of each global symbol */
#ifdef BC30
int foundMember;			/* the number of the last member found by FINDNAME.C, or 0. match: in front of the headers, for the last place */
#endif
#include "AREALIST.H"
#include "ROUTINES.H"

#define FEWEST_AREAS	20
#define FEW_LINES	200		/* a program with fewer has room for an area of each */

int routineCount;
int routineGlobals;
unsigned far *globalModules;
#ifdef BC30
int *routinesOfModules;			/* how many each module has */
int parserTypes[1];			/* stands for the array of types that the debugger makes itself, for typeNumbered() of
					   SYMRECS.C. The profiler makes none, and there are only two bytes. That it is an
					   int is a guess */
address endOfCode;
int lastModule, lastRoutine, lastRoutineCount;
int lastGlobal, lastGlobalCount;
list *shownGlobals;
char routineText[NAME_SIZE];		/* of ROUTINES.C. One file has all of these in 3.0: they follow each other without the byte that TLINK
					   puts between two files at an odd address. That it is this file is a guess */
#endif

/* bug (read, not run): in all four loops, while tablesInFile, symbol n is read again instead of the next one, since n goes
   up only after that. The first symbol counts twice and the last one never */

static void near pascal countGlobalRoutines(void)
{
	int n, last;
	symbol far *s;

	last = symbolTable->globalCount;
	s = symbolEntryAt(1);
	routineGlobals = 0;
	for (n = 1; n <= last; n++) {
		if (isRoutine(s))
			routineGlobals++;
		if (tablesInFile)
			s = symbolEntryAt(n);
		else
			s++;
	}
}

int far pascal routinesInModule(int module)
{
	int end;
	moduleRecord m;
	int n, count;
	symbol far *s;

	m = *moduleRecordAt(module);
	end = m.symbolCount;
	count = 0;
	s = symbolEntryAt(n = m.symbols);
	end += n;
	for (; n < end; n++) {
		if (isRoutine(s))
			count++;
		if (tablesInFile)
			s = symbolEntryAt(n);
		else
			s++;
	}
	return count;
}

/* leaves the number in the length of the unit's scope, which has no other use: unitWithNumberedRoutine() needs it */
int far pascal countRoutinesInUnit(int unit)
{
	int end;
	scope u;
	int n, count;
	symbol far *s;

	u = *scopeRecordAt(unit);
	end = u.symbolCount;
	count = 0;
	s = symbolEntryAt(n = u.symbols);
	end += n;
	for (; n < end; n++) {
		if (isRoutine(s))
			count++;
		if (tablesInFile)
			s = symbolEntryAt(n);
		else
			s++;
	}
	return scopeRecordAt(unit)->length = count;
}

void far findProgramEnd(void)
{
	segmentRecord far *s;

	s = codeSegmentNumber(headerOfSymbols.segments);
	endOfCode.segment = SEGMENT_OF(s);
	endOfCode.offset = s->offset + s->length;
}

#ifdef BC30
int far countAllRoutines(void)
{
	int count;
	unsigned n;
	int here;

	countGlobalRoutines();
	count = routineGlobals;
	if (routinesOfModules)
		dispose(routinesOfModules);
#ifdef BC30
	routinesOfModules = newBlock(headerOfSymbols.modules * sizeof(int));	/* every element gets its value below */
#else
	routinesOfModules = newZeroed(headerOfSymbols.modules * sizeof(int));
#endif
	if (symbolTable->units)
		for (n = 1; n <= headerOfSymbols.modules; n++) {
			here = countRoutinesInUnit(n);
			count += here;
			routineGlobals += here;
		}
	for (n = 1; n <= headerOfSymbols.modules; n++) {
		count += here = routinesInModule(n);
		*(routinesOfModules + n - 1) = here;
	}
	return routineCount = count;
}

/* counts them, and allows a number of areas that goes with it */
void far countRoutines(void)
{
	int count;

	count = countAllRoutines();
	if (headerOfSymbols.lines < FEW_LINES)
		count += headerOfSymbols.lines;
	else
		count = larger(FEW_LINES, larger(count * 2 + 10, symbolTable->globalCount * 2));
	setMostAreas(larger(count, FEWEST_AREAS));
	if (isWindows())
		setMostWindowProcedures(larger((unsigned)count / 10, FEWEST_AREAS));
}

/* ROUTINES.C starts to look from the first symbol again */
void far forgetRoutineSearches(void)
{
	lastModule = lastRoutine = lastGlobal = 0;
}
#else
void far countRoutines(void)
{
	int modules, inUnit;
	int n, count;

	modules = countModuleRecords();
	countGlobalRoutines();
	count = routineGlobals;
	if (symbolTable->units)
		for (n = 1; n <= modules; n++) {
			count += inUnit = countRoutinesInUnit(n);
			routineGlobals += inUnit;
		}
	for (n = 1; n <= modules; n++)
		count += routinesInModule(n);
	routineCount = count;
	if (headerOfSymbols.lines < FEW_LINES)
		count += headerOfSymbols.lines;
	else
		count = larger(FEW_LINES, larger(count * 2 + 10, symbolTable->globalCount * 2));
	setMostAreas(larger(count, FEWEST_AREAS));
}
#endif

/* fills globalModules */
void far findModules(void)
{
	unsigned far *to;
	int last;
	symbol far *s;
	address at;
	int n, page;

	to = globalModules;
	last = numberOfGlobalNames();
	s = symbolEntryAt(1);
	for (n = 1; n <= last; n++, to++) {
		if (classOf(s) == SC_STATIC) {
			page = holdPageOrMark();
			symbolPlace(s, &at);
			*to = moduleNumberOfCode(&at);
			switchToPage(page);
		} else
			*to = 0;
		if (tablesInFile)
			s = symbolEntryAt(n);
		else
			s++;
	}
}
