/* opts: -O -Z -Vs */
/* streambuf::sync. */
#include <iostream.h>

/* the base class can do nothing for characters left in the buffer: fail if there are any */
int _Cdecl streambuf::sync()
{
    return !in_avail() && !out_waiting() ? 0 : EOF;
}
