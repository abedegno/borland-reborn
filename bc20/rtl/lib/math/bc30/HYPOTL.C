/* opts: -B -O -Z -zR* -zTDATA */
/* library: MATH */
/* The hypotenuse, of long doubles. */
#include <math.h>
#include <_math.h>

/* hypotl: the square root of x * x + y * y */
long double hypotl(long double x, long double y)
{
    asm fld     tbyte ptr x
    asm mov     ax, word ptr x+8
    asm and     ax, 7FFFh
    asm cmp     ax, 5FFEh               /* the square would be too large */
    asm jae     x_bad
    asm fmul    st, st(0)
    asm fld     tbyte ptr y
    asm mov     ax, word ptr y+8
    asm and     ax, 7FFFh
    asm cmp     ax, 5FFEh
    asm jae     y_bad
    asm fmul    st, st(0)
    asm fadd
    asm fsqrt
    return;
y_bad:
    asm fstp    st(0)
x_bad:
    asm fstp    st(0)
    return __matherrl(OVERFLOW, "hypotl", &x, &y, _LHUGE_VAL);
}
