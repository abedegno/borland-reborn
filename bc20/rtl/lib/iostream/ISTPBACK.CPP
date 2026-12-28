/* opts: -O -Z -Vs */
/* istream::putback: puts a character back. */
#include <iostream.h>

/* Puts c back into the buffer, and takes eofbit away, as there is something to read again. */
istream& cdecl istream::putback(char c)
{
    if (!fail())
        if (bp->sputbackc(c) == EOF)
            setstate(ios::failbit);
        else
            clear(rdstate() & ~ios::eofbit);
    return *this;
}
