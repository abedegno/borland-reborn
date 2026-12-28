/* opts: -O -Z -Vs */
/* iostream's constructor for derived classes. */
#include <iostream.h>

/* Leaves the stream without a buffer: the derived class calls ios::init. */
cdecl iostream::iostream()
{
}
