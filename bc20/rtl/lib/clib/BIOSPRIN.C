/* opts: -B -Tm2 -O -Z */
/* BIOSPRIN.C: biosprint(), printer BIOS call (interrupt 17h); returns the printer status */
#include <bios.h>
int biosprint(int cmd, int abyte, int port)
{
    asm mov ah, byte ptr cmd
    asm mov al, byte ptr abyte
    asm mov dx, port
    asm int 17h
    return _AH;
}
