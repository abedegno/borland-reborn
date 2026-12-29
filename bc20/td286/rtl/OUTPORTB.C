/* opts: -mm */
/* OUTPORTB.C: outportb() writes a byte to a port */
#include <dos.h>
#undef outportb
void outportb(int portid, unsigned char value)
{
    asm mov dx, portid
    asm mov al, value
    asm out dx, al
}
