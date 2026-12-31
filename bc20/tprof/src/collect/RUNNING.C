/* tprof: seg004 */
/* opts: -mm -O -d -Y -Z */
/* tprof bc30: seg004 */
/* tprofw bc30: seg008_10D2 */
/* RUNNING.C: lets the program run, and shows what was found when it stops. It is what is left here of RUN.C of Turbo Debugger: a
   program that is profiled only runs freely */
#include <dos.h>
#ifdef BC30
#include "PROGRAM.H"		/* match: first, for the order of the variables */
#endif
#include "ACTIVITY.H"
#include "AREALIST.H"
#include "AREAS.H"
#include "BREAKS.H"
#include "CALLWIN.H"
#include "CODEWIN.H"
#include "COLLECT.H"
#include "COMMANDS.H"
#include "CONFIG.H"
#ifdef BC30
#include "COVERAGE.H"
#endif
#include "EMS.H"
#include "KEYS.H"
#include "LOADPROG.H"
#include "MAINCMDS.H"
#include "MENUS.H"
#include "MESSAGES.H"
#include "MODWIN.H"
#include "MOUSE.H"
#include "OVERLAYS.H"
#include "OVERWIN.H"
#include "PROFWIN.H"
#include "REMOTE.H"
#include "RUNNING.H"
#include "SCREEN.H"
#include "TEXTS.H"
#include "TIMER.H"
#include "TOOLS.H"

/* variables that the headers declare. match: the compiler puts these in the order of a sum over their names */
struct regs regsOfDebuggee;
char messageShown;
unsigned pspNow;
int finishedRunTotal;
sourcePlace programPlace;
char hasStartedProgram;
char stoppedAt[81];
unsigned ourPsp;
#ifdef BC30
unsigned programPsp;
#endif
address programAt, lineAfter;
sourcePlace nextLinePlace;

int intdos(union REGS *in, union REGS *out);

#define DOS_SET_PSP	0x50
#define DOS_GET_PSP	0x51
#define DOS_EXIT_CODE	0x4D

#define ERROR_STATE	40		/* errors: "%s" */

char *stateTexts[] = {			/* by PS_ */
	"No program loaded", "Control Break", "Procedure stack overflow", "Unknown control point", "Terminated, exit code %s",
	"Loaded", "Out of heap space", "Swapping", "Stopped by area", noText, "Unable to determine procedure type", "Interrupted",
	noText, "NMI Interrupt", noText, noText, "Exception %s", noText, "Divide by zero"
};
int runsWanted = 1;

#ifdef TDW
/* Windows changes the process itself: nothing is left to do here */
unsigned far getPsp(void)
{
}

void far pascal setPsp(unsigned psp)
{
}
#else
unsigned far getPsp(void)
{
	union REGS r;

	r.h.ah = DOS_GET_PSP;
	intdos(&r, &r);
	return r.x.bx;
}

void far pascal setPsp(unsigned psp)
{
	union REGS r;

	if (!linkOpen) {
		r.h.ah = DOS_SET_PSP;
		r.x.bx = psp;
		intdos(&r, &r);
	}
}
#endif

void far pascal switchPsp(unsigned psp)
{
	if (allowPspSwitch)
		setPsp(psp);
}

int far askToReload(void)
{
	if (programState == PS_ENDED)
		return restartProgramNow();
	showMessage(&messages[NO_PROGRAM_TO_RUN]);
	return 0;
}

static void near startRunning(void)
{
	area far *a;

	if (!programCanRun() && !askToReload())
		return;
	setState(STATE_RUNNING);
	hideMouse();
#ifdef BC30
	if (!plantAreas()) {
		reloadProgram();
		return;
	}
#else
	plantAreas();
#endif
	giveScreenIfNeeded();
	startProfiling();
	if (!hasStartedProgram)
		forgetCalls();
	hasStartedProgram = 1;
	if (profileMode == MODE_ACTIVE) {
		if ((a = areaFrom(&programAt)) != 0) {
			/* it stands at an area, whose breakpoint does not count any more */
			currentTimed = a;
			timeCounter = COUNTER_OF(a);
			if (!timeCounter->calls) {
				switch (a->options.action) {
				case ACTION_ENABLE:
					collectingOff = 0;
					break;
				case ACTION_DISABLE:
					collectingOff = 1;
					break;
				}
				if (!collectingOff)
					timeCounter->calls = 1;
			}
			if (readByte(&programAt) == (char)INT3)
				writeByte(&programAt, a->instruction);
			regsOfDebuggee.flags.trap = 1;
		}
	}
	runWithSwitch();
}

void far runProgram(void)
{
	regsOfDebuggee.flags.trap = 0;
	lastModeUsed = profileMode;
#ifndef TDW
	if (linkOpen)
		sendProgramState();
#endif
	startRunning();
}

void far pascal stateText(char *to)
{
	sprintf(to, stateTexts[programState], stoppedAt);
}

int far showStatus(void)
{
	char text[82];

	messageShown = 1;
	stateText(text);
	showWithoutBeep(&errors[ERROR_STATE], text);
	messageShown = 0;
	return 0;
}

void far pascal setProfileMode(int mode)
{
	if (profileMode != mode) {
#ifdef BC30
		clearAllCounters();
		profileMode = mode;
		offerForMode();
#else
		profileMode = mode;
		clearAllCounters();
#endif
	}
}

#ifdef BC30
static void near pascal nextRun(int state)
{
	if (state == PS_ENDED && finishedRunTotal < runsWanted) {
		reloadProgram();
		if (inBatch)
			runProgram();
	}
}

#endif
void far pascal stopForUser(int state)
{
#ifndef TDW
	address at;
#endif
	union REGS r;
	window *front = 0;
	window *profile;

#ifndef TDW
	if (!linkOpen)
		pspNow = getPsp();
	else {
		at = programCounter;
		readRemoteState();
		if (state == PS_LINE)
			programCounter = at;
	}
	switchPsp(ourPsp);
#endif
#ifdef BC30
	formatTime(scratch);
#endif
	stopProfiling();
	shortBeep();
	saveEmsMap();
	liftAreas();
#ifdef BC30
	if (state == PS_ENDED) {
		r.h.ah = DOS_EXIT_CODE;
		intdos(&r, &r);
		sprintf(stoppedAt, "%d", r.x.ax);
		hasStartedProgram = 0;
		finishedRunTotal++;
	}
	if (inBatch) {
		nextRun(state);
		finishBatch();
	}
	if (profileMode == MODE_COVERAGE) {
		findMostHits();
#ifndef TDW
		staleCoverage = staleSums = staleOverlays = 1;
#endif
	} else
#endif
#ifdef TDW
	staleProfile = staleCallers = 1;
#else
	staleProfile = staleCallers = staleFiles = staleSums = staleOverlays = 1;
#endif
	takeScreenBack();
	showMouse();
	programState = state;
	codeToStubSegment(&programAt);
	PLACE_OF(&programAt, &programPlace);
	if (programPlace.line)
		switchToModule(programPlace.module);
#ifndef BC30
	if (state == PS_ENDED) {
		r.h.ah = DOS_EXIT_CODE;
		intdos(&r, &r);
		sprintf(stoppedAt, "%d", r.x.ax);
		hasStartedProgram = 0;
		finishedRunTotal++;
	}
#endif
	switch (state) {
	case PS_EXCEPTION:
		sprintf(stoppedAt, "%d, Error code %d", exceptionNumber, errorCode);
		statusToShow = 1;
		break;
	case PS_STEP:
	case PS_BREAKPOINT:
	case PS_FULL:
	case PS_NO_CALL:
	case PS_DIVIDE:
		statusToShow = 1;
		break;
	}
#ifdef BC30
	nextRun(state);
	if (isWindows())
		loadSymbolsFor(regsOfDebuggee.cs);
#else
	if (state == PS_ENDED && finishedRunTotal < runsWanted)
		reloadProgram();
#endif
	redraw = 1;
	bringSourceLine(&programPlace, 0);
	moveCpuWindowTo(&programAt);
	changedKind(W_INTERRUPTS);
	changedKind(W_OVERLAYS);
#ifdef BC30
	if (profileMode == MODE_COVERAGE)
		changedKind(W_COVERAGE);
	else {
		changedKind(W_CALLERS);
		changedKind(W_FILES);
		changedKind(W_AREAS);
	}
#else
	changedKind(W_CALLERS);
	changedKind(W_FILES);
	changedKind(W_AREAS);
#endif
	followProgram(0);
#ifdef BC30
	if (profileMode != MODE_COVERAGE) {
#endif
	if (frontWindow->kind == W_FILES || frontWindow->kind == W_INTERRUPTS || frontWindow->kind == W_OVERLAYS ||
	    frontWindow->kind == W_CALLERS)
		front = frontWindow;
	if ((profile = findKind(W_PROFILE)) != 0) {
		changeOfKind(profile, W_PROFILE);
		if (!front)
			bringToFront(profile);
	} else
		openProfileWindow(0);
#ifdef BC30
	}
#endif
	if (front)
		bringToFront(front);
	if (!linkOpen) {
		while (biosKey(1))
			biosKey(0);
		dropMouseEvents();
	}
	mainLoop();
}

int far runNumber(void)
{
	return hasStartedProgram + finishedRunTotal;
}

int far betweenRuns(void)
{
	return runsWanted == finishedRunTotal || !finishedRunTotal && hasStartedProgram == 0;
}

int far canRunFreely(void)
{
	return programCanRun() || askToReload();
}

void far forgetRun(void)
{
	hasStartedProgram = 0;
	forgetCalls();
}
