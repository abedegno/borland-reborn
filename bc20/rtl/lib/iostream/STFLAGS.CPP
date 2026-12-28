/* opts: -O -Z -Vs */
/* ios::flags, setting. */
#include <iostream.h>

/* set all format flags; the old ones. ispecial repeats skipws. */
long _Cdecl ios::flags(long f)
{
    long old = x_flags;

    x_flags = f;
    if (f & skipws) ispecial |= skipping;
    else ispecial &= ~skipping;
    return old;
}
