/* opts: -O -Z -Vs */
/* streambuf::do_sputn. */
#include <iostream.h>

/* sputn() when n do not fit: fill the buffer, then go on character by character */
int _Cdecl streambuf::do_sputn(const char *s, int n)
{
    int i = epptr_ - pptr_;

    if (i > 0) {
        memcpy(pptr_, s, i);
        s += i;
        pptr_ += i;
    }
    while (i < n && sputc(*s++) != EOF) i++;
    return i;
}
