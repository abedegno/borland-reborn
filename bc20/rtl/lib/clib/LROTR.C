/* opts: -B -Tm2 -O -Z */
/* LROTR.C: _lrotr() rotates a long right by count bits (count taken modulo 32) */
#include <stdlib.h>
#undef _lrotr
unsigned long _lrotr(unsigned long value, int count)
{
    asm mov ax, word ptr value
    asm mov dx, word ptr value + 2
    asm mov cx, count
    asm and cx, 1Fh
    asm jz done
again:
    asm mov bx, dx
    asm shr bx, 1
    asm rcr ax, 1
    asm rcr dx, 1
    asm loop again
done:
    return;                     /* the result is in DX:AX */
}
