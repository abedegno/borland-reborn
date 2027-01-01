/* opts: -WE -O -Z */
/* rtldll30: -P -WDE -O1 */
/* library: CWIN */
/* SIGNAL.C: signal() and raise(). No interrupts are taken: only floating point errors come from outside, by
   _FpeHandler. */
#include <dos.h>
#include <errno.h>
#include <float.h>
#include <signal.h>
#include <string.h>
#include <_winrtl.h>
#include <_rtldll.h>

#ifdef __cplusplus
extern "C" void _FARFUNC _FpeHandler(int type);
extern "C" void _FpeDefault(int type);
#endif

typedef void (*handler)(int);
typedef void (*handler2)(int, int);     /* it gets what is wrong, too */

#ifndef BC30
extern handler __SignalPtr;             /* signal's address, once it has been called */
#endif

#define SEGVEXPLICIT    11              /* the second argument of a handler: SIGSEGV by raise(), */
#define ILLEXPLICIT     21              /* SIGILL */

#define NSIGNALS 6

/* where each signal is in the tables */
enum { INT_X, ILL_X, FPE_X, SEGV_X, TERM_X, ABRT_X };

#ifndef BC30
static char ptr_set = 0;                /* __SignalPtr is set */
#endif
static handler handlers[NSIGNALS] = { SIG_DFL, SIG_DFL, SIG_DFL, SIG_DFL, SIG_DFL, SIG_DFL };
#ifdef _RTLDLL
static unsigned handler_ds[NSIGNALS] = { 0 };   /* the data segment of each handler's program */
#endif
static unsigned char signals[NSIGNALS] = { SIGINT, SIGILL, SIGFPE, SIGSEGV, SIGTERM, SIGABRT };
static unsigned char raise_codes[NSIGNALS] = { 0, ILLEXPLICIT, FPE_EXPLICITGEN, SEGVEXPLICIT, 0, 0 };

static int sigindex(int sig)            /* sig's place in the tables, or -1 */
{
    int i;

    for (i = 0; i < NSIGNALS; i++)
        if (signals[i] == sig)
            return i;
    return -1;
}

void (*_FARFUNC signal(int sig, void (*func)(int)))(int)    /* sets the function that handles sig: the one before, or SIG_ERR */
{
    int i;
    handler old;

#ifndef BC30
    if (!ptr_set) {
        __SignalPtr = (handler) signal;
        ptr_set = 1;
    }
#endif
    if ((i = sigindex(sig)) == -1) {
        errno = EINVAL;
        return (handler)SIG_ERR;
    }
    old = handlers[i];
    handlers[i] = func;
#ifdef _RTLDLL
    handler_ds[i] = _SS;                /* a program's data is in its stack's segment */
#endif
    return old;
}

/* What WIN87EM calls the floating point errors; float.h has names for some, and another for 0x87 */
#define FPE_DENORMAL        0x82
#define FPE_UNEMULATED      0x87
#define FPE_SQRTNEG         0x88
#define FPE_STACKOVERFLOW   0x8A
#define FPE_STACKUNDERFLOW  0x8B

/* The message begins as FPE_SQRTNEG's, which has the longest text; the others are copied over it. */
#define FPE_PREFIX "Floating Point: "
static char fpe_message[] = FPE_PREFIX "Square Root of Negative Number";
#define FPE_TEXT (fpe_message + sizeof(FPE_PREFIX) - 1)

void _FpeDefault(int type)              /* what a floating point error does when the program has no handler */
{
    switch (type) {
    case FPE_INVALID:
        strcpy(FPE_TEXT, "Invalid");
        break;
    case FPE_DENORMAL:
#ifdef BC30
        strcpy(FPE_TEXT, "DeNormal");
#else
        strcpy(FPE_TEXT, "DeNoraml");   /* bug: the spelling */
#endif
        break;
    case FPE_ZERODIVIDE:
        strcpy(FPE_TEXT, "Divide by Zero");
        break;
    case FPE_OVERFLOW:
        strcpy(FPE_TEXT, "Overflow");
        break;
    case FPE_UNDERFLOW:
        strcpy(FPE_TEXT, "Underflow");
        break;
    case FPE_INEXACT:
        strcpy(FPE_TEXT, "Inexact");
        break;
    case FPE_UNEMULATED:
        strcpy(FPE_TEXT, "Unemulated");
        break;
    case FPE_STACKOVERFLOW:
        strcpy(FPE_TEXT, "Stack Overflow");
        break;
    case FPE_STACKUNDERFLOW:
        strcpy(FPE_TEXT, "Stack Underflow");
        break;
    case FPE_EXPLICITGEN:
        strcpy(FPE_TEXT, "Exception Raised");
        break;
    }
    _errorExitBox(fpe_message, 3);
}

static void default_action(int sig)     /* what raise does when the program has no handler */
{
    switch (sig) {
    case SIGABRT:
        _errorExitBox("Program Aborted", 3);
        break;
    case SIGINT:
        geninterrupt(0x23);
        break;
    case SIGILL:
        _errorExitBox("Illegal Instruction", 1);
        break;
    case SIGSEGV:
        _errorExitBox("Segment Violation", 1);
        break;
    case SIGFPE:
        _errorExitBox("Floating Point Trap", 1);
        break;
    case SIGTERM:
        _errorExitBox("Program Terminated", 1);
        break;
    default:
        _errorExitBox("Abnormal Program Termination", 1);
        break;
    }
}

#ifndef BC30
static void far unused(void)            /* match: nothing calls it */
{
}
#endif

/* bug in the DLL: the handler gets a byte of its own program's data instead of the code from raise_codes,
   because DS is set before that is read */
int _FARFUNC raise(int sig)      /* does what sig is set to do: 0, or 1 for an unknown signal */
{
    int i;
    handler h;
#ifdef _RTLDLL
    unsigned own_ds;
#endif

    if ((i = sigindex(sig)) == -1)
        return 1;
    if ((h = handlers[i]) != SIG_IGN) {
        if (h == SIG_DFL) {
            if (sig == SIGFPE)
                _FpeDefault(FPE_EXPLICITGEN);
            else
                default_action(sig);
        } else {
            handlers[i] = SIG_DFL;
#ifdef _RTLDLL
            own_ds = _DS;
            _DS = handler_ds[i];
            (*(handler2)h)(sig, raise_codes[i]);
            _DS = own_ds;
#else
            (*(handler2)h)(sig, raise_codes[i]);
#endif
        }
    }
    return 0;
}

/* Where FPERR.ASM brings WIN87EM's errors.
   bug: when _FpeDefault comes back, the handler that is not there is called. It does not come back. */
void _FARFUNC _FpeHandler(int type)
{
    handler h;
#ifdef _RTLDLL
    unsigned own_ds;
#endif

    if ((h = handlers[FPE_X]) != SIG_IGN) {
        if (h == SIG_DFL || h == SIG_ERR)
            _FpeDefault(type);
        handlers[FPE_X] = SIG_DFL;
#ifdef _RTLDLL
        own_ds = _DS;
        _DS = handler_ds[FPE_X];
        (*(handler2)h)(SIGFPE, type);
        _DS = own_ds;
#else
        (*(handler2)h)(SIGFPE, type);
#endif
    }
}
