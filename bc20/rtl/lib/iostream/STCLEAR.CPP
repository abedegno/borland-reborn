/* opts: -O -Z -Vs */
/* ios::clear. */
#include <iostream.h>

/* set the state bits, keeping hardfail; ispecial and ospecial carry a copy in their low bytes */
void _Cdecl ios::clear(int bits)
{
    state = (bits & 0xFF) | (state & hardfail);
    ispecial = (ispecial & ~0xFF) | state;
    ospecial = (ospecial & ~0xFF) | state;
}
