/* opts: -O -Z -Vs */
/* ios::pword. */
#include <iostream.h>
#include "_ios2.h"

static void *no_pointer = 0;    /* what a bad index gets */

/* user word i, which xalloc() handed out, as a pointer */
void *& _Cdecl ios::pword(int i)
{
    if (i < 1 || usercount < i) return no_pointer;
    if (nwords < i) usersize(i);
    return nwords < i ? no_pointer : userwords[i - 1].pword;
}
