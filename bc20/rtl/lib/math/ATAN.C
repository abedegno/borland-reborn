/* opts: -B -O -Z -zR* -zTDATA */
/* library: MATH */
/* windows: -WE -B -Tm2 -O -Z */
/* The arc tangent. */
#include <math.h>
#include <_math.h>

/* atan: the angle whose tangent is x, -pi/2 to pi/2 */
double atan(double x)
{
    asm fld     qword ptr x
    SHORTCUT(FAST_ATAN);
}
