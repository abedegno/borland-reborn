/* target: ovr090 */
/* opts: -mm -O -d -Y -Z */
/* NOPROG.C: the debugger without a program. There is still a PSP, with nothing behind it, so that the user can look at
   memory and run what he assembles */
#include <dos.h>
#include "B5.H"
#include "E1.H"
#include "A3.H"
#include "A4.H"
#include "C1.H"
#include "C3.H"

#define MONITOR_NEWPSP	0x19		/* function of TD386: a new PSP for the one in AX; 0 when it cannot */
#define DOS_CHILDPSP	0x5500		/* makes a PSP at DX; SI is the end of its memory */
#define PSP_END		2		/* in a PSP: the segment behind the program's memory */
#define PSP_ENVIRONMENT	0x2C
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
		_AX = ownPsp;
		_BX = MONITOR_NEWPSP;
		geninterrupt(MONITOR);
		if ((currentPsp = _AX) == 0)
			fatal("Could not create dummy PSP segment");
	} else {
		allocmem(smaller(allocmem(0xFFFF, 0), DUMMY_SIZE), &currentPsp);
		r.x.ax = DOS_CHILDPSP;
		r.x.bx = currentPsp - 1;
		r.x.dx = currentPsp;
		r.x.si = *(unsigned far *)MK_FP(ownPsp, PSP_END);
		intdos(&r, &r);
		*(unsigned far *)MK_FP(currentPsp, PSP_ENVIRONMENT) = 0;
	}
	programPsp = currentPsp;
	programDta = getdta();
	switchPsp(ownPsp);
	programCs = programStack = programRegs.ds = programRegs.es = currentPsp;
	REG16(esp) = 0x80;
	setStartFlags();
	programCounter.offset = 0x100;
}

void far startWithoutProgram(void)
{
	ownPsp = getPsp();
	routines->makePsp();
	programAt = programCounter;
	programState = PS_NONE;
	setOwnTypes();
}

void far noProgram(void)
{
	startWithoutProgram();
}
