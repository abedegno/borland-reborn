/* opts: -O -Z -Vs */
/* ofstream constructor from a file handle and a buffer. */
#include <fstream.h>

/* write to a file that is already open, through the caller's buffer of len bytes */
_Cdecl ofstream::ofstream(int fd, char *buffer, int len) : fstreambase(fd, buffer, len)
{
}
