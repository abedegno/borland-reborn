/* opts: -O -Z -Vs */
/* ios::iword. */
#include <iostream.h>
#include "_ios2.h"

static long none = 0;       /* what a bad index gets */

/* user word i, which xalloc() handed out, as a long */
long& _Cdecl ios::iword(int i)
{
    if (i < 1 || usercount < i) return none;
    if (nwords < i) usersize(i);
    return nwords < i ? none : userwords[i - 1].lword;
}
