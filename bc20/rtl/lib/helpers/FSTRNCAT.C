/* opts: -O -Z -ml */
/* FSTRNCAT.C: _fstrncat() appends at most n characters of src, and a 0 */
/* match: -ml, as the library has the large model's object in every model. */
#include <string.h>

char far * far _fstrncat(char far *dest, const char far *src, size_t n)
{
    size_t end;
    register size_t len;
    end = _fstrlen(dest);
    len = _fstrlen(src);
    if (len > n) len = n;
    _fmovmem((void far *)src, dest + end, len);
    dest[end + len] = 0;
    return dest;
}
