/* opts: -B -O -Z -zR* -zTDATA */
/* library: MATH */
/* A number times a power of two. */
#include <math.h>
#include <_math.h>

/* ldexp: x times 2 to the power exponent */
double ldexp(double x, int exponent)
{
    double as_double;
    register int why;

    asm fild    word ptr exponent
    asm mov     ax, 7FF0h
    asm and     ax, word ptr x+6
    asm mov     cl, 4
    asm ror     ax, cl                  /* x's own exponent; the flags tell whether it is 0 */
    asm fld     qword ptr x
    asm jz      done                    /* bug: also when x is denormal, which is then not scaled */
    asm mov     bx, exponent
    asm cmp     bh, 7
    asm jg      over
    asm cmp     bh, -7
    asm jl      over
    asm add     ax, bx
    asm jle     under
    asm cmp     ax, 7FFh
    asm jge     over
    asm fscale
done:
    asm fstp    st(1)
    return;
over:
    why = OVERFLOW;
    goto error;
under:
    why = UNDERFLOW;
error:
    asm fstp    st(0)
    asm fstp    qword ptr as_double
    return _matherr(why, "ldexp", &x, &as_double, why == OVERFLOW ? HUGE_VAL : 0.0);
}
