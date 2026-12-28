/* opts: -O -Z -Vs */
/* ostrstream constructor from a caller's array. */
#include <strstrea.h>
#include <string.h>

/* write into an array of len bytes; ios::app or ios::ate starts at the end of the string in it */
_Cdecl ostrstream::ostrstream(char *array, int len, int mode)
    : strstreambase(array, len, array), ostream(strstreambase::rdbuf())
{
    if (mode & (ios::app | ios::ate))
        strstreambase::rdbuf()->seekoff(strlen(array), ios::beg, ios::out);
}
