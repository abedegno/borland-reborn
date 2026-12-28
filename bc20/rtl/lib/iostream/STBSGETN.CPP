/* opts: -O -Z -Vs */
/* streambuf::sgetn. */
#include <iostream.h>

/* get n characters; how many there were */
int _Cdecl streambuf::sgetn(char *s, int n)
{
    if (n <= egptr_ - gptr_) {
        memcpy(s, gptr_, n);
        gbump(n);
        return n;
    }
    return do_sgetn(s, n);
}
