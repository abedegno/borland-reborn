/* opts: -O -Z -Vs */
/* strstreambuf::init. */
#include <strstrea.h>
#include <string.h>

/* use the array s: n bytes, or up to its zero byte (n is 0), or without a limit (n is negative).
   With start the part before it can be read and the rest written; without it all is for reading. */
void _Cdecl strstreambuf::init(signed char *s, int n, signed char *start)
{
    ssbflags = 0;
    if (n == 0) n = strlen((char *)s);
    else if (n < 0) {
        n = 0x7FFF;
        ssbflags |= unlimited;
    }
    setb((char *)s, (char *)s + n);
    if (start) {
        setp((char *)start, ebuf());
#ifdef BC30
        setg((char *)s, (char *)s, (char *)(s + n < start ? s + n : start));
#else
        setg((char *)s, (char *)s, (char *)start);
#endif
    }
    else setg((char *)s, (char *)s, ebuf());
    allocf = 0;
    freef = 0;
}
