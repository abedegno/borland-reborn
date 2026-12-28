/* opts: -O -Z -Vs */
/* streambuf constructor without a buffer. */
#include <iostream.h>

/* all pointers null, buffered; the first use allocates */
_Cdecl streambuf::streambuf()
{
    alloc_ = 0;
    unbuf_ = 0;
    base_ = 0;
    pbase_ = 0;
    pptr_ = 0;
    epptr_ = 0;
    gptr_ = 0;
    egptr_ = 0;
    eback_ = 0;
    ebuf_ = 0;
}
