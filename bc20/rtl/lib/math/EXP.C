/* opts: -B -O -Z -zR* -zTDATA */
/* library: MATH */
/* windows: -WE -B -Tm2 -O -Z */
/* The exponential function. */
#include <math.h>
#include <_math.h>

/* exp: e to the power x */
double exp(double x)
{
    register int why;

    asm fld     qword ptr x
    asm mov     ax, 7FFFh
    asm and     ax, word ptr x+6
    asm cmp     ax, 4086h
    asm jae     large
regular:
    SHORTCUT(FAST_EXP);
    return;
large:
    asm mov     ax, 0FFFFh
    asm ja      check
    asm mov     ax, word ptr x+4
check:
    asm test    byte ptr x+7, 80h
    asm jnz     negative
    asm cmp     ax, 2E42h               /* 709.78, the logarithm of the largest double */
    asm jb      regular
    why = OVERFLOW;
    goto error;
negative:
    asm cmp     ax, 232Bh               /* -708.396, that of the smallest */
    asm jb      regular
    why = UNDERFLOW;
error:
    asm fstp    st(0)
    return _matherr(why, "exp", &x, NULL, why == UNDERFLOW ? 0.0 : HUGE_VAL);
}
