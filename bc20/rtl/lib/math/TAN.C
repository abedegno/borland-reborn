/* opts: -B -O -Z -zR* -zTDATA */
/* library: MATH */
/* windows: -WE -B -Tm2 -O -Z */
/* The tangent. */
#include <math.h>
#include <_math.h>

static unsigned nan_trig[4] = { 0, 0, 0x0420, NAN_HIGH };         /* not a number: argument too large */

/* tan: the tangent of x radians */
double tan(double x)
{
    asm fld     qword ptr x
    asm mov     ax, 7FF0h
    asm and     ax, word ptr x+6
    asm cmp     ax, 4340h               /* from 2^53 on the angle means nothing */
    asm jae     too_large
#ifndef _Windows
    if (_8087 >= 3) {
        asm db  0D9h, 0FBh               /* fsincos, which TASM knows only under .387 */
        asm fdiv
        return;
    }
#endif
    SHORTCUT(FAST_TAN);
    return;
too_large:
    asm fstp    st(0)
    return _matherr(TLOSS, "tan", &x, NULL, *(double *) nan_trig);
}
