/* opts: -O -Z -Vs */
/* ofstream constructor from a file name. */
#include <fstream.h>

/* open a named file for output; ios::out is always added to the mode */
_Cdecl ofstream::ofstream(const char *name, int mode, int prot)
    : fstreambase(name, mode | ios::out, prot)
{
}
