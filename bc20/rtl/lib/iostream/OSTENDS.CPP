/* opts: -O -Z -Vs */
/* The ends manipulator. */
#include <iostream.h>

/* insert the zero byte that ends a string */
ostream& _Cdecl ends(ostream& s)
{
    s << '\0';
    return s;
}
