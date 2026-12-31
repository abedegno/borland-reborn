/* opts: -B -Tm2 -O1 */
/* DOSVECT.C: _dos_getvect() and _dos_setvect() */
#include <dos.h>

/* the handler of an interrupt */
void interrupt (far *_dos_getvect(unsigned number))()
{
    asm mov ah, 35h
    asm mov al, byte ptr number
    asm int 21h
    asm xchg ax, bx
    asm mov dx, es
    return;                     /* the result is in DX:AX */
}

void _dos_setvect(unsigned number, void interrupt (far *handler)())
{
    asm mov ah, 25h
    asm mov al, byte ptr number
    asm push ds
    asm lds dx, handler
    asm int 21h
    asm pop ds
}
