/* opts: -O -Z -Vs */
/* strstreambuf constructor from the caller's array, unsigned. */
#include <strstrea.h>

/* the same for unsigned characters */
_Cdecl strstreambuf::strstreambuf(unsigned char *s, int n, unsigned char *start)
{
    init((signed char *)s, n, (signed char *)start);
}
