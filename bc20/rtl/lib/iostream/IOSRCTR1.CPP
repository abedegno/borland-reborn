/* opts: -O -Z -Vs */
/* strstream's constructor with a buffer that grows. */
#include <strstrea.h>

/* The base classes do the work. */
cdecl strstream::strstream() : iostream(strstreambase::rdbuf())
{
}
