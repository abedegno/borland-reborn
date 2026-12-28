/* opts: -O -Z -Vs */
/* istream::get into an unsigned char. */
#include <iostream.h>

/* Reads the next character. */
istream& cdecl istream::get(unsigned char& to)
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
