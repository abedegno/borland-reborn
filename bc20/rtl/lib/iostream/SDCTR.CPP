/* opts: -O -Z -Vs */
/* stdiostream constructor. */
#include <stdiostr.h>

/* a stream on a stdio FILE */
_Cdecl stdiostream::stdiostream(FILE *f) : buf(f)
{
    init(&buf);
}
