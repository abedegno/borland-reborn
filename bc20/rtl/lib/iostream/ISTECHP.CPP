/* opts: -O -Z -Vs */
/* istream::operator>> into a string. */
#include <iostream.h>
#include <ctype.h>

/* Reads a word: characters up to white space, at most width() - 1 if a width is set. A 0 is
   put after it. The state gets failbit if the input ended before the word.
   In Turbo C++ 1.01 text is left alone if the stream was in a bad state already. */
istream& cdecl istream::operator>> (signed char *text)
{
    if (ipfx0()) {
        signed char *start = text;
        int c = 0;
        int room = width(0);        /* 0: no limit (nearly: it counts down from 65536) */

        /* match: the comma, not isspace(c = ...) */
        while (--room && (c = bp->sgetc(), !isspace(c)) && c != EOF) {
            *text++ = c;
            bp->stossc();
        }
        if (c == EOF)
            setstate(text == start ? ios::eofbit | ios::failbit : ios::eofbit);
#ifdef TC101
        *text = 0;
    }
#else
    }
    *text = 0;
#endif
    return *this;
}
