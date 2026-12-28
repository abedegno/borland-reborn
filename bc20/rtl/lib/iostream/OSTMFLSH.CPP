/* opts: -O -Z -Vs */
/* The flush manipulator. */
#include <iostream.h>

/* flush the stream */
ostream& _Cdecl flush(ostream& s)
{
    s.flush();
    return s;
}
