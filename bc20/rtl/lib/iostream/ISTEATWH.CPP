/* opts: -O -Z -Vs */
/* istream::eatwhite: skips white space. */
#include <iostream.h>
#include <ctype.h>

/* Takes characters up to the first that isn't white space. At the end of the input the state
   gets eofbit, and since Borland C++ 2.0 failbit too.
   bug (seen by running): without failbit, Turbo C++ 1.01's `while (in >> n)` never ends if white
   space follows the last number, and n gets whatever was on the stack. */
void cdecl istream::eatwhite()
{
    int c;

    /* match: the comma, not isspace(c = ...) */
    while (c = bp->sgetc(), isspace(c)) {
        bp->stossc();
        ++gcount_;
    }
    if (c == EOF)
#ifdef TC101
        setstate(ios::eofbit);
#else
        setstate(ios::eofbit | ios::failbit);
#endif
}
