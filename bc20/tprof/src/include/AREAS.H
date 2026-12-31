/* AREAS.H: the records of the areas that Turbo Profiler counts, and AREAS.C, which makes them.

   An area begins at an address, and ends where the next one begins or where its length says. In active mode the program is
   stopped where an area begins; in passive mode each tick of the timer counts for the area that the program is in. Each
   area has a counter, and a counter may have a list of callers */
#ifndef AREAS_H
#define AREAS_H

#include "TD.H"

#ifndef BC30
/* match: other names for the linker, as in TDWNAMES.H: 2.0's compiler orders the uninitialized data by the names, and with these the variables
   of AREAS.C lie in the order that the program has. They fit the order; they are not Borland's, which are not known */
#define hashTable	lookupTable
#define hashSize	slotTotal
#define runCounters	profileCounters
#define probeStep	slotJump
#define alwaysNoteCallers everyNoteCallers
#define validCounters	counterState
#define defaultCallers	usualCallers
#define areasByName	sortedForName
#define unusedInAreas	spareInAreas
#define areasUnordered	listMixed
#define maxAreas	limitOfAreas
#endif

typedef struct {
	unsigned timing : 2;		/* TIMING_ */
	unsigned returns : 2;		/* RETURNS_: how the program leaves it */
	unsigned callers : 2;		/* CALLERS_: whether it is noted who calls it */
	unsigned action : 2;		/* ACTION_: what happens when the program comes to it */
#ifdef BC30
	unsigned hidden : 1;		/* 1: the Execution Profile window leaves it out */
	unsigned isWindowProcedure : 1;	/* the messages that come to it are counted, too */
#endif
} areaOptions;

/* ---- an area: 17 bytes. They lie by address, and areasByName has their numbers in the order of names */
typedef struct {
	address at;			/* where it begins */
	char kind;			/* NAME_, what its name is; nameOrLineFor() finds it out. 0: it has none */
	int module;			/* its number; setAreaOptions() and discardTheAreas() of AREAS.C look for it */
	unsigned char file;		/* NAME_LINE: the file, counted among those of the module */
	int name;			/* the number of its symbol's name (nameText()), or the line for NAME_LINE */
	unsigned length;		/* bytes; TO_THE_END (areaAround() looks at it) */
	areaOptions options;		/* one byte; from 3.0 on two */
#ifndef BC30
	char hidden;			/* 1: the Execution Profile window leaves it out: PROFWIN.C sets it */
#endif
	char instruction;		/* the program's byte that the INT 3 has replaced: plantAreas(), liftAreas() */
	int counter;			/* the number of its counter, from 1; before assignCounters() it may be out of date */
} area;
#ifdef BC30
#define HIDDEN(a)	(a)->options.hidden
#else
#define HIDDEN(a)	(a)->hidden
#endif
#define TO_THE_END	0xFFFF		/* everything up to 64 KB */

/* describeAreaLine() has the names in quotes */
#define TIMING_SEPARATE	0		/* "Separate": the time of areas called from it is theirs */
#define TIMING_COMBINED	1		/* "Combined": that time is counted for it */
#define TIMING_ACTIVE	2		/* the same, and the program is in it now: set by enterArea() */
#define RETURNS_NEAR	0
#define RETURNS_FAR	1
#define RETURNS_NEVER	2		/* a line or an address: it lasts until the next area begins */
#define RETURNS_UNKNOWN	3		/* a routine: findReturn() finds it out when the program comes there */
#define CALLERS_NONE	0
#define CALLERS_ONE	1		/* "Caller": the area that called it */
#define CALLERS_ALL	2		/* "Stack": all that the program is in */
#define ACTION_NORMAL	0
#define ACTION_STOP	1
#define ACTION_ENABLE	2		/* counting begins */
#define ACTION_DISABLE	3		/* counting ends */

/* ---- who has called an area: newPath() gives the memory, CALLER_SIZE(depth) bytes */
typedef struct callerRecord {
	char depth;			/* areas in from; 0: not known who it was, but there is room for one */
	struct callerRecord *next;
	long calls;
	area far *from[1];
} callerRecord;

/* ---- what is counted: 26 bytes. Number 0 is not used by any area */
typedef struct {
	address at;			/* of its area; assignCounters() finds the counter by it */
	unsigned long calls;		/* how often the program came to the area. saveStatistics() saves this, time, longest and
					   longestCall */
	unsigned long time;		/* in ticks (leaveArea()) */
	unsigned long longest;		/* the time of the longest call */
#ifdef BC30
	unsigned long longestCall;
	callerRecord *callers;
	unsigned long timeBefore;
#else
	unsigned long timeBefore;	/* time as it was when the program came to the area (atBreakpoint()) */
	unsigned long longestCall;	/* the number of the call that was longest */
	callerRecord *callers;
#endif
} counter;
#define CALLER_SIZE(depth)	(sizeof(callerRecord) + ((depth) ? ((depth) - 1) * sizeof(area far *) : 0))

/* gives the order of two elements of a far array, for farQuickSort() (TIMES.C): below 0, 0 or above 0 */
typedef int (far *farComparison)(void far *a, void far *b);

/* ---- what createAreas(), discardTheAreas() and setAreaOptions() mean by a set of areas */
#define AREAS_ALL	1		/* all routines */
#define AREAS_ROUTINE	2		/* the one that begins at the address */
#define AREAS_MODULE	3		/* all routines of a module; the address has its number in the offset */
#define AREAS_LINE	4		/* the line that begins at the address */
#define AREAS_LINES	5		/* all lines of a module, as AREAS_MODULE */
#define AREAS_ROUTINE_LINES 6		/* all lines of the routine that the address is in */
#define AREAS_ADDRESS	7		/* one that begins at the address, whatever is there */
/* what setAreaOptions() changes */
#define OPTION_TIMING	0
#define OPTION_CALLERS	1
#define OPTION_ACTION	2
#define OPTION_WINDOW_PROCEDURE 3	/* from 3.0 on */

#define TOO_MANY_AREAS	0		/* errors: "Maximum number of areas has been reached" */

/* ---- the variables of AREAS.C. The order is that of 3.0 in memory, where the first declaration decides */
extern int areaTotal;
extern int orderedCount;		/* elements of areasByAddress[] that are in order, and that findArea() can find */
extern int maxAreas;			/* 0: as many as the program needs */
#ifdef BC30
extern int mostWindowProcedures;	/* the counters for messages that there are */
#endif
extern counter far *runCounters;
#define COUNTER_OF(a)	(&runCounters[(a)->counter])
extern char areaCharacter;		/* what markOfArea() has found; ' ' for a line without area. The windows put it before
					   the line, and behind it: */
#define AREA_ARROW	0x10		/* a character like an arrowhead */
extern char validCounters;		/* COUNTERS_ */
#define COUNTERS_IN_STEP	0	/* counter n + 1 belongs to area n */
#define COUNTERS_MATCHED	1	/* each area knows the number of its own */
#define COUNTERS_OLD		2	/* areas have come or gone since: assignCounters() has to look for them by address */
#ifdef BC30
extern char unusedInAreas;		/* nothing in the program names it */
#endif
extern int countedAreas;		/* areas that runCounters[] has counters for */
#ifdef BC30
extern int messageCounters;		/* taken by newMessageCounter() that were never given back */
#endif
extern area far *areasByAddress;	/* in the order of their addresses */
extern int far *areasByName;		/* numbers of areas from 0 */
extern int far *hashTable;		/* numbers of areas from 1; 0: free */
extern unsigned hashSize;
extern unsigned probeSlots;		/* the greatest power of two within hashSize */
extern char areasUnordered;		/* areas have been added at the end, for sortAreas() */
extern char alwaysNoteCallers;		/* all areas were told to note their callers, and new ones do it, too: */
extern char defaultCallers;		/* in this way, CALLERS_ */
extern char anyCallersNoted;		/* an area was told to note its callers */
#ifdef BC30
extern unsigned char far *blockBytes;	/* by the number of the block: the program's byte where the INT 3 is */
extern unsigned char far *blockCounts;	/* how often each block was reached, in countBits bits */
extern unsigned far *blockOrder;	/* numbers of blocks, as sortBlocks() has put them */
#endif
extern unsigned probeStep;		/* see tryNext() */
#ifdef BC30
extern char canPlant;			/* 0: MOST_PLANTED was reached */
extern int plantedCount;
#endif

/* ---- AREAS.C */
area far * far pascal areaAtPlace(int number);				/* from 0, by address */
area far * far pascal areaByName(int number);				/* from 0, by name */
int far pascal createAreas(char which, address *at, int file, int line);	/* 0: there was no room for all */
void far pascal discardTheAreas(char which, address *at);
void far pascal setAreaOptions(char which, address *at, char option, char value);
int far pascal routineLines(address *at, int add);
int far * far pascal lookUpByName(area far *a);
void far pascal readCountsOfArea(long *calls, long *time, long *longest, long *longestCall, int ofArea);
void far pascal setCounterOfArea(long calls, long time, long longest, long longestCall, int ofArea);
void far pascal readCallersOf(int file, int ofArea);
int far pascal saveCallersOf(int file, int ofArea);			/* 1 when it went well. It begins with one of these: */
#define AR_CALLERS	0x2008		/* empty: callers follow, for readCallersOf() */
#define AR_NO_CALLERS	0x200D		/* empty: that is all */
int far pascal compareTwoNames(area far *a, area far *b);
void far sortAreas(void);						/* and finds their lengths */
void far pascal dropArea(area far *a);
void far assignCounters(void);
#ifdef BC30
void far forEachWindowProcedure(void (far *visit)(area far *a));
#endif
int far pascal compareWithNumbered(area *a, int far *number);
int far compareAreasByNumbers(int far *a, int far *b);
int far compareAreaAddresses(area far *a, area far *b);
int far compareCounters(counter far *a, counter far *b);
int far pascal compareToCounters(address *at, counter far *c);
#ifdef BC30
#endif

#endif
