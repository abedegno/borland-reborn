/* opts: -B -O -Z -zR* -zTDATA */
/* library: MATH */
/* Rounding, for ceil, floor and modf. */
#include <_math.h>

/* __round: rounds the top of the 8087's stack to a whole number; CH has the rounding control */
void near pascal __round(void)
{
    unsigned control;

    asm fstcw   control
    asm mov     ax, 0F3FFh
    asm fwait
    asm mov     dx, control
    asm and     ax, dx
    asm or      ah, ch
    asm mov     control, ax
    asm fldcw   control
    asm frndint
    asm mov     control, dx
    asm fldcw   control
}
