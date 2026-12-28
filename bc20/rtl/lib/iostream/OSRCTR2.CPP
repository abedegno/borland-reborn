/* opts: -O -Z -Vs */
/* ostrstream constructor with an array of its own. */
#include <strstrea.h>

/* write into an array that is allocated and grows as needed */
_Cdecl ostrstream::ostrstream() : ostream(strstreambase::rdbuf())
{
}
