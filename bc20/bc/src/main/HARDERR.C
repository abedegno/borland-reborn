/* target: seg076 */
/* compiler: TC201 */
/* opts: -mm -p -O -Z */
/* in 3.0: 1 at 1C05 */
/* HARDERR.C: the critical errors of DOS, interrupt 24h, for a handler in C.  The run-time library's harderr(), hardresume() and
   hardretn() (rtl/lib/clib/HARDERR.C) as pascal functions. */
#include "VECTORS.H"

#ifdef BC30
/* the library's own functions do it, and need not be changed */
extern void far cdecl harderr(errorHandler newHandler);
extern void far cdecl hardresume(int action);
extern void far cdecl hardretn(int error);

void setErrorHandler(errorHandler newHandler)
{
	harderr(newHandler);
}

void answerDos(int action)
{
	hardresume(action);
}

void failDosCall(int unused)
{
	hardretn(unused);
}
#else
#define GET_VERIFY	0x54			/* a DOS function */
extern int DOS_CALL_AH(int function, unsigned dx, unsigned al);

static errorHandler handler;
static unsigned savedStack;		/* where fromDos has pushed the registers */

/* DOS gives the error in DI, the drive or a flag in AX and the header of the device in BP:SI.  What the handler returns goes back
   to DOS in AX. */
static void interrupt fromDos(unsigned bp, unsigned di, unsigned si, unsigned ds, unsigned es,
	unsigned dx, unsigned cx, unsigned bx, unsigned ax)
{
	asm mov	ax, sp
	asm mov	savedStack, ax
	ax = handler(di & 0xFF, ax, bp, si);
}

void setErrorHandler(errorHandler newHandler)
{
	handler = newHandler;
	RTL_SETVECT(CRITICAL_ERROR, fromDos);
}

/* leaves the handler for DOS, with an action (FAIL_CALL ...) */
void answerDos(int action)
{
	asm mov	ax, action
	asm mov	sp, savedStack
	asm pop	bp
	asm pop	di
	asm pop	si
	asm pop	ds
	asm pop	es
	asm pop	dx
	asm pop	cx
	asm pop	bx
	asm inc	sp				/* AX has the action */
	asm inc	sp
	asm iret
}

/* Leaves the handler for the program, as if its call of DOS had failed: behind the nine registers of fromDos and the return
   into DOS lie the program's registers at its INT 21h.
   bug (read, not run): the program gets an address on the stack as the error in AX: what the last push left is popped into it. */
void failDosCall(int unused)
{
	asm mov	ax, unused			/* match: and not used */
	asm mov	sp, savedStack
	asm mov	ax, sp
	asm add	ax, 26
	asm mov	sp, ax
	asm push ax
	asm mov	bp, sp
	DOS_CALL_AH(GET_VERIFY, 0, 0);		/* any call above 0Ch makes DOS stable again */
	asm or	byte ptr [bp+22], 1		/* the carry flag of the program */
	asm pop	ax
	asm pop	bx
	asm pop	cx
	asm pop	dx
	asm pop	si
	asm pop	di
	asm pop	bp
	asm pop	ds
	asm pop	es
	asm iret
}
#endif
