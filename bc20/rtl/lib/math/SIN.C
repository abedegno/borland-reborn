/* opts: -B -O -Z -zR* -zTDATA */
/* library: MATH */
/* windows: -WE -B -Tm2 -O -Z */
/* The sine. */
#include <math.h>
#include <_math.h>

static unsigned nan_trig[4] = { 0, 0, 0x0420, NAN_HIGH };         /* not a number: argument too large */

/* sin: the sine of x radians */
double sin(double x)
{
    asm fld     qword ptr x
    asm mov     ax, 7FF0h
    asm and     ax, word ptr x+6
    asm cmp     ax, 4340h               /* from 2^53 on the angle means nothing */
    asm jae     too_large
#ifndef _Windows
    if (_8087 >= 3) {
        asm db  0D9h, 0FEh               /* fsin, which TASM knows only under .387 */
        return;
    }
#endif
    SHORTCUT(FAST_SIN);
    return;
too_large:
    asm fstp    st(0)
    return _matherr(TLOSS, "sin", &x, NULL, *(double *) nan_trig);
}
