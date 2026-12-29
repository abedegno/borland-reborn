/* AREAS.H: the records of the areas that Turbo Profiler counts, for all files that use them. Only TD.H is needed, for `address'.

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
	char kind;			/* 04: NAME_, what its name is; ovr090_0B0E finds it out. 0: it has none */
	int module;			/* 05: its number; setAreaOptions() and discardTheAreas() of AREAS.C look for it */
	unsigned char file;		/* 07: NAME_LINE: the file, counted among those of the module */
	int name;			/* 08: the number of its symbol's name (nameText()), or the line for NAME_LINE */
	unsigned length;		/* 0A: bytes; TO_THE_END (seg011_02ED looks at it) */
	areaOptions options;		/* 0C: one byte */
	char hidden;			/* 0D: 1: the Execution Profile window leaves it out: ovr079_0926 sets it */
	char instruction;		/* 0E: the program's byte that the INT 3 has replaced: seg011_0470, seg011_04D9 */
	int counter;			/* 0F: the number of its counter, from 1; before assignCounters() it may be out of date */
} area;
#define TO_THE_END	0xFFFF		/* everything up to 64 KB */

/* ovr076_0188 has the names in quotes */
#define TIMING_SEPARATE	0		/* "Separate": the time of areas called from it is theirs */
#define TIMING_COMBINED	1		/* "Combined": that time is counted for it */
#define TIMING_ACTIVE	2		/* the same, and the program is in it now: set by seg008_0575 */
#define RETURNS_NEAR	0
#define RETURNS_FAR	1
#define RETURNS_NEVER	2		/* a line or an address: it lasts until the next area begins */
#define RETURNS_UNKNOWN	3		/* a routine: seg008_06E9 finds it out when the program comes there */
#define CALLERS_NONE	0
#define CALLERS_ONE	1		/* "Caller": the area that called it */
#define CALLERS_ALL	2		/* "Stack": all that the program is in */
#define ACTION_NORMAL	0
#define ACTION_STOP	1
#define ACTION_ENABLE	2		/* counting begins */
#define ACTION_DISABLE	3		/* counting ends */

/* ---- who has called an area: seg008_0183 gives the memory, CALLER_SIZE(depth) bytes */
typedef struct callerRecord {
	char depth;			/* 00: areas in from; 0: not known who it was, but there is room for one */
	struct callerRecord *next;	/* 01 */
	long calls;			/* 03 */
	area far *from[1];		/* 07 */
} callerRecord;

/* ---- what is counted: 26 bytes. Number 0 is not used by any area */
typedef struct {
	address at;			/* 00: of its area; assignCounters() finds the counter by it */
	unsigned long calls;		/* 04: how often the program came to the area. ovr068_0000 saves this and the next two, and
					   longestCall, as the records 2006h, 2007h, 200Fh and 2010h */
	unsigned long time;			/* 08: in ticks (seg008_03B0) */
	unsigned long longest;			/* 0C: the time of the longest call */
	unsigned long timeBefore;		/* 10: time as it was when the program came to the area (seg008_08D9) */
	unsigned long longestCall;		/* 14: the number of the call that was longest */
	callerRecord *callers;		/* 18 */
} counter;
#define CALLER_SIZE(depth)	(sizeof(callerRecord) + ((depth) ? ((depth) - 1) * sizeof(area far *) : 0))

/* gives the order of two elements of a far array, for farQuickSort() (TIMES.C): below 0, 0 or above 0 */
typedef int (far *farComparison)(void far *a, void far *b);

#endif
