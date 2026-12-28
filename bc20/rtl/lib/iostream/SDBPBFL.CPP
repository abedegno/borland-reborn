/* opts: -O -Z -Vs */
/* stdiobuf::pbackfail. */
#include <stdiostr.h>

/* no room to put c back in the buffer: give it to the FILE */
int _Cdecl stdiobuf::pbackfail(int c)
{
    return ungetc(c, sio);
}
