/* opts: -B -Tm2 -O -Z */
/* div: quotient and remainder of two ints. */
#include <stdlib.h>
div_t div(int numer, int denom)
{
    asm mov ax, numer
    asm cwd
    asm idiv denom
    return;                     /* the structure is returned in DX:AX */
}
