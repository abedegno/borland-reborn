/* opts: -B -O -Z -zR* -zTDATA */
/* library: MATH */
/* A long double's mantissa and exponent. */
#include <math.h>
#include <_math.h>

/* frexpl: the mantissa of x, 0.5 to 1; *exponent is the power of two that goes with it */
long double frexpl(long double x, int *exponent)
{
    unsigned status;

    asm fld     tbyte ptr x
    asm LES_    bx, exponent
    asm mov     word ptr ES_ [bx], 0
    asm ftst
    asm fstsw   status
    asm fwait
    asm mov     ah, byte ptr status+1
    asm sahf
    asm je      done
    asm fxtract                         /* the mantissa comes as 1 to 2 */
    asm fxch
    asm fistp   word ptr ES_ [bx]
    asm fld1
    asm fchs
    asm fxch
    asm fscale
    asm inc     word ptr ES_ [bx]
    asm fstp    st(1)
done: ;
}
