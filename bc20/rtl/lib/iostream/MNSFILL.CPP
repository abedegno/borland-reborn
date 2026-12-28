/* opts: -O -Z -Vs */
/* The setfill manipulator. */
#include <iomanip.h>

/* what the manipulator does to the stream */
static ios& _Cdecl usefill(ios& s, int c)
{
    s.fill(c);
    return s;
}

/* set the character that pads a field */
smanip_int _Cdecl setfill(int c)
{
    return smanip_int(usefill, c);
}
