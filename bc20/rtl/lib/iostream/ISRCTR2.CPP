/* opts: -O -Z -Vs */
/* istrstream's constructor on an array of characters. */
#include <strstrea.h>

/* Makes a stream that reads the size characters at text. */
cdecl istrstream::istrstream(char *text, int size)
    : strstreambase(text, size, 0), istream(strstreambase::rdbuf())
{
}
