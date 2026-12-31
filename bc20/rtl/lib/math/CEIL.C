/* opts: -B -O -Z -zR* -zTDATA */
/* library: MATH */
/* Rounding up to a whole number. */
#include <math.h>
#include <_math.h>

/* ceil: the smallest whole number not below x */
double ceil(double x)
{
    asm fld     qword ptr x
    asm mov     ax, word ptr x+6
    asm shl     ax, 1
    asm cmp     ax, 8680h               /* 2^53 and above has no fraction */
    asm ja      done
#ifdef BC30
    _CH = ROUND_UP;
    __round();
#else
    asm push    ax                      /* room for the control word */
    asm mov     bx, sp
    asm fstcw   SS_ [bx]
    asm mov     ax, 0F3FFh
    asm fwait
    asm and     ax, SS_ [bx]
    asm or      ah, 8                   /* rounding control: up */
    asm push    ax
    asm fldcw   SS_ [bx-2]
    asm pop     ax
    asm frndint
    asm fldcw   SS_ [bx]
    asm pop     ax
#endif
done:
    return;
}
