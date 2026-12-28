/* opts: -O -Z -Vs */
/* streambuf::seekoff. */
#include <iostream.h>

/* the base class cannot move */
streampos _Cdecl streambuf::seekoff(streamoff, seek_dir, int)
{
    return EOF;
}
