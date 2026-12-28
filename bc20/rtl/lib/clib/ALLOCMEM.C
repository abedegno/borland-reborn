/* opts: -B -Tm2 -O -Z */
/* ALLOCMEM.C: allocmem() allocates size paragraphs from DOS and stores the block's segment at
   *segp. Returns -1, or the size of the largest free block if DOS refused. */
#include <dos.h>
#include <_asm.h>
#include <_io.h>
int allocmem(unsigned size, unsigned *segp)
{
    asm mov ah, 48h
    asm mov bx, size
    asm int 21h
    asm jc failed
    asm LES_ di, segp
    asm mov ES_ [di], ax
    return -1;
failed:
    asm push bx
    __IOerror(_AX);
    asm pop ax
    return _AX;
}
