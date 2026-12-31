/* opts: -B -O -Z -zR* -zTDATA */
/* library: MATH */
/* The absolute value of a long double. */
#include <math.h>
#include <_math.h>

/* fabsl: x without its sign */
long double fabsl(long double x)
{
    asm fld     tbyte ptr x
    asm fabs
}
