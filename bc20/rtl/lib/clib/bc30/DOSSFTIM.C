/* opts: -O1 */
/* DOSSFTIM.C: _dos_setftime() */
#include <dos.h>
#include <_io.h>

/* sets the date and time of an open file; 0, or DOS's error */
unsigned _dos_setftime(int handle, unsigned date, unsigned time)
{
    _AX = 0x5701;
    _BX = handle;
    _CX = time;
    _DX = date;
    geninterrupt(0x21);
    if (_FLAGS & 1) return __DOSerror(_AX);
    return 0;
}
