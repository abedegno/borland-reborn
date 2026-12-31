/* opts: -O1 */
/* DOSLOCK.C: _dos_lock() and _dos_unlock(), for locking() */
#include <dos.h>
#include <_io.h>

/* locks a part of an open file against others; 0, or DOS's error */
unsigned _dos_lock(int handle, unsigned long offset, unsigned long length)
{
    _BX = handle;
    _CX = offset >> 16;
    _DX = offset;
    _SI = length >> 16;
    _DI = length;
    _AX = 0x5C00;
    geninterrupt(0x21);
    if (_FLAGS & 1) return __DOSerror(_AX);
    return 0;
}

unsigned _dos_unlock(int handle, unsigned long offset, unsigned long length)
{
    _BX = handle;
    _CX = offset >> 16;
    _DX = offset;
    _SI = length >> 16;
    _DI = length;
    _AX = 0x5C01;
    geninterrupt(0x21);
    if (_FLAGS & 1) return __DOSerror(_AX);
    return 0;
}
