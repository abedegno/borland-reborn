/* opts: -O -Z -Vs */
/* strstreambuf::setbuf. */
#include <strstrea.h>

/* only for a null pointer: n is the size of the next allocation. Anything else is refused. */
streambuf *_Cdecl strstreambuf::setbuf(char *p, int n)
{
    if (p) return 0;
    if (n > 4) next_alloc = n;
    return this;
}
