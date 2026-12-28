/* opts: -O -Z -Vs */
/* strstreambuf::freeze. */
#include <strstrea.h>

/* n nonzero: the array now belongs to the caller, neither grows nor is freed; 0 takes it back */
void _Cdecl strstreambuf::freeze(int n)
{
    if (ssbflags & dynamic)
        if (n) ssbflags |= frozen;
        else ssbflags &= ~frozen;
}
