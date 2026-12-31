/* opts: -B -O -Z -zR* -zTDATA */
/* library: MATH */
/* Rounding a long double up to a whole number. */
#include <math.h>
#include <_math.h>

/* ceill: the smallest whole number not below x */
long double ceill(long double x)
{
    asm fld     tbyte ptr x
    asm mov     ax, word ptr x+8
    asm and     ax, 7FFFh
    asm cmp     ax, 403Fh               /* 2^64 and above has no fraction */
    asm ja      done
    _CH = ROUND_UP;
    __round();
done:
    return;
}
