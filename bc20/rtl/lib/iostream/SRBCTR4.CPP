/* opts: -O -Z -Vs */
/* strstreambuf constructor from the caller's array. */
#include <strstrea.h>

/* read from s, and write from start on; init() explains n */
_Cdecl strstreambuf::strstreambuf(signed char *s, int n, signed char *start)
{
    init(s, n, start);
}
