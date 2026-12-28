/* opts: -O -Z -Vs */
/* strstreambuf::doallocate. */
#include <strstrea.h>

/* the first allocation: the size setbuf() asked for, or 16 bytes */
int _Cdecl strstreambuf::doallocate()
{
    int n = next_alloc ? next_alloc : 16;
    char *b;

    if (allocf) b = (char *)(*allocf)(n);
    else b = new char[n];
    if (!b) return EOF;
    next_alloc = 0;
    setb(b, b + n);
    *b = 0;
    return 1;
}
