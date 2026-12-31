/* opts: -B -O -Z -zR* -zTDATA */
/* library: MATH */
/* The hypotenuse. */
#include <math.h>
#include <_math.h>

/* hypot: the square root of x * x + y * y */
double hypot(double x, double y)
{
    asm fld     qword ptr x
    asm mov     ax, word ptr x+6
    asm fmul    st, st(0)
    asm shl     ax, 1
    asm cmp     ax, 0FFE0h              /* infinite, or not a number */
    asm jae     x_bad
    asm fld     qword ptr y
    asm mov     ax, word ptr y+6
    asm fmul    st, st(0)
    asm shl     ax, 1
    asm cmp     ax, 0FFE0h
    asm jae     y_bad
    asm fadd
    asm fsqrt
#ifdef BC30
    asm je      x_bad                   /* bug: never so, for the flags are still those of y's exponent */
#endif
    return;
y_bad:
    asm fstp    st(0)
x_bad:
    asm fstp    st(0)
    return _matherr(OVERFLOW, "hypot", &x, &y, HUGE_VAL);
}
