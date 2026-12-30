/* opts: -O1 -Vs -vi- */
/* The setiosflags manipulator as it is in Borland C++ 3.0's IMPDEF.EXE. Its source is the library's MNSETFLG.CPP
 * (../../../rtl/lib/iostream), which has
 *
 *     smanip_long _Cdecl setiosflags(long f) { return smanip_long(addflags, f); }
 *
 * match: the version of 3.0's compiler that made IMPDEF's library returned a class in two ways at once: it filled the place
 * whose address the caller passes, and left its address in DX:AX. No version that was sold does this, so
 * it is written out here. The class to return comes before the argument on the stack, and a function's name in
 * the object file does not say what it returns. */
#define setiosflags sold_setiosflags
#include <iomanip.h>
#undef setiosflags

/* what the manipulator does to the stream: turn format flags on */
static ios& _Cdecl addflags(ios& s, long f)
{
    s.setf(f);
    return s;
}

smanip_long * _Cdecl setiosflags(long firstword)
{
    return (*(smanip_long **)&firstword)->smanip_long::smanip_long(addflags, (&firstword)[1]);
}
