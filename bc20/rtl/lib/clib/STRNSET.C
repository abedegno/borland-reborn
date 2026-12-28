/* opts: -O -Z */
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
