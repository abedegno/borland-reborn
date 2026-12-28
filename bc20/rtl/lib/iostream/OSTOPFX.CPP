/* opts: -O -Z -Vs */
/* ostream::do_opfx, the work before an insertion. */
#include <iostream.h>

/* flush the tied stream; 0 if this stream has failed */
int _Cdecl ostream::do_opfx()
{
    if (!fail()) {
        if (x_tie) x_tie->flush();
        return 1;
    }
    return 0;
}
