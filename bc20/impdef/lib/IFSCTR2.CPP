/* opts: -O -Z -Vs */
/* ifstream's constructor that opens a named file. */
#include <fstream.h>

/* Opens the file as the mode says. Borland C++ 2.0's adds ios::in to it. */
cdecl ifstream::ifstream(const char *name, int mode, int protection)
    : fstreambase(name, mode, protection)
{
}
