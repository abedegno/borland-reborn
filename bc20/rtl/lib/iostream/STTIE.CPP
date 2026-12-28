/* opts: -O -Z -Vs */
/* ios::tie, setting. */
#include <iostream.h>

/* tie an output stream to this one, to be flushed before each use; flush and return the old one */
ostream *_Cdecl ios::tie(ostream *s)
{
    ostream *old = x_tie;

    if (old) old->flush();
    x_tie = s;
    if (s) {
        ispecial |= tied;
        ospecial |= tied;
    }
    else {
        ispecial &= ~tied;
        ospecial &= ~tied;
    }
    return old;
}
