/* opts: -B -Tm2 -O -Z */
/* BIOSCOM.C: bioscom(), serial port BIOS call (interrupt 14h) */
#include <bios.h>
int bioscom(int cmd, char abyte, int port)
{
    asm mov ah, byte ptr cmd
    asm mov al, abyte
    asm mov dx, port
    asm int 14h
    return _AX;
}
