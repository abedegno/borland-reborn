/* opts: -O -Z -Vs */
/* The resetiosflags manipulator. */
#include <iomanip.h>

/* what the manipulator does to the stream: turn format flags off */
static ios& _Cdecl clearflags(ios& s, long f)
{
    s.unsetf(f);
    return s;
}

/* clear the format flags that are set in b */
smanip_long _Cdecl resetiosflags(long b)
{
    return smanip_long(clearflags, b);
}
