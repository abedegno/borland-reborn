/* opts: -O -Z -zR* -zTDATA */
/* library: MATH */
/* Powers of ten, as a long double. */
#include <math.h>
#include <_math.h>

/* pow10l: 10 to the power p */
long double pow10l(int p)
{
    return __pow10(p);
}
