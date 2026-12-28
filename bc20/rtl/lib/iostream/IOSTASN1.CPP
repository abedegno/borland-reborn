/* opts: -O -Z -Vs */
/* iostream_withassign: assignment from another stream. */
#include <iostream.h>

/* Starts the stream afresh on the other stream's buffer. */
iostream_withassign& cdecl iostream_withassign::operator= (ios& other)
{
    init(other.rdbuf());
    return *this;
}
