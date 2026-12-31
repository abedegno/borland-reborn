/* opts: -O -Z -Vs */
/* ios::setf with one argument. */
#include <iostream.h>

/* turn on the flags in f; which of them were on. ispecial repeats skipws. */
long _Cdecl ios::setf(long f)
{
#ifdef BC30
    long old = x_flags;         /* all that were on */
#else
    long old = x_flags & f;
#endif

#ifdef BC30
    /* a flag of one of the fields replaces the others of that field */
    if (f & adjustfield) x_flags &= ~adjustfield;
    if (f & basefield) x_flags &= ~basefield;
    if (f & floatfield) x_flags &= ~floatfield;
#endif
    x_flags |= f;
    if (x_flags & skipws) ispecial |= skipping;
    else ispecial &= ~skipping;
    return old;
}
