/* opts: -B -Tm2 -O -Z */
/* GETVECT.C: getvect() and setvect() read and change an interrupt vector */
#include <dos.h>
void interrupt (*getvect(int intno))()
{
    asm mov ah, 35h
    asm mov al, byte ptr intno
    asm int 21h
    asm xchg ax, bx
    asm mov dx, es
    return;                     /* the result is in DX:AX */
}
void setvect(int intno, void interrupt (*isr)())
{
    asm mov ah, 25h
    asm mov al, byte ptr intno
    asm push ds
    asm lds dx, isr
    asm int 21h
    asm pop ds
}
