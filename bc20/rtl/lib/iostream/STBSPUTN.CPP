/* opts: -O -Z -Vs */
/* streambuf::sputn. */
#include <iostream.h>

/* put n characters; how many were taken */
int _Cdecl streambuf::sputn(const char *s, int n)
{
    if (n <= epptr_ - pptr_) {
        memcpy(pptr_, s, n);
        pbump(n);
        return n;
    }
    return do_sputn(s, n);
}
