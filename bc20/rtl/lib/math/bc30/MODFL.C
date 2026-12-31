/* opts: -B -O -Z -zR* -zTDATA */
/* library: MATH */
/* A long double's whole part and fraction. */
#include <math.h>
#include <_math.h>

/* modfl: the fraction of x, with its sign; the whole part goes to *whole */
long double modfl(long double x, long double *whole)
{
    asm fld     tbyte ptr x
    asm mov     ax, word ptr x+8
    asm shl     ax, 1
    asm cmp     ax, 0FFFEh
    asm jae     infinite
    asm fld     st(0)
    asm mov     ch, ROUND_TO_0
    asm call    near ptr __round
    asm fsub    st(1), st
    asm LES_    bx, whole
    asm fstp    tbyte ptr ES_ [bx]
done:
    return;
infinite:                               /* all whole, no fraction */
    asm LES_    bx, whole
    asm fstp    tbyte ptr ES_ [bx]
    asm fldz
    asm jmp     done
}
