/* opts: -O -Z -ml */
/* FSTRSPN.C: _fstrspn(), the length of the start of s1 that has only characters of s2 */
/* match: -ml, as the library has the large model's object in every model. */
#include <string.h>

size_t far _fstrspn(const char far *s1, const char far *s2)
{
    register size_t n = 0;
    const char far *p;
    for (; *s1; s1++, n++) {
        for (p = s2; *p; p++)
            if (*s1 == *p) break;
        if (*p == 0) break;
    }
    return n;
}
