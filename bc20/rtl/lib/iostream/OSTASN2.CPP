/* opts: -O -Z -Vs */
/* ostream_withassign, assignment from a buffer. */
#include <iostream.h>

/* start afresh on a buffer */
ostream_withassign& _Cdecl ostream_withassign::operator= (streambuf *sb)
{
    init(sb);
    return *this;
}
