/* opts: -O -Z -Vs */
/* streambuf::underflow. */
#include <iostream.h>

/* the next character if the buffer has one; the base class cannot read more */
int _Cdecl streambuf::underflow()
{
    if (egptr_ > gptr_) return (unsigned char)*gptr_;
    gptr_ = egptr_;
    return EOF;
}
