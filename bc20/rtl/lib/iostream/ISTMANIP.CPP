/* opts: -O -Z -Vs */
/* istream::operator>> for the manipulators of ios (dec, hex, oct). */
#include <iostream.h>

/* Calls the manipulator on this stream. */
istream& cdecl istream::operator>> (ios& (cdecl *manipulator)(ios&))
{
    /* match: through a pointer, which is tested for 0 on the way to ios */
    (*manipulator)(*(ios *) this);
    return *this;
}
