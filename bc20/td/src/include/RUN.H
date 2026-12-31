/* RUN.H: running the program, and why it stopped (RUN.C, SWITCH.C, STEPDONE.C) */
#ifndef RUN_H
#define RUN_H

#include "TDWNAMES.H"
#include "PROGRAM.H"

/* ---- what the debugger wants */
extern char resumeManner;			/* RUN_ */
#define RUN_FREELY	1
#define RUN_TRACE	2		/* one instruction */
#define RUN_STEP	3		/* one instruction, and calls as a whole */
#define RUN_TRACE_LINE	4
#define RUN_STEP_LINE	5
#define RUN_CHECK_LINES	6		/* freely, but look at the global breakpoints after every line */
#define RUN_STEP_SLOWLY	7		/* a line, by single instructions, which are recorded: recordAll */
#define RUN_TRACE_SLOWLY 8
#define RUN_CHECK	9		/* freely, but look at the global breakpoints after every instruction */
#define RUN_TO_SOURCE	10		/* until there is source; keptRunMode goes on then */
#define RUN_INTO_INTS	11		/* one instruction, and into interrupts, too */
#ifdef TD286
#define reloadingPart partStage	/* its name there has to fit another order of the variables */
#define savedStackPointer inPointer	/* likewise */
#define keptRunMode oldManner	/* likewise */
#define typeOfStop temporaryType	/* likewise */
#define lineFoundAlready donePlaceFound	/* likewise */
#define evaluating busyEvaluates	/* likewise */
#define resumeFrom resumeAddress	/* likewise */
#define onStopPoint overBreakpoint	/* likewise */
#endif
#define UNTIL_NONE	0
#define UNTIL_INT	1		/* an interrupt has returned */
#define UNTIL_CALL	2		/* a call has returned */
#define UNTIL_ADDRESS	3		/* "go to cursor" */
#define UNTIL_RETURN	4		/* the function has returned */
#define UNTIL_OVERLAY	5		/* an overlay is in memory */
extern char reloadingPart;		/* what is done with the program that has just been loaded */
#define RELOAD_TO_ENTRY	0		/* nothing: it stands at its entry. Also when nothing is being loaded */
#define RELOAD_AND_RUN	1		/* the caller runs it */
#define RELOAD_TO_START	2		/* it runs to the start of its own source */
#if !defined(BC30) || defined(TD286)		/* match: RUN.C has it among variables of its own in 3.0 */
extern char onStopPoint;		/* one instruction runs with the breakpoints away, and then the program */
#endif
extern char callRuns;			/* a function of the program is called for an expression */
extern char stepDelay;			/* ticks between the steps of "animate"; -1 when it is off */
#ifndef PROFILER				/* ownSP of COLLECT.H there */
extern int savedStackPointer;			/* the debugger's stack, for the time when the program stops */
#ifdef TD286
extern int stackTop;				/* CMDLINE.C: its first value */
#endif
#endif

/* ---- RUN.C */
void far pascal stateText(char *to);
unsigned far getPsp(void);			/* DOS's */
void far pascal setPsp(unsigned psp);
void far pascal switchPsp(unsigned psp);	/* the same, if the option -i allows it */
int far runsByLines(void);
void far runToReturn(void);
void far pascal runToAddress(address *a);
char * far askRunAddress(void);
int far runToText(char *text);			/* the address as text */
int far runToCursor(void);
void far runProgram(void);
int far pascal isScreenSegment(unsigned segment);
int far writesToScreen(void);
void far stepOver(void);
void far animateStep(void);
int far canRun(char mode);
int far askAnimate(void);
int far canRunFreely(void);
int far canStep(void);
void far traceInto(void);
void far traceIntoInts(void);
void far showWhereStopped(void);
void far programStopped(void);			/* why is in programState */
int far showStatus(void);
int far pascal callProgram(address *function, int how, int ownStack);
#define CALL_NEAR	0			/* how the function is to return */
#define CALL_FAR	1
#define CALL_FLAGS	2			/* as an interrupt */
#define CALL_SAVE_BP	0x40			/* and BP before all */
int far mayRun(void);
void far keepEmulatorVectors(void);
void far restoreEmulatorVectors(void);
int far emulatorLoaded(void);			/* the program has the 8087 emulator */
int far isAtStart(void);			/* DS is still the PSP */
void far pascal overlayEvent(int kind, unsigned segment, unsigned offset);
#define OVERLAY_CALLED	0			/* kinds: loaded for a call. Any other number: loaded for a return */
#define OVERLAY_GONE	1
void far findPlaceOnce(void);			/* fills programPlace */
void far stepBack(void);
#ifdef BC30
int far runsToAddress(void);			/* the temporary breakpoint is for "go to cursor" */
#endif

/* ---- SWITCH.C: between the debugger and the program. VECTORS.H has the handlers */
int far dosDepth(void);				/* not 0: the program is in DOS */
int far dosBusy(void);
void far setDosFunction(int ax);
int far getDosFunction(void);
void far startProgram(void);
void far waitForRemote(void);			/* until the program on the other machine stops */
void far callTarget(void);			/* goes on with the program, here or on the other machine */
void far detectCpu(void);
void far detectFpu(void);
int far hasFpu(void);
void far saveFpu(void);
void far restoreFpu(void);
void far setStartFlags(void);

/* ---- STEPDONE.C: a point of LINESCAN.ASM was reached. Both answer with GO_ */
int far pascal pointReached(int kind);		/* before its instruction runs */
int far pascal pointPassed(int kind);		/* after it has run alone */
int far waitsForOverlay(void);			/* a call or an odd instruction was run last */
long far pascal startOfLine(unsigned segment, unsigned offset, address far *to);	/* for LINESCAN.ASM: the number, or 0 */
long far pascal lineOfCall(unsigned segment, unsigned offset, address far *to);
void far resume(void);			/* lets the program run */
#ifdef TDW
void far resumeWindows(void);	/* the same for a program under Windows; SWITCH.C */
#endif
void far resumeRemote(void);		/* the same on the other machine */
void far stop(void);
void far keepState(void);
#ifdef TD286
/* match: Turbo C 2.01 puts uninitialised variables in the order of another sum over their names than the compiler of the other
   programs. These names give the order that TD286.EXE has; names that fit both have not been found */
#define codeAtExit	statusAtExit
#define wordsKept	savedPasses
#define exceptionNumber	whichException
void far resumeInRealMode(void);	/* goOn() of localTarget; SWITCH.C */
void far stoppedInRealMode(void);	/* the program has stopped: goes on in the debugger, and does not return */
#endif
extern int codeAtExit;			/* the exit code of the program that has ended */
extern char wordsKept;			/* the pass count of the temporary breakpoint, kept while the breakpoints are lifted */
#if defined(TDW) || defined(TD286) || defined(BC30)
extern unsigned exceptionNumber, errorCode;	/* with PS_EXCEPTION: which one, and its error code */
#else
extern unsigned stackedCodes[2];
#ifndef PROFILER
#define exceptionNumber	stackedCodes[0]
#define errorCode	stackedCodes[1]
#endif
#endif

/* what the steps of a line answer: how to go on */
#define GO_STOP		0
#define GO_NEXT_LINE	1		/* still inside a line: scan the rest of it */
#define GO_STEP		2		/* run one instruction */
#define GO_RUN		3
#define GO_SCAN		4		/* scan further from here */
#define GO_ON		5		/* as resumeManner says */

#endif
