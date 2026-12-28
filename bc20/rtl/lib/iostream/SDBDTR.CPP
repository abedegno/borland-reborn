/* opts: -O -Z -Vs */
/* stdiobuf destructor. */
#include <stdiostr.h>

/* hand what is still in the buffer to the FILE */
_Cdecl stdiobuf::~stdiobuf()
{
    overflow(EOF);
}
