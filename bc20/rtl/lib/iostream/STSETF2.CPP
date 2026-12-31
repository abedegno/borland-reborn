/* opts: -O -Z -Vs */
/* ios::setf with a field. */
#include <iostream.h>

/* set the flags of field to those in f; what they were. ispecial repeats skipws. */
long _Cdecl ios::setf(long f, long field)
{
#ifdef BC30
    long old = x_flags;         /* all that were on */
#else
    long old = x_flags & field;
#endif

    x_flags &= ~field;
    x_flags |= f & field;
    if (x_flags & skipws) ispecial |= skipping;
    else ispecial &= ~skipping;
    return old;
}
