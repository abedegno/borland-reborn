/* opts: -O -Z -Vs */
/* fstream's constructor on a file that is already open. */
#include <fstream.h>

/* Makes the stream on the handle. */
cdecl fstream::fstream(int handle) : fstreambase(handle)
{
}
