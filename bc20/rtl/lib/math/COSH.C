/* opts: -B -O -Z -zR* -zTDATA */
/* library: MATH */
/* windows: -WE -B -Tm2 -O -Z */
/* The hyperbolic cosine. */
#include <math.h>
#include <_math.h>

/* cosh: (exp(x) + exp(-x)) / 2 */
double cosh(double x)
{
    asm fld1
    asm mov     ax, 7FFFh
    asm fchs                            /* -1, the power of two that halves */
    asm and     ax, word ptr x+6
    asm fld     qword ptr x
    asm cmp     ax, 4086h
    asm jae     large
    asm cmp     ax, 3F20h
    asm jb      small
regular:
    SHORTCUT(FAST_EXP);
    asm fld1
    asm fdiv    st, st(1)
    asm fadd
    asm fscale
    asm fstp    st(1)
done:
    return;
large:
    asm ja      overflow
    asm cmp     word ptr x+4, 33CEh     /* 710.475: cosh is just below the largest double */
    asm jb      regular
overflow:
    asm fcompp
    return _matherr(OVERFLOW, "cosh", &x, NULL, HUGE_VAL);
small:                                  /* 1 + x * x / 2 */
    asm fmul    st, st(0)
    asm fscale
    asm fsubr
    asm jmp     done
}
