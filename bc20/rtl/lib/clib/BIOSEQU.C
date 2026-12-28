/* opts: -B -Tm2 -O -Z -k- */
/* BIOSEQU.C: biosequip(), biosmemory() and biostime(), small BIOS calls */
#include <bios.h>
/* the equipment word */
int biosequip(void)
{
    asm int 11h
    return _AX;
}
/* memory size in kilobytes */
int biosmemory(void)
{
    asm int 12h
    return _AX;
}
/* reads (cmd 0) or sets (cmd 1) the tick count since midnight */
long biostime(int cmd, long newtime)
{
    asm mov ah, byte ptr cmd
    asm mov cx, word ptr newtime + 2
    asm mov dx, word ptr newtime
    asm int 1Ah
    asm xchg ax, dx
    asm mov dx, cx
    return;                     /* the result is in DX:AX */
}
