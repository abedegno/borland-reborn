/* opts: -O -Z -Vs */
/* istream::getline: reads a line. */
#include <iostream.h>

/* Reads at most size - 1 characters, up to the delimiter, which is taken but not stored, and
   puts a 0 after them. The state gets failbit if the input ended before the first.
   bug (seen by running): Turbo C++ 1.01 stores the delimiter too.
   bug: a delimiter above 127 is never found, because it is negative and the characters aren't. */
istream& cdecl istream::getline(signed char *text, int size, char delimiter)
{
    if (ipfx1()) {
        signed char *start = text;
        int c = 0;

        while (--size > 0 && (c = bp->sgetc()) != EOF) {
#ifdef TC101
            *text++ = c;
#endif
            ++gcount_;
            bp->stossc();
            if (c == delimiter)
                break;
#ifndef TC101
            *text++ = c;
#endif
        }
        if (c == EOF)
            setstate(text == start ? ios::eofbit | ios::failbit : ios::eofbit);
    }
    *text = 0;
    return *this;
}
