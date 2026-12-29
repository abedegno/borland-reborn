/* tprof: ovr097 */
/* opts: -mm -O -d -Y -Z */
/* ROUTCNT.C: what is counted once when a program was loaded: its routines, for the largest number of areas that are allowed, and
   the module of each global symbol */
#include "AREALIST.H"
#include "ROUTINES.H"

#define FEWEST_AREAS	20
#define FEW_LINES	200		/* so many are added for the lines of the program, or fewer if it has fewer */

int routineCount;
int routineGlobals;
unsigned far *globalModules;

/* bug: in all four loops, while tablesInFile, symbol n is read again instead of the next one, since n goes up only after
   that. The first symbol counts twice and the last one never */

static void near pascal countGlobalRoutines(void)
{
	symbol far *s;
	register int n, last;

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
	symbol far *s;
	moduleRecord m;
	register int n, count;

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
	symbol far *s;
	scope u;
	register int n, count;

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
	endOfCode.segment = s->segment;
	endOfCode.offset = s->offset + s->length;
}

void far countRoutines(void)
{
	int modules, inUnit;
	register int n, count;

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

/* fills globalModules */
void far findModules(void)
{
	unsigned far *to;
	int last;
	symbol far *s;
	address at;
	register int n, page;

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
