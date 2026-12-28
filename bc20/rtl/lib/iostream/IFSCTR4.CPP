/* opts: -O -Z -Vs */
/* ifstream's constructor on an open file, with the caller's buffer. */
#include <fstream.h>

/* Makes the stream on the handle; it uses the length characters at buffer. */
cdecl ifstream::ifstream(int handle, char *buffer, int length)
    : fstreambase(handle, buffer, length)
{
}
