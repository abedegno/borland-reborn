/* opts: -O -Z -Vs */
/* ostream::write. */
#include <iostream.h>

/* insert n bytes as they are */
ostream& _Cdecl ostream::write(const signed char *s, int n)
{
    if (!fail())
        if (bp->sputn((const char *)s, n) != n) setstate(badbit);
    return *this;
}
