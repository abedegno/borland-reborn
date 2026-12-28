/* opts: -O -Z -Vs */
/* Inserting one character. */
#include <iostream.h>

/* insert a character; the field width is not looked at */
ostream& _Cdecl ostream::operator<< (signed char c)
{
    if (opfx())
        if (bp->sputc(c) == EOF) setstate(badbit);
    osfx();
    return *this;
}
