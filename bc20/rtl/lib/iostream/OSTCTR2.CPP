/* opts: -O -Z -Vs */
/* ostream constructor from a buffer. */
#include <iostream.h>

/* an output stream on a buffer */
_Cdecl ostream::ostream(streambuf *sb)
{
    init(sb);
}
