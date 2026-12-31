/* opts: -B -O -Z -zR* -zTDATA */
/* library: MATH */
/* The arc tangent of a long double. */
#include <math.h>
#include <_math.h>

/* atanl: the angle whose tangent is x, -pi/2 to pi/2 */
long double atanl(long double x)
{
    asm fld     tbyte ptr x
    SHORTCUT(FAST_ATAN);
}
