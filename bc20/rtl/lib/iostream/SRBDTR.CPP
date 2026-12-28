/* opts: -O -Z -Vs */
/* strstreambuf destructor. */
#include <strstrea.h>

/* free the array if it is ours and str() has not given it away */
_Cdecl strstreambuf::~strstreambuf()
{
    if ((ssbflags & (dynamic | frozen)) == dynamic)
        if (freef) (*freef)(base());
        else delete base();
}
