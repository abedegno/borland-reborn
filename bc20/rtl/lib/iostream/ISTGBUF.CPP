/* opts: -O -Z -Vs */
/* istream::get into a streambuf. */
#include <iostream.h>

/* Copies characters to the buffer up to the delimiter, which stays in the stream.
   bug: a delimiter above 127 is never found, because it is negative and the characters aren't. */
istream& cdecl istream::get(streambuf& to, char delimiter)
{
    if (ipfx1()) {
        int c;
        int failed = 0;

        while ((c = bp->sgetc()) != delimiter && c != EOF) {
            if (to.sputc(c) == EOF) {
                failed = 1;
                break;
            }
            ++gcount_;
            bp->stossc();
        }
        if (c == EOF)
            setstate(ios::eofbit);
        if (failed)
            setstate(ios::failbit);
    }
    return *this;
}
