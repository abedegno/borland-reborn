/* opts: -O -Z */
/* STRNSET.C: strnset(), which sets the first n characters of a string, or all of a shorter one, to
   ch */
#include <string.h>
#include <mem.h>
char *strnset(register char *s, int ch, size_t n)
{
    size_t len;
    len = strlen(s);
    if (len < n) n = len;
    setmem(s, n, ch);
    return s;
}
