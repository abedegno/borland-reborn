/* opts: -O -Z -Vs -k- */
/* ios::xalloc. */
#include <iostream.h>

/* hand out the index of a new user word */
int _Cdecl ios::xalloc()
{
    return ++usercount;
}
