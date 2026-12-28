/* opts: -O -Z -Vs */
/* stdiobuf::seekoff. */
#include <stdiostr.h>
#include "_ios2.h"

/* move the FILE, which has one position for reading and writing, and empty the buffer */
streampos _Cdecl stdiobuf::seekoff(streamoff off, seek_dir dir, int)
{
    int n;
    char *b;

    if ((out_waiting() || in_avail()) && sync() == EOF) return EOF;
    if (dir == ios::beg) n = SEEK_SET;
    else if (dir == ios::end) n = SEEK_END;
    else n = SEEK_CUR;
    n = fseek(sio, off, n);
    b = base();
    if (!unbuffered() && b) {
        setp(b + PUTBACK, b + PUTBACK);
        setg(b, b + PUTBACK, b + PUTBACK);
    }
    return n ? EOF : ftell(sio);
}
