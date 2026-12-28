/* opts: -O -Z -Vs */
/* ostream::seekp, relative. */
#include <iostream.h>

/* move the put position to off, counted from dir */
ostream& _Cdecl ostream::seekp(streamoff off, seek_dir dir)
{
    if (bad() || bp->seekoff(off, dir, ios::out) == EOF) setstate(failbit);
    return *this;
}
