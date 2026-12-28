/* opts: -B -Tm2 -O -Z */
/* LSEEK.C: lseek() moves the position in an open file; returns it, or -1 */
#include <io.h>
#include <fcntl.h>
#include <_io.h>
long lseek(int handle, long offset, int fromwhere)
{
    _openfd[handle] &= ~_O_EOF;
    asm mov ah, 42h
    asm mov al, byte ptr fromwhere
    asm mov bx, handle
    asm mov cx, word ptr offset + 2
    asm mov dx, word ptr offset
    asm int 21h
    asm jc failed
    return;                     /* the result is in DX:AX */
failed:
    return __IOerror(_AX);
}
