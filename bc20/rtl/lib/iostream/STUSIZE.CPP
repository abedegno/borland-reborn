/* opts: -O -Z -Vs */
/* ios::usersize. */
#include <iostream.h>
#include "_ios2.h"

/* grow the array of user words to n, the new ones zero; if memory is short nothing changes */
void _Cdecl ios::usersize(int n)
{
    ios_user_union *p = new ios_user_union[n];

    if (p) {
        if (nwords) {
            memcpy(p, userwords, nwords * sizeof(ios_user_union));
            delete userwords;
        }
        userwords = p;
        do p[nwords].lword = 0;
        while (++nwords < n);
    }
}
