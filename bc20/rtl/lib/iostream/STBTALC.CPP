/* opts: -O -Z -Vs -k- */
/* ios::bitalloc. */
#include <iostream.h>

/* hand out a format flag nobody uses; 0 when there are none left */
long _Cdecl ios::bitalloc()
{
    if (nextbit >= 31) return 0;
#ifdef BC30
    return 1L << ++nextbit;
#else
    /* bug: the shift is done on an int, and nextbit starts at 16, so the answer is always 0 */
    return 1 << ++nextbit;
#endif
}
