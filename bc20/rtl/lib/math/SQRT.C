/* opts: -B -O -Z -zR* -zTDATA */
/* library: MATH */
/* The square root. */
#include <math.h>
#include <_math.h>

static unsigned nan_sqrt[4] = { 0, 0, 0x0020, NAN_HIGH };         /* not a number: argument below 0 */

/* sqrt: the square root of x */
double sqrt(double x)
{
    asm fld     qword ptr x
    asm mov     ax, word ptr x+6
    asm shl     ax, 1
    asm jz      done
    asm jc      negative
    asm fsqrt
done:
    return;
negative:
    asm fstp    st(0)
    return _matherr(DOMAIN, "sqrt", &x, NULL, *(double *) nan_sqrt);
}
