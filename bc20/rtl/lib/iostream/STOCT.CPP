/* opts: -O -Z -Vs */
/* The oct manipulator. */
#include <iostream.h>

/* convert numbers in octal */
ios& _Cdecl oct(ios& s)
{
    s.setf(ios::oct, ios::basefield);
    return s;
}
