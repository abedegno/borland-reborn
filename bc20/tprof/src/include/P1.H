/* P1.H: the areas of the program that is profiled and what is counted for them (COLLECT.C, seg008), and the timer and the
   handlers of the program's interrupts (TIMER.C, seg009) */
#ifndef P1_H
#define P1_H

#include "PROGRAM.H"
#include "VECTORS.H"

/* ---- how the program is profiled */
extern unsigned char profileMode;	/* 5F5Eh */
#define MODE_ACTIVE	0		/* a breakpoint at each area, and the time between them is measured */
#define MODE_PASSIVE	1		/* the timer interrupts the program, and the area that it is in gets the tick */
#define MODE_COVERAGE	2		/* only which areas are reached (inferred: seg010 counts nothing then) */
extern unsigned char collectingOff;	/* 5F5Ah: nothing is counted now; areas switch it (ACTION_) */
extern int ticksPerSecond;		/* 5F5Fh: for MODE_PASSIVE */

/* ---- areas and their counters */
typedef struct {
	unsigned timing : 2;		/* TIMING_ */
	unsigned returns : 2;		/* RETURNS_ */
	unsigned callers : 2;		/* CALLERS_ */
	unsigned action : 2;		/* ACTION_ */
} areaOptions;
#define TIMING_SEPARATE	0		/* an area that is called from here has its own time */
#define TIMING_COMBINED	1		/* its time counts for this one */
#define TIMING_ACTIVE	2		/* the same, and the program is in the area now */
#define RETURNS_NEAR	0		/* how the area is left */
#define RETURNS_FAR	1
#define RETURNS_NEVER	2		/* it is not a function: it lasts until the next area begins */
#define RETURNS_UNKNOWN	3		/* a function: look at the call when it is reached */
#define CALLERS_NONE	0
#define CALLERS_ONE	1		/* count by the area that has called this one */
#define CALLERS_ALL	2		/* count by all areas that the program is in */
#define ACTION_NORMAL	0
#define ACTION_STOP	1
#define ACTION_ENABLE	2		/* collectingOff = 0 */
#define ACTION_DISABLE	3

typedef struct {
	address at;
	char nameKind;			/* for ovr094_07CF(), which makes the text of the address */
	char unknown[5];
	unsigned length;		/* 0FFFFh: up to the next area */
	areaOptions options;
	char unknownD;
	char instruction;		/* the byte that INT 3 has replaced */
	int number;			/* in counters[] */
} area;

/* the area pointers in a chain of callers begin with the caller; those for CALLERS_ALL begin with the outermost */
typedef struct callPath {
	char depth;			/* areas in from[]; 0: only a count, "<Unknown>" */
	struct callPath *next;
	long calls;
	area far *from[1];
} callPath;

typedef struct {
	int unknown[2];
	unsigned long calls;		/* how often the area was reached */
	unsigned long time;		/* in ticks of the timer, or of ticksPerSecond */
	unsigned long longest;		/* the longest time of one call */
	unsigned long timeBefore;	/* time when it was reached last */
	unsigned long longestCall;	/* calls when that was noted */
	callPath *paths;
} counter;
extern counter far *counters;		/* 845Ah */

/* an area that the program is in, and has to return from. A structure for each is on callStack */
typedef struct {
	area far *caller;		/* the area that was current before */
	area far *timedBefore;
	address returnTo;		/* an INT 3 is there */
	unsigned sp;			/* when the area was reached */
	char instruction;		/* the byte at returnTo; of a recursive call the true one, not the INT 3 */
	char again;			/* returnTo is the same as that of an entry below */
} callFrame;
#define CALL_FRAMES	256

/* ---- COLLECT.C (seg008) */
extern area far *currentTimed;		/* 8136h: the area that gets the time */
extern counter far *timeCounter;	/* 812Ch: its counter */
extern address stepAt;			/* 8148h: where the INT 3 is away for one instruction */
extern char originalByte;		/* 711Eh: what is there instead */
extern char stepping;			/* 711Fh: that instruction runs */
extern long totalTime;			/* 449Bh */
extern char callersWanted;		/* 4497h: what the user wants to be collected, besides the times */
extern char filesWanted;		/* 4498h */
extern char interruptsWanted;		/* 4499h */
extern char overlaysWanted;		/* 449Ah */
void far clearTotalTime(void);
void far sampleProgram(void);		/* a tick of the timer in MODE_PASSIVE */
void far startProfiling(void);		/* sets the timer and the interrupts */
void far stopProfiling(void);
void far forgetCalls(void);
void far forgetPaths(void);
callPath * far pascal newPath(int size);	/* or 0 */
void far continueProgram(void);
void far runWithSwitch(void);
void far runMeasured(void);
void far reachedBreakpoint(void);	/* programState says why the program has stopped */
void far pascal listCallers(pairs *list, area far *a);
area far ** far pascal callersOfPath(area far *a, int number);
int far pascal depthOfPath(area far *a, int number);
void far pascal overlayMoved(int kind, unsigned segment, unsigned offset);
#define OVERLAY_GOES	1		/* 0: nothing is to be done; any other: it has come */
void far exchangeReturns(int how);
#define PLANT_RETURNS	0		/* an INT 3 where the areas return to */
#define LIFT_RETURNS	1

/* ---- TIMER.C (seg009) */
extern long *clockTarget;		/* 8168h: readClock() stores the time there */
extern long startTicks;			/* 816Ah: the clock when the program was let go on */
extern long endTicks;			/* 8178h: and when it stopped */
extern unsigned readingCost;		/* 817Eh: what is between the two when the program does nothing */
extern char measureFromHere;		/* 8156h: startTicks is to be read when the program goes on, and endTicks when it stops;
					   0 while one instruction runs alone, which counts as nothing */
extern char programRunning;		/* 8158h: the program runs, and not the profiler */
extern char reportedFlow;		/* 8180h: RETURNS_, or -1 for unknown: from the other machine */
extern char far *inInterrupt;		/* 8152h: not 0: the program is in an interrupt that seg010 watches */
extern unsigned exceptionNumber;	/* 8176h: with PS_EXCEPTION, from the monitor */
extern unsigned errorCode;		/* 817Ch: the same */
/* the first names of these, which cannot give the order in memory: for the files that still use them */
#define clockTo		clockTarget
#define startTime	startTicks
#define stopTime	endTicks
#define clockFromHere	measureFromHere
#define inProgram	programRunning
void far readClock(void);		/* keeps all registers */
void far pascal setTimer(int rate);	/* interrupts per second */
void far useTimerForBios(void);		/* its usual mode 3 */
void far useTimerForClock(void);	/* mode 2 counts by one, so that readClock() can tell the time within a tick */
void far findReadingCost(void);
void far keepOwnStack(void);
void far timerHandler(void);
void far programTerminated(void);
extern handler biosTimer;		/* 866Eh: INT 8 before timerHandler() */

/* ---- other packages. Where there is a #define, the name in the object file is a placeholder */
#define plantHandlers	seg015_01B6
#define hookTimer	seg015_02BB
#define switchMonitor	seg015_0060
#define countAtAddress	seg013_00C0
#define remoteClock	ovr127_05D7
#define nameOfArea	ovr094_07CF
#define noteOverlay	ovr081_0512
area far * far pascal areaFrom(address *a);		/* the area that begins there, or 0 */
area far * far pascal areaAround(address *a);		/* the area that it is in, or 0 */
void far pascal plantAreasIn(unsigned segment);		/* the INT 3 of all areas in an overlay */
void far pascal liftAreasIn(unsigned segment);
void far pascal stopForUser(int state);			/* PS_: shows the results; does not return */
void far plantHandlers(void);				/* of the breakpoints */
void far hookTimer(void);				/* timerHandler() in MODE_PASSIVE */
void far pascal switchMonitor(int toProgram);
void far countAtAddress(address *a);
void far remoteClock(int rate);
void far pascal nameOfArea(area far *a, char *to, int kind);
void far pascal noteOverlay(unsigned segment);

#define STOP_BROKEN	10		/* PS_BREAK_KEY2: also when the program cannot be followed */
#define PS_FULL		6		/* no memory for the paths of callers. In TD PS_RUNNING */
#define PS_NO_AREA	3		/* PS_BREAKPOINT: one that is not the profiler's */

#endif
