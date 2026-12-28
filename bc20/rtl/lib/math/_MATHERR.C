/* opts: -O -Z -rd -zR* -zTDATA */
/* library: MATH */
/* cc: TC101 */
/* Turbo C++ 1.01's compiler shows here: it stores the far pointer in `e.name = name` offset first,
   where BC 2.0's stores the segment first. */
/* Where the math functions report their errors. */
#include <errno.h>
#include <math.h>
#include <stdio.h>
#include <stddef.h>

char *whyS[] = { "DOMAIN", "SING", "OVERFLOW", "UNDERFLOW", "TLOSS", "PLOSS" };

/* _matherr: asks matherr what to do about an error in the function name; if it does not deal with it,
   prints a message and sets errno. Returns the function's result. */
double _matherr(register _mexcep why, char *name, double *arg1, register double *arg2, double retval)
{
    struct exception e;

    e.type = why;
    e.name = name;
    e.arg1 = arg1 == NULL ? 0.0 : *arg1;
    e.arg2 = arg2 == NULL ? 0.0 : *arg2;
    e.retval = retval;
    if (matherr(&e) == 0) {
        /* bug: whyS has no text for STACKFAULT, the seventh error of math.h */
        fprintf(stderr, "%s: %s error\n", name, whyS[why - 1]);
        errno = why == OVERFLOW || why == UNDERFLOW ? ERANGE : EDOM;
    }
    return e.retval;
}
