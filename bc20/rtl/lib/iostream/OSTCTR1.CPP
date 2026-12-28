/* opts: -O -Z -Vs */
/* ostream constructor without a buffer. */
#include <iostream.h>

/* for derived classes: they call init() themselves */
_Cdecl ostream::ostream()
{
}
