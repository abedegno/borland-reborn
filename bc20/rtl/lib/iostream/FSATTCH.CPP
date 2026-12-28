/* opts: -O -Z -Vs */
/* fstreambase::attach: puts the stream on a file that is already open. */
#include <fstream.h>

/* Attaches the stream to the handle; fails if it has a file already. */
void cdecl fstreambase::attach(int handle)
{
    if (buf.is_open())
        setstate(ios::failbit);
    else if (buf.attach(handle))
        clear(ios::goodbit);
    else
        clear(ios::badbit);
}
