/* opts: -O -Z -Vs */
/* istream::getline: reads a line. */
#include <iostream.h>

/* Reads at most size - 1 characters, up to and with the delimiter, and puts a 0 after
   them. Borland C++ 2.0's takes the delimiter but does not store it. The
   state gets failbit if the input ended before the first.
   bug: a delimiter above 127 is never found, because it is negative and the characters aren't. */
istream& cdecl istream::getline(signed char *text, int size, char delimiter)
{
    if (ipfx1()) {
        signed char *start = text;
        int c = 0;

        while (--size > 0 && (c = bp->sgetc()) != EOF) {
            *text++ = c;
            ++gcount_;
            bp->stossc();
            if (c == delimiter)
                break;
        }
        if (c == EOF)
            setstate(text == start ? ios::eofbit | ios::failbit : ios::eofbit);
    }
    *text = 0;
    return *this;
}
