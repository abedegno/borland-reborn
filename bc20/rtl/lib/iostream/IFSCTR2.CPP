/* opts: -O -Z -Vs */
/* ifstream's constructor that opens a named file. */
#include <fstream.h>

/* Opens the file for reading. The file is always opened for reading, whatever the mode says. */
cdecl ifstream::ifstream(const char *name, int mode, int protection)
    : fstreambase(name, mode | ios::in, protection)
{
}
