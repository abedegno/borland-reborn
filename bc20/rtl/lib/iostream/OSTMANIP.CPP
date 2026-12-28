/* opts: -O -Z -Vs */
/* Applying an ios manipulator to an ostream. */
#include <iostream.h>

/* s << dec and the like: call the manipulator on this stream's ios part */
ostream& _Cdecl ostream::operator<< (ios& (_Cdecl *f)(ios&))
{
    (*f)(*(ios *)this);
    return *this;
}
