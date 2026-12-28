/* opts: -B -O -Z -zR* -zTDATA */
/* library: MATH */
/* The value of a polynomial. */
#include <math.h>
#include <_math.h>

/* poly: c[0] + c[1] * x + c[2] * x * x ... up to c[degree] */
double poly(double x, int degree, double c[])
{
    unsigned status;

    asm fld     qword ptr x
    asm mov     si, degree
    asm mov     cl, 3
    asm shl     si, cl
    asm or      si, si
    asm jl      bad_degree
    asm LES_    bx, c
    asm fld     qword ptr ES_ [bx+si]
    asm jz      check
next:
    asm fmul    st, st(1)
    asm sub     si, 8
    asm fadd    qword ptr ES_ [bx+si]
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
    return _matherr(_SI, "poly", &x, c, HUGE_VAL);
}
