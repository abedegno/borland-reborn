/* opts: -O -Z -Vs */
/* streambuf::setb. */
#include <iostream.h>

/* change the buffer to b up to end, freeing one we allocated; owned says to free this one later.
   A null b makes the streambuf unbuffered. */
void _Cdecl streambuf::setb(char *b, char *end, int owned)
{
    if (alloc_ && base_ && base_ != b) delete base_;
    base_ = b;
    ebuf_ = b && end && end >= b ? end : b;
    unbuf_ = b == 0;
    alloc_ = owned && b;
}
