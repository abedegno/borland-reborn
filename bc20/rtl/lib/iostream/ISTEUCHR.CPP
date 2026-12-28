/* opts: -O -Z -Vs */
/* istream::operator>> into an unsigned char. */
#include <iostream.h>

/* Reads the next character that isn't white space. */
istream& cdecl istream::operator>> (unsigned char& to)
{
    if (ipfx0())
        to = bp->in_avail() ? bp->sbumpc() : do_get();
    return *this;
}
