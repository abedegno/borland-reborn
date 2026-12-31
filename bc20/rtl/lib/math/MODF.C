/* opts: -B -O -Z -zR* -zTDATA */
/* library: MATH */
/* A number's whole part and fraction. */
#include <math.h>
#include <_math.h>

/* modf: the fraction of x, with its sign; the whole part goes to *whole */
double modf(double x, double *whole)
{
    asm fld     qword ptr x
    asm mov     ax, word ptr x+6
    asm shl     ax, 1
    asm cmp     ax, 0FFE0h
    asm jae     infinite
    asm fld     st(0)
#ifdef BC30
    asm mov     ch, ROUND_TO_0
    asm call    near ptr __round
#else
    asm push    ax                      /* room for the control word */
    asm mov     bx, sp
    asm fstcw   SS_ [bx]
    asm mov     ax, 0F3FFh
    asm fwait
    asm and     ax, SS_ [bx]
    asm or      ah, 0Ch                 /* rounding control: towards 0 */
    asm push    ax
    asm fldcw   SS_ [bx-2]
    asm pop     ax
    asm frndint
    asm fldcw   SS_ [bx]
    asm pop     ax
#endif
    asm LES_    bx, whole
    asm fst     qword ptr ES_ [bx]
    asm fsub
done:
    return;
infinite:                               /* all whole, no fraction */
    asm LES_    bx, whole
    asm fstp    qword ptr ES_ [bx]
    asm fldz
    asm jmp     done
}
