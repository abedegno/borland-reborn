/* opts: -O -Z -ml */
/* FMEMICMP.C: _fmemicmp() compares n bytes without regard to upper and lower case */
/* match: -ml, as the library has the large model's object in every model. */
#include <string.h>
#include <ctype.h>

int far _fmemicmp(const void far *s1, const void far *s2, register size_t n)
{
    register int diff;
    while (n-- > 0) {
        diff = _ftoupper(*(unsigned char far *)s1) - _ftoupper(*(unsigned char far *)s2);
        if (diff) return diff;
        ((char far *)s1)++;
        ((char far *)s2)++;
    }
    return 0;
}
