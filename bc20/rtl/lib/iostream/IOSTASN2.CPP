/* opts: -O -Z -Vs */
/* iostream_withassign: assignment from a streambuf. */
#include <iostream.h>

/* Starts the stream afresh on the given buffer. */
iostream_withassign& cdecl iostream_withassign::operator= (streambuf *buffer)
{
    init(buffer);
    return *this;
}
