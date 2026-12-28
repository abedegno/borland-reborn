/* opts: -O -Z -Vs */
/* istream::seekg to a position. */
#include <iostream.h>

/* Moves the read position; sets failbit if that fails. */
istream& cdecl istream::seekg(streampos position)
{
    if (bad() || bp->seekpos(position, ios::in) == EOF)
        setstate(ios::failbit);
    return *this;
}
