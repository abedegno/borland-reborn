/* opts: -O -Z -Vs */
/* ostream::tellp. */
#include <iostream.h>

/* the put position, or -1 */
streampos _Cdecl ostream::tellp()
{
    streampos pos = EOF;

    if (bad() || (pos = bp->seekoff(0, ios::cur, ios::out)) == EOF) setstate(failbit);
    return pos;
}
