/* opts: -O -Z -ml */
/* FSTRPBRK.C: _fstrpbrk() finds the first character of s1 that is in s2; 0 if there is none */
/* match: -ml, as the library has the large model's object in every model. */
#include <string.h>

char far * far _fstrpbrk(const char far *s1, const char far *s2)
{
    const char far *p;
    for (; *s1; s1++)
        for (p = s2; *p; p++)
            if (*s1 == *p) return (char far *)s1;
    return 0;
}
