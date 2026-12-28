/* opts: -O -Z -Vs */
/* ios::unsetf. */
#include <iostream.h>

/* turn off the flags in f; which of them were on. ispecial repeats skipws. */
long _Cdecl ios::unsetf(long f)
{
    long old = x_flags & f;

    x_flags &= ~f;
    if (x_flags & skipws) ispecial |= skipping;
    else ispecial &= ~skipping;
    return old;
}
