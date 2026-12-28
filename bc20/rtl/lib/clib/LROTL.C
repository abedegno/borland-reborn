/* opts: -B -Tm2 -O -Z */
/* LROTL.C: _lrotl() rotates a long left by count bits (count taken modulo 32) */
#include <stdlib.h>
#undef _lrotl
unsigned long _lrotl(unsigned long value, int count)
{
    asm mov ax, word ptr value
    asm mov dx, word ptr value + 2
    asm mov cx, count
    asm and cx, 1Fh
    asm jz done
again:
    asm rcl ax, 1
    asm rcl dx, 1
    asm adc ax, 0
    asm loop again
done:
    return ((unsigned long)_DX << 16) | _AX;
}
