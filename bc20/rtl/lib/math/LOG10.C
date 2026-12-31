/* opts: -B -O -Z -zR* -zTDATA */
/* library: MATH */
/* windows: -WE -B -Tm2 -O -Z */
/* The logarithm to base 10. */
#include <math.h>
#include <_math.h>

static unsigned nan_log[4] = { 0, 0, 0x0480, NEGATIVE_NAN_HIGH };          /* not a number: argument below 0 */

/* log10: the logarithm to base 10 of x */
double log10(double x)
{
    double result;                      /* SI holds the kind of error */

    asm fld     qword ptr x
    asm mov     ax, word ptr x+6
    asm shl     ax, 1
    asm jz      zero
    asm jc      negative
    asm cmp     ax, 0FFE0h
    asm je      infinite
    SHORTCUT(FAST_LOG10);
    return;
zero:
    asm mov     si, SING
    result = -HUGE_VAL;
    asm jmp     short error             /* match: BCC would merge the stores before a goto */
infinite:
    asm mov     si, OVERFLOW
    result = HUGE_VAL;
    asm jmp     short error             /* match: BCC would merge the stores before a goto */
negative:
    asm mov     si, DOMAIN
    result = *(double *) nan_log;
error:
    asm fstp    st(0)
    return _matherr(_SI, "log10", &x, NULL, result);
}
