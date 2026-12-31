/* opts: -B -O -Z -zR* -zTDATA */
/* library: MATH */
/* The cosine of a long double. */
#include <math.h>
#include <_math.h>

static unsigned nan_trig[5] = { 0, 0, 0, 0xC021, 0x7FFF };       /* not a number: argument too large */

/* cosl: the cosine of x radians */
long double cosl(long double x)
{
    asm fld     tbyte ptr x
    asm mov     ax, 7FFFh
    asm and     ax, word ptr x+8
    asm cmp     ax, 403Eh               /* from 2^63 on the angle means nothing */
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
    return __matherrl(TLOSS, "cosl", &x, NULL, *(long double *) nan_trig);
}
