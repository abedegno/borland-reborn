/* opts: -O1 */
/* DOSSEEK.C: _dos_seek(), for locking() */
#include <dos.h>
#include <_io.h>

/* moves the position in an open file and stores it in *position; 0, or DOS's error */
unsigned _dos_seek(int handle, unsigned long distance, int fromwhere, unsigned long *position)
{
    _BX = handle;
    _CX = distance >> 16;
    _DX = distance;
    _AH = 0x42;
    _AL = fromwhere;
    geninterrupt(0x21);
    if (_FLAGS & 1) return __DOSerror(_AX);
    *position = (unsigned long)MK_FP(_DX, _AX);
    return 0;
}
