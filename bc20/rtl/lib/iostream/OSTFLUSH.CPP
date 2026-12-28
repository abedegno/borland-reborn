/* opts: -O -Z -Vs */
/* ostream::flush. */
#include <iostream.h>

/* have the buffer write out what it holds */
ostream& _Cdecl ostream::flush()
{
    if (bp->sync() == EOF) setstate(badbit);
    return *this;
}
