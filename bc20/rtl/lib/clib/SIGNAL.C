/* opts: -O -Z -k- */
/* SIGNAL.C: signal() and raise(), and the interrupt handlers that raise signals */
#include <process.h>
#include <errno.h>
#include <dos.h>
#include <signal.h>
#include <_process.h>
#include <_intr.h>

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
#ifdef BC30
static char int23_taken = 0;		/* old_int23 is known */
#endif
static char ptr_set = 0;		/* __SignalPtr is set */
static handler handlers[NSIGNALS] = { SIG_DFL, SIG_DFL, SIG_DFL, SIG_DFL, SIG_DFL, SIG_DFL };
static unsigned char signals[NSIGNALS] = { SIGINT, SIGILL, SIGFPE, SIGSEGV, SIGTERM, SIGABRT };
static unsigned char raise_codes[NSIGNALS] = { 0, ILLEXPLICIT, EXPLICITGEN, SEGVEXPLICIT, 0, 0 };
static void interrupt (far *old_int5)();
#ifdef BC30
static void interrupt (far *old_int23)();
#endif

#ifdef TC101
/* match: with these declarations the compiler pushes the segment of a handler as a constant, not CS */
static void interrupt far bound_check(unsigned bp, unsigned di, unsigned si, unsigned ds,
	unsigned es, unsigned dx, unsigned cx, unsigned bx, unsigned ax, unsigned char far *csip);
static void interrupt far bad_opcode(unsigned bp);
static void interrupt far divide_error(unsigned bp);
static void interrupt far int_overflow(unsigned bp);
static void interrupt far ctrl_c(void);
#endif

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
#ifdef BC30
		setvect(0x23, VECTOR(old_int23));	/* bug: the same */
#endif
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
#ifdef BC30
	if (sig == SIGINT) {
		if (!int23_taken) {
			old_int23 = getvect(0x23);
			int23_taken = 1;
		}
		if (func == SIG_DFL)	/* bug: this keeps only the offset of the old handler's address */
			setvect(0x23, VECTOR(old_int23));
		else
			setvect(0x23, VECTOR(ctrl_c));
	}
#else
	if (sig == SIGINT)
		setvect(0x23, VECTOR(ctrl_c));
#endif
	else if (sig == SIGFPE) {
		setvect(0, VECTOR(divide_error));
		setvect(4, VECTOR(int_overflow));
	} else if (sig == SIGSEGV) {
		if (!int5_taken) {
			old_int5 = getvect(5);
			setvect(5, VECTOR(bound_check));
			int5_taken = 1;
		}
	} else if (sig == SIGILL)
		setvect(6, VECTOR(bad_opcode));
	return old;
}

int raise(int sig)	/* does what sig is set to do: 0, or 1 for an unknown signal */
{
	int i;
	handler h;

	if ((i = sigindex(sig)) == -1)
		return 1;
	if ((h = handlers[i]) != SIG_IGN) {
		if (h == SIG_DFL) {
			switch (sig) {
			case SIGABRT:
				_exit(3);	/* does not return */
			case SIGINT:
				geninterrupt(0x23);
#ifdef BC30
				_AX = 0x4C03;	/* the handler came back: leave with 3 */
				geninterrupt(0x21);
#else
				break;
#endif
			default:
				_exit(1);
			}
		} else {
			handlers[i] = SIG_DFL;
			(*h)(sig, raise_codes[i]);
		}
	}
	return 0;
}
