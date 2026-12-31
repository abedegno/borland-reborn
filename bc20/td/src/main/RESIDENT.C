/* target: seg006 */
/* td286: seg078 */
/* td286 bc30: seg082 */
/* tdw: seg023_02C4 */
/* opts: -mm -O -d -Y -Z */
/* tdw bc30: seg028_02C4 */
/* tdw bc30 data: DS:3852 */
/* td bc30: seg006 */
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
#ifdef TDW
#include "WINSELF.H"
#endif

#ifdef TD286
#include "PROTECT.H"
#endif

#ifndef TDW				/* Turbo Debugger for Windows has no code for staying resident */
#define DOS		0x21
#define DOS_KEEP	0x31

#define PSP_PARENT	0x16		/* in a PSP: that of the program that has started it; COMMAND.COM's is its own */

char isResident = 0;
#ifndef TD286
static unsigned residentPsp = 0;	/* of a program that DOS runs and that is not the one that was loaded */
#endif
void (far *_exitopen)(void) = noFiles;	/* the library puts the routine that closes the files here */

#ifndef TD286
/* DOS gets back what is after PARAGRAPHS */
static void near pascal keepMemory(char code, int paragraphs)
{
	_DX = paragraphs;
	_AL = code;
	_AH = DOS_KEEP;
	geninterrupt(DOS);
}
#endif
#else
unsigned residentPsp = 0;		/* nothing reads it here */
#endif

/* before the debugger ends, or loads another program */
void far dropProgram(void)
{
#if !defined(TDW) && !defined(TD286)
	if (isResident) {
		if (wordAt(pspNow, PSP_PARENT) != pspNow && pspNow != programPsp)
			residentPsp = pspNow;
	} else
#endif
	if (programIsResident)
		(*target->endProgram)();
}

#ifndef TDW

/* The command "Resident". The debugger stays in memory and comes back at a breakpoint or with the interrupt key. On this machine
   the call of DOS does not return, so the message at the end is for a program that has not ended */
void far goResident(void)
{
	if (programState == PS_NONE || programState == PS_ENDED) {
		if (programState == PS_NONE)
			unloadProgram();
		isResident++;
		plantBreakpoints();
		if (useRemote) {
			programState = PS_RUNNING;
			setState(STATE_RUNNING);
			makeResidentRemote();
			waitForRemote();
		} else {
			hideMouse();
			giveScreen();
#ifndef TD286
			useProgramVectors();
#endif
			restoreEmsMap();
			activateHardwareBreaks();
			if (debugDriver)
				*(char far *)MK_FP(debugDriver, 0) = 1;
			inDebugger = 0;
#ifdef TD286
			stayResident();
			stoppedInRealMode();
#else
			if (monitorRuns) {
				suspendFiles();
				_BX = MONITOR_RESIDENT;
				geninterrupt(MONITOR);
			}
			keepMemory(0, FP_SEG(_brklvl) - _psp);
#endif
		}
	}
	showMessage(&errors[NOT_RESIDENT]);
}
#endif

/* the command that ends the debugger */
void far leave(void)
{
	if (!playsBack()) {
		cleanUp();
#if !defined(TDW) && !defined(TD286)
		__OvrExit();
		if (residentPsp) {
			freemem(*(unsigned far *)MK_FP(ourPsp, PSP_ENVIRONMENT));		/* its environment */
			freemem(ourPsp);
			setPsp(residentPsp);
		}
#endif
		quit(0);
	}
}

#ifdef TDW
/* ends the debugger: back into WinMain(), which returns CODE to Windows */
void far quit(int code)
{
	endConversation();
	longjmp(&atEnd, code + 1);
}
#else
void far noFiles(void)
{
}

void far quit(int code)
{
	(*_exitopen)();
	_exit(code);
}
#endif
