/* tprof: seg011 */
/* opts: -mm -O -d -Y -Z */
/* AREALIST.C: the list of the areas that are profiled: finding one, planting the breakpoints, and changing the list.

   areasByAddress[] is in the order of the addresses while nothing is changed, and findArea() looks there. While the program runs, areaFrom()
   has to be quick: it uses a hash table with numbers of areas, which plantAreas() fills */
#include "CLIB.H"
#include "P2.H"
#include "LISTS.H"
#include "MEMORY.H"
#include "OVERLAYS.H"

#define I_INT3		0xCC

/* in the profiler's settings */
extern int nameWidth;			/* 5F64h: columns for the name of an area */

/* of other packages */
void far countRoutines(void);		/* sets maxAreas by the memory and the symbols (inferred) */
void far assignCounters(void);		/* makes the counters anew: CS_STALE to CS_VALID */
int far pascal backToRoutine(address *at);	/* moves AT to the beginning of the line there; 0 when there is none */
int far pascal cancelChangeOfArea(address *at, char kind, char remove);	/* adds or removes the area; not 0: done */
void far pascal requestAreasChange(char *name, address *at, char kind, char what);

static char actionMarks[] = { '=', 's', 'e', 'd' };	/* by ACTION_ */

/* The header says what these are. That the rest of 8446h to 846Dh belongs to AREAS.C is inferred: only functions of this file use the last
   one here, and only those of AREAS.C the first one there */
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
		answer = 2;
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

/* where to look when the slot is taken. probeStep runs through all numbers below 4 * probeSlots that leave the rest 1, so that the
   distances from FIRST reach every slot once */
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
		if ((a = lastProbe) != 0 && !(a->length == 0xFFFF && a->at.offset <= at->offset && a->at.segment == at->segment)) {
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
				writeByte(&at, I_INT3);
			}
		}
		exchangeReturns(PLANT_RETURNS);
	}
	countedAreas = areaTotal;
	if (validCounters == CS_STALE)
		assignCounters();
	validCounters = CS_VALID;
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
			writeByte(&at, I_INT3);
		}
}

void far liftAreas(void)
{
	register int i;
	area far *a = areasByAddress;
	address at;

	for (i = 0; i < areaTotal; i++, a++) {
		at = a->at;
		if (adjustSegment(&at.segment) && readByte(&at) == (char)I_INT3)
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
			if (readByte(&at) == (char)I_INT3)
				writeByte(&at, a->instruction);
		}
}

/* adds or removes the area at AT (SA_). IS_ADDRESS 0: at the beginning of the line that AT is in. 1 when it is done, 0 when
   there was something wrong, -1 when there was nothing to do */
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
		done = cancelChangeOfArea(at, 0, !what);
		if (toggled)
			cancelChangeOfArea(at, 0, -1);
	}
	if (what == SA_ALWAYS || !done) {
		kind = symbolicAddress(at, name, NAME_ANY);
		requestAreasChange(name, at, kind == NAME_LINE ? 4 : kind == 0 ? 7 : 2, what);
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
	validCounters = CS_NONE;
}

void far emptyAreas(void)
{
	orderedCount = areaTotal = 0;
	if (validCounters == CS_VALID)
		validCounters = CS_STALE;
}
