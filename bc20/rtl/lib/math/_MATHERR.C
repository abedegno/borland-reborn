/* opts: -O -Z -rd -zR* -zTDATA */
/* opts30: -O -Z -zR* -zTDATA */
/* library: MATH */
/* windows: -WE -O -Z */
/* cc: TC101 */
/* Turbo C++ 1.01's compiler shows here: it stores the far pointer in `e.name = name` offset first,
   where BC 2.0's stores the segment first. */
/* Where the math functions report their errors. */
#ifndef BC30
#include <errno.h>
#endif
#include <math.h>
#ifdef BC30
extern char *_mathwhy[];                /* MATHWHY.C */
#define whyS _mathwhy
#endif
#include <stdio.h>
#include <stddef.h>
#ifdef BC30     /* match: the order of the declarations */
#include <errno.h>
#endif
#include <_rtldll.h>
#ifdef _Windows
#include <_winrtl.h>
#endif

/* match: DOS's compiler keeps arg2 in a register, that of the library for Windows arg1 */
#ifdef _Windows
#define REGISTER
#else
#define REGISTER register
#endif

#ifndef BC30
char *whyS[] = { "DOMAIN", "SING", "OVERFLOW", "UNDERFLOW", "TLOSS", "PLOSS" };
#endif

/* _matherr: asks matherr what to do about an error in the function name; if it does not deal with it,
   prints a message and sets errno. Returns the function's result. */
double _FARFUNC _matherr(register _mexcep why, char *name, double *arg1, REGISTER double *arg2, double retval)
{
    struct exception e;
#ifdef _Windows
    char message[80];
#endif

    e.type = why;
    e.name = name;
    e.arg1 = arg1 == NULL ? 0.0 : *arg1;
    e.arg2 = arg2 == NULL ? 0.0 : *arg2;
    e.retval = retval;
    if (matherr(&e) == 0) {
        /* bug: whyS has no text for STACKFAULT, the seventh error of math.h */
#ifdef _Windows
        sprintf(message, "%s: %s error\n", name, whyS[why - 1]);
#ifndef BC30
        _errorBox(message);
#endif
#else
        fprintf(stderr, "%s: %s error\n", name, whyS[why - 1]);
#endif
        errno = why == OVERFLOW || why == UNDERFLOW ? ERANGE : EDOM;
#if defined(BC30) && defined(_Windows)
        _errorBox(message);
#endif
    }
    return e.retval;
}
