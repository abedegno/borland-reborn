/* opts: -O -Z -Vs */
/* fstream's constructor that opens a named file. */
#include <fstream.h>

/* Opens the file for reading and writing. */
cdecl fstream::fstream(const char *name, int mode, int protection)
    : fstreambase(name, mode, protection)
{
}
