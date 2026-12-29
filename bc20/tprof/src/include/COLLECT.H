/* COLLECT.H: running the program and counting: how often it comes to each area, the time there, and who has called it: COLLECT.C (seg008) */
#ifndef COLLECT_H
#define COLLECT_H

#include "AREAS.H"

/* In a chain of callers the area pointers begin with the caller; those for CALLERS_ALL begin with the outermost */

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

extern int ownSP;			/* 8126h: the profiler's stack, for the time when the program stops */
extern area far *currentTimed;		/* 8136h: the area that gets the time */
extern counter far *timeCounter;	/* 812Ch: its counter */
extern address stepAt;			/* 8148h: where the INT 3 is away for one instruction */
extern char originalByte;		/* 711Eh: what is there instead */
extern char stepping;			/* 711Fh: that instruction runs */
extern long totalTime;			/* 449Bh */
typedef struct {			/* what the user wants to be collected, besides the times. A file of areas has it as a block */
	char callers;
	char files;
	char interrupts;
	char overlays;
} countedKinds;
extern countedKinds wantedKinds;		/* 4497h */
#define callersWanted	wantedKinds.callers
#define filesWanted	wantedKinds.files
#define interruptsWanted wantedKinds.interrupts
#define overlaysWanted	wantedKinds.overlays
void far clearTotalTime(void);
void far sampleProgram(void);		/* a tick of the timer in MODE_PASSIVE */
void far startProfiling(void);		/* sets the timer and the interrupts */
void far stopProfiling(void);
void far forgetCalls(void);
void far forgetPaths(void);
callerRecord * far pascal newPath(int size);	/* or 0 */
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

#endif
