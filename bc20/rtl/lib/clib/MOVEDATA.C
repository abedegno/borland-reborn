/* opts: -B -Tm2 -O -Z */
/* MOVEDATA.C: movedata() copies n bytes between any two far addresses */
#include <mem.h>
void movedata(unsigned srcseg, unsigned srcoff, unsigned dstseg, unsigned dstoff, size_t n)
{
    asm cld
    asm mov cx, n
    asm mov di, dstoff
    asm mov es, dstseg
    asm mov si, srcoff
    asm push ds
    asm mov ds, srcseg
    asm shr cx, 1
    asm rep movsw
    asm jnc even
    asm movsb
even:
    asm pop ds
}
