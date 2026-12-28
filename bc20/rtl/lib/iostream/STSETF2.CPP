/* opts: -O -Z -Vs */
/* ios::setf with a field. */
#include <iostream.h>

/* set the flags of field to those in f; what they were. ispecial repeats skipws. */
long _Cdecl ios::setf(long f, long field)
{
    long old = x_flags & field;

    x_flags &= ~field;
    x_flags |= f & field;
    if (x_flags & skipws) ispecial |= skipping;
    else ispecial &= ~skipping;
    return old;
}
