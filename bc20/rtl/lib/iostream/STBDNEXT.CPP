/* opts: -O -Z -Vs */
/* streambuf::do_snextc. */
#include <iostream.h>

/* snextc() has moved past the last character: fill the buffer and return the next one */
int _Cdecl streambuf::do_snextc()
{
    if (underflow() == EOF) return EOF;
    return (unsigned char)*gptr_;
}
