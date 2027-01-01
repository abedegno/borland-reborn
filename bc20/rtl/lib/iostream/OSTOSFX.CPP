/* opts: -O -Z -Vs */
/* ostream::do_osfx, the work after an insertion. */
#include <iostream.h>

/* the unitbuf flag flushes this stream, the stdio flag flushes cout and clog */
void _Cdecl ostream::do_osfx()
{
    if (!fail() && (x_flags & unitbuf)) flush();
#ifndef _RTLDLL                         /* each program has its own cout */
    if (x_flags & stdio) {
        cout.flush();
        clog.flush();
    }
#endif
}
