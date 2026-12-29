/* AREAS.H: the records of the areas that Turbo Profiler counts, and AREAS.C (ovr087), which makes them.

   An area begins at an address where the program is stopped (active analysis), or that the address of a tick is looked up
   from (passive analysis), and ends where the next one begins, or where its length says. Each has a counter, and a
   counter may have a chain of callers.

   The offsets are those of the listings. After each field: a place that shows what it is */
#ifndef AREAS_H
#define AREAS_H

#include "TD.H"

typedef struct {
	unsigned timing : 2;		/* TIMING_ */
	unsigned returns : 2;		/* RETURNS_: how the program leaves it */
	unsigned callers : 2;		/* CALLERS_: whether it is noted who calls it */
	unsigned action : 2;		/* ACTION_: what happens when the program comes to it */
} areaOptions;

/* ---- an area: 17 bytes. They lie by address, and areasByName has their numbers in the order of names */
typedef struct {
	address at;			/* 00: where it begins */
	char kind;			/* 04: NAME_, what its name is; nameOrLineFor() finds it out. 0: it has none */
	int module;			/* 05: its number; setAreaOptions() and discardTheAreas() of AREAS.C look for it */
	unsigned char file;		/* 07: NAME_LINE: the file, counted among those of the module */
	int name;			/* 08: the number of its symbol's name (nameText()), or the line for NAME_LINE */
	unsigned length;		/* 0A: bytes; TO_THE_END (areaAround() looks at it) */
	areaOptions options;		/* 0C: one byte */
	char hidden;			/* 0D: 1: the Execution Profile window leaves it out: PROFWIN.C sets it */
	char instruction;		/* 0E: the program's byte that the INT 3 has replaced: plantAreas(), liftAreas() */
	int counter;			/* 0F: the number of its counter, from 1; before assignCounters() it may be out of date */
} area;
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
	char depth;			/* 00: areas in from; 0: not known who it was, but there is room for one */
	struct callerRecord *next;	/* 01 */
	long calls;			/* 03 */
	area far *from[1];		/* 07 */
} callerRecord;

/* ---- what is counted: 26 bytes. Number 0 is not used by any area */
typedef struct {
	address at;			/* 00: of its area; assignCounters() finds the counter by it */
	unsigned long calls;		/* 04: how often the program came to the area. saveStatistics() saves this and the next two, and
					   longestCall, as the records 2006h, 2007h, 200Fh and 2010h */
	unsigned long time;			/* 08: in ticks (leaveArea()) */
	unsigned long longest;			/* 0C: the time of the longest call */
	unsigned long timeBefore;		/* 10: time as it was when the program came to the area (atBreakpoint()) */
	unsigned long longestCall;		/* 14: the number of the call that was longest */
	callerRecord *callers;		/* 18 */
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

#define TOO_MANY_AREAS	0		/* errors: "Maximum number of areas has been reached" */

/* ---- AREAS.C (ovr087) */
extern char alwaysNoteCallers;		/* 8460h: all areas were told to note their callers, and new ones do it, too: */
extern char validCounters;		/* 8461h: COUNTERS_ */
#define COUNTERS_IN_STEP	0	/* counter n + 1 belongs to area n */
#define COUNTERS_MATCHED	1	/* each area knows the number of its own */
#define COUNTERS_OLD		2	/* areas have come or gone since: assignCounters() has to look for them by address */
extern char defaultCallers;		/* 8462h: in this way, CALLERS_ */
extern int far *areasByName;		/* 8464h: numbers of areas from 0 */
extern char areasUnordered;		/* 8469h: areas have been added at the end, for sortAreas() */
extern int maxAreas;			/* 846Ah: 0: as many as the program needs */
extern int areaTotal;			/* 846Ch */
int far pascal createAreas(char which, address *at, int file, int line);	/* 0921: 0: there was no room for all */
void far pascal discardTheAreas(char which, address *at);			/* 109C */
int far compareAreasByNumbers(int far *a, int far *b);			/* 0179 */
area far * far pascal areaAtPlace(int number);				/* 044F: from 0, by address */
area far * far pascal areaByName(int number);				/* 0422: from 0, by name */
void far pascal setAreaOptions(char which, address *at, char option, char value);	/* 04E2 */
void far pascal readCountsOfArea(long *calls, long *time, long *longest, long *longestCall, int ofArea);	/* 1256 */
void far pascal setCounterOfArea(long calls, long time, long longest, long longestCall, int ofArea);	/* 12EB */
void far sortAreas(void);						/* 021B: and finds their lengths */
int far pascal routineLines(address *at, int add);		/* 1174 */
int far * far pascal lookUpByName(area far *a);				/* 0139 */
int far pascal compareTwoNames(area far *a, area far *b);		/* 0000 */
void far assignCounters(void);						/* 030F */
int far compareCounters(counter far *a, counter far *b);		/* 02E0 */
void far pascal readCallersOf(int file, int ofArea);			/* 145E */
int far pascal saveCallersOf(int file, int ofArea);			/* 1374: 1 when it went well */
int far pascal compareToCounters(address *at, counter far *c);		/* 02F6 */
int far pascal compareWithNumbered(area *a, int far *number);		/* 00EC */
int far compareAreaAddresses(area far *a, area far *b);			/* 0205 */
void far pascal dropArea(area far *a);				/* 0ED1 */

#endif
