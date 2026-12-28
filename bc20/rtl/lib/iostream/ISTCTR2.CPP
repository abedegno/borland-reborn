/* opts: -O -Z -Vs */
/* istream's constructor on a streambuf. */
#include <iostream.h>

/* Makes the stream on the given buffer. */
cdecl istream::istream(streambuf *buffer)
{
    init(buffer);
    gcount_ = 0;
}
