/* opts: -O -Z -Vs */
/* istream::get into an array of characters. */
#include <iostream.h>

/* Reads at most size - 1 characters, up to the delimiter, which stays in the stream, and puts
   a 0 after them. The state gets failbit if the input ended before the first.
   bug: a delimiter above 127 is never found, because it is negative and the characters aren't. */
istream& cdecl istream::get(signed char *text, int size, char delimiter)
{
    if (ipfx1()) {
        signed char *start = text;
        int c = 0;

        while (--size > 0 && (c = bp->sgetc()) != delimiter && c != EOF) {
            *text++ = c;
            ++gcount_;
            bp->stossc();
        }
        if (c == EOF)
            setstate(text == start ? ios::eofbit | ios::failbit : ios::eofbit);
    }
    *text = 0;
    return *this;
}
