/* TIMER.H: the clock of the profiler, its timer, and the handlers of the program's interrupts: TIMER.C. LOADPROG.H has
   programTerminated() */
#ifndef TIMER_H
#define TIMER_H

#include "TD.H"

extern long *clockTarget;		/* readClock() stores the time there */
extern long startTicks;			/* the clock when the program was let go on */
extern long endTicks;			/* and when it stopped */
extern unsigned readingCost;		/* what is between the two when the program does nothing */
extern char measureFromHere;		/* startTicks is to be read when the program goes on, and endTicks when it stops;
					   0 while one instruction runs alone, which counts as nothing */
extern char programRunning;		/* the program runs, and not the profiler */
extern char reportedFlow;		/* RETURNS_, or -1 for unknown: from the other machine */
extern char far *inInterrupt;		/* not 0: the program is in an interrupt that INTCOUNT.C watches */
extern unsigned exceptionNumber;	/* with PS_EXCEPTION, from the monitor */
extern address stepAt;			/* these three are COLLECT.C's: where the INT 3 is away for one instruction */
extern char originalByte;		/* what is there instead */
extern char stepping;			/* that instruction runs */
extern unsigned errorCode;		/* the same */
void far readClock(void);		/* keeps all registers */
void far readClockHere(void);		/* the same, but bit 0 of AL is 1 when a tick of the timer waits */
void far pascal setTimer(int rate);	/* interrupts per second */
void far useTimerForBios(void);		/* its usual mode 3 */
void far useTimerForClock(void);	/* mode 2 counts by one, so that readClock() can tell the time within a tick */
void far findReadingCost(void);
void far keepOwnStack(void);
void far timerHandler(void);
#ifdef TDW
#include "PROGVECT.H"
extern interruptHandler timerBefore;	/* COLLECT.C: what the program's timer interrupt did; the handler calls it */
#endif

#endif
