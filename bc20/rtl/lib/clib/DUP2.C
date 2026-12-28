/* opts: -B -Tm2 -O -Z */
/* dup2, dup: make a second handle for an open file. */
#include <io.h>
#include <_clib3.h>
/* makes newhandle a copy of oldhandle, closing what it was; returns 0 */
int dup2(int oldhandle, int newhandle)
{
    asm mov ah, 46h
    asm mov bx, oldhandle
    asm mov cx, newhandle
    asm int 21h
    asm jc failed
    _openfd[newhandle] = _openfd[oldhandle];
    _exitopen = _xclose;
    return 0;
failed:
    return __IOerror(_AX);
}
/* gives a new handle for the same file */
int dup(int handle)
{
    register int copy;
    asm mov ah, 45h
    asm mov bx, handle
    asm int 21h
    asm jc failed
    copy = _AX;
    _openfd[copy] = _openfd[handle];
    _exitopen = _xclose;
    return copy;
failed:
    return __IOerror(_AX);
}
