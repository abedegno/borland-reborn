/* opts: -O -Z -Vs */
/* streambuf constructor from the caller's buffer. */
#include <iostream.h>

/* use n bytes at b; the get and put areas start out empty */
_Cdecl streambuf::streambuf(char *b, int n)
{
    alloc_ = 0;
    unbuf_ = 0;
    base_ = b;
    ebuf_ = n > 0 ? b + n : b;
    pbase_ = 0;
    pptr_ = 0;
    epptr_ = 0;
    gptr_ = 0;
    egptr_ = 0;
    eback_ = 0;
}
