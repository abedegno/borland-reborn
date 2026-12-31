/* opts: -O1 */
/* DOSCLOSE.C: _dos_close() */
#include <dos.h>
#include <_io.h>

/* closes a file by DOS; 0, or DOS's error */
unsigned _dos_close(int handle)
{
    _AH = 0x3E;
    _BX = handle;
    geninterrupt(0x21);
    if (_FLAGS & 1) return __DOSerror(_AX);
    return 0;
}
