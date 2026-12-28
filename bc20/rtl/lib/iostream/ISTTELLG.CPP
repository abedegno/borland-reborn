/* opts: -O -Z -Vs */
/* istream::tellg: the read position. */
#include <iostream.h>

/* Returns the position, or EOF with failbit set. */
streampos cdecl istream::tellg()
{
    streampos position = EOF;

    if (bad() || (position = bp->seekoff(0L, ios::cur, ios::in)) == EOF)
        setstate(ios::failbit);
    return position;
}
