/* opts: -O -Z -Vs */
/* Old ios::skip, kept for streams 1.2. */
#include <iostream.h>

/* turn skipping white space on or off; whether it was on */
int _Cdecl ios::skip(int on)
{
    int old = ispecial & skipping;

    if (on) {
        ispecial |= skipping;
        x_flags |= skipws;
    }
    else {
        ispecial &= ~skipping;
        x_flags &= ~skipws;
    }
    return old ? 1 : 0;
}
