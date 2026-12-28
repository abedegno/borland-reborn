/* opts: -O -Z -Vs */
/* istream's constructor for derived classes. */
#include <iostream.h>

/* Leaves the stream without a buffer: the derived class calls ios::init. */
cdecl istream::istream()
{
    gcount_ = 0;
}
