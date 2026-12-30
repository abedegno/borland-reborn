/* opts: -O -Z */
/* STRNSET.C: strnset(), which sets the first n characters of a string, or all of a shorter one, to
   ch */
#include <string.h>
#include <mem.h>
#ifdef TC101
char *strnset(char *s, int ch, register size_t n)
#else
char *strnset(register char *s, int ch, size_t n)
#endif
{
#ifdef TC101
    register size_t len;
#else
    size_t len;
#endif
    len = strlen(s);
    if (len < n) n = len;
    setmem(s, n, ch);
    return s;
}
