/* opts: -B -Tm2 -O -Z */
/* inport, inportb: read a word or a byte from a hardware port. */
#include <dos.h>
#undef inport
#undef inportb
int inport(int portid)
{
    asm mov dx, portid
    asm in ax, dx
    return _AX;
}
unsigned char inportb(int portid)
{
    asm mov dx, portid
    asm in al, dx
    asm xor ah, ah
    return _AL;
}
