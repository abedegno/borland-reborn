/* opts: -O -Z -Vs */
/* ofstream constructor from a file name. */
#include <fstream.h>

/* open a named file for output; ios::out is always added to the mode, but not by Turbo C++ 1.01 */
_Cdecl ofstream::ofstream(const char *name, int mode, int prot)
#ifdef TC101
    : fstreambase(name, mode, prot)
#else
    : fstreambase(name, mode | ios::out, prot)
#endif
{
}
