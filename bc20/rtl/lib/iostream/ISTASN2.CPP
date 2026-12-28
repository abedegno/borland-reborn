/* opts: -O -Z -Vs */
/* istream_withassign: assignment from a streambuf. */
#include <iostream.h>

/* Starts the stream afresh on the given buffer. */
istream_withassign& cdecl istream_withassign::operator= (streambuf *buffer)
{
    init(buffer);
    return *this;
}
