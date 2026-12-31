/* opts: -O1 */
/* DOSSETBL.C: _dos_setblock() */
#include <dos.h>
#include <_io.h>

/* changes a block of memory to size paragraphs; 0, or DOS's error, with the largest size it can have in *maxsize */
unsigned _dos_setblock(unsigned size, unsigned segment, unsigned *maxsize)
{
    _ES = segment;
    _BX = size;
    _AH = 0x4A;
    geninterrupt(0x21);
    if (_FLAGS & 1) {
        *maxsize = _BX;         /* bug: with far data BX is the pointer's offset by then, and that is what gets stored */
        return __DOSerror(_AX);
    }
    return 0;
}
