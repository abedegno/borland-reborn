/* opts: -O1 */
/* DOSGFTIM.C: _dos_getftime() */
#include <dos.h>
#include <_io.h>

/* stores the date and time of an open file, as DOS has them; 0, or DOS's error */
unsigned _dos_getftime(int handle, unsigned *date, unsigned *time)
{
    _AX = 0x5700;
    _BX = handle;
    geninterrupt(0x21);
    if (_FLAGS & 1) return __DOSerror(_AX);
    *date = _DX;
    *time = _CX;
    return 0;
}
