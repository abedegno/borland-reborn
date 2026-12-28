/* opts: -O -Z -Vs */
/* The setiosflags manipulator. */
#include <iomanip.h>

/* what the manipulator does to the stream: turn format flags on */
static ios& _Cdecl addflags(ios& s, long f)
{
    s.setf(f);
    return s;
}

/* set the format flags that are set in b */
smanip_long _Cdecl setiosflags(long b)
{
    return smanip_long(addflags, b);
}
