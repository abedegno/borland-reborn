/* tprof: ovr087 seg011 */
/* opts: -mm -O -d -Y -Z */
/* tprof bc30: ovr096 seg013 ovr097 */
/* tprofw bc30: seg014_0000 */
/* AREAS.C: the areas that are profiled: finding one, making and changing the list, planting the breakpoints, and the counts of the
   coverage analysis.

   The list is kept in the order of addresses, with areasByName beside it for the order of names; the searches in both are
   binary. createAreas() with a whole program or module puts new areas at the end instead, and sortAreas() is called when all
   are there. While the program runs, areaFrom() has to be quick: it uses a hash table with numbers of areas, which plantAreas()
   fills.

   The counters are another array, so that an area can move without its counts. While validCounters is COUNTERS_IN_STEP or
   COUNTERS_MATCHED each area has the number of its counter; COUNTERS_OLD makes assignCounters() look for them again.

   What the run needs stays in memory in the program for DOS, the rest is in overlays. For Windows it is all one segment, and there
   the functions of the three parts lie between each other, as here */
#include "AREALIST.H"
#include "AREAS.H"
#include "AREAWIN.H"
#include "BREAKS.H"
#include "CLIB.H"
#include "COLLECT.H"
#include "CONFIG.H"
#ifdef BC30
#include "COVERAGE.H"
#endif
#include "LISTS.H"
#ifdef BC30
#include "MAINCMDS.H"
#endif
#include "MEMORY.H"
#include "MENUS.H"
#include "MESSAGES.H"
#ifdef BC30
#include "MSGCOUNT.H"
#endif
#include "OVERLAYS.H"
#include "PROGRAM.H"
#define OLD_ADDRESSTEXT			/* see ROUTINES.H */
#include "ROUTINES.H"
#include "SCREEN.H"
#include "TIMES.H"
#include "VALUETXT.H"
#include "WINDOWS.H"
#ifdef BC30
#include "WINPROG.H"
#endif

/* the records for the callers of an area in a file .tfs, from AR_CALLERS to AR_CALLERS_END. MAINCMDS.C writes those before
   them */
#define AR_DEPTH	0x2009		/* a byte: how many areas follow. The next two and this are for each chain */
#define AR_CALLS	0x200A		/* a long */
#define AR_CALLER	0x200B		/* a word: the number of an area, from 1 */
#define AR_CALLERS_END	0x200C		/* empty */

#ifdef BC30
static int firstFree = 0;		/* the first of the counters that freeMessageCounter() has got back */
#endif
static char actionMarks[] = { '=', 's', 'e', 'd' };	/* by ACTION_ */
#ifndef BC30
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

#ifndef TDW
#pragma codeseg AREAFIND_TEXT "CODE"
#endif

#ifdef BC30
static profile *currentProfile = 0;

int areaTotal;
int orderedCount;
int maxAreas;
int mostWindowProcedures;
counter far *runCounters;
char areaCharacter;
char validCounters;
char unusedInAreas;			/* nothing in the program names it */
int countedAreas;
int messageCounters;
area far *areasByAddress;
int far *areasByName;
int far *hashTable;
unsigned hashSize;
unsigned probeSlots;
char areasUnordered;
char alwaysNoteCallers;
char defaultCallers;
char anyCallersNoted;
unsigned char far *blockBytes;
unsigned char far *blockCounts;
unsigned far *blockOrder;
unsigned probeStep;
char canPlant;				/* 0: MOST_PLANTED was reached */
int plantedCount;
#define MOST_PLANTED	500		/* in a Windows program */
#define TOO_MANY_PLANTED 48		/* errors */

int far newAreas(void)
{
	int answer = 0;
	long size;

	if (blockTotal == 0 && profileMode == MODE_COVERAGE) {
		profileMode = MODE_ACTIVE;
		offerForMode();
	}
	if (profileMode == MODE_COVERAGE) {
		blockBytes = newFarBlock(blockTotal + 1);
		blockOrder = newFarBlock((blockTotal + 1) * sizeof(int));
		size = ((long)blockTotal + 1) * countBits / 8 + 1;
		blockCounts = newFarBlock(size);
		if (blockCounts)
			farMemset(blockCounts, 0, size);
		if (!blockCounts || blockTotal && (!blockBytes || !blockOrder))
			answer = NO_ROOM_FOR_AREAS;
	} else {
		if (!maxAreas)
			countRoutines();
		areasByAddress = newFarBlock((unsigned)(maxAreas * sizeof(area)));
		runCounters = newFarBlock((unsigned)((maxAreas + mostWindowProcedures + 1) * sizeof(counter)));	/* the first is not used */
		firstFree = 0;
		areasByName = newFarBlock((unsigned)(maxAreas * sizeof(int)));
		if (runCounters)
			farMemset(runCounters, 0, (maxAreas + mostWindowProcedures + 1) * sizeof(counter));
		hashSize = maxAreas * 3 / 2 + 15;
		hashTable = newFarBlock((unsigned)(hashSize * sizeof(int)));
		if (!areasByAddress || !areasByName || !runCounters || !hashTable) {
			maxAreas = 0;
			answer = NO_ROOM_FOR_AREAS;
		}
	}
	orderedCount = countedAreas = areaTotal = messageCounters = 0;
	return answer;
}
#else
/* the header says what these are */
unsigned probeSlots;
char areaCharacter;
int orderedCount;
char anyCallersNoted;
int countedAreas;
area far *areasByAddress;
int far *hashTable;
unsigned hashSize;
counter far *runCounters;
unsigned probeStep;

int far newAreas(void)
{
	int answer = 0;

	if (!maxAreas)
		countRoutines();
	areasByAddress = newFarBlock((unsigned)(maxAreas * sizeof(area)));
	runCounters = newFarBlock((unsigned)((maxAreas + 1) * sizeof(counter)));	/* the first is not used */
	areasByName = newFarBlock((unsigned)(maxAreas * sizeof(int)));
	if (runCounters)
		farMemset(runCounters, 0, (maxAreas + 1) * sizeof(counter));
	hashSize = maxAreas * 3 / 2 + 15;
	hashTable = newFarBlock((unsigned)(hashSize * sizeof(int)));
	orderedCount = countedAreas = areaTotal = 0;
	if (!areasByAddress || !areasByName || !runCounters || !hashTable) {
		maxAreas = 0;
		answer = NO_ROOM_FOR_AREAS;
	}
	return answer;
}
#endif

void far clearHash(void)
{
	unsigned size;

	if (hashSize) {
		farMemset(hashTable, 0, hashSize * sizeof(int));
		size = hashSize;
		for (probeSlots = 1; size != 1; size = size >> 1)
			probeSlots = probeSlots << 1;
	}
}

/* where to look when the slot is taken. probeStep runs through all numbers below 4 * probeSlots that leave the rest 1, so
   that the distances from FIRST reach every slot once */
static int near pascal tryNext(unsigned first)
{
	unsigned distance = 0;
	int mask;

	while (!distance || distance >= hashSize) {
		mask = probeSlots * 4 - 1;
		probeStep = probeStep * 5 & mask;
		distance = probeStep >> 2;
	}
	return (distance + first) % hashSize;
}

static int near pascal firstSlot(address *at)
{
	probeStep = 1;
	return (at->offset ^ at->segment) % hashSize;
}

static void near pascal enterArea(address *at, int number)
{
	int slot;

	for (slot = firstSlot(at); hashTable[slot]; slot = tryNext(slot))
		;
	hashTable[slot] = number + 1;
}

area far * far pascal areaFrom(address *at)
{
	int slot;
	int number;

	if (areaTotal)
		for (slot = firstSlot(at); (number = hashTable[slot] - 1) >= 0; slot = tryNext(slot))
			if (*(long *)at == *(long far *)&areasByAddress[number].at)
				return &areasByAddress[number];
	return 0;
}

/* for findSorted() */
static int far pascal compareWithArea(address *at, area far *a)
{
	return compareFarAddresses(at, &a->at);
}

area far * far pascal findArea(address *at)
{
	return findSorted(at, (char far *)areasByAddress, orderedCount, sizeof(area), (comparison)compareWithArea);
}

#ifndef TDW
#pragma codeseg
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

#ifndef TDW
#pragma codeseg AREAFIND_TEXT "CODE"
#endif

void far pascal paddedAreaName(char *to, area far *a)
{
	char name[82];

	addressText(a, name, a->kind);
	sprintf(to, "%-*.*s", nameWidth, nameWidth, name);
}

void far pascal areaName(char *to, area far *a)
{
	addressText(a, to, a->kind);
}

#define OUTSIDE(at, a, end)	(compareFarAddresses(at, &end) >= 0 || compareFarAddresses(at, &(a)->at) < 0)

area far * far pascal areaAround(address *at)
{
	area far *a;
	address end;

	if (!(a = findArea(at))) {
		if ((a = lastProbe) != 0 && !(a->length == TO_THE_END && a->at.offset <= at->offset && a->at.segment == at->segment)) {
			end = a->at;
			end.offset += a->length;
			if (OUTSIDE(at, a, end)) {
				/* findSorted() can have looked last at the one behind AT */
				if (a == areasByAddress)
					a = 0;
				else {
					a--;
					end = a->at;
					end.offset += a->length;
					if (OUTSIDE(at, a, end))
						a = 0;
				}
			}
		}
	}
	return a;
}

#ifndef TDW
#pragma codeseg
#endif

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

#ifdef BC30
/* ---- the coverage analysis: how often each block of the program was reached, and the INT 3 at its beginning.
   A block is a piece of code that runs from its first to its last instruction, whatever happens. The symbol table has where each
   one begins, and its number here is the one that it has there, from 1. A count is one bit, a byte or a word (countBits), as
   large as mostCount needs. When a block was reached that often its INT 3 goes, so that the program is not stopped there again */

#ifndef TDW
#pragma codeseg BLKCOUNT_TEXT
#endif

#define WORD_COUNTS	((unsigned far *)blockCounts)

unsigned far blockCount(unsigned block)
{
	unsigned bits;

	switch (countBits) {
	case 16:
		return WORD_COUNTS[block];
	case 8:
		return blockCounts[block];
	}
	bits = blockCounts[block / 8];
	bits >>= block & 7;
	return bits & 1;
}

int far countBlock(unsigned block)
{
	int bit;

	switch (countBits) {
	case 16:
		return ++WORD_COUNTS[block] == mostCount ? 1 : 0;
	case 8:
		return ++blockCounts[block] == mostCount ? 1 : 0;
	}
	bit = 1;
	bit <<= block & 7;
	blockCounts[block / 8] |= bit;
	return 1;
}

int far isBlockDone(int block)
{
	return blockCount(block) == mostCount ? 1 : 0;
}

int far plantBlock(int block, address *at)
{
	address here;

	if (!isBlockDone(block)) {
		here = *at;
		if (adjustSegment(&here.segment)) {
			blockBytes[block] = readByte(&here);
			if (plantedOne())
				writeByte(&here, INT3);
		}
	}
	return 1;
}

char far byteOfBlock(int block)
{
	return blockBytes[block];
}

void far pascal setByteOfBlock(int block, char c)
{
	blockBytes[block] = c;
}

void far liftBlock(int block, address *at)
{
	address here;

	here = *at;
	if (adjustSegment(&here.segment))
		writeByte(&here, blockBytes[block]);
}

/* the others have no INT 3 any more */
int far liftUnlessDone(int block, address *at)
{
	if (!isBlockDone(block))
		liftBlock(block, at);
	return 1;
}

void far clearBlockCounts(void)
{
	if (profileMode == MODE_COVERAGE && blockCounts)
		farMemset(blockCounts, 0, (long)blockTotal * countBits / 8 + 1);
}

/* the greatest of all counts; 0 when they have only one bit, for which nothing is drawn. So the look at countBits in the loop is
   always in vain */
unsigned far mostHits(void)
{
	unsigned most = 0;
	unsigned block;
	unsigned count;

	if (countBits != 1)
		for (block = 1; block <= blockTotal; block++)
			if (countBits == 1) {
				if (blockCount(block)) {
					most = 1;
					break;
				}
			} else {
				count = countBits == 16 ? WORD_COUNTS[block] : blockCounts[block];
				if (count > most)
					most = count;
			}
	return most;
}
#endif

#ifndef TDW
#pragma codeseg AREAFIND_TEXT "CODE"
#endif

#ifdef BC30
/* for searchTables(), as liftTable(): in the areas of the present symbol table */
static int far plantTable(void *unused)
{
	area far *a = areasByAddress;
	char instruction;
	address at;
	int i;

	if (profileMode == MODE_COVERAGE)
		visitBlocks(plantBlock, 0);
	else {
		if (profileMode == MODE_ACTIVE) {
			clearHash();
			saveProfile();
			for (i = 0; i < areaTotal; i++, a++) {
				at = a->at;
				enterArea(&at, i);
				if (adjustSegment(&at.segment)) {
					instruction = readByte(&at);
					a->instruction = instruction;
					if (plantedOne())
						writeByte(&at, INT3);
				}
			}
			exchangeReturns(PLANT_RETURNS, 0);
		}
		countedAreas = areaTotal;
		if (validCounters == COUNTERS_OLD)
			assignCounters();
		validCounters = COUNTERS_MATCHED;
	}
	return 1;
}

int far plantAreas(void)
{
	canPlant = 1;
	plantedCount = 0;
	searchTables(plantTable, 1, 0);
	return canPlant;
}

int far plantedOne(void)
{
	if (isWindows())
		if (plantedCount++ == MOST_PLANTED) {
			showMessage(&errors[TOO_MANY_PLANTED]);
			canPlant = 0;
		}
	return canPlant;
}
#else
void far plantAreas(void)
{
	int i;
	area far *a = areasByAddress;
	char instruction;
	address at;

	if (profileMode == MODE_ACTIVE) {
		clearHash();
		for (i = 0; i < areaTotal; i++, a++) {
			at = a->at;
			enterArea(&at, i);
			if (adjustSegment(&at.segment)) {
				instruction = readByte(&at);
				a->instruction = instruction;
				writeByte(&at, INT3);
			}
		}
		exchangeReturns(PLANT_RETURNS);
	}
	countedAreas = areaTotal;
	if (validCounters == COUNTERS_OLD)
		assignCounters();
	validCounters = COUNTERS_MATCHED;
}
#endif

void far pascal plantAreasIn(unsigned segment)
{
	int i;
	area far *a = areasByAddress;
	address at;
	char instruction;

	at.segment = segment;
#ifdef BC30
	if (profileMode == MODE_COVERAGE) {
		visitBlocksOfModule(moduleNumber(&at), plantBlock, 0);
		return;
	}
#endif
	adjustSegment(&at.segment);
	for (i = 0; i < areaTotal; i++, a++)
		if (a->at.segment == segment) {
			at.offset = a->at.offset;
			instruction = readByte(&at);
			a->instruction = instruction;
			writeByte(&at, INT3);
		}
}

#ifdef BC30
static int far liftTable(void *unused)
{
	area far *a = areasByAddress;
	address at;
	int i;

	if (profileMode == MODE_COVERAGE)
		visitBlocks(liftUnlessDone, 0);
	else {
		for (i = 0; i < areaTotal; i++, a++) {
			at = a->at;
			if (adjustSegment(&at.segment) && readByte(&at) == (char)INT3)
				writeByte(&at, a->instruction);
		}
		exchangeReturns(LIFT_RETURNS, 0);
	}
	return 1;
}

void far liftAreas(void)
{
	searchTables(liftTable, 1, 0);
}
#else
void far liftAreas(void)
{
	int i;
	area far *a = areasByAddress;
	address at;

	for (i = 0; i < areaTotal; i++, a++) {
		at = a->at;
		if (adjustSegment(&at.segment) && readByte(&at) == (char)INT3)
			writeByte(&at, a->instruction);
	}
	exchangeReturns(LIFT_RETURNS);
}
#endif

void far pascal liftAreasIn(unsigned segment)
{
	int i;
	area far *a = areasByAddress;
	address at;

	at.segment = segment;
	adjustSegment(&at.segment);
#ifdef BC30
	if (profileMode == MODE_COVERAGE) {
		visitBlocksOfModule(moduleNumber(&at), liftUnlessDone, 0);
		return;
	}
#endif
	for (i = 0; i < areaTotal; i++, a++)
		if (a->at.segment == segment) {
			at.offset = a->at.offset;
			if (readByte(&at) == (char)INT3)
				writeByte(&at, a->instruction);
		}
}

/* asks for the area at AT to be added or removed (SA_). ISADDRESS 0: for the area of the routine that AT is in; AT becomes where
   that begins. Nothing is done to the areas yet: the answer is for doTheChanges(). 0: the wish is the last one in the list; 1: an
   earlier wish was taken out of the list instead, so that all have to be carried out anew; -1: there is nothing to do */
int far pascal setArea(address *at, int isAddress, int what)
{
	char changed = 0;
	int kind;
	int toggled = 0;
	int done = 0;
	char name[82];

	if (!isAddress && !backToRoutine(at)) {
		shortBeep();
		return -1;
	}
	if (findArea(at)) {
		if (what == SA_TOGGLE) {
			toggled = 1;
			what = SA_REMOVE;
		} else if (what == SA_ADD)
			return -1;
	} else if (what == SA_TOGGLE)
		what = SA_ADD;
	else if (what == SA_REMOVE)
		return -1;
	if (what != SA_ALWAYS) {
		done = cancelChangeOfArea(at, 0, !what);		/* the opposite wish: CH_REMOVE or CH_ADD */
		if (toggled)
			cancelChangeOfArea(at, 0, CH_ANY);
	}
	if (what == SA_ALWAYS || !done) {
		kind = symbolicAddress(at, name, NAME_ANY);
		requestAreasChange(name, at, kind == NAME_LINE ? AREAS_LINE : kind == 0 ? AREAS_ADDRESS : AREAS_ROUTINE, what);
	}
	if (done > 0)
		changed = 1;
	return changed;
}

area far * far pascal areaNotBefore(address *at)
{
	area far *a;

	if (!(a = findArea(at)))
		a = lastProbe;
	if (a) {
		if (compareFarAddresses(at, &a->at) > 0)
			a++;
		if (&areasByAddress[areaTotal] <= a)
			a = 0;
	}
	return a;
}

#ifndef TDW
#pragma codeseg
#endif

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

#ifndef TDW
#pragma codeseg AREAFIND_TEXT "CODE"
#endif

int far pascal setMostAreas(int most)
{
	int old = maxAreas;

	maxAreas = smaller(most, MOST_AREAS);
	return old != maxAreas ? 1 : 0;
}

#ifdef BC30
int far pascal setMostWindowProcedures(int most)
{
	int old = mostWindowProcedures;

	mostWindowProcedures = smaller(most, MOST_AREAS - maxAreas);
	return old != mostWindowProcedures ? 1 : 0;
}
#endif

int far pascal areaNumber(area far *a)
{
	return a ? a - areasByAddress + 1 : 0;
}

int far pascal placeByName(int far *element)
{
	return element ? element - areasByName : 0;
}

#ifndef TDW
#pragma codeseg
#endif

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

#ifndef TDW
#pragma codeseg AREAFIND_TEXT "CODE"
#endif

void far pascal markOfArea(area far *a)
{
	areaCharacter = actionMarks[a->options.action];
}

int far hasCallers(void)
{
	return anyCallersNoted;
}

void far redrawAreas(void)
{
	changedKind(W_MODULE);
	changedKind(W_CPU);
	changedKind(W_AREAS);
	changedKind(W_PROFILE);
}

void far forgetAreas(void)
{
	BY_VERSION(,messageCounters =) orderedCount = areaTotal = countedAreas = 0;
	validCounters = COUNTERS_IN_STEP;
#ifdef BC30
	forgetMessages();
#endif
}

void far emptyAreas(void)
{
	orderedCount = areaTotal = 0;
	if (validCounters == COUNTERS_MATCHED)
		validCounters = COUNTERS_OLD;
#ifdef BC30
	else if (validCounters == COUNTERS_IN_STEP)
		countedAreas = 0;
#endif
}

#ifdef BC30
#ifndef TDW
#pragma codeseg BLKCOUNT_TEXT
#endif

/* 1 when one of the LENGTH bytes from AT on begins a block that was never reached */
int far pascal hasUnreachedBlock(address *at, unsigned length)
{
	address here;
	unsigned end;
	int block;

	if (length) {
		here = *at;
		end = here.offset + length;
		for (;;) {
			block = blockAt(&here, 1);
			if (!block || here.offset >= end)
				break;
			if (!blockCount(block))
				return 1;
			here.offset++;
		}
	}
	return 0;
}

/* ---- the blocks by their counts */

/* writes the numbers of the COUNT blocks behind FIRST into blockOrder. countShownBlocks() does that for one module after the other.
   bugs (read, not run): each of them begins at the start of blockOrder, over the last one, so that with several modules the window
   shows only some of the blocks in this order; and there is one number too many */
void far numberBlocks(int first, int count)
{
	unsigned far *to = blockOrder;
	unsigned n;

	count = first + count + 1;
	for (n = first + 1; n <= count; n++, to++)
		*to = n;
}

/* for farQuickSort(): the one that was reached most often comes first */
int far compareBlockCounts(unsigned far *a, unsigned far *b)
{
	return blockCount(*b) - blockCount(*a);
}

/* sorts the first COUNT blocks of blockOrder, unless none was reached yet */
void far sortBlocks(int count)
{
	int left;
	char far *p;

	left = (long)blockTotal * countBits / 8 + 1;
	p = blockCounts;
	while (left-- && !*p++)
		;
	if (left != -1)
		farQuickSort(blockOrder, count, sizeof(unsigned), (farComparison)compareBlockCounts);
}

unsigned far blockInOrder(int place)
{
	return *(blockOrder + place - 1);
}

#ifndef TDW
#pragma codeseg AREAFIND_TEXT "CODE"
#endif

int far pascal saveBlockCounts(int file)
{
	char c;
	unsigned char far *p = blockCounts;
	int n;
	int ok;

	n = ((long)blockTotal * countBits + 1) / 8 + 1;
	ok = 1;
	writeRecordToFile(file, AR_BLOCK_COUNTS, 0, 0);
	if (n) {
		while (n--) {
			c = *p++;
			if ((ok = writeRecordToFile(file, AR_BLOCK_COUNTS, 1, &c)) == 0)
				break;
		}
		if (ok)
			writeRecordToFile(file, AR_BLOCK_COUNTS, 0, 0);
	}
	return ok;
}

void far pascal readBlockCounts(int file)
{
	int id;
	int length;
	int failed, done;
	unsigned char far *p;
	char c;

	failed = 0;
	done = 0;
	p = blockCounts;
	id = readHeader(file, &length);
	while (!failed && !done) {
		if (id == AR_BLOCK_COUNTS) {
			if (length == 0)
				done = 1;
			else {
				readRecordFromFile(file, 1, &c);
				*p++ = c;
			}
		} else
			failed = 1;
		if (!failed && !done)
			id = readHeader(file, &length);
	}
}

void far areasMoved(int segment, int number, int back)
{
	area far *a = areasByAddress;
	segmentMove move;
	unsigned i;

	if (back) {
		move.from = number;
		move.to = segment;
	} else {
		move.from = segment;
		move.to = number;
	}
	for (i = 0; i < areaTotal; i++, a++)
		if (a->at.segment == move.from) {
			a->at.segment = move.to;
			runCounters[a->counter].at.segment = move.to;
		}
	moveMessageAreas(&move);
	exchangeReturns(MOVE_RETURNS, &move);
}

/* those that are given back form a list */
#define NEXT_FREE(number)	(*(int far *)&runCounters[number].timeBefore)

int far newMessageCounter(void)
{
	if (firstFree) {
		int number;

		firstFree = NEXT_FREE(number = firstFree);
		return number;
	}
	if (messageCounters == mostWindowProcedures)
		return 0;
	return maxAreas + mostWindowProcedures - 1 - messageCounters++;
}

void far freeMessageCounter(int number)
{
	NEXT_FREE(number) = firstFree;
	firstFree = number;
}

void far saveProfile(void)
{
	profile *p = currentProfile;

	if (p) {
		p->areaTotal = areaTotal;
		p->messageCounters = messageCounters;
		p->orderedCount = orderedCount;
		p->runCounters = runCounters;
		p->firstFree = firstFree;
		p->areasByAddress = areasByAddress;
		p->areasByName = areasByName;
		p->hashTable = hashTable;
		p->hashSize = hashSize;
		p->probeSlots = probeSlots;
		p->countedAreas = countedAreas;
		p->blockBytes = blockBytes;
		p->blockCounts = blockCounts;
		p->blockOrder = blockOrder;
		p->messageAreas = *messageListOf();
	}
}

profile * far newProfile(void)
{
	profile *p;

	p = currentProfile = newZeroed(sizeof(profile));
	saveProfile();
	return p;
}

void far useProfile(profile *p)
{
	currentProfile = p;
	if (p) {
		areaTotal = p->areaTotal;
		messageCounters = p->messageCounters;
		orderedCount = p->orderedCount;
		runCounters = p->runCounters;
		firstFree = p->firstFree;
		areasByAddress = p->areasByAddress;
		areasByName = p->areasByName;
		hashTable = p->hashTable;
		hashSize = p->hashSize;
		probeSlots = p->probeSlots;
		countedAreas = p->countedAreas;
		blockBytes = p->blockBytes;
		blockCounts = p->blockCounts;
		blockOrder = p->blockOrder;
		*messageListOf() = p->messageAreas;
	}
}
#endif
