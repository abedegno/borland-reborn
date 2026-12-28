/* opts: -O -Z -Vs */
/* The manipulator ws. */
#include <iostream.h>

/* Skips white space, even in a stream that doesn't skip it by itself. */
istream& cdecl ws(istream& stream)
{
    long flags = stream.flags();

    stream.setf(ios::skipws, ios::skipws);
    stream.ipfx0();
    stream.flags(flags);
    return stream;
}
