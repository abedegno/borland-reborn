/* opts: -O -Z -Vs */
/* The hex manipulator. */
#include <iostream.h>

/* convert numbers in hexadecimal */
ios& _Cdecl hex(ios& s)
{
    s.setf(ios::hex, ios::basefield);
    return s;
}
