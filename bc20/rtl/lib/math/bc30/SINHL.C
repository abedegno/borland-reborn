/* opts: -B -O -Z -zR* -zTDATA */
/* library: MATH */
/* The hyperbolic sine of a long double. */
#include <math.h>
#include <_math.h>

/* sinhl: (exp(x) - exp(-x)) / 2 */
long double sinhl(long double x)
{
    asm fld1
    asm mov     ax, 7FFFh
    asm fchs                            /* -1, the power of two that halves */
    asm mov     dx, word ptr x+8
    asm and     ax, dx
    asm fld     tbyte ptr x
    asm cmp     ax, 400Ch               /* 8192 or more */
    asm jae     large
    asm fabs
    asm cmp     ax, 3FFDh               /* 0.3465, half the logarithm of 2 */
    asm jb      compared
    asm ja      regular
    asm cmp     word ptr x+6, 0B168h
compared:
    asm jb      small
regular:
    __expld();
    asm fld1
    asm fdiv    st, st(1)
    asm fsub
    asm fscale
scaled:
    asm fstp    st(1)
    asm or      dh, dh
    asm jns     done
    asm fchs
done:
    return;
large:
    asm ja      overflow
    asm cmp     word ptr x+6, 0B172h
    asm jb      regular                 /* bug: fabs was skipped, but the sign is put on again */
overflow:
    POP_BOTH
    return __matherrl(OVERFLOW, "sinhl", &x, NULL, (_DX & 0x8000) ? -_LHUGE_VAL : _LHUGE_VAL);
small:                                  /* where the subtraction would lose digits: y = exp(x) - 1, */
    asm cmp     ax, 3FDEh               /* y + y / (y + 1); below 2^-33 sinhl(x) is x */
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
