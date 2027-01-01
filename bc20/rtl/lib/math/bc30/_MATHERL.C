/* opts: -O -Z -zR* -zTDATA */
/* library: MATH */
/* Where the math functions of long doubles report their errors. */
#include <math.h>
extern char *_mathwhy[];                /* MATHWHY.C */
#include <stdio.h>
#include <stddef.h>
#include <errno.h>                      /* match: the order of the declarations */
#ifdef _Windows
#include <_winrtl.h>
#include <_rtldll.h>
#endif

/* __matherrl: asks _matherrl what to do about an error in the function name; if it does not deal with it,
   prints a message and sets errno. Returns the function's result. */
long double _FARFUNC __matherrl(register _mexcep why, char *name, long double *arg1, register long double *arg2,
                       long double retval)
{
    struct _exceptionl e;
#ifdef _Windows
    char message[80];
#endif

    e.type = why;
    e.name = name;
    e.arg1 = arg1 == NULL ? 0.0 : *arg1;
    e.arg2 = arg2 == NULL ? 0.0 : *arg2;
    e.retval = retval;
    if (_matherrl(&e) == 0) {
#ifdef _Windows
        sprintf(message, "%s: %s error\n", name, _mathwhy[why - 1]);
#else
        fprintf(stderr, "%s: %s error\n", name, _mathwhy[why - 1]);
#endif
        errno = why == OVERFLOW || why == UNDERFLOW ? ERANGE : EDOM;
#ifdef _Windows
        _errorBox(message);
#endif
    }
    return e.retval;
}
