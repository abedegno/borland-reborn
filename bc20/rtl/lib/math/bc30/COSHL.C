/* opts: -B -O -Z -zR* -zTDATA */
/* library: MATH */
/* The hyperbolic cosine of a long double. */
#include <math.h>
#include <_math.h>

/* coshl: (exp(x) + exp(-x)) / 2 */
long double coshl(long double x)
{
    register int why;

    asm fld1
    asm mov     ax, 7FFFh
    asm fchs                            /* -1, the power of two that halves */
    asm and     ax, word ptr x+8
    asm fld     tbyte ptr x
    asm cmp     ax, 400Ch               /* 8192 or more */
    asm jae     large
    asm cmp     ax, 3FF2h               /* below 2^-13 */
    asm jb      small
regular:
    __expld();
    asm fld1
    asm fdiv    st, st(1)
    asm fadd
    asm fscale
    asm fstp    st(1)
done:
    return;
large:                                  /* bug: as in expl, so far below 0 the result is 0 */
    asm mov     ax, 0FFFFh
    asm ja      check
    asm mov     ax, word ptr x+6
check:
    asm test    byte ptr x+9, 80h
    asm jnz     negative
    asm cmp     ax, 0B172h              /* 11356.5, the logarithm of the largest long double */
    asm jb      regular
    why = OVERFLOW;
    goto error;
negative:
    asm cmp     ax, 0B16Ch              /* -11355.1, that of the smallest */
    asm jb      regular
    why = UNDERFLOW;
error:
    POP_BOTH
    return __matherrl(why, "coshl", &x, NULL, why == UNDERFLOW ? 0.0 : _LHUGE_VAL);
small:                                  /* 1 + x * x / 2; bug: x is on the stack already, and with it there twice
                                           this makes something near -x, and leaves the -1 */
    asm fld     tbyte ptr x
    asm fmul    st, st(0)
    asm fscale
    asm fsubr
    asm jmp     done
}
