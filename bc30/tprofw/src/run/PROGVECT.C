/* tprofw bc30: seg041_040A */
/* tprofw bc30 opts: -mm -2 -O -d -Z -v -k- -B */
/* PROGVECT.C: the interrupt vectors of a program for Windows. Each task has its own, so that INT 21h must run in the program that is
   profiled: its registers get what DOS wants, Windows runs the instruction there, and they get back what they had */
#include <dos.h>
#include "PROGRAM.H"
#include "WINDEBUG.H"
#include "PROGVECT.H"

/* functions of DOS */
#define DOS_SET_VECTOR	0x25		/* AL: the number, DS:DX: the handler */
#define DOS_GET_VECTOR	0x35		/* gives it in ES:BX */

#define LOW(r)		((char *)&regsOfDebuggee.r)[0]
#define HIGH(r)		((char *)&regsOfDebuggee.r)[1]

static struct regs kept;		/* the program's registers while DOS is called */

/* the program runs this, and stops behind it */
void far callOfDos(void)
{
	asm	int	21h
	asm	int	3
}

void far runCallOfDos(void)
{
	*(void (far **)(void))&programCounter = callOfDos;
	runDebuggee();
}

interruptHandler far setProgramVector(int number, interruptHandler handler)
{
	interruptHandler before = 0;

	kept = regsOfDebuggee;
	HIGH(eax) = DOS_GET_VECTOR;
	LOW(eax) = number;
	runCallOfDos();
	before = (interruptHandler)MK_FP(regsOfDebuggee.es, (unsigned)regsOfDebuggee.ebx);
	HIGH(eax) = DOS_SET_VECTOR;
	LOW(eax) = number;
	*(unsigned *)&regsOfDebuggee.edx = FP_OFF(handler);
	regsOfDebuggee.ds = FP_SEG(handler);
	runCallOfDos();
	regsOfDebuggee = kept;
	return before;
}

/* bug (read, not run): the program's registers are not put back here. Nothing calls this function */
interruptHandler far getProgramVector(int number)
{
	interruptHandler handler = 0;

	kept = regsOfDebuggee;
	HIGH(eax) = DOS_GET_VECTOR;
	LOW(eax) = number;
	runCallOfDos();
	return (interruptHandler)MK_FP(regsOfDebuggee.es, (unsigned)regsOfDebuggee.ebx);
}
