/* opts: -O -Z -Vs */
/* istream::operator>> into a signed char. */
#include <iostream.h>

/* Reads the next character that isn't white space. */
istream& cdecl istream::operator>> (signed char& to)
{
    if (ipfx0())
        to = bp->in_avail() ? bp->sbumpc() : do_get();
    return *this;
}
