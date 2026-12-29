/* target: seg006 */
/* opts: -mm -O -d -Y -Z */
/* RESIDENT.C: the debugger stays in memory after its program did, and the end of the debugger */
#include <dos.h>
#include "MESSAGES.H"
#include "MENUS.H"
#include "FILES.H"
#include "TASKS.H"
#include "KEYLOG.H"
#include "TARGET.H"
#include "RUN.H"
#include "REMOTE.H"
#include "HWBREAK.H"
#include "CONFIG.H"
#include "TOOLS.H"

#define DOS_KEEP	0x31

/* programState (inferred: these two allow it) */
#define NOTHING_LOADED	0
#define HAS_ENDED	4
#define IS_RESIDENT	6
#define RESIDENT_HINT	3			/* for setHints() */

char isResident = 0;
static unsigned residentPsp = 0;	/* of a program that DOS runs and that is not the one that was loaded */
void (far *_exitopen)(void) = noFiles;	/* the library puts the routine that closes the files here */

/* DOS gets back what is after PARAGRAPHS */
static void near pascal keepMemory(register char code, register int paragraphs)
{
	_DX = paragraphs;
	_AL = code;
	_AH = DOS_KEEP;
	geninterrupt(0x21);
}

void far dropProgram(void)
{
	if (isResident) {
		if (wordAt(currentPsp, 0x16) != currentPsp && currentPsp != programPsp)
			residentPsp = currentPsp;
	} else if (programIsResident)
		(*target->endProgram)();
}

void far goResident(void)
{
	if (programState == NOTHING_LOADED || programState == HAS_ENDED) {
		if (programState == NOTHING_LOADED)
			unloadProgram();
		isResident++;
		plantBreakpoints();
		if (useRemote) {
			programState = IS_RESIDENT;
			setState(RESIDENT_HINT);
			makeResidentRemote();
			waitForRemote();
		} else {
			hideMouse();
			giveScreen();
			useProgramVectors();
			restoreEmsMap();
			activateHardwareBreaks();
			if (debugDriver)
				*(char far *)MK_FP(debugDriver, 0) = 1;
			inDebugger = 0;
			if (monitorRuns) {
				suspendFiles();
				_BX = MONITOR_RESIDENT;
				geninterrupt(MONITOR);
			}
			keepMemory(0, FP_SEG(_brklvl) - _psp);
		}
	}
	showMessage(&errors[NOT_RESIDENT]);
}

/* the command that ends the debugger */
void far leave(void)
{
	if (!playsBack()) {
		cleanUp();
		__OvrExit();
		if (residentPsp) {
			freemem(*(unsigned far *)MK_FP(ownPsp, 0x2C));		/* its environment */
			freemem(ownPsp);
			setPsp(residentPsp);
		}
		quit(0);
	}
}

void far noFiles(void)
{
}

void far quit(register int code)
{
	(*_exitopen)();
	_exit(code);
}
