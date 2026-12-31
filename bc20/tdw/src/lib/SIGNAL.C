/* opts: -W -O -Z */
/* SIGNAL.C: signal() and raise(), and the interrupt handlers that raise signals: the library's for Windows before Borland C++ 2.0. It still
   takes the interrupts, as the one for DOS does (../../../rtl/lib/clib/SIGNAL.C); the released one for Windows does not */
#include <signal.h>
#include <dos.h>
#include <errno.h>
#include <process.h>
#include <_process.h>

typedef void (*handler)();

/* The second argument of a handler: what raised the signal */
#define INTOVERFLOW	0x7E		/* SIGFPE: INTO, interrupt 4 */
#define INTDIV0		0x7F		/* SIGFPE: division by zero, interrupt 0 */
#define EXPLICITGEN	0x8C		/* SIGFPE by raise() */
#define SEGVBOUND	10		/* SIGSEGV: BOUND, interrupt 5 */
#define SEGVEXPLICIT	11		/* SIGSEGV by raise() */
#define ILLEXECUTION	20		/* SIGILL: bad opcode, interrupt 6 */
#define ILLEXPLICIT	21		/* SIGILL by raise() */

#define BOUND_OPCODE	0x62
#define NSIGNALS	6

/* where each signal is in the tables */
enum { INT_X, ILL_X, FPE_X, SEGV_X, TERM_X, ABRT_X };

static char int5_taken = 0;		/* interrupt 5 is ours, old_int5 the one before */
static char ptr_set = 0;		/* __SignalPtr is set */
static handler handlers[NSIGNALS] = { SIG_DFL, SIG_DFL, SIG_DFL, SIG_DFL, SIG_DFL, SIG_DFL };
static unsigned char signals[NSIGNALS] = { SIGINT, SIGILL, SIGFPE, SIGSEGV, SIGTERM, SIGABRT };
static unsigned char raise_codes[NSIGNALS] = { 0, ILLEXPLICIT, EXPLICITGEN, SEGVEXPLICIT, 0, 0 };
static void interrupt (far *old_int5)();

/* match: with these declarations the compiler pushes the segment of a handler as a constant, not CS */
static void interrupt far bound_check(unsigned bp, unsigned di, unsigned si, unsigned ds,
	unsigned es, unsigned dx, unsigned cx, unsigned bx, unsigned ax, unsigned char far *csip);
static void interrupt far bad_opcode(unsigned bp);
static void interrupt far divide_error(unsigned bp);
static void interrupt far int_overflow(unsigned bp);
static void interrupt far ctrl_c(void);

/* Interrupt 5: a failed BOUND, or the Print Screen key, which goes to the old handler */
static void interrupt far bound_check(unsigned bp, unsigned di, unsigned si, unsigned ds,
	unsigned es, unsigned dx, unsigned cx, unsigned bx, unsigned ax, unsigned char far *csip)
{
	handler h;

	if (*csip != BOUND_OPCODE)
		(*old_int5)();
	else if ((h = handlers[SEGV_X]) != SIG_IGN) {
		if (h == SIG_DFL || h == SIG_ERR)
			_exit(1);
		handlers[SEGV_X] = SIG_DFL;
		(*h)(SIGSEGV, SEGVBOUND, &bp);
	}
}

static void interrupt far bad_opcode(unsigned bp)	/* interrupt 6 */
{
	handler h;

	if ((h = handlers[ILL_X]) != SIG_IGN) {
		if (h == SIG_DFL || h == SIG_ERR)
			_exit(1);
		handlers[ILL_X] = SIG_DFL;
		(*h)(SIGILL, ILLEXECUTION, &bp);
	}
}

static void interrupt far divide_error(unsigned bp)	/* interrupt 0 */
{
	handler h;

	if ((h = handlers[FPE_X]) != SIG_IGN) {
		if (h == SIG_DFL || h == SIG_ERR)
			_exit(1);
		handlers[FPE_X] = SIG_DFL;
		(*h)(SIGFPE, INTDIV0, &bp);
	}
}

static void interrupt far int_overflow(unsigned bp)	/* interrupt 4 */
{
	handler h;

	if ((h = handlers[FPE_X]) != SIG_IGN) {
		if (h == SIG_DFL || h == SIG_ERR)
			_exit(1);
		handlers[FPE_X] = SIG_DFL;
		(*h)(SIGFPE, INTOVERFLOW, &bp);
	}
}

static void interrupt far ctrl_c(void)	/* interrupt 23h */
{
	handler h;

	if ((h = handlers[INT_X]) != SIG_IGN) {
		if (h == SIG_DFL || h == SIG_ERR)
			_exit(1);
		handlers[INT_X] = SIG_DFL;
		(*h)(SIGINT);
	}
}

static int sigindex(int sig)	/* sig's place in the tables, or -1 */
{
	int i;

	for (i = 0; i < NSIGNALS; i++)
		if (signals[i] == sig)
			return i;
	return -1;
}

void (*signal(int sig, void (*func)()))(int)	/* sets the function that handles sig, taking its interrupt: the one before, or SIG_ERR */
{
	register int i;
	handler old;

	if (!ptr_set) {
		__SignalPtr = (handler)signal;
		ptr_set = 1;
	}
	if ((i = sigindex(sig)) == -1) {
		errno = EINVAL;
		return SIG_ERR;
	}
	old = handlers[i];
	handlers[i] = func;
	if (sig == SIGINT)
		setvect(0x23, ctrl_c);
	else if (sig == SIGFPE) {
		setvect(0, divide_error);
		setvect(4, int_overflow);
	} else if (sig == SIGSEGV) {
		if (!int5_taken) {
			old_int5 = getvect(5);
			setvect(5, bound_check);
			int5_taken = 1;
		}
	} else if (sig == SIGILL)
		setvect(6, bad_opcode);
	return old;
}

static void default_action(int sig)	/* what raise does when the program has no handler */
{
	switch (sig) {
	case SIGABRT:
		_exit(3);	/* does not return */
	case SIGINT:
		geninterrupt(0x23);
		break;
	default:
		_exit(1);
	}
}

int raise(int sig)	/* does what sig is set to do: 0, or 1 for an unknown signal */
{
	int i;
	handler h;

	if ((i = sigindex(sig)) == -1)
		return 1;
	if ((h = handlers[i]) != SIG_IGN) {
		if (h == SIG_DFL) {
			default_action(sig);
		} else {
			handlers[i] = SIG_DFL;
			(*h)(sig, raise_codes[i]);
		}
	}
	return 0;
}
