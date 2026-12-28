/* opts: -O -Z -Vs */
/* istream::eatwhite: skips white space. */
#include <iostream.h>
#include <ctype.h>

/* Takes characters up to the first that isn't white space. */
void cdecl istream::eatwhite()
{
    int c;

    /* match: the comma, not isspace(c = ...) */
    while (c = bp->sgetc(), isspace(c)) {
        bp->stossc();
        ++gcount_;
    }
    if (c == EOF)
        setstate(ios::eofbit | ios::failbit);
}
