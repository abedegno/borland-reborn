/* opts: -O1 -Vs -vi- */
/* The setw manipulator as it is in Borland C++ 3.0's IMPDEF.EXE. Its source is the library's MNSETW.CPP
 * (../../../rtl/lib/iostream), which has
 *
 *     smanip_int _Cdecl setw(int n) { return smanip_int(usewidth, n); }
 *
 * match: the version of 3.0's compiler that made IMPDEF's library returned a class in two ways at once: it filled the place
 * whose address the caller passes, and left the class itself in DX:AX. No version that was sold does this, so
 * it is written out here. The class to return comes before the argument on the stack, and a function's name in
 * the object file does not say what it returns. */
#define setw sold_setw
#include <iomanip.h>
#undef setw

/* what the manipulator does to the stream: set the field width */
static ios& _Cdecl usewidth(ios& s, int n)
{
    s.width(n);
    return s;
}

long _Cdecl setw(int firstword)
{
    return *(long *)(*(smanip_int **)&firstword)->smanip_int::smanip_int(usewidth, ((int *)&firstword)[2]);
}
