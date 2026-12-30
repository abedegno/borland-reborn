/* opts: -O -Z -Vs */
/* istream::ipfx: what every extraction does first. In Turbo C++ 1.01 this is do_ipfx, which an
   inline ipfx calls if the stream is in a bad state, is tied or skips white space. */
#include <iostream.h>

#ifdef TC101
#define ipfx    do_ipfx
#endif

/* Flushes the tied ostream if the buffer has fewer than need characters (0: the number is not
   known), and skips white space if need is 0. Returns whether the stream is in a good state. */
int cdecl istream::ipfx(int need)
{
    gcount_ = 0;
    if (rdstate())
        return 0;
    if (tie() && (!need || bp->in_avail() < need))
        tie()->flush();
    if (!need && (ispecial & skipping))
        eatwhite();
    return good();
}
