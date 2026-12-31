/* target: ovr090 */
/* td286: seg039 */
/* td286 bc30: seg041 */
/* tdw: seg013_0000 */
/* opts: -mm -O -d -Y -Z */
/* tdw bc30: seg014_0000 */
/* td bc30: ovr092 */
/* NOPROG.C: the debugger without a program. There is still a PSP, with nothing behind it, so that the user can look at
   memory and run what he assembles */
#include <dos.h>
#include "TARGET.H"
#include "RUN.H"
#include "SYMBOLS.H"
#include "SYMLOAD.H"
#include "LOADPROG.H"
#include "REMOTE.H"
#include "TOOLS.H"
#ifdef TD286
#include "PROTECT.H"
#endif
#ifdef TDW
#include "WINDEBUG.H"
#endif

#define MONITOR_NEWPSP	0x19		/* function of TD386: a new PSP for the one in AX; 0 when it cannot */
#define DOS_CHILDPSP	0x5500		/* makes a PSP at DX; SI is the end of its memory */
#define PSP_COMMAND	0x80		/* in a PSP: the arguments */
#define PSP_BYTES	0x100
#define DUMMY_SIZE	0x1000		/* paragraphs */

#ifndef TDW
/* target->makePsp when the program is on the other machine */
void far makeRemotePsp(void)
{
	emptyRemoteProgram();
	readRemoteState();
	programPsp = programCs;
}

/* target->makePsp for a program here */
#ifdef TD286
void far makeProgramPsp(void)
{
	makeRealPsp();
	programPsp = programCs;
}
#else
void far makeProgramPsp(void)
{
	union REGS r;

	if (monitorRuns) {
		_AX = ourPsp;
		_BX = MONITOR_NEWPSP;
		geninterrupt(MONITOR);
		if ((pspNow = _AX) == 0)
			fatal("Could not create dummy PSP segment");
	} else {
		allocmem(smaller(allocmem(0xFFFF, 0), DUMMY_SIZE), &pspNow);
		r.x.ax = DOS_CHILDPSP;
		r.x.bx = pspNow - 1;
		r.x.dx = pspNow;
		r.x.si = *(unsigned far *)MK_FP(ourPsp, PSP_END);
		intdos(&r, &r);
		*(unsigned far *)MK_FP(pspNow, PSP_ENVIRONMENT) = 0;
	}
	programPsp = pspNow;
	currentDta = getdta();
	switchPsp(ourPsp);
	programCs = programStack = regsOfDebuggee.ds = regsOfDebuggee.es = pspNow;
	REG16(esp) = PSP_COMMAND;		/* so the stack is in the PSP, too */
	setStartFlags();
	programCounter.offset = PSP_BYTES;
}
#endif

#endif

void far startWithoutProgram(void)
{
#ifdef TD286
	savedStackPointer = stackTop;
#endif
#if !defined(TDW) && !defined(TD286)
	ourPsp = getPsp();
#endif
	target->makePsp();
	programAt = programCounter;
#ifdef BC30
	registersWere = regsOfDebuggee;
#endif
	programState = PS_NONE;
	setOwnTypes();
}

void far noProgram(void)
{
#ifdef TDW
	noDebuggee();
#endif
	startWithoutProgram();
}
