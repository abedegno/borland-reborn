/* opts: -O -Z -Vs */
/* strstreambuf::overflow. */
#include <strstrea.h>

/* put c in the array, which first grows by 4 bytes if it is full, ours and not frozen */
int _Cdecl strstreambuf::overflow(int c)
{
    if ((ssbflags & (dynamic | frozen)) == dynamic) {
        if (!base()) doallocate();
        if (!pbase()) setp(base(), ebuf());
    }
    if (pbase()) {
        if (pptr() >= epptr() && (ssbflags & (dynamic | frozen)) == dynamic) {
            char *old = base();
            int len = blen();
#ifdef BC30
            /* bug: allocf and freef are not used here */
#else
            /* bug: allocf is not used here, and the old array is never freed */
#endif
            char *b = new char[len + 4];
            int backoff, getoff, endoff;

            if (!b) return EOF;
            memcpy(b, old, len);
            int putoff = pptr() - old;
            int getting = gptr() ? 1 : 0;
            if (getting) {
                backoff = eback() - old;
                getoff = gptr() - old;
                endoff = egptr() - old;
            }
            setb(b, b + len + 4);
            setp(b, ebuf());
            pbump(putoff);
            if (getting) setg(b + backoff, b + getoff, b + endoff);
#ifdef BC30
            delete old;
#endif
        }
        if (pptr() < epptr()) return sputc(c);
    }
    return EOF;
}
