/* opts: -O -Z -Vs */
/* istream::do_ipfx: what every extraction does first, unless ipfx() in IOSTREAM.H finds that
   there is nothing to do. */
#include <iostream.h>

/* Flushes the tied ostream if the buffer has fewer than need characters (0: the number is not
   known), and skips white space if need is 0. Returns whether the stream is in a good state. */
int cdecl istream::do_ipfx(int need)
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
