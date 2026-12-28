/* opts: -O -Z -Vs */
/* ios::setstate. */
#include <iostream.h>

/* turn on state bits, and their copies in ispecial and ospecial */
void _Cdecl ios::setstate(int bits)
{
    state |= bits & 0xFF;
    ispecial |= bits & ~(skipping | tied);
    ospecial |= bits & ~tied;
}
