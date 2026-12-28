/* opts: -O -Z -Vs */
/* istream_withassign: assignment from another istream. */
#include <iostream.h>

/* Starts the stream afresh on the other stream's buffer. */
istream_withassign& cdecl istream_withassign::operator= (istream& other)
{
    init(other.rdbuf());
    return *this;
}
