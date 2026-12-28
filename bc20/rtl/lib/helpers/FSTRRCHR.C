/* opts: -O -Z -ml */
/* FSTRRCHR.C: _fstrrchr() finds the last ch in s, its final 0 included; 0 if it is not there */
/* match: -ml, as the library has the large model's object in every model. */
#include <string.h>

char far * far _fstrrchr(const char far *s, int ch)
{
    const char far *p;
    register size_t n;
    n = _fstrlen(s) + 1;
    for (p = s + n; n; n--)
        if (*--p == (char)ch) return (char far *)p;
    return 0;
}
