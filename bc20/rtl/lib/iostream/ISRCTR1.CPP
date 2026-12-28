/* opts: -O -Z -Vs */
/* istrstream's constructor on a string. */
#include <strstrea.h>

/* Makes a stream that reads the string up to its 0. */
cdecl istrstream::istrstream(char *text)
    : strstreambase(text, 0, 0), istream(strstreambase::rdbuf())
{
}
