/* opts: -O1 */
/* DOSALLOC.C: _dos_allocmem() */
#include <dos.h>
#include <_io.h>

/* gets a block of size paragraphs from DOS and stores its segment in *segment; 0, or DOS's error, with the size of
   the largest free block in *segment */
unsigned _dos_allocmem(unsigned size, unsigned *segment)
{
    _BX = size;
    _AH = 0x48;
    geninterrupt(0x21);
    if (_FLAGS & 1) {
        *segment = _BX;         /* bug: with far data BX is the pointer's offset by then, and that is what gets stored */
        return __DOSerror(_AX);
    }
    *segment = _AX;
    return 0;
}
