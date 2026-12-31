/* opts: -O -Z -Vs */
/* The setw manipulator. */
#include <iomanip.h>

/* what the manipulator does to the stream */
static ios& _Cdecl swidth(ios& s, int n)
{
    s.width(n);
    return s;
}

/* set the field width of the next item to n */
smanip_int _Cdecl setw(int n)
{
    return smanip_int(swidth, n);
}
