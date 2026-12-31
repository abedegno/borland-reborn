/* opts: -O -Z -rd -zR* -zTDATA */
/* opts30: -O -Z -zR* -zTDATA */
/* library: MATH */
/* cc: TC101 */
/* Turbo C++ 1.01's compiler shows here: it stores the far pointer in `*end =` offset first,
   where BC 2.0's stores the segment first. */
/* The number at the start of a string. */
#include <errno.h>
#ifdef BC30     /* match: the order of the declarations */
#include <_math.h>
#endif
#include <math.h>
#include <stdlib.h>
#include <_math.h>

/* next: the next character of the string *s, -1 at its end */
static int near next(char **s)
{
    register int c;

    return (c = *(*s)++) == 0 ? -1 : c;
}

/* back: puts it back */
static void near back(int c, char **s)
{
    --*s;
}

#ifndef BC30

/* strtod: the number at the start of s; *end is where it ends */
double strtod(const char *s, register char **end)
{
    int count = 0, status;
    long double value;

    value = _scantod((int near (*)(void *)) next, (void near (*)(int, void *)) back, &s, 0x7FFF, &count, &status);
    if (status <= 0) s -= count;        /* no number: back to where it started */
    else if (status == 2) errno = ERANGE;
    if (end) *end = (char *) s;
    return __ldtrunc(1, value, HUGE_VAL);
}

#else

/* _strtold: the number at the start of s; *end is where it ends */
long double _strtold(const char *s, char **end)
{
    int count = 0, status;
    long double value;

    value = _scantod((int near (*)(void *)) next, (void near (*)(int, void *)) back, &s, 0x7FFF, &count, &status);
    if (status <= 0) s -= count;        /* no number: back to where it started */
    else if (status == 2) errno = ERANGE;
    if (end) *end = (char *) s;
    return value;
}

/* strtod: the same for a double */
double strtod(const char *s, char **end)
{
    return __ldtrunc(1, _strtold(s, end), HUGE_VAL);
}

#endif
