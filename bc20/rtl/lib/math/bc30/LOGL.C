/* opts: -B -O -Z -zR* -zTDATA */
/* library: MATH */
/* The natural logarithm of a long double. */
#include <math.h>
#include <_math.h>

static unsigned nan_log[5] = { 0, 0, 0, 0xC024, 0xFFFF };       /* not a number: argument below 0 */

/* logl: the natural logarithm of x */
long double logl(long double x)
{
    long double result;                      /* SI holds the kind of error */

    asm fld     tbyte ptr x
    asm mov     ax, word ptr x+8
    asm shl     ax, 1
    asm jz      zero
    asm jc      negative
    asm cmp     ax, 0FFFEh
    asm je      infinite
    SHORTCUT(FAST_LOG);
    return;
zero:
    asm mov     si, SING
    result = -_LHUGE_VAL;
    asm jmp     short error             /* match: BCC would merge the stores before a goto */
infinite:
    asm mov     si, OVERFLOW
    result = _LHUGE_VAL;
    asm jmp     short error             /* match: BCC would merge the stores before a goto */
negative:
    asm mov     si, DOMAIN
    result = *(long double *) nan_log;
error:
    asm fstp    st(0)
    return __matherrl(_SI, "logl", &x, NULL, result);
}
