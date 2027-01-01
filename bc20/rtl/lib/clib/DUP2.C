/* opts: -B -Tm2 -O -Z */
/* DUP2.C: dup2() and dup() make a second handle for an open file */
#include <io.h>
#include <_io.h>
#include <_rtldll.h>
#include <_process.h>
/* makes newhandle a copy of oldhandle, closing what it was; returns 0 */
int dup2(int oldhandle, int newhandle)
{
    _QRTLDataAccess
    asm mov ah, 46h
    asm mov bx, oldhandle
    asm mov cx, newhandle
    asm int 21h
    asm jc failed
    _QRTLInstanceData(_openfd)[newhandle] = _QRTLInstanceData(_openfd)[oldhandle];
    _exitopen = _xclose;
    return 0;
failed:
    return __IOerror(_AX);
}
/* gives a new handle for the same file */
int dup(int handle)
{
    register int copy;
    _QRTLDataAccess
    asm mov ah, 45h
    asm mov bx, handle
    asm int 21h
    asm jc failed
    copy = _AX;
    _QRTLInstanceData(_openfd)[copy] = _QRTLInstanceData(_openfd)[handle];
    _exitopen = _xclose;
    return copy;
failed:
    return __IOerror(_AX);
}
