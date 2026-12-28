/* opts: -O -Z -Vs */
/* iostream's constructor on a streambuf. */
#include <iostream.h>

/* Makes the stream on the given buffer. */
cdecl iostream::iostream(streambuf *buffer)
{
    init(buffer);
}
