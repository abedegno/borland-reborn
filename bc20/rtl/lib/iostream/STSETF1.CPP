/* opts: -O -Z -Vs */
/* ios::setf with one argument. */
#include <iostream.h>

/* turn on the flags in f; which of them were on. ispecial repeats skipws. */
long _Cdecl ios::setf(long f)
{
    long old = x_flags & f;

    x_flags |= f;
    if (x_flags & skipws) ispecial |= skipping;
    else ispecial &= ~skipping;
    return old;
}
