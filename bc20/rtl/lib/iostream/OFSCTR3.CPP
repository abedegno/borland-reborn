/* opts: -O -Z -Vs */
/* ofstream constructor from a file handle. */
#include <fstream.h>

/* write to a file that is already open */
_Cdecl ofstream::ofstream(int fd) : fstreambase(fd)
{
}
