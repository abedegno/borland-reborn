/* opts: -B -Tm2 -O -Z */
/* ABS.C: abs(), absolute value of an int */
#include <stdlib.h>
#undef abs
int abs(int x)
{
    asm mov ax, x
    asm or ax, ax
    asm jge done
    asm neg ax
done:
    return _AX;
}
