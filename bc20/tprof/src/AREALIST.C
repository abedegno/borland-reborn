/* tprof: seg011 */
/* opts: -mm -O -d -Y -Z */
/* AREALIST.C: the list of the areas that are profiled: finding one, planting the breakpoints, and changing the list.

   areasByAddress[] is in the order of the addresses while nothing is changed, and findArea() looks there. While the program
   runs, areaFrom() has to be quick: it uses a hash table with numbers of areas, which plantAreas() fills */
#include "AREALIST.H"
#include "AREAS.H"
#include "AREAWIN.H"
#include "BREAKS.H"
#include "CLIB.H"
#include "COLLECT.H"
#include "CONFIG.H"
#include "LISTS.H"
#include "MEMORY.H"
#include "OVERLAYS.H"
#define OLD_ADDRESSTEXT			/* see ROUTINES.H */
#include "ROUTINES.H"
#include "TIMES.H"

static char actionMarks[] = { '=', 's', 'e', 'd' };	/* by ACTION_ */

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
	register int answer = 0;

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

void far clearHash(void)
{
	register unsigned size;

	if (hashSize) {
		farMemset(hashTable, 0, hashSize * sizeof(int));
		size = hashSize;
		for (probeSlots = 1; size != 1; size = size >> 1)
			probeSlots = probeSlots << 1;
	}
}

/* where to look when the slot is taken. probeStep runs through all numbers below 4 * probeSlots that leave the rest 1, so
   that the distances from FIRST reach every slot once */
static int near pascal tryNext(register unsigned first)
{
	register unsigned distance = 0;
	register int mask;

	while (!distance || distance >= hashSize) {
		mask = probeSlots * 4 - 1;
		probeStep = probeStep * 5 & mask;
		distance = probeStep >> 2;
	}
	return (distance + first) % hashSize;
}

static int near pascal firstSlot(register address *at)
{
	probeStep = 1;
	return (at->offset ^ at->segment) % hashSize;
}

static void near pascal enterArea(address *at, register int number)
{
	register int slot;

	for (slot = firstSlot(at); hashTable[slot]; slot = tryNext(slot))
		;
	hashTable[slot] = number + 1;
}

area far * far pascal areaFrom(register address *at)
{
	register int slot;
	int number;

	if (areaTotal)
		for (slot = firstSlot(at); (number = hashTable[slot] - 1) >= 0; slot = tryNext(slot))
			if (*(long *)at == *(long far *)&areasByAddress[number].at)
				return &areasByAddress[number];
	return 0;
}

/* for findSorted() */
static int far pascal compareWithArea(register address *at, area far *a)
{
	return compareFarAddresses(at, &a->at);
}

area far * far pascal findArea(register address *at)
{
	return findSorted(at, (char far *)areasByAddress, orderedCount, sizeof(area), (comparison)compareWithArea);
}

void far pascal paddedAreaName(register char *to, area far *a)
{
	char name[82];

	addressText(a, name, a->kind);
	sprintf(to, "%-*.*s", nameWidth, nameWidth, name);
}

void far pascal areaName(register char *to, area far *a)
{
	addressText(a, to, a->kind);
}

#define OUTSIDE(at, a, end)	(compareFarAddresses(at, &end) >= 0 || compareFarAddresses(at, &(a)->at) < 0)

area far * far pascal areaAround(register address *at)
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

void far plantAreas(void)
{
	register int i;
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

void far pascal plantAreasIn(register unsigned segment)
{
	register int i;
	area far *a = areasByAddress;
	address at;
	char instruction;

	at.segment = segment;
	adjustSegment(&at.segment);
	for (i = 0; i < areaTotal; i++, a++)
		if (a->at.segment == segment) {
			at.offset = a->at.offset;
			instruction = readByte(&at);
			a->instruction = instruction;
			writeByte(&at, INT3);
		}
}

void far liftAreas(void)
{
	register int i;
	area far *a = areasByAddress;
	address at;

	for (i = 0; i < areaTotal; i++, a++) {
		at = a->at;
		if (adjustSegment(&at.segment) && readByte(&at) == (char)INT3)
			writeByte(&at, a->instruction);
	}
	exchangeReturns(LIFT_RETURNS);
}

void far pascal liftAreasIn(register unsigned segment)
{
	register int i;
	area far *a = areasByAddress;
	address at;

	at.segment = segment;
	adjustSegment(&at.segment);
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
int far pascal setArea(register address *at, int isAddress, int what)
{
	char changed = 0;
	int kind;
	int toggled = 0;
	register int done = 0;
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

area far * far pascal areaNotBefore(register address *at)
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

int far pascal setMostAreas(register int most)
{
	register int old = maxAreas;

	maxAreas = smaller(most, MOST_AREAS);
	return old != maxAreas ? 1 : 0;
}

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
	orderedCount = areaTotal = countedAreas = 0;
	validCounters = COUNTERS_IN_STEP;
}

void far emptyAreas(void)
{
	orderedCount = areaTotal = 0;
	if (validCounters == COUNTERS_MATCHED)
		validCounters = COUNTERS_OLD;
}
