/* tprof: seg011 */
/* opts: -mm -O -d -Y -Z */
/* tprof bc30: seg013 */
/* AREALIST.C: the list of the areas that are profiled: finding one, planting the breakpoints, and changing the list.

   areasByAddress[] is in the order of the addresses while nothing is changed, and findArea() looks there. While the program
   runs, areaFrom() has to be quick: it uses a hash table with numbers of areas, which plantAreas() fills */
#include "AREALIST.H"
#include "AREAS.H"
#include "AREAWIN.H"
#include "BREAKS.H"
#include "CLIB.H"
#include "COLLECT.H"
#ifdef BC30
#include "COVERAGE.H"
#include "MAINCMDS.H"
#include "MESSAGES.H"
#include "MSGCOUNT.H"
#include "WINPROG.H"
#endif
#include "CONFIG.H"
#include "LISTS.H"
#include "MEMORY.H"
#include "OVERLAYS.H"
#define OLD_ADDRESSTEXT			/* see ROUTINES.H */
#include "ROUTINES.H"
#include "TIMES.H"

#ifdef BC30
static int firstFree = 0;		/* the first of the counters that freeMessageCounter() has got back */
#endif
static char actionMarks[] = { '=', 's', 'e', 'd' };	/* by ACTION_ */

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
	if (hasLinkToWindows())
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

int far pascal saveBlockCounts(int file)
{
	char c;
	unsigned char far *p = blockCounts;
	int n;
	int ok;

	n = ((long)blockTotal * countBits + 1) / 8 + 1;
	ok = 1;
	writeRecordToFile(file, AR_BLOCK_COUNTS, 0, 0);
	if (n)
		while (n--) {
			c = *p++;
			if ((ok = writeRecordToFile(file, AR_BLOCK_COUNTS, 1, &c)) == 0)
				break;
		}
	if (ok)
		writeRecordToFile(file, AR_BLOCK_COUNTS, 0, 0);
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

void far moveAreas(unsigned number, unsigned selector, int unloaded)
{
	area far *a = areasByAddress;
	segmentMove move;
	unsigned i;

	if (unloaded) {
		move.from = selector;
		move.to = number;
	} else {
		move.from = number;
		move.to = selector;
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
		int number = firstFree;


		firstFree = NEXT_FREE(number);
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
		p->messageList = *messageListOf();
	}
}

profile * far newProfile(void)
{
	profile *p;

	p = currentProfile = newBlock(sizeof(profile));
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
		*messageListOf() = p->messageList;
	}
}
#endif
