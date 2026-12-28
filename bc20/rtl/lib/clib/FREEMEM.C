/* opts: -B -Tm2 -O -Z */
/* freemem: gives a DOS memory block back. */
#include <dos.h>
#include <_clib3.h>
int freemem(unsigned segx)
{
    asm mov ah, 49h
    asm mov es, segx
    asm int 21h
    asm jc failed
    return 0;
failed:
    return __IOerror(_AX);
}
