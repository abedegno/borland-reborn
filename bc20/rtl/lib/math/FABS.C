/* opts: -B -O -Z -zR* -zTDATA */
/* library: MATH */
/* The absolute value. */
#include <math.h>
#include <_math.h>
#undef fabs

/* fabs: x without its sign */
double fabs(double x)
{
    asm fwait                           /* the caller may still be storing x */
    asm and     byte ptr x+7, 7Fh
    asm fld     qword ptr x
}
