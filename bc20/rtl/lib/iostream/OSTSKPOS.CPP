/* opts: -O -Z -Vs */
/* ostream::seekp, absolute. */
#include <iostream.h>

/* move the put position to pos */
ostream& _Cdecl ostream::seekp(streampos pos)
{
    if (bad() || bp->seekpos(pos, ios::out) == EOF) setstate(failbit);
    return *this;
}
