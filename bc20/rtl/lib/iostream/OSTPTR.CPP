/* opts: -O -Z -Vs */
/* Inserting a pointer. */
#include <iostream.h>

/* insert a pointer as a hexadecimal number with its 0x: a near one is made far first */
ostream& _Cdecl ostream::operator<< (void *p)
{
    long old = flags();

    setf(hex | showbase, basefield | showbase);
    *this << (unsigned long)(void far *)p;
    flags(old);
    return *this;
}
