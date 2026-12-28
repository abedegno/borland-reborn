/* opts: -O -Z -Vs */
/* fstreambase's constructor without a file. */
#include <fstream.h>

/* Makes the stream with a closed filebuf. */
cdecl fstreambase::fstreambase()
{
    init(&buf);
}
