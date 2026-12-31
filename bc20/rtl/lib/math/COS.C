/* opts: -B -O -Z -zR* -zTDATA */
/* library: MATH */
/* windows: -WE -B -Tm2 -O -Z */
/* The cosine. */
#include <math.h>
#include <_math.h>

static unsigned nan_trig[4] = { 0, 0, 0x0420, NAN_HIGH };         /* not a number: argument too large */

/* cos: the cosine of x radians */
double cos(double x)
{
    asm fld     qword ptr x
    asm mov     ax, 7FF0h
    asm and     ax, word ptr x+6
    asm cmp     ax, 4340h               /* from 2^53 on the angle means nothing */
    asm jae     too_large
#ifndef _Windows
    if (_8087 >= 3) {
        asm db  0D9h, 0FFh               /* fcos, which TASM knows only under .387 */
        return;
    }
#endif
    SHORTCUT(FAST_COS);
    return;
too_large:
    asm fstp    st(0)
    return _matherr(TLOSS, "cos", &x, NULL, *(double *) nan_trig);
}
