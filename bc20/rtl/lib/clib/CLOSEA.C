/* opts: -B -Tm2 -O -Z */
/* CLOSEA.C: _close() closes a DOS file handle */
#include <io.h>
#include <_io.h>
#include <_rtldll.h>
int _close(int handle)
{
#ifdef _RTLDLL
    int closed;

#endif
    asm mov ah, 3Eh
    asm mov bx, handle
    asm int 21h
    asm jc failed
#if defined(_RTLDLL)
    closed = _BX;
    _RTLInstanceData(_openfd)[closed] = 0;
#elif defined(BC30)
    _RTLInstanceData(_openfd)[_BX] = 0;
#else
    _RTLInstanceData(_openfd)[_BX] = 0xFFFF;      /* the mark of a free handle */
#endif
    return 0;
failed:
    return __IOerror(_AX);
}
