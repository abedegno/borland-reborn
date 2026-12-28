/* opts: -O -Z -ml */
/* FSTRNSET.C: _fstrnset() sets the first n characters of a string, or all of it if it is shorter,
   to ch */
/* match: -ml, as the library has the large model's object in every model. */
#include <string.h>

char far * far _fstrnset(char far *s, int ch, register size_t n)
{
    register size_t len;
    len = _fstrlen(s);
    if (len < n) n = len;
    _fsetmem(s, n, ch);
    return s;
}
