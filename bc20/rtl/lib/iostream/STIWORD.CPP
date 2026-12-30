/* opts: -O -Z -Vs */
/* ios::iword. */
#include <iostream.h>
#include "_ios2.h"

static long no_word = 0;    /* what a bad index gets */

/* user word i, which xalloc() handed out, as a long */
long& _Cdecl ios::iword(int i)
{
    if (i < 1 || usercount < i) return no_word;
    if (nwords < i) usersize(i);
    return nwords < i ? no_word : userwords[i - 1].lword;
}
