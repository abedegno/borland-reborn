/* opts: -O -Z -Vs */
/* streambuf::doallocate. */
#include <iostream.h>

#define BUFFER 1024

/* allocate the usual buffer */
int _Cdecl streambuf::doallocate()
{
    char *b = new char[BUFFER];

    if (!b) return EOF;
    base_ = b;
    ebuf_ = b + BUFFER;
    alloc_ = 1;
    return 1;
}
