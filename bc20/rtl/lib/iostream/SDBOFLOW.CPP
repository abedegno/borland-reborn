/* opts: -O -Z -Vs */
/* stdiobuf::overflow. */
#include <stdiostr.h>
#include "_ios2.h"

/* hand the characters in the put area and then c to the FILE, and empty the buffer */
int _Cdecl stdiobuf::overflow(int c)
{
#ifdef BC30
    char *p;
    int n;
#else
    int n;
    char *p;
#endif

    if (ferror(sio)) return EOF;
    n = out_waiting();
    if (n > 0) {
        p = pbase();
        do {
            putc(*p, sio);
            p++;
        } while (--n);
    }
    if (c != EOF) putc(c, sio);
    char *b = base();
    setp(b + PUTBACK, b + blen());
    setg(b, b + PUTBACK, b + PUTBACK);
    return ferror(sio) ? EOF : 1;
}
