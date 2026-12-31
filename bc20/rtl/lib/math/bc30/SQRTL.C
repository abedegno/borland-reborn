/* opts: -B -O -Z -zR* -zTDATA */
/* library: MATH */
/* The square root of a long double. */
#include <math.h>
#include <_math.h>

static unsigned nan_sqrt[5] = { 0, 0, 0, 0xC001, 0x7FFF };       /* not a number: argument below 0 */

/* sqrtl: the square root of x */
long double sqrtl(long double x)
{
    asm fld     tbyte ptr x
    asm mov     ax, word ptr x+8
    asm shl     ax, 1
    asm jz      done
    asm jc      negative
    asm fsqrt
done:
    return;
negative:
    asm fstp    st(0)
    return __matherrl(DOMAIN, "sqrtl", &x, NULL, *(long double *) nan_sqrt);
}
