/* opts: -O -Z -zR* -zTDATA */
/* library: MATH */
/* Powers of ten, as a double. */
#include <math.h>
#include <_math.h>

/* pow10: 10 to the power p */
double pow10(int p)
{
    return __pow10(p);
}
