/* opts: -O -Z -Vs */
/* Old ostream constructors, kept for streams 1.2. */
#include <fstream.h>
#include <strstrea.h>

/* write to an open file; fstream has replaced this */
_Cdecl ostream::ostream(int fd)
{
    init(new filebuf(fd));
}

/* write into an array of len bytes; ostrstream has replaced this */
_Cdecl ostream::ostream(int len, char *array)
{
    init(new strstreambuf(array, len, array));
}
