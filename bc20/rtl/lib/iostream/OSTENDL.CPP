/* opts: -O -Z -Vs */
/* The endl manipulator. */
#include <iostream.h>

/* insert a newline and flush */
ostream& _Cdecl endl(ostream& s)
{
    s << '\n';
    s.flush();
    return s;
}
