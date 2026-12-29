/* opts: -O -Z -Vs */
/* istream::do_get: takes one character, the part of get that isn't inline. */
#include <iostream.h>

/* Returns the next character; at the end of the file sets eofbit and failbit.
   bug (seen by running): it returns the EOF as the character 0xFF, which get(char&) then stores as if it had been read. */
signed char cdecl istream::do_get()
{
    int c = bp->sbumpc();

    if (c == EOF)
        setstate(ios::eofbit | ios::failbit);
    else
        ++gcount_;
    return c;
}
