/* opts: -O -Z -Vs */
/* istream::get: reads one character. */
#include <iostream.h>

/* Returns the next character, or EOF. */
int cdecl istream::get()
{
    if (ipfx1()) {
        int c = bp->sbumpc();
        if (c == EOF)
            setstate(ios::eofbit);
        else
            gcount_ = 1;
        return c;
    }
    return EOF;
}
