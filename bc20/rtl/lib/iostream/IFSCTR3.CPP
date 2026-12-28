/* opts: -O -Z -Vs */
/* ifstream's constructor on a file that is already open. */
#include <fstream.h>

/* Makes the stream on the handle. */
cdecl ifstream::ifstream(int handle) : fstreambase(handle)
{
}
