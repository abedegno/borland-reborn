/* opts: -O -Z -Vs */
/* The setprecision manipulator. */
#include <iomanip.h>

/* what the manipulator does to the stream */
static ios& _Cdecl useprecision(ios& s, int n)
{
    s.precision(n);
    return s;
}

/* set the floating-point precision to n digits */
smanip_int _Cdecl setprecision(int n)
{
    return smanip_int(useprecision, n);
}
