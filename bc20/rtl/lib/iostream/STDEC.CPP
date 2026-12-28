/* opts: -O -Z -Vs */
/* The dec manipulator. */
#include <iostream.h>

/* convert numbers in decimal */
ios& _Cdecl dec(ios& s)
{
    s.setf(ios::dec, ios::basefield);
    return s;
}
