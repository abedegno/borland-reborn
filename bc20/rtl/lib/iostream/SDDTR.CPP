/* opts: -O -Z -Vs */
/* stdiostream destructor. */
#include <stdiostr.h>

/* the buffer's destructor writes out what is left */
_Cdecl stdiostream::~stdiostream()
{
}
