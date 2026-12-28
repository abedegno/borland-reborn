/* opts: -O -Z -Vs */
/* The setbase manipulator. */
#include <iomanip.h>

/* what the manipulator does to the stream: choose one conversion flag, or none */
static ios& _Cdecl usebase(ios& s, int b)
{
    long f = 0;

    if (b == 16) f = ios::hex;
    else if (b == 10) f = ios::dec;
    else if (b == 8) f = ios::oct;
    s.setf(f, ios::basefield);
    return s;
}

/* set the conversion base to 8, 10 or 16; any other value leaves no base flag set */
smanip_int _Cdecl setbase(int b)
{
    return smanip_int(usebase, b);
}
