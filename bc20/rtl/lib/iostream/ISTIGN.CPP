/* opts: -O -Z -Vs */
/* istream::ignore: skips characters. */
#include <iostream.h>

/* Takes at most count characters, up to and with the delimiter. */
istream& cdecl istream::ignore(int count, int delimiter)
{
    if (ipfx1()) {
        int c = 0;

        while (--count >= 0 && (c = bp->sgetc()) != EOF) {
            ++gcount_;
            bp->stossc();
            if (c == delimiter)
                break;
        }
        if (c == EOF)
            setstate(ios::eofbit);
    }
    return *this;
}
