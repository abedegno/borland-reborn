/* target: ovr090 */
/* opts: -mm -O -d -Y -Z */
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

#define MONITOR_NEWPSP	0x19		/* function of TD386: a new PSP for the one in AX; 0 when it cannot */
#define DOS_CHILDPSP	0x5500		/* makes a PSP at DX; SI is the end of its memory */
#define PSP_COMMAND	0x80		/* in a PSP: the arguments */
#define PSP_BYTES	0x100
#define DUMMY_SIZE	0x1000		/* paragraphs */

/* target->makePsp when the program is on the other machine */
void far makeRemotePsp(void)
{
	emptyRemoteProgram();
	readRemoteState();
	programPsp = programCs;
}

/* target->makePsp for a program here */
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

void far startWithoutProgram(void)
{
	ourPsp = getPsp();
	target->makePsp();
	programAt = programCounter;
	programState = PS_NONE;
	setOwnTypes();
}

void far noProgram(void)
{
	startWithoutProgram();
}
