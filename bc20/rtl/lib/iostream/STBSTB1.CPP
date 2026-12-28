/* opts: -O -Z -Vs */
/* Old streambuf::setbuf, kept for streams 1.2. */
#include <iostream.h>

/* use the caller's buffer of n bytes, of which the first used are filled already */
streambuf *_Cdecl streambuf::setbuf(char *b, int n, int used)
{
    setb(b, b + n);
    setp(b + used, b + n);
    return this;
}
