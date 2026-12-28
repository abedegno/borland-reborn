/* opts: -O -Z -Vs */
/* strstreambuf::underflow. */
#include <strstrea.h>

/* the next character; the get area is stretched to take in what has been written since */
int _Cdecl strstreambuf::underflow()
{
    if (egptr() > gptr()) return (unsigned char)*gptr();
    if (base() && !unbuffered() && pptr() > pbase()) {
        if (!gptr() || gptr() < pbase()) {
            setg(base(), pbase(), pptr());
            return (unsigned char)*gptr();
        }
        if (gptr() < pptr()) {
            setg(eback(), gptr(), pptr());
            return (unsigned char)*gptr();
        }
    }
    return EOF;
}
