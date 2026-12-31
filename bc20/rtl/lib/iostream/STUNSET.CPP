/* opts: -O -Z -Vs */
/* ios::unsetf. */
#include <iostream.h>

/* turn off the flags in f; which of them were on. ispecial repeats skipws. */
long _Cdecl ios::unsetf(long f)
{
#ifdef BC30
    long old = x_flags;         /* all that were on */
#else
    long old = x_flags & f;
#endif

    x_flags &= ~f;
    if (x_flags & skipws) ispecial |= skipping;
    else ispecial &= ~skipping;
    return old;
}
