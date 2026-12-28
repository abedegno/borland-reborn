/* opts: -O -Z -Vs */
/* fstreambase's constructor on a file that is already open. */
#include <fstream.h>

/* Makes the stream on the handle. */
cdecl fstreambase::fstreambase(int handle) : buf(handle)
{
    init(&buf);
}
