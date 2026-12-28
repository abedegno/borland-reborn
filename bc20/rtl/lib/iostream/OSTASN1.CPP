/* opts: -O -Z -Vs */
/* ostream_withassign, assignment from a stream. */
#include <iostream.h>

/* start afresh on the buffer another stream uses */
ostream_withassign& _Cdecl ostream_withassign::operator= (ostream& s)
{
    init(s.rdbuf());
    return *this;
}
