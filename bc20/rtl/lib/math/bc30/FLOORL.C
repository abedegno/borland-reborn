/* opts: -B -O -Z -zR* -zTDATA */
/* library: MATH */
/* Rounding a long double down to a whole number. */
#include <math.h>
#include <_math.h>

/* floorl: the largest whole number not above x */
long double floorl(long double x)
{
    asm fld     tbyte ptr x
    asm mov     ax, word ptr x+8
    asm and     ax, 7FFFh
    asm cmp     ax, 403Fh               /* 2^64 and above has no fraction */
    asm ja      done
    _CH = ROUND_DOWN;
    __round();
done:
    return;
}
