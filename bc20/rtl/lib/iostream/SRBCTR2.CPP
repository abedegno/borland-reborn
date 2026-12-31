/* opts: -O -Z -Vs */
/* strstreambuf constructor, growing array with the caller's allocator. */
#include <strstrea.h>

/* the same, with functions to use in place of new and delete */
_Cdecl strstreambuf::strstreambuf(void *(*a)(long), void (*f)(void *))
{
    allocf = a;
    freef = f;
#ifdef BC30
    next_alloc = 0;
#endif
    ssbflags = dynamic;
}
