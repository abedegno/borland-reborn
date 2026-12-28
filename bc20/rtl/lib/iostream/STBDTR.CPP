/* opts: -O -Z -Vs */
/* streambuf destructor. */
#include <iostream.h>

/* free the buffer if we allocated it */
_Cdecl streambuf::~streambuf()
{
    if (alloc_) delete base_;
}
