/* tprof: ovr087 */
/* opts: -mm -O -d -Y -Z */
/* tprof bc30: ovr096 */
/* AREAS.C: the list of areas. It is kept in the order of addresses, with areasByName beside it for the order of names; both
   searches are binary. createAreas() with a whole program or module puts new areas at the end instead, and sortAreas() is
   called when all are there.

   The counters are another array, so that an area can move without its counts. While validCounters is COUNTERS_IN_STEP or
   COUNTERS_MATCHED each area has the number of its counter; COUNTERS_OLD makes assignCounters() look for them again */
#include "AREALIST.H"
#include "AREAS.H"
#include "COLLECT.H"
#include "CONFIG.H"
#include "MENUS.H"
#include "MESSAGES.H"
#include "ROUTINES.H"
#include "SCREEN.H"
#include "TIMES.H"
#include "VALUETXT.H"
#include "WINDOWS.H"

/* the records for the callers of an area in a file .tfs, from AR_CALLERS to AR_CALLERS_END. MAINCMDS.C writes those before
   them */
#define AR_DEPTH	0x2009		/* a byte: how many areas follow. The next two and this are for each chain */
#define AR_CALLS	0x200A		/* a long */
#define AR_CALLER	0x200B		/* a word: the number of an area, from 1 */
#define AR_CALLERS_END	0x200C		/* empty */

#ifndef BC30				/* there they are in AREALIST.C */
/* the header says what these are */
char alwaysNoteCallers;
char validCounters;
char defaultCallers;
int far *areasByName;
char unusedInAreas;			/* nothing in the program names it */
char areasUnordered;
int maxAreas;
int areaTotal;
#endif

/* the order of names: global symbols, then module by module: symbols, lines, and areas without a name */
int far pascal compareTwoNames(area far *a, area far *b)
{
#ifdef BC30
	register int kind, kindB;
	char nameA[NAME_SIZE + 1], nameB[NAME_SIZE + 1];
	int d;
#else
	int kindB;
	char nameA[NAME_SIZE + 1], nameB[NAME_SIZE + 1];
	int d, kind;
#endif

	kind = a->kind;
	kindB = b->kind;
	if (kind != kindB) {
		if (kind == NAME_GLOBAL)
			return -1;
		if (kindB == NAME_GLOBAL)
			return 1;
	}
	if (kind != NAME_GLOBAL) {
		if ((d = a->module - b->module) != 0)
			return d;
	}
	if ((d = kind - kindB) != 0)
		return d;
	if (kind == NAME_GLOBAL || kind == NAME_IN_MODULE) {
		nameText(a->name, nameA);
		nameText(b->name, nameB);
		return strcmp(nameA, nameB);
	}
	if (kind == NAME_LINE) {
		if ((d = a->file - b->file) == 0)
			return a->name - b->name;
	} else
		return compareFarAddresses(&a->at, &b->at);
	return d;
}

/* for findSorted() in areasByName. lastProbe is kept, in case nameText() changes it */
int far pascal compareWithNumbered(area *a, int far *number)
{
	int order;
	void far *probe;

	probe = lastProbe;
	order = compareTwoNames(a, &areasByAddress[*number]);
	lastProbe = probe;
	return order;
}

/* the entry of areasByName for an area with the name of A, or 0 with lastProbe near the place where it belongs */
int far * far pascal lookUpByName(area far *a)
{
	area key;

	key = *a;
	return findSorted(&key, (char far *)areasByName, orderedCount, sizeof(int), (comparison)compareWithNumbered);
}

int far compareAreasByNumbers(int far *a, int far *b)
{
	return compareTwoNames(&areasByAddress[*a], &areasByAddress[*b]);
}

static void near pascal sortNames(void)
{
	int far *p;
	int n;

	n = 0;
	for (p = areasByName; p < areasByName + areaTotal; p++)
		*p = n++;
	farQuickSort(areasByName, areaTotal, sizeof(int), (farComparison)compareAreasByNumbers);
}

int far compareAreaAddresses(area far *a, area far *b)
{
	return compareFarAddresses(&a->at, &b->at);
}

/* after areas have been added at the end: puts all in order and finds how long they are */
void far sortAreas(void)
{
	area far *a;
	area far *next;
	address behind;
	int n;

	if (areasUnordered == 0)
		return;
	a = areasByAddress;
	setState(STATE_WAIT);
	farQuickSort(areasByAddress, areaTotal, sizeof(area), (farComparison)compareAreaAddresses);
	for (n = 1; n < areaTotal; n++, a++)
		a->length = distance(&a->at, &(a + 1)->at);
	if (areaTotal > 0) {
		next = 0;
		behind = a->at;
		behind.offset++;
		if ((a->length = lengthOfArea(&next, &behind)) != TO_THE_END)
			a->length++;
	}
	sortNames();
	orderedCount = areaTotal;
	areasUnordered = 0;
}

int far compareCounters(counter far *a, counter far *b)
{
	return compareFarAddresses(&a->at, &b->at);
}

int far pascal compareToCounters(address *at, counter far *c)
{
	return compareFarAddresses(at, &c->at);
}

#ifdef BC30
void far forEachWindowProcedure(void (far *visit)(area far *a))
{
	area far *a;
	int n;

	a = areasByAddress;
	for (n = 0; n < areaTotal; n++, a++)
		if (a->options.isWindowProcedure != 0)
			visit(a);
}
#endif

/* finds the counter of each area by its address, and gives a new one to those that have none.
   bug (read, not run): the counters of areas that are gone stay among the first ones, but countedAreas becomes areaTotal, so
   the last ones are not sorted or found the next time */
void far assignCounters(void)
{
	int n;
	area far *a;
	counter far *c;
	address at;
	int last;

	if (validCounters != COUNTERS_OLD)
		return;
	last = countedAreas;
	a = areasByAddress;
	farQuickSort(runCounters + 1, countedAreas, sizeof(counter), (farComparison)compareCounters);
	for (n = 0; n < areaTotal; n++, a++) {
		at = a->at;
		if ((c = findSorted(&at, (char far *)(runCounters + 1), countedAreas, sizeof(counter), (comparison)compareToCounters)) != 0)
			a->counter = c - runCounters;
		else {
			last++;
			farMemset(&runCounters[last], 0, sizeof(counter));
			runCounters[last].at = a->at;
			a->counter = last;
		}
	}
	validCounters = COUNTERS_MATCHED;
	countedAreas = areaTotal;
}

area far * far pascal areaByName(int number)
{
	sortAreas();
	return &areasByAddress[areasByName[number]];
}

area far * far pascal areaAtPlace(int number)
{
	sortAreas();
	return &areasByAddress[number];
}

/* OPTION: OPTION_ */
static void near pascal setAreaOption(area far *a, char option, char value)
{
	switch (option) {
	case OPTION_TIMING:
		a->options.timing = value;
		break;
	case OPTION_CALLERS:
		alwaysNoteCallers = 0;
		wantedKinds.callers = anyCallersNoted = 1;
		defaultCallers = a->options.callers = value;
		break;
	case OPTION_ACTION:
		a->options.action = value;
		break;
#ifdef BC30
	case OPTION_WINDOW_PROCEDURE:
		a->options.isWindowProcedure = value;
		break;
#endif
	}
}

/* WHICH: AREAS_, but nothing happens for AREAS_LINES and AREAS_ROUTINE_LINES */
void far pascal setAreaOptions(char which, address *at, char option, char value)
{
	area far *a;
	int module;
	int n;

	switch (which) {
	case AREAS_ALL:
		for (n = 0; n < areaTotal; n++) {
			a = &areasByAddress[n];
			setAreaOption(a, option, value);
		}
		if (option == OPTION_CALLERS)
			alwaysNoteCallers = 1;
		break;
	case AREAS_ROUTINE:
	case AREAS_LINE:
	case AREAS_ADDRESS:
		if ((a = findArea(at)) != 0)
			setAreaOption(a, option, value);
		break;
	case AREAS_MODULE:
		if ((module = at->offset) != 0)
			for (n = 0; n < areaTotal; n++) {
				a = &areasByAddress[n];
				if (a->module == module)
					setAreaOption(a, option, value);
			}
		break;
	}
}

/* adds the area that begins at AT: at its place, or at the end while areasUnordered. KIND NAME_ANY or NAME 0: nameOrLineFor()
   finds what it is. MODULE 0: it is looked up. For NAME_LINE, NAME is the line */
static void near pascal insertArea(address *at, int returns, int module, int kind, int name, int file)
{
	area far *next;
	unsigned length;
	int number;
#ifdef BC30
	int far *p;
	int far *entry;
#else
	int n;
	int far *p;
	int far *entry;
#endif
	area new;
	int place;

	next = 0;
	length = 0;
	setmem(&new, sizeof(area), 0);
	new.at = *at;
	if (kind == NAME_ANY || name == 0)
		new.kind = nameOrLineFor(at, &new.name, &new.file, kind);
	else {
		new.kind = kind;
		new.name = name;
		new.file = file;
	}
	new.module = module == 0 ? moduleNumber(at) : module;
	if (!areasUnordered) {
#ifdef BC30
		register int n;

#endif
		place = areaTotal;
		length = lengthOfArea(&next, at);
		if (areaTotal) {
			lookUpByName(&new);
			entry = lastProbe;
			if (compareWithNumbered(&new, entry) > 0)
				entry++;
			place = entry - areasByName;
		}
		farMemmove(areasByName + place + 1, areasByName + place, (areaTotal - place) * sizeof(int));
		number = areasByName[place] = next ? next - areasByAddress : areaTotal;
		p = areasByName;
		for (n = 0; n <= areaTotal; n++, p++)		/* the areas behind it get other numbers */
			if (n != place && *p >= number)
				++*p;
		orderedCount++;
	}
	if (!next)
		next = &areasByAddress[areaTotal];
	else
		farMemmove(next + 1, next, (areaTotal - (next - areasByAddress)) * sizeof(area));
	if (validCounters == COUNTERS_IN_STEP) {
		new.counter = areaTotal + 1;
		farMemset(runCounters + areaTotal + 1, 0, sizeof(counter));
		(runCounters + areaTotal + 1)->at = *at;
		countedAreas++;
	} else
		validCounters = COUNTERS_OLD;
	*next = new;
	next->length = length;
	next->options.returns = returns;
	if (alwaysNoteCallers)
		next->options.callers = defaultCallers;
	areaTotal++;
}

/* whether there is no room for another area. Says so */
static int far noRoom(void)
{
	if (areaTotal == maxAreas) {
		if (!programShown) {
			redrawOrShow();
			showMessage(&errors[TOO_MANY_AREAS]);
		}
		return 1;
	}
	return 0;
}

/* the next nested function of a unit: the offset where its scope begins. *NUMBER is the scope before it, and then its own, or
   0. A nested scope is one whose parent is among the scopes from FIRST up to END of this segment */
static unsigned near pascal nextNestedFunction(unsigned *number, unsigned first, unsigned end, int *name)
{
	scope far *s;
	unsigned offset;

	for (s = scopeRecordAt(++*number); *number < end; ) {
		if (s->function && s->parent >= first && s->parent < end) {
			offset = s->offset;
			*name = symbolEntryAt(s->function)->name;
			return offset;
		}
		++*number;
		s = tablesInFile ? scopeRecordAt(*number) : s + 1;
	}
	return *number = 0;
}

/* WHICH: AREAS_. FILE and LINE are for AREAS_LINE and AREAS_ADDRESS. 0: there was no room for all.
   bug (read, not run): while tablesInFile, the loops over the global symbols read symbol n again instead of the next one, as
   those in ROUTCNT.C do */
int far pascal createAreas(char which, address *at, int file, int line)
{
	area far *a;
	address where;
	int last;
	int kind;
	int module;
	int modules;
	symbol far *s;
	int n, unit;

	switch (which) {
	case AREAS_ALL:
		modules = countModuleRecords();
		if (areaTotal) {			/* only lines and addresses stay */
			validCounters = COUNTERS_OLD;
			a = &areasByAddress[areaTotal] - 1;
			for (n = areaTotal; n > 0; n--, a--)
				if (a->options.returns != RETURNS_NEVER)
					dropArea(a);
		}
		areasUnordered = 1;
		last = numberOfGlobalNames();
		s = symbolEntryAt(1);
		for (n = 1; n <= last; n++) {
			int page;

			page = holdPageOrMark();
			if (routineAddress(s, &where)) {
				if (noRoom())
					return 0;
				insertArea(&where, RETURNS_UNKNOWN, *(globalModules + n - 1), NAME_GLOBAL, s->name, 0);
			}
			switchToPage(page);
			s = tablesInFile ? symbolEntryAt(n) : s + 1;
		}
		farQuickSort(areasByAddress, areaTotal, sizeof(area), (farComparison)compareAreaAddresses);
		orderedCount = areaTotal;
		if (symbolTable->units)
			for (unit = 1; unit <= modules; unit++) {
				last = unitSymbolCount(unit);
				for (n = 1; n <= last; n++) {
					s = localSymbolInUnit(n, unit);
					if (routineAddress(s, &where)) {
						if (noRoom())
							return 0;
						insertArea(&where, RETURNS_UNKNOWN, unit, NAME_IN_MODULE, s->name, 0);
					}
				}
			}
		for (unit = 1; unit <= modules; unit++) {
			last = symbolsInModule(unit);
			for (n = 1; n <= last; n++) {
				s = symbolInModule(n, unit);
				if (routineAddress(s, &where) && !findArea(&where)) {
					if (noRoom())
						return 0;
					insertArea(&where, RETURNS_UNKNOWN, unit, NAME_IN_MODULE, s->name, 0);
				}
			}
		}
		sortAreas();
		break;
	case AREAS_MODULE:
		if ((module = at->offset) == 0)
			break;
		last = numberOfGlobalNames();
		s = symbolEntryAt(1);
		for (n = 1; n <= last; n++) {
			if (*(globalModules + n - 1) == module) {
				int page;

				page = holdPageOrMark();
				if (routineAddress(s, &where) && !findArea(&where)) {
					if (noRoom())
						return 0;
					insertArea(&where, RETURNS_UNKNOWN, module, NAME_GLOBAL, s->name, 0);
				}
				switchToPage(page);
			}
			s = tablesInFile ? symbolEntryAt(n) : s + 1;
		}
		if (symbolTable->units) {
			last = unitSymbolCount(module);
			for (n = 1; n <= last; n++) {
				s = localSymbolInUnit(n, module);
				if (routineAddress(s, &where)) {
					if (noRoom())
						return 0;
					insertArea(&where, RETURNS_UNKNOWN, module, NAME_IN_MODULE, s->name, 0);
				}
			}
		}
		last = symbolsInModule(module);
		for (n = 1; n <= last; n++) {
			s = symbolInModule(n, module);
			if (routineAddress(s, &where) && !findArea(&where)) {
				if (noRoom())
					return 0;
				insertArea(&where, RETURNS_UNKNOWN, module, NAME_IN_MODULE, s->name, 0);
			}
		}
		if (symbolTable->units) {
			unsigned first, number, end;
			int name;
			segmentRecord far *segment;

			segment = codeSegmentNumber(module);		/* each unit has one segment */
			where.segment = segment->segment;
			if ((first = number = segment->scopes) != 0) {
				end = segment->scopes + segment->scopeCount;
				number--;
				for (;;) {
					where.offset = nextNestedFunction(&number, first, end, &name);
#ifdef BC30
					if (number) {
						if (noRoom())
							return 0;
						insertArea(&where, RETURNS_UNKNOWN, module, NAME_IN_MODULE, 0, 0);
					} else
						break;
#else
					if (!number)
						break;
					if (noRoom())
						return 0;
					insertArea(&where, RETURNS_UNKNOWN, module, NAME_IN_MODULE, 0, 0);
#endif
				}
			}
		}
		break;
	case AREAS_ROUTINE: {
		char text[NAME_SIZE + 1];

		if ((kind = nameAddress(at, text, NAME_ANY)) != 0 && kind != NAME_LINE && kind) {		/* match: the first test is there twice */
			if (findArea(at))
				break;
			if (noRoom())
				return 0;
			insertArea(at, RETURNS_UNKNOWN, 0, kind, 0, 0);
		}
		break;
	}
	case AREAS_LINES:
		areasUnordered = 1;
		return everyLineOfModule(at->offset, 1);
	case AREAS_ROUTINE_LINES:
		return routineLines(at, 1);
	case AREAS_LINE:
	case AREAS_ADDRESS: {
		area far *before;

		before = areaAround(at);
		if (!before || compareFarAddresses(&before->at, at)) {
			if (noRoom())
				return 0;
			if (before)
				before->length = distance(&before->at, at);
			insertArea(at, RETURNS_NEVER, 0, which == AREAS_LINE ? NAME_LINE : 0, line, file);
		}
		break;
	}
	}
	return 1;
}

/* before the line A is removed: the area before it gets its length, if that lasted until A */
static void near pascal giveLengthBack(area far *a)
{
	area far *before;

	if (a == areasByAddress)
		return;
	before = a - 1;
	if (a->options.returns == RETURNS_NEVER && before->at.segment == a->at.segment
		&& before->at.offset + before->length >= a->at.offset)
		if (a->length == TO_THE_END)
			before->length = TO_THE_END;
		else
			before->length += a->length;
}

/* bug (read, not run): when it was the only area, countedAreas stays 1 */
void far pascal dropArea(area far *a)
{
	int spot = --areaTotal;		/* match: with an initial value it goes through AX in 3.0 */
	int number;
	int far *entry;
	int far *p;
	area old;
	int n;
	unsigned itsCounter;

	if (--orderedCount != spot)
		areasUnordered = 1;
	if (!areaTotal)
		return;
	old = *a;
	itsCounter = a->counter;
	lookUpByName(a);
	entry = lastProbe;
	if (compareWithNumbered(&old, entry) > 0)
		entry++;
	spot = entry - areasByName;
	farMemmove(areasByName + spot, areasByName + spot + 1, (areaTotal - spot) * sizeof(int));
	number = a - areasByAddress;
	p = areasByName;
	for (n = 0; n < areaTotal; n++, p++)
		if (*p > number)
			--*p;
	farMemmove(a, a + 1, (areaTotal - (a - areasByAddress)) * sizeof(area));
	if (validCounters == COUNTERS_OLD)
		return;
	for (n = 0, a = areasByAddress; n < areaTotal; n++, a++)
		if (a->counter > itsCounter)
			a->counter--;
	if (validCounters == COUNTERS_MATCHED && itsCounter != countedAreas)
		farMemmove(&runCounters[itsCounter], &runCounters[itsCounter] + 1, (countedAreas - itsCounter) * sizeof(counter));
	countedAreas--;
}

/* WHICH: AREAS_ */
void far pascal discardTheAreas(char which, address *at)
{
	area far *a;
	int module;
	int n;

	switch (which) {
	case AREAS_ALL:
		anyCallersNoted = 0;
		forgetAreas();
		break;
	case AREAS_ROUTINE:
	case AREAS_LINE:
	case AREAS_ADDRESS:
		if ((a = findArea(at)) != 0) {
			giveLengthBack(a);
			dropArea(a);
		}
		break;
	case AREAS_LINES:
		everyLineOfModule(at->offset, 0);
		break;
	case AREAS_ROUTINE_LINES:
		routineLines(at, 0);
		break;
	case AREAS_MODULE:
		module = at->offset;
		for (n = 0; n < areaTotal; n++) {
			a = &areasByAddress[n];
			if (a->module == module && (a->kind == NAME_GLOBAL || a->kind == NAME_IN_MODULE)) {
				giveLengthBack(a);
				dropArea(a);
				n--;
			}
		}
	}
}

/* adds an area for each line of the routine that AT is in, or removes them. AT is moved. 0: there was no room for all */
int far pascal routineLines(address *at, int add)
{
	sourcePlace where;
	unsigned before, end;
	int ok;

	ok = 1;
	if (!backToRoutine(at))
		return 1;
	if (PLACE_OF(at, &where) < 0)
		where.line = -where.line;
	before = at->offset;
	if (add)
		ok = createAreas(AREAS_ROUTINE, at, where.file, where.line);
	else
		discardTheAreas(AREAS_ROUTINE, at);
	end = lengthOfCode(at);
	if (end != TO_THE_END && (!add || ok)) {
		end += before;
		for (;;) {
			do {
				where.line++;
				if (!POSITION_OF(at, &where))
					at->offset = end;
			} while (at->offset == before);
			before = at->offset;
			if (before < end) {
				if (add)
					ok = createAreas(AREAS_LINE, at, where.file, where.line);
				else
					discardTheAreas(AREAS_LINE, at);
				if (add && !ok)
					break;
			} else
				break;
		}
	}
	return !add || ok;
}

/* what was counted for an area */
void far pascal readCountsOfArea(long *calls, long *time, long *longest, long *longestCall, int ofArea)
{
	ofArea = areasByAddress[ofArea].counter;
	*calls = runCounters[ofArea].calls;
	*time = runCounters[ofArea].time;
	*longest = runCounters[ofArea].longest;
	*longestCall = runCounters[ofArea].longestCall;
}

void far pascal setCounterOfArea(long calls, long time, long longest, long longestCall, int ofArea)
{
	ofArea = areasByAddress[ofArea].counter;
	runCounters[ofArea].calls = calls;
	runCounters[ofArea].time = time;
	runCounters[ofArea].longest = longest;
	runCounters[ofArea].longestCall = longestCall;
}

/* writes the callers of an area, for readCallersOf().
   bug (read, not run): for a chain of depth 0 the record AR_CALLER has whatever was in number */
int far pascal saveCallersOf(int file, int ofArea)	/* match: it gives back what the last writeRecordToFile() gave */
{
	char depth, n;
	int number;
	callerRecord *c;

	c = runCounters[areasByAddress[ofArea].counter].callers;
	if (c) {
		writeRecordToFile(file, AR_CALLERS, 0, 0);
		while (c) {
			depth = c->depth;
			writeRecordToFile(file, AR_DEPTH, 1, &depth);
			writeRecordToFile(file, AR_CALLS, sizeof(long), &c->calls);
			if (depth > 0)
				for (n = 0; n < depth; n++) {
					number = areaNumber(c->from[n]);
					writeRecordToFile(file, AR_CALLER, sizeof(int), &number);
				}
			else
				writeRecordToFile(file, AR_CALLER, sizeof(int), &number);
			c = c->next;
		}
		writeRecordToFile(file, AR_CALLERS_END, 0, 0);
	} else
		writeRecordToFile(file, AR_NO_CALLERS, 0, 0);
}

/* reads what saveCallersOf() has written behind AR_CALLERS.
   bug (read, not run): a caller whose number was saved as 0 becomes an area before the first one */
void far pascal readCallersOf(int file, int ofArea)
{
	int id;
	int length;
	int used;
	int failed, done;
	long calls;
	callerRecord *last;
	callerRecord *c;
	char n, depth;
	int number;

	failed = 0;
	done = 0;
	last = 0;
	id = readHeader(file, &length);
	while (!failed && !done) {
		switch (id) {
		case AR_DEPTH:
			readRecordFromFile(file, used = smaller(length, 1), &depth);
			break;
		case AR_CALLS:
			readRecordFromFile(file, used = smaller(length, sizeof(long)), &calls);
			break;
		case AR_CALLERS_END:
			done = 1;
			used = 0;
			break;
		case AR_CALLER:
			break;
		default:
			failed = 1;
			used = 0;
			break;
		}
		if (id == AR_CALLER) {
			if ((c = newPath(CALLER_SIZE(depth))) != 0) {
				if (last)
					last->next = c;
				else
					runCounters[areasByAddress[ofArea].counter].callers = c;
				last = c;
				c->calls = calls;
				if ((c->depth = depth) != 0) {
					for (n = 0; n < depth && !failed && !done; n++) {
						readRecordFromFile(file, used = smaller(length, sizeof(int)), &number);
						if (!skipRecord(file, length - used))
							failed = 1;
						c->from[n] = &areasByAddress[number] - 1;
						if ((id = readHeader(file, &length)) == AR_CALLERS_END)
							done = 1;
					}
					continue;
				}
				used = 0;
			}
		}
		if (!skipRecord(file, length - used))
			failed = 1;
		else if (!failed && !done)
			id = readHeader(file, &length);
	}
}
