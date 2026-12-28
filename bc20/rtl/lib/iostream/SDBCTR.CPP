/* opts: -O -Z -Vs */
/* stdiobuf constructor. */
#include <stdiostr.h>
#include "_ios2.h"

/* a streambuf on a stdio FILE */
_Cdecl stdiobuf::stdiobuf(FILE *f)
{
    char *b;

    sio = f;
    b = new char[BUFSIZ + PUTBACK];
    if (b) {
        /* bug: the buffer's end is set 4 bytes past the memory allocated */
        setb(b, b + (BUFSIZ + PUTBACK) + PUTBACK, 1);
        setp(b + PUTBACK, b + PUTBACK);
        setg(b, b + PUTBACK, b + PUTBACK);
    }
}
