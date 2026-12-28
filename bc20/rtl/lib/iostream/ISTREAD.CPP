/* opts: -O -Z -Vs */
/* istream::read: reads a number of characters. */
#include <iostream.h>

/* Reads size characters; if the input ends before that, the state gets eofbit and failbit. */
istream& cdecl istream::read(signed char *to, int size)
{
    if (ipfx1()) {
        int c = 0;

        while (--size >= 0 && (c = bp->sgetc()) != EOF) {
            *to++ = c;
            ++gcount_;
            bp->stossc();
        }
        if (c == EOF)
            setstate(size >= 0 ? ios::eofbit | ios::failbit : ios::eofbit);
    }
    return *this;
}
