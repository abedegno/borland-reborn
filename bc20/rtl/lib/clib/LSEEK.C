/* opts: -B -Tm2 -O -Z */
/* LSEEK.C: lseek() moves the position in an open file; returns it, or -1 */
#include <io.h>
#include <fcntl.h>
#include <_io.h>
#ifdef _RTLDLL
#include <_rtldll.h>
#define _openfd (__GetRTLInstanceData()->openfd)
#endif
long lseek(int handle, long distance, int fromwhere)
{
    _openfd[handle] &= ~_O_EOF;
    asm mov ah, 42h
    asm mov al, byte ptr fromwhere
    asm mov bx, handle
    asm mov cx, word ptr distance + 2
    asm mov dx, word ptr distance
    asm int 21h
    asm jc failed
    return;                     /* the result is in DX:AX */
failed:
    return __IOerror(_AX);
}
