/* opts: -B -O -Z -zR* -zTDATA */
/* library: MATH */
/* The value of a polynomial, in long doubles. */
#include <math.h>
#include <_math.h>

/* polyl: c[0] + c[1] * x + c[2] * x * x ... up to c[degree] */
long double polyl(long double x, int degree, long double c[])
{
    unsigned status;

    asm fld     tbyte ptr x
    asm mov     si, degree              /* times 10, the size of a long double */
    asm shl     si, 1
    asm shl     si, 1
    asm add     si, degree
    asm shl     si, 1
    asm jl      bad_degree
    asm LES_    bx, c
    asm fld     tbyte ptr ES_ [bx+si]
    asm jz      check
next:
    asm fmul    st, st(1)
    asm sub     si, 10
    asm fld     tbyte ptr ES_ [bx+si]
    asm fadd
    asm jg      next
check:
    asm fxam
    asm fstsw   status
    asm fstp    st(1)
    asm mov     ax, status
    asm sahf
    asm jc      too_large               /* infinite, or not a number */
    return;
bad_degree:                             /* match: SI, the index until here, holds the error */
    _SI = DOMAIN;
    goto error;
too_large:
    _SI = OVERFLOW;
error:
    asm fstp    st(0)
    return __matherrl(_SI, "polyl", &x, c, _LHUGE_VAL);
}
