/* opts: -O -Z -Vs */
/* strstreambase constructor with a growing array. */
#include <strstrea.h>

/* a stream base on an array of its own */
_Cdecl strstreambase::strstreambase()
{
    init(&buf);
}
