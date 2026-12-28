/* opts: -B -Tm2 -O -Z -k- */
/* getdta: the address of the disk transfer area. */
#include <dos.h>
char far *getdta(void)
{
    asm mov ah, 2Fh
    asm int 21h
    return (char _es *)_BX;
}
