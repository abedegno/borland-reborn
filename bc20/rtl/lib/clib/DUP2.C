/* opts: -B -Tm2 -O -Z */
/* DUP2.C: dup2() and dup() make a second handle for an open file */
#include <io.h>
#include <_io.h>
#ifdef _RTLDLL
#include <_rtldll.h>
#define _openfd (rtl->openfd)
#endif
#include <_process.h>
/* makes newhandle a copy of oldhandle, closing what it was; returns 0 */
int dup2(int oldhandle, int newhandle)
{
#ifdef _RTLDLL
    struct _RTLData far *rtl = __GetRTLInstanceData();
#endif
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
#ifdef _RTLDLL
    struct _RTLData far *rtl = __GetRTLInstanceData();
#endif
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
