/* opts: -O -Z -Vs */
/* strstreambuf constructor, growing array. */
#include <strstrea.h>

/* an array from new that grows as needed */
_Cdecl strstreambuf::strstreambuf()
{
    /* bug, not in 3.0: next_alloc is not set here or in the other constructors, and doallocate() reads it */
    allocf = 0;
    freef = 0;
#ifdef BC30
    next_alloc = 0;
#endif
    ssbflags = dynamic;
}
