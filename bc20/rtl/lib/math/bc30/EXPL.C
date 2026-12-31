/* opts: -B -O -Z -zR* -zTDATA */
/* library: MATH */
/* The exponential function of a long double. */
#include <math.h>
#include <_math.h>

/* expl: e to the power x */
long double expl(long double x)
{
    register int why;

    asm fld     tbyte ptr x
    asm mov     ax, word ptr x+8
    asm and     ah, 7Fh
    asm cmp     ax, 400Ch               /* 8192 or more */
    asm jb      regular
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
    asm fstp    st(0)
    return __matherrl(why, "expl", &x, NULL, why == UNDERFLOW ? 0.0 : _LHUGE_VAL);
regular:
    __expld();
}
