/* opts: -O -Z -Vs */
/* istream::get into a signed char. */
#include <iostream.h>

/* Reads the next character. */
istream& cdecl istream::get(signed char& to)
{
    if (ipfx1())
        if (bp->in_avail()) {
            gcount_ = 1;
            to = bp->sbumpc();
        }
        else
            to = do_get();
    return *this;
}
