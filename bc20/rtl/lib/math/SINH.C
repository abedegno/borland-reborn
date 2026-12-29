/* opts: -B -O -Z -zR* -zTDATA */
/* library: MATH */
/* windows: -WE -B -Tm2 -O -Z */
/* The hyperbolic sine. */
#include <math.h>
#include <_math.h>

/* sinh: (exp(x) - exp(-x)) / 2 */
double sinh(double x)
{
    asm fld1
    asm mov     ax, 7FFFh
    asm fchs                            /* -1, the power of two that halves */
    asm mov     dx, word ptr x+6
    asm and     ax, dx
    asm fld     qword ptr x
    asm cmp     ax, 4086h
    asm jae     large
    asm fabs
    asm cmp     ax, 3FD6h
    asm jb      small
regular:
    SHORTCUT(FAST_EXP);
    asm fld1
    asm fdiv    st, st(1)
    asm fsub
    asm fscale
scaled:
    asm fstp    st(1)
    asm test    dh, 80h
    asm jz      done
    asm fchs
done:
    return;
large:
    asm ja      overflow
    asm cmp     word ptr x+4, 33CEh     /* 710.475: sinh is just below the largest double */
    asm jb      regular                 /* bug: fabs was skipped, but the sign is put on again */
overflow:
    asm fcompp
    return _matherr(OVERFLOW, "sinh", &x, NULL, (_DX & 0x8000) ? -HUGE_VAL : HUGE_VAL);
small:                                  /* where the subtraction would lose digits: y = exp(x) - 1, */
    asm cmp     ax, 3DE0h               /* y + y / (y + 1); below 2^-33 sinh(x) is x */
    asm jb      scaled
    asm fldl2e
    asm fmul
    asm f2xm1
    asm fld1
    asm fadd    st, st(1)
    asm fdivr   st, st(1)
    asm fadd
    asm fscale
    asm jmp     scaled
}
