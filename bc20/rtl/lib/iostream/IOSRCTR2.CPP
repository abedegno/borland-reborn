/* opts: -O -Z -Vs */
/* strstream's constructor on the caller's characters. */
#include <strstrea.h>
#include <string.h>

/* Makes a stream that reads and writes the size characters at text. With ios::app or ios::ate
   in the mode it writes from the end of the string there. */
cdecl strstream::strstream(char *text, int size, int mode)
    : strstreambase(text, size, text), iostream(strstreambase::rdbuf())
{
    if (mode & (ios::app | ios::ate))
        strstreambase::rdbuf()->seekoff(strlen(text), ios::beg, ios::out);
}
