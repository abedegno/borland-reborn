/* opts: -O -Z -Vs */
/* strstreambuf constructor, growing array. */
#include <strstrea.h>

/* an array from new that grows as needed */
_Cdecl strstreambuf::strstreambuf()
{
    /* bug: next_alloc is not set here or in the other constructors, and doallocate() reads it */
    allocf = 0;
    freef = 0;
    ssbflags = dynamic;
}
