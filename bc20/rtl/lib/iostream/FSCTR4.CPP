/* opts: -O -Z -Vs */
/* fstreambase's constructor on an open file, with the caller's buffer. */
#include <fstream.h>

/* Makes the stream on the handle; the filebuf uses the length characters at buffer. */
cdecl fstreambase::fstreambase(int handle, char *buffer, int length)
    : buf(handle, buffer, length)
{
    init(&buf);
}
