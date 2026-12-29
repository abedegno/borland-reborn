/* opts: -mm */
/* OUTPORT.C: outport() writes a word to a port */
#include <dos.h>
void outport(int portid, int value)
{
    asm mov dx, portid
    asm mov ax, value
    asm out dx, ax
}
