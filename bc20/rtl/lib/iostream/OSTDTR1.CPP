/* opts: -O -Z -Vs */
/* ostream destructor. */
#include <iostream.h>

/* write out what is still in the buffer */
_Cdecl ostream::~ostream()
{
    flush();
}
