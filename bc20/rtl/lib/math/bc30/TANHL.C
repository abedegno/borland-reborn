/* opts: -B -O -Z -zR* -zTDATA */
/* library: MATH */
/* The hyperbolic tangent of a long double. */
#include <math.h>
#include <_math.h>

/* tanhl: (exp(x) - exp(-x)) / (exp(x) + exp(-x)) */
long double tanhl(long double x)
{
    asm fld     tbyte ptr x
    asm sub     dh, dh
    asm mov     cx, word ptr x+8
    asm shl     cx, 1
    asm rcr     dh, 1                   /* the sign */
    asm cmp     cx, 8008h               /* above 32 the answer is 1 */
    asm fabs
    asm ja      one
    asm cmp     cx, 7FF8h
    asm jb      small
    SHORTCUT(FAST_EXP);
    asm fld1
    asm fdiv    st, st(1)
    asm fld     st(1)
    asm fsub    st, st(1)
    asm fxch
    asm fadd    st, st(2)
    asm fdiv
    asm fstp    st(1)
sign:
    asm or      dh, dh
    asm jns     done
    asm fchs
done:
    return;
one:
    asm fstp    st(0)
    asm fld1
    asm jmp     sign
small:                                  /* y = exp(2x) - 1, y / (y + 2); below 2^-33 x itself */
    asm cmp     cx, 7FBCh
    asm jb      sign
    asm fld1
    asm fxch
    asm fscale
    asm fldl2e
    asm fmul
    asm f2xm1
    asm fxch
    asm fld1
    asm fadd
    asm fadd    st, st(1)
    asm fdiv
    asm jmp     sign
}
