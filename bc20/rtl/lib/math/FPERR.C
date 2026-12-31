/* opts: -O -Z -zR* -zTDATA */
/* library: MATH */
/* cc: TC101 */
/* Turbo C++ 1.01's compiler shows here: it stores the far pointer in `number =` offset first,
   where BC 2.0's stores the segment first. */
/* What happens on a floating-point exception. */
#include <float.h>
#include <signal.h>
#include <stdio.h>
#include <stdlib.h>
#include <_math.h>

typedef void (*handler)(int, int);

extern handler (*__SignalPtr)(int, handler);   /* signal, when the program uses it */

static struct {
    int code;                           /* what a SIGFPE handler gets */
    char *text;
} errors[7] = {
    { FPE_INVALID,        "Domain" },
    { 0x82,               "Denormal" },
    { FPE_ZERODIVIDE,     "Divide by 0" },
    { FPE_OVERFLOW,       "Overflow" },
    { FPE_UNDERFLOW,      "Underflow" },
    { FPE_INEXACT,        "Partial loss of precision" },
    { FPE_STACKFAULT,     "Stack fault" }
};

/* _fperror: SS:BX points to the exception's number, 1 to 7. Calls the program's SIGFPE handler;
   without one, prints a message and aborts. */
void near _fperror(void)
{
    int far *number = (int _ss *) _BX;
    handler h;

    if (__SignalPtr) {
        h = (*__SignalPtr)(SIGFPE, (handler) SIG_DFL);
        (*__SignalPtr)(SIGFPE, h);
#ifdef BC30     /* match: the same with one jump more */
        if (h != (handler) SIG_IGN) {
            if (h == (handler) SIG_DFL) goto message;
            (*__SignalPtr)(SIGFPE, (handler) SIG_DFL);
            (*h)(SIGFPE, errors[*number - 1].code);
            return;
        }
        return;
    }
message:
#else
        if (h == (handler) SIG_IGN) return;
        if (h) {
            (*__SignalPtr)(SIGFPE, (handler) SIG_DFL);
            (*h)(SIGFPE, errors[*number - 1].code);
            return;
        }
    }
#endif
    fprintf(stderr, "Floating point error: %s.\n", errors[*number - 1].text);
    abort();
}
