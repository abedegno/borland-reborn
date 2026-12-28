/* opts: -O -Z -Vs */
/* istream::seekg from an origin. */
#include <iostream.h>

/* Moves the read position the distance from the origin; sets failbit if that fails. */
istream& cdecl istream::seekg(streamoff distance, seek_dir origin)
{
    if (bad() || bp->seekoff(distance, origin, ios::in) == EOF)
        setstate(ios::failbit);
    return *this;
}
