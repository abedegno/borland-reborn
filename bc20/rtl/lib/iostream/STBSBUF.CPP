/* opts: -O -Z -Vs */
/* streambuf::setbuf. */
#include <iostream.h>

/* use the caller's buffer of n bytes */
streambuf *_Cdecl streambuf::setbuf(signed char *b, int n)
{
    setb((char *)b, (char *)b + n);
    return this;
}
