/* opts: -O -Z -Vs */
/* ostream::outstr, which inserts a string in a field. */
#include <iostream.h>
#include <string.h>

/* insert prefix (a sign or a base, may be 0) and s, padded to the field width; the width goes
   back to 0. The padding comes first, between the two (internal) or last (left). */
void _Cdecl ostream::outstr(const signed char *s, const signed char *prefix)
{
    if (opfx()) {
        int plen = prefix ? strlen((const char *)prefix) : 0;
        int slen = s ? strlen((const char *)s) : 0;
        int pad = width(0) - plen - slen;

        if (!(x_flags & (left | internal)))
            while (--pad >= 0)
                if (bp->sputc(x_fill) == EOF) {
                    setstate(badbit);
                    break;
                }
        if (!fail() && plen)
            if (bp->sputn((const char *)prefix, plen) != plen) setstate(badbit);
        if (!fail() && (x_flags & internal))
            while (--pad >= 0)
                if (bp->sputc(x_fill) == EOF) {
                    setstate(badbit);
                    break;
                }
        if (!fail() && slen)
            if (bp->sputn((const char *)s, slen) != slen) setstate(badbit);
        if (!fail() && (x_flags & left))
            while (--pad >= 0)
                if (bp->sputc(x_fill) == EOF) {
                    setstate(badbit);
                    break;
                }
    }
    osfx();
}
