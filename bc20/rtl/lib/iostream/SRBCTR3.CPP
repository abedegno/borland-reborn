/* opts: -O -Z -Vs */
/* strstreambuf constructor, growing array with a first size. */
#include <strstrea.h>

/* the same, with n bytes (16 at least) to start with */
_Cdecl strstreambuf::strstreambuf(int n)
{
    char *b;

    if (n < 16) n = 16;
    b = new char[n];
    setb(b, b + n);
    *b = 0;
    allocf = 0;
    freef = 0;
#ifdef BC30
    next_alloc = 0;
#endif
    ssbflags = dynamic;
}
