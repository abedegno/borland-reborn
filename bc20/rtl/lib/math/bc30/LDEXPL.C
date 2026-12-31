/* opts: -B -O -Z -zR* -zTDATA */
/* library: MATH */
/* A long double times a power of two. */
#include <math.h>
#include <_math.h>

/* ldexpl: x times 2 to the power exponent */
long double ldexpl(long double x, int exponent)
{
    long double unchanged;
    register int why;

    asm fild    word ptr exponent
    asm mov     ax, 7FFFh
    asm and     ax, word ptr x+8        /* x's own exponent */
    asm fld     tbyte ptr x
    asm jz      done                    /* bug: also when x is denormal, which is then not scaled */
    asm add     ax, exponent
    asm jo      over
    asm jle     under
    asm cmp     ax, 7FFFh
    asm je      over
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
    asm fstp    tbyte ptr unchanged
    return __matherrl(why, "ldexpl", &x, &unchanged, why == OVERFLOW ? _LHUGE_VAL : 0.0);
}
