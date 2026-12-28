/* opts: -O -Z -ml */
/* match: -ml, as the library has the large model's object in every model. */
/* _fstrset: sets all characters of a string to ch. */
#include <string.h>

char far * far _fstrset(char far *s, int ch)
{
    _fsetmem(s, _fstrlen(s), ch);
    return s;
}
