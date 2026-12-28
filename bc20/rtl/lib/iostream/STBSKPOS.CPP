/* opts: -O -Z -Vs */
/* streambuf::seekpos. */
#include <iostream.h>

/* an absolute position is an offset from the beginning */
streampos _Cdecl streambuf::seekpos(streampos pos, int mode)
{
    return seekoff(pos, ios::beg, mode);
}
