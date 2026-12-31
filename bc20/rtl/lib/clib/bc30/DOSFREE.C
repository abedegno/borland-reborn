/* opts: -O1 */
/* DOSFREE.C: _dos_freemem() */
#include <dos.h>
#include <_io.h>

/* gives a block of memory back to DOS; 0, or DOS's error */
unsigned _dos_freemem(unsigned segment)
{
    _ES = segment;
    _AH = 0x49;
    geninterrupt(0x21);
    if (_FLAGS & 1) return __DOSerror(_AX);
    return 0;
}
