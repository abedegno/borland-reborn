/* opts: -O -Z -Vs */
/* ifstream's constructor that opens a named file. */
#include <fstream.h>

/* Opens the file for reading. The file is always opened for reading, whatever the mode says;
   but Turbo C++ 1.01 takes the mode as it is. */
cdecl ifstream::ifstream(const char *name, int mode, int protection)
#ifdef TC101
    : fstreambase(name, mode, protection)
#else
    : fstreambase(name, mode | ios::in, protection)
#endif
{
}
