/* tprof: seg004 */
/* opts: -mm -O -d -Y -Z */
/* RUNNING.C: lets the program run, and shows what was found when it stops. It is what is left here of RUN.C of Turbo Debugger: a
   program that is profiled only runs freely */
#include <dos.h>
#include "P2.H"
#include "BREAKS.H"
#include "MENUS.H"
#include "SCREEN.H"
#include "MOUSE.H"
#include "EMS.H"
#include "KEYS.H"
#include "REMOTE.H"
#include "OVERLAYS.H"
#include "LOADPROG.H"
#include "MODWIN.H"
#include "COMMANDS.H"
#include "CONFIG.H"
#include "TEXTS.H"
#include "ACTIVITY.H"

int intdos(union REGS *in, union REGS *out);

#define DOS_SET_PSP	0x50
#define DOS_GET_PSP	0x51
#define DOS_EXIT_CODE	0x4D

#define ERROR_STATE	40		/* errors: "%s" */
#define PS_NO_CALL	10		/* "Unable to determine procedure type" */


/* of other packages */
int far ovr071_082C(void);		/* "Program reset": 1 when it is loaded */
void far openProfileWindow(place *size);	/* opens the Execution Profile window */
void far ovr085_140C(int always);	/* the CPU window's data pane follows DS (inferred) */
void far ovr085_165D(address *at);	/* the CPU window shows AT */

char *stateTexts[] = {			/* by PS_ */
	"No program loaded", "Control Break", "Procedure stack overflow", "Unknown control point", "Terminated, exit code %s",
	"Loaded", "Out of heap space", "Swapping", "Stopped by area", noText, "Unable to determine procedure type", "Interrupted",
	noText, "NMI Interrupt", noText, noText, "Exception %s", noText, "Divide by zero"
};
int runsWanted = 1;

unsigned far getPsp(void)
{
	union REGS r;

	r.h.ah = DOS_GET_PSP;
	intdos(&r, &r);
	return r.x.bx;
}

void far pascal setPsp(register unsigned psp)
{
	union REGS r;

	if (!linkOpen) {
		r.h.ah = DOS_SET_PSP;
		r.x.bx = psp;
		intdos(&r, &r);
	}
}

void far pascal switchPsp(register unsigned psp)
{
	if (allowPspSwitch)
		setPsp(psp);
}

int far askToReload(void)
{
	if (programState == PS_ENDED)
		return ovr071_082C();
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
	plantAreas();
	giveScreen();
	startProfiling();
	if (!runBegun)
		forgetCalls();
	runBegun = 1;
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
			programRegs.flags.trap = 1;
		}
	}
	runWithSwitch();
}

void far runProgram(void)
{
	programRegs.flags.trap = 0;
	lastModeUsed = profileMode;
	if (linkOpen)
		sendProgramState();
	startRunning();
}

void far pascal stateText(register char *to)
{
	sprintf(to, stateTexts[programState], stoppedAt);
}

int far showStatus(void)
{
	char text[82];

	statusShows = 1;
	stateText(text);
	showWithoutBeep(&errors[ERROR_STATE], text);
	statusShows = 0;
	return 0;
}

void far pascal setProfileMode(int mode)
{
	if (profileMode != mode) {
		profileMode = mode;
		clearAllCounters();
	}
}

void far pascal stopForUser(int state)
{
	address at;
	union REGS r;
	register window *front = 0;
	register window *profile;

	if (!linkOpen)
		currentPsp = getPsp();
	else {
		at = programCounter;
		readRemoteState();
		if (state == PS_LINE)
			programCounter = at;
	}
	switchPsp(ownPsp);
	stopProfiling();
	shortBeep();
	saveEmsMap();
	liftAreas();
	staleProfile = staleCallers = staleFiles = staleSums = staleOverlays = 1;
	takeScreenBack();
	showMouse();
	programState = state;
	codeToStubSegment(&programAt);
	placeOf(&programAt, &currentPlace);
	if (currentPlace.line)
		switchToModule(currentPlace.module);
	if (state == PS_ENDED) {
		r.h.ah = DOS_EXIT_CODE;
		intdos(&r, &r);
		sprintf(stoppedAt, "%d", r.x.ax);
		runBegun = 0;
		runsDone++;
	}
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
	if (state == PS_ENDED && runsDone < runsWanted)
		reloadProgram();
	redraw = 1;
	findPlaceInModule(&currentPlace, 0);
	ovr085_165D(&programAt);
	changedKind(W_INTERRUPTS);
	changedKind(W_OVERLAYS);
	changedKind(W_CALLERS);
	changedKind(W_FILES);
	changedKind(W_AREAS);
	ovr085_140C(0);
	if (currentWindow->kind == W_FILES || currentWindow->kind == W_INTERRUPTS || currentWindow->kind == W_OVERLAYS ||
	    currentWindow->kind == W_CALLERS)
		front = currentWindow;
	if ((profile = findKind(W_PROFILE)) != 0) {
		changeOfKind(profile, W_PROFILE);
		if (!front)
			bringToFront(profile);
	} else
		openProfileWindow(0);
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
	return runBegun + runsDone;
}

int far betweenRuns(void)
{
	return runsWanted == runsDone || !runsDone && runBegun == 0;
}

int far canRunFreely(void)
{
	return programCanRun() || askToReload();
}

void far forgetRun(void)
{
	runBegun = 0;
	forgetCalls();
}
