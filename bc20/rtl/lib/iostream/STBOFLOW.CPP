/* opts: -O -Z -Vs */
/* streambuf::overflow. */
#include <iostream.h>

/* the base class has nowhere to write to */
int _Cdecl streambuf::overflow(int)
{
    return EOF;
}
