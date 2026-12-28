/* opts: -O -Z -Vs */
/* streambuf::pbackfail. */
#include <iostream.h>

/* the base class cannot put back more than the buffer holds */
int _Cdecl streambuf::pbackfail(int)
{
    return EOF;
}
