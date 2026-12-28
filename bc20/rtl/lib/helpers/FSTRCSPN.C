/* opts: -O -Z -ml */
/* match: -ml, as the library has the large model's object in every model. */
/* _fstrcspn: the length of the start of s1 that has no character of s2. */
#include <string.h>

size_t far _fstrcspn(const char far *s1, const char far *s2)
{
    register size_t n = 0;
    const char far *p;
    for (; *s1; s1++, n++)
        for (p = s2; *p; p++)
            if (*s1 == *p) goto found;
found:
    return n;
}
