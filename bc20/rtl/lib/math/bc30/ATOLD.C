/* opts: -O -Z -zR* -zTDATA */
/* library: MATH */
/* Text to a long double. */
#include <math.h>

long double _strtold(const char *s, char **end);         /* STRTOD.C */

/* _atold: the number at the start of s */
long double _atold(const char *s)
{
    return _strtold(s, 0);
}
