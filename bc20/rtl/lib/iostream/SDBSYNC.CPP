/* opts: -O -Z -Vs */
/* stdiobuf::sync. */
#include <stdiostr.h>

/* write out what waits in the put area, or give the characters not read back to the FILE */
int _Cdecl stdiobuf::sync()
{
    int n;
    char *p;

    if (out_waiting()) {
        if (overflow(EOF) == EOF) return EOF;
    }
    else if ((n = in_avail()) > 0) {
        p = egptr();
        do {
            p--;
            ungetc(*p, sio);
            n--;
        } while (n != 0);
        p = egptr();
        setp(p, p);
        setg(eback(), p, p);
    }
    fseek(sio, 0L, SEEK_CUR);
    return ferror(sio) ? EOF : 0;
}
