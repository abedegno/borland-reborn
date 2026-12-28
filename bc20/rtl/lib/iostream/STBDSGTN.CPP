/* opts: -O -Z -Vs */
/* streambuf::do_sgetn. */
#include <iostream.h>

/* sgetn() when the buffer holds fewer than n: take all of it, then go on character by character */
int _Cdecl streambuf::do_sgetn(char *s, int n)
{
    int c;
    int i = in_avail();

    if (i > 0) {
        memcpy(s, gptr_, i);
        s += i;
        gptr_ += i;
    }
    while (i < n && (c = sbumpc()) != EOF) {
        *s++ = c;
        i++;
    }
    return i;
}
