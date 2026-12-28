/* opts: -B -Tm2 -O -Z */
/* FLENGTH.C: filelength(), the size of an open file, or -1; the position is left as it was */
#include <io.h>
#include <_io.h>
long filelength(int handle)
{
    long length;
    asm mov ax, 4201h           /* note the position */
    asm mov bx, handle
    asm xor cx, cx
    asm xor dx, dx
    asm int 21h
    asm jc failed
    asm push dx
    asm push ax
    asm mov ax, 4202h           /* go to the end */
    asm xor cx, cx
    asm xor dx, dx
    asm int 21h
    asm mov word ptr length, ax
    asm mov word ptr length + 2, dx
    asm pop dx
    asm pop cx
    asm jc failed
    asm mov ax, 4200h           /* and back */
    asm int 21h
    asm jc failed
    return length;
failed:
    return __IOerror(_AX);
}
