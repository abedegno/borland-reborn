/* opts: -O -Z -Vs */
/* ofstream constructor from a file name. */
#include <fstream.h>

/* open a named file as the mode says; Borland C++ 2.0's adds ios::out to it */
_Cdecl ofstream::ofstream(const char *name, int mode, int prot)
    : fstreambase(name, mode, prot)
{
}
