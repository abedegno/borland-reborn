/* opts: -O -Z -Vs */
/* stdiobuf::underflow. */
#include <stdiostr.h>
#include "_ios2.h"

/* the next character, read from the FILE if the get area is empty; EOF at its end */
int _Cdecl stdiobuf::underflow()
{
    int c;

    if (in_avail()) return (unsigned char)*gptr();
    if (!unbuffered() && base()) {
        if (out_waiting() && overflow(EOF) == EOF) return EOF;
        c = getc(sio);
        /* bug: the character goes to the start of the putback area, but the get area is the byte
           behind that area, so the caller next reads whatever was there. EOF is not looked at. */
        char *b = base();
        *b = c;
        setg(b, b + PUTBACK, b + (PUTBACK + 1));
        setp(b + PUTBACK, b + PUTBACK);
    }
    else {
        c = getc(sio);
        if (c == EOF) setg(0, 0, 0);
        else {
            lahead[0] = c;
            setg(lahead, lahead, lahead + 1);
        }
    }
    return c;
}
